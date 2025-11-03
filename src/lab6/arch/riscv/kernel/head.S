    .extern start_kernel
    .extern _traps             
    .extern sbi_set_timer  
    .extern mm_init  
    .extern task_init  
    .extern setup_vm  
    .extern setup_vm_final
    .extern virtio_dev_init
    .extern printk
    .section .text.init
    .globl _start
_start:
    # 设置栈指针 sp，指向 boot_stack_top
    la sp, boot_stack_top      # 加载栈顶地址到 sp 寄存器
    # 清除寄存器，确保进入 C 函数前的寄存器状态一致性
    li a0, 0                 
    li a1, 0                   
    li a2, 0                  
    li a3, 0                  

    
    # 开启 sie[STIE] 时钟中断
    csrr t1, sie               # 读取 sie 到 t1
    li t0, (1 << 5)            # STIE 位的值，位于 sie 的第5位
    or t1, t1, t0              # 将 t1 的第 5 位设为 1
    csrw sie, t1               # 写回 sie 寄存器，开启时钟中断
    
    # 设置第一次时钟中断
    rdtime a0                   # 读取当前时间到 a0
    lui t1, %hi(10000000)       # 加载下一次中断时间的高 20 位
    addi t1, t1, %lo(10000000)  # 加载低 12 位
    add a0, a0, t1              # 将下一次中断的触发时间加到 a0
    call sbi_set_timer          # 调用 sbi_set_timer 设置下一个时钟中断

    call setup_vm               # 调用 setup_vm 函数，初始化页表
    call relocate               # 调用 relocate 函数，切换到虚拟地址
    call mm_init               # 调用 mm_init 函数，初始化内存   
    call setup_vm_final         # 调用 setup_vm_final 函数，完成虚拟地址的设置
    call virtio_dev_init        # 调用 virtio_dev_init 函数，初始化 virtio 设备
    call task_init 

    # 更新 stvec，指向虚拟地址空间中的 _traps
    la t0, _traps      # 加载 _traps 的虚拟地址到 t0
    csrw stvec, t0     # 将 t0 写入 stvec，设置新的 trap 处理入口


    # 开启 sstatus[SIE] 中断响应
    csrr t1, sstatus           # 读取 sstatus
    li t0, (1 << 1)            # SIE 位的值，位于 sstatus 的第1位
    or t1, t1, t0              # 将 SIE 设为 1
    # csrw sstatus, t1           # 写回 sstatus

    # 跳转到 start_kernel 函数
    j start_kernel             # 跳转到 start_kernel 函数的入口


    .equ PA2VA_OFFSET, 0xffffffe000000000 - 0x80000000
    .extern early_pgtbl
relocate:
    # 设置 ra = ra + PA2VA_OFFSET
    li t0, PA2VA_OFFSET
    add ra, ra, t0              # 将偏移加到 ra

    # 设置 sp = sp + PA2VA_OFFSET
    add sp, sp, t0              # 将偏移加到 sp

    # 进行地址转换的内存栅栏，确保新的映射生效
    sfence.vma zero, zero

    # 设置 satp 寄存器启用早期页表
    la t0, early_pgtbl          # 加载 early_pgtbl 的地址到 t0
    srli t0, t0, 12             # 将 t0 右移 12 位，得到物理页号 PPN
    li t1, (8 << 60)            # 设置 satp 的 MODE 字段为 Sv39 (8)
    or t0, t0, t1               # 将 t0 的 MODE 字段设置为 Sv39
    csrw satp, t0               # 写入 satp，启用分页模式


    ret                          # 返回到调用点
    
    # 定义 .bss.stack 段用于栈空间
    .section .bss.stack 
    .globl boot_stack
boot_stack:
    .space 4096                # 分配 4KB 的栈空间
    .globl boot_stack_top
boot_stack_top:

.data
msg:
    .string "Realocate!\n"  # 定义要打印的字符串