#include "fat32.h"
#include "printk.h"
#include "virtio.h"
#include "string.h"
#include "mbr.h"
#include "mm.h"

struct fat32_bpb fat32_header;
struct fat32_volume fat32_volume;

uint8_t fat32_buf[VIRTIO_BLK_SECTOR_SIZE];
uint8_t fat32_table_buf[VIRTIO_BLK_SECTOR_SIZE];

uint64_t cluster_to_sector(uint64_t cluster) {
    return (cluster - 2) * fat32_volume.sec_per_cluster + fat32_volume.first_data_sec;
}

uint32_t next_cluster(uint64_t cluster) {
    uint64_t fat_offset = cluster * 4;
    uint64_t fat_sector = fat32_volume.first_fat_sec + fat_offset / VIRTIO_BLK_SECTOR_SIZE;
    virtio_blk_read_sector(fat_sector, fat32_table_buf);
    int index_in_sector = fat_offset % (VIRTIO_BLK_SECTOR_SIZE / sizeof(uint32_t));
    return *(uint32_t*)(fat32_table_buf + index_in_sector);
}

void fat32_init(uint64_t lba, uint64_t size) {
    virtio_blk_read_sector(lba, (void*)&fat32_header);
    fat32_volume.first_fat_sec = lba+fat32_header.rsvd_sec_cnt; // 第一个FAT扇区号等于引导扇区加保留扇区数
    fat32_volume.sec_per_cluster = fat32_header.sec_per_clus; // 每簇扇区数,直接读取
    fat32_volume.fat_sz = fat32_header.fat_sz32; // FAT大小,直接读取
    uint64_t total_fat_num=fat32_header.num_fats*fat32_volume.fat_sz; // FAT表数目
    fat32_volume.first_data_sec = fat32_volume.first_fat_sec + total_fat_num; // 数据区起始扇区号
    uint8_t fat32_buf[VIRTIO_BLK_SECTOR_SIZE];

    // // 从第一个 FAT 扇区读取数据到 fat32_buf
    // virtio_blk_read_sector(fat32_volume.first_fat_sec, fat32_buf);

    // // 检查前四个字节是否为 F8 FF FF 0F
    // uint32_t first_four_bytes = *(uint32_t*)fat32_buf;  
    // // printk("First four bytes: 0x%lx\n", first_four_bytes);  // 小端序，读取到的是 0x0ffffff8

    // if (first_four_bytes == 0x0FFFFFF8) {
    //     printk("FAT 表签名：0x%lx\n", first_four_bytes);
    // } else {
    //     printk("FAT 表签名不匹配。\n");
    // }
}

int is_fat32(uint64_t lba) {
    virtio_blk_read_sector(lba, (void*)&fat32_header);
    if (fat32_header.boot_sector_signature != 0xaa55) {
        return 0;
    }
    return 1;
}

int next_slash(const char* path) {  // util function to be used in fat32_open_file
    int i = 0;
    while (path[i] != '\0' && path[i] != '/') {
        i++;
    }
    if (path[i] == '\0') {
        return -1;
    }
    return i;
}

void to_upper_case(char *str) {     // util function to be used in fat32_open_file
    for (int i = 0; str[i] != '\0'; i++) {
        if (str[i] >= 'a' && str[i] <= 'z') {
            str[i] -= 32;
        }
    }
}

struct fat32_file fat32_open_file(const char *path) {
    struct fat32_file file;
    int slash1=next_slash(path);
    if (slash1 == -1) {
        printk("Invalid path: %s\n", path);
        return file;
    }
    int slash2=next_slash(path+slash1+1);
    if (slash2 == -1) {
        printk("Invalid path: %s\n", path);
        return file;
    }
    slash2+=slash1+1;
    char name[11];
    memset(name, ' ', 11);
    const char* file_name=path+slash2+1;
    int len=strlen(file_name);
    int i;
    for(i=0;i<len;i++)
        name[i]=file_name[i];
    to_upper_case(name);
    
    // 根目录簇
    uint32_t cluster=fat32_header.root_clus;
    uint8_t sector_buffer[VIRTIO_BLK_SECTOR_SIZE];

