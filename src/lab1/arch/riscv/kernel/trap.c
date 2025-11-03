#include "stdint.h"
#include "printk.h"
#include "defs.h"

void trap_handler(uint64_t scause, uint64_t sepc) {
    // 通过 `scause` 判断 trap 类型
    // 如果是 interrupt 判断是否是 timer interrupt
    // 如果是 timer interrupt 则打印输出相关信息，并通过 `clock_set_next_event()` 设置下一次时钟中断
    // `clock_set_next_event()` 见 4.3.4 节
    // 其他 interrupt / exception 可以直接忽略，推荐打印出来供以后调试

    // uint64_t sstatus;
    // csr_read(sstatus);
    // printk("sstatus in trap: 0x%016lx\n", sstatus);

    if (scause & 0x8000000000000000) { // 判断是否是 interrupt
        uint64_t interrupt_code = scause & 0xFF;
        if (interrupt_code == 5) { // 判断是否是 timer interrupt
            printk("[S] Supervisor Mode Timer Interrupt\n");
            clock_set_next_event(); // 设置下一次时钟中断
        } else {
            printk("Unhandled interrupt: 0x%lx at sepc: 0x%lx\n", scause, sepc);
        }
    } else { // 是 exception
        printk("Exception occurred: 0x%lx at sepc: 0x%lx\n", scause, sepc);
    }
}