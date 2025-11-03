#include "stdint.h"
#include "sbi.h"
#include "printk.h"

struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5) {
    struct sbiret ret;
    __asm__ volatile (
        "mv a7, %[eid]\n"        // 将 Extension ID (eid) 放入寄存器 a7
        "mv a6, %[fid]\n"        // 将 Function ID (fid) 放入寄存器 a6
        "mv a0, %[arg0]\n"       // 将 arg0 放入寄存器 a0
        "mv a1, %[arg1]\n"       // 将 arg1 放入寄存器 a1
        "mv a2, %[arg2]\n"       // 将 arg2 放入寄存器 a2
        "mv a3, %[arg3]\n"       // 将 arg3 放入寄存器 a3
        "mv a4, %[arg4]\n"       // 将 arg4 放入寄存器 a4
        "mv a5, %[arg5]\n"       // 将 arg5 放入寄存器 a5
        "ecall\n"                  // 执行 ecall，进入 M 模式
        "mv %[error], a0\n"      // 将 ecall 后 a0 中的值存入 ret.error
        "mv %[value], a1\n"      // 将 ecall 后 a1 中的值存入 ret.value
        : [error] "=r" (ret.error), [value] "=r" (ret.value) // 输出寄存器
        : [eid] "r" (eid), [fid] "r" (fid),                  // 输入寄存器
          [arg0] "r" (arg0), [arg1] "r" (arg1), 
          [arg2] "r" (arg2), [arg3] "r" (arg3), 
          [arg4] "r" (arg4), [arg5] "r" (arg5)
        : "memory","a2", "a3", "a4", "a5", "a6", "a7" // 破坏描述
    );
    return ret;
}

struct sbiret sbi_set_timer(uint64_t stime_value) {
    //打印时间
    //printk("sbi_set_timer: %lu\n", stime_value);
    return sbi_ecall(0x54494D45, 0, stime_value, 0, 0, 0, 0, 0);
}

struct sbiret sbi_debug_console_write(uint64_t data, uint64_t length) {
    return sbi_ecall(0x4442434E, 0, data, length, 0, 0, 0, 0);
}

struct sbiret sbi_debug_console_read(uint64_t num_bytes, uint64_t base_addr_lo, uint64_t base_addr_hi) {
    return sbi_ecall(0x4442434E, 1,num_bytes, base_addr_lo,base_addr_hi, 0, 0, 0);
}

struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
    return sbi_ecall(0x4442434E, 2, byte, 0, 0, 0, 0, 0);
}

struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason) {
    return sbi_ecall(0x53525354, 0, reset_type, reset_reason, 0, 0, 0, 0);
}