    while (1) {
        uint64_t sector=cluster_to_sector(cluster);
        // 遍历簇中每个扇区
        for(i=0;i<fat32_volume.sec_per_cluster;i++){
            virtio_blk_read_sector(sector+i, sector_buffer);
            struct fat32_dir_entry* dir_entry=(struct fat32_dir_entry*)sector_buffer;
            uint64_t entries_per_sector=VIRTIO_BLK_SECTOR_SIZE/sizeof(struct fat32_dir_entry);
            // 遍历每个目录项
            for(int index=0;index<entries_per_sector;index++)
            {
                struct fat32_dir_entry* entry=dir_entry+index;
                // 已遍历所有目录，未找到文件
                if(entry->name[0]==0)
                {
                    file.cluster = 0;
                    file.dir.cluster = 0;
                    file.dir.index = 0;
                    return file;
                }
                char entry_name[11];
                memcpy(entry_name,entry->name,11);
                if(memcmp(entry_name,name,11)==0){
                    file.cluster = (entry->starthi << 16) | entry->startlow;
                    file.dir.cluster = cluster;
                    file.dir.index = index+i*entries_per_sector;
                    return file;
                }
            }
        }
        // 获取下一个簇
        uint32_t next=next_cluster(cluster);
        if(next==0x0FFFFFF8) {
            // 已到达目录末尾
            file.cluster = 0;
            file.dir.cluster = 0;
            file.dir.index = 0;
            return file;
        }
        cluster=next;
    }
}

int64_t fat32_lseek(struct file* file, int64_t offset, uint64_t whence) {
    int64_t ofs=0;

    // 获取目录项以获取文件大小
    uint32_t dir_cluster = file->fat32_file.dir.cluster;
    uint32_t dir_index = file->fat32_file.dir.index;
    uint8_t sector_buffer[VIRTIO_BLK_SECTOR_SIZE];
    struct fat32_dir_entry dir_entry;
    
    // 计算目录项所在的扇区
    int entries_per_sector = VIRTIO_BLK_SECTOR_SIZE / sizeof(struct fat32_dir_entry);
    uint32_t sector_offset = dir_index / entries_per_sector;
    uint32_t entry_offset = dir_index % entries_per_sector;
    uint64_t dir_sector = cluster_to_sector(dir_cluster) + sector_offset;

    // 读取包含目录项的扇区
    virtio_blk_read_sector(dir_sector, sector_buffer);
    struct fat32_dir_entry* entries = (struct fat32_dir_entry*)sector_buffer;
    dir_entry = entries[entry_offset];

    if (whence == SEEK_SET) {
        ofs=offset;
    } else if (whence == SEEK_CUR) {
        ofs=file->cfo+offset;
    } else if (whence == SEEK_END) {
        ofs=dir_entry.size+offset;
    } else {
        printk("fat32_lseek: whence not implemented\n");
        while (1);
    }

    if(ofs<0||ofs>dir_entry.size)
    {
        Err("fat32_lseek: ofs out of range\n");
        while (1);
    }
    file->cfo=ofs;
    return file->cfo;
}

uint64_t fat32_table_sector_of_cluster(uint32_t cluster) {
    return fat32_volume.first_fat_sec + cluster / (VIRTIO_BLK_SECTOR_SIZE / sizeof(uint32_t));
}

int64_t fat32_read(struct file* file, void* buf, uint64_t len) {
    // 获取目录项以读取文件大小
    uint32_t dir_cluster = file->fat32_file.dir.cluster;
    uint32_t dir_index = file->fat32_file.dir.index;
    uint8_t sector_buffer[VIRTIO_BLK_SECTOR_SIZE];
    struct fat32_dir_entry dir_entry;

    // 计算目录项所在的扇区
    int entries_per_sector = VIRTIO_BLK_SECTOR_SIZE / sizeof(struct fat32_dir_entry);
    uint32_t sector_offset = dir_index / entries_per_sector;
    uint32_t entry_offset = dir_index % entries_per_sector;
    uint64_t dir_sector = cluster_to_sector(dir_cluster) + sector_offset;

    // 读取包含目录项的扇区
    virtio_blk_read_sector(dir_sector, sector_buffer);
    struct fat32_dir_entry* entries = (struct fat32_dir_entry*)sector_buffer;
    dir_entry = entries[entry_offset];
    // 已达到文件末尾
    if(file->cfo>=dir_entry.size)
    {
        return 0;
    }

    uint64_t bytes_read=len;
    // 检查越界
    if(bytes_read>dir_entry.size-file->cfo)
    {
        bytes_read=dir_entry.size-file->cfo;
    }

    int64_t bytes_readed=0;
    int64_t current_ofs=file->cfo;
    int32_t current_cluster=file->fat32_file.cluster;

    // 开始读取文件
    while(bytes_read>0)
    {
        // 计算当前簇偏移量
        uint64_t cluster_sz=fat32_volume.sec_per_cluster*VIRTIO_BLK_SECTOR_SIZE;
        uint64_t cluster_index=current_ofs/cluster_sz;
        uint32_t cluster_ofs=current_ofs%cluster_sz;

        // 定位目标簇
        uint32_t tmp_cluster=file->fat32_file.cluster;
        for(int i=0;i<cluster_index;i++)
        {
            tmp_cluster=next_cluster(tmp_cluster);
            // 已到达文件末尾
            if(tmp_cluster==0x0FFFFFF8)
            {
                return bytes_readed;
            }
        }
        current_cluster=tmp_cluster;
        
        // 计算目标扇区
        uint64_t sector_num=cluster_to_sector(current_cluster);
        uint8_t sector_buffer[VIRTIO_BLK_SECTOR_SIZE];
        // 目标扇区偏移量
        uint32_t sector_index=cluster_ofs/VIRTIO_BLK_SECTOR_SIZE;
        // 目标扇区内偏移量
        uint32_t sector_ofs=cluster_ofs%VIRTIO_BLK_SECTOR_SIZE;
        // 读取目标扇区
        virtio_blk_read_sector(sector_num+sector_index, sector_buffer);
        // 复制字节数计算
        uint64_t copy_len=(VIRTIO_BLK_SECTOR_SIZE-sector_ofs<bytes_read)?VIRTIO_BLK_SECTOR_SIZE-sector_ofs:bytes_read;
        // 复制字节
        // memcpy((uint8_t*)buf+bytes_readed,sector_buffer+sector_ofs,copy_len);
        memcpy(buf+bytes_readed,sector_buffer+sector_ofs,copy_len);
        bytes_readed+=copy_len;
        current_ofs+=copy_len;
        bytes_read-=copy_len;
    }

    file->cfo+=bytes_readed;
    return bytes_readed;
}


