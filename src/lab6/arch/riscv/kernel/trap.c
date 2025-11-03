#include "stdint.h"
#include "printk.h"
#include "proc.h"
#include "syscall.h"

extern void clock_set_next_event(void);
void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
    // 打印出scause和sepc的值
    //printk("\nscause = 0x%lx, sepc = 0x%lx\n", scause, sepc);
    // 判断是否是中断
    if (scause & 0x8000000000000000) {
        // 是中断
        uint64_t interrupt_cause = scause & 0x7FFFFFFFFFFFFFFF; // 获取低位，用于判断中断类型
        // 判断是否是时钟中断
        if (interrupt_cause == 5) {
            //printk("[S] Supervisor Mode Timer Interrupt\n");
            // 设置下一次时钟中断
            clock_set_next_event();
            do_timer(); 
        } else {
            // 其他中断
            printk("Unhandled interrupt: scause = 0x%lx, sepc = 0x%lx\n", scause, sepc);
        }
    } else {
        // syscall
        do_syscall(regs);
        regs->sepc = sepc+ 4;
    }
}
extern struct task_struct *current;
void do_syscall(struct pt_regs* regs) {
    switch (regs->a[7]) {
        case SYS_READ:
            regs->a[0] = sys_read(regs->a[0], (const char *)regs->a[1], regs->a[2]);
            break;
        case SYS_WRITE:
            regs->a[0] = sys_write(regs->a[0], (const char *)regs->a[1], regs->a[2]);
            break;
        case SYS_GETPID:
            regs->a[0] = current->pid;
            break;
        case SYS_OPENAT:
            regs->a[0] = sys_openat(regs->a[0], (const char *)regs->a[1], regs->a[2]);
            break;
        case SYS_CLOSE:
            regs->a[0] = sys_close(regs->a[0]);
            break;
        case SYS_LSEEK:
            regs->a[0] = sys_lseek(regs->a[0],regs->a[1], regs->a[2]);
            break;

        default:
            Err("not support syscall id = %d", regs->a[7]);
    }
}
