
../../vmlinux：     文件格式 elf64-littleriscv


Disassembly of section .text:

ffffffe000200000 <_skernel>:
    .extern printk
    .section .text.init
    .globl _start
_start:
    # 设置栈指针 sp，指向 boot_stack_top
    la sp, boot_stack_top      # 加载栈顶地址到 sp 寄存器
ffffffe000200000:	00005117          	auipc	sp,0x5
ffffffe000200004:	00010113          	mv	sp,sp
    # 清除寄存器，确保进入 C 函数前的寄存器状态一致性
    li a0, 0                 
ffffffe000200008:	4501                	li	a0,0
    li a1, 0                   
ffffffe00020000a:	4581                	li	a1,0
    li a2, 0                  
ffffffe00020000c:	4601                	li	a2,0
    li a3, 0                  
ffffffe00020000e:	4681                	li	a3,0

    
    # 开启 sie[STIE] 时钟中断
    csrr t1, sie               # 读取 sie 到 t1
ffffffe000200010:	10402373          	csrr	t1,sie
    li t0, (1 << 5)            # STIE 位的值，位于 sie 的第5位
ffffffe000200014:	02000293          	li	t0,32
    or t1, t1, t0              # 将 t1 的第 5 位设为 1
ffffffe000200018:	00536333          	or	t1,t1,t0
    csrw sie, t1               # 写回 sie 寄存器，开启时钟中断
ffffffe00020001c:	10431073          	csrw	sie,t1
    
    # 设置第一次时钟中断
    rdtime a0                   # 读取当前时间到 a0
ffffffe000200020:	c0102573          	rdtime	a0
    lui t1, %hi(10000000)       # 加载下一次中断时间的高 20 位
ffffffe000200024:	00989337          	lui	t1,0x989
    addi t1, t1, %lo(10000000)  # 加载低 12 位
ffffffe000200028:	68030313          	addi	t1,t1,1664 # 989680 <OPENSBI_SIZE+0x789680>
    add a0, a0, t1              # 将下一次中断的触发时间加到 a0
ffffffe00020002c:	951a                	add	a0,a0,t1
    call sbi_set_timer          # 调用 sbi_set_timer 设置下一个时钟中断
ffffffe00020002e:	0fb000ef          	jal	ra,ffffffe000200928 <sbi_set_timer>

    call setup_vm               # 调用 setup_vm 函数，初始化页表
ffffffe000200032:	337000ef          	jal	ra,ffffffe000200b68 <setup_vm>
    call relocate               # 调用 relocate 函数，切换到虚拟地址
ffffffe000200036:	02e000ef          	jal	ra,ffffffe000200064 <relocate>
    call mm_init               # 调用 mm_init 函数，初始化内存
ffffffe00020003a:	28c000ef          	jal	ra,ffffffe0002002c6 <mm_init>
    call task_init    
ffffffe00020003e:	2dc000ef          	jal	ra,ffffffe00020031a <task_init>
    call setup_vm_final         # 调用 setup_vm_final 函数，完成虚拟地址的设置
ffffffe000200042:	381000ef          	jal	ra,ffffffe000200bc2 <setup_vm_final>

    # 更新 stvec，指向虚拟地址空间中的 _traps
    la t0, _traps      # 加载 _traps 的虚拟地址到 t0
ffffffe000200046:	00000297          	auipc	t0,0x0
ffffffe00020004a:	04a28293          	addi	t0,t0,74 # ffffffe000200090 <_traps>
    csrw stvec, t0     # 将 t0 写入 stvec，设置新的 trap 处理入口
ffffffe00020004e:	10529073          	csrw	stvec,t0


    # 开启 sstatus[SIE] 中断响应
    csrr t1, sstatus           # 读取 sstatus
ffffffe000200052:	10002373          	csrr	t1,sstatus
    li t0, (1 << 1)            # SIE 位的值，位于 sstatus 的第1位
ffffffe000200056:	4289                	li	t0,2
    or t1, t1, t0              # 将 SIE 设为 1
ffffffe000200058:	00536333          	or	t1,t1,t0
    csrw sstatus, t1           # 写回 sstatus
ffffffe00020005c:	10031073          	csrw	sstatus,t1

    # 跳转到 start_kernel 函数
    j start_kernel             # 跳转到 start_kernel 函数的入口
ffffffe000200060:	5f10006f          	j	ffffffe000200e50 <start_kernel>

ffffffe000200064 <relocate>:

    .equ PA2VA_OFFSET, 0xffffffe000000000 - 0x80000000
    .extern early_pgtbl
relocate:
    # 设置 ra = ra + PA2VA_OFFSET
    li t0, PA2VA_OFFSET
ffffffe000200064:	fbf0029b          	addiw	t0,zero,-65
ffffffe000200068:	02fe                	slli	t0,t0,0x1f
    add ra, ra, t0              # 将偏移加到 ra
ffffffe00020006a:	9096                	add	ra,ra,t0

    # 设置 sp = sp + PA2VA_OFFSET
    add sp, sp, t0              # 将偏移加到 sp
ffffffe00020006c:	9116                	add	sp,sp,t0

    # 进行地址转换的内存栅栏，确保新的映射生效
    sfence.vma zero, zero
ffffffe00020006e:	12000073          	sfence.vma

    # 设置 satp 寄存器启用早期页表
    la t0, early_pgtbl          # 加载 early_pgtbl 的地址到 t0
ffffffe000200072:	00006297          	auipc	t0,0x6
ffffffe000200076:	f8e28293          	addi	t0,t0,-114 # ffffffe000206000 <early_pgtbl>
    srli t0, t0, 12             # 将 t0 右移 12 位，得到物理页号 PPN
ffffffe00020007a:	00c2d293          	srli	t0,t0,0xc
    li t1, (8 << 60)            # 设置 satp 的 MODE 字段为 Sv39 (8)
ffffffe00020007e:	fff0031b          	addiw	t1,zero,-1
ffffffe000200082:	137e                	slli	t1,t1,0x3f
    or t0, t0, t1               # 将 t0 的 MODE 字段设置为 Sv39
ffffffe000200084:	0062e2b3          	or	t0,t0,t1
    csrw satp, t0               # 写入 satp，启用分页模式
ffffffe000200088:	18029073          	csrw	satp,t0


    ret                          # 返回到调用点
ffffffe00020008c:	8082                	ret
	...

ffffffe000200090 <_traps>:
    .section .text.entry
    .align 2
    .globl _traps 
_traps:
    # 1. save 32 registers and sepc to stack
    addi sp, sp, -128;
ffffffe000200090:	7119                	addi	sp,sp,-128
    sd ra, 0(sp)
ffffffe000200092:	e006                	sd	ra,0(sp)
    sd t0, 8(sp)
ffffffe000200094:	e416                	sd	t0,8(sp)
    sd t1, 16(sp)
ffffffe000200096:	e81a                	sd	t1,16(sp)
    sd t2, 24(sp)
ffffffe000200098:	ec1e                	sd	t2,24(sp)
    sd a0, 32(sp)
ffffffe00020009a:	f02a                	sd	a0,32(sp)
    sd a1, 40(sp)
ffffffe00020009c:	f42e                	sd	a1,40(sp)
    sd a2, 48(sp)
ffffffe00020009e:	f832                	sd	a2,48(sp)
    sd a3, 56(sp)
ffffffe0002000a0:	fc36                	sd	a3,56(sp)
    sd a4, 64(sp)
ffffffe0002000a2:	e0ba                	sd	a4,64(sp)
    sd a5, 72(sp)
ffffffe0002000a4:	e4be                	sd	a5,72(sp)
    sd a6, 80(sp)
ffffffe0002000a6:	e8c2                	sd	a6,80(sp)
    sd a7, 88(sp)
ffffffe0002000a8:	ecc6                	sd	a7,88(sp)
    sd t3, 96(sp)
ffffffe0002000aa:	f0f2                	sd	t3,96(sp)
    sd t4, 104(sp)
ffffffe0002000ac:	f4f6                	sd	t4,104(sp)
    sd t5, 112(sp)
ffffffe0002000ae:	f8fa                	sd	t5,112(sp)
    sd t6, 120(sp)
ffffffe0002000b0:	fcfe                	sd	t6,120(sp)
    csrr t0, sepc
ffffffe0002000b2:	141022f3          	csrr	t0,sepc
    sd t0, 128(sp)
ffffffe0002000b6:	e116                	sd	t0,128(sp)
    # 2. call trap_handler
    csrr a0, scause
ffffffe0002000b8:	14202573          	csrr	a0,scause
    csrr a1, sepc
ffffffe0002000bc:	141025f3          	csrr	a1,sepc
    call trap_handler
ffffffe0002000c0:	23b000ef          	jal	ra,ffffffe000200afa <trap_handler>
    # 3. restore sepc and 32 registers (x2(sp) should be restore last) from stack
    ld t0, 128(sp)
ffffffe0002000c4:	628a                	ld	t0,128(sp)
    csrw sepc, t0
ffffffe0002000c6:	14129073          	csrw	sepc,t0
    ld ra, 0(sp)
ffffffe0002000ca:	6082                	ld	ra,0(sp)
    ld t0, 8(sp)
ffffffe0002000cc:	62a2                	ld	t0,8(sp)
    ld t1, 16(sp)
ffffffe0002000ce:	6342                	ld	t1,16(sp)
    ld t2, 24(sp)
ffffffe0002000d0:	63e2                	ld	t2,24(sp)
    ld a0, 32(sp)
ffffffe0002000d2:	7502                	ld	a0,32(sp)
    ld a1, 40(sp)
ffffffe0002000d4:	75a2                	ld	a1,40(sp)
    ld a2, 48(sp)
ffffffe0002000d6:	7642                	ld	a2,48(sp)
    ld a3, 56(sp)
ffffffe0002000d8:	76e2                	ld	a3,56(sp)
    ld a4, 64(sp)
ffffffe0002000da:	6706                	ld	a4,64(sp)
    ld a5, 72(sp)
ffffffe0002000dc:	67a6                	ld	a5,72(sp)
    ld a6, 80(sp)
ffffffe0002000de:	6846                	ld	a6,80(sp)
    ld a7, 88(sp)
ffffffe0002000e0:	68e6                	ld	a7,88(sp)
    ld t3, 96(sp)
ffffffe0002000e2:	7e06                	ld	t3,96(sp)
    ld t4, 104(sp)
ffffffe0002000e4:	7ea6                	ld	t4,104(sp)
    ld t5, 112(sp)
ffffffe0002000e6:	7f46                	ld	t5,112(sp)
    ld t6, 120(sp)
ffffffe0002000e8:	7fe6                	ld	t6,120(sp)
    addi sp, sp, 128;
ffffffe0002000ea:	6109                	addi	sp,sp,128
    # 4. return from trap
    sret
ffffffe0002000ec:	10200073          	sret

ffffffe0002000f0 <__dummy>:

    .extern dummy         
    .globl __dummy        
__dummy:
    # 将 dummy 函数的地址加载到 t0 寄存器中
    la t0, dummy          
ffffffe0002000f0:	00000297          	auipc	t0,0x0
ffffffe0002000f4:	5e228293          	addi	t0,t0,1506 # ffffffe0002006d2 <dummy>
    # 将 dummy 函数的地址写入 sepc 寄存器
    csrw sepc, t0         
ffffffe0002000f8:	14129073          	csrw	sepc,t0
    # 从 S 模式中返回到 dummy 函数
    sret                  
ffffffe0002000fc:	10200073          	sret

ffffffe000200100 <__switch_to>:

.globl __switch_to
__switch_to:
    # 使用临时寄存器 t0 和 t1 来保存偏移后的地址
    add t0, a0, 32  # t0 = prev->thread 的地址
ffffffe000200100:	02050293          	addi	t0,a0,32
    add t1, a1, 32  # t1 = next->thread 的地址
ffffffe000200104:	02058313          	addi	t1,a1,32
    
    # 保存 prev 线程的 ra 和 sp
    sd ra, 0(t0)
ffffffe000200108:	0012b023          	sd	ra,0(t0)
    sd sp, 8(t0)
ffffffe00020010c:	0022b423          	sd	sp,8(t0)
    
    # 保存 s0 ~ s11 到 prev->thread.s[0] ~ prev->thread.s[11]
    sd s0, 16(t0)
ffffffe000200110:	0082b823          	sd	s0,16(t0)
    sd s1, 24(t0)
ffffffe000200114:	0092bc23          	sd	s1,24(t0)
    sd s2, 32(t0)
ffffffe000200118:	0322b023          	sd	s2,32(t0)
    sd s3, 40(t0)
ffffffe00020011c:	0332b423          	sd	s3,40(t0)
    sd s4, 48(t0)
ffffffe000200120:	0342b823          	sd	s4,48(t0)
    sd s5, 56(t0)
ffffffe000200124:	0352bc23          	sd	s5,56(t0)
    sd s6, 64(t0)
ffffffe000200128:	0562b023          	sd	s6,64(t0)
    sd s7, 72(t0)
ffffffe00020012c:	0572b423          	sd	s7,72(t0)
    sd s8, 80(t0)
ffffffe000200130:	0582b823          	sd	s8,80(t0)
    sd s9, 88(t0)
ffffffe000200134:	0592bc23          	sd	s9,88(t0)
    sd s10, 96(t0)
ffffffe000200138:	07a2b023          	sd	s10,96(t0)
    sd s11, 104(t0)
ffffffe00020013c:	07b2b423          	sd	s11,104(t0)

    # 恢复 next 线程的上下文 ra 和 sp
    ld ra, 0(t1)
ffffffe000200140:	00033083          	ld	ra,0(t1)
    ld sp, 8(t1)
ffffffe000200144:	00833103          	ld	sp,8(t1)

    # 恢复 s0 ~ s11 从 next->thread.s[0] ~ next->thread.s[11]
    ld s0, 16(t1)
ffffffe000200148:	01033403          	ld	s0,16(t1)
    ld s1, 24(t1)
ffffffe00020014c:	01833483          	ld	s1,24(t1)
    ld s2, 32(t1)
ffffffe000200150:	02033903          	ld	s2,32(t1)
    ld s3, 40(t1)
ffffffe000200154:	02833983          	ld	s3,40(t1)
    ld s4, 48(t1)
ffffffe000200158:	03033a03          	ld	s4,48(t1)
    ld s5, 56(t1)
ffffffe00020015c:	03833a83          	ld	s5,56(t1)
    ld s6, 64(t1)
ffffffe000200160:	04033b03          	ld	s6,64(t1)
    ld s7, 72(t1)
ffffffe000200164:	04833b83          	ld	s7,72(t1)
    ld s8, 80(t1)
ffffffe000200168:	05033c03          	ld	s8,80(t1)
    ld s9, 88(t1)
ffffffe00020016c:	05833c83          	ld	s9,88(t1)
    ld s10, 96(t1)
ffffffe000200170:	06033d03          	ld	s10,96(t1)
    ld s11, 104(t1)
ffffffe000200174:	06833d83          	ld	s11,104(t1)
    
    # 返回到恢复的上下文
    ret
ffffffe000200178:	8082                	ret

ffffffe00020017a <get_cycles>:
#include "printk.h"

// QEMU 中时钟的频率是 10MHz，也就是 1 秒钟相当于 10000000 个时钟周期
uint64_t TIMECLOCK = 10000000;

uint64_t get_cycles(void) {
ffffffe00020017a:	1101                	addi	sp,sp,-32 # ffffffe000204fe0 <_sbss+0xfe0>
ffffffe00020017c:	ec22                	sd	s0,24(sp)
ffffffe00020017e:	1000                	addi	s0,sp,32
    //64位
#if __riscv_xlen == 64
  uint64_t n;
  __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffe000200180:	c01027f3          	rdtime	a5
ffffffe000200184:	fef43423          	sd	a5,-24(s0)
  return n;
ffffffe000200188:	fe843783          	ld	a5,-24(s0)
      "rdtimeh %2\n"
      "bne %0, %2, 1b"
      : "=&r"(hi), "=&r"(lo), "=&r"(tmp));
  return ((uint64_t)hi << 32) | lo;
#endif
}
ffffffe00020018c:	853e                	mv	a0,a5
ffffffe00020018e:	6462                	ld	s0,24(sp)
ffffffe000200190:	6105                	addi	sp,sp,32
ffffffe000200192:	8082                	ret

ffffffe000200194 <clock_set_next_event>:


void clock_set_next_event() {
ffffffe000200194:	1101                	addi	sp,sp,-32
ffffffe000200196:	ec06                	sd	ra,24(sp)
ffffffe000200198:	e822                	sd	s0,16(sp)
ffffffe00020019a:	1000                	addi	s0,sp,32
    //printk("enter clock\n");
    // 获取当前的时钟周期数
    uint64_t next = get_cycles() + TIMECLOCK;
ffffffe00020019c:	fdfff0ef          	jal	ra,ffffffe00020017a <get_cycles>
ffffffe0002001a0:	872a                	mv	a4,a0
ffffffe0002001a2:	00003797          	auipc	a5,0x3
ffffffe0002001a6:	e5e78793          	addi	a5,a5,-418 # ffffffe000203000 <TIMECLOCK>
ffffffe0002001aa:	639c                	ld	a5,0(a5)
ffffffe0002001ac:	97ba                	add	a5,a5,a4
ffffffe0002001ae:	fef43423          	sd	a5,-24(s0)
    // 使用 sbi_set_timer 设置下一个时钟中断事件
    sbi_set_timer(next);
ffffffe0002001b2:	fe843503          	ld	a0,-24(s0)
ffffffe0002001b6:	772000ef          	jal	ra,ffffffe000200928 <sbi_set_timer>
ffffffe0002001ba:	0001                	nop
ffffffe0002001bc:	60e2                	ld	ra,24(sp)
ffffffe0002001be:	6442                	ld	s0,16(sp)
ffffffe0002001c0:	6105                	addi	sp,sp,32
ffffffe0002001c2:	8082                	ret

ffffffe0002001c4 <kalloc>:
struct {
    struct run *freelist; // 空闲内存链表的头指针
} kmem;

// 分配一个空闲的物理页 返回通用指针
void *kalloc() {
ffffffe0002001c4:	1101                	addi	sp,sp,-32
ffffffe0002001c6:	ec06                	sd	ra,24(sp)
ffffffe0002001c8:	e822                	sd	s0,16(sp)
ffffffe0002001ca:	1000                	addi	s0,sp,32
    struct run *r = kmem.freelist;
ffffffe0002001cc:	00005797          	auipc	a5,0x5
ffffffe0002001d0:	e3478793          	addi	a5,a5,-460 # ffffffe000205000 <kmem>
ffffffe0002001d4:	639c                	ld	a5,0(a5)
ffffffe0002001d6:	fef43423          	sd	a5,-24(s0)
    if (r) {
ffffffe0002001da:	fe843783          	ld	a5,-24(s0)
ffffffe0002001de:	c385                	beqz	a5,ffffffe0002001fe <kalloc+0x3a>
        kmem.freelist = r->next;
ffffffe0002001e0:	fe843783          	ld	a5,-24(s0)
ffffffe0002001e4:	6398                	ld	a4,0(a5)
ffffffe0002001e6:	00005797          	auipc	a5,0x5
ffffffe0002001ea:	e1a78793          	addi	a5,a5,-486 # ffffffe000205000 <kmem>
ffffffe0002001ee:	e398                	sd	a4,0(a5)
        memset((void *)r, 0, PGSIZE);  // 清零已分配的内存
ffffffe0002001f0:	6605                	lui	a2,0x1
ffffffe0002001f2:	4581                	li	a1,0
ffffffe0002001f4:	fe843503          	ld	a0,-24(s0)
ffffffe0002001f8:	1bd010ef          	jal	ra,ffffffe000201bb4 <memset>
ffffffe0002001fc:	a039                	j	ffffffe00020020a <kalloc+0x46>
        //printk("kalloc allocated memory at address: %p\n", r); // 打印分配的地址
    } else {
        printk("kalloc failed: no memory available\n");
ffffffe0002001fe:	00002517          	auipc	a0,0x2
ffffffe000200202:	e0250513          	addi	a0,a0,-510 # ffffffe000202000 <_srodata>
ffffffe000200206:	0e1010ef          	jal	ra,ffffffe000201ae6 <printk>
    }
    return (void *)r;
ffffffe00020020a:	fe843783          	ld	a5,-24(s0)
}
ffffffe00020020e:	853e                	mv	a0,a5
ffffffe000200210:	60e2                	ld	ra,24(sp)
ffffffe000200212:	6442                	ld	s0,16(sp)
ffffffe000200214:	6105                	addi	sp,sp,32
ffffffe000200216:	8082                	ret

ffffffe000200218 <kfree>:


// 释放一个物理页，将其加入空闲链表中
void kfree(void *addr) {
ffffffe000200218:	7179                	addi	sp,sp,-48
ffffffe00020021a:	f406                	sd	ra,40(sp)
ffffffe00020021c:	f022                	sd	s0,32(sp)
ffffffe00020021e:	1800                	addi	s0,sp,48
ffffffe000200220:	fca43c23          	sd	a0,-40(s0)
    struct run *r;

    // 对地址进行对齐，确保 addr 是 PGSIZE 对齐的地址
    *(uintptr_t *)&addr = (uintptr_t)addr & ~(PGSIZE - 1);
ffffffe000200224:	fd843783          	ld	a5,-40(s0)
ffffffe000200228:	86be                	mv	a3,a5
ffffffe00020022a:	fd840793          	addi	a5,s0,-40
ffffffe00020022e:	777d                	lui	a4,0xfffff
ffffffe000200230:	8f75                	and	a4,a4,a3
ffffffe000200232:	e398                	sd	a4,0(a5)

    // 将该页的内存清零
    memset(addr, 0x0, (uint64_t)PGSIZE);
ffffffe000200234:	fd843783          	ld	a5,-40(s0)
ffffffe000200238:	6605                	lui	a2,0x1
ffffffe00020023a:	4581                	li	a1,0
ffffffe00020023c:	853e                	mv	a0,a5
ffffffe00020023e:	177010ef          	jal	ra,ffffffe000201bb4 <memset>

    // 将释放的内存页转换为 run 结构体，并加入到空闲链表中
    r = (struct run *)addr;
ffffffe000200242:	fd843783          	ld	a5,-40(s0)
ffffffe000200246:	fef43423          	sd	a5,-24(s0)
    r->next = kmem.freelist;
ffffffe00020024a:	00005797          	auipc	a5,0x5
ffffffe00020024e:	db678793          	addi	a5,a5,-586 # ffffffe000205000 <kmem>
ffffffe000200252:	6398                	ld	a4,0(a5)
ffffffe000200254:	fe843783          	ld	a5,-24(s0)
ffffffe000200258:	e398                	sd	a4,0(a5)
    kmem.freelist = r;
ffffffe00020025a:	00005797          	auipc	a5,0x5
ffffffe00020025e:	da678793          	addi	a5,a5,-602 # ffffffe000205000 <kmem>
ffffffe000200262:	fe843703          	ld	a4,-24(s0)
ffffffe000200266:	e398                	sd	a4,0(a5)

    return;
ffffffe000200268:	0001                	nop
}
ffffffe00020026a:	70a2                	ld	ra,40(sp)
ffffffe00020026c:	7402                	ld	s0,32(sp)
ffffffe00020026e:	6145                	addi	sp,sp,48
ffffffe000200270:	8082                	ret

ffffffe000200272 <kfreerange>:

// 将指定的内存范围 [start, end] 内的所有物理页都释放
void kfreerange(char *start, char *end) {
ffffffe000200272:	7179                	addi	sp,sp,-48
ffffffe000200274:	f406                	sd	ra,40(sp)
ffffffe000200276:	f022                	sd	s0,32(sp)
ffffffe000200278:	1800                	addi	s0,sp,48
ffffffe00020027a:	fca43c23          	sd	a0,-40(s0)
ffffffe00020027e:	fcb43823          	sd	a1,-48(s0)
    // 对 start 地址进行向上页对齐操作
    char *addr = (char *)PGROUNDUP((uintptr_t)start);
ffffffe000200282:	fd843703          	ld	a4,-40(s0)
ffffffe000200286:	6785                	lui	a5,0x1
ffffffe000200288:	17fd                	addi	a5,a5,-1 # fff <PGSIZE-0x1>
ffffffe00020028a:	973e                	add	a4,a4,a5
ffffffe00020028c:	77fd                	lui	a5,0xfffff
ffffffe00020028e:	8ff9                	and	a5,a5,a4
ffffffe000200290:	fef43423          	sd	a5,-24(s0)
    // 遍历每个页，释放内存
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe000200294:	a819                	j	ffffffe0002002aa <kfreerange+0x38>
        kfree((void *)addr);
ffffffe000200296:	fe843503          	ld	a0,-24(s0)
ffffffe00020029a:	f7fff0ef          	jal	ra,ffffffe000200218 <kfree>
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe00020029e:	fe843703          	ld	a4,-24(s0)
ffffffe0002002a2:	6785                	lui	a5,0x1
ffffffe0002002a4:	97ba                	add	a5,a5,a4
ffffffe0002002a6:	fef43423          	sd	a5,-24(s0)
ffffffe0002002aa:	fe843703          	ld	a4,-24(s0)
ffffffe0002002ae:	6785                	lui	a5,0x1
ffffffe0002002b0:	973e                	add	a4,a4,a5
ffffffe0002002b2:	fd043783          	ld	a5,-48(s0)
ffffffe0002002b6:	fee7f0e3          	bgeu	a5,a4,ffffffe000200296 <kfreerange+0x24>
    }
}
ffffffe0002002ba:	0001                	nop
ffffffe0002002bc:	0001                	nop
ffffffe0002002be:	70a2                	ld	ra,40(sp)
ffffffe0002002c0:	7402                	ld	s0,32(sp)
ffffffe0002002c2:	6145                	addi	sp,sp,48
ffffffe0002002c4:	8082                	ret

