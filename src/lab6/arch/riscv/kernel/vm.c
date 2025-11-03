#include "vm.h"
#include "printk.h"
#include "string.h"
#include "mm.h"
#include "defs.h"
#include "virtio.h"
/* early_pgtbl: 用于 setup_vm 进行 1GiB 的映射 */
uint64_t early_pgtbl[512] __attribute__((__aligned__(0x1000)));
#define PTE_V (1L << 0) 
#define PTE_R (1L << 1)
#define PTE_W (1L << 2)
#define PTE_X (1L << 3)

void setup_vm() {

    /* 
     * 1. 由于是进行 1GiB 的映射，这里不需要使用多级页表 
     * 2. 将 va 的 64bit 作为如下划分： | high bit | 9 bit | 30 bit |
     *     high bit 可以忽略
     *     中间 9 bit 作为 early_pgtbl 的 index
     *     低 30 bit 作为页内偏移，这里注意到 30 = 9 + 9 + 12，即我们只使用根页表，根页表的每个 entry 都对应 1GiB 的区域
     * 3. Page Table Entry 的权限 V | R | W | X 位设置为 1
    **/
    // 初始化根页表的索引，映射 1GiB 的物理地址到两个虚拟地址
    int index1 = (PHY_START >> 30) & 0x1FF;  // 计算 0x80000000 在根页表的索引位置
    int index2 = (VM_START >> 30) & 0x1FF;  // 计算 0xffffffe000000000 在根页表的索引位置
    // 设置页表项权限为 V | R | W | X
    uint64_t perm = (1 << 0) | (1 << 1) | (1 << 2) | (1 << 3); // V R W X
    // 1. 将物理地址映射到相同的虚拟地址
    early_pgtbl[index1] = (PHY_START >> 12 << 10) | perm;  // 设置页表项，启用 V, R, W, X 权限
    // 2. 将物理地址映射到 direct mapping area
    early_pgtbl[index2] = (PHY_START >> 12 << 10) | perm;  // 映射到虚拟地址 0xffffffe000000000
    // Log("setup_vm: early_pgtbl[%d] = %p\n");
}

extern uint64_t _stext, _etext, _srodata, _erodata, _sdata, _edata, _sbss, _ebss,_ekernel;
uint64_t swapper_pg_dir[512] __attribute__((__aligned__(0x1000)));
void setup_vm_final() {
    uint64_t perm_xrv = 0b1011; // X|-|R|V
    uint64_t perm_rv = 0b0011;  // -|-|R|V
    uint64_t perm_wrv = 0b0111; // -|W|R|V
    //打印所有符号的值-测试用
    // Log("setup_vm_final: _stext = %x, _etext = %p, _srodata = %p,"
    //  "_erodata = %p, _sdata = %p, _edata = %p, _sbss = %p, _ebss = %p\n, _ekernel = %p", 
    //  (uint64_t)&_stext, (uint64_t)&_etext, (uint64_t)&_srodata, (uint64_t)&_erodata, 
    //  (uint64_t)&_sdata, (uint64_t)&_edata, (uint64_t)&_sbss, (uint64_t)&_ebss, (uint64_t)&_ekernel);
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_etext - (uint64_t)&_stext);
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_erodata - (uint64_t)&_srodata);
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_edata - (uint64_t)&_sdata);
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_srodata - (uint64_t)&_stext);
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_sdata - (uint64_t)&_srodata);
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_ekernel - (uint64_t)&_stext);
    // 映射内核文本段（代码段）：只读和可执行
    create_mapping(swapper_pg_dir, (uint64_t)&_stext, 
        (uint64_t)&_stext - PA2VA_OFFSET, 
        (uint64_t)&_srodata - (uint64_t)&_stext, perm_xrv);
    // 映射内核只读数据段：只读
    create_mapping(swapper_pg_dir, (uint64_t)&_srodata, 
        (uint64_t)&_srodata - PA2VA_OFFSET, 
        (uint64_t)&_sdata - (uint64_t)&_srodata, perm_rv);
    // 映射其他内存区域（可读可写）
    uint64_t pa_start = (uint64_t)&_sdata - PA2VA_OFFSET;
    uint64_t size = PHY_END - pa_start;
    create_mapping(swapper_pg_dir, (uint64_t)&_sdata, 
        pa_start, 
        size, perm_wrv);
    create_mapping(swapper_pg_dir, io_to_virt(VIRTIO_START), VIRTIO_START, VIRTIO_SIZE * VIRTIO_COUNT, PTE_W | PTE_R | PTE_V);
    Log("finish create_mapping");
    // 设置 satp 寄存器，使用 swapper_pg_dir
    uint64_t swapper_pg_dir_pa = ((uint64_t)swapper_pg_dir - PA2VA_OFFSET) >> 12; //设置PPN
    uint64_t satp_val = (8ULL << 60) | swapper_pg_dir_pa;//设置mode为SV39
    csr_write(satp, satp_val);
    // 刷新 TLB 和指令缓存
    asm volatile("sfence.vma zero, zero");
    asm volatile("fence.i");
}
   /*
     * pgtbl 为根页表的基地址
     * va, pa 为需要映射的虚拟地址、物理地址的基地址
     * sz 为映射的大小，单位为字节
     * perm 为映射的权限（即页表项的低 8 位）
     * 
     * 创建多级页表的时候可以使用 kalloc() 来获取一页作为页表目录
     * 可以使用 V bit 来判断页表项是否存在
    **/
void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
    //Log("create_mapping: pgtbl = %x, va = %x, pa = %x, sz = %x, perm = %p\n", pgtbl, va, pa, sz, perm);
    for (uint64_t offset = 0; offset < sz; offset += PGSIZE) {
        //打印页面数
        //Log("create_mapping: page = %d\n" ,offset/PGSIZE);
        uint64_t *current_pgtbl = pgtbl;  // 根页表
        uint64_t vpn[3] = {
            (va >> 12) & 0x1FF,        // VPN[0] 叶子页表index
            (va >> 21) & 0x1FF,        // VPN[1] 第二级页表index
            (va >> 30) & 0x1FF         // VPN[2] 根页表index
        };
        for (int level = 2; level > 0; --level) {
            // 检查当前层级页表项是否有效
            if (!(current_pgtbl[vpn[level]] & 0x1)) {//1为valid位
                // 如果无效，分配一个新的页表
                uint64_t *new_table = (uint64_t *)kalloc();
                current_pgtbl[vpn[level]] = ((uint64_t)new_table - PA2VA_OFFSET) >> 12 << 10 | 0x1;
            }
            // 将当前指针更新为下一层级页表
            current_pgtbl = (uint64_t *)((current_pgtbl[vpn[level]] >> 10 << 12) + PA2VA_OFFSET);
        }
        // 在叶子页表中设置 PTE
        current_pgtbl[vpn[0]] = (pa >> 12 << 10) | perm;
        // 更新下一页的虚拟地址和物理地址
        va += PGSIZE;
        pa += PGSIZE;
    }
}
