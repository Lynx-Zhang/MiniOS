    .extern start_kernel
    .section .text.init
    .globl _start
_start:
    # ------------------
    # - your code here -
    la sp, boot_stack_top

    # set stvec = _traps
    la t0, _traps
    csrw stvec, t0
    # sie[stie] = 1
    li t0, 32
    csrr t1, sie
    or t1, t1, t0
    csrw sie, t1
    
    # set time interrupt 
    rdtime t0
    li a0, 0x789688  # a0=rdtime + offset
    add a0, t0, a0
    call sbi_set_timer

    # set sstatus[sie] = 1
    csrsi sstatus, 2 

    call start_kernel
    # ------------------

    .section .bss.stack
    .globl boot_stack
boot_stack:
    .space 4096 # <-- change to your stack size

    .globl boot_stack_top
boot_stack_top: