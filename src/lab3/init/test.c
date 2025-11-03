#include "printk.h"
#include "stdint.h"
#include "defs.h"
#include "sbi.h"
#include "proc.h"

// void test() {
//     csr_write(sscratch, 0x12345678);
//     uint64_t sscratch_value = csr_read(sscratch);
//     printk("sscratch = 0x%lx\n", sscratch_value);
//     sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
//     __builtin_unreachable();
// }
extern struct task_struct *task[NR_TASKS];
void test() {
    for(int i = 1; i < NR_TASKS; i++) {
        //Log("test\n");

        printk("SET [PID = %d PRIORITY = %d COUNTER = %d]\n", task[i]->pid, task[i]->priority, task[i]->counter);
    }
    printk("\n");
    while (1);
}