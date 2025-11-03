    .extern trap_handler
    .section .text.entry
    .align 2
    .globl _traps 
_traps:
    # 1. save 32 registers and sepc to stack
    addi sp, sp, -128;
    sd ra, 0(sp)
    sd t0, 8(sp)
    sd t1, 16(sp)
    sd t2, 24(sp)
    sd a0, 32(sp)
    sd a1, 40(sp)
    sd a2, 48(sp)
    sd a3, 56(sp)
    sd a4, 64(sp)
    sd a5, 72(sp)
    sd a6, 80(sp)
    sd a7, 88(sp)
    sd t3, 96(sp)
    sd t4, 104(sp)
    sd t5, 112(sp)
    sd t6, 120(sp)
    csrr t0, sepc
    sd t0, 128(sp)
    # 2. call trap_handler
    csrr a0, scause
    csrr a1, sepc
    call trap_handler
    # 3. restore sepc and 32 registers (x2(sp) should be restore last) from stack
    ld t0, 128(sp)
    csrw sepc, t0
    ld ra, 0(sp)
    ld t0, 8(sp)
    ld t1, 16(sp)
    ld t2, 24(sp)
    ld a0, 32(sp)
    ld a1, 40(sp)
    ld a2, 48(sp)
    ld a3, 56(sp)
    ld a4, 64(sp)
    ld a5, 72(sp)
    ld a6, 80(sp)
    ld a7, 88(sp)
    ld t3, 96(sp)
    ld t4, 104(sp)
    ld t5, 112(sp)
    ld t6, 120(sp)
    addi sp, sp, 128;
    # 4. return from trap
    sret

    .extern dummy         
    .globl __dummy        
__dummy:
    # 将 dummy 函数的地址加载到 t0 寄存器中
    la t0, dummy          
    # 将 dummy 函数的地址写入 sepc 寄存器
    csrw sepc, t0         
    # 从 S 模式中返回到 dummy 函数
    sret                  

.globl __switch_to
__switch_to:
    # 使用临时寄存器 t0 和 t1 来保存偏移后的地址
    add t0, a0, 32  # t0 = prev->thread 的地址
    add t1, a1, 32  # t1 = next->thread 的地址
    
    # 保存 prev 线程的 ra 和 sp
    sd ra, 0(t0)
    sd sp, 8(t0)
    
    # 保存 s0 ~ s11 到 prev->thread.s[0] ~ prev->thread.s[11]
    sd s0, 16(t0)
    sd s1, 24(t0)
    sd s2, 32(t0)
    sd s3, 40(t0)
    sd s4, 48(t0)
    sd s5, 56(t0)
    sd s6, 64(t0)
    sd s7, 72(t0)
    sd s8, 80(t0)
    sd s9, 88(t0)
    sd s10, 96(t0)
    sd s11, 104(t0)

    # 恢复 next 线程的上下文 ra 和 sp
    ld ra, 0(t1)
    ld sp, 8(t1)

    # 恢复 s0 ~ s11 从 next->thread.s[0] ~ next->thread.s[11]
    ld s0, 16(t1)
    ld s1, 24(t1)
    ld s2, 32(t1)
    ld s3, 40(t1)
    ld s4, 48(t1)
    ld s5, 56(t1)
    ld s6, 64(t1)
    ld s7, 72(t1)
    ld s8, 80(t1)
    ld s9, 88(t1)
    ld s10, 96(t1)
    ld s11, 104(t1)
    
    # 返回到恢复的上下文
    ret