ffffffe0002002c6 <mm_init>:

// 初始化内存管理
void mm_init(void) {
ffffffe0002002c6:	1101                	addi	sp,sp,-32
ffffffe0002002c8:	ec06                	sd	ra,24(sp)
ffffffe0002002ca:	e822                	sd	s0,16(sp)
ffffffe0002002cc:	1000                	addi	s0,sp,32
    char *end = (char *)((uintptr_t)PHY_END + PA2VA_OFFSET);
ffffffe0002002ce:	c0100793          	li	a5,-1023
ffffffe0002002d2:	07ee                	slli	a5,a5,0x1b
ffffffe0002002d4:	fef43423          	sd	a5,-24(s0)
    // 释放从内核结束 (_ekernel) 到物理内存结束的虚拟地址范围
    //打印_ekernel的值
    printk("mm_init: _ekernel = %x,&_ekernel = %p\n", _ekernel,&_ekernel);
ffffffe0002002d8:	00008617          	auipc	a2,0x8
ffffffe0002002dc:	d2860613          	addi	a2,a2,-728 # ffffffe000208000 <_ebss>
ffffffe0002002e0:	00008597          	auipc	a1,0x8
ffffffe0002002e4:	d2058593          	addi	a1,a1,-736 # ffffffe000208000 <_ebss>
ffffffe0002002e8:	00002517          	auipc	a0,0x2
ffffffe0002002ec:	d4050513          	addi	a0,a0,-704 # ffffffe000202028 <_srodata+0x28>
ffffffe0002002f0:	7f6010ef          	jal	ra,ffffffe000201ae6 <printk>
    kfreerange((char *)(uintptr_t)_ekernel , end);
ffffffe0002002f4:	fe843583          	ld	a1,-24(s0)
ffffffe0002002f8:	00008517          	auipc	a0,0x8
ffffffe0002002fc:	d0850513          	addi	a0,a0,-760 # ffffffe000208000 <_ebss>
ffffffe000200300:	f73ff0ef          	jal	ra,ffffffe000200272 <kfreerange>
    // 打印初始化完成的消息
    printk("...mm_init done!\n");
ffffffe000200304:	00002517          	auipc	a0,0x2
ffffffe000200308:	d4c50513          	addi	a0,a0,-692 # ffffffe000202050 <_srodata+0x50>
ffffffe00020030c:	7da010ef          	jal	ra,ffffffe000201ae6 <printk>
}
ffffffe000200310:	0001                	nop
ffffffe000200312:	60e2                	ld	ra,24(sp)
ffffffe000200314:	6442                	ld	s0,16(sp)
ffffffe000200316:	6105                	addi	sp,sp,32
ffffffe000200318:	8082                	ret

ffffffe00020031a <task_init>:

struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此

