#include "syscall.h"
extern struct task_struct *current;
int64_t sys_write(uint64_t fd, const char *buf, uint64_t len) {
    // Log("fd=%d, buf=%s, len=%d\n", fd, buf, len);
    int64_t ret;
    struct file *file = &(current->files->fd_array[fd]);
    // 检查文件是否已打开
    if (file->opened == 0) {
        Err("file not opened, fd=%d\n", fd);
        return ERROR_FILE_NOT_OPEN;
    }
    // 检查文件权限，确保文件是可写的
    if ((file->perms & FILE_WRITABLE) == 0) {
        Err("file is not writable\n");
        return 255;
    }
    // 判断是标准输出、标准错误还是普通文件
    if (fd == 1) {  // stdout
        ret = stdout_write(file, buf, len);  // 使用 stdout_write 处理输出
    } else if (fd == 2) {  // stderr
        ret = stderr_write(file, buf, len);  // 使用 stderr_write 处理输出
    } else {
        // 对于其他普通文件，可以调用文件系统的写入操作
        if (file->write != NULL) {
            ret = file->write(file, buf, len);  // 调用对应文件类型的 write 函数
        } else {
            Err("no write function defined for this file\n");
            return 255;
        }
    }
    return ret;
}


int64_t sys_read(uint64_t fd, void *buf, uint64_t len) {
    int64_t ret;
    struct file *file = &(current->files->fd_array[fd]);

    // 检查文件是否已打开
    if (file->opened == 0) {
        Err("file not opened\n");
        return ERROR_FILE_NOT_OPEN;
    }

    // 检查文件权限，确保文件是可读的
    if ((file->perms & FILE_READABLE) == 0) {
        Err("file is not readable\n");
        return 255;
    }
    // 判断是标准输入，还是普通文件
    if (fd == 0) {  // stdin
        ret = stdin_read(file, buf, len);  // 使用 stdin_read 处理输入
    } else {
        // 对于其他普通文件，可以调用文件系统的读取操作
        if (file->read != NULL) {
            ret = file->read(file, buf, len);  // 调用对应文件类型的 read 函数
        } else {
            Err("no read function defined for this file\n");
            return 255;
        }
    }
    return ret;
}

int64_t sys_lseek(uint64_t fd, uint64_t offset, uint64_t whence)
{
    int64_t ret;
    struct file *file = &(current->files->fd_array[fd]);
    // 检查文件是否已打开
    if (file->opened == 0) {
        Err("file not opened, fd=%d\n", fd);
        return ERROR_FILE_NOT_OPEN;
    }
    // 检查文件权限，确保文件是可写的
    if ((file->perms & FILE_WRITABLE) == 0) {
        Err("file is not writable\n");
        return 255;
    }

     if (file->lseek != NULL) {
        ret = file->lseek(file,offset,whence);  
    } else {
        Err("no lseek function defined for this file\n");
        return 255;
    }
}

int64_t sys_openat(uint64_t dirfd, const char *pathname, uint64_t flags)
{
    //找到空闲描述符
    int i,fd=-1;
    for(i=3;i<MAX_FILE_NUMBER;i++)
    {
        if(current->files->fd_array[i].opened==0)
        {
            fd=i;
            break;
        }
    }
    if(fd==-1)
    {
        Err("too many files opened");
        return -1;
    }

    //转化文件名
    char lower_pathname[MAX_PATH_LENGTH];
    for(i=0;i<MAX_PATH_LENGTH-1;i++)
    {
        if(pathname[i]=='\0')
            break;
        else if(pathname[i]>='A' && pathname[i]<='Z')
            lower_pathname[i]=pathname[i]+32;
        else
            lower_pathname[i]=pathname[i];
    }
    lower_pathname[i]='\0';

    int64_t ret;
    ret= file_open(&current->files->fd_array[fd],lower_pathname,flags);
    if(ret==1)
    {
        Err("Error opening file");
        return -1;
    }
    // printk("open file %s success, fd=%d\n",lower_pathname,fd);
    return fd;
}

int64_t sys_close(uint64_t fd)
{
    if(fd>=MAX_FILE_NUMBER||fd<0)
    {
        Err("invalid file descriptor");
        return -1;
    }
    struct file *file = &current->files->fd_array[fd];
    if(file->opened==0)
    {
        Err("file not opened");
        return -1;
    }
    file->opened = 0;
    file->cfo = 0;
    file->perms = 0;
    memset(&file->fat32_file, 0, sizeof(file->fat32_file));
    memset(file->path, 0, MAX_PATH_LENGTH);
    return 0;
}
unsigned int sys_getpid()
{
    // Log("sys_getpid=%d", current->pid);
    return current->pid;
}