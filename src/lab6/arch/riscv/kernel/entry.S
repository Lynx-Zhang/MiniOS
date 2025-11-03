    .extern trap_handler
    .section .text.entry
    .align 2
    .globl _traps 
    .equ reg_size, 0x8
_traps:

    # 0. switch to kernel stack
    csrrw sp,sscratch,sp
    bne sp, zero, skip_sp_switch
    csrrw sp,sscratch,sp

skip_sp_switch:
    # 1. save 32 registers and sepc to stack
    addi sp, sp, -reg_size*31
    sd ra, 0(sp)                    # Save return address (ra)
    # Save a[0] to a[7]
    sd a0, reg_size * 1(sp)
    sd a1, reg_size * 2(sp)
    sd a2, reg_size * 3(sp)
    sd a3, reg_size * 4(sp)
    sd a4, reg_size * 5(sp)
    sd a5, reg_size * 6(sp)
    sd a6, reg_size * 7(sp)
    sd a7, reg_size * 8(sp)

    # Save t[0] to t[6]
    sd t0, reg_size * 9(sp)
    sd t1, reg_size * 10(sp)
    sd t2, reg_size * 11(sp)
    sd t3, reg_size * 12(sp)
    sd t4, reg_size * 13(sp)
    sd t5, reg_size * 14(sp)
    sd t6, reg_size * 15(sp)

    # Save s[0] to s[11]
    sd s0, reg_size * 16(sp)
    sd s1, reg_size * 17(sp)
    sd s2, reg_size * 18(sp)
    sd s3, reg_size * 19(sp)
    sd s4, reg_size * 20(sp)
    sd s5, reg_size * 21(sp)
    sd s6, reg_size * 22(sp)
    sd s7, reg_size * 23(sp)
    sd s8, reg_size * 24(sp)
    sd s9, reg_size * 25(sp)
    sd s10, reg_size * 26(sp)
    sd s11, reg_size * 27(sp)

    # Save sepc, stval, sscratch
    csrr t0, sepc
    sd t0, reg_size * 28(sp)
    csrr t1, stval
    sd t1, reg_size * 29(sp)
    csrr t2, sscratch
    sd t2, reg_size * 30(sp)

    # 2. call trap_handler
    csrr a0, scause
    csrr a1, sepc
    mv a2, sp
    call trap_handler

    # 3. restore sepc and 32 registers (x2(sp) should be restore last) from stack
    # Restore sepc, stval, sscratch
    ld t0, reg_size * 28(sp)
    csrw sepc, t0
    ld t1, reg_size * 29(sp)
    csrw stval, t1
    ld t2, reg_size * 30(sp)
    csrw sscratch, t2
    ld ra, 0(sp)                    # Restore return address (ra)
    # Restore a[0] to a[7]
    ld a0, reg_size * 1(sp)
    ld a1, reg_size * 2(sp)
    ld a2, reg_size * 3(sp)
    ld a3, reg_size * 4(sp)
    ld a4, reg_size * 5(sp)
    ld a5, reg_size * 6(sp)
    ld a6, reg_size * 7(sp)
    ld a7, reg_size * 8(sp)

    # Restore t[0] to t[6]
    ld t0, reg_size * 9(sp)
    ld t1, reg_size * 10(sp)
    ld t2, reg_size * 11(sp)
    ld t3, reg_size * 12(sp)
    ld t4, reg_size * 13(sp)
    ld t5, reg_size * 14(sp)
    ld t6, reg_size * 15(sp)

    # Restore s[0] to s[11]
    ld s0, reg_size * 16(sp)
    ld s1, reg_size * 17(sp)
    ld s2, reg_size * 18(sp)
    ld s3, reg_size * 19(sp)
    ld s4, reg_size * 20(sp)
    ld s5, reg_size * 21(sp)
    ld s6, reg_size * 22(sp)
    ld s7, reg_size * 23(sp)
    ld s8, reg_size * 24(sp)
    ld s9, reg_size * 25(sp)
    ld s10, reg_size * 26(sp)
    ld s11, reg_size * 27(sp)

    # 4. Restore stack pointer and return to user space
    addi sp, sp, (31 * reg_size)

    # 4. switch back to user stack
    csrrw sp,sscratch,sp 
    bne sp, zero, skip_sp_restore
    csrrw sp,sscratch,sp

skip_sp_restore:
    # 5. return from trap
    sret

    .extern dummy         
    .globl __dummy        
__dummy:

    # 切换用户栈
    csrr t0,sscratch   # 读取用户态栈
    csrw sscratch, sp   # 保存内核栈到 sscratch 寄存器
    mv sp, t0          

    # 将 dummy 函数的地址加载到 t0 寄存器中
    # la t0, dummy          
    # 将 dummy 函数的地址写入 sepc 寄存器
    # csrw sepc, t0         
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

    # 保存 sepc, sstatus, sscratch 到 prev->thread
    csrr t2,sepc
    sd t2, 112(t0)
    csrr t2,sstatus
    sd t2, 120(t0)
    csrr t2,sscratch
    sd t2, 128(t0)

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
    
    # 恢复 sepc, sstatus, sscratch 从 next->thread
    ld t2, 112(t1)
    csrw sepc, t2
    ld t2, 120(t1)
    csrw sstatus, t2
    ld t2, 128(t1)
    csrw sscratch, t2

    # 切换页表
    ld t2, 136(t1) # next->thread->pgdir
    srli t2, t2, 12             # 将 t2 右移 12 位，得到物理页号 PPN
    li t3, (8 << 60)            # 设置 satp 的 MODE 字段为 Sv39 (8)
    or t2, t2, t3               # 将 t2 的 MODE 字段设置为 Sv39
    sfence.vma zero, zero # 刷新页表
    csrw satp, t2               # 写入 satp，启用分页模式

    # 返回到恢复的上下文
    ret