void task_init(void) {
ffffffe00020031a:	1101                	addi	sp,sp,-32
ffffffe00020031c:	ec06                	sd	ra,24(sp)
ffffffe00020031e:	e822                	sd	s0,16(sp)
ffffffe000200320:	1000                	addi	s0,sp,32
    srand(2024);
ffffffe000200322:	7e800513          	li	a0,2024
ffffffe000200326:	021010ef          	jal	ra,ffffffe000201b46 <srand>
    // 1. 调用 kalloc() 为 idle 分配一个物理页
    idle=(struct task_struct *)kalloc();
ffffffe00020032a:	e9bff0ef          	jal	ra,ffffffe0002001c4 <kalloc>
ffffffe00020032e:	872a                	mv	a4,a0
ffffffe000200330:	00005797          	auipc	a5,0x5
ffffffe000200334:	cd878793          	addi	a5,a5,-808 # ffffffe000205008 <idle>
ffffffe000200338:	e398                	sd	a4,0(a5)
    // 2. 设置 state 为 TASK_RUNNING;
    idle->state = TASK_RUNNING;
ffffffe00020033a:	00005797          	auipc	a5,0x5
ffffffe00020033e:	cce78793          	addi	a5,a5,-818 # ffffffe000205008 <idle>
ffffffe000200342:	639c                	ld	a5,0(a5)
ffffffe000200344:	0007b023          	sd	zero,0(a5)
    // 3. 由于 idle 不参与调度，可以将其 counter / priority 设置为 0
    idle->counter = 0;
ffffffe000200348:	00005797          	auipc	a5,0x5
ffffffe00020034c:	cc078793          	addi	a5,a5,-832 # ffffffe000205008 <idle>
ffffffe000200350:	639c                	ld	a5,0(a5)
ffffffe000200352:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
ffffffe000200356:	00005797          	auipc	a5,0x5
ffffffe00020035a:	cb278793          	addi	a5,a5,-846 # ffffffe000205008 <idle>
ffffffe00020035e:	639c                	ld	a5,0(a5)
ffffffe000200360:	0007b823          	sd	zero,16(a5)
    // 4. 设置 idle 的 pid 为 0
    idle->pid = 0;
ffffffe000200364:	00005797          	auipc	a5,0x5
ffffffe000200368:	ca478793          	addi	a5,a5,-860 # ffffffe000205008 <idle>
ffffffe00020036c:	639c                	ld	a5,0(a5)
ffffffe00020036e:	0007bc23          	sd	zero,24(a5)
    // 5. 将 current 和 task[0] 指向 idle
    current = idle;
ffffffe000200372:	00005797          	auipc	a5,0x5
ffffffe000200376:	c9678793          	addi	a5,a5,-874 # ffffffe000205008 <idle>
ffffffe00020037a:	6398                	ld	a4,0(a5)
ffffffe00020037c:	00005797          	auipc	a5,0x5
ffffffe000200380:	c9478793          	addi	a5,a5,-876 # ffffffe000205010 <current>
ffffffe000200384:	e398                	sd	a4,0(a5)
    task[0] = idle;
ffffffe000200386:	00005797          	auipc	a5,0x5
ffffffe00020038a:	c8278793          	addi	a5,a5,-894 # ffffffe000205008 <idle>
ffffffe00020038e:	6398                	ld	a4,0(a5)
ffffffe000200390:	00005797          	auipc	a5,0x5
ffffffe000200394:	c9878793          	addi	a5,a5,-872 # ffffffe000205028 <task>
ffffffe000200398:	e398                	sd	a4,0(a5)
    //     - counter  = 0;
    //     - priority = rand() 产生的随机数（控制范围在 [PRIORITY_MIN, PRIORITY_MAX] 之间）
    // 3. 为 task[1] ~ task[NR_TASKS - 1] 设置 thread_struct 中的 ra 和 sp
    //     - ra 设置为 __dummy（见 4.2.2）的地址
    //     - sp 设置为该线程申请的物理页的高地址
    for(int i = 1; i < NR_TASKS; i++) {
ffffffe00020039a:	4785                	li	a5,1
ffffffe00020039c:	fef42623          	sw	a5,-20(s0)
ffffffe0002003a0:	a8f1                	j	ffffffe00020047c <task_init+0x162>
        task[i] = (struct task_struct *)kalloc();
ffffffe0002003a2:	e23ff0ef          	jal	ra,ffffffe0002001c4 <kalloc>
ffffffe0002003a6:	86aa                	mv	a3,a0
ffffffe0002003a8:	00005717          	auipc	a4,0x5
ffffffe0002003ac:	c8070713          	addi	a4,a4,-896 # ffffffe000205028 <task>
ffffffe0002003b0:	fec42783          	lw	a5,-20(s0)
ffffffe0002003b4:	078e                	slli	a5,a5,0x3
ffffffe0002003b6:	97ba                	add	a5,a5,a4
ffffffe0002003b8:	e394                	sd	a3,0(a5)
        task[i]->state = TASK_RUNNING;
ffffffe0002003ba:	00005717          	auipc	a4,0x5
ffffffe0002003be:	c6e70713          	addi	a4,a4,-914 # ffffffe000205028 <task>
ffffffe0002003c2:	fec42783          	lw	a5,-20(s0)
ffffffe0002003c6:	078e                	slli	a5,a5,0x3
ffffffe0002003c8:	97ba                	add	a5,a5,a4
ffffffe0002003ca:	639c                	ld	a5,0(a5)
ffffffe0002003cc:	0007b023          	sd	zero,0(a5)
        task[i]->counter = 0;
ffffffe0002003d0:	00005717          	auipc	a4,0x5
ffffffe0002003d4:	c5870713          	addi	a4,a4,-936 # ffffffe000205028 <task>
ffffffe0002003d8:	fec42783          	lw	a5,-20(s0)
ffffffe0002003dc:	078e                	slli	a5,a5,0x3
ffffffe0002003de:	97ba                	add	a5,a5,a4
ffffffe0002003e0:	639c                	ld	a5,0(a5)
ffffffe0002003e2:	0007b423          	sd	zero,8(a5)
        //printk("task[%d] counter: %d\n", i, task[i]->counter);
        task[i]->priority = rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe0002003e6:	78c010ef          	jal	ra,ffffffe000201b72 <rand>
ffffffe0002003ea:	87aa                	mv	a5,a0
ffffffe0002003ec:	873e                	mv	a4,a5
ffffffe0002003ee:	47a9                	li	a5,10
ffffffe0002003f0:	02f767bb          	remw	a5,a4,a5
ffffffe0002003f4:	2781                	sext.w	a5,a5
ffffffe0002003f6:	2785                	addiw	a5,a5,1
ffffffe0002003f8:	0007869b          	sext.w	a3,a5
ffffffe0002003fc:	00005717          	auipc	a4,0x5
ffffffe000200400:	c2c70713          	addi	a4,a4,-980 # ffffffe000205028 <task>
ffffffe000200404:	fec42783          	lw	a5,-20(s0)
ffffffe000200408:	078e                	slli	a5,a5,0x3
ffffffe00020040a:	97ba                	add	a5,a5,a4
ffffffe00020040c:	639c                	ld	a5,0(a5)
ffffffe00020040e:	8736                	mv	a4,a3
ffffffe000200410:	eb98                	sd	a4,16(a5)
        task[i]->pid = i;
ffffffe000200412:	00005717          	auipc	a4,0x5
ffffffe000200416:	c1670713          	addi	a4,a4,-1002 # ffffffe000205028 <task>
ffffffe00020041a:	fec42783          	lw	a5,-20(s0)
ffffffe00020041e:	078e                	slli	a5,a5,0x3
ffffffe000200420:	97ba                	add	a5,a5,a4
ffffffe000200422:	639c                	ld	a5,0(a5)
ffffffe000200424:	fec42703          	lw	a4,-20(s0)
ffffffe000200428:	ef98                	sd	a4,24(a5)
        //printk("task[%d] priority: %d\n", i, task[i]->priority);
        task[i]->thread.ra = (uint64_t)&__dummy;
ffffffe00020042a:	00005717          	auipc	a4,0x5
ffffffe00020042e:	bfe70713          	addi	a4,a4,-1026 # ffffffe000205028 <task>
ffffffe000200432:	fec42783          	lw	a5,-20(s0)
ffffffe000200436:	078e                	slli	a5,a5,0x3
ffffffe000200438:	97ba                	add	a5,a5,a4
ffffffe00020043a:	639c                	ld	a5,0(a5)
ffffffe00020043c:	00000717          	auipc	a4,0x0
ffffffe000200440:	cb470713          	addi	a4,a4,-844 # ffffffe0002000f0 <__dummy>
ffffffe000200444:	f398                	sd	a4,32(a5)
        //Log("task[%d] ra: %p\n", i, task[i]->thread.ra);
        task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
ffffffe000200446:	00005717          	auipc	a4,0x5
ffffffe00020044a:	be270713          	addi	a4,a4,-1054 # ffffffe000205028 <task>
ffffffe00020044e:	fec42783          	lw	a5,-20(s0)
ffffffe000200452:	078e                	slli	a5,a5,0x3
ffffffe000200454:	97ba                	add	a5,a5,a4
ffffffe000200456:	639c                	ld	a5,0(a5)
ffffffe000200458:	86be                	mv	a3,a5
ffffffe00020045a:	00005717          	auipc	a4,0x5
ffffffe00020045e:	bce70713          	addi	a4,a4,-1074 # ffffffe000205028 <task>
ffffffe000200462:	fec42783          	lw	a5,-20(s0)
ffffffe000200466:	078e                	slli	a5,a5,0x3
ffffffe000200468:	97ba                	add	a5,a5,a4
ffffffe00020046a:	639c                	ld	a5,0(a5)
ffffffe00020046c:	6705                	lui	a4,0x1
ffffffe00020046e:	9736                	add	a4,a4,a3
ffffffe000200470:	f798                	sd	a4,40(a5)
    for(int i = 1; i < NR_TASKS; i++) {
ffffffe000200472:	fec42783          	lw	a5,-20(s0)
ffffffe000200476:	2785                	addiw	a5,a5,1
ffffffe000200478:	fef42623          	sw	a5,-20(s0)
ffffffe00020047c:	fec42783          	lw	a5,-20(s0)
ffffffe000200480:	0007871b          	sext.w	a4,a5
ffffffe000200484:	4791                	li	a5,4
ffffffe000200486:	f0e7dee3          	bge	a5,a4,ffffffe0002003a2 <task_init+0x88>
        //Log("task[%d] sp: %p\n", i, task[i]->thread.sp);
    }

    printk("...task_init done!\n");
ffffffe00020048a:	00002517          	auipc	a0,0x2
ffffffe00020048e:	bde50513          	addi	a0,a0,-1058 # ffffffe000202068 <_srodata+0x68>
ffffffe000200492:	654010ef          	jal	ra,ffffffe000201ae6 <printk>
}
ffffffe000200496:	0001                	nop
ffffffe000200498:	60e2                	ld	ra,24(sp)
ffffffe00020049a:	6442                	ld	s0,16(sp)
ffffffe00020049c:	6105                	addi	sp,sp,32
ffffffe00020049e:	8082                	ret

ffffffe0002004a0 <switch_to>:

extern void __switch_to(struct task_struct *prev, struct task_struct *next);
void switch_to(struct task_struct *next) {
ffffffe0002004a0:	7179                	addi	sp,sp,-48
ffffffe0002004a2:	f406                	sd	ra,40(sp)
ffffffe0002004a4:	f022                	sd	s0,32(sp)
ffffffe0002004a6:	1800                	addi	s0,sp,48
ffffffe0002004a8:	fca43c23          	sd	a0,-40(s0)
    // 打印当前线程和下一个线程的 PID
    //printk("current: %d, next: %d\n", current->pid, next->pid);
    if (next != current) { // 如果下一个线程和当前线程不同
ffffffe0002004ac:	00005797          	auipc	a5,0x5
ffffffe0002004b0:	b6478793          	addi	a5,a5,-1180 # ffffffe000205010 <current>
ffffffe0002004b4:	639c                	ld	a5,0(a5)
ffffffe0002004b6:	fd843703          	ld	a4,-40(s0)
ffffffe0002004ba:	06f70063          	beq	a4,a5,ffffffe00020051a <switch_to+0x7a>
        //printk("enter switch_to\n");
        struct task_struct *prev = current; // 记录当前线程
ffffffe0002004be:	00005797          	auipc	a5,0x5
ffffffe0002004c2:	b5278793          	addi	a5,a5,-1198 # ffffffe000205010 <current>
ffffffe0002004c6:	639c                	ld	a5,0(a5)
ffffffe0002004c8:	fef43423          	sd	a5,-24(s0)
        current = next; // 切换 current 到下一个线程
ffffffe0002004cc:	00005797          	auipc	a5,0x5
ffffffe0002004d0:	b4478793          	addi	a5,a5,-1212 # ffffffe000205010 <current>
ffffffe0002004d4:	fd843703          	ld	a4,-40(s0)
ffffffe0002004d8:	e398                	sd	a4,0(a5)
         printk("switch to [PID = %d PRIORITY = %d COUNTER = %d]\n", current->pid, current->priority, current->counter);
ffffffe0002004da:	00005797          	auipc	a5,0x5
ffffffe0002004de:	b3678793          	addi	a5,a5,-1226 # ffffffe000205010 <current>
ffffffe0002004e2:	639c                	ld	a5,0(a5)
ffffffe0002004e4:	6f98                	ld	a4,24(a5)
ffffffe0002004e6:	00005797          	auipc	a5,0x5
ffffffe0002004ea:	b2a78793          	addi	a5,a5,-1238 # ffffffe000205010 <current>
ffffffe0002004ee:	639c                	ld	a5,0(a5)
ffffffe0002004f0:	6b90                	ld	a2,16(a5)
ffffffe0002004f2:	00005797          	auipc	a5,0x5
ffffffe0002004f6:	b1e78793          	addi	a5,a5,-1250 # ffffffe000205010 <current>
ffffffe0002004fa:	639c                	ld	a5,0(a5)
ffffffe0002004fc:	679c                	ld	a5,8(a5)
ffffffe0002004fe:	86be                	mv	a3,a5
ffffffe000200500:	85ba                	mv	a1,a4
ffffffe000200502:	00002517          	auipc	a0,0x2
ffffffe000200506:	b7e50513          	addi	a0,a0,-1154 # ffffffe000202080 <_srodata+0x80>
ffffffe00020050a:	5dc010ef          	jal	ra,ffffffe000201ae6 <printk>
        __switch_to(prev, next); // 调用汇编实现的上下文切换  
ffffffe00020050e:	fd843583          	ld	a1,-40(s0)
ffffffe000200512:	fe843503          	ld	a0,-24(s0)
ffffffe000200516:	bebff0ef          	jal	ra,ffffffe000200100 <__switch_to>
        //printk("quit from _switch_to\n");
    }
}
ffffffe00020051a:	0001                	nop
ffffffe00020051c:	70a2                	ld	ra,40(sp)
ffffffe00020051e:	7402                	ld	s0,32(sp)
ffffffe000200520:	6145                	addi	sp,sp,48
ffffffe000200522:	8082                	ret

ffffffe000200524 <do_timer>:

// 1. 如果当前线程是 idle 线程或当前线程时间片耗尽则直接进行调度
// 2. 否则对当前线程的运行剩余时间减 1，若剩余时间仍然大于 0 则直接返回，否则进行调度
void do_timer() {
ffffffe000200524:	1141                	addi	sp,sp,-16
ffffffe000200526:	e406                	sd	ra,8(sp)
ffffffe000200528:	e022                	sd	s0,0(sp)
ffffffe00020052a:	0800                	addi	s0,sp,16
    //printk("enter do_timer current counter: %d\n", current->counter);
    // 打印当前线程的状态
    //printk("current thread: %d, idle thread: %d\n", current->pid, idle->pid);
    if (current == idle || current->counter == 0) {
ffffffe00020052c:	00005797          	auipc	a5,0x5
ffffffe000200530:	ae478793          	addi	a5,a5,-1308 # ffffffe000205010 <current>
ffffffe000200534:	6398                	ld	a4,0(a5)
ffffffe000200536:	00005797          	auipc	a5,0x5
ffffffe00020053a:	ad278793          	addi	a5,a5,-1326 # ffffffe000205008 <idle>
ffffffe00020053e:	639c                	ld	a5,0(a5)
ffffffe000200540:	00f70963          	beq	a4,a5,ffffffe000200552 <do_timer+0x2e>
ffffffe000200544:	00005797          	auipc	a5,0x5
ffffffe000200548:	acc78793          	addi	a5,a5,-1332 # ffffffe000205010 <current>
ffffffe00020054c:	639c                	ld	a5,0(a5)
ffffffe00020054e:	679c                	ld	a5,8(a5)
ffffffe000200550:	e781                	bnez	a5,ffffffe000200558 <do_timer+0x34>
        //printk("Counter reached zero or less; calling schedule.\n");
        schedule();
ffffffe000200552:	034000ef          	jal	ra,ffffffe000200586 <schedule>
ffffffe000200556:	a025                	j	ffffffe00020057e <do_timer+0x5a>
    } else {
        current->counter--;
ffffffe000200558:	00005797          	auipc	a5,0x5
ffffffe00020055c:	ab878793          	addi	a5,a5,-1352 # ffffffe000205010 <current>
ffffffe000200560:	639c                	ld	a5,0(a5)
ffffffe000200562:	6798                	ld	a4,8(a5)
ffffffe000200564:	177d                	addi	a4,a4,-1 # fff <PGSIZE-0x1>
ffffffe000200566:	e798                	sd	a4,8(a5)
        //printk("Counter after decrement: %d\n", current->counter);
        if( current->counter > 0) return;
ffffffe000200568:	00005797          	auipc	a5,0x5
ffffffe00020056c:	aa878793          	addi	a5,a5,-1368 # ffffffe000205010 <current>
ffffffe000200570:	639c                	ld	a5,0(a5)
ffffffe000200572:	679c                	ld	a5,8(a5)
ffffffe000200574:	e781                	bnez	a5,ffffffe00020057c <do_timer+0x58>
        else{
            schedule();
ffffffe000200576:	010000ef          	jal	ra,ffffffe000200586 <schedule>
ffffffe00020057a:	a011                	j	ffffffe00020057e <do_timer+0x5a>
        if( current->counter > 0) return;
ffffffe00020057c:	0001                	nop
        }
    }
}
ffffffe00020057e:	60a2                	ld	ra,8(sp)
ffffffe000200580:	6402                	ld	s0,0(sp)
ffffffe000200582:	0141                	addi	sp,sp,16
ffffffe000200584:	8082                	ret

ffffffe000200586 <schedule>:
如果所有线程 counter 都为 0，则令所有线程 counter = priority
即优先级越高，运行的时间越长，且越先运行
设置完后需要重新进行调度
最后通过 switch_to 切换到下一个线程
*/
void schedule() {
ffffffe000200586:	7179                	addi	sp,sp,-48
ffffffe000200588:	f406                	sd	ra,40(sp)
ffffffe00020058a:	f022                	sd	s0,32(sp)
ffffffe00020058c:	1800                	addi	s0,sp,48
    //printk("enter schedual\n");
    int max = 0;
ffffffe00020058e:	fe042623          	sw	zero,-20(s0)
    int flag = 0;
ffffffe000200592:	fe042423          	sw	zero,-24(s0)
    for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200596:	4785                	li	a5,1
ffffffe000200598:	fef42223          	sw	a5,-28(s0)
ffffffe00020059c:	a081                	j	ffffffe0002005dc <schedule+0x56>
        if (task[i]->counter > task[max]->counter) {
ffffffe00020059e:	00005717          	auipc	a4,0x5
ffffffe0002005a2:	a8a70713          	addi	a4,a4,-1398 # ffffffe000205028 <task>
ffffffe0002005a6:	fe442783          	lw	a5,-28(s0)
ffffffe0002005aa:	078e                	slli	a5,a5,0x3
ffffffe0002005ac:	97ba                	add	a5,a5,a4
ffffffe0002005ae:	639c                	ld	a5,0(a5)
ffffffe0002005b0:	6798                	ld	a4,8(a5)
ffffffe0002005b2:	00005697          	auipc	a3,0x5
ffffffe0002005b6:	a7668693          	addi	a3,a3,-1418 # ffffffe000205028 <task>
ffffffe0002005ba:	fec42783          	lw	a5,-20(s0)
ffffffe0002005be:	078e                	slli	a5,a5,0x3
ffffffe0002005c0:	97b6                	add	a5,a5,a3
ffffffe0002005c2:	639c                	ld	a5,0(a5)
ffffffe0002005c4:	679c                	ld	a5,8(a5)
ffffffe0002005c6:	00e7f663          	bgeu	a5,a4,ffffffe0002005d2 <schedule+0x4c>
            max = i;
ffffffe0002005ca:	fe442783          	lw	a5,-28(s0)
ffffffe0002005ce:	fef42623          	sw	a5,-20(s0)
    for (int i = 1; i < NR_TASKS; i++) {
ffffffe0002005d2:	fe442783          	lw	a5,-28(s0)
ffffffe0002005d6:	2785                	addiw	a5,a5,1
ffffffe0002005d8:	fef42223          	sw	a5,-28(s0)
ffffffe0002005dc:	fe442783          	lw	a5,-28(s0)
ffffffe0002005e0:	0007871b          	sext.w	a4,a5
ffffffe0002005e4:	4791                	li	a5,4
ffffffe0002005e6:	fae7dce3          	bge	a5,a4,ffffffe00020059e <schedule+0x18>
        }
    }
    if (task[max]->counter == 0) {
ffffffe0002005ea:	00005717          	auipc	a4,0x5
ffffffe0002005ee:	a3e70713          	addi	a4,a4,-1474 # ffffffe000205028 <task>
ffffffe0002005f2:	fec42783          	lw	a5,-20(s0)
ffffffe0002005f6:	078e                	slli	a5,a5,0x3
ffffffe0002005f8:	97ba                	add	a5,a5,a4
ffffffe0002005fa:	639c                	ld	a5,0(a5)
ffffffe0002005fc:	679c                	ld	a5,8(a5)
ffffffe0002005fe:	eba1                	bnez	a5,ffffffe00020064e <schedule+0xc8>
        for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200600:	4785                	li	a5,1
ffffffe000200602:	fef42023          	sw	a5,-32(s0)
ffffffe000200606:	a815                	j	ffffffe00020063a <schedule+0xb4>
            task[i]->counter = task[i]->priority;
ffffffe000200608:	00005717          	auipc	a4,0x5
ffffffe00020060c:	a2070713          	addi	a4,a4,-1504 # ffffffe000205028 <task>
ffffffe000200610:	fe042783          	lw	a5,-32(s0)
ffffffe000200614:	078e                	slli	a5,a5,0x3
ffffffe000200616:	97ba                	add	a5,a5,a4
ffffffe000200618:	6398                	ld	a4,0(a5)
ffffffe00020061a:	00005697          	auipc	a3,0x5
ffffffe00020061e:	a0e68693          	addi	a3,a3,-1522 # ffffffe000205028 <task>
ffffffe000200622:	fe042783          	lw	a5,-32(s0)
ffffffe000200626:	078e                	slli	a5,a5,0x3
ffffffe000200628:	97b6                	add	a5,a5,a3
ffffffe00020062a:	639c                	ld	a5,0(a5)
ffffffe00020062c:	6b18                	ld	a4,16(a4)
ffffffe00020062e:	e798                	sd	a4,8(a5)
        for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200630:	fe042783          	lw	a5,-32(s0)
ffffffe000200634:	2785                	addiw	a5,a5,1
ffffffe000200636:	fef42023          	sw	a5,-32(s0)
ffffffe00020063a:	fe042783          	lw	a5,-32(s0)
ffffffe00020063e:	0007871b          	sext.w	a4,a5
ffffffe000200642:	4791                	li	a5,4
ffffffe000200644:	fce7d2e3          	bge	a5,a4,ffffffe000200608 <schedule+0x82>
        }
        flag=1;
ffffffe000200648:	4785                	li	a5,1
ffffffe00020064a:	fef42423          	sw	a5,-24(s0)
    }
    //重新选择 counter 最大的线程运行
    if(flag==1){
ffffffe00020064e:	fe842783          	lw	a5,-24(s0)
ffffffe000200652:	0007871b          	sext.w	a4,a5
ffffffe000200656:	4785                	li	a5,1
ffffffe000200658:	04f71c63          	bne	a4,a5,ffffffe0002006b0 <schedule+0x12a>
        for(int i = 1; i < NR_TASKS; i++) {
ffffffe00020065c:	4785                	li	a5,1
ffffffe00020065e:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200662:	a081                	j	ffffffe0002006a2 <schedule+0x11c>
            if (task[i]->counter > task[max]->counter) {
ffffffe000200664:	00005717          	auipc	a4,0x5
ffffffe000200668:	9c470713          	addi	a4,a4,-1596 # ffffffe000205028 <task>
ffffffe00020066c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200670:	078e                	slli	a5,a5,0x3
ffffffe000200672:	97ba                	add	a5,a5,a4
ffffffe000200674:	639c                	ld	a5,0(a5)
ffffffe000200676:	6798                	ld	a4,8(a5)
ffffffe000200678:	00005697          	auipc	a3,0x5
ffffffe00020067c:	9b068693          	addi	a3,a3,-1616 # ffffffe000205028 <task>
ffffffe000200680:	fec42783          	lw	a5,-20(s0)
ffffffe000200684:	078e                	slli	a5,a5,0x3
ffffffe000200686:	97b6                	add	a5,a5,a3
ffffffe000200688:	639c                	ld	a5,0(a5)
ffffffe00020068a:	679c                	ld	a5,8(a5)
ffffffe00020068c:	00e7f663          	bgeu	a5,a4,ffffffe000200698 <schedule+0x112>
                max = i;
ffffffe000200690:	fdc42783          	lw	a5,-36(s0)
ffffffe000200694:	fef42623          	sw	a5,-20(s0)
        for(int i = 1; i < NR_TASKS; i++) {
ffffffe000200698:	fdc42783          	lw	a5,-36(s0)
ffffffe00020069c:	2785                	addiw	a5,a5,1
ffffffe00020069e:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002006a2:	fdc42783          	lw	a5,-36(s0)
ffffffe0002006a6:	0007871b          	sext.w	a4,a5
ffffffe0002006aa:	4791                	li	a5,4
ffffffe0002006ac:	fae7dce3          	bge	a5,a4,ffffffe000200664 <schedule+0xde>
            }
        }
    }
    switch_to(task[max]);
ffffffe0002006b0:	00005717          	auipc	a4,0x5
ffffffe0002006b4:	97870713          	addi	a4,a4,-1672 # ffffffe000205028 <task>
ffffffe0002006b8:	fec42783          	lw	a5,-20(s0)
ffffffe0002006bc:	078e                	slli	a5,a5,0x3
ffffffe0002006be:	97ba                	add	a5,a5,a4
ffffffe0002006c0:	639c                	ld	a5,0(a5)
ffffffe0002006c2:	853e                	mv	a0,a5
ffffffe0002006c4:	dddff0ef          	jal	ra,ffffffe0002004a0 <switch_to>
}
ffffffe0002006c8:	0001                	nop
ffffffe0002006ca:	70a2                	ld	ra,40(sp)
ffffffe0002006cc:	7402                	ld	s0,32(sp)
ffffffe0002006ce:	6145                	addi	sp,sp,48
ffffffe0002006d0:	8082                	ret

ffffffe0002006d2 <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
ffffffe0002006d2:	7179                	addi	sp,sp,-48
ffffffe0002006d4:	f406                	sd	ra,40(sp)
ffffffe0002006d6:	f022                	sd	s0,32(sp)
ffffffe0002006d8:	1800                	addi	s0,sp,48
    uint64_t MOD = 1000000007;          // 定义一个大素数，用于局部变量的取模操作
ffffffe0002006da:	3b9ad7b7          	lui	a5,0x3b9ad
ffffffe0002006de:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <PHY_SIZE+0x339aca07>
ffffffe0002006e2:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;    // 定义一个自动递增的局部变量，用于计数
ffffffe0002006e6:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;              // 上次检测到的 counter 值，初始化为 -1
ffffffe0002006ea:	57fd                	li	a5,-1
ffffffe0002006ec:	fef42223          	sw	a5,-28(s0)
    // 进入无限循环，模拟线程持续运行
    while (1) {
        // 如果上次的 counter 值是 -1（表示初次进入）或者当前线程的 counter 值与上次不同，且 counter 大于 0
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe0002006f0:	fe442783          	lw	a5,-28(s0)
ffffffe0002006f4:	0007871b          	sext.w	a4,a5
ffffffe0002006f8:	57fd                	li	a5,-1
ffffffe0002006fa:	00f70c63          	beq	a4,a5,ffffffe000200712 <dummy+0x40>
ffffffe0002006fe:	00005797          	auipc	a5,0x5
ffffffe000200702:	91278793          	addi	a5,a5,-1774 # ffffffe000205010 <current>
ffffffe000200706:	639c                	ld	a5,0(a5)
ffffffe000200708:	6798                	ld	a4,8(a5)
ffffffe00020070a:	fe442783          	lw	a5,-28(s0)
ffffffe00020070e:	fef701e3          	beq	a4,a5,ffffffe0002006f0 <dummy+0x1e>
ffffffe000200712:	00005797          	auipc	a5,0x5
ffffffe000200716:	8fe78793          	addi	a5,a5,-1794 # ffffffe000205010 <current>
ffffffe00020071a:	639c                	ld	a5,0(a5)
ffffffe00020071c:	679c                	ld	a5,8(a5)
ffffffe00020071e:	dbe9                	beqz	a5,ffffffe0002006f0 <dummy+0x1e>
            //打印lastcounter
            //Log("last counter: %d\n", last_counter);
            // 如果当前线程的 counter 值为 1，即将被调度切换
            if (current->counter == 1) {
ffffffe000200720:	00005797          	auipc	a5,0x5
ffffffe000200724:	8f078793          	addi	a5,a5,-1808 # ffffffe000205010 <current>
ffffffe000200728:	639c                	ld	a5,0(a5)
ffffffe00020072a:	6798                	ld	a4,8(a5)
ffffffe00020072c:	4785                	li	a5,1
ffffffe00020072e:	00f71a63          	bne	a4,a5,ffffffe000200742 <dummy+0x70>
                --(current->counter);   // 强制将 counter 值减为 0
ffffffe000200732:	00005797          	auipc	a5,0x5
ffffffe000200736:	8de78793          	addi	a5,a5,-1826 # ffffffe000205010 <current>
ffffffe00020073a:	639c                	ld	a5,0(a5)
ffffffe00020073c:	6798                	ld	a4,8(a5)
ffffffe00020073e:	177d                	addi	a4,a4,-1
ffffffe000200740:	e798                	sd	a4,8(a5)
            }
            // 更新 last_counter 的值为当前线程的 counter
            last_counter = current->counter;
ffffffe000200742:	00005797          	auipc	a5,0x5
ffffffe000200746:	8ce78793          	addi	a5,a5,-1842 # ffffffe000205010 <current>
ffffffe00020074a:	639c                	ld	a5,0(a5)
ffffffe00020074c:	679c                	ld	a5,8(a5)
ffffffe00020074e:	fef42223          	sw	a5,-28(s0)
            // 增加局部变量 auto_inc_local_var，并对 MOD 取模以防止溢出
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
ffffffe000200752:	fe843783          	ld	a5,-24(s0)
ffffffe000200756:	00178713          	addi	a4,a5,1
ffffffe00020075a:	fd843783          	ld	a5,-40(s0)
ffffffe00020075e:	02f777b3          	remu	a5,a4,a5
ffffffe000200762:	fef43423          	sd	a5,-24(s0)
            // 打印当前线程的 PID 和 auto_inc_local_var 的值
            printk("[PID = %d] is running. auto_inc_local_var = %d current counter = %d\n", current->pid, auto_inc_local_var, current->counter);
ffffffe000200766:	00005797          	auipc	a5,0x5
ffffffe00020076a:	8aa78793          	addi	a5,a5,-1878 # ffffffe000205010 <current>
ffffffe00020076e:	639c                	ld	a5,0(a5)
ffffffe000200770:	6f98                	ld	a4,24(a5)
ffffffe000200772:	00005797          	auipc	a5,0x5
ffffffe000200776:	89e78793          	addi	a5,a5,-1890 # ffffffe000205010 <current>
ffffffe00020077a:	639c                	ld	a5,0(a5)
ffffffe00020077c:	679c                	ld	a5,8(a5)
ffffffe00020077e:	86be                	mv	a3,a5
ffffffe000200780:	fe843603          	ld	a2,-24(s0)
ffffffe000200784:	85ba                	mv	a1,a4
ffffffe000200786:	00002517          	auipc	a0,0x2
ffffffe00020078a:	93250513          	addi	a0,a0,-1742 # ffffffe0002020b8 <_srodata+0xb8>
ffffffe00020078e:	358010ef          	jal	ra,ffffffe000201ae6 <printk>
            #if TEST_SCHED
            // 如果宏 TEST_SCHED 定义，则执行下面的调度测试逻辑
            tasks_output[tasks_output_index++] = current->pid + '0';   // 将当前线程的 PID 以字符形式记录到 tasks_output 数组中
ffffffe000200792:	00005797          	auipc	a5,0x5
ffffffe000200796:	87e78793          	addi	a5,a5,-1922 # ffffffe000205010 <current>
ffffffe00020079a:	639c                	ld	a5,0(a5)
ffffffe00020079c:	6f9c                	ld	a5,24(a5)
ffffffe00020079e:	0ff7f713          	zext.b	a4,a5
ffffffe0002007a2:	00005797          	auipc	a5,0x5
ffffffe0002007a6:	87678793          	addi	a5,a5,-1930 # ffffffe000205018 <tasks_output_index>
ffffffe0002007aa:	439c                	lw	a5,0(a5)
ffffffe0002007ac:	0017869b          	addiw	a3,a5,1
ffffffe0002007b0:	0006861b          	sext.w	a2,a3
ffffffe0002007b4:	00005697          	auipc	a3,0x5
ffffffe0002007b8:	86468693          	addi	a3,a3,-1948 # ffffffe000205018 <tasks_output_index>
ffffffe0002007bc:	c290                	sw	a2,0(a3)
ffffffe0002007be:	0307071b          	addiw	a4,a4,48
ffffffe0002007c2:	0ff77713          	zext.b	a4,a4
ffffffe0002007c6:	00005697          	auipc	a3,0x5
ffffffe0002007ca:	88a68693          	addi	a3,a3,-1910 # ffffffe000205050 <tasks_output>
ffffffe0002007ce:	97b6                	add	a5,a5,a3
ffffffe0002007d0:	00e78023          	sb	a4,0(a5)
            // 如果输出缓冲区已满
            if (tasks_output_index == MAX_OUTPUT) {
ffffffe0002007d4:	00005797          	auipc	a5,0x5
ffffffe0002007d8:	84478793          	addi	a5,a5,-1980 # ffffffe000205018 <tasks_output_index>
ffffffe0002007dc:	439c                	lw	a5,0(a5)
ffffffe0002007de:	873e                	mv	a4,a5
ffffffe0002007e0:	02800793          	li	a5,40
ffffffe0002007e4:	f0f716e3          	bne	a4,a5,ffffffe0002006f0 <dummy+0x1e>
                // 遍历整个缓冲区，与预期输出 expected_output 进行比较
                for (int i = 0; i < MAX_OUTPUT; ++i) {
ffffffe0002007e8:	fe042023          	sw	zero,-32(s0)
ffffffe0002007ec:	a88d                	j	ffffffe00020085e <dummy+0x18c>
                    if (tasks_output[i] != expected_output[i]) {   // 如果有一个字符不匹配，打印测试失败信息
ffffffe0002007ee:	00005717          	auipc	a4,0x5
ffffffe0002007f2:	86270713          	addi	a4,a4,-1950 # ffffffe000205050 <tasks_output>
ffffffe0002007f6:	fe042783          	lw	a5,-32(s0)
ffffffe0002007fa:	97ba                	add	a5,a5,a4
ffffffe0002007fc:	0007c683          	lbu	a3,0(a5)
ffffffe000200800:	00003717          	auipc	a4,0x3
ffffffe000200804:	81870713          	addi	a4,a4,-2024 # ffffffe000203018 <expected_output>
ffffffe000200808:	fe042783          	lw	a5,-32(s0)
ffffffe00020080c:	97ba                	add	a5,a5,a4
ffffffe00020080e:	0007c783          	lbu	a5,0(a5)
ffffffe000200812:	8736                	mv	a4,a3
ffffffe000200814:	04f70063          	beq	a4,a5,ffffffe000200854 <dummy+0x182>
                        printk("\033[31mTest failed!\033[0m\n");
ffffffe000200818:	00002517          	auipc	a0,0x2
ffffffe00020081c:	8e850513          	addi	a0,a0,-1816 # ffffffe000202100 <_srodata+0x100>
ffffffe000200820:	2c6010ef          	jal	ra,ffffffe000201ae6 <printk>
                        printk("\033[31m    Expected: %s\033[0m\n", expected_output);
ffffffe000200824:	00002597          	auipc	a1,0x2
ffffffe000200828:	7f458593          	addi	a1,a1,2036 # ffffffe000203018 <expected_output>
ffffffe00020082c:	00002517          	auipc	a0,0x2
ffffffe000200830:	8ec50513          	addi	a0,a0,-1812 # ffffffe000202118 <_srodata+0x118>
ffffffe000200834:	2b2010ef          	jal	ra,ffffffe000201ae6 <printk>
                        printk("\033[31m    Got:      %s\033[0m\n", tasks_output);
ffffffe000200838:	00005597          	auipc	a1,0x5
ffffffe00020083c:	81858593          	addi	a1,a1,-2024 # ffffffe000205050 <tasks_output>
ffffffe000200840:	00002517          	auipc	a0,0x2
ffffffe000200844:	8f850513          	addi	a0,a0,-1800 # ffffffe000202138 <_srodata+0x138>
ffffffe000200848:	29e010ef          	jal	ra,ffffffe000201ae6 <printk>
                        // 测试失败，调用 sbi_system_reset 函数进行系统关机或重启
                        sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
ffffffe00020084c:	4581                	li	a1,0
ffffffe00020084e:	4501                	li	a0,0
ffffffe000200850:	246000ef          	jal	ra,ffffffe000200a96 <sbi_system_reset>
                for (int i = 0; i < MAX_OUTPUT; ++i) {
ffffffe000200854:	fe042783          	lw	a5,-32(s0)
ffffffe000200858:	2785                	addiw	a5,a5,1
ffffffe00020085a:	fef42023          	sw	a5,-32(s0)
ffffffe00020085e:	fe042783          	lw	a5,-32(s0)
ffffffe000200862:	0007871b          	sext.w	a4,a5
ffffffe000200866:	02700793          	li	a5,39
ffffffe00020086a:	f8e7d2e3          	bge	a5,a4,ffffffe0002007ee <dummy+0x11c>
                    }
                }
                // 如果所有输出匹配，打印测试通过信息
                printk("\033[32mTest passed!\033[0m\n");
ffffffe00020086e:	00002517          	auipc	a0,0x2
ffffffe000200872:	8ea50513          	addi	a0,a0,-1814 # ffffffe000202158 <_srodata+0x158>
ffffffe000200876:	270010ef          	jal	ra,ffffffe000201ae6 <printk>
                printk("\033[32m    Output: %s\033[0m\n", expected_output);
ffffffe00020087a:	00002597          	auipc	a1,0x2
ffffffe00020087e:	79e58593          	addi	a1,a1,1950 # ffffffe000203018 <expected_output>
ffffffe000200882:	00002517          	auipc	a0,0x2
ffffffe000200886:	8ee50513          	addi	a0,a0,-1810 # ffffffe000202170 <_srodata+0x170>
ffffffe00020088a:	25c010ef          	jal	ra,ffffffe000201ae6 <printk>
                // 测试通过，调用 sbi_system_reset 函数进行系统关机或重启
                sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
ffffffe00020088e:	4581                	li	a1,0
ffffffe000200890:	4501                	li	a0,0
ffffffe000200892:	204000ef          	jal	ra,ffffffe000200a96 <sbi_system_reset>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe000200896:	bda9                	j	ffffffe0002006f0 <dummy+0x1e>

ffffffe000200898 <sbi_ecall>:
#include "sbi.h"
#include "printk.h"

struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5) {
ffffffe000200898:	7159                	addi	sp,sp,-112
ffffffe00020089a:	f4a2                	sd	s0,104(sp)
ffffffe00020089c:	1880                	addi	s0,sp,112
ffffffe00020089e:	fca43423          	sd	a0,-56(s0)
ffffffe0002008a2:	fcb43023          	sd	a1,-64(s0)
ffffffe0002008a6:	fac43c23          	sd	a2,-72(s0)
ffffffe0002008aa:	fad43823          	sd	a3,-80(s0)
ffffffe0002008ae:	fae43423          	sd	a4,-88(s0)
ffffffe0002008b2:	faf43023          	sd	a5,-96(s0)
ffffffe0002008b6:	f9043c23          	sd	a6,-104(s0)
ffffffe0002008ba:	f9143823          	sd	a7,-112(s0)
    struct sbiret ret;
    __asm__ volatile (
ffffffe0002008be:	fc843783          	ld	a5,-56(s0)
ffffffe0002008c2:	fc043703          	ld	a4,-64(s0)
ffffffe0002008c6:	fb843683          	ld	a3,-72(s0)
ffffffe0002008ca:	fb043603          	ld	a2,-80(s0)
ffffffe0002008ce:	fa843583          	ld	a1,-88(s0)
ffffffe0002008d2:	fa043503          	ld	a0,-96(s0)
ffffffe0002008d6:	f9843803          	ld	a6,-104(s0)
ffffffe0002008da:	f9043883          	ld	a7,-112(s0)
ffffffe0002008de:	88be                	mv	a7,a5
ffffffe0002008e0:	883a                	mv	a6,a4
ffffffe0002008e2:	8536                	mv	a0,a3
ffffffe0002008e4:	85b2                	mv	a1,a2
ffffffe0002008e6:	862e                	mv	a2,a1
ffffffe0002008e8:	86aa                	mv	a3,a0
ffffffe0002008ea:	8742                	mv	a4,a6
ffffffe0002008ec:	87c6                	mv	a5,a7
ffffffe0002008ee:	00000073          	ecall
ffffffe0002008f2:	872a                	mv	a4,a0
ffffffe0002008f4:	87ae                	mv	a5,a1
ffffffe0002008f6:	fce43823          	sd	a4,-48(s0)
ffffffe0002008fa:	fcf43c23          	sd	a5,-40(s0)
          [arg0] "r" (arg0), [arg1] "r" (arg1), 
          [arg2] "r" (arg2), [arg3] "r" (arg3), 
          [arg4] "r" (arg4), [arg5] "r" (arg5)
        : "memory"                // 内存可能被修改
    );
    return ret;
ffffffe0002008fe:	fd043783          	ld	a5,-48(s0)
ffffffe000200902:	fef43023          	sd	a5,-32(s0)
ffffffe000200906:	fd843783          	ld	a5,-40(s0)
ffffffe00020090a:	fef43423          	sd	a5,-24(s0)
ffffffe00020090e:	fe043703          	ld	a4,-32(s0)
ffffffe000200912:	fe843783          	ld	a5,-24(s0)
ffffffe000200916:	833a                	mv	t1,a4
ffffffe000200918:	83be                	mv	t2,a5
ffffffe00020091a:	871a                	mv	a4,t1
ffffffe00020091c:	879e                	mv	a5,t2
}
ffffffe00020091e:	853a                	mv	a0,a4
ffffffe000200920:	85be                	mv	a1,a5
ffffffe000200922:	7426                	ld	s0,104(sp)
ffffffe000200924:	6165                	addi	sp,sp,112
ffffffe000200926:	8082                	ret

ffffffe000200928 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value) {
ffffffe000200928:	7139                	addi	sp,sp,-64
ffffffe00020092a:	fc06                	sd	ra,56(sp)
ffffffe00020092c:	f822                	sd	s0,48(sp)
ffffffe00020092e:	f44a                	sd	s2,40(sp)
ffffffe000200930:	f04e                	sd	s3,32(sp)
ffffffe000200932:	0080                	addi	s0,sp,64
ffffffe000200934:	fca43423          	sd	a0,-56(s0)
    //打印时间
    //printk("sbi_set_timer: %lu\n", stime_value);
    return sbi_ecall(0x54494D45, 0, stime_value, 0, 0, 0, 0, 0);
ffffffe000200938:	4881                	li	a7,0
ffffffe00020093a:	4801                	li	a6,0
ffffffe00020093c:	4781                	li	a5,0
ffffffe00020093e:	4701                	li	a4,0
ffffffe000200940:	4681                	li	a3,0
ffffffe000200942:	fc843603          	ld	a2,-56(s0)
ffffffe000200946:	4581                	li	a1,0
ffffffe000200948:	54495537          	lui	a0,0x54495
ffffffe00020094c:	d4550513          	addi	a0,a0,-699 # 54494d45 <PHY_SIZE+0x4c494d45>
ffffffe000200950:	f49ff0ef          	jal	ra,ffffffe000200898 <sbi_ecall>
ffffffe000200954:	872a                	mv	a4,a0
ffffffe000200956:	87ae                	mv	a5,a1
ffffffe000200958:	fce43823          	sd	a4,-48(s0)
ffffffe00020095c:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200960:	fd043703          	ld	a4,-48(s0)
ffffffe000200964:	fd843783          	ld	a5,-40(s0)
ffffffe000200968:	893a                	mv	s2,a4
ffffffe00020096a:	89be                	mv	s3,a5
ffffffe00020096c:	874a                	mv	a4,s2
ffffffe00020096e:	87ce                	mv	a5,s3
}
ffffffe000200970:	853a                	mv	a0,a4
ffffffe000200972:	85be                	mv	a1,a5
ffffffe000200974:	70e2                	ld	ra,56(sp)
ffffffe000200976:	7442                	ld	s0,48(sp)
ffffffe000200978:	7922                	ld	s2,40(sp)
ffffffe00020097a:	7982                	ld	s3,32(sp)
ffffffe00020097c:	6121                	addi	sp,sp,64
ffffffe00020097e:	8082                	ret

ffffffe000200980 <sbi_debug_console_write>:

struct sbiret sbi_debug_console_write(uint64_t data, uint64_t length) {
ffffffe000200980:	7139                	addi	sp,sp,-64
ffffffe000200982:	fc06                	sd	ra,56(sp)
ffffffe000200984:	f822                	sd	s0,48(sp)
ffffffe000200986:	f44a                	sd	s2,40(sp)
ffffffe000200988:	f04e                	sd	s3,32(sp)
ffffffe00020098a:	0080                	addi	s0,sp,64
ffffffe00020098c:	fca43423          	sd	a0,-56(s0)
ffffffe000200990:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(0x4442434E, 0, data, length, 0, 0, 0, 0);
ffffffe000200994:	4881                	li	a7,0
ffffffe000200996:	4801                	li	a6,0
ffffffe000200998:	4781                	li	a5,0
ffffffe00020099a:	4701                	li	a4,0
ffffffe00020099c:	fc043683          	ld	a3,-64(s0)
ffffffe0002009a0:	fc843603          	ld	a2,-56(s0)
ffffffe0002009a4:	4581                	li	a1,0
ffffffe0002009a6:	44424537          	lui	a0,0x44424
ffffffe0002009aa:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe0002009ae:	eebff0ef          	jal	ra,ffffffe000200898 <sbi_ecall>
ffffffe0002009b2:	872a                	mv	a4,a0
ffffffe0002009b4:	87ae                	mv	a5,a1
ffffffe0002009b6:	fce43823          	sd	a4,-48(s0)
ffffffe0002009ba:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002009be:	fd043703          	ld	a4,-48(s0)
ffffffe0002009c2:	fd843783          	ld	a5,-40(s0)
ffffffe0002009c6:	893a                	mv	s2,a4
ffffffe0002009c8:	89be                	mv	s3,a5
ffffffe0002009ca:	874a                	mv	a4,s2
ffffffe0002009cc:	87ce                	mv	a5,s3
}
ffffffe0002009ce:	853a                	mv	a0,a4
ffffffe0002009d0:	85be                	mv	a1,a5
ffffffe0002009d2:	70e2                	ld	ra,56(sp)
ffffffe0002009d4:	7442                	ld	s0,48(sp)
ffffffe0002009d6:	7922                	ld	s2,40(sp)
ffffffe0002009d8:	7982                	ld	s3,32(sp)
ffffffe0002009da:	6121                	addi	sp,sp,64
ffffffe0002009dc:	8082                	ret

ffffffe0002009de <sbi_debug_console_read>:

struct sbiret sbi_debug_console_read(uint64_t buffer, uint64_t length) {
ffffffe0002009de:	7139                	addi	sp,sp,-64
ffffffe0002009e0:	fc06                	sd	ra,56(sp)
ffffffe0002009e2:	f822                	sd	s0,48(sp)
ffffffe0002009e4:	f44a                	sd	s2,40(sp)
ffffffe0002009e6:	f04e                	sd	s3,32(sp)
ffffffe0002009e8:	0080                	addi	s0,sp,64
ffffffe0002009ea:	fca43423          	sd	a0,-56(s0)
ffffffe0002009ee:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(0x4442434E, 1, buffer, length, 0, 0, 0, 0);
ffffffe0002009f2:	4881                	li	a7,0
ffffffe0002009f4:	4801                	li	a6,0
ffffffe0002009f6:	4781                	li	a5,0
ffffffe0002009f8:	4701                	li	a4,0
ffffffe0002009fa:	fc043683          	ld	a3,-64(s0)
ffffffe0002009fe:	fc843603          	ld	a2,-56(s0)
ffffffe000200a02:	4585                	li	a1,1
ffffffe000200a04:	44424537          	lui	a0,0x44424
ffffffe000200a08:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000200a0c:	e8dff0ef          	jal	ra,ffffffe000200898 <sbi_ecall>
ffffffe000200a10:	872a                	mv	a4,a0
ffffffe000200a12:	87ae                	mv	a5,a1
ffffffe000200a14:	fce43823          	sd	a4,-48(s0)
ffffffe000200a18:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200a1c:	fd043703          	ld	a4,-48(s0)
ffffffe000200a20:	fd843783          	ld	a5,-40(s0)
ffffffe000200a24:	893a                	mv	s2,a4
ffffffe000200a26:	89be                	mv	s3,a5
ffffffe000200a28:	874a                	mv	a4,s2
ffffffe000200a2a:	87ce                	mv	a5,s3
}
ffffffe000200a2c:	853a                	mv	a0,a4
ffffffe000200a2e:	85be                	mv	a1,a5
ffffffe000200a30:	70e2                	ld	ra,56(sp)
ffffffe000200a32:	7442                	ld	s0,48(sp)
ffffffe000200a34:	7922                	ld	s2,40(sp)
ffffffe000200a36:	7982                	ld	s3,32(sp)
ffffffe000200a38:	6121                	addi	sp,sp,64
ffffffe000200a3a:	8082                	ret

ffffffe000200a3c <sbi_debug_console_write_byte>:

struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
ffffffe000200a3c:	7139                	addi	sp,sp,-64
ffffffe000200a3e:	fc06                	sd	ra,56(sp)
ffffffe000200a40:	f822                	sd	s0,48(sp)
ffffffe000200a42:	f44a                	sd	s2,40(sp)
ffffffe000200a44:	f04e                	sd	s3,32(sp)
ffffffe000200a46:	0080                	addi	s0,sp,64
ffffffe000200a48:	87aa                	mv	a5,a0
ffffffe000200a4a:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(0x4442434E, 2, byte, 0, 0, 0, 0, 0);
ffffffe000200a4e:	fcf44603          	lbu	a2,-49(s0)
ffffffe000200a52:	4881                	li	a7,0
ffffffe000200a54:	4801                	li	a6,0
ffffffe000200a56:	4781                	li	a5,0
ffffffe000200a58:	4701                	li	a4,0
ffffffe000200a5a:	4681                	li	a3,0
ffffffe000200a5c:	4589                	li	a1,2
ffffffe000200a5e:	44424537          	lui	a0,0x44424
ffffffe000200a62:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000200a66:	e33ff0ef          	jal	ra,ffffffe000200898 <sbi_ecall>
ffffffe000200a6a:	872a                	mv	a4,a0
ffffffe000200a6c:	87ae                	mv	a5,a1
ffffffe000200a6e:	fce43823          	sd	a4,-48(s0)
ffffffe000200a72:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200a76:	fd043703          	ld	a4,-48(s0)
ffffffe000200a7a:	fd843783          	ld	a5,-40(s0)
ffffffe000200a7e:	893a                	mv	s2,a4
ffffffe000200a80:	89be                	mv	s3,a5
ffffffe000200a82:	874a                	mv	a4,s2
ffffffe000200a84:	87ce                	mv	a5,s3
}
ffffffe000200a86:	853a                	mv	a0,a4
ffffffe000200a88:	85be                	mv	a1,a5
ffffffe000200a8a:	70e2                	ld	ra,56(sp)
ffffffe000200a8c:	7442                	ld	s0,48(sp)
ffffffe000200a8e:	7922                	ld	s2,40(sp)
ffffffe000200a90:	7982                	ld	s3,32(sp)
ffffffe000200a92:	6121                	addi	sp,sp,64
ffffffe000200a94:	8082                	ret

ffffffe000200a96 <sbi_system_reset>:

struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason) {
ffffffe000200a96:	7139                	addi	sp,sp,-64
ffffffe000200a98:	fc06                	sd	ra,56(sp)
ffffffe000200a9a:	f822                	sd	s0,48(sp)
ffffffe000200a9c:	f44a                	sd	s2,40(sp)
ffffffe000200a9e:	f04e                	sd	s3,32(sp)
ffffffe000200aa0:	0080                	addi	s0,sp,64
ffffffe000200aa2:	87aa                	mv	a5,a0
ffffffe000200aa4:	872e                	mv	a4,a1
ffffffe000200aa6:	fcf42623          	sw	a5,-52(s0)
ffffffe000200aaa:	87ba                	mv	a5,a4
ffffffe000200aac:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(0x53525354, 0, reset_type, reset_reason, 0, 0, 0, 0);
ffffffe000200ab0:	fcc46603          	lwu	a2,-52(s0)
ffffffe000200ab4:	fc846683          	lwu	a3,-56(s0)
ffffffe000200ab8:	4881                	li	a7,0
ffffffe000200aba:	4801                	li	a6,0
ffffffe000200abc:	4781                	li	a5,0
ffffffe000200abe:	4701                	li	a4,0
ffffffe000200ac0:	4581                	li	a1,0
ffffffe000200ac2:	53525537          	lui	a0,0x53525
ffffffe000200ac6:	35450513          	addi	a0,a0,852 # 53525354 <PHY_SIZE+0x4b525354>
ffffffe000200aca:	dcfff0ef          	jal	ra,ffffffe000200898 <sbi_ecall>
ffffffe000200ace:	872a                	mv	a4,a0
ffffffe000200ad0:	87ae                	mv	a5,a1
ffffffe000200ad2:	fce43823          	sd	a4,-48(s0)
ffffffe000200ad6:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200ada:	fd043703          	ld	a4,-48(s0)
ffffffe000200ade:	fd843783          	ld	a5,-40(s0)
ffffffe000200ae2:	893a                	mv	s2,a4
ffffffe000200ae4:	89be                	mv	s3,a5
ffffffe000200ae6:	874a                	mv	a4,s2
ffffffe000200ae8:	87ce                	mv	a5,s3
}
ffffffe000200aea:	853a                	mv	a0,a4
ffffffe000200aec:	85be                	mv	a1,a5
ffffffe000200aee:	70e2                	ld	ra,56(sp)
ffffffe000200af0:	7442                	ld	s0,48(sp)
ffffffe000200af2:	7922                	ld	s2,40(sp)
ffffffe000200af4:	7982                	ld	s3,32(sp)
ffffffe000200af6:	6121                	addi	sp,sp,64
ffffffe000200af8:	8082                	ret