int64_t fat32_write(struct file* file, const void* buf, uint64_t len) {
    // 获取目录项以读取文件大小
    uint32_t dir_cluster = file->fat32_file.dir.cluster;
    uint32_t dir_index = file->fat32_file.dir.index;
    uint8_t sector_buffer[VIRTIO_BLK_SECTOR_SIZE];
    struct fat32_dir_entry dir_entry;

    // 计算目录项所在的扇区
    int entries_per_sector = VIRTIO_BLK_SECTOR_SIZE / sizeof(struct fat32_dir_entry);
    uint32_t sector_offset = dir_index / entries_per_sector;
    uint32_t entry_offset = dir_index % entries_per_sector;
    uint64_t dir_sector = cluster_to_sector(dir_cluster) + sector_offset;

    // 读取包含目录项的扇区
    virtio_blk_read_sector(dir_sector, sector_buffer);
    struct fat32_dir_entry* entries = (struct fat32_dir_entry*)sector_buffer;
    dir_entry = entries[entry_offset];

    // 检查越界
    if(file->cfo+len>dir_entry.size)
    {
        Err("fat32_write: write out of range\n");
        return -1;
    }

    uint64_t bytes_written=0;
    int64_t current_ofs=file->cfo;
    int32_t current_cluster=file->fat32_file.cluster;
    uint64_t cluster_sz=fat32_volume.sec_per_cluster*VIRTIO_BLK_SECTOR_SIZE;
    uint64_t cluster_index=file->cfo/cluster_sz;
    // 定位目标簇
    for(int i=0;i<cluster_index;i++)
    {
        current_cluster=next_cluster(current_cluster);
        // 已到达文件末尾
        if(current_cluster==0x0FFFFFF8)
        {
            Err("Invalid cluster\n");
            return -1;
        }
    }
    // 开始写入文件
    while(len>0)
    {
        // 计算当前扇区偏移量
        uint64_t cluster_ofs=file->cfo%cluster_sz;
        uint32_t sector_index=cluster_ofs/VIRTIO_BLK_SECTOR_SIZE;
        uint32_t sector_ofs=cluster_ofs%VIRTIO_BLK_SECTOR_SIZE;

        // 计算目标扇区
        uint64_t sector_num=cluster_to_sector(current_cluster)+sector_index;
        virtio_blk_read_sector(sector_num, sector_buffer);
        // 复制字节数计算
        uint64_t copy_len=(VIRTIO_BLK_SECTOR_SIZE-sector_ofs<len)?VIRTIO_BLK_SECTOR_SIZE-sector_ofs:len;
        // 复制字节
        memcpy(sector_buffer+sector_ofs,buf+bytes_written,copy_len);
        virtio_blk_write_sector(sector_num, sector_buffer);

        bytes_written+=copy_len;
        current_ofs+=copy_len;
        len-=copy_len;

        // 如果扇区写满,定位下一扇区
        if(sector_ofs+copy_len==VIRTIO_BLK_SECTOR_SIZE)
        {
            sector_index++;
            sector_ofs=0;
            // 定位下一簇
            if(sector_index>=fat32_volume.sec_per_cluster)
            {
                current_cluster=next_cluster(current_cluster);
                // 已到达文件末尾
                if(current_cluster==0x0FFFFFF8)
                {
                    Err("Invalid cluster\n");
                    return -1;
                }
                sector_index=0;
            }
        }
    }

    file->cfo+=bytes_written;
    return bytes_written;
}