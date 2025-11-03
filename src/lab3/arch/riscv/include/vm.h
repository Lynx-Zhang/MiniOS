#ifndef VM_H
#define VM_H

#include "stdint.h"
#include "defs.h"

// 定义常量和宏
#define PGSIZE 0x1000 // 页面大小为4KB
#define PA2VA_OFFSET (VM_START - PHY_START) // PA到VA的偏移

// 外部符号声明，指示从链接器脚本导入的内存地址
extern uint64_t _stext, _etext, _srodata, _erodata, _sdata, _edata, _sbss, _ebss;

// 页表声明
extern uint64_t early_pgtbl[512] __attribute__((__aligned__(0x1000)));
extern uint64_t swapper_pg_dir[512] __attribute__((__aligned__(0x1000)));

// 函数声明
void setup_vm(); // 1GiB等值和direct mapping区域的设置
void setup_vm_final(); // 完成虚拟地址的最终设置
void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm); // 创建多级页表映射

#endif // VM_H