ffffffe000200afa <trap_handler>:
#include "stdint.h"
#include "printk.h"
#include "proc.h"

extern void clock_set_next_event(void);
void trap_handler(uint64_t scause, uint64_t sepc) {
ffffffe000200afa:	7179                	addi	sp,sp,-48
ffffffe000200afc:	f406                	sd	ra,40(sp)
ffffffe000200afe:	f022                	sd	s0,32(sp)
ffffffe000200b00:	1800                	addi	s0,sp,48
ffffffe000200b02:	fca43c23          	sd	a0,-40(s0)
ffffffe000200b06:	fcb43823          	sd	a1,-48(s0)
    // 打印出scause和sepc的值
    //printk("\nscause = 0x%lx, sepc = 0x%lx\n", scause, sepc);
    // 判断是否是中断
    if (scause & 0x8000000000000000) {
ffffffe000200b0a:	fd843783          	ld	a5,-40(s0)
ffffffe000200b0e:	0207de63          	bgez	a5,ffffffe000200b4a <trap_handler+0x50>
        // 是中断
        uint64_t interrupt_cause = scause & 0x7FFFFFFFFFFFFFFF; // 获取低位，用于判断中断类型
ffffffe000200b12:	fd843703          	ld	a4,-40(s0)
ffffffe000200b16:	57fd                	li	a5,-1
ffffffe000200b18:	8385                	srli	a5,a5,0x1
ffffffe000200b1a:	8ff9                	and	a5,a5,a4
ffffffe000200b1c:	fef43423          	sd	a5,-24(s0)
        // 判断是否是时钟中断
        if (interrupt_cause == 5) {
ffffffe000200b20:	fe843703          	ld	a4,-24(s0)
ffffffe000200b24:	4795                	li	a5,5
ffffffe000200b26:	00f71763          	bne	a4,a5,ffffffe000200b34 <trap_handler+0x3a>
            //printk("[S] Supervisor Mode Timer Interrupt\n");
            // 设置下一次时钟中断
            clock_set_next_event();
ffffffe000200b2a:	e6aff0ef          	jal	ra,ffffffe000200194 <clock_set_next_event>
            do_timer(); 
ffffffe000200b2e:	9f7ff0ef          	jal	ra,ffffffe000200524 <do_timer>
        }
    } else {
        // 是异常
        printk("Exception occurred: scause = 0x%lx, sepc = 0x%lx\n", scause, sepc);
    }
}
ffffffe000200b32:	a035                	j	ffffffe000200b5e <trap_handler+0x64>
            printk("Unhandled interrupt: scause = 0x%lx, sepc = 0x%lx\n", scause, sepc);
ffffffe000200b34:	fd043603          	ld	a2,-48(s0)
ffffffe000200b38:	fd843583          	ld	a1,-40(s0)
ffffffe000200b3c:	00001517          	auipc	a0,0x1
ffffffe000200b40:	65450513          	addi	a0,a0,1620 # ffffffe000202190 <_srodata+0x190>
ffffffe000200b44:	7a3000ef          	jal	ra,ffffffe000201ae6 <printk>
}
ffffffe000200b48:	a819                	j	ffffffe000200b5e <trap_handler+0x64>
        printk("Exception occurred: scause = 0x%lx, sepc = 0x%lx\n", scause, sepc);
ffffffe000200b4a:	fd043603          	ld	a2,-48(s0)
ffffffe000200b4e:	fd843583          	ld	a1,-40(s0)
ffffffe000200b52:	00001517          	auipc	a0,0x1
ffffffe000200b56:	67650513          	addi	a0,a0,1654 # ffffffe0002021c8 <_srodata+0x1c8>
ffffffe000200b5a:	78d000ef          	jal	ra,ffffffe000201ae6 <printk>
}
ffffffe000200b5e:	0001                	nop
ffffffe000200b60:	70a2                	ld	ra,40(sp)
ffffffe000200b62:	7402                	ld	s0,32(sp)
ffffffe000200b64:	6145                	addi	sp,sp,48
ffffffe000200b66:	8082                	ret

ffffffe000200b68 <setup_vm>:
#include "mm.h"
#include "defs.h"
/* early_pgtbl: 用于 setup_vm 进行 1GiB 的映射 */
uint64_t early_pgtbl[512] __attribute__((__aligned__(0x1000)));

void setup_vm() {
ffffffe000200b68:	1101                	addi	sp,sp,-32
ffffffe000200b6a:	ec22                	sd	s0,24(sp)
ffffffe000200b6c:	1000                	addi	s0,sp,32
     *     中间 9 bit 作为 early_pgtbl 的 index
     *     低 30 bit 作为页内偏移，这里注意到 30 = 9 + 9 + 12，即我们只使用根页表，根页表的每个 entry 都对应 1GiB 的区域
     * 3. Page Table Entry 的权限 V | R | W | X 位设置为 1
    **/
    // 初始化根页表的索引，映射 1GiB 的物理地址到两个虚拟地址
    int index1 = (PHY_START >> 30) & 0x1FF;  // 计算 0x80000000 在根页表的索引位置
ffffffe000200b6e:	4789                	li	a5,2
ffffffe000200b70:	fef42623          	sw	a5,-20(s0)
    int index2 = (VM_START >> 30) & 0x1FF;  // 计算 0xffffffe000000000 在根页表的索引位置
ffffffe000200b74:	18000793          	li	a5,384
ffffffe000200b78:	fef42423          	sw	a5,-24(s0)
    // 设置页表项权限为 V | R | W | X
    uint64_t perm = (1 << 0) | (1 << 1) | (1 << 2) | (1 << 3); // V R W X
ffffffe000200b7c:	47bd                	li	a5,15
ffffffe000200b7e:	fef43023          	sd	a5,-32(s0)
    // 1. 将物理地址映射到相同的虚拟地址
    early_pgtbl[index1] = (PHY_START >> 12 << 10) | perm;  // 设置页表项，启用 V, R, W, X 权限
ffffffe000200b82:	fe043703          	ld	a4,-32(s0)
ffffffe000200b86:	200007b7          	lui	a5,0x20000
ffffffe000200b8a:	8f5d                	or	a4,a4,a5
ffffffe000200b8c:	00005697          	auipc	a3,0x5
ffffffe000200b90:	47468693          	addi	a3,a3,1140 # ffffffe000206000 <early_pgtbl>
ffffffe000200b94:	fec42783          	lw	a5,-20(s0)
ffffffe000200b98:	078e                	slli	a5,a5,0x3
ffffffe000200b9a:	97b6                	add	a5,a5,a3
ffffffe000200b9c:	e398                	sd	a4,0(a5)
    // 2. 将物理地址映射到 direct mapping area
    early_pgtbl[index2] = (PHY_START >> 12 << 10) | perm;  // 映射到虚拟地址 0xffffffe000000000
ffffffe000200b9e:	fe043703          	ld	a4,-32(s0)
ffffffe000200ba2:	200007b7          	lui	a5,0x20000
ffffffe000200ba6:	8f5d                	or	a4,a4,a5
ffffffe000200ba8:	00005697          	auipc	a3,0x5
ffffffe000200bac:	45868693          	addi	a3,a3,1112 # ffffffe000206000 <early_pgtbl>
ffffffe000200bb0:	fe842783          	lw	a5,-24(s0)
ffffffe000200bb4:	078e                	slli	a5,a5,0x3
ffffffe000200bb6:	97b6                	add	a5,a5,a3
ffffffe000200bb8:	e398                	sd	a4,0(a5)
    // Log("setup_vm: early_pgtbl[%d] = %p\n");
}
ffffffe000200bba:	0001                	nop
ffffffe000200bbc:	6462                	ld	s0,24(sp)
ffffffe000200bbe:	6105                	addi	sp,sp,32
ffffffe000200bc0:	8082                	ret

ffffffe000200bc2 <setup_vm_final>:

extern uint64_t _stext, _etext, _srodata, _erodata, _sdata, _edata, _sbss, _ebss,_ekernel;
uint64_t swapper_pg_dir[512] __attribute__((__aligned__(0x1000)));
void setup_vm_final() {
ffffffe000200bc2:	715d                	addi	sp,sp,-80
ffffffe000200bc4:	e486                	sd	ra,72(sp)
ffffffe000200bc6:	e0a2                	sd	s0,64(sp)
ffffffe000200bc8:	0880                	addi	s0,sp,80
    uint64_t perm_xrv = 0b1011; // X|-|R|V
ffffffe000200bca:	47ad                	li	a5,11
ffffffe000200bcc:	fef43423          	sd	a5,-24(s0)
    uint64_t perm_rv = 0b0011;  // -|-|R|V
ffffffe000200bd0:	478d                	li	a5,3
ffffffe000200bd2:	fef43023          	sd	a5,-32(s0)
    uint64_t perm_wrv = 0b0111; // -|W|R|V
ffffffe000200bd6:	479d                	li	a5,7
ffffffe000200bd8:	fcf43c23          	sd	a5,-40(s0)
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_edata - (uint64_t)&_sdata);
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_srodata - (uint64_t)&_stext);
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_sdata - (uint64_t)&_srodata);
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_ekernel - (uint64_t)&_stext);
    // 映射内核文本段（代码段）：只读和可执行
    create_mapping(swapper_pg_dir, (uint64_t)&_stext, 
ffffffe000200bdc:	fffff597          	auipc	a1,0xfffff
ffffffe000200be0:	42458593          	addi	a1,a1,1060 # ffffffe000200000 <_skernel>
        (uint64_t)&_stext - PA2VA_OFFSET, 
ffffffe000200be4:	fffff717          	auipc	a4,0xfffff
ffffffe000200be8:	41c70713          	addi	a4,a4,1052 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir, (uint64_t)&_stext, 
ffffffe000200bec:	04100793          	li	a5,65
ffffffe000200bf0:	07fe                	slli	a5,a5,0x1f
ffffffe000200bf2:	00f70633          	add	a2,a4,a5
        (uint64_t)&_srodata - (uint64_t)&_stext, perm_xrv);
