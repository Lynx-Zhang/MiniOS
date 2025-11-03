#include "mm.h"         // 包含内存管理的头文件
#include "defs.h"       // 包含定义的头文件，可能包括一些宏定义和全局变量的声明
#include "string.h"     // 包含字符串操作的头文件，这里用来调用 memset 函数
#include "printk.h"     // 包含打印相关的头文件

extern char _ekernel[]; // 声明外部变量，表示内核结束的位置

// 内存管理的结构体，用于记录空闲的内存页
struct {
    struct run *freelist; // 空闲内存链表的头指针
} kmem;

// 分配一个空闲的物理页 返回通用指针
void *kalloc() {
    struct run *r = kmem.freelist;
    if (r) {
        kmem.freelist = r->next;
        memset((void *)r, 0, PGSIZE);  // 清零已分配的内存
        //printk("kalloc allocated memory at address: %p\n", r); // 打印分配的地址
    } else {
        printk("kalloc failed: no memory available\n");
    }
    return (void *)r;
}


// 释放一个物理页，将其加入空闲链表中
void kfree(void *addr) {
    struct run *r;

    // 对地址进行对齐，确保 addr 是 PGSIZE 对齐的地址
    *(uintptr_t *)&addr = (uintptr_t)addr & ~(PGSIZE - 1);

    // 将该页的内存清零
    memset(addr, 0x0, (uint64_t)PGSIZE);

    // 将释放的内存页转换为 run 结构体，并加入到空闲链表中
    r = (struct run *)addr;
    r->next = kmem.freelist;
    kmem.freelist = r;

    return;
}

// 将指定的内存范围 [start, end] 内的所有物理页都释放
void kfreerange(char *start, char *end) {
    // 对 start 地址进行向上页对齐操作
    char *addr = (char *)PGROUNDUP((uintptr_t)start);
    // 遍历每个页，释放内存
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
        kfree((void *)addr);
    }
}

// 初始化内存管理
void mm_init(void) {
    char *end = (char *)((uintptr_t)PHY_END + PA2VA_OFFSET);
    // 释放从内核结束 (_ekernel) 到物理内存结束的虚拟地址范围
    //打印_ekernel的值
    printk("mm_init: _ekernel = %x,&_ekernel = %p\n", _ekernel,&_ekernel);
    kfreerange((char *)(uintptr_t)_ekernel , end);
    // 打印初始化完成的消息
    printk("...mm_init done!\n");
}
