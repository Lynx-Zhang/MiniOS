#include "stdint.h"
#include "printk.h"

// QEMU 中时钟的频率是 10MHz，也就是 1 秒钟相当于 10000000 个时钟周期
uint64_t TIMECLOCK = 10000000;

uint64_t get_cycles(void) {
    //64位
#if __riscv_xlen == 64
  uint64_t n;
  __asm__ __volatile__("rdtime %0" : "=r"(n));
  return n;
  //32位
#else
  uint32_t lo, hi, tmp;
  __asm__ __volatile__(
      "1:\n"
      "rdtimeh %0\n"
      "rdtime %1\n"
      "rdtimeh %2\n"
      "bne %0, %2, 1b"
      : "=&r"(hi), "=&r"(lo), "=&r"(tmp));
  return ((uint64_t)hi << 32) | lo;
#endif
}


void clock_set_next_event() {
    //printk("enter clock\n");
    // 获取当前的时钟周期数
    uint64_t next = get_cycles() + TIMECLOCK;
    // 使用 sbi_set_timer 设置下一个时钟中断事件
    sbi_set_timer(next);
}