ffffffe000200bf6:	00001717          	auipc	a4,0x1
ffffffe000200bfa:	40a70713          	addi	a4,a4,1034 # ffffffe000202000 <_srodata>
ffffffe000200bfe:	fffff797          	auipc	a5,0xfffff
ffffffe000200c02:	40278793          	addi	a5,a5,1026 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir, (uint64_t)&_stext, 
ffffffe000200c06:	40f707b3          	sub	a5,a4,a5
ffffffe000200c0a:	fe843703          	ld	a4,-24(s0)
ffffffe000200c0e:	86be                	mv	a3,a5
ffffffe000200c10:	00006517          	auipc	a0,0x6
ffffffe000200c14:	3f050513          	addi	a0,a0,1008 # ffffffe000207000 <swapper_pg_dir>
ffffffe000200c18:	0f2000ef          	jal	ra,ffffffe000200d0a <create_mapping>
    // 映射内核只读数据段：只读
    create_mapping(swapper_pg_dir, (uint64_t)&_srodata, 
ffffffe000200c1c:	00001597          	auipc	a1,0x1
ffffffe000200c20:	3e458593          	addi	a1,a1,996 # ffffffe000202000 <_srodata>
        (uint64_t)&_srodata - PA2VA_OFFSET, 
ffffffe000200c24:	00001717          	auipc	a4,0x1
ffffffe000200c28:	3dc70713          	addi	a4,a4,988 # ffffffe000202000 <_srodata>
    create_mapping(swapper_pg_dir, (uint64_t)&_srodata, 
ffffffe000200c2c:	04100793          	li	a5,65
ffffffe000200c30:	07fe                	slli	a5,a5,0x1f
ffffffe000200c32:	00f70633          	add	a2,a4,a5
        (uint64_t)&_sdata - (uint64_t)&_srodata, perm_rv);
ffffffe000200c36:	00002717          	auipc	a4,0x2
ffffffe000200c3a:	3ca70713          	addi	a4,a4,970 # ffffffe000203000 <TIMECLOCK>
ffffffe000200c3e:	00001797          	auipc	a5,0x1
ffffffe000200c42:	3c278793          	addi	a5,a5,962 # ffffffe000202000 <_srodata>
    create_mapping(swapper_pg_dir, (uint64_t)&_srodata, 
ffffffe000200c46:	40f707b3          	sub	a5,a4,a5
ffffffe000200c4a:	fe043703          	ld	a4,-32(s0)
ffffffe000200c4e:	86be                	mv	a3,a5
ffffffe000200c50:	00006517          	auipc	a0,0x6
ffffffe000200c54:	3b050513          	addi	a0,a0,944 # ffffffe000207000 <swapper_pg_dir>
ffffffe000200c58:	0b2000ef          	jal	ra,ffffffe000200d0a <create_mapping>
    // 映射其他内存区域（可读可写）
    uint64_t pa_start = (uint64_t)&_sdata - PA2VA_OFFSET;
ffffffe000200c5c:	00002717          	auipc	a4,0x2
ffffffe000200c60:	3a470713          	addi	a4,a4,932 # ffffffe000203000 <TIMECLOCK>
ffffffe000200c64:	04100793          	li	a5,65
ffffffe000200c68:	07fe                	slli	a5,a5,0x1f
ffffffe000200c6a:	97ba                	add	a5,a5,a4
ffffffe000200c6c:	fcf43823          	sd	a5,-48(s0)
    uint64_t size = PHY_END - pa_start;
ffffffe000200c70:	47c5                	li	a5,17
ffffffe000200c72:	01b79713          	slli	a4,a5,0x1b
ffffffe000200c76:	fd043783          	ld	a5,-48(s0)
ffffffe000200c7a:	40f707b3          	sub	a5,a4,a5
ffffffe000200c7e:	fcf43423          	sd	a5,-56(s0)
    create_mapping(swapper_pg_dir, (uint64_t)&_sdata, 
ffffffe000200c82:	00002797          	auipc	a5,0x2
ffffffe000200c86:	37e78793          	addi	a5,a5,894 # ffffffe000203000 <TIMECLOCK>
ffffffe000200c8a:	fd843703          	ld	a4,-40(s0)
ffffffe000200c8e:	fc843683          	ld	a3,-56(s0)
ffffffe000200c92:	fd043603          	ld	a2,-48(s0)
ffffffe000200c96:	85be                	mv	a1,a5
ffffffe000200c98:	00006517          	auipc	a0,0x6
ffffffe000200c9c:	36850513          	addi	a0,a0,872 # ffffffe000207000 <swapper_pg_dir>
ffffffe000200ca0:	06a000ef          	jal	ra,ffffffe000200d0a <create_mapping>
        pa_start, 
        size, perm_wrv);
    Log("finish create_mapping");
ffffffe000200ca4:	00001697          	auipc	a3,0x1
ffffffe000200ca8:	59468693          	addi	a3,a3,1428 # ffffffe000202238 <__func__.0>
ffffffe000200cac:	03e00613          	li	a2,62
ffffffe000200cb0:	00001597          	auipc	a1,0x1
ffffffe000200cb4:	55058593          	addi	a1,a1,1360 # ffffffe000202200 <_srodata+0x200>
ffffffe000200cb8:	00001517          	auipc	a0,0x1
ffffffe000200cbc:	55050513          	addi	a0,a0,1360 # ffffffe000202208 <_srodata+0x208>
ffffffe000200cc0:	627000ef          	jal	ra,ffffffe000201ae6 <printk>
    // 设置 satp 寄存器，使用 swapper_pg_dir
    uint64_t swapper_pg_dir_pa = ((uint64_t)swapper_pg_dir - PA2VA_OFFSET) >> 12; //设置PPN
ffffffe000200cc4:	00006717          	auipc	a4,0x6
ffffffe000200cc8:	33c70713          	addi	a4,a4,828 # ffffffe000207000 <swapper_pg_dir>
ffffffe000200ccc:	04100793          	li	a5,65
ffffffe000200cd0:	07fe                	slli	a5,a5,0x1f
ffffffe000200cd2:	97ba                	add	a5,a5,a4
ffffffe000200cd4:	83b1                	srli	a5,a5,0xc
ffffffe000200cd6:	fcf43023          	sd	a5,-64(s0)
    uint64_t satp_val = (8ULL << 60) | swapper_pg_dir_pa;//设置mode为SV39
ffffffe000200cda:	fc043703          	ld	a4,-64(s0)
ffffffe000200cde:	57fd                	li	a5,-1
ffffffe000200ce0:	17fe                	slli	a5,a5,0x3f
ffffffe000200ce2:	8fd9                	or	a5,a5,a4
ffffffe000200ce4:	faf43c23          	sd	a5,-72(s0)
    csr_write(satp, satp_val);
ffffffe000200ce8:	fb843783          	ld	a5,-72(s0)
ffffffe000200cec:	faf43823          	sd	a5,-80(s0)
ffffffe000200cf0:	fb043783          	ld	a5,-80(s0)
ffffffe000200cf4:	18079073          	csrw	satp,a5
    // 刷新 TLB 和指令缓存
    asm volatile("sfence.vma zero, zero");
ffffffe000200cf8:	12000073          	sfence.vma
    asm volatile("fence.i");
ffffffe000200cfc:	0000100f          	fence.i
}
ffffffe000200d00:	0001                	nop
ffffffe000200d02:	60a6                	ld	ra,72(sp)
ffffffe000200d04:	6406                	ld	s0,64(sp)
ffffffe000200d06:	6161                	addi	sp,sp,80
ffffffe000200d08:	8082                	ret

ffffffe000200d0a <create_mapping>:
     * perm 为映射的权限（即页表项的低 8 位）
     * 
     * 创建多级页表的时候可以使用 kalloc() 来获取一页作为页表目录
     * 可以使用 V bit 来判断页表项是否存在
    **/
void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
ffffffe000200d0a:	7119                	addi	sp,sp,-128
ffffffe000200d0c:	fc86                	sd	ra,120(sp)
ffffffe000200d0e:	f8a2                	sd	s0,112(sp)
ffffffe000200d10:	0100                	addi	s0,sp,128
ffffffe000200d12:	faa43423          	sd	a0,-88(s0)
ffffffe000200d16:	fab43023          	sd	a1,-96(s0)
ffffffe000200d1a:	f8c43c23          	sd	a2,-104(s0)
ffffffe000200d1e:	f8d43823          	sd	a3,-112(s0)
ffffffe000200d22:	f8e43423          	sd	a4,-120(s0)
    //Log("create_mapping: pgtbl = %x, va = %x, pa = %x, sz = %x, perm = %p\n", pgtbl, va, pa, sz, perm);
    for (uint64_t offset = 0; offset < sz; offset += PGSIZE) {
ffffffe000200d26:	fe043423          	sd	zero,-24(s0)
ffffffe000200d2a:	a239                	j	ffffffe000200e38 <create_mapping+0x12e>
        //打印页面数
        //Log("create_mapping: page = %d\n" ,offset/PGSIZE);
        uint64_t *current_pgtbl = pgtbl;  // 根页表
ffffffe000200d2c:	fa843783          	ld	a5,-88(s0)
ffffffe000200d30:	fef43023          	sd	a5,-32(s0)
        uint64_t vpn[3] = {
            (va >> 12) & 0x1FF,        // VPN[0] 叶子页表index
ffffffe000200d34:	fa043783          	ld	a5,-96(s0)
ffffffe000200d38:	83b1                	srli	a5,a5,0xc
ffffffe000200d3a:	1ff7f793          	andi	a5,a5,511
        uint64_t vpn[3] = {
ffffffe000200d3e:	faf43c23          	sd	a5,-72(s0)
            (va >> 21) & 0x1FF,        // VPN[1] 第二级页表index
ffffffe000200d42:	fa043783          	ld	a5,-96(s0)
ffffffe000200d46:	83d5                	srli	a5,a5,0x15
ffffffe000200d48:	1ff7f793          	andi	a5,a5,511
        uint64_t vpn[3] = {
ffffffe000200d4c:	fcf43023          	sd	a5,-64(s0)
            (va >> 30) & 0x1FF         // VPN[2] 根页表index
ffffffe000200d50:	fa043783          	ld	a5,-96(s0)
ffffffe000200d54:	83f9                	srli	a5,a5,0x1e
ffffffe000200d56:	1ff7f793          	andi	a5,a5,511
        uint64_t vpn[3] = {
ffffffe000200d5a:	fcf43423          	sd	a5,-56(s0)
        };
        for (int level = 2; level > 0; --level) {
ffffffe000200d5e:	4789                	li	a5,2
ffffffe000200d60:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200d64:	a061                	j	ffffffe000200dec <create_mapping+0xe2>
            // 检查当前层级页表项是否有效
            if (!(current_pgtbl[vpn[level]] & 0x1)) {//1为valid位
ffffffe000200d66:	fdc42783          	lw	a5,-36(s0)
ffffffe000200d6a:	078e                	slli	a5,a5,0x3
ffffffe000200d6c:	17c1                	addi	a5,a5,-16
ffffffe000200d6e:	97a2                	add	a5,a5,s0
ffffffe000200d70:	fc87b783          	ld	a5,-56(a5)
ffffffe000200d74:	078e                	slli	a5,a5,0x3
ffffffe000200d76:	fe043703          	ld	a4,-32(s0)
ffffffe000200d7a:	97ba                	add	a5,a5,a4
ffffffe000200d7c:	639c                	ld	a5,0(a5)
ffffffe000200d7e:	8b85                	andi	a5,a5,1
ffffffe000200d80:	ef85                	bnez	a5,ffffffe000200db8 <create_mapping+0xae>
                // 如果无效，分配一个新的页表
                uint64_t *new_table = (uint64_t *)kalloc();
ffffffe000200d82:	c42ff0ef          	jal	ra,ffffffe0002001c4 <kalloc>
ffffffe000200d86:	fca43823          	sd	a0,-48(s0)
                current_pgtbl[vpn[level]] = ((uint64_t)new_table - PA2VA_OFFSET) >> 12 << 10 | 0x1;
ffffffe000200d8a:	fd043703          	ld	a4,-48(s0)
ffffffe000200d8e:	04100793          	li	a5,65
ffffffe000200d92:	07fe                	slli	a5,a5,0x1f
ffffffe000200d94:	97ba                	add	a5,a5,a4
ffffffe000200d96:	83b1                	srli	a5,a5,0xc
ffffffe000200d98:	00a79713          	slli	a4,a5,0xa
ffffffe000200d9c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200da0:	078e                	slli	a5,a5,0x3
ffffffe000200da2:	17c1                	addi	a5,a5,-16
ffffffe000200da4:	97a2                	add	a5,a5,s0
ffffffe000200da6:	fc87b783          	ld	a5,-56(a5)
ffffffe000200daa:	078e                	slli	a5,a5,0x3
ffffffe000200dac:	fe043683          	ld	a3,-32(s0)
ffffffe000200db0:	97b6                	add	a5,a5,a3
ffffffe000200db2:	00176713          	ori	a4,a4,1
ffffffe000200db6:	e398                	sd	a4,0(a5)
            }
            // 将当前指针更新为下一层级页表
            current_pgtbl = (uint64_t *)((current_pgtbl[vpn[level]] >> 10 << 12) + PA2VA_OFFSET);
ffffffe000200db8:	fdc42783          	lw	a5,-36(s0)
ffffffe000200dbc:	078e                	slli	a5,a5,0x3
ffffffe000200dbe:	17c1                	addi	a5,a5,-16
ffffffe000200dc0:	97a2                	add	a5,a5,s0
ffffffe000200dc2:	fc87b783          	ld	a5,-56(a5)
ffffffe000200dc6:	078e                	slli	a5,a5,0x3
ffffffe000200dc8:	fe043703          	ld	a4,-32(s0)
ffffffe000200dcc:	97ba                	add	a5,a5,a4
ffffffe000200dce:	639c                	ld	a5,0(a5)
ffffffe000200dd0:	83a9                	srli	a5,a5,0xa
ffffffe000200dd2:	00c79713          	slli	a4,a5,0xc
ffffffe000200dd6:	fbf00793          	li	a5,-65
ffffffe000200dda:	07fe                	slli	a5,a5,0x1f
ffffffe000200ddc:	97ba                	add	a5,a5,a4
ffffffe000200dde:	fef43023          	sd	a5,-32(s0)
        for (int level = 2; level > 0; --level) {
ffffffe000200de2:	fdc42783          	lw	a5,-36(s0)
ffffffe000200de6:	37fd                	addiw	a5,a5,-1
ffffffe000200de8:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200dec:	fdc42783          	lw	a5,-36(s0)
ffffffe000200df0:	2781                	sext.w	a5,a5
ffffffe000200df2:	f6f04ae3          	bgtz	a5,ffffffe000200d66 <create_mapping+0x5c>
        }
        // 在叶子页表中设置 PTE
        current_pgtbl[vpn[0]] = (pa >> 12 << 10) | perm;
ffffffe000200df6:	f9843783          	ld	a5,-104(s0)
ffffffe000200dfa:	83b1                	srli	a5,a5,0xc
ffffffe000200dfc:	00a79693          	slli	a3,a5,0xa
ffffffe000200e00:	fb843783          	ld	a5,-72(s0)
ffffffe000200e04:	078e                	slli	a5,a5,0x3
ffffffe000200e06:	fe043703          	ld	a4,-32(s0)
ffffffe000200e0a:	97ba                	add	a5,a5,a4
ffffffe000200e0c:	f8843703          	ld	a4,-120(s0)
ffffffe000200e10:	8f55                	or	a4,a4,a3
ffffffe000200e12:	e398                	sd	a4,0(a5)
        // 更新下一页的虚拟地址和物理地址
        va += PGSIZE;
ffffffe000200e14:	fa043703          	ld	a4,-96(s0)
ffffffe000200e18:	6785                	lui	a5,0x1
ffffffe000200e1a:	97ba                	add	a5,a5,a4
ffffffe000200e1c:	faf43023          	sd	a5,-96(s0)
        pa += PGSIZE;
ffffffe000200e20:	f9843703          	ld	a4,-104(s0)
ffffffe000200e24:	6785                	lui	a5,0x1
ffffffe000200e26:	97ba                	add	a5,a5,a4
ffffffe000200e28:	f8f43c23          	sd	a5,-104(s0)
    for (uint64_t offset = 0; offset < sz; offset += PGSIZE) {
ffffffe000200e2c:	fe843703          	ld	a4,-24(s0)
ffffffe000200e30:	6785                	lui	a5,0x1
ffffffe000200e32:	97ba                	add	a5,a5,a4
ffffffe000200e34:	fef43423          	sd	a5,-24(s0)
ffffffe000200e38:	fe843703          	ld	a4,-24(s0)
ffffffe000200e3c:	f9043783          	ld	a5,-112(s0)
ffffffe000200e40:	eef766e3          	bltu	a4,a5,ffffffe000200d2c <create_mapping+0x22>
    }
}
ffffffe000200e44:	0001                	nop
ffffffe000200e46:	0001                	nop
ffffffe000200e48:	70e6                	ld	ra,120(sp)
ffffffe000200e4a:	7446                	ld	s0,112(sp)
ffffffe000200e4c:	6109                	addi	sp,sp,128
ffffffe000200e4e:	8082                	ret

ffffffe000200e50 <start_kernel>:
#include "printk.h"

extern void test();

int start_kernel() {
ffffffe000200e50:	1141                	addi	sp,sp,-16
ffffffe000200e52:	e406                	sd	ra,8(sp)
ffffffe000200e54:	e022                	sd	s0,0(sp)
ffffffe000200e56:	0800                	addi	s0,sp,16
    printk("2024");
ffffffe000200e58:	00001517          	auipc	a0,0x1
ffffffe000200e5c:	3f050513          	addi	a0,a0,1008 # ffffffe000202248 <__func__.0+0x10>
ffffffe000200e60:	487000ef          	jal	ra,ffffffe000201ae6 <printk>
    printk(" ZJU Operating System\n");
ffffffe000200e64:	00001517          	auipc	a0,0x1
ffffffe000200e68:	3ec50513          	addi	a0,a0,1004 # ffffffe000202250 <__func__.0+0x18>
ffffffe000200e6c:	47b000ef          	jal	ra,ffffffe000201ae6 <printk>
    test();
ffffffe000200e70:	010000ef          	jal	ra,ffffffe000200e80 <test>
    return 0;
ffffffe000200e74:	4781                	li	a5,0
}
ffffffe000200e76:	853e                	mv	a0,a5
ffffffe000200e78:	60a2                	ld	ra,8(sp)
ffffffe000200e7a:	6402                	ld	s0,0(sp)
ffffffe000200e7c:	0141                	addi	sp,sp,16
ffffffe000200e7e:	8082                	ret

ffffffe000200e80 <test>:
//     printk("sscratch = 0x%lx\n", sscratch_value);
//     sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
//     __builtin_unreachable();
// }
extern struct task_struct *task[NR_TASKS];
void test() {
ffffffe000200e80:	1101                	addi	sp,sp,-32
ffffffe000200e82:	ec06                	sd	ra,24(sp)
ffffffe000200e84:	e822                	sd	s0,16(sp)
ffffffe000200e86:	1000                	addi	s0,sp,32
    for(int i = 1; i < NR_TASKS; i++) {
ffffffe000200e88:	4785                	li	a5,1
ffffffe000200e8a:	fef42623          	sw	a5,-20(s0)
ffffffe000200e8e:	a899                	j	ffffffe000200ee4 <test+0x64>
        //Log("test\n");

        printk("SET [PID = %d PRIORITY = %d COUNTER = %d]\n", task[i]->pid, task[i]->priority, task[i]->counter);
ffffffe000200e90:	00004717          	auipc	a4,0x4
ffffffe000200e94:	19870713          	addi	a4,a4,408 # ffffffe000205028 <task>
ffffffe000200e98:	fec42783          	lw	a5,-20(s0)
ffffffe000200e9c:	078e                	slli	a5,a5,0x3
ffffffe000200e9e:	97ba                	add	a5,a5,a4
ffffffe000200ea0:	639c                	ld	a5,0(a5)
ffffffe000200ea2:	6f8c                	ld	a1,24(a5)
ffffffe000200ea4:	00004717          	auipc	a4,0x4
ffffffe000200ea8:	18470713          	addi	a4,a4,388 # ffffffe000205028 <task>
ffffffe000200eac:	fec42783          	lw	a5,-20(s0)
ffffffe000200eb0:	078e                	slli	a5,a5,0x3
ffffffe000200eb2:	97ba                	add	a5,a5,a4
ffffffe000200eb4:	639c                	ld	a5,0(a5)
ffffffe000200eb6:	6b90                	ld	a2,16(a5)
ffffffe000200eb8:	00004717          	auipc	a4,0x4
ffffffe000200ebc:	17070713          	addi	a4,a4,368 # ffffffe000205028 <task>
ffffffe000200ec0:	fec42783          	lw	a5,-20(s0)
ffffffe000200ec4:	078e                	slli	a5,a5,0x3
ffffffe000200ec6:	97ba                	add	a5,a5,a4
ffffffe000200ec8:	639c                	ld	a5,0(a5)
ffffffe000200eca:	679c                	ld	a5,8(a5)
ffffffe000200ecc:	86be                	mv	a3,a5
ffffffe000200ece:	00001517          	auipc	a0,0x1
ffffffe000200ed2:	39a50513          	addi	a0,a0,922 # ffffffe000202268 <__func__.0+0x30>
ffffffe000200ed6:	411000ef          	jal	ra,ffffffe000201ae6 <printk>
    for(int i = 1; i < NR_TASKS; i++) {
ffffffe000200eda:	fec42783          	lw	a5,-20(s0)
ffffffe000200ede:	2785                	addiw	a5,a5,1 # 1001 <PGSIZE+0x1>
ffffffe000200ee0:	fef42623          	sw	a5,-20(s0)
ffffffe000200ee4:	fec42783          	lw	a5,-20(s0)
ffffffe000200ee8:	0007871b          	sext.w	a4,a5
ffffffe000200eec:	4791                	li	a5,4
ffffffe000200eee:	fae7d1e3          	bge	a5,a4,ffffffe000200e90 <test+0x10>
    }
    printk("\n");
ffffffe000200ef2:	00001517          	auipc	a0,0x1
ffffffe000200ef6:	3a650513          	addi	a0,a0,934 # ffffffe000202298 <__func__.0+0x60>
ffffffe000200efa:	3ed000ef          	jal	ra,ffffffe000201ae6 <printk>
    while (1);
ffffffe000200efe:	a001                	j	ffffffe000200efe <test+0x7e>

ffffffe000200f00 <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
ffffffe000200f00:	1101                	addi	sp,sp,-32
ffffffe000200f02:	ec06                	sd	ra,24(sp)
ffffffe000200f04:	e822                	sd	s0,16(sp)
ffffffe000200f06:	1000                	addi	s0,sp,32
ffffffe000200f08:	87aa                	mv	a5,a0
ffffffe000200f0a:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
ffffffe000200f0e:	fec42783          	lw	a5,-20(s0)
ffffffe000200f12:	0ff7f793          	zext.b	a5,a5
ffffffe000200f16:	853e                	mv	a0,a5
ffffffe000200f18:	b25ff0ef          	jal	ra,ffffffe000200a3c <sbi_debug_console_write_byte>
    return (char)c;
ffffffe000200f1c:	fec42783          	lw	a5,-20(s0)
ffffffe000200f20:	0ff7f793          	zext.b	a5,a5
ffffffe000200f24:	2781                	sext.w	a5,a5
}
ffffffe000200f26:	853e                	mv	a0,a5
ffffffe000200f28:	60e2                	ld	ra,24(sp)
ffffffe000200f2a:	6442                	ld	s0,16(sp)
ffffffe000200f2c:	6105                	addi	sp,sp,32
ffffffe000200f2e:	8082                	ret

ffffffe000200f30 <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
ffffffe000200f30:	1101                	addi	sp,sp,-32
ffffffe000200f32:	ec22                	sd	s0,24(sp)
ffffffe000200f34:	1000                	addi	s0,sp,32
ffffffe000200f36:	87aa                	mv	a5,a0
ffffffe000200f38:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
ffffffe000200f3c:	fec42783          	lw	a5,-20(s0)
ffffffe000200f40:	0007871b          	sext.w	a4,a5
ffffffe000200f44:	02000793          	li	a5,32
ffffffe000200f48:	02f70063          	beq	a4,a5,ffffffe000200f68 <isspace+0x38>
ffffffe000200f4c:	fec42783          	lw	a5,-20(s0)
ffffffe000200f50:	0007871b          	sext.w	a4,a5
ffffffe000200f54:	47a1                	li	a5,8
ffffffe000200f56:	00e7db63          	bge	a5,a4,ffffffe000200f6c <isspace+0x3c>
ffffffe000200f5a:	fec42783          	lw	a5,-20(s0)
ffffffe000200f5e:	0007871b          	sext.w	a4,a5
ffffffe000200f62:	47b5                	li	a5,13
ffffffe000200f64:	00e7c463          	blt	a5,a4,ffffffe000200f6c <isspace+0x3c>
ffffffe000200f68:	4785                	li	a5,1
ffffffe000200f6a:	a011                	j	ffffffe000200f6e <isspace+0x3e>
ffffffe000200f6c:	4781                	li	a5,0
}
ffffffe000200f6e:	853e                	mv	a0,a5
ffffffe000200f70:	6462                	ld	s0,24(sp)
ffffffe000200f72:	6105                	addi	sp,sp,32
ffffffe000200f74:	8082                	ret

ffffffe000200f76 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
ffffffe000200f76:	715d                	addi	sp,sp,-80
ffffffe000200f78:	e486                	sd	ra,72(sp)
ffffffe000200f7a:	e0a2                	sd	s0,64(sp)
ffffffe000200f7c:	0880                	addi	s0,sp,80
ffffffe000200f7e:	fca43423          	sd	a0,-56(s0)
ffffffe000200f82:	fcb43023          	sd	a1,-64(s0)
ffffffe000200f86:	87b2                	mv	a5,a2
ffffffe000200f88:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
ffffffe000200f8c:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
ffffffe000200f90:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
ffffffe000200f94:	fc843783          	ld	a5,-56(s0)
ffffffe000200f98:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
ffffffe000200f9c:	a031                	j	ffffffe000200fa8 <strtol+0x32>
        p++;
ffffffe000200f9e:	fd843783          	ld	a5,-40(s0)
ffffffe000200fa2:	0785                	addi	a5,a5,1
ffffffe000200fa4:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
ffffffe000200fa8:	fd843783          	ld	a5,-40(s0)
ffffffe000200fac:	0007c783          	lbu	a5,0(a5)
ffffffe000200fb0:	2781                	sext.w	a5,a5
ffffffe000200fb2:	853e                	mv	a0,a5
ffffffe000200fb4:	f7dff0ef          	jal	ra,ffffffe000200f30 <isspace>
ffffffe000200fb8:	87aa                	mv	a5,a0
ffffffe000200fba:	f3f5                	bnez	a5,ffffffe000200f9e <strtol+0x28>
    }

    if (*p == '-') {
ffffffe000200fbc:	fd843783          	ld	a5,-40(s0)
ffffffe000200fc0:	0007c783          	lbu	a5,0(a5)
ffffffe000200fc4:	873e                	mv	a4,a5
ffffffe000200fc6:	02d00793          	li	a5,45
ffffffe000200fca:	00f71b63          	bne	a4,a5,ffffffe000200fe0 <strtol+0x6a>
        neg = true;
ffffffe000200fce:	4785                	li	a5,1
ffffffe000200fd0:	fef403a3          	sb	a5,-25(s0)
        p++;
ffffffe000200fd4:	fd843783          	ld	a5,-40(s0)
ffffffe000200fd8:	0785                	addi	a5,a5,1
ffffffe000200fda:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200fde:	a839                	j	ffffffe000200ffc <strtol+0x86>
    } else if (*p == '+') {
ffffffe000200fe0:	fd843783          	ld	a5,-40(s0)
ffffffe000200fe4:	0007c783          	lbu	a5,0(a5)
ffffffe000200fe8:	873e                	mv	a4,a5
ffffffe000200fea:	02b00793          	li	a5,43
ffffffe000200fee:	00f71763          	bne	a4,a5,ffffffe000200ffc <strtol+0x86>
        p++;
ffffffe000200ff2:	fd843783          	ld	a5,-40(s0)
ffffffe000200ff6:	0785                	addi	a5,a5,1
ffffffe000200ff8:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
ffffffe000200ffc:	fbc42783          	lw	a5,-68(s0)
ffffffe000201000:	2781                	sext.w	a5,a5
ffffffe000201002:	e3ad                	bnez	a5,ffffffe000201064 <strtol+0xee>
        if (*p == '0') {
ffffffe000201004:	fd843783          	ld	a5,-40(s0)
ffffffe000201008:	0007c783          	lbu	a5,0(a5)
ffffffe00020100c:	873e                	mv	a4,a5
ffffffe00020100e:	03000793          	li	a5,48
ffffffe000201012:	04f71663          	bne	a4,a5,ffffffe00020105e <strtol+0xe8>
            p++;
ffffffe000201016:	fd843783          	ld	a5,-40(s0)
ffffffe00020101a:	0785                	addi	a5,a5,1
ffffffe00020101c:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
ffffffe000201020:	fd843783          	ld	a5,-40(s0)
ffffffe000201024:	0007c783          	lbu	a5,0(a5)
ffffffe000201028:	873e                	mv	a4,a5
ffffffe00020102a:	07800793          	li	a5,120
ffffffe00020102e:	00f70b63          	beq	a4,a5,ffffffe000201044 <strtol+0xce>
ffffffe000201032:	fd843783          	ld	a5,-40(s0)
ffffffe000201036:	0007c783          	lbu	a5,0(a5)
ffffffe00020103a:	873e                	mv	a4,a5
ffffffe00020103c:	05800793          	li	a5,88
ffffffe000201040:	00f71b63          	bne	a4,a5,ffffffe000201056 <strtol+0xe0>
                base = 16;
ffffffe000201044:	47c1                	li	a5,16
ffffffe000201046:	faf42e23          	sw	a5,-68(s0)
                p++;
ffffffe00020104a:	fd843783          	ld	a5,-40(s0)
ffffffe00020104e:	0785                	addi	a5,a5,1
ffffffe000201050:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201054:	a801                	j	ffffffe000201064 <strtol+0xee>
            } else {
                base = 8;
ffffffe000201056:	47a1                	li	a5,8
ffffffe000201058:	faf42e23          	sw	a5,-68(s0)
ffffffe00020105c:	a021                	j	ffffffe000201064 <strtol+0xee>
            }
        } else {
            base = 10;
ffffffe00020105e:	47a9                	li	a5,10
ffffffe000201060:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
ffffffe000201064:	fd843783          	ld	a5,-40(s0)
ffffffe000201068:	0007c783          	lbu	a5,0(a5)
ffffffe00020106c:	873e                	mv	a4,a5
ffffffe00020106e:	02f00793          	li	a5,47
ffffffe000201072:	02e7f563          	bgeu	a5,a4,ffffffe00020109c <strtol+0x126>
ffffffe000201076:	fd843783          	ld	a5,-40(s0)
ffffffe00020107a:	0007c783          	lbu	a5,0(a5)
ffffffe00020107e:	873e                	mv	a4,a5
ffffffe000201080:	03900793          	li	a5,57
ffffffe000201084:	00e7ec63          	bltu	a5,a4,ffffffe00020109c <strtol+0x126>
            digit = *p - '0';
ffffffe000201088:	fd843783          	ld	a5,-40(s0)
ffffffe00020108c:	0007c783          	lbu	a5,0(a5)
ffffffe000201090:	2781                	sext.w	a5,a5
ffffffe000201092:	fd07879b          	addiw	a5,a5,-48
ffffffe000201096:	fcf42a23          	sw	a5,-44(s0)
ffffffe00020109a:	a885                	j	ffffffe00020110a <strtol+0x194>
        } else if (*p >= 'a' && *p <= 'z') {
ffffffe00020109c:	fd843783          	ld	a5,-40(s0)
ffffffe0002010a0:	0007c783          	lbu	a5,0(a5)
ffffffe0002010a4:	873e                	mv	a4,a5
ffffffe0002010a6:	06000793          	li	a5,96
ffffffe0002010aa:	02e7f563          	bgeu	a5,a4,ffffffe0002010d4 <strtol+0x15e>
ffffffe0002010ae:	fd843783          	ld	a5,-40(s0)
ffffffe0002010b2:	0007c783          	lbu	a5,0(a5)
ffffffe0002010b6:	873e                	mv	a4,a5
ffffffe0002010b8:	07a00793          	li	a5,122
ffffffe0002010bc:	00e7ec63          	bltu	a5,a4,ffffffe0002010d4 <strtol+0x15e>
            digit = *p - ('a' - 10);
ffffffe0002010c0:	fd843783          	ld	a5,-40(s0)
ffffffe0002010c4:	0007c783          	lbu	a5,0(a5)
ffffffe0002010c8:	2781                	sext.w	a5,a5
ffffffe0002010ca:	fa97879b          	addiw	a5,a5,-87
ffffffe0002010ce:	fcf42a23          	sw	a5,-44(s0)
ffffffe0002010d2:	a825                	j	ffffffe00020110a <strtol+0x194>
        } else if (*p >= 'A' && *p <= 'Z') {
ffffffe0002010d4:	fd843783          	ld	a5,-40(s0)
ffffffe0002010d8:	0007c783          	lbu	a5,0(a5)
ffffffe0002010dc:	873e                	mv	a4,a5
ffffffe0002010de:	04000793          	li	a5,64
ffffffe0002010e2:	04e7ff63          	bgeu	a5,a4,ffffffe000201140 <strtol+0x1ca>
ffffffe0002010e6:	fd843783          	ld	a5,-40(s0)
ffffffe0002010ea:	0007c783          	lbu	a5,0(a5)
ffffffe0002010ee:	873e                	mv	a4,a5
ffffffe0002010f0:	05a00793          	li	a5,90
ffffffe0002010f4:	04e7e663          	bltu	a5,a4,ffffffe000201140 <strtol+0x1ca>
            digit = *p - ('A' - 10);
ffffffe0002010f8:	fd843783          	ld	a5,-40(s0)
ffffffe0002010fc:	0007c783          	lbu	a5,0(a5)
ffffffe000201100:	2781                	sext.w	a5,a5
ffffffe000201102:	fc97879b          	addiw	a5,a5,-55
ffffffe000201106:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
ffffffe00020110a:	fd442783          	lw	a5,-44(s0)
ffffffe00020110e:	873e                	mv	a4,a5
ffffffe000201110:	fbc42783          	lw	a5,-68(s0)
ffffffe000201114:	2701                	sext.w	a4,a4
ffffffe000201116:	2781                	sext.w	a5,a5
ffffffe000201118:	02f75363          	bge	a4,a5,ffffffe00020113e <strtol+0x1c8>
            break;
        }

        ret = ret * base + digit;
ffffffe00020111c:	fbc42703          	lw	a4,-68(s0)
ffffffe000201120:	fe843783          	ld	a5,-24(s0)
ffffffe000201124:	02f70733          	mul	a4,a4,a5
ffffffe000201128:	fd442783          	lw	a5,-44(s0)
ffffffe00020112c:	97ba                	add	a5,a5,a4
ffffffe00020112e:	fef43423          	sd	a5,-24(s0)
        p++;
ffffffe000201132:	fd843783          	ld	a5,-40(s0)
ffffffe000201136:	0785                	addi	a5,a5,1
ffffffe000201138:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
ffffffe00020113c:	b725                	j	ffffffe000201064 <strtol+0xee>
            break;
ffffffe00020113e:	0001                	nop
    }

    if (endptr) {
ffffffe000201140:	fc043783          	ld	a5,-64(s0)
ffffffe000201144:	c791                	beqz	a5,ffffffe000201150 <strtol+0x1da>
        *endptr = (char *)p;
ffffffe000201146:	fc043783          	ld	a5,-64(s0)
ffffffe00020114a:	fd843703          	ld	a4,-40(s0)
ffffffe00020114e:	e398                	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
ffffffe000201150:	fe744783          	lbu	a5,-25(s0)
ffffffe000201154:	0ff7f793          	zext.b	a5,a5
ffffffe000201158:	c791                	beqz	a5,ffffffe000201164 <strtol+0x1ee>
ffffffe00020115a:	fe843783          	ld	a5,-24(s0)
ffffffe00020115e:	40f007b3          	neg	a5,a5
ffffffe000201162:	a019                	j	ffffffe000201168 <strtol+0x1f2>
ffffffe000201164:	fe843783          	ld	a5,-24(s0)
}
ffffffe000201168:	853e                	mv	a0,a5
ffffffe00020116a:	60a6                	ld	ra,72(sp)
ffffffe00020116c:	6406                	ld	s0,64(sp)
ffffffe00020116e:	6161                	addi	sp,sp,80
ffffffe000201170:	8082                	ret

ffffffe000201172 <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
ffffffe000201172:	7179                	addi	sp,sp,-48
ffffffe000201174:	f406                	sd	ra,40(sp)
ffffffe000201176:	f022                	sd	s0,32(sp)
ffffffe000201178:	1800                	addi	s0,sp,48
ffffffe00020117a:	fca43c23          	sd	a0,-40(s0)
ffffffe00020117e:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
ffffffe000201182:	fd043783          	ld	a5,-48(s0)
ffffffe000201186:	e799                	bnez	a5,ffffffe000201194 <puts_wo_nl+0x22>
        s = "(null)";
ffffffe000201188:	00001797          	auipc	a5,0x1
ffffffe00020118c:	11878793          	addi	a5,a5,280 # ffffffe0002022a0 <__func__.0+0x68>
ffffffe000201190:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
ffffffe000201194:	fd043783          	ld	a5,-48(s0)
ffffffe000201198:	fef43423          	sd	a5,-24(s0)
    while (*p) {
ffffffe00020119c:	a839                	j	ffffffe0002011ba <puts_wo_nl+0x48>
        putch(*p++);
ffffffe00020119e:	fe843783          	ld	a5,-24(s0)
ffffffe0002011a2:	00178713          	addi	a4,a5,1
ffffffe0002011a6:	fee43423          	sd	a4,-24(s0)
ffffffe0002011aa:	0007c783          	lbu	a5,0(a5)
ffffffe0002011ae:	0007871b          	sext.w	a4,a5
ffffffe0002011b2:	fd843783          	ld	a5,-40(s0)
ffffffe0002011b6:	853a                	mv	a0,a4
ffffffe0002011b8:	9782                	jalr	a5
    while (*p) {
ffffffe0002011ba:	fe843783          	ld	a5,-24(s0)
ffffffe0002011be:	0007c783          	lbu	a5,0(a5)
ffffffe0002011c2:	fff1                	bnez	a5,ffffffe00020119e <puts_wo_nl+0x2c>
    }
    return p - s;
ffffffe0002011c4:	fe843703          	ld	a4,-24(s0)
ffffffe0002011c8:	fd043783          	ld	a5,-48(s0)
ffffffe0002011cc:	40f707b3          	sub	a5,a4,a5
ffffffe0002011d0:	2781                	sext.w	a5,a5
}
ffffffe0002011d2:	853e                	mv	a0,a5
ffffffe0002011d4:	70a2                	ld	ra,40(sp)
ffffffe0002011d6:	7402                	ld	s0,32(sp)
ffffffe0002011d8:	6145                	addi	sp,sp,48
ffffffe0002011da:	8082                	ret

ffffffe0002011dc <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
ffffffe0002011dc:	7159                	addi	sp,sp,-112
ffffffe0002011de:	f486                	sd	ra,104(sp)
ffffffe0002011e0:	f0a2                	sd	s0,96(sp)
ffffffe0002011e2:	1880                	addi	s0,sp,112
ffffffe0002011e4:	faa43423          	sd	a0,-88(s0)
ffffffe0002011e8:	fab43023          	sd	a1,-96(s0)
ffffffe0002011ec:	87b2                	mv	a5,a2
ffffffe0002011ee:	f8d43823          	sd	a3,-112(s0)
ffffffe0002011f2:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
ffffffe0002011f6:	f9f44783          	lbu	a5,-97(s0)
ffffffe0002011fa:	0ff7f793          	zext.b	a5,a5
ffffffe0002011fe:	c38d                	beqz	a5,ffffffe000201220 <print_dec_int+0x44>
ffffffe000201200:	fa043703          	ld	a4,-96(s0)
ffffffe000201204:	57fd                	li	a5,-1
ffffffe000201206:	17fe                	slli	a5,a5,0x3f
ffffffe000201208:	00f71c63          	bne	a4,a5,ffffffe000201220 <print_dec_int+0x44>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
ffffffe00020120c:	00001597          	auipc	a1,0x1
ffffffe000201210:	09c58593          	addi	a1,a1,156 # ffffffe0002022a8 <__func__.0+0x70>
ffffffe000201214:	fa843503          	ld	a0,-88(s0)
ffffffe000201218:	f5bff0ef          	jal	ra,ffffffe000201172 <puts_wo_nl>
ffffffe00020121c:	87aa                	mv	a5,a0
ffffffe00020121e:	a415                	j	ffffffe000201442 <print_dec_int+0x266>
    }

    if (flags->prec == 0 && num == 0) {
ffffffe000201220:	f9043783          	ld	a5,-112(s0)
ffffffe000201224:	47dc                	lw	a5,12(a5)
ffffffe000201226:	e791                	bnez	a5,ffffffe000201232 <print_dec_int+0x56>
ffffffe000201228:	fa043783          	ld	a5,-96(s0)
ffffffe00020122c:	e399                	bnez	a5,ffffffe000201232 <print_dec_int+0x56>
        return 0;
ffffffe00020122e:	4781                	li	a5,0
ffffffe000201230:	ac09                	j	ffffffe000201442 <print_dec_int+0x266>
    }

    bool neg = false;
ffffffe000201232:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
ffffffe000201236:	f9f44783          	lbu	a5,-97(s0)
ffffffe00020123a:	0ff7f793          	zext.b	a5,a5
ffffffe00020123e:	cf91                	beqz	a5,ffffffe00020125a <print_dec_int+0x7e>
ffffffe000201240:	fa043783          	ld	a5,-96(s0)
ffffffe000201244:	0007db63          	bgez	a5,ffffffe00020125a <print_dec_int+0x7e>
        neg = true;
ffffffe000201248:	4785                	li	a5,1
ffffffe00020124a:	fef407a3          	sb	a5,-17(s0)
        num = -num;
ffffffe00020124e:	fa043783          	ld	a5,-96(s0)
ffffffe000201252:	40f007b3          	neg	a5,a5
ffffffe000201256:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
ffffffe00020125a:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
ffffffe00020125e:	f9f44783          	lbu	a5,-97(s0)
ffffffe000201262:	0ff7f793          	zext.b	a5,a5
ffffffe000201266:	c395                	beqz	a5,ffffffe00020128a <print_dec_int+0xae>
ffffffe000201268:	fef44783          	lbu	a5,-17(s0)
ffffffe00020126c:	0ff7f793          	zext.b	a5,a5
ffffffe000201270:	eb99                	bnez	a5,ffffffe000201286 <print_dec_int+0xaa>
ffffffe000201272:	f9043783          	ld	a5,-112(s0)
ffffffe000201276:	0057c783          	lbu	a5,5(a5)
ffffffe00020127a:	e791                	bnez	a5,ffffffe000201286 <print_dec_int+0xaa>
ffffffe00020127c:	f9043783          	ld	a5,-112(s0)
ffffffe000201280:	0047c783          	lbu	a5,4(a5)
ffffffe000201284:	c399                	beqz	a5,ffffffe00020128a <print_dec_int+0xae>
ffffffe000201286:	4785                	li	a5,1
ffffffe000201288:	a011                	j	ffffffe00020128c <print_dec_int+0xb0>
ffffffe00020128a:	4781                	li	a5,0
ffffffe00020128c:	fcf40ba3          	sb	a5,-41(s0)
ffffffe000201290:	fd744783          	lbu	a5,-41(s0)
ffffffe000201294:	8b85                	andi	a5,a5,1
ffffffe000201296:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
ffffffe00020129a:	fa043703          	ld	a4,-96(s0)
ffffffe00020129e:	47a9                	li	a5,10
ffffffe0002012a0:	02f777b3          	remu	a5,a4,a5
ffffffe0002012a4:	0ff7f713          	zext.b	a4,a5
ffffffe0002012a8:	fe842783          	lw	a5,-24(s0)
ffffffe0002012ac:	0017869b          	addiw	a3,a5,1
ffffffe0002012b0:	fed42423          	sw	a3,-24(s0)
ffffffe0002012b4:	0307071b          	addiw	a4,a4,48
ffffffe0002012b8:	0ff77713          	zext.b	a4,a4
ffffffe0002012bc:	17c1                	addi	a5,a5,-16
ffffffe0002012be:	97a2                	add	a5,a5,s0
ffffffe0002012c0:	fce78423          	sb	a4,-56(a5)
        num /= 10;
ffffffe0002012c4:	fa043703          	ld	a4,-96(s0)
ffffffe0002012c8:	47a9                	li	a5,10
ffffffe0002012ca:	02f757b3          	divu	a5,a4,a5
ffffffe0002012ce:	faf43023          	sd	a5,-96(s0)
    } while (num);
ffffffe0002012d2:	fa043783          	ld	a5,-96(s0)
ffffffe0002012d6:	f3f1                	bnez	a5,ffffffe00020129a <print_dec_int+0xbe>

    if (flags->prec == -1 && flags->zeroflag) {
ffffffe0002012d8:	f9043783          	ld	a5,-112(s0)
ffffffe0002012dc:	47dc                	lw	a5,12(a5)
ffffffe0002012de:	873e                	mv	a4,a5
ffffffe0002012e0:	57fd                	li	a5,-1
ffffffe0002012e2:	00f71d63          	bne	a4,a5,ffffffe0002012fc <print_dec_int+0x120>
ffffffe0002012e6:	f9043783          	ld	a5,-112(s0)
ffffffe0002012ea:	0037c783          	lbu	a5,3(a5)
ffffffe0002012ee:	c799                	beqz	a5,ffffffe0002012fc <print_dec_int+0x120>
        flags->prec = flags->width;
ffffffe0002012f0:	f9043783          	ld	a5,-112(s0)
ffffffe0002012f4:	4798                	lw	a4,8(a5)
ffffffe0002012f6:	f9043783          	ld	a5,-112(s0)
ffffffe0002012fa:	c7d8                	sw	a4,12(a5)
    }

    int written = 0;
ffffffe0002012fc:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe000201300:	f9043783          	ld	a5,-112(s0)
ffffffe000201304:	4798                	lw	a4,8(a5)
ffffffe000201306:	fe842783          	lw	a5,-24(s0)
ffffffe00020130a:	fcf42823          	sw	a5,-48(s0)
ffffffe00020130e:	f9043783          	ld	a5,-112(s0)
ffffffe000201312:	47dc                	lw	a5,12(a5)
ffffffe000201314:	fcf42623          	sw	a5,-52(s0)
ffffffe000201318:	fd042783          	lw	a5,-48(s0)
ffffffe00020131c:	85be                	mv	a1,a5
ffffffe00020131e:	fcc42783          	lw	a5,-52(s0)
ffffffe000201322:	863e                	mv	a2,a5
ffffffe000201324:	0006069b          	sext.w	a3,a2
ffffffe000201328:	0005879b          	sext.w	a5,a1
ffffffe00020132c:	00f6d363          	bge	a3,a5,ffffffe000201332 <print_dec_int+0x156>
ffffffe000201330:	862e                	mv	a2,a1
ffffffe000201332:	0006079b          	sext.w	a5,a2
ffffffe000201336:	40f707bb          	subw	a5,a4,a5
ffffffe00020133a:	0007871b          	sext.w	a4,a5
ffffffe00020133e:	fd744783          	lbu	a5,-41(s0)
ffffffe000201342:	2781                	sext.w	a5,a5
ffffffe000201344:	40f707bb          	subw	a5,a4,a5
ffffffe000201348:	fef42023          	sw	a5,-32(s0)
ffffffe00020134c:	a005                	j	ffffffe00020136c <print_dec_int+0x190>
        putch(' ');
ffffffe00020134e:	fa843783          	ld	a5,-88(s0)
ffffffe000201352:	02000513          	li	a0,32
ffffffe000201356:	9782                	jalr	a5
        ++written;
ffffffe000201358:	fe442783          	lw	a5,-28(s0)
ffffffe00020135c:	2785                	addiw	a5,a5,1
ffffffe00020135e:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe000201362:	fe042783          	lw	a5,-32(s0)
ffffffe000201366:	37fd                	addiw	a5,a5,-1
ffffffe000201368:	fef42023          	sw	a5,-32(s0)
ffffffe00020136c:	fe042783          	lw	a5,-32(s0)
ffffffe000201370:	2781                	sext.w	a5,a5
ffffffe000201372:	fcf04ee3          	bgtz	a5,ffffffe00020134e <print_dec_int+0x172>
    }

    if (has_sign_char) {
ffffffe000201376:	fd744783          	lbu	a5,-41(s0)
ffffffe00020137a:	0ff7f793          	zext.b	a5,a5
ffffffe00020137e:	cf85                	beqz	a5,ffffffe0002013b6 <print_dec_int+0x1da>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
ffffffe000201380:	fef44783          	lbu	a5,-17(s0)
ffffffe000201384:	0ff7f793          	zext.b	a5,a5
ffffffe000201388:	c781                	beqz	a5,ffffffe000201390 <print_dec_int+0x1b4>
ffffffe00020138a:	02d00793          	li	a5,45
ffffffe00020138e:	a819                	j	ffffffe0002013a4 <print_dec_int+0x1c8>
ffffffe000201390:	f9043783          	ld	a5,-112(s0)
ffffffe000201394:	0057c783          	lbu	a5,5(a5)
ffffffe000201398:	c781                	beqz	a5,ffffffe0002013a0 <print_dec_int+0x1c4>
ffffffe00020139a:	02b00793          	li	a5,43
ffffffe00020139e:	a019                	j	ffffffe0002013a4 <print_dec_int+0x1c8>
ffffffe0002013a0:	02000793          	li	a5,32
ffffffe0002013a4:	fa843703          	ld	a4,-88(s0)
ffffffe0002013a8:	853e                	mv	a0,a5
ffffffe0002013aa:	9702                	jalr	a4
        ++written;
ffffffe0002013ac:	fe442783          	lw	a5,-28(s0)
ffffffe0002013b0:	2785                	addiw	a5,a5,1
ffffffe0002013b2:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe0002013b6:	fe842783          	lw	a5,-24(s0)
ffffffe0002013ba:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002013be:	a005                	j	ffffffe0002013de <print_dec_int+0x202>
        putch('0');
ffffffe0002013c0:	fa843783          	ld	a5,-88(s0)
ffffffe0002013c4:	03000513          	li	a0,48
ffffffe0002013c8:	9782                	jalr	a5
        ++written;
ffffffe0002013ca:	fe442783          	lw	a5,-28(s0)
ffffffe0002013ce:	2785                	addiw	a5,a5,1
ffffffe0002013d0:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe0002013d4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002013d8:	2785                	addiw	a5,a5,1
ffffffe0002013da:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002013de:	f9043783          	ld	a5,-112(s0)
ffffffe0002013e2:	47d8                	lw	a4,12(a5)
ffffffe0002013e4:	fd744783          	lbu	a5,-41(s0)
ffffffe0002013e8:	2781                	sext.w	a5,a5
ffffffe0002013ea:	40f707bb          	subw	a5,a4,a5
ffffffe0002013ee:	0007871b          	sext.w	a4,a5
ffffffe0002013f2:	fdc42783          	lw	a5,-36(s0)
ffffffe0002013f6:	2781                	sext.w	a5,a5
ffffffe0002013f8:	fce7c4e3          	blt	a5,a4,ffffffe0002013c0 <print_dec_int+0x1e4>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe0002013fc:	fe842783          	lw	a5,-24(s0)
ffffffe000201400:	37fd                	addiw	a5,a5,-1
ffffffe000201402:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201406:	a03d                	j	ffffffe000201434 <print_dec_int+0x258>
        putch(buf[i]);
ffffffe000201408:	fd842783          	lw	a5,-40(s0)
ffffffe00020140c:	17c1                	addi	a5,a5,-16
ffffffe00020140e:	97a2                	add	a5,a5,s0
ffffffe000201410:	fc87c783          	lbu	a5,-56(a5)
ffffffe000201414:	0007871b          	sext.w	a4,a5
ffffffe000201418:	fa843783          	ld	a5,-88(s0)
ffffffe00020141c:	853a                	mv	a0,a4
ffffffe00020141e:	9782                	jalr	a5
        ++written;
ffffffe000201420:	fe442783          	lw	a5,-28(s0)
ffffffe000201424:	2785                	addiw	a5,a5,1
ffffffe000201426:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe00020142a:	fd842783          	lw	a5,-40(s0)
ffffffe00020142e:	37fd                	addiw	a5,a5,-1
ffffffe000201430:	fcf42c23          	sw	a5,-40(s0)
ffffffe000201434:	fd842783          	lw	a5,-40(s0)
ffffffe000201438:	2781                	sext.w	a5,a5
ffffffe00020143a:	fc07d7e3          	bgez	a5,ffffffe000201408 <print_dec_int+0x22c>
    }

    return written;
ffffffe00020143e:	fe442783          	lw	a5,-28(s0)
}
ffffffe000201442:	853e                	mv	a0,a5
ffffffe000201444:	70a6                	ld	ra,104(sp)
ffffffe000201446:	7406                	ld	s0,96(sp)
ffffffe000201448:	6165                	addi	sp,sp,112
ffffffe00020144a:	8082                	ret

ffffffe00020144c <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
ffffffe00020144c:	7131                	addi	sp,sp,-192
ffffffe00020144e:	fd06                	sd	ra,184(sp)
ffffffe000201450:	f922                	sd	s0,176(sp)
ffffffe000201452:	0180                	addi	s0,sp,192
ffffffe000201454:	f4a43c23          	sd	a0,-168(s0)
ffffffe000201458:	f4b43823          	sd	a1,-176(s0)
ffffffe00020145c:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
ffffffe000201460:	f8043023          	sd	zero,-128(s0)
ffffffe000201464:	f8043423          	sd	zero,-120(s0)

    int written = 0;
ffffffe000201468:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
ffffffe00020146c:	a585                	j	ffffffe000201acc <vprintfmt+0x680>
        if (flags.in_format) {
ffffffe00020146e:	f8044783          	lbu	a5,-128(s0)
ffffffe000201472:	60078563          	beqz	a5,ffffffe000201a7c <vprintfmt+0x630>
            if (*fmt == '#') {
ffffffe000201476:	f5043783          	ld	a5,-176(s0)
ffffffe00020147a:	0007c783          	lbu	a5,0(a5)
ffffffe00020147e:	873e                	mv	a4,a5
ffffffe000201480:	02300793          	li	a5,35
ffffffe000201484:	00f71663          	bne	a4,a5,ffffffe000201490 <vprintfmt+0x44>
                flags.sharpflag = true;
ffffffe000201488:	4785                	li	a5,1
ffffffe00020148a:	f8f40123          	sb	a5,-126(s0)
ffffffe00020148e:	ad15                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else if (*fmt == '0') {
ffffffe000201490:	f5043783          	ld	a5,-176(s0)
ffffffe000201494:	0007c783          	lbu	a5,0(a5)
ffffffe000201498:	873e                	mv	a4,a5
ffffffe00020149a:	03000793          	li	a5,48
ffffffe00020149e:	00f71663          	bne	a4,a5,ffffffe0002014aa <vprintfmt+0x5e>
                flags.zeroflag = true;
ffffffe0002014a2:	4785                	li	a5,1
ffffffe0002014a4:	f8f401a3          	sb	a5,-125(s0)
ffffffe0002014a8:	ad29                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
ffffffe0002014aa:	f5043783          	ld	a5,-176(s0)
ffffffe0002014ae:	0007c783          	lbu	a5,0(a5)
ffffffe0002014b2:	873e                	mv	a4,a5
ffffffe0002014b4:	06c00793          	li	a5,108
ffffffe0002014b8:	02f70d63          	beq	a4,a5,ffffffe0002014f2 <vprintfmt+0xa6>
ffffffe0002014bc:	f5043783          	ld	a5,-176(s0)
ffffffe0002014c0:	0007c783          	lbu	a5,0(a5)
ffffffe0002014c4:	873e                	mv	a4,a5
ffffffe0002014c6:	07a00793          	li	a5,122
ffffffe0002014ca:	02f70463          	beq	a4,a5,ffffffe0002014f2 <vprintfmt+0xa6>
ffffffe0002014ce:	f5043783          	ld	a5,-176(s0)
ffffffe0002014d2:	0007c783          	lbu	a5,0(a5)
ffffffe0002014d6:	873e                	mv	a4,a5
ffffffe0002014d8:	07400793          	li	a5,116
ffffffe0002014dc:	00f70b63          	beq	a4,a5,ffffffe0002014f2 <vprintfmt+0xa6>
ffffffe0002014e0:	f5043783          	ld	a5,-176(s0)
ffffffe0002014e4:	0007c783          	lbu	a5,0(a5)
ffffffe0002014e8:	873e                	mv	a4,a5
ffffffe0002014ea:	06a00793          	li	a5,106
ffffffe0002014ee:	00f71663          	bne	a4,a5,ffffffe0002014fa <vprintfmt+0xae>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
ffffffe0002014f2:	4785                	li	a5,1
ffffffe0002014f4:	f8f400a3          	sb	a5,-127(s0)
ffffffe0002014f8:	a3e9                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else if (*fmt == '+') {
ffffffe0002014fa:	f5043783          	ld	a5,-176(s0)
ffffffe0002014fe:	0007c783          	lbu	a5,0(a5)
ffffffe000201502:	873e                	mv	a4,a5
ffffffe000201504:	02b00793          	li	a5,43
ffffffe000201508:	00f71663          	bne	a4,a5,ffffffe000201514 <vprintfmt+0xc8>
                flags.sign = true;
ffffffe00020150c:	4785                	li	a5,1
ffffffe00020150e:	f8f402a3          	sb	a5,-123(s0)
ffffffe000201512:	ab45                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else if (*fmt == ' ') {
ffffffe000201514:	f5043783          	ld	a5,-176(s0)
ffffffe000201518:	0007c783          	lbu	a5,0(a5)
ffffffe00020151c:	873e                	mv	a4,a5
ffffffe00020151e:	02000793          	li	a5,32
ffffffe000201522:	00f71663          	bne	a4,a5,ffffffe00020152e <vprintfmt+0xe2>
                flags.spaceflag = true;
ffffffe000201526:	4785                	li	a5,1
ffffffe000201528:	f8f40223          	sb	a5,-124(s0)
ffffffe00020152c:	ab59                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else if (*fmt == '*') {
ffffffe00020152e:	f5043783          	ld	a5,-176(s0)
ffffffe000201532:	0007c783          	lbu	a5,0(a5)
ffffffe000201536:	873e                	mv	a4,a5
ffffffe000201538:	02a00793          	li	a5,42
ffffffe00020153c:	00f71c63          	bne	a4,a5,ffffffe000201554 <vprintfmt+0x108>
                flags.width = va_arg(vl, int);
ffffffe000201540:	f4843783          	ld	a5,-184(s0)
ffffffe000201544:	00878713          	addi	a4,a5,8
ffffffe000201548:	f4e43423          	sd	a4,-184(s0)
ffffffe00020154c:	439c                	lw	a5,0(a5)
ffffffe00020154e:	f8f42423          	sw	a5,-120(s0)
ffffffe000201552:	ab85                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else if (*fmt >= '1' && *fmt <= '9') {
ffffffe000201554:	f5043783          	ld	a5,-176(s0)
ffffffe000201558:	0007c783          	lbu	a5,0(a5)
ffffffe00020155c:	873e                	mv	a4,a5
ffffffe00020155e:	03000793          	li	a5,48
ffffffe000201562:	02e7fe63          	bgeu	a5,a4,ffffffe00020159e <vprintfmt+0x152>
ffffffe000201566:	f5043783          	ld	a5,-176(s0)
ffffffe00020156a:	0007c783          	lbu	a5,0(a5)
ffffffe00020156e:	873e                	mv	a4,a5
ffffffe000201570:	03900793          	li	a5,57
ffffffe000201574:	02e7e563          	bltu	a5,a4,ffffffe00020159e <vprintfmt+0x152>
                flags.width = strtol(fmt, (char **)&fmt, 10);
ffffffe000201578:	f5043783          	ld	a5,-176(s0)
ffffffe00020157c:	f5040713          	addi	a4,s0,-176
ffffffe000201580:	4629                	li	a2,10
ffffffe000201582:	85ba                	mv	a1,a4
ffffffe000201584:	853e                	mv	a0,a5
ffffffe000201586:	9f1ff0ef          	jal	ra,ffffffe000200f76 <strtol>
ffffffe00020158a:	87aa                	mv	a5,a0
ffffffe00020158c:	2781                	sext.w	a5,a5
ffffffe00020158e:	f8f42423          	sw	a5,-120(s0)
                fmt--;
ffffffe000201592:	f5043783          	ld	a5,-176(s0)
ffffffe000201596:	17fd                	addi	a5,a5,-1
ffffffe000201598:	f4f43823          	sd	a5,-176(s0)
ffffffe00020159c:	a31d                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else if (*fmt == '.') {
ffffffe00020159e:	f5043783          	ld	a5,-176(s0)
ffffffe0002015a2:	0007c783          	lbu	a5,0(a5)
ffffffe0002015a6:	873e                	mv	a4,a5
ffffffe0002015a8:	02e00793          	li	a5,46
ffffffe0002015ac:	04f71d63          	bne	a4,a5,ffffffe000201606 <vprintfmt+0x1ba>
                fmt++;
ffffffe0002015b0:	f5043783          	ld	a5,-176(s0)
ffffffe0002015b4:	0785                	addi	a5,a5,1
ffffffe0002015b6:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
ffffffe0002015ba:	f5043783          	ld	a5,-176(s0)
ffffffe0002015be:	0007c783          	lbu	a5,0(a5)
ffffffe0002015c2:	873e                	mv	a4,a5
ffffffe0002015c4:	02a00793          	li	a5,42
ffffffe0002015c8:	00f71c63          	bne	a4,a5,ffffffe0002015e0 <vprintfmt+0x194>
                    flags.prec = va_arg(vl, int);
ffffffe0002015cc:	f4843783          	ld	a5,-184(s0)
ffffffe0002015d0:	00878713          	addi	a4,a5,8
ffffffe0002015d4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002015d8:	439c                	lw	a5,0(a5)
ffffffe0002015da:	f8f42623          	sw	a5,-116(s0)
ffffffe0002015de:	a1d5                	j	ffffffe000201ac2 <vprintfmt+0x676>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
ffffffe0002015e0:	f5043783          	ld	a5,-176(s0)
ffffffe0002015e4:	f5040713          	addi	a4,s0,-176
ffffffe0002015e8:	4629                	li	a2,10
ffffffe0002015ea:	85ba                	mv	a1,a4
ffffffe0002015ec:	853e                	mv	a0,a5
ffffffe0002015ee:	989ff0ef          	jal	ra,ffffffe000200f76 <strtol>
ffffffe0002015f2:	87aa                	mv	a5,a0
ffffffe0002015f4:	2781                	sext.w	a5,a5
ffffffe0002015f6:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
ffffffe0002015fa:	f5043783          	ld	a5,-176(s0)
ffffffe0002015fe:	17fd                	addi	a5,a5,-1
ffffffe000201600:	f4f43823          	sd	a5,-176(s0)
ffffffe000201604:	a97d                	j	ffffffe000201ac2 <vprintfmt+0x676>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000201606:	f5043783          	ld	a5,-176(s0)
ffffffe00020160a:	0007c783          	lbu	a5,0(a5)
ffffffe00020160e:	873e                	mv	a4,a5
ffffffe000201610:	07800793          	li	a5,120
ffffffe000201614:	02f70463          	beq	a4,a5,ffffffe00020163c <vprintfmt+0x1f0>
ffffffe000201618:	f5043783          	ld	a5,-176(s0)
ffffffe00020161c:	0007c783          	lbu	a5,0(a5)
ffffffe000201620:	873e                	mv	a4,a5
ffffffe000201622:	05800793          	li	a5,88
ffffffe000201626:	00f70b63          	beq	a4,a5,ffffffe00020163c <vprintfmt+0x1f0>
ffffffe00020162a:	f5043783          	ld	a5,-176(s0)
ffffffe00020162e:	0007c783          	lbu	a5,0(a5)
ffffffe000201632:	873e                	mv	a4,a5
ffffffe000201634:	07000793          	li	a5,112
ffffffe000201638:	26f71d63          	bne	a4,a5,ffffffe0002018b2 <vprintfmt+0x466>
                bool is_long = *fmt == 'p' || flags.longflag;
ffffffe00020163c:	f5043783          	ld	a5,-176(s0)
ffffffe000201640:	0007c783          	lbu	a5,0(a5)
ffffffe000201644:	873e                	mv	a4,a5
ffffffe000201646:	07000793          	li	a5,112
ffffffe00020164a:	00f70563          	beq	a4,a5,ffffffe000201654 <vprintfmt+0x208>
ffffffe00020164e:	f8144783          	lbu	a5,-127(s0)
ffffffe000201652:	c399                	beqz	a5,ffffffe000201658 <vprintfmt+0x20c>
ffffffe000201654:	4785                	li	a5,1
ffffffe000201656:	a011                	j	ffffffe00020165a <vprintfmt+0x20e>
ffffffe000201658:	4781                	li	a5,0
ffffffe00020165a:	faf403a3          	sb	a5,-89(s0)
ffffffe00020165e:	fa744783          	lbu	a5,-89(s0)
ffffffe000201662:	8b85                	andi	a5,a5,1
ffffffe000201664:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
ffffffe000201668:	fa744783          	lbu	a5,-89(s0)
ffffffe00020166c:	0ff7f793          	zext.b	a5,a5
ffffffe000201670:	cb89                	beqz	a5,ffffffe000201682 <vprintfmt+0x236>
ffffffe000201672:	f4843783          	ld	a5,-184(s0)
ffffffe000201676:	00878713          	addi	a4,a5,8
ffffffe00020167a:	f4e43423          	sd	a4,-184(s0)
ffffffe00020167e:	639c                	ld	a5,0(a5)
ffffffe000201680:	a811                	j	ffffffe000201694 <vprintfmt+0x248>
ffffffe000201682:	f4843783          	ld	a5,-184(s0)
ffffffe000201686:	00878713          	addi	a4,a5,8
ffffffe00020168a:	f4e43423          	sd	a4,-184(s0)
ffffffe00020168e:	439c                	lw	a5,0(a5)
ffffffe000201690:	1782                	slli	a5,a5,0x20
ffffffe000201692:	9381                	srli	a5,a5,0x20
ffffffe000201694:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
ffffffe000201698:	f8c42783          	lw	a5,-116(s0)
ffffffe00020169c:	e385                	bnez	a5,ffffffe0002016bc <vprintfmt+0x270>
ffffffe00020169e:	fe043783          	ld	a5,-32(s0)
ffffffe0002016a2:	ef89                	bnez	a5,ffffffe0002016bc <vprintfmt+0x270>
ffffffe0002016a4:	f5043783          	ld	a5,-176(s0)
ffffffe0002016a8:	0007c783          	lbu	a5,0(a5)
ffffffe0002016ac:	873e                	mv	a4,a5
ffffffe0002016ae:	07000793          	li	a5,112
ffffffe0002016b2:	00f70563          	beq	a4,a5,ffffffe0002016bc <vprintfmt+0x270>
                    flags.in_format = false;
ffffffe0002016b6:	f8040023          	sb	zero,-128(s0)
ffffffe0002016ba:	a121                	j	ffffffe000201ac2 <vprintfmt+0x676>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
ffffffe0002016bc:	f5043783          	ld	a5,-176(s0)
ffffffe0002016c0:	0007c783          	lbu	a5,0(a5)
ffffffe0002016c4:	873e                	mv	a4,a5
ffffffe0002016c6:	07000793          	li	a5,112
ffffffe0002016ca:	00f70863          	beq	a4,a5,ffffffe0002016da <vprintfmt+0x28e>
ffffffe0002016ce:	f8244783          	lbu	a5,-126(s0)
ffffffe0002016d2:	c791                	beqz	a5,ffffffe0002016de <vprintfmt+0x292>
ffffffe0002016d4:	fe043783          	ld	a5,-32(s0)
ffffffe0002016d8:	c399                	beqz	a5,ffffffe0002016de <vprintfmt+0x292>
ffffffe0002016da:	4785                	li	a5,1
ffffffe0002016dc:	a011                	j	ffffffe0002016e0 <vprintfmt+0x294>
ffffffe0002016de:	4781                	li	a5,0
ffffffe0002016e0:	faf40323          	sb	a5,-90(s0)
ffffffe0002016e4:	fa644783          	lbu	a5,-90(s0)
ffffffe0002016e8:	8b85                	andi	a5,a5,1
ffffffe0002016ea:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
ffffffe0002016ee:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
ffffffe0002016f2:	f5043783          	ld	a5,-176(s0)
ffffffe0002016f6:	0007c783          	lbu	a5,0(a5)
ffffffe0002016fa:	873e                	mv	a4,a5
ffffffe0002016fc:	05800793          	li	a5,88
ffffffe000201700:	00f71763          	bne	a4,a5,ffffffe00020170e <vprintfmt+0x2c2>
ffffffe000201704:	00001797          	auipc	a5,0x1
ffffffe000201708:	bbc78793          	addi	a5,a5,-1092 # ffffffe0002022c0 <upperxdigits.1>
ffffffe00020170c:	a029                	j	ffffffe000201716 <vprintfmt+0x2ca>
ffffffe00020170e:	00001797          	auipc	a5,0x1
ffffffe000201712:	bca78793          	addi	a5,a5,-1078 # ffffffe0002022d8 <lowerxdigits.0>
ffffffe000201716:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
ffffffe00020171a:	fe043783          	ld	a5,-32(s0)
ffffffe00020171e:	8bbd                	andi	a5,a5,15
ffffffe000201720:	f9843703          	ld	a4,-104(s0)
ffffffe000201724:	973e                	add	a4,a4,a5
ffffffe000201726:	fdc42783          	lw	a5,-36(s0)
ffffffe00020172a:	0017869b          	addiw	a3,a5,1
ffffffe00020172e:	fcd42e23          	sw	a3,-36(s0)
ffffffe000201732:	00074703          	lbu	a4,0(a4)
ffffffe000201736:	17c1                	addi	a5,a5,-16
ffffffe000201738:	97a2                	add	a5,a5,s0
ffffffe00020173a:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
ffffffe00020173e:	fe043783          	ld	a5,-32(s0)
ffffffe000201742:	8391                	srli	a5,a5,0x4
ffffffe000201744:	fef43023          	sd	a5,-32(s0)
                } while (num);
ffffffe000201748:	fe043783          	ld	a5,-32(s0)
ffffffe00020174c:	f7f9                	bnez	a5,ffffffe00020171a <vprintfmt+0x2ce>

                if (flags.prec == -1 && flags.zeroflag) {
ffffffe00020174e:	f8c42783          	lw	a5,-116(s0)
ffffffe000201752:	873e                	mv	a4,a5
ffffffe000201754:	57fd                	li	a5,-1
ffffffe000201756:	02f71263          	bne	a4,a5,ffffffe00020177a <vprintfmt+0x32e>
ffffffe00020175a:	f8344783          	lbu	a5,-125(s0)
ffffffe00020175e:	cf91                	beqz	a5,ffffffe00020177a <vprintfmt+0x32e>
                    flags.prec = flags.width - 2 * prefix;
ffffffe000201760:	f8842703          	lw	a4,-120(s0)
ffffffe000201764:	fa644783          	lbu	a5,-90(s0)
ffffffe000201768:	2781                	sext.w	a5,a5
ffffffe00020176a:	0017979b          	slliw	a5,a5,0x1
ffffffe00020176e:	2781                	sext.w	a5,a5
ffffffe000201770:	40f707bb          	subw	a5,a4,a5
ffffffe000201774:	2781                	sext.w	a5,a5
ffffffe000201776:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe00020177a:	f8842703          	lw	a4,-120(s0)
ffffffe00020177e:	fa644783          	lbu	a5,-90(s0)
ffffffe000201782:	2781                	sext.w	a5,a5
ffffffe000201784:	0017979b          	slliw	a5,a5,0x1
ffffffe000201788:	2781                	sext.w	a5,a5
ffffffe00020178a:	40f707bb          	subw	a5,a4,a5
ffffffe00020178e:	0007871b          	sext.w	a4,a5
ffffffe000201792:	fdc42783          	lw	a5,-36(s0)
ffffffe000201796:	f8f42a23          	sw	a5,-108(s0)
ffffffe00020179a:	f8c42783          	lw	a5,-116(s0)
ffffffe00020179e:	f8f42823          	sw	a5,-112(s0)
ffffffe0002017a2:	f9442783          	lw	a5,-108(s0)
ffffffe0002017a6:	85be                	mv	a1,a5
ffffffe0002017a8:	f9042783          	lw	a5,-112(s0)
ffffffe0002017ac:	863e                	mv	a2,a5
ffffffe0002017ae:	0006069b          	sext.w	a3,a2
ffffffe0002017b2:	0005879b          	sext.w	a5,a1
ffffffe0002017b6:	00f6d363          	bge	a3,a5,ffffffe0002017bc <vprintfmt+0x370>
ffffffe0002017ba:	862e                	mv	a2,a1
ffffffe0002017bc:	0006079b          	sext.w	a5,a2
ffffffe0002017c0:	40f707bb          	subw	a5,a4,a5
ffffffe0002017c4:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002017c8:	a005                	j	ffffffe0002017e8 <vprintfmt+0x39c>
                    putch(' ');
ffffffe0002017ca:	f5843783          	ld	a5,-168(s0)
ffffffe0002017ce:	02000513          	li	a0,32
ffffffe0002017d2:	9782                	jalr	a5
                    ++written;
ffffffe0002017d4:	fec42783          	lw	a5,-20(s0)
ffffffe0002017d8:	2785                	addiw	a5,a5,1
ffffffe0002017da:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe0002017de:	fd842783          	lw	a5,-40(s0)
ffffffe0002017e2:	37fd                	addiw	a5,a5,-1
ffffffe0002017e4:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002017e8:	fd842783          	lw	a5,-40(s0)
ffffffe0002017ec:	2781                	sext.w	a5,a5
ffffffe0002017ee:	fcf04ee3          	bgtz	a5,ffffffe0002017ca <vprintfmt+0x37e>
                }

                if (prefix) {
ffffffe0002017f2:	fa644783          	lbu	a5,-90(s0)
ffffffe0002017f6:	0ff7f793          	zext.b	a5,a5
ffffffe0002017fa:	cf8d                	beqz	a5,ffffffe000201834 <vprintfmt+0x3e8>
                    putch('0');
ffffffe0002017fc:	f5843783          	ld	a5,-168(s0)
ffffffe000201800:	03000513          	li	a0,48
ffffffe000201804:	9782                	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
ffffffe000201806:	f5043783          	ld	a5,-176(s0)
ffffffe00020180a:	0007c783          	lbu	a5,0(a5)
ffffffe00020180e:	873e                	mv	a4,a5
ffffffe000201810:	05800793          	li	a5,88
ffffffe000201814:	00f71563          	bne	a4,a5,ffffffe00020181e <vprintfmt+0x3d2>
ffffffe000201818:	05800793          	li	a5,88
ffffffe00020181c:	a019                	j	ffffffe000201822 <vprintfmt+0x3d6>
ffffffe00020181e:	07800793          	li	a5,120
ffffffe000201822:	f5843703          	ld	a4,-168(s0)
ffffffe000201826:	853e                	mv	a0,a5
ffffffe000201828:	9702                	jalr	a4
                    written += 2;
ffffffe00020182a:	fec42783          	lw	a5,-20(s0)
ffffffe00020182e:	2789                	addiw	a5,a5,2
ffffffe000201830:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000201834:	fdc42783          	lw	a5,-36(s0)
ffffffe000201838:	fcf42a23          	sw	a5,-44(s0)
ffffffe00020183c:	a005                	j	ffffffe00020185c <vprintfmt+0x410>
                    putch('0');
ffffffe00020183e:	f5843783          	ld	a5,-168(s0)
ffffffe000201842:	03000513          	li	a0,48
ffffffe000201846:	9782                	jalr	a5
                    ++written;
ffffffe000201848:	fec42783          	lw	a5,-20(s0)
ffffffe00020184c:	2785                	addiw	a5,a5,1
ffffffe00020184e:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe000201852:	fd442783          	lw	a5,-44(s0)
ffffffe000201856:	2785                	addiw	a5,a5,1
ffffffe000201858:	fcf42a23          	sw	a5,-44(s0)
ffffffe00020185c:	f8c42703          	lw	a4,-116(s0)
ffffffe000201860:	fd442783          	lw	a5,-44(s0)
ffffffe000201864:	2781                	sext.w	a5,a5
ffffffe000201866:	fce7cce3          	blt	a5,a4,ffffffe00020183e <vprintfmt+0x3f2>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe00020186a:	fdc42783          	lw	a5,-36(s0)
ffffffe00020186e:	37fd                	addiw	a5,a5,-1
ffffffe000201870:	fcf42823          	sw	a5,-48(s0)
ffffffe000201874:	a03d                	j	ffffffe0002018a2 <vprintfmt+0x456>
                    putch(buf[i]);
ffffffe000201876:	fd042783          	lw	a5,-48(s0)
ffffffe00020187a:	17c1                	addi	a5,a5,-16
ffffffe00020187c:	97a2                	add	a5,a5,s0
ffffffe00020187e:	f807c783          	lbu	a5,-128(a5)
ffffffe000201882:	0007871b          	sext.w	a4,a5
ffffffe000201886:	f5843783          	ld	a5,-168(s0)
ffffffe00020188a:	853a                	mv	a0,a4
ffffffe00020188c:	9782                	jalr	a5
                    ++written;
ffffffe00020188e:	fec42783          	lw	a5,-20(s0)
ffffffe000201892:	2785                	addiw	a5,a5,1
ffffffe000201894:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe000201898:	fd042783          	lw	a5,-48(s0)
ffffffe00020189c:	37fd                	addiw	a5,a5,-1
ffffffe00020189e:	fcf42823          	sw	a5,-48(s0)
ffffffe0002018a2:	fd042783          	lw	a5,-48(s0)
ffffffe0002018a6:	2781                	sext.w	a5,a5
ffffffe0002018a8:	fc07d7e3          	bgez	a5,ffffffe000201876 <vprintfmt+0x42a>
                }

                flags.in_format = false;
ffffffe0002018ac:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe0002018b0:	ac09                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe0002018b2:	f5043783          	ld	a5,-176(s0)
ffffffe0002018b6:	0007c783          	lbu	a5,0(a5)
ffffffe0002018ba:	873e                	mv	a4,a5
ffffffe0002018bc:	06400793          	li	a5,100
ffffffe0002018c0:	02f70463          	beq	a4,a5,ffffffe0002018e8 <vprintfmt+0x49c>
ffffffe0002018c4:	f5043783          	ld	a5,-176(s0)
ffffffe0002018c8:	0007c783          	lbu	a5,0(a5)
ffffffe0002018cc:	873e                	mv	a4,a5
ffffffe0002018ce:	06900793          	li	a5,105
ffffffe0002018d2:	00f70b63          	beq	a4,a5,ffffffe0002018e8 <vprintfmt+0x49c>
ffffffe0002018d6:	f5043783          	ld	a5,-176(s0)
ffffffe0002018da:	0007c783          	lbu	a5,0(a5)
ffffffe0002018de:	873e                	mv	a4,a5
ffffffe0002018e0:	07500793          	li	a5,117
ffffffe0002018e4:	06f71763          	bne	a4,a5,ffffffe000201952 <vprintfmt+0x506>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
ffffffe0002018e8:	f8144783          	lbu	a5,-127(s0)
ffffffe0002018ec:	cb89                	beqz	a5,ffffffe0002018fe <vprintfmt+0x4b2>
ffffffe0002018ee:	f4843783          	ld	a5,-184(s0)
ffffffe0002018f2:	00878713          	addi	a4,a5,8
ffffffe0002018f6:	f4e43423          	sd	a4,-184(s0)
ffffffe0002018fa:	639c                	ld	a5,0(a5)
ffffffe0002018fc:	a801                	j	ffffffe00020190c <vprintfmt+0x4c0>
ffffffe0002018fe:	f4843783          	ld	a5,-184(s0)
ffffffe000201902:	00878713          	addi	a4,a5,8
ffffffe000201906:	f4e43423          	sd	a4,-184(s0)
ffffffe00020190a:	439c                	lw	a5,0(a5)
ffffffe00020190c:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
ffffffe000201910:	fa843583          	ld	a1,-88(s0)
ffffffe000201914:	f5043783          	ld	a5,-176(s0)
ffffffe000201918:	0007c783          	lbu	a5,0(a5)
ffffffe00020191c:	0007871b          	sext.w	a4,a5
ffffffe000201920:	07500793          	li	a5,117
ffffffe000201924:	40f707b3          	sub	a5,a4,a5
ffffffe000201928:	00f037b3          	snez	a5,a5
ffffffe00020192c:	0ff7f793          	zext.b	a5,a5
ffffffe000201930:	f8040713          	addi	a4,s0,-128
ffffffe000201934:	86ba                	mv	a3,a4
ffffffe000201936:	863e                	mv	a2,a5
ffffffe000201938:	f5843503          	ld	a0,-168(s0)
ffffffe00020193c:	8a1ff0ef          	jal	ra,ffffffe0002011dc <print_dec_int>
ffffffe000201940:	87aa                	mv	a5,a0
ffffffe000201942:	fec42703          	lw	a4,-20(s0)
ffffffe000201946:	9fb9                	addw	a5,a5,a4
ffffffe000201948:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe00020194c:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe000201950:	aa8d                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else if (*fmt == 'n') {
ffffffe000201952:	f5043783          	ld	a5,-176(s0)
ffffffe000201956:	0007c783          	lbu	a5,0(a5)
ffffffe00020195a:	873e                	mv	a4,a5
ffffffe00020195c:	06e00793          	li	a5,110
ffffffe000201960:	04f71563          	bne	a4,a5,ffffffe0002019aa <vprintfmt+0x55e>
                if (flags.longflag) {
ffffffe000201964:	f8144783          	lbu	a5,-127(s0)
ffffffe000201968:	c385                	beqz	a5,ffffffe000201988 <vprintfmt+0x53c>
                    long *n = va_arg(vl, long *);
ffffffe00020196a:	f4843783          	ld	a5,-184(s0)
ffffffe00020196e:	00878713          	addi	a4,a5,8
ffffffe000201972:	f4e43423          	sd	a4,-184(s0)
ffffffe000201976:	639c                	ld	a5,0(a5)
ffffffe000201978:	faf43823          	sd	a5,-80(s0)
                    *n = written;
ffffffe00020197c:	fec42703          	lw	a4,-20(s0)
ffffffe000201980:	fb043783          	ld	a5,-80(s0)
ffffffe000201984:	e398                	sd	a4,0(a5)
ffffffe000201986:	a839                	j	ffffffe0002019a4 <vprintfmt+0x558>
                } else {
                    int *n = va_arg(vl, int *);
ffffffe000201988:	f4843783          	ld	a5,-184(s0)
ffffffe00020198c:	00878713          	addi	a4,a5,8
ffffffe000201990:	f4e43423          	sd	a4,-184(s0)
ffffffe000201994:	639c                	ld	a5,0(a5)
ffffffe000201996:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
ffffffe00020199a:	fb843783          	ld	a5,-72(s0)
ffffffe00020199e:	fec42703          	lw	a4,-20(s0)
ffffffe0002019a2:	c398                	sw	a4,0(a5)
                }
                flags.in_format = false;
ffffffe0002019a4:	f8040023          	sb	zero,-128(s0)
ffffffe0002019a8:	aa29                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else if (*fmt == 's') {
ffffffe0002019aa:	f5043783          	ld	a5,-176(s0)
ffffffe0002019ae:	0007c783          	lbu	a5,0(a5)
ffffffe0002019b2:	873e                	mv	a4,a5
ffffffe0002019b4:	07300793          	li	a5,115
ffffffe0002019b8:	02f71a63          	bne	a4,a5,ffffffe0002019ec <vprintfmt+0x5a0>
                const char *s = va_arg(vl, const char *);
ffffffe0002019bc:	f4843783          	ld	a5,-184(s0)
ffffffe0002019c0:	00878713          	addi	a4,a5,8
ffffffe0002019c4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002019c8:	639c                	ld	a5,0(a5)
ffffffe0002019ca:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
ffffffe0002019ce:	fc043583          	ld	a1,-64(s0)
ffffffe0002019d2:	f5843503          	ld	a0,-168(s0)
ffffffe0002019d6:	f9cff0ef          	jal	ra,ffffffe000201172 <puts_wo_nl>
ffffffe0002019da:	87aa                	mv	a5,a0
ffffffe0002019dc:	fec42703          	lw	a4,-20(s0)
ffffffe0002019e0:	9fb9                	addw	a5,a5,a4
ffffffe0002019e2:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe0002019e6:	f8040023          	sb	zero,-128(s0)
ffffffe0002019ea:	a8e1                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else if (*fmt == 'c') {
ffffffe0002019ec:	f5043783          	ld	a5,-176(s0)
ffffffe0002019f0:	0007c783          	lbu	a5,0(a5)
ffffffe0002019f4:	873e                	mv	a4,a5
ffffffe0002019f6:	06300793          	li	a5,99
ffffffe0002019fa:	02f71963          	bne	a4,a5,ffffffe000201a2c <vprintfmt+0x5e0>
                int ch = va_arg(vl, int);
ffffffe0002019fe:	f4843783          	ld	a5,-184(s0)
ffffffe000201a02:	00878713          	addi	a4,a5,8
ffffffe000201a06:	f4e43423          	sd	a4,-184(s0)
ffffffe000201a0a:	439c                	lw	a5,0(a5)
ffffffe000201a0c:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
ffffffe000201a10:	fcc42703          	lw	a4,-52(s0)
ffffffe000201a14:	f5843783          	ld	a5,-168(s0)
ffffffe000201a18:	853a                	mv	a0,a4
ffffffe000201a1a:	9782                	jalr	a5
                ++written;
ffffffe000201a1c:	fec42783          	lw	a5,-20(s0)
ffffffe000201a20:	2785                	addiw	a5,a5,1
ffffffe000201a22:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000201a26:	f8040023          	sb	zero,-128(s0)
ffffffe000201a2a:	a861                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else if (*fmt == '%') {
ffffffe000201a2c:	f5043783          	ld	a5,-176(s0)
ffffffe000201a30:	0007c783          	lbu	a5,0(a5)
ffffffe000201a34:	873e                	mv	a4,a5
ffffffe000201a36:	02500793          	li	a5,37
ffffffe000201a3a:	00f71f63          	bne	a4,a5,ffffffe000201a58 <vprintfmt+0x60c>
                putch('%');
ffffffe000201a3e:	f5843783          	ld	a5,-168(s0)
ffffffe000201a42:	02500513          	li	a0,37
ffffffe000201a46:	9782                	jalr	a5
                ++written;
ffffffe000201a48:	fec42783          	lw	a5,-20(s0)
ffffffe000201a4c:	2785                	addiw	a5,a5,1
ffffffe000201a4e:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000201a52:	f8040023          	sb	zero,-128(s0)
ffffffe000201a56:	a0b5                	j	ffffffe000201ac2 <vprintfmt+0x676>
            } else {
                putch(*fmt);
ffffffe000201a58:	f5043783          	ld	a5,-176(s0)
ffffffe000201a5c:	0007c783          	lbu	a5,0(a5)
ffffffe000201a60:	0007871b          	sext.w	a4,a5
ffffffe000201a64:	f5843783          	ld	a5,-168(s0)
ffffffe000201a68:	853a                	mv	a0,a4
ffffffe000201a6a:	9782                	jalr	a5
                ++written;
ffffffe000201a6c:	fec42783          	lw	a5,-20(s0)
ffffffe000201a70:	2785                	addiw	a5,a5,1
ffffffe000201a72:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000201a76:	f8040023          	sb	zero,-128(s0)
ffffffe000201a7a:	a0a1                	j	ffffffe000201ac2 <vprintfmt+0x676>
            }
        } else if (*fmt == '%') {
ffffffe000201a7c:	f5043783          	ld	a5,-176(s0)
ffffffe000201a80:	0007c783          	lbu	a5,0(a5)
ffffffe000201a84:	873e                	mv	a4,a5
ffffffe000201a86:	02500793          	li	a5,37
ffffffe000201a8a:	00f71d63          	bne	a4,a5,ffffffe000201aa4 <vprintfmt+0x658>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
ffffffe000201a8e:	f8043023          	sd	zero,-128(s0)
ffffffe000201a92:	f8043423          	sd	zero,-120(s0)
ffffffe000201a96:	4785                	li	a5,1
ffffffe000201a98:	f8f40023          	sb	a5,-128(s0)
ffffffe000201a9c:	57fd                	li	a5,-1
ffffffe000201a9e:	f8f42623          	sw	a5,-116(s0)
ffffffe000201aa2:	a005                	j	ffffffe000201ac2 <vprintfmt+0x676>
        } else {
            putch(*fmt);
ffffffe000201aa4:	f5043783          	ld	a5,-176(s0)
ffffffe000201aa8:	0007c783          	lbu	a5,0(a5)
ffffffe000201aac:	0007871b          	sext.w	a4,a5
ffffffe000201ab0:	f5843783          	ld	a5,-168(s0)
ffffffe000201ab4:	853a                	mv	a0,a4
ffffffe000201ab6:	9782                	jalr	a5
            ++written;
ffffffe000201ab8:	fec42783          	lw	a5,-20(s0)
ffffffe000201abc:	2785                	addiw	a5,a5,1
ffffffe000201abe:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
ffffffe000201ac2:	f5043783          	ld	a5,-176(s0)
ffffffe000201ac6:	0785                	addi	a5,a5,1
ffffffe000201ac8:	f4f43823          	sd	a5,-176(s0)
ffffffe000201acc:	f5043783          	ld	a5,-176(s0)
ffffffe000201ad0:	0007c783          	lbu	a5,0(a5)
ffffffe000201ad4:	98079de3          	bnez	a5,ffffffe00020146e <vprintfmt+0x22>
        }
    }

    return written;
ffffffe000201ad8:	fec42783          	lw	a5,-20(s0)
}
ffffffe000201adc:	853e                	mv	a0,a5
ffffffe000201ade:	70ea                	ld	ra,184(sp)
ffffffe000201ae0:	744a                	ld	s0,176(sp)
ffffffe000201ae2:	6129                	addi	sp,sp,192
ffffffe000201ae4:	8082                	ret

ffffffe000201ae6 <printk>:

int printk(const char* s, ...) {
ffffffe000201ae6:	7159                	addi	sp,sp,-112
ffffffe000201ae8:	f406                	sd	ra,40(sp)
ffffffe000201aea:	f022                	sd	s0,32(sp)
ffffffe000201aec:	1800                	addi	s0,sp,48
ffffffe000201aee:	fca43c23          	sd	a0,-40(s0)
ffffffe000201af2:	e40c                	sd	a1,8(s0)
ffffffe000201af4:	e810                	sd	a2,16(s0)
ffffffe000201af6:	ec14                	sd	a3,24(s0)
ffffffe000201af8:	f018                	sd	a4,32(s0)
ffffffe000201afa:	f41c                	sd	a5,40(s0)
ffffffe000201afc:	03043823          	sd	a6,48(s0)
ffffffe000201b00:	03143c23          	sd	a7,56(s0)
    int res = 0;
ffffffe000201b04:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
ffffffe000201b08:	04040793          	addi	a5,s0,64
ffffffe000201b0c:	fcf43823          	sd	a5,-48(s0)
ffffffe000201b10:	fd043783          	ld	a5,-48(s0)
ffffffe000201b14:	fc878793          	addi	a5,a5,-56
ffffffe000201b18:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
ffffffe000201b1c:	fe043783          	ld	a5,-32(s0)
ffffffe000201b20:	863e                	mv	a2,a5
ffffffe000201b22:	fd843583          	ld	a1,-40(s0)
ffffffe000201b26:	fffff517          	auipc	a0,0xfffff
ffffffe000201b2a:	3da50513          	addi	a0,a0,986 # ffffffe000200f00 <putc>
ffffffe000201b2e:	91fff0ef          	jal	ra,ffffffe00020144c <vprintfmt>
ffffffe000201b32:	87aa                	mv	a5,a0
ffffffe000201b34:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
ffffffe000201b38:	fec42783          	lw	a5,-20(s0)
}
ffffffe000201b3c:	853e                	mv	a0,a5
ffffffe000201b3e:	70a2                	ld	ra,40(sp)
ffffffe000201b40:	7402                	ld	s0,32(sp)
ffffffe000201b42:	6165                	addi	sp,sp,112
ffffffe000201b44:	8082                	ret

ffffffe000201b46 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
ffffffe000201b46:	1101                	addi	sp,sp,-32
ffffffe000201b48:	ec22                	sd	s0,24(sp)
ffffffe000201b4a:	1000                	addi	s0,sp,32
ffffffe000201b4c:	87aa                	mv	a5,a0
ffffffe000201b4e:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
ffffffe000201b52:	fec42783          	lw	a5,-20(s0)
ffffffe000201b56:	37fd                	addiw	a5,a5,-1
ffffffe000201b58:	2781                	sext.w	a5,a5
ffffffe000201b5a:	02079713          	slli	a4,a5,0x20
ffffffe000201b5e:	9301                	srli	a4,a4,0x20
ffffffe000201b60:	00003797          	auipc	a5,0x3
ffffffe000201b64:	4c078793          	addi	a5,a5,1216 # ffffffe000205020 <seed>
ffffffe000201b68:	e398                	sd	a4,0(a5)
}
ffffffe000201b6a:	0001                	nop
ffffffe000201b6c:	6462                	ld	s0,24(sp)
ffffffe000201b6e:	6105                	addi	sp,sp,32
ffffffe000201b70:	8082                	ret

ffffffe000201b72 <rand>:

int rand(void) {
ffffffe000201b72:	1141                	addi	sp,sp,-16
ffffffe000201b74:	e422                	sd	s0,8(sp)
ffffffe000201b76:	0800                	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
ffffffe000201b78:	00003797          	auipc	a5,0x3
ffffffe000201b7c:	4a878793          	addi	a5,a5,1192 # ffffffe000205020 <seed>
ffffffe000201b80:	6398                	ld	a4,0(a5)
ffffffe000201b82:	00000797          	auipc	a5,0x0
ffffffe000201b86:	76e78793          	addi	a5,a5,1902 # ffffffe0002022f0 <lowerxdigits.0+0x18>
ffffffe000201b8a:	639c                	ld	a5,0(a5)
ffffffe000201b8c:	02f707b3          	mul	a5,a4,a5
ffffffe000201b90:	00178713          	addi	a4,a5,1
ffffffe000201b94:	00003797          	auipc	a5,0x3
ffffffe000201b98:	48c78793          	addi	a5,a5,1164 # ffffffe000205020 <seed>
ffffffe000201b9c:	e398                	sd	a4,0(a5)
    return seed >> 33;
ffffffe000201b9e:	00003797          	auipc	a5,0x3
ffffffe000201ba2:	48278793          	addi	a5,a5,1154 # ffffffe000205020 <seed>
ffffffe000201ba6:	639c                	ld	a5,0(a5)
ffffffe000201ba8:	9385                	srli	a5,a5,0x21
ffffffe000201baa:	2781                	sext.w	a5,a5
}
ffffffe000201bac:	853e                	mv	a0,a5
ffffffe000201bae:	6422                	ld	s0,8(sp)
ffffffe000201bb0:	0141                	addi	sp,sp,16
ffffffe000201bb2:	8082                	ret

ffffffe000201bb4 <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
ffffffe000201bb4:	7139                	addi	sp,sp,-64
ffffffe000201bb6:	fc22                	sd	s0,56(sp)
ffffffe000201bb8:	0080                	addi	s0,sp,64
ffffffe000201bba:	fca43c23          	sd	a0,-40(s0)
ffffffe000201bbe:	87ae                	mv	a5,a1
ffffffe000201bc0:	fcc43423          	sd	a2,-56(s0)
ffffffe000201bc4:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
ffffffe000201bc8:	fd843783          	ld	a5,-40(s0)
ffffffe000201bcc:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000201bd0:	fe043423          	sd	zero,-24(s0)
ffffffe000201bd4:	a00d                	j	ffffffe000201bf6 <memset+0x42>
        s[i] = c;
ffffffe000201bd6:	fe043703          	ld	a4,-32(s0)
ffffffe000201bda:	fe843783          	ld	a5,-24(s0)
ffffffe000201bde:	97ba                	add	a5,a5,a4
ffffffe000201be0:	fd442703          	lw	a4,-44(s0)
ffffffe000201be4:	0ff77713          	zext.b	a4,a4
ffffffe000201be8:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000201bec:	fe843783          	ld	a5,-24(s0)
ffffffe000201bf0:	0785                	addi	a5,a5,1
ffffffe000201bf2:	fef43423          	sd	a5,-24(s0)
ffffffe000201bf6:	fe843703          	ld	a4,-24(s0)
ffffffe000201bfa:	fc843783          	ld	a5,-56(s0)
ffffffe000201bfe:	fcf76ce3          	bltu	a4,a5,ffffffe000201bd6 <memset+0x22>
    }
    return dest;
ffffffe000201c02:	fd843783          	ld	a5,-40(s0)
}
ffffffe000201c06:	853e                	mv	a0,a5
ffffffe000201c08:	7462                	ld	s0,56(sp)
ffffffe000201c0a:	6121                	addi	sp,sp,64
ffffffe000201c0c:	8082                	ret
