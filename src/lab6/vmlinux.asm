
../../vmlinux：     文件格式 elf64-littleriscv


Disassembly of section .text:

ffffffe000200000 <_skernel>:
    .extern printk
    .section .text.init
    .globl _start
_start:
    # 设置栈指针 sp，指向 boot_stack_top
    la sp, boot_stack_top      # 加载栈顶地址到 sp 寄存器
ffffffe000200000:	0000b117          	auipc	sp,0xb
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
ffffffe00020002e:	707000ef          	jal	ra,ffffffe000200f34 <sbi_set_timer>

    call setup_vm               # 调用 setup_vm 函数，初始化页表
ffffffe000200032:	04d010ef          	jal	ra,ffffffe00020187e <setup_vm>
    call relocate               # 调用 relocate 函数，切换到虚拟地址
ffffffe000200036:	02e000ef          	jal	ra,ffffffe000200064 <relocate>
    call mm_init               # 调用 mm_init 函数，初始化内存   
ffffffe00020003a:	794000ef          	jal	ra,ffffffe0002007ce <mm_init>
    call setup_vm_final         # 调用 setup_vm_final 函数，完成虚拟地址的设置
ffffffe00020003e:	09b010ef          	jal	ra,ffffffe0002018d8 <setup_vm_final>
    call virtio_dev_init        # 调用 virtio_dev_init 函数，初始化 virtio 设备
ffffffe000200042:	386040ef          	jal	ra,ffffffe0002043c8 <virtio_dev_init>
    call task_init 
ffffffe000200046:	00f000ef          	jal	ra,ffffffe000200854 <task_init>

    # 更新 stvec，指向虚拟地址空间中的 _traps
    la t0, _traps      # 加载 _traps 的虚拟地址到 t0
ffffffe00020004a:	00000297          	auipc	t0,0x0
ffffffe00020004e:	04628293          	addi	t0,t0,70 # ffffffe000200090 <_traps>
    csrw stvec, t0     # 将 t0 写入 stvec，设置新的 trap 处理入口
ffffffe000200052:	10529073          	csrw	stvec,t0


    # 开启 sstatus[SIE] 中断响应
    csrr t1, sstatus           # 读取 sstatus
ffffffe000200056:	10002373          	csrr	t1,sstatus
    li t0, (1 << 1)            # SIE 位的值，位于 sstatus 的第1位
ffffffe00020005a:	4289                	li	t0,2
    or t1, t1, t0              # 将 SIE 设为 1
ffffffe00020005c:	00536333          	or	t1,t1,t0
    # csrw sstatus, t1           # 写回 sstatus

    # 跳转到 start_kernel 函数
    j start_kernel             # 跳转到 start_kernel 函数的入口
ffffffe000200060:	3270106f          	j	ffffffe000201b86 <start_kernel>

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
ffffffe000200072:	0000c297          	auipc	t0,0xc
ffffffe000200076:	f8e28293          	addi	t0,t0,-114 # ffffffe00020c000 <early_pgtbl>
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
    .globl _traps 
    .equ reg_size, 0x8
_traps:

    # 0. switch to kernel stack
    csrrw sp,sscratch,sp
ffffffe000200090:	14011173          	csrrw	sp,sscratch,sp
    bne sp, zero, skip_sp_switch
ffffffe000200094:	00011463          	bnez	sp,ffffffe00020009c <skip_sp_switch>
    csrrw sp,sscratch,sp
ffffffe000200098:	14011173          	csrrw	sp,sscratch,sp

ffffffe00020009c <skip_sp_switch>:

skip_sp_switch:
    # 1. save 32 registers and sepc to stack
    addi sp, sp, -reg_size*31
ffffffe00020009c:	f0810113          	addi	sp,sp,-248 # ffffffe00020af08 <_sbss+0xf08>
    sd ra, 0(sp)                    # Save return address (ra)
ffffffe0002000a0:	e006                	sd	ra,0(sp)
    # Save a[0] to a[7]
    sd a0, reg_size * 1(sp)
ffffffe0002000a2:	e42a                	sd	a0,8(sp)
    sd a1, reg_size * 2(sp)
ffffffe0002000a4:	e82e                	sd	a1,16(sp)
    sd a2, reg_size * 3(sp)
ffffffe0002000a6:	ec32                	sd	a2,24(sp)
    sd a3, reg_size * 4(sp)
ffffffe0002000a8:	f036                	sd	a3,32(sp)
    sd a4, reg_size * 5(sp)
ffffffe0002000aa:	f43a                	sd	a4,40(sp)
    sd a5, reg_size * 6(sp)
ffffffe0002000ac:	f83e                	sd	a5,48(sp)
    sd a6, reg_size * 7(sp)
ffffffe0002000ae:	fc42                	sd	a6,56(sp)
    sd a7, reg_size * 8(sp)
ffffffe0002000b0:	e0c6                	sd	a7,64(sp)

    # Save t[0] to t[6]
    sd t0, reg_size * 9(sp)
ffffffe0002000b2:	e496                	sd	t0,72(sp)
    sd t1, reg_size * 10(sp)
ffffffe0002000b4:	e89a                	sd	t1,80(sp)
    sd t2, reg_size * 11(sp)
ffffffe0002000b6:	ec9e                	sd	t2,88(sp)
    sd t3, reg_size * 12(sp)
ffffffe0002000b8:	f0f2                	sd	t3,96(sp)
    sd t4, reg_size * 13(sp)
ffffffe0002000ba:	f4f6                	sd	t4,104(sp)
    sd t5, reg_size * 14(sp)
ffffffe0002000bc:	f8fa                	sd	t5,112(sp)
    sd t6, reg_size * 15(sp)
ffffffe0002000be:	fcfe                	sd	t6,120(sp)

    # Save s[0] to s[11]
    sd s0, reg_size * 16(sp)
ffffffe0002000c0:	e122                	sd	s0,128(sp)
    sd s1, reg_size * 17(sp)
ffffffe0002000c2:	e526                	sd	s1,136(sp)
    sd s2, reg_size * 18(sp)
ffffffe0002000c4:	e94a                	sd	s2,144(sp)
    sd s3, reg_size * 19(sp)
ffffffe0002000c6:	ed4e                	sd	s3,152(sp)
    sd s4, reg_size * 20(sp)
ffffffe0002000c8:	f152                	sd	s4,160(sp)
    sd s5, reg_size * 21(sp)
ffffffe0002000ca:	f556                	sd	s5,168(sp)
    sd s6, reg_size * 22(sp)
ffffffe0002000cc:	f95a                	sd	s6,176(sp)
    sd s7, reg_size * 23(sp)
ffffffe0002000ce:	fd5e                	sd	s7,184(sp)
    sd s8, reg_size * 24(sp)
ffffffe0002000d0:	e1e2                	sd	s8,192(sp)
    sd s9, reg_size * 25(sp)
ffffffe0002000d2:	e5e6                	sd	s9,200(sp)
    sd s10, reg_size * 26(sp)
ffffffe0002000d4:	e9ea                	sd	s10,208(sp)
    sd s11, reg_size * 27(sp)
ffffffe0002000d6:	edee                	sd	s11,216(sp)

    # Save sepc, stval, sscratch
    csrr t0, sepc
ffffffe0002000d8:	141022f3          	csrr	t0,sepc
    sd t0, reg_size * 28(sp)
ffffffe0002000dc:	f196                	sd	t0,224(sp)
    csrr t1, stval
ffffffe0002000de:	14302373          	csrr	t1,stval
    sd t1, reg_size * 29(sp)
ffffffe0002000e2:	f59a                	sd	t1,232(sp)
    csrr t2, sscratch
ffffffe0002000e4:	140023f3          	csrr	t2,sscratch
    sd t2, reg_size * 30(sp)
ffffffe0002000e8:	f99e                	sd	t2,240(sp)

    # 2. call trap_handler
    csrr a0, scause
ffffffe0002000ea:	14202573          	csrr	a0,scause
    csrr a1, sepc
ffffffe0002000ee:	141025f3          	csrr	a1,sepc
    mv a2, sp
ffffffe0002000f2:	860a                	mv	a2,sp
    call trap_handler
ffffffe0002000f4:	59e010ef          	jal	ra,ffffffe000201692 <trap_handler>

    # 3. restore sepc and 32 registers (x2(sp) should be restore last) from stack
    # Restore sepc, stval, sscratch
    ld t0, reg_size * 28(sp)
ffffffe0002000f8:	728e                	ld	t0,224(sp)
    csrw sepc, t0
ffffffe0002000fa:	14129073          	csrw	sepc,t0
    ld t1, reg_size * 29(sp)
ffffffe0002000fe:	732e                	ld	t1,232(sp)
    csrw stval, t1
ffffffe000200100:	14331073          	csrw	stval,t1
    ld t2, reg_size * 30(sp)
ffffffe000200104:	73ce                	ld	t2,240(sp)
    csrw sscratch, t2
ffffffe000200106:	14039073          	csrw	sscratch,t2
    ld ra, 0(sp)                    # Restore return address (ra)
ffffffe00020010a:	6082                	ld	ra,0(sp)
    # Restore a[0] to a[7]
    ld a0, reg_size * 1(sp)
ffffffe00020010c:	6522                	ld	a0,8(sp)
    ld a1, reg_size * 2(sp)
ffffffe00020010e:	65c2                	ld	a1,16(sp)
    ld a2, reg_size * 3(sp)
ffffffe000200110:	6662                	ld	a2,24(sp)
    ld a3, reg_size * 4(sp)
ffffffe000200112:	7682                	ld	a3,32(sp)
    ld a4, reg_size * 5(sp)
ffffffe000200114:	7722                	ld	a4,40(sp)
    ld a5, reg_size * 6(sp)
ffffffe000200116:	77c2                	ld	a5,48(sp)
    ld a6, reg_size * 7(sp)
ffffffe000200118:	7862                	ld	a6,56(sp)
    ld a7, reg_size * 8(sp)
ffffffe00020011a:	6886                	ld	a7,64(sp)

    # Restore t[0] to t[6]
    ld t0, reg_size * 9(sp)
ffffffe00020011c:	62a6                	ld	t0,72(sp)
    ld t1, reg_size * 10(sp)
ffffffe00020011e:	6346                	ld	t1,80(sp)
    ld t2, reg_size * 11(sp)
ffffffe000200120:	63e6                	ld	t2,88(sp)
    ld t3, reg_size * 12(sp)
ffffffe000200122:	7e06                	ld	t3,96(sp)
    ld t4, reg_size * 13(sp)
ffffffe000200124:	7ea6                	ld	t4,104(sp)
    ld t5, reg_size * 14(sp)
ffffffe000200126:	7f46                	ld	t5,112(sp)
    ld t6, reg_size * 15(sp)
ffffffe000200128:	7fe6                	ld	t6,120(sp)

    # Restore s[0] to s[11]
    ld s0, reg_size * 16(sp)
ffffffe00020012a:	640a                	ld	s0,128(sp)
    ld s1, reg_size * 17(sp)
ffffffe00020012c:	64aa                	ld	s1,136(sp)
    ld s2, reg_size * 18(sp)
ffffffe00020012e:	694a                	ld	s2,144(sp)
    ld s3, reg_size * 19(sp)
ffffffe000200130:	69ea                	ld	s3,152(sp)
    ld s4, reg_size * 20(sp)
ffffffe000200132:	7a0a                	ld	s4,160(sp)
    ld s5, reg_size * 21(sp)
ffffffe000200134:	7aaa                	ld	s5,168(sp)
    ld s6, reg_size * 22(sp)
ffffffe000200136:	7b4a                	ld	s6,176(sp)
    ld s7, reg_size * 23(sp)
ffffffe000200138:	7bea                	ld	s7,184(sp)
    ld s8, reg_size * 24(sp)
ffffffe00020013a:	6c0e                	ld	s8,192(sp)
    ld s9, reg_size * 25(sp)
ffffffe00020013c:	6cae                	ld	s9,200(sp)
    ld s10, reg_size * 26(sp)
ffffffe00020013e:	6d4e                	ld	s10,208(sp)
    ld s11, reg_size * 27(sp)
ffffffe000200140:	6dee                	ld	s11,216(sp)

    # 4. Restore stack pointer and return to user space
    addi sp, sp, (31 * reg_size)
ffffffe000200142:	0f810113          	addi	sp,sp,248

    # 4. switch back to user stack
    csrrw sp,sscratch,sp 
ffffffe000200146:	14011173          	csrrw	sp,sscratch,sp
    bne sp, zero, skip_sp_restore
ffffffe00020014a:	00011463          	bnez	sp,ffffffe000200152 <skip_sp_restore>
    csrrw sp,sscratch,sp
ffffffe00020014e:	14011173          	csrrw	sp,sscratch,sp

ffffffe000200152 <skip_sp_restore>:

skip_sp_restore:
    # 5. return from trap
    sret
ffffffe000200152:	10200073          	sret

ffffffe000200156 <__dummy>:
    .extern dummy         
    .globl __dummy        
__dummy:

    # 切换用户栈
    csrr t0,sscratch   # 读取用户态栈
ffffffe000200156:	140022f3          	csrr	t0,sscratch
    csrw sscratch, sp   # 保存内核栈到 sscratch 寄存器
ffffffe00020015a:	14011073          	csrw	sscratch,sp
    mv sp, t0          
ffffffe00020015e:	8116                	mv	sp,t0
    # 将 dummy 函数的地址加载到 t0 寄存器中
    # la t0, dummy          
    # 将 dummy 函数的地址写入 sepc 寄存器
    # csrw sepc, t0         
    # 从 S 模式中返回到 dummy 函数
    sret            
ffffffe000200160:	10200073          	sret

ffffffe000200164 <__switch_to>:

.globl __switch_to
__switch_to:
    # 使用临时寄存器 t0 和 t1 来保存偏移后的地址
    add t0, a0, 32  # t0 = prev->thread 的地址
ffffffe000200164:	02050293          	addi	t0,a0,32
    add t1, a1, 32  # t1 = next->thread 的地址
ffffffe000200168:	02058313          	addi	t1,a1,32
    
    # 保存 prev 线程的 ra 和 sp
    sd ra, 0(t0)
ffffffe00020016c:	0012b023          	sd	ra,0(t0)
    sd sp, 8(t0)
ffffffe000200170:	0022b423          	sd	sp,8(t0)
    
    # 保存 s0 ~ s11 到 prev->thread.s[0] ~ prev->thread.s[11]
    sd s0, 16(t0)
ffffffe000200174:	0082b823          	sd	s0,16(t0)
    sd s1, 24(t0)
ffffffe000200178:	0092bc23          	sd	s1,24(t0)
    sd s2, 32(t0)
ffffffe00020017c:	0322b023          	sd	s2,32(t0)
    sd s3, 40(t0)
ffffffe000200180:	0332b423          	sd	s3,40(t0)
    sd s4, 48(t0)
ffffffe000200184:	0342b823          	sd	s4,48(t0)
    sd s5, 56(t0)
ffffffe000200188:	0352bc23          	sd	s5,56(t0)
    sd s6, 64(t0)
ffffffe00020018c:	0562b023          	sd	s6,64(t0)
    sd s7, 72(t0)
ffffffe000200190:	0572b423          	sd	s7,72(t0)
    sd s8, 80(t0)
ffffffe000200194:	0582b823          	sd	s8,80(t0)
    sd s9, 88(t0)
ffffffe000200198:	0592bc23          	sd	s9,88(t0)
    sd s10, 96(t0)
ffffffe00020019c:	07a2b023          	sd	s10,96(t0)
    sd s11, 104(t0)
ffffffe0002001a0:	07b2b423          	sd	s11,104(t0)

    # 保存 sepc, sstatus, sscratch 到 prev->thread
    csrr t2,sepc
ffffffe0002001a4:	141023f3          	csrr	t2,sepc
    sd t2, 112(t0)
ffffffe0002001a8:	0672b823          	sd	t2,112(t0)
    csrr t2,sstatus
ffffffe0002001ac:	100023f3          	csrr	t2,sstatus
    sd t2, 120(t0)
ffffffe0002001b0:	0672bc23          	sd	t2,120(t0)
    csrr t2,sscratch
ffffffe0002001b4:	140023f3          	csrr	t2,sscratch
    sd t2, 128(t0)
ffffffe0002001b8:	0872b023          	sd	t2,128(t0)

    # 恢复 next 线程的上下文 ra 和 sp
    ld ra, 0(t1)
ffffffe0002001bc:	00033083          	ld	ra,0(t1)
    ld sp, 8(t1)
ffffffe0002001c0:	00833103          	ld	sp,8(t1)

    # 恢复 s0 ~ s11 从 next->thread.s[0] ~ next->thread.s[11]
    ld s0, 16(t1)
ffffffe0002001c4:	01033403          	ld	s0,16(t1)
    ld s1, 24(t1)
ffffffe0002001c8:	01833483          	ld	s1,24(t1)
    ld s2, 32(t1)
ffffffe0002001cc:	02033903          	ld	s2,32(t1)
    ld s3, 40(t1)
ffffffe0002001d0:	02833983          	ld	s3,40(t1)
    ld s4, 48(t1)
ffffffe0002001d4:	03033a03          	ld	s4,48(t1)
    ld s5, 56(t1)
ffffffe0002001d8:	03833a83          	ld	s5,56(t1)
    ld s6, 64(t1)
ffffffe0002001dc:	04033b03          	ld	s6,64(t1)
    ld s7, 72(t1)
ffffffe0002001e0:	04833b83          	ld	s7,72(t1)
    ld s8, 80(t1)
ffffffe0002001e4:	05033c03          	ld	s8,80(t1)
    ld s9, 88(t1)
ffffffe0002001e8:	05833c83          	ld	s9,88(t1)
    ld s10, 96(t1)
ffffffe0002001ec:	06033d03          	ld	s10,96(t1)
    ld s11, 104(t1)
ffffffe0002001f0:	06833d83          	ld	s11,104(t1)
    
    # 恢复 sepc, sstatus, sscratch 从 next->thread
    ld t2, 112(t1)
ffffffe0002001f4:	07033383          	ld	t2,112(t1)
    csrw sepc, t2
ffffffe0002001f8:	14139073          	csrw	sepc,t2
    ld t2, 120(t1)
ffffffe0002001fc:	07833383          	ld	t2,120(t1)
    csrw sstatus, t2
ffffffe000200200:	10039073          	csrw	sstatus,t2
    ld t2, 128(t1)
ffffffe000200204:	08033383          	ld	t2,128(t1)
    csrw sscratch, t2
ffffffe000200208:	14039073          	csrw	sscratch,t2

    # 切换页表
    ld t2, 136(t1) # next->thread->pgdir
ffffffe00020020c:	08833383          	ld	t2,136(t1)
    srli t2, t2, 12             # 将 t2 右移 12 位，得到物理页号 PPN
ffffffe000200210:	00c3d393          	srli	t2,t2,0xc
    li t3, (8 << 60)            # 设置 satp 的 MODE 字段为 Sv39 (8)
ffffffe000200214:	fff00e1b          	addiw	t3,zero,-1
ffffffe000200218:	1e7e                	slli	t3,t3,0x3f
    or t2, t2, t3               # 将 t2 的 MODE 字段设置为 Sv39
ffffffe00020021a:	01c3e3b3          	or	t2,t2,t3
    sfence.vma zero, zero # 刷新页表
ffffffe00020021e:	12000073          	sfence.vma
    csrw satp, t2               # 写入 satp，启用分页模式
ffffffe000200222:	18039073          	csrw	satp,t2

    # 返回到恢复的上下文
    ret
ffffffe000200226:	8082                	ret
	...

ffffffe00020022a <get_cycles>:
#include "printk.h"

// QEMU 中时钟的频率是 10MHz，也就是 1 秒钟相当于 10000000 个时钟周期
uint64_t TIMECLOCK = 10000000;

uint64_t get_cycles(void) {
ffffffe00020022a:	1101                	addi	sp,sp,-32
ffffffe00020022c:	ec22                	sd	s0,24(sp)
ffffffe00020022e:	1000                	addi	s0,sp,32
    //64位
#if __riscv_xlen == 64
  uint64_t n;
  __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffe000200230:	c01027f3          	rdtime	a5
ffffffe000200234:	fef43423          	sd	a5,-24(s0)
  return n;
ffffffe000200238:	fe843783          	ld	a5,-24(s0)
      "rdtimeh %2\n"
      "bne %0, %2, 1b"
      : "=&r"(hi), "=&r"(lo), "=&r"(tmp));
  return ((uint64_t)hi << 32) | lo;
#endif
}
ffffffe00020023c:	853e                	mv	a0,a5
ffffffe00020023e:	6462                	ld	s0,24(sp)
ffffffe000200240:	6105                	addi	sp,sp,32
ffffffe000200242:	8082                	ret

ffffffe000200244 <clock_set_next_event>:


void clock_set_next_event() {
ffffffe000200244:	1101                	addi	sp,sp,-32
ffffffe000200246:	ec06                	sd	ra,24(sp)
ffffffe000200248:	e822                	sd	s0,16(sp)
ffffffe00020024a:	1000                	addi	s0,sp,32
    //printk("enter clock\n");
    // 获取当前的时钟周期数
    uint64_t next = get_cycles() + TIMECLOCK;
ffffffe00020024c:	fdfff0ef          	jal	ra,ffffffe00020022a <get_cycles>
ffffffe000200250:	872a                	mv	a4,a0
ffffffe000200252:	00006797          	auipc	a5,0x6
ffffffe000200256:	dae78793          	addi	a5,a5,-594 # ffffffe000206000 <TIMECLOCK>
ffffffe00020025a:	639c                	ld	a5,0(a5)
ffffffe00020025c:	97ba                	add	a5,a5,a4
ffffffe00020025e:	fef43423          	sd	a5,-24(s0)
    // 使用 sbi_set_timer 设置下一个时钟中断事件
    sbi_set_timer(next);
ffffffe000200262:	fe843503          	ld	a0,-24(s0)
ffffffe000200266:	4cf000ef          	jal	ra,ffffffe000200f34 <sbi_set_timer>
ffffffe00020026a:	0001                	nop
ffffffe00020026c:	60e2                	ld	ra,24(sp)
ffffffe00020026e:	6442                	ld	s0,16(sp)
ffffffe000200270:	6105                	addi	sp,sp,32
ffffffe000200272:	8082                	ret

ffffffe000200274 <fixsize>:
#define MAX(a, b) ((a) > (b) ? (a) : (b))

void *free_page_start = &_ekernel;
struct buddy buddy;

static uint64_t fixsize(uint64_t size) {
ffffffe000200274:	1101                	addi	sp,sp,-32
ffffffe000200276:	ec22                	sd	s0,24(sp)
ffffffe000200278:	1000                	addi	s0,sp,32
ffffffe00020027a:	fea43423          	sd	a0,-24(s0)
    size --;
ffffffe00020027e:	fe843783          	ld	a5,-24(s0)
ffffffe000200282:	17fd                	addi	a5,a5,-1
ffffffe000200284:	fef43423          	sd	a5,-24(s0)
    size |= size >> 1;
ffffffe000200288:	fe843783          	ld	a5,-24(s0)
ffffffe00020028c:	8385                	srli	a5,a5,0x1
ffffffe00020028e:	fe843703          	ld	a4,-24(s0)
ffffffe000200292:	8fd9                	or	a5,a5,a4
ffffffe000200294:	fef43423          	sd	a5,-24(s0)
    size |= size >> 2;
ffffffe000200298:	fe843783          	ld	a5,-24(s0)
ffffffe00020029c:	8389                	srli	a5,a5,0x2
ffffffe00020029e:	fe843703          	ld	a4,-24(s0)
ffffffe0002002a2:	8fd9                	or	a5,a5,a4
ffffffe0002002a4:	fef43423          	sd	a5,-24(s0)
    size |= size >> 4;
ffffffe0002002a8:	fe843783          	ld	a5,-24(s0)
ffffffe0002002ac:	8391                	srli	a5,a5,0x4
ffffffe0002002ae:	fe843703          	ld	a4,-24(s0)
ffffffe0002002b2:	8fd9                	or	a5,a5,a4
ffffffe0002002b4:	fef43423          	sd	a5,-24(s0)
    size |= size >> 8;
ffffffe0002002b8:	fe843783          	ld	a5,-24(s0)
ffffffe0002002bc:	83a1                	srli	a5,a5,0x8
ffffffe0002002be:	fe843703          	ld	a4,-24(s0)
ffffffe0002002c2:	8fd9                	or	a5,a5,a4
ffffffe0002002c4:	fef43423          	sd	a5,-24(s0)
    size |= size >> 16;
ffffffe0002002c8:	fe843783          	ld	a5,-24(s0)
ffffffe0002002cc:	83c1                	srli	a5,a5,0x10
ffffffe0002002ce:	fe843703          	ld	a4,-24(s0)
ffffffe0002002d2:	8fd9                	or	a5,a5,a4
ffffffe0002002d4:	fef43423          	sd	a5,-24(s0)
    size |= size >> 32;
ffffffe0002002d8:	fe843783          	ld	a5,-24(s0)
ffffffe0002002dc:	9381                	srli	a5,a5,0x20
ffffffe0002002de:	fe843703          	ld	a4,-24(s0)
ffffffe0002002e2:	8fd9                	or	a5,a5,a4
ffffffe0002002e4:	fef43423          	sd	a5,-24(s0)
    return size + 1;
ffffffe0002002e8:	fe843783          	ld	a5,-24(s0)
ffffffe0002002ec:	0785                	addi	a5,a5,1
}
ffffffe0002002ee:	853e                	mv	a0,a5
ffffffe0002002f0:	6462                	ld	s0,24(sp)
ffffffe0002002f2:	6105                	addi	sp,sp,32
ffffffe0002002f4:	8082                	ret

ffffffe0002002f6 <buddy_init>:

void buddy_init() {
ffffffe0002002f6:	7179                	addi	sp,sp,-48
ffffffe0002002f8:	f406                	sd	ra,40(sp)
ffffffe0002002fa:	f022                	sd	s0,32(sp)
ffffffe0002002fc:	1800                	addi	s0,sp,48
    uint64_t buddy_size = (uint64_t)PHY_SIZE / PGSIZE;
ffffffe0002002fe:	67a1                	lui	a5,0x8
ffffffe000200300:	fef43423          	sd	a5,-24(s0)

    if (!IS_POWER_OF_2(buddy_size))
ffffffe000200304:	fe843783          	ld	a5,-24(s0)
ffffffe000200308:	fff78713          	addi	a4,a5,-1 # 7fff <PGSIZE+0x6fff>
ffffffe00020030c:	fe843783          	ld	a5,-24(s0)
ffffffe000200310:	8ff9                	and	a5,a5,a4
ffffffe000200312:	c799                	beqz	a5,ffffffe000200320 <buddy_init+0x2a>
        buddy_size = fixsize(buddy_size);
ffffffe000200314:	fe843503          	ld	a0,-24(s0)
ffffffe000200318:	f5dff0ef          	jal	ra,ffffffe000200274 <fixsize>
ffffffe00020031c:	fea43423          	sd	a0,-24(s0)

    buddy.size = buddy_size;
ffffffe000200320:	0000b797          	auipc	a5,0xb
ffffffe000200324:	d1878793          	addi	a5,a5,-744 # ffffffe00020b038 <buddy>
ffffffe000200328:	fe843703          	ld	a4,-24(s0)
ffffffe00020032c:	e398                	sd	a4,0(a5)
    buddy.bitmap = free_page_start;
ffffffe00020032e:	00006797          	auipc	a5,0x6
ffffffe000200332:	cda78793          	addi	a5,a5,-806 # ffffffe000206008 <free_page_start>
ffffffe000200336:	6398                	ld	a4,0(a5)
ffffffe000200338:	0000b797          	auipc	a5,0xb
ffffffe00020033c:	d0078793          	addi	a5,a5,-768 # ffffffe00020b038 <buddy>
ffffffe000200340:	e798                	sd	a4,8(a5)
    free_page_start += 2 * buddy.size * sizeof(*buddy.bitmap);
ffffffe000200342:	00006797          	auipc	a5,0x6
ffffffe000200346:	cc678793          	addi	a5,a5,-826 # ffffffe000206008 <free_page_start>
ffffffe00020034a:	6398                	ld	a4,0(a5)
ffffffe00020034c:	0000b797          	auipc	a5,0xb
ffffffe000200350:	cec78793          	addi	a5,a5,-788 # ffffffe00020b038 <buddy>
ffffffe000200354:	639c                	ld	a5,0(a5)
ffffffe000200356:	0792                	slli	a5,a5,0x4
ffffffe000200358:	973e                	add	a4,a4,a5
ffffffe00020035a:	00006797          	auipc	a5,0x6
ffffffe00020035e:	cae78793          	addi	a5,a5,-850 # ffffffe000206008 <free_page_start>
ffffffe000200362:	e398                	sd	a4,0(a5)
    memset(buddy.bitmap, 0, 2 * buddy.size * sizeof(*buddy.bitmap));
ffffffe000200364:	0000b797          	auipc	a5,0xb
ffffffe000200368:	cd478793          	addi	a5,a5,-812 # ffffffe00020b038 <buddy>
ffffffe00020036c:	6798                	ld	a4,8(a5)
ffffffe00020036e:	0000b797          	auipc	a5,0xb
ffffffe000200372:	cca78793          	addi	a5,a5,-822 # ffffffe00020b038 <buddy>
ffffffe000200376:	639c                	ld	a5,0(a5)
ffffffe000200378:	0792                	slli	a5,a5,0x4
ffffffe00020037a:	863e                	mv	a2,a5
ffffffe00020037c:	4581                	li	a1,0
ffffffe00020037e:	853a                	mv	a0,a4
ffffffe000200380:	56e020ef          	jal	ra,ffffffe0002028ee <memset>

    uint64_t node_size = buddy.size * 2;
ffffffe000200384:	0000b797          	auipc	a5,0xb
ffffffe000200388:	cb478793          	addi	a5,a5,-844 # ffffffe00020b038 <buddy>
ffffffe00020038c:	639c                	ld	a5,0(a5)
ffffffe00020038e:	0786                	slli	a5,a5,0x1
ffffffe000200390:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < 2 * buddy.size - 1; ++i) {
ffffffe000200394:	fc043c23          	sd	zero,-40(s0)
ffffffe000200398:	a83d                	j	ffffffe0002003d6 <buddy_init+0xe0>
        if (IS_POWER_OF_2(i + 1))
ffffffe00020039a:	fd843783          	ld	a5,-40(s0)
ffffffe00020039e:	00178713          	addi	a4,a5,1
ffffffe0002003a2:	fd843783          	ld	a5,-40(s0)
ffffffe0002003a6:	8ff9                	and	a5,a5,a4
ffffffe0002003a8:	e791                	bnez	a5,ffffffe0002003b4 <buddy_init+0xbe>
            node_size /= 2;
ffffffe0002003aa:	fe043783          	ld	a5,-32(s0)
ffffffe0002003ae:	8385                	srli	a5,a5,0x1
ffffffe0002003b0:	fef43023          	sd	a5,-32(s0)
        buddy.bitmap[i] = node_size;
ffffffe0002003b4:	0000b797          	auipc	a5,0xb
ffffffe0002003b8:	c8478793          	addi	a5,a5,-892 # ffffffe00020b038 <buddy>
ffffffe0002003bc:	6798                	ld	a4,8(a5)
ffffffe0002003be:	fd843783          	ld	a5,-40(s0)
ffffffe0002003c2:	078e                	slli	a5,a5,0x3
ffffffe0002003c4:	97ba                	add	a5,a5,a4
ffffffe0002003c6:	fe043703          	ld	a4,-32(s0)
ffffffe0002003ca:	e398                	sd	a4,0(a5)
    for (uint64_t i = 0; i < 2 * buddy.size - 1; ++i) {
ffffffe0002003cc:	fd843783          	ld	a5,-40(s0)
ffffffe0002003d0:	0785                	addi	a5,a5,1
ffffffe0002003d2:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002003d6:	0000b797          	auipc	a5,0xb
ffffffe0002003da:	c6278793          	addi	a5,a5,-926 # ffffffe00020b038 <buddy>
ffffffe0002003de:	639c                	ld	a5,0(a5)
ffffffe0002003e0:	0786                	slli	a5,a5,0x1
ffffffe0002003e2:	17fd                	addi	a5,a5,-1
ffffffe0002003e4:	fd843703          	ld	a4,-40(s0)
ffffffe0002003e8:	faf769e3          	bltu	a4,a5,ffffffe00020039a <buddy_init+0xa4>
    }

    for (uint64_t pfn = 0; (uint64_t)PFN2PHYS(pfn) < VA2PA((uint64_t)free_page_start); ++pfn) {
ffffffe0002003ec:	fc043823          	sd	zero,-48(s0)
ffffffe0002003f0:	a809                	j	ffffffe000200402 <buddy_init+0x10c>
        buddy_alloc(1);
ffffffe0002003f2:	4505                	li	a0,1
ffffffe0002003f4:	174000ef          	jal	ra,ffffffe000200568 <buddy_alloc>
    for (uint64_t pfn = 0; (uint64_t)PFN2PHYS(pfn) < VA2PA((uint64_t)free_page_start); ++pfn) {
ffffffe0002003f8:	fd043783          	ld	a5,-48(s0)
ffffffe0002003fc:	0785                	addi	a5,a5,1
ffffffe0002003fe:	fcf43823          	sd	a5,-48(s0)
ffffffe000200402:	fd043783          	ld	a5,-48(s0)
ffffffe000200406:	00c79713          	slli	a4,a5,0xc
ffffffe00020040a:	4785                	li	a5,1
ffffffe00020040c:	07fe                	slli	a5,a5,0x1f
ffffffe00020040e:	973e                	add	a4,a4,a5
ffffffe000200410:	00006797          	auipc	a5,0x6
ffffffe000200414:	bf878793          	addi	a5,a5,-1032 # ffffffe000206008 <free_page_start>
ffffffe000200418:	639c                	ld	a5,0(a5)
ffffffe00020041a:	86be                	mv	a3,a5
ffffffe00020041c:	04100793          	li	a5,65
ffffffe000200420:	07fe                	slli	a5,a5,0x1f
ffffffe000200422:	97b6                	add	a5,a5,a3
ffffffe000200424:	fcf767e3          	bltu	a4,a5,ffffffe0002003f2 <buddy_init+0xfc>
    }

    printk("...buddy_init done!\n");
ffffffe000200428:	00005517          	auipc	a0,0x5
ffffffe00020042c:	bd850513          	addi	a0,a0,-1064 # ffffffe000205000 <_srodata>
ffffffe000200430:	3f0020ef          	jal	ra,ffffffe000202820 <printk>
    return;
ffffffe000200434:	0001                	nop
}
ffffffe000200436:	70a2                	ld	ra,40(sp)
ffffffe000200438:	7402                	ld	s0,32(sp)
ffffffe00020043a:	6145                	addi	sp,sp,48
ffffffe00020043c:	8082                	ret

ffffffe00020043e <buddy_free>:

void buddy_free(uint64_t pfn) {
ffffffe00020043e:	7139                	addi	sp,sp,-64
ffffffe000200440:	fc22                	sd	s0,56(sp)
ffffffe000200442:	0080                	addi	s0,sp,64
ffffffe000200444:	fca43423          	sd	a0,-56(s0)
    uint64_t node_size, index = 0;
ffffffe000200448:	fe043023          	sd	zero,-32(s0)
    uint64_t left_longest, right_longest;

    node_size = 1;
ffffffe00020044c:	4785                	li	a5,1
ffffffe00020044e:	fef43423          	sd	a5,-24(s0)
    index = pfn + buddy.size - 1;
ffffffe000200452:	0000b797          	auipc	a5,0xb
ffffffe000200456:	be678793          	addi	a5,a5,-1050 # ffffffe00020b038 <buddy>
ffffffe00020045a:	6398                	ld	a4,0(a5)
ffffffe00020045c:	fc843783          	ld	a5,-56(s0)
ffffffe000200460:	97ba                	add	a5,a5,a4
ffffffe000200462:	17fd                	addi	a5,a5,-1
ffffffe000200464:	fef43023          	sd	a5,-32(s0)

    for (; buddy.bitmap[index]; index = PARENT(index)) {
ffffffe000200468:	a005                	j	ffffffe000200488 <buddy_free+0x4a>
        node_size *= 2;
ffffffe00020046a:	fe843783          	ld	a5,-24(s0)
ffffffe00020046e:	0786                	slli	a5,a5,0x1
ffffffe000200470:	fef43423          	sd	a5,-24(s0)
        if (index == 0)
ffffffe000200474:	fe043783          	ld	a5,-32(s0)
ffffffe000200478:	c785                	beqz	a5,ffffffe0002004a0 <buddy_free+0x62>
    for (; buddy.bitmap[index]; index = PARENT(index)) {
ffffffe00020047a:	fe043783          	ld	a5,-32(s0)
ffffffe00020047e:	0785                	addi	a5,a5,1
ffffffe000200480:	8385                	srli	a5,a5,0x1
ffffffe000200482:	17fd                	addi	a5,a5,-1
ffffffe000200484:	fef43023          	sd	a5,-32(s0)
ffffffe000200488:	0000b797          	auipc	a5,0xb
ffffffe00020048c:	bb078793          	addi	a5,a5,-1104 # ffffffe00020b038 <buddy>
ffffffe000200490:	6798                	ld	a4,8(a5)
ffffffe000200492:	fe043783          	ld	a5,-32(s0)
ffffffe000200496:	078e                	slli	a5,a5,0x3
ffffffe000200498:	97ba                	add	a5,a5,a4
ffffffe00020049a:	639c                	ld	a5,0(a5)
ffffffe00020049c:	f7f9                	bnez	a5,ffffffe00020046a <buddy_free+0x2c>
ffffffe00020049e:	a011                	j	ffffffe0002004a2 <buddy_free+0x64>
            break;
ffffffe0002004a0:	0001                	nop
    }

    buddy.bitmap[index] = node_size;
ffffffe0002004a2:	0000b797          	auipc	a5,0xb
ffffffe0002004a6:	b9678793          	addi	a5,a5,-1130 # ffffffe00020b038 <buddy>
ffffffe0002004aa:	6798                	ld	a4,8(a5)
ffffffe0002004ac:	fe043783          	ld	a5,-32(s0)
ffffffe0002004b0:	078e                	slli	a5,a5,0x3
ffffffe0002004b2:	97ba                	add	a5,a5,a4
ffffffe0002004b4:	fe843703          	ld	a4,-24(s0)
ffffffe0002004b8:	e398                	sd	a4,0(a5)

    while (index) {
ffffffe0002004ba:	a879                	j	ffffffe000200558 <buddy_free+0x11a>
        index = PARENT(index);
ffffffe0002004bc:	fe043783          	ld	a5,-32(s0)
ffffffe0002004c0:	0785                	addi	a5,a5,1
ffffffe0002004c2:	8385                	srli	a5,a5,0x1
ffffffe0002004c4:	17fd                	addi	a5,a5,-1
ffffffe0002004c6:	fef43023          	sd	a5,-32(s0)
        node_size *= 2;
ffffffe0002004ca:	fe843783          	ld	a5,-24(s0)
ffffffe0002004ce:	0786                	slli	a5,a5,0x1
ffffffe0002004d0:	fef43423          	sd	a5,-24(s0)

        left_longest = buddy.bitmap[LEFT_LEAF(index)];
ffffffe0002004d4:	0000b797          	auipc	a5,0xb
ffffffe0002004d8:	b6478793          	addi	a5,a5,-1180 # ffffffe00020b038 <buddy>
ffffffe0002004dc:	6798                	ld	a4,8(a5)
ffffffe0002004de:	fe043783          	ld	a5,-32(s0)
ffffffe0002004e2:	0792                	slli	a5,a5,0x4
ffffffe0002004e4:	07a1                	addi	a5,a5,8
ffffffe0002004e6:	97ba                	add	a5,a5,a4
ffffffe0002004e8:	639c                	ld	a5,0(a5)
ffffffe0002004ea:	fcf43c23          	sd	a5,-40(s0)
        right_longest = buddy.bitmap[RIGHT_LEAF(index)];
ffffffe0002004ee:	0000b797          	auipc	a5,0xb
ffffffe0002004f2:	b4a78793          	addi	a5,a5,-1206 # ffffffe00020b038 <buddy>
ffffffe0002004f6:	6798                	ld	a4,8(a5)
ffffffe0002004f8:	fe043783          	ld	a5,-32(s0)
ffffffe0002004fc:	0785                	addi	a5,a5,1
ffffffe0002004fe:	0792                	slli	a5,a5,0x4
ffffffe000200500:	97ba                	add	a5,a5,a4
ffffffe000200502:	639c                	ld	a5,0(a5)
ffffffe000200504:	fcf43823          	sd	a5,-48(s0)

        if (left_longest + right_longest == node_size) 
ffffffe000200508:	fd843703          	ld	a4,-40(s0)
ffffffe00020050c:	fd043783          	ld	a5,-48(s0)
ffffffe000200510:	97ba                	add	a5,a5,a4
ffffffe000200512:	fe843703          	ld	a4,-24(s0)
ffffffe000200516:	00f71f63          	bne	a4,a5,ffffffe000200534 <buddy_free+0xf6>
            buddy.bitmap[index] = node_size;
ffffffe00020051a:	0000b797          	auipc	a5,0xb
ffffffe00020051e:	b1e78793          	addi	a5,a5,-1250 # ffffffe00020b038 <buddy>
ffffffe000200522:	6798                	ld	a4,8(a5)
ffffffe000200524:	fe043783          	ld	a5,-32(s0)
ffffffe000200528:	078e                	slli	a5,a5,0x3
ffffffe00020052a:	97ba                	add	a5,a5,a4
ffffffe00020052c:	fe843703          	ld	a4,-24(s0)
ffffffe000200530:	e398                	sd	a4,0(a5)
ffffffe000200532:	a01d                	j	ffffffe000200558 <buddy_free+0x11a>
        else
            buddy.bitmap[index] = MAX(left_longest, right_longest);
ffffffe000200534:	0000b797          	auipc	a5,0xb
ffffffe000200538:	b0478793          	addi	a5,a5,-1276 # ffffffe00020b038 <buddy>
ffffffe00020053c:	6798                	ld	a4,8(a5)
ffffffe00020053e:	fe043783          	ld	a5,-32(s0)
ffffffe000200542:	078e                	slli	a5,a5,0x3
ffffffe000200544:	00f706b3          	add	a3,a4,a5
ffffffe000200548:	fd843703          	ld	a4,-40(s0)
ffffffe00020054c:	fd043783          	ld	a5,-48(s0)
ffffffe000200550:	00e7f363          	bgeu	a5,a4,ffffffe000200556 <buddy_free+0x118>
ffffffe000200554:	87ba                	mv	a5,a4
ffffffe000200556:	e29c                	sd	a5,0(a3)
    while (index) {
ffffffe000200558:	fe043783          	ld	a5,-32(s0)
ffffffe00020055c:	f3a5                	bnez	a5,ffffffe0002004bc <buddy_free+0x7e>
    }
}
ffffffe00020055e:	0001                	nop
ffffffe000200560:	0001                	nop
ffffffe000200562:	7462                	ld	s0,56(sp)
ffffffe000200564:	6121                	addi	sp,sp,64
ffffffe000200566:	8082                	ret

ffffffe000200568 <buddy_alloc>:

uint64_t buddy_alloc(uint64_t nrpages) {
ffffffe000200568:	7139                	addi	sp,sp,-64
ffffffe00020056a:	fc06                	sd	ra,56(sp)
ffffffe00020056c:	f822                	sd	s0,48(sp)
ffffffe00020056e:	0080                	addi	s0,sp,64
ffffffe000200570:	fca43423          	sd	a0,-56(s0)
    uint64_t index = 0;
ffffffe000200574:	fe043423          	sd	zero,-24(s0)
    uint64_t node_size;
    uint64_t pfn = 0;
ffffffe000200578:	fc043c23          	sd	zero,-40(s0)

    if (nrpages <= 0)
ffffffe00020057c:	fc843783          	ld	a5,-56(s0)
ffffffe000200580:	e789                	bnez	a5,ffffffe00020058a <buddy_alloc+0x22>
        nrpages = 1;
ffffffe000200582:	4785                	li	a5,1
ffffffe000200584:	fcf43423          	sd	a5,-56(s0)
ffffffe000200588:	a839                	j	ffffffe0002005a6 <buddy_alloc+0x3e>
    else if (!IS_POWER_OF_2(nrpages))
ffffffe00020058a:	fc843783          	ld	a5,-56(s0)
ffffffe00020058e:	fff78713          	addi	a4,a5,-1
ffffffe000200592:	fc843783          	ld	a5,-56(s0)
ffffffe000200596:	8ff9                	and	a5,a5,a4
ffffffe000200598:	c799                	beqz	a5,ffffffe0002005a6 <buddy_alloc+0x3e>
        nrpages = fixsize(nrpages);
ffffffe00020059a:	fc843503          	ld	a0,-56(s0)
ffffffe00020059e:	cd7ff0ef          	jal	ra,ffffffe000200274 <fixsize>
ffffffe0002005a2:	fca43423          	sd	a0,-56(s0)

    if (buddy.bitmap[index] < nrpages)
ffffffe0002005a6:	0000b797          	auipc	a5,0xb
ffffffe0002005aa:	a9278793          	addi	a5,a5,-1390 # ffffffe00020b038 <buddy>
ffffffe0002005ae:	6798                	ld	a4,8(a5)
ffffffe0002005b0:	fe843783          	ld	a5,-24(s0)
ffffffe0002005b4:	078e                	slli	a5,a5,0x3
ffffffe0002005b6:	97ba                	add	a5,a5,a4
ffffffe0002005b8:	639c                	ld	a5,0(a5)
ffffffe0002005ba:	fc843703          	ld	a4,-56(s0)
ffffffe0002005be:	00e7f463          	bgeu	a5,a4,ffffffe0002005c6 <buddy_alloc+0x5e>
        return 0;
ffffffe0002005c2:	4781                	li	a5,0
ffffffe0002005c4:	a8ed                	j	ffffffe0002006be <buddy_alloc+0x156>

    for(node_size = buddy.size; node_size != nrpages; node_size /= 2 ) {
ffffffe0002005c6:	0000b797          	auipc	a5,0xb
ffffffe0002005ca:	a7278793          	addi	a5,a5,-1422 # ffffffe00020b038 <buddy>
ffffffe0002005ce:	639c                	ld	a5,0(a5)
ffffffe0002005d0:	fef43023          	sd	a5,-32(s0)
ffffffe0002005d4:	a091                	j	ffffffe000200618 <buddy_alloc+0xb0>
        if (buddy.bitmap[LEFT_LEAF(index)] >= nrpages)
ffffffe0002005d6:	0000b797          	auipc	a5,0xb
ffffffe0002005da:	a6278793          	addi	a5,a5,-1438 # ffffffe00020b038 <buddy>
ffffffe0002005de:	6798                	ld	a4,8(a5)
ffffffe0002005e0:	fe843783          	ld	a5,-24(s0)
ffffffe0002005e4:	0792                	slli	a5,a5,0x4
ffffffe0002005e6:	07a1                	addi	a5,a5,8
ffffffe0002005e8:	97ba                	add	a5,a5,a4
ffffffe0002005ea:	639c                	ld	a5,0(a5)
ffffffe0002005ec:	fc843703          	ld	a4,-56(s0)
ffffffe0002005f0:	00e7e963          	bltu	a5,a4,ffffffe000200602 <buddy_alloc+0x9a>
            index = LEFT_LEAF(index);
ffffffe0002005f4:	fe843783          	ld	a5,-24(s0)
ffffffe0002005f8:	0786                	slli	a5,a5,0x1
ffffffe0002005fa:	0785                	addi	a5,a5,1
ffffffe0002005fc:	fef43423          	sd	a5,-24(s0)
ffffffe000200600:	a039                	j	ffffffe00020060e <buddy_alloc+0xa6>
        else
            index = RIGHT_LEAF(index);
ffffffe000200602:	fe843783          	ld	a5,-24(s0)
ffffffe000200606:	0785                	addi	a5,a5,1
ffffffe000200608:	0786                	slli	a5,a5,0x1
ffffffe00020060a:	fef43423          	sd	a5,-24(s0)
    for(node_size = buddy.size; node_size != nrpages; node_size /= 2 ) {
ffffffe00020060e:	fe043783          	ld	a5,-32(s0)
ffffffe000200612:	8385                	srli	a5,a5,0x1
ffffffe000200614:	fef43023          	sd	a5,-32(s0)
ffffffe000200618:	fe043703          	ld	a4,-32(s0)
ffffffe00020061c:	fc843783          	ld	a5,-56(s0)
ffffffe000200620:	faf71be3          	bne	a4,a5,ffffffe0002005d6 <buddy_alloc+0x6e>
    }

    buddy.bitmap[index] = 0;
ffffffe000200624:	0000b797          	auipc	a5,0xb
ffffffe000200628:	a1478793          	addi	a5,a5,-1516 # ffffffe00020b038 <buddy>
ffffffe00020062c:	6798                	ld	a4,8(a5)
ffffffe00020062e:	fe843783          	ld	a5,-24(s0)
ffffffe000200632:	078e                	slli	a5,a5,0x3
ffffffe000200634:	97ba                	add	a5,a5,a4
ffffffe000200636:	0007b023          	sd	zero,0(a5)
    pfn = (index + 1) * node_size - buddy.size;
ffffffe00020063a:	fe843783          	ld	a5,-24(s0)
ffffffe00020063e:	00178713          	addi	a4,a5,1
ffffffe000200642:	fe043783          	ld	a5,-32(s0)
ffffffe000200646:	02f70733          	mul	a4,a4,a5
ffffffe00020064a:	0000b797          	auipc	a5,0xb
ffffffe00020064e:	9ee78793          	addi	a5,a5,-1554 # ffffffe00020b038 <buddy>
ffffffe000200652:	639c                	ld	a5,0(a5)
ffffffe000200654:	40f707b3          	sub	a5,a4,a5
ffffffe000200658:	fcf43c23          	sd	a5,-40(s0)

    while (index) {
ffffffe00020065c:	a8a1                	j	ffffffe0002006b4 <buddy_alloc+0x14c>
        index = PARENT(index);
ffffffe00020065e:	fe843783          	ld	a5,-24(s0)
ffffffe000200662:	0785                	addi	a5,a5,1
ffffffe000200664:	8385                	srli	a5,a5,0x1
ffffffe000200666:	17fd                	addi	a5,a5,-1
ffffffe000200668:	fef43423          	sd	a5,-24(s0)
        buddy.bitmap[index] = 
            MAX(buddy.bitmap[LEFT_LEAF(index)], buddy.bitmap[RIGHT_LEAF(index)]);
ffffffe00020066c:	0000b797          	auipc	a5,0xb
ffffffe000200670:	9cc78793          	addi	a5,a5,-1588 # ffffffe00020b038 <buddy>
ffffffe000200674:	6798                	ld	a4,8(a5)
ffffffe000200676:	fe843783          	ld	a5,-24(s0)
ffffffe00020067a:	0785                	addi	a5,a5,1
ffffffe00020067c:	0792                	slli	a5,a5,0x4
ffffffe00020067e:	97ba                	add	a5,a5,a4
ffffffe000200680:	6390                	ld	a2,0(a5)
ffffffe000200682:	0000b797          	auipc	a5,0xb
ffffffe000200686:	9b678793          	addi	a5,a5,-1610 # ffffffe00020b038 <buddy>
ffffffe00020068a:	6798                	ld	a4,8(a5)
ffffffe00020068c:	fe843783          	ld	a5,-24(s0)
ffffffe000200690:	0792                	slli	a5,a5,0x4
ffffffe000200692:	07a1                	addi	a5,a5,8
ffffffe000200694:	97ba                	add	a5,a5,a4
ffffffe000200696:	6398                	ld	a4,0(a5)
        buddy.bitmap[index] = 
ffffffe000200698:	0000b797          	auipc	a5,0xb
ffffffe00020069c:	9a078793          	addi	a5,a5,-1632 # ffffffe00020b038 <buddy>
ffffffe0002006a0:	6794                	ld	a3,8(a5)
ffffffe0002006a2:	fe843783          	ld	a5,-24(s0)
ffffffe0002006a6:	078e                	slli	a5,a5,0x3
ffffffe0002006a8:	96be                	add	a3,a3,a5
            MAX(buddy.bitmap[LEFT_LEAF(index)], buddy.bitmap[RIGHT_LEAF(index)]);
ffffffe0002006aa:	87b2                	mv	a5,a2
ffffffe0002006ac:	00e7f363          	bgeu	a5,a4,ffffffe0002006b2 <buddy_alloc+0x14a>
ffffffe0002006b0:	87ba                	mv	a5,a4
        buddy.bitmap[index] = 
ffffffe0002006b2:	e29c                	sd	a5,0(a3)
    while (index) {
ffffffe0002006b4:	fe843783          	ld	a5,-24(s0)
ffffffe0002006b8:	f3dd                	bnez	a5,ffffffe00020065e <buddy_alloc+0xf6>
    }
    
    return pfn;
ffffffe0002006ba:	fd843783          	ld	a5,-40(s0)
}
ffffffe0002006be:	853e                	mv	a0,a5
ffffffe0002006c0:	70e2                	ld	ra,56(sp)
ffffffe0002006c2:	7442                	ld	s0,48(sp)
ffffffe0002006c4:	6121                	addi	sp,sp,64
ffffffe0002006c6:	8082                	ret

ffffffe0002006c8 <alloc_pages>:


void *alloc_pages(uint64_t nrpages) {
ffffffe0002006c8:	7179                	addi	sp,sp,-48
ffffffe0002006ca:	f406                	sd	ra,40(sp)
ffffffe0002006cc:	f022                	sd	s0,32(sp)
ffffffe0002006ce:	1800                	addi	s0,sp,48
ffffffe0002006d0:	fca43c23          	sd	a0,-40(s0)
    uint64_t pfn = buddy_alloc(nrpages);
ffffffe0002006d4:	fd843503          	ld	a0,-40(s0)
ffffffe0002006d8:	e91ff0ef          	jal	ra,ffffffe000200568 <buddy_alloc>
ffffffe0002006dc:	fea43423          	sd	a0,-24(s0)
    if (pfn == 0)
ffffffe0002006e0:	fe843783          	ld	a5,-24(s0)
ffffffe0002006e4:	e399                	bnez	a5,ffffffe0002006ea <alloc_pages+0x22>
        return 0;
ffffffe0002006e6:	4781                	li	a5,0
ffffffe0002006e8:	a801                	j	ffffffe0002006f8 <alloc_pages+0x30>
    return (void *)(PA2VA(PFN2PHYS(pfn)));
ffffffe0002006ea:	fe843783          	ld	a5,-24(s0)
ffffffe0002006ee:	00c79713          	slli	a4,a5,0xc
ffffffe0002006f2:	57fd                	li	a5,-1
ffffffe0002006f4:	1796                	slli	a5,a5,0x25
ffffffe0002006f6:	97ba                	add	a5,a5,a4
}
ffffffe0002006f8:	853e                	mv	a0,a5
ffffffe0002006fa:	70a2                	ld	ra,40(sp)
ffffffe0002006fc:	7402                	ld	s0,32(sp)
ffffffe0002006fe:	6145                	addi	sp,sp,48
ffffffe000200700:	8082                	ret

ffffffe000200702 <alloc_page>:

void *alloc_page() {
ffffffe000200702:	1141                	addi	sp,sp,-16
ffffffe000200704:	e406                	sd	ra,8(sp)
ffffffe000200706:	e022                	sd	s0,0(sp)
ffffffe000200708:	0800                	addi	s0,sp,16
    return alloc_pages(1);
ffffffe00020070a:	4505                	li	a0,1
ffffffe00020070c:	fbdff0ef          	jal	ra,ffffffe0002006c8 <alloc_pages>
ffffffe000200710:	87aa                	mv	a5,a0
}
ffffffe000200712:	853e                	mv	a0,a5
ffffffe000200714:	60a2                	ld	ra,8(sp)
ffffffe000200716:	6402                	ld	s0,0(sp)
ffffffe000200718:	0141                	addi	sp,sp,16
ffffffe00020071a:	8082                	ret

ffffffe00020071c <free_pages>:

void free_pages(void *va) {
ffffffe00020071c:	1101                	addi	sp,sp,-32
ffffffe00020071e:	ec06                	sd	ra,24(sp)
ffffffe000200720:	e822                	sd	s0,16(sp)
ffffffe000200722:	1000                	addi	s0,sp,32
ffffffe000200724:	fea43423          	sd	a0,-24(s0)
    buddy_free(PHYS2PFN(VA2PA((uint64_t)va)));
ffffffe000200728:	fe843703          	ld	a4,-24(s0)
ffffffe00020072c:	4785                	li	a5,1
ffffffe00020072e:	1796                	slli	a5,a5,0x25
ffffffe000200730:	97ba                	add	a5,a5,a4
ffffffe000200732:	83b1                	srli	a5,a5,0xc
ffffffe000200734:	853e                	mv	a0,a5
ffffffe000200736:	d09ff0ef          	jal	ra,ffffffe00020043e <buddy_free>
}
ffffffe00020073a:	0001                	nop
ffffffe00020073c:	60e2                	ld	ra,24(sp)
ffffffe00020073e:	6442                	ld	s0,16(sp)
ffffffe000200740:	6105                	addi	sp,sp,32
ffffffe000200742:	8082                	ret

ffffffe000200744 <kalloc>:

void *kalloc() {
ffffffe000200744:	1141                	addi	sp,sp,-16
ffffffe000200746:	e406                	sd	ra,8(sp)
ffffffe000200748:	e022                	sd	s0,0(sp)
ffffffe00020074a:	0800                	addi	s0,sp,16
    // r = kmem.freelist;
    // kmem.freelist = r->next;
    
    // memset((void *)r, 0x0, PGSIZE);
    // return (void *)r;
    return alloc_page();
ffffffe00020074c:	fb7ff0ef          	jal	ra,ffffffe000200702 <alloc_page>
ffffffe000200750:	87aa                	mv	a5,a0
}
ffffffe000200752:	853e                	mv	a0,a5
ffffffe000200754:	60a2                	ld	ra,8(sp)
ffffffe000200756:	6402                	ld	s0,0(sp)
ffffffe000200758:	0141                	addi	sp,sp,16
ffffffe00020075a:	8082                	ret

ffffffe00020075c <kfree>:

void kfree(void *addr) {
ffffffe00020075c:	1101                	addi	sp,sp,-32
ffffffe00020075e:	ec06                	sd	ra,24(sp)
ffffffe000200760:	e822                	sd	s0,16(sp)
ffffffe000200762:	1000                	addi	s0,sp,32
ffffffe000200764:	fea43423          	sd	a0,-24(s0)
    // memset(addr, 0x0, (uint64_t)PGSIZE);

    // r = (struct run *)addr;
    // r->next = kmem.freelist;
    // kmem.freelist = r;
    free_pages(addr);
ffffffe000200768:	fe843503          	ld	a0,-24(s0)
ffffffe00020076c:	fb1ff0ef          	jal	ra,ffffffe00020071c <free_pages>

    return;
ffffffe000200770:	0001                	nop
}
ffffffe000200772:	60e2                	ld	ra,24(sp)
ffffffe000200774:	6442                	ld	s0,16(sp)
ffffffe000200776:	6105                	addi	sp,sp,32
ffffffe000200778:	8082                	ret

ffffffe00020077a <kfreerange>:

void kfreerange(char *start, char *end) {
ffffffe00020077a:	7179                	addi	sp,sp,-48
ffffffe00020077c:	f406                	sd	ra,40(sp)
ffffffe00020077e:	f022                	sd	s0,32(sp)
ffffffe000200780:	1800                	addi	s0,sp,48
ffffffe000200782:	fca43c23          	sd	a0,-40(s0)
ffffffe000200786:	fcb43823          	sd	a1,-48(s0)
    char *addr = (char *)PGROUNDUP((uintptr_t)start);
ffffffe00020078a:	fd843703          	ld	a4,-40(s0)
ffffffe00020078e:	6785                	lui	a5,0x1
ffffffe000200790:	17fd                	addi	a5,a5,-1 # fff <reg_size+0xff7>
ffffffe000200792:	973e                	add	a4,a4,a5
ffffffe000200794:	77fd                	lui	a5,0xfffff
ffffffe000200796:	8ff9                	and	a5,a5,a4
ffffffe000200798:	fef43423          	sd	a5,-24(s0)
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe00020079c:	a819                	j	ffffffe0002007b2 <kfreerange+0x38>
        kfree((void *)addr);
ffffffe00020079e:	fe843503          	ld	a0,-24(s0)
ffffffe0002007a2:	fbbff0ef          	jal	ra,ffffffe00020075c <kfree>
    for (; (uintptr_t)(addr) + PGSIZE <= (uintptr_t)end; addr += PGSIZE) {
ffffffe0002007a6:	fe843703          	ld	a4,-24(s0)
ffffffe0002007aa:	6785                	lui	a5,0x1
ffffffe0002007ac:	97ba                	add	a5,a5,a4
ffffffe0002007ae:	fef43423          	sd	a5,-24(s0)
ffffffe0002007b2:	fe843703          	ld	a4,-24(s0)
ffffffe0002007b6:	6785                	lui	a5,0x1
ffffffe0002007b8:	973e                	add	a4,a4,a5
ffffffe0002007ba:	fd043783          	ld	a5,-48(s0)
ffffffe0002007be:	fee7f0e3          	bgeu	a5,a4,ffffffe00020079e <kfreerange+0x24>
    }
}
ffffffe0002007c2:	0001                	nop
ffffffe0002007c4:	0001                	nop
ffffffe0002007c6:	70a2                	ld	ra,40(sp)
ffffffe0002007c8:	7402                	ld	s0,32(sp)
ffffffe0002007ca:	6145                	addi	sp,sp,48
ffffffe0002007cc:	8082                	ret

ffffffe0002007ce <mm_init>:

void mm_init(void) {
ffffffe0002007ce:	1141                	addi	sp,sp,-16
ffffffe0002007d0:	e406                	sd	ra,8(sp)
ffffffe0002007d2:	e022                	sd	s0,0(sp)
ffffffe0002007d4:	0800                	addi	s0,sp,16
    // kfreerange(_ekernel, (char *)PHY_END+PA2VA_OFFSET);
    buddy_init();
ffffffe0002007d6:	b21ff0ef          	jal	ra,ffffffe0002002f6 <buddy_init>
    printk("...mm_init done!\n");
ffffffe0002007da:	00005517          	auipc	a0,0x5
ffffffe0002007de:	83e50513          	addi	a0,a0,-1986 # ffffffe000205018 <_srodata+0x18>
ffffffe0002007e2:	03e020ef          	jal	ra,ffffffe000202820 <printk>
}
ffffffe0002007e6:	0001                	nop
ffffffe0002007e8:	60a2                	ld	ra,8(sp)
ffffffe0002007ea:	6402                	ld	s0,0(sp)
ffffffe0002007ec:	0141                	addi	sp,sp,16
ffffffe0002007ee:	8082                	ret

ffffffe0002007f0 <my_memcpy>:

#define SPP_BIT 8
#define SPIE_BIT 5
#define SUM_BIT 18

void my_memcpy(void *dest, const void *src, size_t n) {
ffffffe0002007f0:	715d                	addi	sp,sp,-80
ffffffe0002007f2:	e4a2                	sd	s0,72(sp)
ffffffe0002007f4:	0880                	addi	s0,sp,80
ffffffe0002007f6:	fca43423          	sd	a0,-56(s0)
ffffffe0002007fa:	fcb43023          	sd	a1,-64(s0)
ffffffe0002007fe:	fac43c23          	sd	a2,-72(s0)
    char *d = dest; // 将目标地址转换为字符指针
ffffffe000200802:	fc843783          	ld	a5,-56(s0)
ffffffe000200806:	fef43023          	sd	a5,-32(s0)
    const char *s = src; // 将源地址转换为字符指针
ffffffe00020080a:	fc043783          	ld	a5,-64(s0)
ffffffe00020080e:	fcf43c23          	sd	a5,-40(s0)
    for (size_t i = 0; i < n; i++) {
ffffffe000200812:	fe043423          	sd	zero,-24(s0)
ffffffe000200816:	a025                	j	ffffffe00020083e <my_memcpy+0x4e>
        d[i] = s[i]; // 逐字节复制内容
ffffffe000200818:	fd843703          	ld	a4,-40(s0)
ffffffe00020081c:	fe843783          	ld	a5,-24(s0)
ffffffe000200820:	973e                	add	a4,a4,a5
ffffffe000200822:	fe043683          	ld	a3,-32(s0)
ffffffe000200826:	fe843783          	ld	a5,-24(s0)
ffffffe00020082a:	97b6                	add	a5,a5,a3
ffffffe00020082c:	00074703          	lbu	a4,0(a4)
ffffffe000200830:	00e78023          	sb	a4,0(a5) # 1000 <PGSIZE>
    for (size_t i = 0; i < n; i++) {
ffffffe000200834:	fe843783          	ld	a5,-24(s0)
ffffffe000200838:	0785                	addi	a5,a5,1
ffffffe00020083a:	fef43423          	sd	a5,-24(s0)
ffffffe00020083e:	fe843703          	ld	a4,-24(s0)
ffffffe000200842:	fb843783          	ld	a5,-72(s0)
ffffffe000200846:	fcf769e3          	bltu	a4,a5,ffffffe000200818 <my_memcpy+0x28>
    }
}
ffffffe00020084a:	0001                	nop
ffffffe00020084c:	0001                	nop
ffffffe00020084e:	6426                	ld	s0,72(sp)
ffffffe000200850:	6161                	addi	sp,sp,80
ffffffe000200852:	8082                	ret

ffffffe000200854 <task_init>:
//     task->thread.sepc = ehdr->e_entry;  // 使用原始的入口地址
// }



void task_init(void) {
ffffffe000200854:	711d                	addi	sp,sp,-96
ffffffe000200856:	ec86                	sd	ra,88(sp)
ffffffe000200858:	e8a2                	sd	s0,80(sp)
ffffffe00020085a:	1080                	addi	s0,sp,96
    srand(2024);
ffffffe00020085c:	7e800513          	li	a0,2024
ffffffe000200860:	020020ef          	jal	ra,ffffffe000202880 <srand>
    // 1. 调用 kalloc() 为 idle 分配一个物理页
    idle=(struct task_struct *)kalloc();
ffffffe000200864:	ee1ff0ef          	jal	ra,ffffffe000200744 <kalloc>
ffffffe000200868:	872a                	mv	a4,a0
ffffffe00020086a:	0000a797          	auipc	a5,0xa
ffffffe00020086e:	79e78793          	addi	a5,a5,1950 # ffffffe00020b008 <idle>
ffffffe000200872:	e398                	sd	a4,0(a5)
    // 2. 设置 state 为 TASK_RUNNING;
    idle->state = TASK_RUNNING;
ffffffe000200874:	0000a797          	auipc	a5,0xa
ffffffe000200878:	79478793          	addi	a5,a5,1940 # ffffffe00020b008 <idle>
ffffffe00020087c:	639c                	ld	a5,0(a5)
ffffffe00020087e:	0007b023          	sd	zero,0(a5)
    // 3. 由于 idle 不参与调度，可以将其 counter / priority 设置为 0
    idle->counter = 0;
ffffffe000200882:	0000a797          	auipc	a5,0xa
ffffffe000200886:	78678793          	addi	a5,a5,1926 # ffffffe00020b008 <idle>
ffffffe00020088a:	639c                	ld	a5,0(a5)
ffffffe00020088c:	0007b423          	sd	zero,8(a5)
    idle->priority = 0;
ffffffe000200890:	0000a797          	auipc	a5,0xa
ffffffe000200894:	77878793          	addi	a5,a5,1912 # ffffffe00020b008 <idle>
ffffffe000200898:	639c                	ld	a5,0(a5)
ffffffe00020089a:	0007b823          	sd	zero,16(a5)
    // 4. 设置 idle 的 pid 为 0
    idle->pid = 0;
ffffffe00020089e:	0000a797          	auipc	a5,0xa
ffffffe0002008a2:	76a78793          	addi	a5,a5,1898 # ffffffe00020b008 <idle>
ffffffe0002008a6:	639c                	ld	a5,0(a5)
ffffffe0002008a8:	0007bc23          	sd	zero,24(a5)
    // 5. 将 current 和 task[0] 指向 idle
    current = idle;
ffffffe0002008ac:	0000a797          	auipc	a5,0xa
ffffffe0002008b0:	75c78793          	addi	a5,a5,1884 # ffffffe00020b008 <idle>
ffffffe0002008b4:	6398                	ld	a4,0(a5)
ffffffe0002008b6:	0000a797          	auipc	a5,0xa
ffffffe0002008ba:	75a78793          	addi	a5,a5,1882 # ffffffe00020b010 <current>
ffffffe0002008be:	e398                	sd	a4,0(a5)
    task[0] = idle;
ffffffe0002008c0:	0000a797          	auipc	a5,0xa
ffffffe0002008c4:	74878793          	addi	a5,a5,1864 # ffffffe00020b008 <idle>
ffffffe0002008c8:	6398                	ld	a4,0(a5)
ffffffe0002008ca:	0000a797          	auipc	a5,0xa
ffffffe0002008ce:	77e78793          	addi	a5,a5,1918 # ffffffe00020b048 <task>
ffffffe0002008d2:	e398                	sd	a4,0(a5)
    //     - counter  = 0;
    //     - priority = rand() 产生的随机数（控制范围在 [PRIORITY_MIN, PRIORITY_MAX] 之间）
    // 3. 为 task[1] ~ task[NR_TASKS - 1] 设置 thread_struct 中的 ra 和 sp
    //     - ra 设置为 __dummy（见 4.2.2）的地址
    //     - sp 设置为该线程申请的物理页的高地址
    for(int i = 1; i < NR_TASKS; i++) {
ffffffe0002008d4:	4785                	li	a5,1
ffffffe0002008d6:	fef42623          	sw	a5,-20(s0)
ffffffe0002008da:	a46d                	j	ffffffe000200b84 <task_init+0x330>
        task[i] = (struct task_struct *)kalloc();
ffffffe0002008dc:	e69ff0ef          	jal	ra,ffffffe000200744 <kalloc>
ffffffe0002008e0:	86aa                	mv	a3,a0
ffffffe0002008e2:	0000a717          	auipc	a4,0xa
ffffffe0002008e6:	76670713          	addi	a4,a4,1894 # ffffffe00020b048 <task>
ffffffe0002008ea:	fec42783          	lw	a5,-20(s0)
ffffffe0002008ee:	078e                	slli	a5,a5,0x3
ffffffe0002008f0:	97ba                	add	a5,a5,a4
ffffffe0002008f2:	e394                	sd	a3,0(a5)
        task[i]->state = TASK_RUNNING;
ffffffe0002008f4:	0000a717          	auipc	a4,0xa
ffffffe0002008f8:	75470713          	addi	a4,a4,1876 # ffffffe00020b048 <task>
ffffffe0002008fc:	fec42783          	lw	a5,-20(s0)
ffffffe000200900:	078e                	slli	a5,a5,0x3
ffffffe000200902:	97ba                	add	a5,a5,a4
ffffffe000200904:	639c                	ld	a5,0(a5)
ffffffe000200906:	0007b023          	sd	zero,0(a5)
        task[i]->counter = 0;
ffffffe00020090a:	0000a717          	auipc	a4,0xa
ffffffe00020090e:	73e70713          	addi	a4,a4,1854 # ffffffe00020b048 <task>
ffffffe000200912:	fec42783          	lw	a5,-20(s0)
ffffffe000200916:	078e                	slli	a5,a5,0x3
ffffffe000200918:	97ba                	add	a5,a5,a4
ffffffe00020091a:	639c                	ld	a5,0(a5)
ffffffe00020091c:	0007b423          	sd	zero,8(a5)
        //printk("task[%d] counter: %d\n", i, task[i]->counter);
        task[i]->priority = rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
ffffffe000200920:	78d010ef          	jal	ra,ffffffe0002028ac <rand>
ffffffe000200924:	87aa                	mv	a5,a0
ffffffe000200926:	873e                	mv	a4,a5
ffffffe000200928:	47a9                	li	a5,10
ffffffe00020092a:	02f767bb          	remw	a5,a4,a5
ffffffe00020092e:	2781                	sext.w	a5,a5
ffffffe000200930:	2785                	addiw	a5,a5,1
ffffffe000200932:	0007869b          	sext.w	a3,a5
ffffffe000200936:	0000a717          	auipc	a4,0xa
ffffffe00020093a:	71270713          	addi	a4,a4,1810 # ffffffe00020b048 <task>
ffffffe00020093e:	fec42783          	lw	a5,-20(s0)
ffffffe000200942:	078e                	slli	a5,a5,0x3
ffffffe000200944:	97ba                	add	a5,a5,a4
ffffffe000200946:	639c                	ld	a5,0(a5)
ffffffe000200948:	8736                	mv	a4,a3
ffffffe00020094a:	eb98                	sd	a4,16(a5)
        task[i]->pid = i;
ffffffe00020094c:	0000a717          	auipc	a4,0xa
ffffffe000200950:	6fc70713          	addi	a4,a4,1788 # ffffffe00020b048 <task>
ffffffe000200954:	fec42783          	lw	a5,-20(s0)
ffffffe000200958:	078e                	slli	a5,a5,0x3
ffffffe00020095a:	97ba                	add	a5,a5,a4
ffffffe00020095c:	639c                	ld	a5,0(a5)
ffffffe00020095e:	fec42703          	lw	a4,-20(s0)
ffffffe000200962:	ef98                	sd	a4,24(a5)
        //printk("task[%d] priority: %d\n", i, task[i]->priority);
        task[i]->thread.ra = (uint64_t)&__dummy;
ffffffe000200964:	0000a717          	auipc	a4,0xa
ffffffe000200968:	6e470713          	addi	a4,a4,1764 # ffffffe00020b048 <task>
ffffffe00020096c:	fec42783          	lw	a5,-20(s0)
ffffffe000200970:	078e                	slli	a5,a5,0x3
ffffffe000200972:	97ba                	add	a5,a5,a4
ffffffe000200974:	639c                	ld	a5,0(a5)
ffffffe000200976:	fffff717          	auipc	a4,0xfffff
ffffffe00020097a:	7e070713          	addi	a4,a4,2016 # ffffffe000200156 <__dummy>
ffffffe00020097e:	f398                	sd	a4,32(a5)
        //Log("task[%d] ra: %p\n", i, task[i]->thread.ra);
        task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
ffffffe000200980:	0000a717          	auipc	a4,0xa
ffffffe000200984:	6c870713          	addi	a4,a4,1736 # ffffffe00020b048 <task>
ffffffe000200988:	fec42783          	lw	a5,-20(s0)
ffffffe00020098c:	078e                	slli	a5,a5,0x3
ffffffe00020098e:	97ba                	add	a5,a5,a4
ffffffe000200990:	639c                	ld	a5,0(a5)
ffffffe000200992:	86be                	mv	a3,a5
ffffffe000200994:	0000a717          	auipc	a4,0xa
ffffffe000200998:	6b470713          	addi	a4,a4,1716 # ffffffe00020b048 <task>
ffffffe00020099c:	fec42783          	lw	a5,-20(s0)
ffffffe0002009a0:	078e                	slli	a5,a5,0x3
ffffffe0002009a2:	97ba                	add	a5,a5,a4
ffffffe0002009a4:	639c                	ld	a5,0(a5)
ffffffe0002009a6:	6705                	lui	a4,0x1
ffffffe0002009a8:	9736                	add	a4,a4,a3
ffffffe0002009aa:	f798                	sd	a4,40(a5)
        //Log("task[%d] sp: %p\n", i, task[i]->thread.sp);
        // task[i]->thread.sepc = (uint64_t)USER_START;
        // Log("task[%d] sepc: %p\n", i, task[i]->thread.sepc);
        task[i]->thread.sstatus = (uint64_t) (0 << SPP_BIT) | (1 << SPIE_BIT) | (1 << SUM_BIT);
ffffffe0002009ac:	0000a717          	auipc	a4,0xa
ffffffe0002009b0:	69c70713          	addi	a4,a4,1692 # ffffffe00020b048 <task>
ffffffe0002009b4:	fec42783          	lw	a5,-20(s0)
ffffffe0002009b8:	078e                	slli	a5,a5,0x3
ffffffe0002009ba:	97ba                	add	a5,a5,a4
ffffffe0002009bc:	639c                	ld	a5,0(a5)
ffffffe0002009be:	00040737          	lui	a4,0x40
ffffffe0002009c2:	02070713          	addi	a4,a4,32 # 40020 <PGSIZE+0x3f020>
ffffffe0002009c6:	efd8                	sd	a4,152(a5)
        // Log("task[%d] sstatus: %p\n", i, task[i]->thread.sstatus);
        task[i]->thread.sscratch = (uint64_t)USER_END;
ffffffe0002009c8:	0000a717          	auipc	a4,0xa
ffffffe0002009cc:	68070713          	addi	a4,a4,1664 # ffffffe00020b048 <task>
ffffffe0002009d0:	fec42783          	lw	a5,-20(s0)
ffffffe0002009d4:	078e                	slli	a5,a5,0x3
ffffffe0002009d6:	97ba                	add	a5,a5,a4
ffffffe0002009d8:	639c                	ld	a5,0(a5)
ffffffe0002009da:	4705                	li	a4,1
ffffffe0002009dc:	171a                	slli	a4,a4,0x26
ffffffe0002009de:	f3d8                	sd	a4,160(a5)
        // Log("task[%d] sscratch: %p\n", i, task[i]->thread.sscratch);
        uint64_t* pgd_va = (uint64_t *)alloc_page(); // 申请页目录表
ffffffe0002009e0:	d23ff0ef          	jal	ra,ffffffe000200702 <alloc_page>
ffffffe0002009e4:	fea43023          	sd	a0,-32(s0)
        uint64_t perm_VRW = (1 << 0) | (1 << 1) | (1 << 2) ; // V R W
ffffffe0002009e8:	479d                	li	a5,7
ffffffe0002009ea:	fcf43c23          	sd	a5,-40(s0)
        my_memcpy(pgd_va, swapper_pg_dir, PGSIZE); // 复制页表内容
ffffffe0002009ee:	6605                	lui	a2,0x1
ffffffe0002009f0:	0000c597          	auipc	a1,0xc
ffffffe0002009f4:	61058593          	addi	a1,a1,1552 # ffffffe00020d000 <swapper_pg_dir>
ffffffe0002009f8:	fe043503          	ld	a0,-32(s0)
ffffffe0002009fc:	df5ff0ef          	jal	ra,ffffffe0002007f0 <my_memcpy>
        // uint64_t num_pages = (uapp_size + PGSIZE - 1) / PGSIZE; 
        // uint64_t *uapp=(uint64_t *)alloc_pages(num_pages); // 申请uapp的物理页
        // my_memcpy(uapp, _sramdisk, uapp_size); // 复制uapp的内容
        // create_mapping(pgd_va, USER_START, (uint64_t)uapp-PA2VA_OFFSET,uapp_size, 0x1f); // U X W R V
        
        Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
ffffffe000200a00:	00006797          	auipc	a5,0x6
ffffffe000200a04:	60078793          	addi	a5,a5,1536 # ffffffe000207000 <_sramdisk>
ffffffe000200a08:	fcf43823          	sd	a5,-48(s0)
        Elf64_Phdr *phdrs = (Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);
ffffffe000200a0c:	fd043783          	ld	a5,-48(s0)
ffffffe000200a10:	7398                	ld	a4,32(a5)
ffffffe000200a12:	00006797          	auipc	a5,0x6
ffffffe000200a16:	5ee78793          	addi	a5,a5,1518 # ffffffe000207000 <_sramdisk>
ffffffe000200a1a:	97ba                	add	a5,a5,a4
ffffffe000200a1c:	fcf43423          	sd	a5,-56(s0)
        // Log("e_entry: %x\n", ehdr->e_entry);
        for (int i = 0; i < ehdr->e_phnum; ++i) {
ffffffe000200a20:	fe042423          	sw	zero,-24(s0)
ffffffe000200a24:	a865                	j	ffffffe000200adc <task_init+0x288>
            Elf64_Phdr *phdr = phdrs + i;
ffffffe000200a26:	fe842703          	lw	a4,-24(s0)
ffffffe000200a2a:	87ba                	mv	a5,a4
ffffffe000200a2c:	078e                	slli	a5,a5,0x3
ffffffe000200a2e:	8f99                	sub	a5,a5,a4
ffffffe000200a30:	078e                	slli	a5,a5,0x3
ffffffe000200a32:	873e                	mv	a4,a5
ffffffe000200a34:	fc843783          	ld	a5,-56(s0)
ffffffe000200a38:	97ba                	add	a5,a5,a4
ffffffe000200a3a:	faf43c23          	sd	a5,-72(s0)
            if (phdr->p_type == PT_LOAD) {
ffffffe000200a3e:	fb843783          	ld	a5,-72(s0)
ffffffe000200a42:	439c                	lw	a5,0(a5)
ffffffe000200a44:	873e                	mv	a4,a5
ffffffe000200a46:	4785                	li	a5,1
ffffffe000200a48:	08f71563          	bne	a4,a5,ffffffe000200ad2 <task_init+0x27e>
                uint64_t ofs=phdr->p_vaddr%PGSIZE;
ffffffe000200a4c:	fb843783          	ld	a5,-72(s0)
ffffffe000200a50:	6b98                	ld	a4,16(a5)
ffffffe000200a52:	6785                	lui	a5,0x1
ffffffe000200a54:	17fd                	addi	a5,a5,-1 # fff <reg_size+0xff7>
ffffffe000200a56:	8ff9                	and	a5,a5,a4
ffffffe000200a58:	faf43823          	sd	a5,-80(s0)
                // 分配对齐的物理页
                void *mem = alloc_pages((phdr->p_memsz + PGSIZE - 1+ofs) / PGSIZE);
ffffffe000200a5c:	fb843783          	ld	a5,-72(s0)
ffffffe000200a60:	7798                	ld	a4,40(a5)
ffffffe000200a62:	fb043783          	ld	a5,-80(s0)
ffffffe000200a66:	973e                	add	a4,a4,a5
ffffffe000200a68:	6785                	lui	a5,0x1
ffffffe000200a6a:	17fd                	addi	a5,a5,-1 # fff <reg_size+0xff7>
ffffffe000200a6c:	97ba                	add	a5,a5,a4
ffffffe000200a6e:	83b1                	srli	a5,a5,0xc
ffffffe000200a70:	853e                	mv	a0,a5
ffffffe000200a72:	c57ff0ef          	jal	ra,ffffffe0002006c8 <alloc_pages>
ffffffe000200a76:	faa43423          	sd	a0,-88(s0)

                // 计算源地址在 ELF 文件中的偏移
                uint64_t src_addr = _sramdisk + phdr->p_offset;
ffffffe000200a7a:	fb843783          	ld	a5,-72(s0)
ffffffe000200a7e:	6798                	ld	a4,8(a5)
ffffffe000200a80:	00006797          	auipc	a5,0x6
ffffffe000200a84:	58078793          	addi	a5,a5,1408 # ffffffe000207000 <_sramdisk>
ffffffe000200a88:	97ba                	add	a5,a5,a4
ffffffe000200a8a:	faf43023          	sd	a5,-96(s0)

                // 计算目标地址并拷贝数据
                my_memcpy(mem+ofs, src_addr, phdr->p_filesz);
ffffffe000200a8e:	fa843703          	ld	a4,-88(s0)
ffffffe000200a92:	fb043783          	ld	a5,-80(s0)
ffffffe000200a96:	973e                	add	a4,a4,a5
ffffffe000200a98:	fa043683          	ld	a3,-96(s0)
ffffffe000200a9c:	fb843783          	ld	a5,-72(s0)
ffffffe000200aa0:	739c                	ld	a5,32(a5)
ffffffe000200aa2:	863e                	mv	a2,a5
ffffffe000200aa4:	85b6                	mv	a1,a3
ffffffe000200aa6:	853a                	mv	a0,a4
ffffffe000200aa8:	d49ff0ef          	jal	ra,ffffffe0002007f0 <my_memcpy>
                // Log("phdr->p_vaddr: %x\n", phdr->p_vaddr);
                // Log("phdr->p_memsz: %x\n", phdr->p_memsz);
                // 创建映射
                create_mapping(pgd_va, phdr->p_vaddr, (uint64_t)mem-PA2VA_OFFSET, phdr->p_memsz,0x1f);
ffffffe000200aac:	fb843783          	ld	a5,-72(s0)
ffffffe000200ab0:	6b8c                	ld	a1,16(a5)
ffffffe000200ab2:	fa843703          	ld	a4,-88(s0)
ffffffe000200ab6:	04100793          	li	a5,65
ffffffe000200aba:	07fe                	slli	a5,a5,0x1f
ffffffe000200abc:	00f70633          	add	a2,a4,a5
ffffffe000200ac0:	fb843783          	ld	a5,-72(s0)
ffffffe000200ac4:	779c                	ld	a5,40(a5)
ffffffe000200ac6:	477d                	li	a4,31
ffffffe000200ac8:	86be                	mv	a3,a5
ffffffe000200aca:	fe043503          	ld	a0,-32(s0)
ffffffe000200ace:	773000ef          	jal	ra,ffffffe000201a40 <create_mapping>
        for (int i = 0; i < ehdr->e_phnum; ++i) {
ffffffe000200ad2:	fe842783          	lw	a5,-24(s0)
ffffffe000200ad6:	2785                	addiw	a5,a5,1
ffffffe000200ad8:	fef42423          	sw	a5,-24(s0)
ffffffe000200adc:	fd043783          	ld	a5,-48(s0)
ffffffe000200ae0:	0387d783          	lhu	a5,56(a5)
ffffffe000200ae4:	0007871b          	sext.w	a4,a5
ffffffe000200ae8:	fe842783          	lw	a5,-24(s0)
ffffffe000200aec:	2781                	sext.w	a5,a5
ffffffe000200aee:	f2e7cce3          	blt	a5,a4,ffffffe000200a26 <task_init+0x1d2>
            }
        }
        // 设置程序的入口，直接使用原始的入口地址
        task[i]->thread.sepc = ehdr->e_entry;  // 入口地址
ffffffe000200af2:	0000a717          	auipc	a4,0xa
ffffffe000200af6:	55670713          	addi	a4,a4,1366 # ffffffe00020b048 <task>
ffffffe000200afa:	fec42783          	lw	a5,-20(s0)
ffffffe000200afe:	078e                	slli	a5,a5,0x3
ffffffe000200b00:	97ba                	add	a5,a5,a4
ffffffe000200b02:	639c                	ld	a5,0(a5)
ffffffe000200b04:	fd043703          	ld	a4,-48(s0)
ffffffe000200b08:	6f18                	ld	a4,24(a4)
ffffffe000200b0a:	ebd8                	sd	a4,144(a5)


        uint64_t *user_stack = (uint64_t *)alloc_page(); // 申请用户栈
ffffffe000200b0c:	bf7ff0ef          	jal	ra,ffffffe000200702 <alloc_page>
ffffffe000200b10:	fca43023          	sd	a0,-64(s0)
        create_mapping(pgd_va, USER_END-PGSIZE, (uint64_t)user_stack-PA2VA_OFFSET, PGSIZE, 0x17); // U W R V
ffffffe000200b14:	fc043703          	ld	a4,-64(s0)
ffffffe000200b18:	04100793          	li	a5,65
ffffffe000200b1c:	07fe                	slli	a5,a5,0x1f
ffffffe000200b1e:	97ba                	add	a5,a5,a4
ffffffe000200b20:	475d                	li	a4,23
ffffffe000200b22:	6685                	lui	a3,0x1
ffffffe000200b24:	863e                	mv	a2,a5
ffffffe000200b26:	040007b7          	lui	a5,0x4000
ffffffe000200b2a:	17fd                	addi	a5,a5,-1 # 3ffffff <OPENSBI_SIZE+0x3dfffff>
ffffffe000200b2c:	00c79593          	slli	a1,a5,0xc
ffffffe000200b30:	fe043503          	ld	a0,-32(s0)
ffffffe000200b34:	70d000ef          	jal	ra,ffffffe000201a40 <create_mapping>
        task[i]->pgd = (uint64_t)pgd_va-PA2VA_OFFSET; // 设置线程的页目录表地址
ffffffe000200b38:	fe043703          	ld	a4,-32(s0)
ffffffe000200b3c:	04100793          	li	a5,65
ffffffe000200b40:	07fe                	slli	a5,a5,0x1f
ffffffe000200b42:	00f706b3          	add	a3,a4,a5
ffffffe000200b46:	0000a717          	auipc	a4,0xa
ffffffe000200b4a:	50270713          	addi	a4,a4,1282 # ffffffe00020b048 <task>
ffffffe000200b4e:	fec42783          	lw	a5,-20(s0)
ffffffe000200b52:	078e                	slli	a5,a5,0x3
ffffffe000200b54:	97ba                	add	a5,a5,a4
ffffffe000200b56:	639c                	ld	a5,0(a5)
ffffffe000200b58:	8736                	mv	a4,a3
ffffffe000200b5a:	f7d8                	sd	a4,168(a5)
        task[i]->files = file_init();
ffffffe000200b5c:	3d7020ef          	jal	ra,ffffffe000203732 <file_init>
ffffffe000200b60:	87aa                	mv	a5,a0
ffffffe000200b62:	86be                	mv	a3,a5
ffffffe000200b64:	0000a717          	auipc	a4,0xa
ffffffe000200b68:	4e470713          	addi	a4,a4,1252 # ffffffe00020b048 <task>
ffffffe000200b6c:	fec42783          	lw	a5,-20(s0)
ffffffe000200b70:	078e                	slli	a5,a5,0x3
ffffffe000200b72:	97ba                	add	a5,a5,a4
ffffffe000200b74:	639c                	ld	a5,0(a5)
ffffffe000200b76:	8736                	mv	a4,a3
ffffffe000200b78:	fbd8                	sd	a4,176(a5)
    for(int i = 1; i < NR_TASKS; i++) {
ffffffe000200b7a:	fec42783          	lw	a5,-20(s0)
ffffffe000200b7e:	2785                	addiw	a5,a5,1
ffffffe000200b80:	fef42623          	sw	a5,-20(s0)
ffffffe000200b84:	fec42783          	lw	a5,-20(s0)
ffffffe000200b88:	0007871b          	sext.w	a4,a5
ffffffe000200b8c:	4785                	li	a5,1
ffffffe000200b8e:	d4e7d7e3          	bge	a5,a4,ffffffe0002008dc <task_init+0x88>
    }
    mbr_init();
ffffffe000200b92:	619020ef          	jal	ra,ffffffe0002039aa <mbr_init>
    printk("...task_init done!\n");
ffffffe000200b96:	00004517          	auipc	a0,0x4
ffffffe000200b9a:	49a50513          	addi	a0,a0,1178 # ffffffe000205030 <_srodata+0x30>
ffffffe000200b9e:	483010ef          	jal	ra,ffffffe000202820 <printk>
}
ffffffe000200ba2:	0001                	nop
ffffffe000200ba4:	60e6                	ld	ra,88(sp)
ffffffe000200ba6:	6446                	ld	s0,80(sp)
ffffffe000200ba8:	6125                	addi	sp,sp,96
ffffffe000200baa:	8082                	ret

ffffffe000200bac <switch_to>:

extern void __switch_to(struct task_struct *prev, struct task_struct *next);
void switch_to(struct task_struct *next) {
ffffffe000200bac:	7179                	addi	sp,sp,-48
ffffffe000200bae:	f406                	sd	ra,40(sp)
ffffffe000200bb0:	f022                	sd	s0,32(sp)
ffffffe000200bb2:	1800                	addi	s0,sp,48
ffffffe000200bb4:	fca43c23          	sd	a0,-40(s0)
    // 打印当前线程和下一个线程的 PID
    //printk("current: %d, next: %d\n", current->pid, next->pid);
    if (next != current) { // 如果下一个线程和当前线程不同
ffffffe000200bb8:	0000a797          	auipc	a5,0xa
ffffffe000200bbc:	45878793          	addi	a5,a5,1112 # ffffffe00020b010 <current>
ffffffe000200bc0:	639c                	ld	a5,0(a5)
ffffffe000200bc2:	fd843703          	ld	a4,-40(s0)
ffffffe000200bc6:	06f70063          	beq	a4,a5,ffffffe000200c26 <switch_to+0x7a>
        //printk("enter switch_to\n");
        struct task_struct *prev = current; // 记录当前线程
ffffffe000200bca:	0000a797          	auipc	a5,0xa
ffffffe000200bce:	44678793          	addi	a5,a5,1094 # ffffffe00020b010 <current>
ffffffe000200bd2:	639c                	ld	a5,0(a5)
ffffffe000200bd4:	fef43423          	sd	a5,-24(s0)
        current = next; // 切换 current 到下一个线程
ffffffe000200bd8:	0000a797          	auipc	a5,0xa
ffffffe000200bdc:	43878793          	addi	a5,a5,1080 # ffffffe00020b010 <current>
ffffffe000200be0:	fd843703          	ld	a4,-40(s0)
ffffffe000200be4:	e398                	sd	a4,0(a5)
         printk("switch to [PID = %d PRIORITY = %d COUNTER = %d]\n", current->pid, current->priority, current->counter);
ffffffe000200be6:	0000a797          	auipc	a5,0xa
ffffffe000200bea:	42a78793          	addi	a5,a5,1066 # ffffffe00020b010 <current>
ffffffe000200bee:	639c                	ld	a5,0(a5)
ffffffe000200bf0:	6f98                	ld	a4,24(a5)
ffffffe000200bf2:	0000a797          	auipc	a5,0xa
ffffffe000200bf6:	41e78793          	addi	a5,a5,1054 # ffffffe00020b010 <current>
ffffffe000200bfa:	639c                	ld	a5,0(a5)
ffffffe000200bfc:	6b90                	ld	a2,16(a5)
ffffffe000200bfe:	0000a797          	auipc	a5,0xa
ffffffe000200c02:	41278793          	addi	a5,a5,1042 # ffffffe00020b010 <current>
ffffffe000200c06:	639c                	ld	a5,0(a5)
ffffffe000200c08:	679c                	ld	a5,8(a5)
ffffffe000200c0a:	86be                	mv	a3,a5
ffffffe000200c0c:	85ba                	mv	a1,a4
ffffffe000200c0e:	00004517          	auipc	a0,0x4
ffffffe000200c12:	43a50513          	addi	a0,a0,1082 # ffffffe000205048 <_srodata+0x48>
ffffffe000200c16:	40b010ef          	jal	ra,ffffffe000202820 <printk>
        __switch_to(prev, next); // 调用汇编实现的上下文切换  
ffffffe000200c1a:	fd843583          	ld	a1,-40(s0)
ffffffe000200c1e:	fe843503          	ld	a0,-24(s0)
ffffffe000200c22:	d42ff0ef          	jal	ra,ffffffe000200164 <__switch_to>
        //printk("quit from _switch_to\n");
    }
}
ffffffe000200c26:	0001                	nop
ffffffe000200c28:	70a2                	ld	ra,40(sp)
ffffffe000200c2a:	7402                	ld	s0,32(sp)
ffffffe000200c2c:	6145                	addi	sp,sp,48
ffffffe000200c2e:	8082                	ret

ffffffe000200c30 <do_timer>:

// 1. 如果当前线程是 idle 线程或当前线程时间片耗尽则直接进行调度
// 2. 否则对当前线程的运行剩余时间减 1，若剩余时间仍然大于 0 则直接返回，否则进行调度
void do_timer() {
ffffffe000200c30:	1141                	addi	sp,sp,-16
ffffffe000200c32:	e406                	sd	ra,8(sp)
ffffffe000200c34:	e022                	sd	s0,0(sp)
ffffffe000200c36:	0800                	addi	s0,sp,16
    //printk("enter do_timer current counter: %d\n", current->counter);
    // 打印当前线程的状态
    //printk("current thread: %d, idle thread: %d\n", current->pid, idle->pid);
    if (current == idle || current->counter == 0) {
ffffffe000200c38:	0000a797          	auipc	a5,0xa
ffffffe000200c3c:	3d878793          	addi	a5,a5,984 # ffffffe00020b010 <current>
ffffffe000200c40:	6398                	ld	a4,0(a5)
ffffffe000200c42:	0000a797          	auipc	a5,0xa
ffffffe000200c46:	3c678793          	addi	a5,a5,966 # ffffffe00020b008 <idle>
ffffffe000200c4a:	639c                	ld	a5,0(a5)
ffffffe000200c4c:	00f70963          	beq	a4,a5,ffffffe000200c5e <do_timer+0x2e>
ffffffe000200c50:	0000a797          	auipc	a5,0xa
ffffffe000200c54:	3c078793          	addi	a5,a5,960 # ffffffe00020b010 <current>
ffffffe000200c58:	639c                	ld	a5,0(a5)
ffffffe000200c5a:	679c                	ld	a5,8(a5)
ffffffe000200c5c:	e781                	bnez	a5,ffffffe000200c64 <do_timer+0x34>
        //printk("Counter reached zero or less; calling schedule.\n");
        schedule();
ffffffe000200c5e:	034000ef          	jal	ra,ffffffe000200c92 <schedule>
ffffffe000200c62:	a025                	j	ffffffe000200c8a <do_timer+0x5a>
    } else {
        current->counter--;
ffffffe000200c64:	0000a797          	auipc	a5,0xa
ffffffe000200c68:	3ac78793          	addi	a5,a5,940 # ffffffe00020b010 <current>
ffffffe000200c6c:	639c                	ld	a5,0(a5)
ffffffe000200c6e:	6798                	ld	a4,8(a5)
ffffffe000200c70:	177d                	addi	a4,a4,-1
ffffffe000200c72:	e798                	sd	a4,8(a5)
        //printk("Counter after decrement: %d\n", current->counter);
        if( current->counter > 0) return;
ffffffe000200c74:	0000a797          	auipc	a5,0xa
ffffffe000200c78:	39c78793          	addi	a5,a5,924 # ffffffe00020b010 <current>
ffffffe000200c7c:	639c                	ld	a5,0(a5)
ffffffe000200c7e:	679c                	ld	a5,8(a5)
ffffffe000200c80:	e781                	bnez	a5,ffffffe000200c88 <do_timer+0x58>
        else{
            schedule();
ffffffe000200c82:	010000ef          	jal	ra,ffffffe000200c92 <schedule>
ffffffe000200c86:	a011                	j	ffffffe000200c8a <do_timer+0x5a>
        if( current->counter > 0) return;
ffffffe000200c88:	0001                	nop
        }
    }
}
ffffffe000200c8a:	60a2                	ld	ra,8(sp)
ffffffe000200c8c:	6402                	ld	s0,0(sp)
ffffffe000200c8e:	0141                	addi	sp,sp,16
ffffffe000200c90:	8082                	ret

ffffffe000200c92 <schedule>:
如果所有线程 counter 都为 0，则令所有线程 counter = priority
即优先级越高，运行的时间越长，且越先运行
设置完后需要重新进行调度
最后通过 switch_to 切换到下一个线程
*/
void schedule() {
ffffffe000200c92:	7179                	addi	sp,sp,-48
ffffffe000200c94:	f406                	sd	ra,40(sp)
ffffffe000200c96:	f022                	sd	s0,32(sp)
ffffffe000200c98:	1800                	addi	s0,sp,48
    //printk("enter schedual\n");
    int max = 0;
ffffffe000200c9a:	fe042623          	sw	zero,-20(s0)
    int flag = 0;
ffffffe000200c9e:	fe042423          	sw	zero,-24(s0)
    for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200ca2:	4785                	li	a5,1
ffffffe000200ca4:	fef42223          	sw	a5,-28(s0)
ffffffe000200ca8:	a081                	j	ffffffe000200ce8 <schedule+0x56>
        if (task[i]->counter > task[max]->counter) {
ffffffe000200caa:	0000a717          	auipc	a4,0xa
ffffffe000200cae:	39e70713          	addi	a4,a4,926 # ffffffe00020b048 <task>
ffffffe000200cb2:	fe442783          	lw	a5,-28(s0)
ffffffe000200cb6:	078e                	slli	a5,a5,0x3
ffffffe000200cb8:	97ba                	add	a5,a5,a4
ffffffe000200cba:	639c                	ld	a5,0(a5)
ffffffe000200cbc:	6798                	ld	a4,8(a5)
ffffffe000200cbe:	0000a697          	auipc	a3,0xa
ffffffe000200cc2:	38a68693          	addi	a3,a3,906 # ffffffe00020b048 <task>
ffffffe000200cc6:	fec42783          	lw	a5,-20(s0)
ffffffe000200cca:	078e                	slli	a5,a5,0x3
ffffffe000200ccc:	97b6                	add	a5,a5,a3
ffffffe000200cce:	639c                	ld	a5,0(a5)
ffffffe000200cd0:	679c                	ld	a5,8(a5)
ffffffe000200cd2:	00e7f663          	bgeu	a5,a4,ffffffe000200cde <schedule+0x4c>
            max = i;
ffffffe000200cd6:	fe442783          	lw	a5,-28(s0)
ffffffe000200cda:	fef42623          	sw	a5,-20(s0)
    for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200cde:	fe442783          	lw	a5,-28(s0)
ffffffe000200ce2:	2785                	addiw	a5,a5,1
ffffffe000200ce4:	fef42223          	sw	a5,-28(s0)
ffffffe000200ce8:	fe442783          	lw	a5,-28(s0)
ffffffe000200cec:	0007871b          	sext.w	a4,a5
ffffffe000200cf0:	4785                	li	a5,1
ffffffe000200cf2:	fae7dce3          	bge	a5,a4,ffffffe000200caa <schedule+0x18>
        }
    }
    if (task[max]->counter == 0) {
ffffffe000200cf6:	0000a717          	auipc	a4,0xa
ffffffe000200cfa:	35270713          	addi	a4,a4,850 # ffffffe00020b048 <task>
ffffffe000200cfe:	fec42783          	lw	a5,-20(s0)
ffffffe000200d02:	078e                	slli	a5,a5,0x3
ffffffe000200d04:	97ba                	add	a5,a5,a4
ffffffe000200d06:	639c                	ld	a5,0(a5)
ffffffe000200d08:	679c                	ld	a5,8(a5)
ffffffe000200d0a:	eba1                	bnez	a5,ffffffe000200d5a <schedule+0xc8>
        for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200d0c:	4785                	li	a5,1
ffffffe000200d0e:	fef42023          	sw	a5,-32(s0)
ffffffe000200d12:	a815                	j	ffffffe000200d46 <schedule+0xb4>
            task[i]->counter = task[i]->priority;
ffffffe000200d14:	0000a717          	auipc	a4,0xa
ffffffe000200d18:	33470713          	addi	a4,a4,820 # ffffffe00020b048 <task>
ffffffe000200d1c:	fe042783          	lw	a5,-32(s0)
ffffffe000200d20:	078e                	slli	a5,a5,0x3
ffffffe000200d22:	97ba                	add	a5,a5,a4
ffffffe000200d24:	6398                	ld	a4,0(a5)
ffffffe000200d26:	0000a697          	auipc	a3,0xa
ffffffe000200d2a:	32268693          	addi	a3,a3,802 # ffffffe00020b048 <task>
ffffffe000200d2e:	fe042783          	lw	a5,-32(s0)
ffffffe000200d32:	078e                	slli	a5,a5,0x3
ffffffe000200d34:	97b6                	add	a5,a5,a3
ffffffe000200d36:	639c                	ld	a5,0(a5)
ffffffe000200d38:	6b18                	ld	a4,16(a4)
ffffffe000200d3a:	e798                	sd	a4,8(a5)
        for (int i = 1; i < NR_TASKS; i++) {
ffffffe000200d3c:	fe042783          	lw	a5,-32(s0)
ffffffe000200d40:	2785                	addiw	a5,a5,1
ffffffe000200d42:	fef42023          	sw	a5,-32(s0)
ffffffe000200d46:	fe042783          	lw	a5,-32(s0)
ffffffe000200d4a:	0007871b          	sext.w	a4,a5
ffffffe000200d4e:	4785                	li	a5,1
ffffffe000200d50:	fce7d2e3          	bge	a5,a4,ffffffe000200d14 <schedule+0x82>
        }
        flag=1;
ffffffe000200d54:	4785                	li	a5,1
ffffffe000200d56:	fef42423          	sw	a5,-24(s0)
    }
    //重新选择 counter 最大的线程运行
    if(flag==1){
ffffffe000200d5a:	fe842783          	lw	a5,-24(s0)
ffffffe000200d5e:	0007871b          	sext.w	a4,a5
ffffffe000200d62:	4785                	li	a5,1
ffffffe000200d64:	04f71c63          	bne	a4,a5,ffffffe000200dbc <schedule+0x12a>
        for(int i = 1; i < NR_TASKS; i++) {
ffffffe000200d68:	4785                	li	a5,1
ffffffe000200d6a:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200d6e:	a081                	j	ffffffe000200dae <schedule+0x11c>
            if (task[i]->counter > task[max]->counter) {
ffffffe000200d70:	0000a717          	auipc	a4,0xa
ffffffe000200d74:	2d870713          	addi	a4,a4,728 # ffffffe00020b048 <task>
ffffffe000200d78:	fdc42783          	lw	a5,-36(s0)
ffffffe000200d7c:	078e                	slli	a5,a5,0x3
ffffffe000200d7e:	97ba                	add	a5,a5,a4
ffffffe000200d80:	639c                	ld	a5,0(a5)
ffffffe000200d82:	6798                	ld	a4,8(a5)
ffffffe000200d84:	0000a697          	auipc	a3,0xa
ffffffe000200d88:	2c468693          	addi	a3,a3,708 # ffffffe00020b048 <task>
ffffffe000200d8c:	fec42783          	lw	a5,-20(s0)
ffffffe000200d90:	078e                	slli	a5,a5,0x3
ffffffe000200d92:	97b6                	add	a5,a5,a3
ffffffe000200d94:	639c                	ld	a5,0(a5)
ffffffe000200d96:	679c                	ld	a5,8(a5)
ffffffe000200d98:	00e7f663          	bgeu	a5,a4,ffffffe000200da4 <schedule+0x112>
                max = i;
ffffffe000200d9c:	fdc42783          	lw	a5,-36(s0)
ffffffe000200da0:	fef42623          	sw	a5,-20(s0)
        for(int i = 1; i < NR_TASKS; i++) {
ffffffe000200da4:	fdc42783          	lw	a5,-36(s0)
ffffffe000200da8:	2785                	addiw	a5,a5,1
ffffffe000200daa:	fcf42e23          	sw	a5,-36(s0)
ffffffe000200dae:	fdc42783          	lw	a5,-36(s0)
ffffffe000200db2:	0007871b          	sext.w	a4,a5
ffffffe000200db6:	4785                	li	a5,1
ffffffe000200db8:	fae7dce3          	bge	a5,a4,ffffffe000200d70 <schedule+0xde>
            }
        }
    }
    switch_to(task[max]);
ffffffe000200dbc:	0000a717          	auipc	a4,0xa
ffffffe000200dc0:	28c70713          	addi	a4,a4,652 # ffffffe00020b048 <task>
ffffffe000200dc4:	fec42783          	lw	a5,-20(s0)
ffffffe000200dc8:	078e                	slli	a5,a5,0x3
ffffffe000200dca:	97ba                	add	a5,a5,a4
ffffffe000200dcc:	639c                	ld	a5,0(a5)
ffffffe000200dce:	853e                	mv	a0,a5
ffffffe000200dd0:	dddff0ef          	jal	ra,ffffffe000200bac <switch_to>
}
ffffffe000200dd4:	0001                	nop
ffffffe000200dd6:	70a2                	ld	ra,40(sp)
ffffffe000200dd8:	7402                	ld	s0,32(sp)
ffffffe000200dda:	6145                	addi	sp,sp,48
ffffffe000200ddc:	8082                	ret

ffffffe000200dde <dummy>:
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
ffffffe000200dde:	7179                	addi	sp,sp,-48
ffffffe000200de0:	f406                	sd	ra,40(sp)
ffffffe000200de2:	f022                	sd	s0,32(sp)
ffffffe000200de4:	1800                	addi	s0,sp,48
    uint64_t MOD = 1000000007;          // 定义一个大素数，用于局部变量的取模操作
ffffffe000200de6:	3b9ad7b7          	lui	a5,0x3b9ad
ffffffe000200dea:	a0778793          	addi	a5,a5,-1529 # 3b9aca07 <PHY_SIZE+0x339aca07>
ffffffe000200dee:	fcf43c23          	sd	a5,-40(s0)
    uint64_t auto_inc_local_var = 0;    // 定义一个自动递增的局部变量，用于计数
ffffffe000200df2:	fe043423          	sd	zero,-24(s0)
    int last_counter = -1;              // 上次检测到的 counter 值，初始化为 -1
ffffffe000200df6:	57fd                	li	a5,-1
ffffffe000200df8:	fef42223          	sw	a5,-28(s0)
    // 进入无限循环，模拟线程持续运行
    while (1) {
        // 如果上次的 counter 值是 -1（表示初次进入）或者当前线程的 counter 值与上次不同，且 counter 大于 0
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe000200dfc:	fe442783          	lw	a5,-28(s0)
ffffffe000200e00:	0007871b          	sext.w	a4,a5
ffffffe000200e04:	57fd                	li	a5,-1
ffffffe000200e06:	00f70c63          	beq	a4,a5,ffffffe000200e1e <dummy+0x40>
ffffffe000200e0a:	0000a797          	auipc	a5,0xa
ffffffe000200e0e:	20678793          	addi	a5,a5,518 # ffffffe00020b010 <current>
ffffffe000200e12:	639c                	ld	a5,0(a5)
ffffffe000200e14:	6798                	ld	a4,8(a5)
ffffffe000200e16:	fe442783          	lw	a5,-28(s0)
ffffffe000200e1a:	fef701e3          	beq	a4,a5,ffffffe000200dfc <dummy+0x1e>
ffffffe000200e1e:	0000a797          	auipc	a5,0xa
ffffffe000200e22:	1f278793          	addi	a5,a5,498 # ffffffe00020b010 <current>
ffffffe000200e26:	639c                	ld	a5,0(a5)
ffffffe000200e28:	679c                	ld	a5,8(a5)
ffffffe000200e2a:	dbe9                	beqz	a5,ffffffe000200dfc <dummy+0x1e>
            //打印lastcounter
            //Log("last counter: %d\n", last_counter);
            // 如果当前线程的 counter 值为 1，即将被调度切换
            if (current->counter == 1) {
ffffffe000200e2c:	0000a797          	auipc	a5,0xa
ffffffe000200e30:	1e478793          	addi	a5,a5,484 # ffffffe00020b010 <current>
ffffffe000200e34:	639c                	ld	a5,0(a5)
ffffffe000200e36:	6798                	ld	a4,8(a5)
ffffffe000200e38:	4785                	li	a5,1
ffffffe000200e3a:	00f71a63          	bne	a4,a5,ffffffe000200e4e <dummy+0x70>
                --(current->counter);   // 强制将 counter 值减为 0
ffffffe000200e3e:	0000a797          	auipc	a5,0xa
ffffffe000200e42:	1d278793          	addi	a5,a5,466 # ffffffe00020b010 <current>
ffffffe000200e46:	639c                	ld	a5,0(a5)
ffffffe000200e48:	6798                	ld	a4,8(a5)
ffffffe000200e4a:	177d                	addi	a4,a4,-1
ffffffe000200e4c:	e798                	sd	a4,8(a5)
            }
            // 更新 last_counter 的值为当前线程的 counter
            last_counter = current->counter;
ffffffe000200e4e:	0000a797          	auipc	a5,0xa
ffffffe000200e52:	1c278793          	addi	a5,a5,450 # ffffffe00020b010 <current>
ffffffe000200e56:	639c                	ld	a5,0(a5)
ffffffe000200e58:	679c                	ld	a5,8(a5)
ffffffe000200e5a:	fef42223          	sw	a5,-28(s0)
            // 增加局部变量 auto_inc_local_var，并对 MOD 取模以防止溢出
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
ffffffe000200e5e:	fe843783          	ld	a5,-24(s0)
ffffffe000200e62:	00178713          	addi	a4,a5,1
ffffffe000200e66:	fd843783          	ld	a5,-40(s0)
ffffffe000200e6a:	02f777b3          	remu	a5,a4,a5
ffffffe000200e6e:	fef43423          	sd	a5,-24(s0)
            // 打印当前线程的 PID 和 auto_inc_local_var 的值
            printk("[PID = %d] is running. auto_inc_local_var = %d current counter = %d\n", current->pid, auto_inc_local_var, current->counter);
ffffffe000200e72:	0000a797          	auipc	a5,0xa
ffffffe000200e76:	19e78793          	addi	a5,a5,414 # ffffffe00020b010 <current>
ffffffe000200e7a:	639c                	ld	a5,0(a5)
ffffffe000200e7c:	6f98                	ld	a4,24(a5)
ffffffe000200e7e:	0000a797          	auipc	a5,0xa
ffffffe000200e82:	19278793          	addi	a5,a5,402 # ffffffe00020b010 <current>
ffffffe000200e86:	639c                	ld	a5,0(a5)
ffffffe000200e88:	679c                	ld	a5,8(a5)
ffffffe000200e8a:	86be                	mv	a3,a5
ffffffe000200e8c:	fe843603          	ld	a2,-24(s0)
ffffffe000200e90:	85ba                	mv	a1,a4
ffffffe000200e92:	00004517          	auipc	a0,0x4
ffffffe000200e96:	1ee50513          	addi	a0,a0,494 # ffffffe000205080 <_srodata+0x80>
ffffffe000200e9a:	187010ef          	jal	ra,ffffffe000202820 <printk>
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
ffffffe000200e9e:	bfb9                	j	ffffffe000200dfc <dummy+0x1e>

ffffffe000200ea0 <sbi_ecall>:
#include "sbi.h"
#include "printk.h"

struct sbiret sbi_ecall(uint64_t eid, uint64_t fid,
                        uint64_t arg0, uint64_t arg1, uint64_t arg2,
                        uint64_t arg3, uint64_t arg4, uint64_t arg5) {
ffffffe000200ea0:	7159                	addi	sp,sp,-112
ffffffe000200ea2:	f4a2                	sd	s0,104(sp)
ffffffe000200ea4:	f0a6                	sd	s1,96(sp)
ffffffe000200ea6:	1880                	addi	s0,sp,112
ffffffe000200ea8:	fca43423          	sd	a0,-56(s0)
ffffffe000200eac:	fcb43023          	sd	a1,-64(s0)
ffffffe000200eb0:	fac43c23          	sd	a2,-72(s0)
ffffffe000200eb4:	fad43823          	sd	a3,-80(s0)
ffffffe000200eb8:	fae43423          	sd	a4,-88(s0)
ffffffe000200ebc:	faf43023          	sd	a5,-96(s0)
ffffffe000200ec0:	f9043c23          	sd	a6,-104(s0)
ffffffe000200ec4:	f9143823          	sd	a7,-112(s0)
    struct sbiret ret;
    __asm__ volatile (
ffffffe000200ec8:	fc843583          	ld	a1,-56(s0)
ffffffe000200ecc:	fc043503          	ld	a0,-64(s0)
ffffffe000200ed0:	fb843e03          	ld	t3,-72(s0)
ffffffe000200ed4:	fb043e83          	ld	t4,-80(s0)
ffffffe000200ed8:	fa843f03          	ld	t5,-88(s0)
ffffffe000200edc:	fa043f83          	ld	t6,-96(s0)
ffffffe000200ee0:	f9843283          	ld	t0,-104(s0)
ffffffe000200ee4:	f9043483          	ld	s1,-112(s0)
ffffffe000200ee8:	88ae                	mv	a7,a1
ffffffe000200eea:	882a                	mv	a6,a0
ffffffe000200eec:	8572                	mv	a0,t3
ffffffe000200eee:	85f6                	mv	a1,t4
ffffffe000200ef0:	867a                	mv	a2,t5
ffffffe000200ef2:	86fe                	mv	a3,t6
ffffffe000200ef4:	8716                	mv	a4,t0
ffffffe000200ef6:	87a6                	mv	a5,s1
ffffffe000200ef8:	00000073          	ecall
ffffffe000200efc:	852a                	mv	a0,a0
ffffffe000200efe:	85ae                	mv	a1,a1
ffffffe000200f00:	fca43823          	sd	a0,-48(s0)
ffffffe000200f04:	fcb43c23          	sd	a1,-40(s0)
          [arg0] "r" (arg0), [arg1] "r" (arg1), 
          [arg2] "r" (arg2), [arg3] "r" (arg3), 
          [arg4] "r" (arg4), [arg5] "r" (arg5)
        : "memory","a2", "a3", "a4", "a5", "a6", "a7" // 破坏描述
    );
    return ret;
ffffffe000200f08:	fd043783          	ld	a5,-48(s0)
ffffffe000200f0c:	fef43023          	sd	a5,-32(s0)
ffffffe000200f10:	fd843783          	ld	a5,-40(s0)
ffffffe000200f14:	fef43423          	sd	a5,-24(s0)
ffffffe000200f18:	fe043703          	ld	a4,-32(s0)
ffffffe000200f1c:	fe843783          	ld	a5,-24(s0)
ffffffe000200f20:	833a                	mv	t1,a4
ffffffe000200f22:	83be                	mv	t2,a5
ffffffe000200f24:	871a                	mv	a4,t1
ffffffe000200f26:	879e                	mv	a5,t2
}
ffffffe000200f28:	853a                	mv	a0,a4
ffffffe000200f2a:	85be                	mv	a1,a5
ffffffe000200f2c:	7426                	ld	s0,104(sp)
ffffffe000200f2e:	7486                	ld	s1,96(sp)
ffffffe000200f30:	6165                	addi	sp,sp,112
ffffffe000200f32:	8082                	ret

ffffffe000200f34 <sbi_set_timer>:

struct sbiret sbi_set_timer(uint64_t stime_value) {
ffffffe000200f34:	7139                	addi	sp,sp,-64
ffffffe000200f36:	fc06                	sd	ra,56(sp)
ffffffe000200f38:	f822                	sd	s0,48(sp)
ffffffe000200f3a:	f44a                	sd	s2,40(sp)
ffffffe000200f3c:	f04e                	sd	s3,32(sp)
ffffffe000200f3e:	0080                	addi	s0,sp,64
ffffffe000200f40:	fca43423          	sd	a0,-56(s0)
    //打印时间
    //printk("sbi_set_timer: %lu\n", stime_value);
    return sbi_ecall(0x54494D45, 0, stime_value, 0, 0, 0, 0, 0);
ffffffe000200f44:	4881                	li	a7,0
ffffffe000200f46:	4801                	li	a6,0
ffffffe000200f48:	4781                	li	a5,0
ffffffe000200f4a:	4701                	li	a4,0
ffffffe000200f4c:	4681                	li	a3,0
ffffffe000200f4e:	fc843603          	ld	a2,-56(s0)
ffffffe000200f52:	4581                	li	a1,0
ffffffe000200f54:	54495537          	lui	a0,0x54495
ffffffe000200f58:	d4550513          	addi	a0,a0,-699 # 54494d45 <PHY_SIZE+0x4c494d45>
ffffffe000200f5c:	f45ff0ef          	jal	ra,ffffffe000200ea0 <sbi_ecall>
ffffffe000200f60:	872a                	mv	a4,a0
ffffffe000200f62:	87ae                	mv	a5,a1
ffffffe000200f64:	fce43823          	sd	a4,-48(s0)
ffffffe000200f68:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200f6c:	fd043703          	ld	a4,-48(s0)
ffffffe000200f70:	fd843783          	ld	a5,-40(s0)
ffffffe000200f74:	893a                	mv	s2,a4
ffffffe000200f76:	89be                	mv	s3,a5
ffffffe000200f78:	874a                	mv	a4,s2
ffffffe000200f7a:	87ce                	mv	a5,s3
}
ffffffe000200f7c:	853a                	mv	a0,a4
ffffffe000200f7e:	85be                	mv	a1,a5
ffffffe000200f80:	70e2                	ld	ra,56(sp)
ffffffe000200f82:	7442                	ld	s0,48(sp)
ffffffe000200f84:	7922                	ld	s2,40(sp)
ffffffe000200f86:	7982                	ld	s3,32(sp)
ffffffe000200f88:	6121                	addi	sp,sp,64
ffffffe000200f8a:	8082                	ret

ffffffe000200f8c <sbi_debug_console_write>:

struct sbiret sbi_debug_console_write(uint64_t data, uint64_t length) {
ffffffe000200f8c:	7139                	addi	sp,sp,-64
ffffffe000200f8e:	fc06                	sd	ra,56(sp)
ffffffe000200f90:	f822                	sd	s0,48(sp)
ffffffe000200f92:	f44a                	sd	s2,40(sp)
ffffffe000200f94:	f04e                	sd	s3,32(sp)
ffffffe000200f96:	0080                	addi	s0,sp,64
ffffffe000200f98:	fca43423          	sd	a0,-56(s0)
ffffffe000200f9c:	fcb43023          	sd	a1,-64(s0)
    return sbi_ecall(0x4442434E, 0, data, length, 0, 0, 0, 0);
ffffffe000200fa0:	4881                	li	a7,0
ffffffe000200fa2:	4801                	li	a6,0
ffffffe000200fa4:	4781                	li	a5,0
ffffffe000200fa6:	4701                	li	a4,0
ffffffe000200fa8:	fc043683          	ld	a3,-64(s0)
ffffffe000200fac:	fc843603          	ld	a2,-56(s0)
ffffffe000200fb0:	4581                	li	a1,0
ffffffe000200fb2:	44424537          	lui	a0,0x44424
ffffffe000200fb6:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000200fba:	ee7ff0ef          	jal	ra,ffffffe000200ea0 <sbi_ecall>
ffffffe000200fbe:	872a                	mv	a4,a0
ffffffe000200fc0:	87ae                	mv	a5,a1
ffffffe000200fc2:	fce43823          	sd	a4,-48(s0)
ffffffe000200fc6:	fcf43c23          	sd	a5,-40(s0)
ffffffe000200fca:	fd043703          	ld	a4,-48(s0)
ffffffe000200fce:	fd843783          	ld	a5,-40(s0)
ffffffe000200fd2:	893a                	mv	s2,a4
ffffffe000200fd4:	89be                	mv	s3,a5
ffffffe000200fd6:	874a                	mv	a4,s2
ffffffe000200fd8:	87ce                	mv	a5,s3
}
ffffffe000200fda:	853a                	mv	a0,a4
ffffffe000200fdc:	85be                	mv	a1,a5
ffffffe000200fde:	70e2                	ld	ra,56(sp)
ffffffe000200fe0:	7442                	ld	s0,48(sp)
ffffffe000200fe2:	7922                	ld	s2,40(sp)
ffffffe000200fe4:	7982                	ld	s3,32(sp)
ffffffe000200fe6:	6121                	addi	sp,sp,64
ffffffe000200fe8:	8082                	ret

ffffffe000200fea <sbi_debug_console_read>:

struct sbiret sbi_debug_console_read(uint64_t num_bytes, uint64_t base_addr_lo, uint64_t base_addr_hi) {
ffffffe000200fea:	715d                	addi	sp,sp,-80
ffffffe000200fec:	e486                	sd	ra,72(sp)
ffffffe000200fee:	e0a2                	sd	s0,64(sp)
ffffffe000200ff0:	fc4a                	sd	s2,56(sp)
ffffffe000200ff2:	f84e                	sd	s3,48(sp)
ffffffe000200ff4:	0880                	addi	s0,sp,80
ffffffe000200ff6:	fca43423          	sd	a0,-56(s0)
ffffffe000200ffa:	fcb43023          	sd	a1,-64(s0)
ffffffe000200ffe:	fac43c23          	sd	a2,-72(s0)
    return sbi_ecall(0x4442434E, 1,num_bytes, base_addr_lo,base_addr_hi, 0, 0, 0);
ffffffe000201002:	4881                	li	a7,0
ffffffe000201004:	4801                	li	a6,0
ffffffe000201006:	4781                	li	a5,0
ffffffe000201008:	fb843703          	ld	a4,-72(s0)
ffffffe00020100c:	fc043683          	ld	a3,-64(s0)
ffffffe000201010:	fc843603          	ld	a2,-56(s0)
ffffffe000201014:	4585                	li	a1,1
ffffffe000201016:	44424537          	lui	a0,0x44424
ffffffe00020101a:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe00020101e:	e83ff0ef          	jal	ra,ffffffe000200ea0 <sbi_ecall>
ffffffe000201022:	872a                	mv	a4,a0
ffffffe000201024:	87ae                	mv	a5,a1
ffffffe000201026:	fce43823          	sd	a4,-48(s0)
ffffffe00020102a:	fcf43c23          	sd	a5,-40(s0)
ffffffe00020102e:	fd043703          	ld	a4,-48(s0)
ffffffe000201032:	fd843783          	ld	a5,-40(s0)
ffffffe000201036:	893a                	mv	s2,a4
ffffffe000201038:	89be                	mv	s3,a5
ffffffe00020103a:	874a                	mv	a4,s2
ffffffe00020103c:	87ce                	mv	a5,s3
}
ffffffe00020103e:	853a                	mv	a0,a4
ffffffe000201040:	85be                	mv	a1,a5
ffffffe000201042:	60a6                	ld	ra,72(sp)
ffffffe000201044:	6406                	ld	s0,64(sp)
ffffffe000201046:	7962                	ld	s2,56(sp)
ffffffe000201048:	79c2                	ld	s3,48(sp)
ffffffe00020104a:	6161                	addi	sp,sp,80
ffffffe00020104c:	8082                	ret

ffffffe00020104e <sbi_debug_console_write_byte>:

struct sbiret sbi_debug_console_write_byte(uint8_t byte) {
ffffffe00020104e:	7139                	addi	sp,sp,-64
ffffffe000201050:	fc06                	sd	ra,56(sp)
ffffffe000201052:	f822                	sd	s0,48(sp)
ffffffe000201054:	f44a                	sd	s2,40(sp)
ffffffe000201056:	f04e                	sd	s3,32(sp)
ffffffe000201058:	0080                	addi	s0,sp,64
ffffffe00020105a:	87aa                	mv	a5,a0
ffffffe00020105c:	fcf407a3          	sb	a5,-49(s0)
    return sbi_ecall(0x4442434E, 2, byte, 0, 0, 0, 0, 0);
ffffffe000201060:	fcf44603          	lbu	a2,-49(s0)
ffffffe000201064:	4881                	li	a7,0
ffffffe000201066:	4801                	li	a6,0
ffffffe000201068:	4781                	li	a5,0
ffffffe00020106a:	4701                	li	a4,0
ffffffe00020106c:	4681                	li	a3,0
ffffffe00020106e:	4589                	li	a1,2
ffffffe000201070:	44424537          	lui	a0,0x44424
ffffffe000201074:	34e50513          	addi	a0,a0,846 # 4442434e <PHY_SIZE+0x3c42434e>
ffffffe000201078:	e29ff0ef          	jal	ra,ffffffe000200ea0 <sbi_ecall>
ffffffe00020107c:	872a                	mv	a4,a0
ffffffe00020107e:	87ae                	mv	a5,a1
ffffffe000201080:	fce43823          	sd	a4,-48(s0)
ffffffe000201084:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201088:	fd043703          	ld	a4,-48(s0)
ffffffe00020108c:	fd843783          	ld	a5,-40(s0)
ffffffe000201090:	893a                	mv	s2,a4
ffffffe000201092:	89be                	mv	s3,a5
ffffffe000201094:	874a                	mv	a4,s2
ffffffe000201096:	87ce                	mv	a5,s3
}
ffffffe000201098:	853a                	mv	a0,a4
ffffffe00020109a:	85be                	mv	a1,a5
ffffffe00020109c:	70e2                	ld	ra,56(sp)
ffffffe00020109e:	7442                	ld	s0,48(sp)
ffffffe0002010a0:	7922                	ld	s2,40(sp)
ffffffe0002010a2:	7982                	ld	s3,32(sp)
ffffffe0002010a4:	6121                	addi	sp,sp,64
ffffffe0002010a6:	8082                	ret

ffffffe0002010a8 <sbi_system_reset>:

struct sbiret sbi_system_reset(uint32_t reset_type, uint32_t reset_reason) {
ffffffe0002010a8:	7139                	addi	sp,sp,-64
ffffffe0002010aa:	fc06                	sd	ra,56(sp)
ffffffe0002010ac:	f822                	sd	s0,48(sp)
ffffffe0002010ae:	f44a                	sd	s2,40(sp)
ffffffe0002010b0:	f04e                	sd	s3,32(sp)
ffffffe0002010b2:	0080                	addi	s0,sp,64
ffffffe0002010b4:	87aa                	mv	a5,a0
ffffffe0002010b6:	872e                	mv	a4,a1
ffffffe0002010b8:	fcf42623          	sw	a5,-52(s0)
ffffffe0002010bc:	87ba                	mv	a5,a4
ffffffe0002010be:	fcf42423          	sw	a5,-56(s0)
    return sbi_ecall(0x53525354, 0, reset_type, reset_reason, 0, 0, 0, 0);
ffffffe0002010c2:	fcc46603          	lwu	a2,-52(s0)
ffffffe0002010c6:	fc846683          	lwu	a3,-56(s0)
ffffffe0002010ca:	4881                	li	a7,0
ffffffe0002010cc:	4801                	li	a6,0
ffffffe0002010ce:	4781                	li	a5,0
ffffffe0002010d0:	4701                	li	a4,0
ffffffe0002010d2:	4581                	li	a1,0
ffffffe0002010d4:	53525537          	lui	a0,0x53525
ffffffe0002010d8:	35450513          	addi	a0,a0,852 # 53525354 <PHY_SIZE+0x4b525354>
ffffffe0002010dc:	dc5ff0ef          	jal	ra,ffffffe000200ea0 <sbi_ecall>
ffffffe0002010e0:	872a                	mv	a4,a0
ffffffe0002010e2:	87ae                	mv	a5,a1
ffffffe0002010e4:	fce43823          	sd	a4,-48(s0)
ffffffe0002010e8:	fcf43c23          	sd	a5,-40(s0)
ffffffe0002010ec:	fd043703          	ld	a4,-48(s0)
ffffffe0002010f0:	fd843783          	ld	a5,-40(s0)
ffffffe0002010f4:	893a                	mv	s2,a4
ffffffe0002010f6:	89be                	mv	s3,a5
ffffffe0002010f8:	874a                	mv	a4,s2
ffffffe0002010fa:	87ce                	mv	a5,s3
}
ffffffe0002010fc:	853a                	mv	a0,a4
ffffffe0002010fe:	85be                	mv	a1,a5
ffffffe000201100:	70e2                	ld	ra,56(sp)
ffffffe000201102:	7442                	ld	s0,48(sp)
ffffffe000201104:	7922                	ld	s2,40(sp)
ffffffe000201106:	7982                	ld	s3,32(sp)
ffffffe000201108:	6121                	addi	sp,sp,64
ffffffe00020110a:	8082                	ret

ffffffe00020110c <sys_write>:
#include "syscall.h"
extern struct task_struct *current;
int64_t sys_write(uint64_t fd, const char *buf, uint64_t len) {
ffffffe00020110c:	7139                	addi	sp,sp,-64
ffffffe00020110e:	fc06                	sd	ra,56(sp)
ffffffe000201110:	f822                	sd	s0,48(sp)
ffffffe000201112:	0080                	addi	s0,sp,64
ffffffe000201114:	fca43c23          	sd	a0,-40(s0)
ffffffe000201118:	fcb43823          	sd	a1,-48(s0)
ffffffe00020111c:	fcc43423          	sd	a2,-56(s0)
    // Log("fd=%d, buf=%s, len=%d\n", fd, buf, len);
    int64_t ret;
    struct file *file = &(current->files->fd_array[fd]);
ffffffe000201120:	0000a797          	auipc	a5,0xa
ffffffe000201124:	ef078793          	addi	a5,a5,-272 # ffffffe00020b010 <current>
ffffffe000201128:	639c                	ld	a5,0(a5)
ffffffe00020112a:	7bd4                	ld	a3,176(a5)
ffffffe00020112c:	fd843703          	ld	a4,-40(s0)
ffffffe000201130:	87ba                	mv	a5,a4
ffffffe000201132:	0792                	slli	a5,a5,0x4
ffffffe000201134:	97ba                	add	a5,a5,a4
ffffffe000201136:	078e                	slli	a5,a5,0x3
ffffffe000201138:	97b6                	add	a5,a5,a3
ffffffe00020113a:	fef43023          	sd	a5,-32(s0)
    // 检查文件是否已打开
    if (file->opened == 0) {
ffffffe00020113e:	fe043783          	ld	a5,-32(s0)
ffffffe000201142:	439c                	lw	a5,0(a5)
ffffffe000201144:	e39d                	bnez	a5,ffffffe00020116a <sys_write+0x5e>
        Err("file not opened, fd=%d\n", fd);
ffffffe000201146:	fd843703          	ld	a4,-40(s0)
ffffffe00020114a:	00004697          	auipc	a3,0x4
ffffffe00020114e:	1be68693          	addi	a3,a3,446 # ffffffe000205308 <__func__.4>
ffffffe000201152:	4625                	li	a2,9
ffffffe000201154:	00004597          	auipc	a1,0x4
ffffffe000201158:	f7458593          	addi	a1,a1,-140 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe00020115c:	00004517          	auipc	a0,0x4
ffffffe000201160:	f7c50513          	addi	a0,a0,-132 # ffffffe0002050d8 <_srodata+0xd8>
ffffffe000201164:	6bc010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe000201168:	a001                	j	ffffffe000201168 <sys_write+0x5c>
        return ERROR_FILE_NOT_OPEN;
    }
    // 检查文件权限，确保文件是可写的
    if ((file->perms & FILE_WRITABLE) == 0) {
ffffffe00020116a:	fe043783          	ld	a5,-32(s0)
ffffffe00020116e:	43dc                	lw	a5,4(a5)
ffffffe000201170:	8b89                	andi	a5,a5,2
ffffffe000201172:	2781                	sext.w	a5,a5
ffffffe000201174:	e38d                	bnez	a5,ffffffe000201196 <sys_write+0x8a>
        Err("file is not writable\n");
ffffffe000201176:	00004697          	auipc	a3,0x4
ffffffe00020117a:	19268693          	addi	a3,a3,402 # ffffffe000205308 <__func__.4>
ffffffe00020117e:	4639                	li	a2,14
ffffffe000201180:	00004597          	auipc	a1,0x4
ffffffe000201184:	f4858593          	addi	a1,a1,-184 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe000201188:	00004517          	auipc	a0,0x4
ffffffe00020118c:	f8050513          	addi	a0,a0,-128 # ffffffe000205108 <_srodata+0x108>
ffffffe000201190:	690010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe000201194:	a001                	j	ffffffe000201194 <sys_write+0x88>
        return 255;
    }
    // 判断是标准输出、标准错误还是普通文件
    if (fd == 1) {  // stdout
ffffffe000201196:	fd843703          	ld	a4,-40(s0)
ffffffe00020119a:	4785                	li	a5,1
ffffffe00020119c:	00f71d63          	bne	a4,a5,ffffffe0002011b6 <sys_write+0xaa>
        ret = stdout_write(file, buf, len);  // 使用 stdout_write 处理输出
ffffffe0002011a0:	fc843603          	ld	a2,-56(s0)
ffffffe0002011a4:	fd043583          	ld	a1,-48(s0)
ffffffe0002011a8:	fe043503          	ld	a0,-32(s0)
ffffffe0002011ac:	1c9020ef          	jal	ra,ffffffe000203b74 <stdout_write>
ffffffe0002011b0:	fea43423          	sd	a0,-24(s0)
ffffffe0002011b4:	a095                	j	ffffffe000201218 <sys_write+0x10c>
    } else if (fd == 2) {  // stderr
ffffffe0002011b6:	fd843703          	ld	a4,-40(s0)
ffffffe0002011ba:	4789                	li	a5,2
ffffffe0002011bc:	00f71d63          	bne	a4,a5,ffffffe0002011d6 <sys_write+0xca>
        ret = stderr_write(file, buf, len);  // 使用 stderr_write 处理输出
ffffffe0002011c0:	fc843603          	ld	a2,-56(s0)
ffffffe0002011c4:	fd043583          	ld	a1,-48(s0)
ffffffe0002011c8:	fe043503          	ld	a0,-32(s0)
ffffffe0002011cc:	26d020ef          	jal	ra,ffffffe000203c38 <stderr_write>
ffffffe0002011d0:	fea43423          	sd	a0,-24(s0)
ffffffe0002011d4:	a091                	j	ffffffe000201218 <sys_write+0x10c>
    } else {
        // 对于其他普通文件，可以调用文件系统的写入操作
        if (file->write != NULL) {
ffffffe0002011d6:	fe043783          	ld	a5,-32(s0)
ffffffe0002011da:	779c                	ld	a5,40(a5)
ffffffe0002011dc:	cf91                	beqz	a5,ffffffe0002011f8 <sys_write+0xec>
            ret = file->write(file, buf, len);  // 调用对应文件类型的 write 函数
ffffffe0002011de:	fe043783          	ld	a5,-32(s0)
ffffffe0002011e2:	779c                	ld	a5,40(a5)
ffffffe0002011e4:	fc843603          	ld	a2,-56(s0)
ffffffe0002011e8:	fd043583          	ld	a1,-48(s0)
ffffffe0002011ec:	fe043503          	ld	a0,-32(s0)
ffffffe0002011f0:	9782                	jalr	a5
ffffffe0002011f2:	fea43423          	sd	a0,-24(s0)
ffffffe0002011f6:	a00d                	j	ffffffe000201218 <sys_write+0x10c>
        } else {
            Err("no write function defined for this file\n");
ffffffe0002011f8:	00004697          	auipc	a3,0x4
ffffffe0002011fc:	11068693          	addi	a3,a3,272 # ffffffe000205308 <__func__.4>
ffffffe000201200:	466d                	li	a2,27
ffffffe000201202:	00004597          	auipc	a1,0x4
ffffffe000201206:	ec658593          	addi	a1,a1,-314 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe00020120a:	00004517          	auipc	a0,0x4
ffffffe00020120e:	f2e50513          	addi	a0,a0,-210 # ffffffe000205138 <_srodata+0x138>
ffffffe000201212:	60e010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe000201216:	a001                	j	ffffffe000201216 <sys_write+0x10a>
            return 255;
        }
    }
    return ret;
ffffffe000201218:	fe843783          	ld	a5,-24(s0)
}
ffffffe00020121c:	853e                	mv	a0,a5
ffffffe00020121e:	70e2                	ld	ra,56(sp)
ffffffe000201220:	7442                	ld	s0,48(sp)
ffffffe000201222:	6121                	addi	sp,sp,64
ffffffe000201224:	8082                	ret

ffffffe000201226 <sys_read>:


int64_t sys_read(uint64_t fd, void *buf, uint64_t len) {
ffffffe000201226:	7139                	addi	sp,sp,-64
ffffffe000201228:	fc06                	sd	ra,56(sp)
ffffffe00020122a:	f822                	sd	s0,48(sp)
ffffffe00020122c:	0080                	addi	s0,sp,64
ffffffe00020122e:	fca43c23          	sd	a0,-40(s0)
ffffffe000201232:	fcb43823          	sd	a1,-48(s0)
ffffffe000201236:	fcc43423          	sd	a2,-56(s0)
    int64_t ret;
    struct file *file = &(current->files->fd_array[fd]);
ffffffe00020123a:	0000a797          	auipc	a5,0xa
ffffffe00020123e:	dd678793          	addi	a5,a5,-554 # ffffffe00020b010 <current>
ffffffe000201242:	639c                	ld	a5,0(a5)
ffffffe000201244:	7bd4                	ld	a3,176(a5)
ffffffe000201246:	fd843703          	ld	a4,-40(s0)
ffffffe00020124a:	87ba                	mv	a5,a4
ffffffe00020124c:	0792                	slli	a5,a5,0x4
ffffffe00020124e:	97ba                	add	a5,a5,a4
ffffffe000201250:	078e                	slli	a5,a5,0x3
ffffffe000201252:	97b6                	add	a5,a5,a3
ffffffe000201254:	fef43023          	sd	a5,-32(s0)

    // 检查文件是否已打开
    if (file->opened == 0) {
ffffffe000201258:	fe043783          	ld	a5,-32(s0)
ffffffe00020125c:	439c                	lw	a5,0(a5)
ffffffe00020125e:	e395                	bnez	a5,ffffffe000201282 <sys_read+0x5c>
        Err("file not opened\n");
ffffffe000201260:	00004697          	auipc	a3,0x4
ffffffe000201264:	0b868693          	addi	a3,a3,184 # ffffffe000205318 <__func__.3>
ffffffe000201268:	02900613          	li	a2,41
ffffffe00020126c:	00004597          	auipc	a1,0x4
ffffffe000201270:	e5c58593          	addi	a1,a1,-420 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe000201274:	00004517          	auipc	a0,0x4
ffffffe000201278:	f0450513          	addi	a0,a0,-252 # ffffffe000205178 <_srodata+0x178>
ffffffe00020127c:	5a4010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe000201280:	a001                	j	ffffffe000201280 <sys_read+0x5a>
        return ERROR_FILE_NOT_OPEN;
    }

    // 检查文件权限，确保文件是可读的
    if ((file->perms & FILE_READABLE) == 0) {
ffffffe000201282:	fe043783          	ld	a5,-32(s0)
ffffffe000201286:	43dc                	lw	a5,4(a5)
ffffffe000201288:	8b85                	andi	a5,a5,1
ffffffe00020128a:	2781                	sext.w	a5,a5
ffffffe00020128c:	e395                	bnez	a5,ffffffe0002012b0 <sys_read+0x8a>
        Err("file is not readable\n");
ffffffe00020128e:	00004697          	auipc	a3,0x4
ffffffe000201292:	08a68693          	addi	a3,a3,138 # ffffffe000205318 <__func__.3>
ffffffe000201296:	02f00613          	li	a2,47
ffffffe00020129a:	00004597          	auipc	a1,0x4
ffffffe00020129e:	e2e58593          	addi	a1,a1,-466 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe0002012a2:	00004517          	auipc	a0,0x4
ffffffe0002012a6:	efe50513          	addi	a0,a0,-258 # ffffffe0002051a0 <_srodata+0x1a0>
ffffffe0002012aa:	576010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe0002012ae:	a001                	j	ffffffe0002012ae <sys_read+0x88>
        return 255;
    }
    // 判断是标准输入，还是普通文件
    if (fd == 0) {  // stdin
ffffffe0002012b0:	fd843783          	ld	a5,-40(s0)
ffffffe0002012b4:	ef81                	bnez	a5,ffffffe0002012cc <sys_read+0xa6>
        ret = stdin_read(file, buf, len);  // 使用 stdin_read 处理输入
ffffffe0002012b6:	fc843603          	ld	a2,-56(s0)
ffffffe0002012ba:	fd043583          	ld	a1,-48(s0)
ffffffe0002012be:	fe043503          	ld	a0,-32(s0)
ffffffe0002012c2:	055020ef          	jal	ra,ffffffe000203b16 <stdin_read>
ffffffe0002012c6:	fea43423          	sd	a0,-24(s0)
ffffffe0002012ca:	a099                	j	ffffffe000201310 <sys_read+0xea>
    } else {
        // 对于其他普通文件，可以调用文件系统的读取操作
        if (file->read != NULL) {
ffffffe0002012cc:	fe043783          	ld	a5,-32(s0)
ffffffe0002012d0:	7b9c                	ld	a5,48(a5)
ffffffe0002012d2:	cf91                	beqz	a5,ffffffe0002012ee <sys_read+0xc8>
            ret = file->read(file, buf, len);  // 调用对应文件类型的 read 函数
ffffffe0002012d4:	fe043783          	ld	a5,-32(s0)
ffffffe0002012d8:	7b9c                	ld	a5,48(a5)
ffffffe0002012da:	fc843603          	ld	a2,-56(s0)
ffffffe0002012de:	fd043583          	ld	a1,-48(s0)
ffffffe0002012e2:	fe043503          	ld	a0,-32(s0)
ffffffe0002012e6:	9782                	jalr	a5
ffffffe0002012e8:	fea43423          	sd	a0,-24(s0)
ffffffe0002012ec:	a015                	j	ffffffe000201310 <sys_read+0xea>
        } else {
            Err("no read function defined for this file\n");
ffffffe0002012ee:	00004697          	auipc	a3,0x4
ffffffe0002012f2:	02a68693          	addi	a3,a3,42 # ffffffe000205318 <__func__.3>
ffffffe0002012f6:	03a00613          	li	a2,58
ffffffe0002012fa:	00004597          	auipc	a1,0x4
ffffffe0002012fe:	dce58593          	addi	a1,a1,-562 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe000201302:	00004517          	auipc	a0,0x4
ffffffe000201306:	ece50513          	addi	a0,a0,-306 # ffffffe0002051d0 <_srodata+0x1d0>
ffffffe00020130a:	516010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe00020130e:	a001                	j	ffffffe00020130e <sys_read+0xe8>
            return 255;
        }
    }
    return ret;
ffffffe000201310:	fe843783          	ld	a5,-24(s0)
}
ffffffe000201314:	853e                	mv	a0,a5
ffffffe000201316:	70e2                	ld	ra,56(sp)
ffffffe000201318:	7442                	ld	s0,48(sp)
ffffffe00020131a:	6121                	addi	sp,sp,64
ffffffe00020131c:	8082                	ret

ffffffe00020131e <sys_lseek>:

int64_t sys_lseek(uint64_t fd, uint64_t offset, uint64_t whence)
{
ffffffe00020131e:	7139                	addi	sp,sp,-64
ffffffe000201320:	fc06                	sd	ra,56(sp)
ffffffe000201322:	f822                	sd	s0,48(sp)
ffffffe000201324:	0080                	addi	s0,sp,64
ffffffe000201326:	fca43c23          	sd	a0,-40(s0)
ffffffe00020132a:	fcb43823          	sd	a1,-48(s0)
ffffffe00020132e:	fcc43423          	sd	a2,-56(s0)
    int64_t ret;
    struct file *file = &(current->files->fd_array[fd]);
ffffffe000201332:	0000a797          	auipc	a5,0xa
ffffffe000201336:	cde78793          	addi	a5,a5,-802 # ffffffe00020b010 <current>
ffffffe00020133a:	639c                	ld	a5,0(a5)
ffffffe00020133c:	7bd4                	ld	a3,176(a5)
ffffffe00020133e:	fd843703          	ld	a4,-40(s0)
ffffffe000201342:	87ba                	mv	a5,a4
ffffffe000201344:	0792                	slli	a5,a5,0x4
ffffffe000201346:	97ba                	add	a5,a5,a4
ffffffe000201348:	078e                	slli	a5,a5,0x3
ffffffe00020134a:	97b6                	add	a5,a5,a3
ffffffe00020134c:	fef43423          	sd	a5,-24(s0)
    // 检查文件是否已打开
    if (file->opened == 0) {
ffffffe000201350:	fe843783          	ld	a5,-24(s0)
ffffffe000201354:	439c                	lw	a5,0(a5)
ffffffe000201356:	e785                	bnez	a5,ffffffe00020137e <sys_lseek+0x60>
        Err("file not opened, fd=%d\n", fd);
ffffffe000201358:	fd843703          	ld	a4,-40(s0)
ffffffe00020135c:	00004697          	auipc	a3,0x4
ffffffe000201360:	fcc68693          	addi	a3,a3,-52 # ffffffe000205328 <__func__.2>
ffffffe000201364:	04700613          	li	a2,71
ffffffe000201368:	00004597          	auipc	a1,0x4
ffffffe00020136c:	d6058593          	addi	a1,a1,-672 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe000201370:	00004517          	auipc	a0,0x4
ffffffe000201374:	d6850513          	addi	a0,a0,-664 # ffffffe0002050d8 <_srodata+0xd8>
ffffffe000201378:	4a8010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe00020137c:	a001                	j	ffffffe00020137c <sys_lseek+0x5e>
        return ERROR_FILE_NOT_OPEN;
    }
    // 检查文件权限，确保文件是可写的
    if ((file->perms & FILE_WRITABLE) == 0) {
ffffffe00020137e:	fe843783          	ld	a5,-24(s0)
ffffffe000201382:	43dc                	lw	a5,4(a5)
ffffffe000201384:	8b89                	andi	a5,a5,2
ffffffe000201386:	2781                	sext.w	a5,a5
ffffffe000201388:	e395                	bnez	a5,ffffffe0002013ac <sys_lseek+0x8e>
        Err("file is not writable\n");
ffffffe00020138a:	00004697          	auipc	a3,0x4
ffffffe00020138e:	f9e68693          	addi	a3,a3,-98 # ffffffe000205328 <__func__.2>
ffffffe000201392:	04c00613          	li	a2,76
ffffffe000201396:	00004597          	auipc	a1,0x4
ffffffe00020139a:	d3258593          	addi	a1,a1,-718 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe00020139e:	00004517          	auipc	a0,0x4
ffffffe0002013a2:	d6a50513          	addi	a0,a0,-662 # ffffffe000205108 <_srodata+0x108>
ffffffe0002013a6:	47a010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe0002013aa:	a001                	j	ffffffe0002013aa <sys_lseek+0x8c>
        return 255;
    }

     if (file->lseek != NULL) {
ffffffe0002013ac:	fe843783          	ld	a5,-24(s0)
ffffffe0002013b0:	739c                	ld	a5,32(a5)
ffffffe0002013b2:	cf99                	beqz	a5,ffffffe0002013d0 <sys_lseek+0xb2>
        ret = file->lseek(file,offset,whence);  
ffffffe0002013b4:	fe843783          	ld	a5,-24(s0)
ffffffe0002013b8:	739c                	ld	a5,32(a5)
ffffffe0002013ba:	fd043703          	ld	a4,-48(s0)
ffffffe0002013be:	fc843603          	ld	a2,-56(s0)
ffffffe0002013c2:	85ba                	mv	a1,a4
ffffffe0002013c4:	fe843503          	ld	a0,-24(s0)
ffffffe0002013c8:	9782                	jalr	a5
ffffffe0002013ca:	fea43023          	sd	a0,-32(s0)
ffffffe0002013ce:	a015                	j	ffffffe0002013f2 <sys_lseek+0xd4>
    } else {
        Err("no lseek function defined for this file\n");
ffffffe0002013d0:	00004697          	auipc	a3,0x4
ffffffe0002013d4:	f5868693          	addi	a3,a3,-168 # ffffffe000205328 <__func__.2>
ffffffe0002013d8:	05300613          	li	a2,83
ffffffe0002013dc:	00004597          	auipc	a1,0x4
ffffffe0002013e0:	cec58593          	addi	a1,a1,-788 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe0002013e4:	00004517          	auipc	a0,0x4
ffffffe0002013e8:	e2c50513          	addi	a0,a0,-468 # ffffffe000205210 <_srodata+0x210>
ffffffe0002013ec:	434010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe0002013f0:	a001                	j	ffffffe0002013f0 <sys_lseek+0xd2>
        return 255;
    }
}
ffffffe0002013f2:	0001                	nop
ffffffe0002013f4:	853e                	mv	a0,a5
ffffffe0002013f6:	70e2                	ld	ra,56(sp)
ffffffe0002013f8:	7442                	ld	s0,48(sp)
ffffffe0002013fa:	6121                	addi	sp,sp,64
ffffffe0002013fc:	8082                	ret

ffffffe0002013fe <sys_openat>:

int64_t sys_openat(uint64_t dirfd, const char *pathname, uint64_t flags)
{
ffffffe0002013fe:	7175                	addi	sp,sp,-144
ffffffe000201400:	e506                	sd	ra,136(sp)
ffffffe000201402:	e122                	sd	s0,128(sp)
ffffffe000201404:	0900                	addi	s0,sp,144
ffffffe000201406:	f8a43423          	sd	a0,-120(s0)
ffffffe00020140a:	f8b43023          	sd	a1,-128(s0)
ffffffe00020140e:	f6c43c23          	sd	a2,-136(s0)
    //找到空闲描述符
    int i,fd=-1;
ffffffe000201412:	57fd                	li	a5,-1
ffffffe000201414:	fef42423          	sw	a5,-24(s0)
    for(i=3;i<MAX_FILE_NUMBER;i++)
ffffffe000201418:	478d                	li	a5,3
ffffffe00020141a:	fef42623          	sw	a5,-20(s0)
ffffffe00020141e:	a815                	j	ffffffe000201452 <sys_openat+0x54>
    {
        if(current->files->fd_array[i].opened==0)
ffffffe000201420:	0000a797          	auipc	a5,0xa
ffffffe000201424:	bf078793          	addi	a5,a5,-1040 # ffffffe00020b010 <current>
ffffffe000201428:	639c                	ld	a5,0(a5)
ffffffe00020142a:	7bd4                	ld	a3,176(a5)
ffffffe00020142c:	fec42703          	lw	a4,-20(s0)
ffffffe000201430:	87ba                	mv	a5,a4
ffffffe000201432:	0792                	slli	a5,a5,0x4
ffffffe000201434:	97ba                	add	a5,a5,a4
ffffffe000201436:	078e                	slli	a5,a5,0x3
ffffffe000201438:	97b6                	add	a5,a5,a3
ffffffe00020143a:	439c                	lw	a5,0(a5)
ffffffe00020143c:	e791                	bnez	a5,ffffffe000201448 <sys_openat+0x4a>
        {
            fd=i;
ffffffe00020143e:	fec42783          	lw	a5,-20(s0)
ffffffe000201442:	fef42423          	sw	a5,-24(s0)
            break;
ffffffe000201446:	a829                	j	ffffffe000201460 <sys_openat+0x62>
    for(i=3;i<MAX_FILE_NUMBER;i++)
ffffffe000201448:	fec42783          	lw	a5,-20(s0)
ffffffe00020144c:	2785                	addiw	a5,a5,1
ffffffe00020144e:	fef42623          	sw	a5,-20(s0)
ffffffe000201452:	fec42783          	lw	a5,-20(s0)
ffffffe000201456:	0007871b          	sext.w	a4,a5
ffffffe00020145a:	47bd                	li	a5,15
ffffffe00020145c:	fce7d2e3          	bge	a5,a4,ffffffe000201420 <sys_openat+0x22>
        }
    }
    if(fd==-1)
ffffffe000201460:	fe842783          	lw	a5,-24(s0)
ffffffe000201464:	0007871b          	sext.w	a4,a5
ffffffe000201468:	57fd                	li	a5,-1
ffffffe00020146a:	02f71363          	bne	a4,a5,ffffffe000201490 <sys_openat+0x92>
    {
        Err("too many files opened");
ffffffe00020146e:	00004697          	auipc	a3,0x4
ffffffe000201472:	eca68693          	addi	a3,a3,-310 # ffffffe000205338 <__func__.1>
ffffffe000201476:	06600613          	li	a2,102
ffffffe00020147a:	00004597          	auipc	a1,0x4
ffffffe00020147e:	c4e58593          	addi	a1,a1,-946 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe000201482:	00004517          	auipc	a0,0x4
ffffffe000201486:	dce50513          	addi	a0,a0,-562 # ffffffe000205250 <_srodata+0x250>
ffffffe00020148a:	396010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe00020148e:	a001                	j	ffffffe00020148e <sys_openat+0x90>
        return -1;
    }

    //转化文件名
    char lower_pathname[MAX_PATH_LENGTH];
    for(i=0;i<MAX_PATH_LENGTH-1;i++)
ffffffe000201490:	fe042623          	sw	zero,-20(s0)
ffffffe000201494:	a069                	j	ffffffe00020151e <sys_openat+0x120>
    {
        if(pathname[i]=='\0')
ffffffe000201496:	fec42783          	lw	a5,-20(s0)
ffffffe00020149a:	f8043703          	ld	a4,-128(s0)
ffffffe00020149e:	97ba                	add	a5,a5,a4
ffffffe0002014a0:	0007c783          	lbu	a5,0(a5)
ffffffe0002014a4:	c7d1                	beqz	a5,ffffffe000201530 <sys_openat+0x132>
            break;
        else if(pathname[i]>='A' && pathname[i]<='Z')
ffffffe0002014a6:	fec42783          	lw	a5,-20(s0)
ffffffe0002014aa:	f8043703          	ld	a4,-128(s0)
ffffffe0002014ae:	97ba                	add	a5,a5,a4
ffffffe0002014b0:	0007c783          	lbu	a5,0(a5)
ffffffe0002014b4:	873e                	mv	a4,a5
ffffffe0002014b6:	04000793          	li	a5,64
ffffffe0002014ba:	04e7f063          	bgeu	a5,a4,ffffffe0002014fa <sys_openat+0xfc>
ffffffe0002014be:	fec42783          	lw	a5,-20(s0)
ffffffe0002014c2:	f8043703          	ld	a4,-128(s0)
ffffffe0002014c6:	97ba                	add	a5,a5,a4
ffffffe0002014c8:	0007c783          	lbu	a5,0(a5)
ffffffe0002014cc:	873e                	mv	a4,a5
ffffffe0002014ce:	05a00793          	li	a5,90
ffffffe0002014d2:	02e7e463          	bltu	a5,a4,ffffffe0002014fa <sys_openat+0xfc>
            lower_pathname[i]=pathname[i]+32;
ffffffe0002014d6:	fec42783          	lw	a5,-20(s0)
ffffffe0002014da:	f8043703          	ld	a4,-128(s0)
ffffffe0002014de:	97ba                	add	a5,a5,a4
ffffffe0002014e0:	0007c783          	lbu	a5,0(a5)
ffffffe0002014e4:	0207879b          	addiw	a5,a5,32
ffffffe0002014e8:	0ff7f713          	zext.b	a4,a5
ffffffe0002014ec:	fec42783          	lw	a5,-20(s0)
ffffffe0002014f0:	17c1                	addi	a5,a5,-16
ffffffe0002014f2:	97a2                	add	a5,a5,s0
ffffffe0002014f4:	fae78023          	sb	a4,-96(a5)
ffffffe0002014f8:	a831                	j	ffffffe000201514 <sys_openat+0x116>
        else
            lower_pathname[i]=pathname[i];
ffffffe0002014fa:	fec42783          	lw	a5,-20(s0)
ffffffe0002014fe:	f8043703          	ld	a4,-128(s0)
ffffffe000201502:	97ba                	add	a5,a5,a4
ffffffe000201504:	0007c703          	lbu	a4,0(a5)
ffffffe000201508:	fec42783          	lw	a5,-20(s0)
ffffffe00020150c:	17c1                	addi	a5,a5,-16
ffffffe00020150e:	97a2                	add	a5,a5,s0
ffffffe000201510:	fae78023          	sb	a4,-96(a5)
    for(i=0;i<MAX_PATH_LENGTH-1;i++)
ffffffe000201514:	fec42783          	lw	a5,-20(s0)
ffffffe000201518:	2785                	addiw	a5,a5,1
ffffffe00020151a:	fef42623          	sw	a5,-20(s0)
ffffffe00020151e:	fec42783          	lw	a5,-20(s0)
ffffffe000201522:	0007871b          	sext.w	a4,a5
ffffffe000201526:	04e00793          	li	a5,78
ffffffe00020152a:	f6e7d6e3          	bge	a5,a4,ffffffe000201496 <sys_openat+0x98>
ffffffe00020152e:	a011                	j	ffffffe000201532 <sys_openat+0x134>
            break;
ffffffe000201530:	0001                	nop
    }
    lower_pathname[i]='\0';
ffffffe000201532:	fec42783          	lw	a5,-20(s0)
ffffffe000201536:	17c1                	addi	a5,a5,-16
ffffffe000201538:	97a2                	add	a5,a5,s0
ffffffe00020153a:	fa078023          	sb	zero,-96(a5)

    int64_t ret;
    ret= file_open(&current->files->fd_array[fd],lower_pathname,flags);
ffffffe00020153e:	0000a797          	auipc	a5,0xa
ffffffe000201542:	ad278793          	addi	a5,a5,-1326 # ffffffe00020b010 <current>
ffffffe000201546:	639c                	ld	a5,0(a5)
ffffffe000201548:	7bd4                	ld	a3,176(a5)
ffffffe00020154a:	fe842703          	lw	a4,-24(s0)
ffffffe00020154e:	87ba                	mv	a5,a4
ffffffe000201550:	0792                	slli	a5,a5,0x4
ffffffe000201552:	97ba                	add	a5,a5,a4
ffffffe000201554:	078e                	slli	a5,a5,0x3
ffffffe000201556:	97b6                	add	a5,a5,a3
ffffffe000201558:	f7843703          	ld	a4,-136(s0)
ffffffe00020155c:	0007069b          	sext.w	a3,a4
ffffffe000201560:	f9040713          	addi	a4,s0,-112
ffffffe000201564:	8636                	mv	a2,a3
ffffffe000201566:	85ba                	mv	a1,a4
ffffffe000201568:	853e                	mv	a0,a5
ffffffe00020156a:	330020ef          	jal	ra,ffffffe00020389a <file_open>
ffffffe00020156e:	87aa                	mv	a5,a0
ffffffe000201570:	fef43023          	sd	a5,-32(s0)
    if(ret==1)
ffffffe000201574:	fe043703          	ld	a4,-32(s0)
ffffffe000201578:	4785                	li	a5,1
ffffffe00020157a:	02f71363          	bne	a4,a5,ffffffe0002015a0 <sys_openat+0x1a2>
    {
        Err("Error opening file");
ffffffe00020157e:	00004697          	auipc	a3,0x4
ffffffe000201582:	dba68693          	addi	a3,a3,-582 # ffffffe000205338 <__func__.1>
ffffffe000201586:	07b00613          	li	a2,123
ffffffe00020158a:	00004597          	auipc	a1,0x4
ffffffe00020158e:	b3e58593          	addi	a1,a1,-1218 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe000201592:	00004517          	auipc	a0,0x4
ffffffe000201596:	cee50513          	addi	a0,a0,-786 # ffffffe000205280 <_srodata+0x280>
ffffffe00020159a:	286010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe00020159e:	a001                	j	ffffffe00020159e <sys_openat+0x1a0>
        return -1;
    }
    // printk("open file %s success, fd=%d\n",lower_pathname,fd);
    return fd;
ffffffe0002015a0:	fe842783          	lw	a5,-24(s0)
}
ffffffe0002015a4:	853e                	mv	a0,a5
ffffffe0002015a6:	60aa                	ld	ra,136(sp)
ffffffe0002015a8:	640a                	ld	s0,128(sp)
ffffffe0002015aa:	6149                	addi	sp,sp,144
ffffffe0002015ac:	8082                	ret

ffffffe0002015ae <sys_close>:

int64_t sys_close(uint64_t fd)
{
ffffffe0002015ae:	7179                	addi	sp,sp,-48
ffffffe0002015b0:	f406                	sd	ra,40(sp)
ffffffe0002015b2:	f022                	sd	s0,32(sp)
ffffffe0002015b4:	1800                	addi	s0,sp,48
ffffffe0002015b6:	fca43c23          	sd	a0,-40(s0)
    if(fd>=MAX_FILE_NUMBER||fd<0)
ffffffe0002015ba:	fd843703          	ld	a4,-40(s0)
ffffffe0002015be:	47bd                	li	a5,15
ffffffe0002015c0:	02e7f363          	bgeu	a5,a4,ffffffe0002015e6 <sys_close+0x38>
    {
        Err("invalid file descriptor");
ffffffe0002015c4:	00004697          	auipc	a3,0x4
ffffffe0002015c8:	d8468693          	addi	a3,a3,-636 # ffffffe000205348 <__func__.0>
ffffffe0002015cc:	08600613          	li	a2,134
ffffffe0002015d0:	00004597          	auipc	a1,0x4
ffffffe0002015d4:	af858593          	addi	a1,a1,-1288 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe0002015d8:	00004517          	auipc	a0,0x4
ffffffe0002015dc:	cd850513          	addi	a0,a0,-808 # ffffffe0002052b0 <_srodata+0x2b0>
ffffffe0002015e0:	240010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe0002015e4:	a001                	j	ffffffe0002015e4 <sys_close+0x36>
        return -1;
    }
    struct file *file = &current->files->fd_array[fd];
ffffffe0002015e6:	0000a797          	auipc	a5,0xa
ffffffe0002015ea:	a2a78793          	addi	a5,a5,-1494 # ffffffe00020b010 <current>
ffffffe0002015ee:	639c                	ld	a5,0(a5)
ffffffe0002015f0:	7bd4                	ld	a3,176(a5)
ffffffe0002015f2:	fd843703          	ld	a4,-40(s0)
ffffffe0002015f6:	87ba                	mv	a5,a4
ffffffe0002015f8:	0792                	slli	a5,a5,0x4
ffffffe0002015fa:	97ba                	add	a5,a5,a4
ffffffe0002015fc:	078e                	slli	a5,a5,0x3
ffffffe0002015fe:	97b6                	add	a5,a5,a3
ffffffe000201600:	fef43423          	sd	a5,-24(s0)
    if(file->opened==0)
ffffffe000201604:	fe843783          	ld	a5,-24(s0)
ffffffe000201608:	439c                	lw	a5,0(a5)
ffffffe00020160a:	e395                	bnez	a5,ffffffe00020162e <sys_close+0x80>
    {
        Err("file not opened");
ffffffe00020160c:	00004697          	auipc	a3,0x4
ffffffe000201610:	d3c68693          	addi	a3,a3,-708 # ffffffe000205348 <__func__.0>
ffffffe000201614:	08c00613          	li	a2,140
ffffffe000201618:	00004597          	auipc	a1,0x4
ffffffe00020161c:	ab058593          	addi	a1,a1,-1360 # ffffffe0002050c8 <_srodata+0xc8>
ffffffe000201620:	00004517          	auipc	a0,0x4
ffffffe000201624:	cc050513          	addi	a0,a0,-832 # ffffffe0002052e0 <_srodata+0x2e0>
ffffffe000201628:	1f8010ef          	jal	ra,ffffffe000202820 <printk>
ffffffe00020162c:	a001                	j	ffffffe00020162c <sys_close+0x7e>
        return -1;
    }
    file->opened = 0;
ffffffe00020162e:	fe843783          	ld	a5,-24(s0)
ffffffe000201632:	0007a023          	sw	zero,0(a5)
    file->cfo = 0;
ffffffe000201636:	fe843783          	ld	a5,-24(s0)
ffffffe00020163a:	0007b423          	sd	zero,8(a5)
    file->perms = 0;
ffffffe00020163e:	fe843783          	ld	a5,-24(s0)
ffffffe000201642:	0007a223          	sw	zero,4(a5)
    memset(&file->fat32_file, 0, sizeof(file->fat32_file));
ffffffe000201646:	fe843783          	ld	a5,-24(s0)
ffffffe00020164a:	07d1                	addi	a5,a5,20
ffffffe00020164c:	4631                	li	a2,12
ffffffe00020164e:	4581                	li	a1,0
ffffffe000201650:	853e                	mv	a0,a5
ffffffe000201652:	29c010ef          	jal	ra,ffffffe0002028ee <memset>
    memset(file->path, 0, MAX_PATH_LENGTH);
ffffffe000201656:	fe843783          	ld	a5,-24(s0)
ffffffe00020165a:	03878793          	addi	a5,a5,56
ffffffe00020165e:	05000613          	li	a2,80
ffffffe000201662:	4581                	li	a1,0
ffffffe000201664:	853e                	mv	a0,a5
ffffffe000201666:	288010ef          	jal	ra,ffffffe0002028ee <memset>
    return 0;
ffffffe00020166a:	4781                	li	a5,0
}
ffffffe00020166c:	853e                	mv	a0,a5
ffffffe00020166e:	70a2                	ld	ra,40(sp)
ffffffe000201670:	7402                	ld	s0,32(sp)
ffffffe000201672:	6145                	addi	sp,sp,48
ffffffe000201674:	8082                	ret

ffffffe000201676 <sys_getpid>:
unsigned int sys_getpid()
{
ffffffe000201676:	1141                	addi	sp,sp,-16
ffffffe000201678:	e422                	sd	s0,8(sp)
ffffffe00020167a:	0800                	addi	s0,sp,16
    // Log("sys_getpid=%d", current->pid);
    return current->pid;
ffffffe00020167c:	0000a797          	auipc	a5,0xa
ffffffe000201680:	99478793          	addi	a5,a5,-1644 # ffffffe00020b010 <current>
ffffffe000201684:	639c                	ld	a5,0(a5)
ffffffe000201686:	6f9c                	ld	a5,24(a5)
ffffffe000201688:	2781                	sext.w	a5,a5
ffffffe00020168a:	853e                	mv	a0,a5
ffffffe00020168c:	6422                	ld	s0,8(sp)
ffffffe00020168e:	0141                	addi	sp,sp,16
ffffffe000201690:	8082                	ret

ffffffe000201692 <trap_handler>:
#include "printk.h"
#include "proc.h"
#include "syscall.h"

extern void clock_set_next_event(void);
void trap_handler(uint64_t scause, uint64_t sepc, struct pt_regs *regs) {
ffffffe000201692:	7139                	addi	sp,sp,-64
ffffffe000201694:	fc06                	sd	ra,56(sp)
ffffffe000201696:	f822                	sd	s0,48(sp)
ffffffe000201698:	0080                	addi	s0,sp,64
ffffffe00020169a:	fca43c23          	sd	a0,-40(s0)
ffffffe00020169e:	fcb43823          	sd	a1,-48(s0)
ffffffe0002016a2:	fcc43423          	sd	a2,-56(s0)
    // 打印出scause和sepc的值
    //printk("\nscause = 0x%lx, sepc = 0x%lx\n", scause, sepc);
    // 判断是否是中断
    if (scause & 0x8000000000000000) {
ffffffe0002016a6:	fd843783          	ld	a5,-40(s0)
ffffffe0002016aa:	0207de63          	bgez	a5,ffffffe0002016e6 <trap_handler+0x54>
        // 是中断
        uint64_t interrupt_cause = scause & 0x7FFFFFFFFFFFFFFF; // 获取低位，用于判断中断类型
ffffffe0002016ae:	fd843703          	ld	a4,-40(s0)
ffffffe0002016b2:	57fd                	li	a5,-1
ffffffe0002016b4:	8385                	srli	a5,a5,0x1
ffffffe0002016b6:	8ff9                	and	a5,a5,a4
ffffffe0002016b8:	fef43423          	sd	a5,-24(s0)
        // 判断是否是时钟中断
        if (interrupt_cause == 5) {
ffffffe0002016bc:	fe843703          	ld	a4,-24(s0)
ffffffe0002016c0:	4795                	li	a5,5
ffffffe0002016c2:	00f71763          	bne	a4,a5,ffffffe0002016d0 <trap_handler+0x3e>
            //printk("[S] Supervisor Mode Timer Interrupt\n");
            // 设置下一次时钟中断
            clock_set_next_event();
ffffffe0002016c6:	b7ffe0ef          	jal	ra,ffffffe000200244 <clock_set_next_event>
            do_timer(); 
ffffffe0002016ca:	d66ff0ef          	jal	ra,ffffffe000200c30 <do_timer>
    } else {
        // syscall
        do_syscall(regs);
        regs->sepc = sepc+ 4;
    }
}
ffffffe0002016ce:	a03d                	j	ffffffe0002016fc <trap_handler+0x6a>
            printk("Unhandled interrupt: scause = 0x%lx, sepc = 0x%lx\n", scause, sepc);
ffffffe0002016d0:	fd043603          	ld	a2,-48(s0)
ffffffe0002016d4:	fd843583          	ld	a1,-40(s0)
ffffffe0002016d8:	00004517          	auipc	a0,0x4
ffffffe0002016dc:	c8050513          	addi	a0,a0,-896 # ffffffe000205358 <__func__.0+0x10>
ffffffe0002016e0:	140010ef          	jal	ra,ffffffe000202820 <printk>
}
ffffffe0002016e4:	a821                	j	ffffffe0002016fc <trap_handler+0x6a>
        do_syscall(regs);
ffffffe0002016e6:	fc843503          	ld	a0,-56(s0)
ffffffe0002016ea:	01c000ef          	jal	ra,ffffffe000201706 <do_syscall>
        regs->sepc = sepc+ 4;
ffffffe0002016ee:	fd043783          	ld	a5,-48(s0)
ffffffe0002016f2:	00478713          	addi	a4,a5,4
ffffffe0002016f6:	fc843783          	ld	a5,-56(s0)
ffffffe0002016fa:	f3f8                	sd	a4,224(a5)
}
ffffffe0002016fc:	0001                	nop
ffffffe0002016fe:	70e2                	ld	ra,56(sp)
ffffffe000201700:	7442                	ld	s0,48(sp)
ffffffe000201702:	6121                	addi	sp,sp,64
ffffffe000201704:	8082                	ret

ffffffe000201706 <do_syscall>:
extern struct task_struct *current;
void do_syscall(struct pt_regs* regs) {
ffffffe000201706:	1101                	addi	sp,sp,-32
ffffffe000201708:	ec06                	sd	ra,24(sp)
ffffffe00020170a:	e822                	sd	s0,16(sp)
ffffffe00020170c:	1000                	addi	s0,sp,32
ffffffe00020170e:	fea43423          	sd	a0,-24(s0)
    switch (regs->a[7]) {
ffffffe000201712:	fe843783          	ld	a5,-24(s0)
ffffffe000201716:	63bc                	ld	a5,64(a5)
ffffffe000201718:	04000713          	li	a4,64
ffffffe00020171c:	02f76b63          	bltu	a4,a5,ffffffe000201752 <do_syscall+0x4c>
ffffffe000201720:	03800713          	li	a4,56
ffffffe000201724:	10e7e563          	bltu	a5,a4,ffffffe00020182e <do_syscall+0x128>
ffffffe000201728:	fc878793          	addi	a5,a5,-56
ffffffe00020172c:	4721                	li	a4,8
ffffffe00020172e:	10f76063          	bltu	a4,a5,ffffffe00020182e <do_syscall+0x128>
ffffffe000201732:	00279713          	slli	a4,a5,0x2
ffffffe000201736:	00004797          	auipc	a5,0x4
ffffffe00020173a:	c9678793          	addi	a5,a5,-874 # ffffffe0002053cc <__func__.0+0x84>
ffffffe00020173e:	97ba                	add	a5,a5,a4
ffffffe000201740:	439c                	lw	a5,0(a5)
ffffffe000201742:	0007871b          	sext.w	a4,a5
ffffffe000201746:	00004797          	auipc	a5,0x4
ffffffe00020174a:	c8678793          	addi	a5,a5,-890 # ffffffe0002053cc <__func__.0+0x84>
ffffffe00020174e:	97ba                	add	a5,a5,a4
ffffffe000201750:	8782                	jr	a5
ffffffe000201752:	0ac00713          	li	a4,172
ffffffe000201756:	04e78d63          	beq	a5,a4,ffffffe0002017b0 <do_syscall+0xaa>
ffffffe00020175a:	a8d1                	j	ffffffe00020182e <do_syscall+0x128>
        case SYS_READ:
            regs->a[0] = sys_read(regs->a[0], (const char *)regs->a[1], regs->a[2]);
ffffffe00020175c:	fe843783          	ld	a5,-24(s0)
ffffffe000201760:	6798                	ld	a4,8(a5)
ffffffe000201762:	fe843783          	ld	a5,-24(s0)
ffffffe000201766:	6b9c                	ld	a5,16(a5)
ffffffe000201768:	86be                	mv	a3,a5
ffffffe00020176a:	fe843783          	ld	a5,-24(s0)
ffffffe00020176e:	6f9c                	ld	a5,24(a5)
ffffffe000201770:	863e                	mv	a2,a5
ffffffe000201772:	85b6                	mv	a1,a3
ffffffe000201774:	853a                	mv	a0,a4
ffffffe000201776:	ab1ff0ef          	jal	ra,ffffffe000201226 <sys_read>
ffffffe00020177a:	87aa                	mv	a5,a0
ffffffe00020177c:	873e                	mv	a4,a5
ffffffe00020177e:	fe843783          	ld	a5,-24(s0)
ffffffe000201782:	e798                	sd	a4,8(a5)
            break;
ffffffe000201784:	a8d1                	j	ffffffe000201858 <do_syscall+0x152>
        case SYS_WRITE:
            regs->a[0] = sys_write(regs->a[0], (const char *)regs->a[1], regs->a[2]);
ffffffe000201786:	fe843783          	ld	a5,-24(s0)
ffffffe00020178a:	6798                	ld	a4,8(a5)
ffffffe00020178c:	fe843783          	ld	a5,-24(s0)
ffffffe000201790:	6b9c                	ld	a5,16(a5)
ffffffe000201792:	86be                	mv	a3,a5
ffffffe000201794:	fe843783          	ld	a5,-24(s0)
ffffffe000201798:	6f9c                	ld	a5,24(a5)
ffffffe00020179a:	863e                	mv	a2,a5
ffffffe00020179c:	85b6                	mv	a1,a3
ffffffe00020179e:	853a                	mv	a0,a4
ffffffe0002017a0:	96dff0ef          	jal	ra,ffffffe00020110c <sys_write>
ffffffe0002017a4:	87aa                	mv	a5,a0
ffffffe0002017a6:	873e                	mv	a4,a5
ffffffe0002017a8:	fe843783          	ld	a5,-24(s0)
ffffffe0002017ac:	e798                	sd	a4,8(a5)
            break;
ffffffe0002017ae:	a06d                	j	ffffffe000201858 <do_syscall+0x152>
        case SYS_GETPID:
            regs->a[0] = current->pid;
ffffffe0002017b0:	0000a797          	auipc	a5,0xa
ffffffe0002017b4:	86078793          	addi	a5,a5,-1952 # ffffffe00020b010 <current>
ffffffe0002017b8:	639c                	ld	a5,0(a5)
ffffffe0002017ba:	6f98                	ld	a4,24(a5)
ffffffe0002017bc:	fe843783          	ld	a5,-24(s0)
ffffffe0002017c0:	e798                	sd	a4,8(a5)
            break;
ffffffe0002017c2:	a859                	j	ffffffe000201858 <do_syscall+0x152>
        case SYS_OPENAT:
            regs->a[0] = sys_openat(regs->a[0], (const char *)regs->a[1], regs->a[2]);
ffffffe0002017c4:	fe843783          	ld	a5,-24(s0)
ffffffe0002017c8:	6798                	ld	a4,8(a5)
ffffffe0002017ca:	fe843783          	ld	a5,-24(s0)
ffffffe0002017ce:	6b9c                	ld	a5,16(a5)
ffffffe0002017d0:	86be                	mv	a3,a5
ffffffe0002017d2:	fe843783          	ld	a5,-24(s0)
ffffffe0002017d6:	6f9c                	ld	a5,24(a5)
ffffffe0002017d8:	863e                	mv	a2,a5
ffffffe0002017da:	85b6                	mv	a1,a3
ffffffe0002017dc:	853a                	mv	a0,a4
ffffffe0002017de:	c21ff0ef          	jal	ra,ffffffe0002013fe <sys_openat>
ffffffe0002017e2:	87aa                	mv	a5,a0
ffffffe0002017e4:	873e                	mv	a4,a5
ffffffe0002017e6:	fe843783          	ld	a5,-24(s0)
ffffffe0002017ea:	e798                	sd	a4,8(a5)
            break;
ffffffe0002017ec:	a0b5                	j	ffffffe000201858 <do_syscall+0x152>
        case SYS_CLOSE:
            regs->a[0] = sys_close(regs->a[0]);
ffffffe0002017ee:	fe843783          	ld	a5,-24(s0)
ffffffe0002017f2:	679c                	ld	a5,8(a5)
ffffffe0002017f4:	853e                	mv	a0,a5
ffffffe0002017f6:	db9ff0ef          	jal	ra,ffffffe0002015ae <sys_close>
ffffffe0002017fa:	87aa                	mv	a5,a0
ffffffe0002017fc:	873e                	mv	a4,a5
ffffffe0002017fe:	fe843783          	ld	a5,-24(s0)
ffffffe000201802:	e798                	sd	a4,8(a5)
            break;
ffffffe000201804:	a891                	j	ffffffe000201858 <do_syscall+0x152>
        case SYS_LSEEK:
            regs->a[0] = sys_lseek(regs->a[0],regs->a[1], regs->a[2]);
ffffffe000201806:	fe843783          	ld	a5,-24(s0)
ffffffe00020180a:	6798                	ld	a4,8(a5)
ffffffe00020180c:	fe843783          	ld	a5,-24(s0)
ffffffe000201810:	6b94                	ld	a3,16(a5)
ffffffe000201812:	fe843783          	ld	a5,-24(s0)
ffffffe000201816:	6f9c                	ld	a5,24(a5)
ffffffe000201818:	863e                	mv	a2,a5
ffffffe00020181a:	85b6                	mv	a1,a3
ffffffe00020181c:	853a                	mv	a0,a4
ffffffe00020181e:	b01ff0ef          	jal	ra,ffffffe00020131e <sys_lseek>
ffffffe000201822:	87aa                	mv	a5,a0
ffffffe000201824:	873e                	mv	a4,a5
ffffffe000201826:	fe843783          	ld	a5,-24(s0)
ffffffe00020182a:	e798                	sd	a4,8(a5)
            break;
ffffffe00020182c:	a035                	j	ffffffe000201858 <do_syscall+0x152>

        default:
            Err("not support syscall id = %d", regs->a[7]);
ffffffe00020182e:	fe843783          	ld	a5,-24(s0)
ffffffe000201832:	63bc                	ld	a5,64(a5)
ffffffe000201834:	873e                	mv	a4,a5
ffffffe000201836:	00004697          	auipc	a3,0x4
ffffffe00020183a:	bba68693          	addi	a3,a3,-1094 # ffffffe0002053f0 <__func__.0>
ffffffe00020183e:	03500613          	li	a2,53
ffffffe000201842:	00004597          	auipc	a1,0x4
ffffffe000201846:	b4e58593          	addi	a1,a1,-1202 # ffffffe000205390 <__func__.0+0x48>
ffffffe00020184a:	00004517          	auipc	a0,0x4
ffffffe00020184e:	b4e50513          	addi	a0,a0,-1202 # ffffffe000205398 <__func__.0+0x50>
ffffffe000201852:	7cf000ef          	jal	ra,ffffffe000202820 <printk>
ffffffe000201856:	a001                	j	ffffffe000201856 <do_syscall+0x150>
    }
}
ffffffe000201858:	0001                	nop
ffffffe00020185a:	60e2                	ld	ra,24(sp)
ffffffe00020185c:	6442                	ld	s0,16(sp)
ffffffe00020185e:	6105                	addi	sp,sp,32
ffffffe000201860:	8082                	ret

ffffffe000201862 <io_to_virt>:

static inline void memory_barrier() {
    asm volatile ("fence rw, rw"); // Full memory fence for both read and write
}

static inline uint64_t io_to_virt(uint64_t pa) {
ffffffe000201862:	1101                	addi	sp,sp,-32
ffffffe000201864:	ec22                	sd	s0,24(sp)
ffffffe000201866:	1000                	addi	s0,sp,32
ffffffe000201868:	fea43423          	sd	a0,-24(s0)
    return pa + IOMAP_OFFSET;
ffffffe00020186c:	fe843703          	ld	a4,-24(s0)
ffffffe000201870:	57e5                	li	a5,-7
ffffffe000201872:	178e                	slli	a5,a5,0x23
ffffffe000201874:	97ba                	add	a5,a5,a4
}
ffffffe000201876:	853e                	mv	a0,a5
ffffffe000201878:	6462                	ld	s0,24(sp)
ffffffe00020187a:	6105                	addi	sp,sp,32
ffffffe00020187c:	8082                	ret

ffffffe00020187e <setup_vm>:
#define PTE_V (1L << 0) 
#define PTE_R (1L << 1)
#define PTE_W (1L << 2)
#define PTE_X (1L << 3)

void setup_vm() {
ffffffe00020187e:	1101                	addi	sp,sp,-32
ffffffe000201880:	ec22                	sd	s0,24(sp)
ffffffe000201882:	1000                	addi	s0,sp,32
     *     中间 9 bit 作为 early_pgtbl 的 index
     *     低 30 bit 作为页内偏移，这里注意到 30 = 9 + 9 + 12，即我们只使用根页表，根页表的每个 entry 都对应 1GiB 的区域
     * 3. Page Table Entry 的权限 V | R | W | X 位设置为 1
    **/
    // 初始化根页表的索引，映射 1GiB 的物理地址到两个虚拟地址
    int index1 = (PHY_START >> 30) & 0x1FF;  // 计算 0x80000000 在根页表的索引位置
ffffffe000201884:	4789                	li	a5,2
ffffffe000201886:	fef42623          	sw	a5,-20(s0)
    int index2 = (VM_START >> 30) & 0x1FF;  // 计算 0xffffffe000000000 在根页表的索引位置
ffffffe00020188a:	18000793          	li	a5,384
ffffffe00020188e:	fef42423          	sw	a5,-24(s0)
    // 设置页表项权限为 V | R | W | X
    uint64_t perm = (1 << 0) | (1 << 1) | (1 << 2) | (1 << 3); // V R W X
ffffffe000201892:	47bd                	li	a5,15
ffffffe000201894:	fef43023          	sd	a5,-32(s0)
    // 1. 将物理地址映射到相同的虚拟地址
    early_pgtbl[index1] = (PHY_START >> 12 << 10) | perm;  // 设置页表项，启用 V, R, W, X 权限
ffffffe000201898:	fe043703          	ld	a4,-32(s0)
ffffffe00020189c:	200007b7          	lui	a5,0x20000
ffffffe0002018a0:	8f5d                	or	a4,a4,a5
ffffffe0002018a2:	0000a697          	auipc	a3,0xa
ffffffe0002018a6:	75e68693          	addi	a3,a3,1886 # ffffffe00020c000 <early_pgtbl>
ffffffe0002018aa:	fec42783          	lw	a5,-20(s0)
ffffffe0002018ae:	078e                	slli	a5,a5,0x3
ffffffe0002018b0:	97b6                	add	a5,a5,a3
ffffffe0002018b2:	e398                	sd	a4,0(a5)
    // 2. 将物理地址映射到 direct mapping area
    early_pgtbl[index2] = (PHY_START >> 12 << 10) | perm;  // 映射到虚拟地址 0xffffffe000000000
ffffffe0002018b4:	fe043703          	ld	a4,-32(s0)
ffffffe0002018b8:	200007b7          	lui	a5,0x20000
ffffffe0002018bc:	8f5d                	or	a4,a4,a5
ffffffe0002018be:	0000a697          	auipc	a3,0xa
ffffffe0002018c2:	74268693          	addi	a3,a3,1858 # ffffffe00020c000 <early_pgtbl>
ffffffe0002018c6:	fe842783          	lw	a5,-24(s0)
ffffffe0002018ca:	078e                	slli	a5,a5,0x3
ffffffe0002018cc:	97b6                	add	a5,a5,a3
ffffffe0002018ce:	e398                	sd	a4,0(a5)
    // Log("setup_vm: early_pgtbl[%d] = %p\n");
}
ffffffe0002018d0:	0001                	nop
ffffffe0002018d2:	6462                	ld	s0,24(sp)
ffffffe0002018d4:	6105                	addi	sp,sp,32
ffffffe0002018d6:	8082                	ret

ffffffe0002018d8 <setup_vm_final>:

extern uint64_t _stext, _etext, _srodata, _erodata, _sdata, _edata, _sbss, _ebss,_ekernel;
uint64_t swapper_pg_dir[512] __attribute__((__aligned__(0x1000)));
void setup_vm_final() {
ffffffe0002018d8:	715d                	addi	sp,sp,-80
ffffffe0002018da:	e486                	sd	ra,72(sp)
ffffffe0002018dc:	e0a2                	sd	s0,64(sp)
ffffffe0002018de:	0880                	addi	s0,sp,80
    uint64_t perm_xrv = 0b1011; // X|-|R|V
ffffffe0002018e0:	47ad                	li	a5,11
ffffffe0002018e2:	fef43423          	sd	a5,-24(s0)
    uint64_t perm_rv = 0b0011;  // -|-|R|V
ffffffe0002018e6:	478d                	li	a5,3
ffffffe0002018e8:	fef43023          	sd	a5,-32(s0)
    uint64_t perm_wrv = 0b0111; // -|W|R|V
ffffffe0002018ec:	479d                	li	a5,7
ffffffe0002018ee:	fcf43c23          	sd	a5,-40(s0)
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_edata - (uint64_t)&_sdata);
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_srodata - (uint64_t)&_stext);
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_sdata - (uint64_t)&_srodata);
    // Log("setup_vm_final: size = %p\n", (uint64_t)&_ekernel - (uint64_t)&_stext);
    // 映射内核文本段（代码段）：只读和可执行
    create_mapping(swapper_pg_dir, (uint64_t)&_stext, 
ffffffe0002018f2:	ffffe597          	auipc	a1,0xffffe
ffffffe0002018f6:	70e58593          	addi	a1,a1,1806 # ffffffe000200000 <_skernel>
        (uint64_t)&_stext - PA2VA_OFFSET, 
ffffffe0002018fa:	ffffe717          	auipc	a4,0xffffe
ffffffe0002018fe:	70670713          	addi	a4,a4,1798 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir, (uint64_t)&_stext, 
ffffffe000201902:	04100793          	li	a5,65
ffffffe000201906:	07fe                	slli	a5,a5,0x1f
ffffffe000201908:	00f70633          	add	a2,a4,a5
        (uint64_t)&_srodata - (uint64_t)&_stext, perm_xrv);
ffffffe00020190c:	00003717          	auipc	a4,0x3
ffffffe000201910:	6f470713          	addi	a4,a4,1780 # ffffffe000205000 <_srodata>
ffffffe000201914:	ffffe797          	auipc	a5,0xffffe
ffffffe000201918:	6ec78793          	addi	a5,a5,1772 # ffffffe000200000 <_skernel>
    create_mapping(swapper_pg_dir, (uint64_t)&_stext, 
ffffffe00020191c:	40f707b3          	sub	a5,a4,a5
ffffffe000201920:	fe843703          	ld	a4,-24(s0)
ffffffe000201924:	86be                	mv	a3,a5
ffffffe000201926:	0000b517          	auipc	a0,0xb
ffffffe00020192a:	6da50513          	addi	a0,a0,1754 # ffffffe00020d000 <swapper_pg_dir>
ffffffe00020192e:	112000ef          	jal	ra,ffffffe000201a40 <create_mapping>
    // 映射内核只读数据段：只读
    create_mapping(swapper_pg_dir, (uint64_t)&_srodata, 
ffffffe000201932:	00003597          	auipc	a1,0x3
ffffffe000201936:	6ce58593          	addi	a1,a1,1742 # ffffffe000205000 <_srodata>
        (uint64_t)&_srodata - PA2VA_OFFSET, 
ffffffe00020193a:	00003717          	auipc	a4,0x3
ffffffe00020193e:	6c670713          	addi	a4,a4,1734 # ffffffe000205000 <_srodata>
    create_mapping(swapper_pg_dir, (uint64_t)&_srodata, 
ffffffe000201942:	04100793          	li	a5,65
ffffffe000201946:	07fe                	slli	a5,a5,0x1f
ffffffe000201948:	00f70633          	add	a2,a4,a5
        (uint64_t)&_sdata - (uint64_t)&_srodata, perm_rv);
ffffffe00020194c:	00004717          	auipc	a4,0x4
ffffffe000201950:	6b470713          	addi	a4,a4,1716 # ffffffe000206000 <TIMECLOCK>
ffffffe000201954:	00003797          	auipc	a5,0x3
ffffffe000201958:	6ac78793          	addi	a5,a5,1708 # ffffffe000205000 <_srodata>
    create_mapping(swapper_pg_dir, (uint64_t)&_srodata, 
ffffffe00020195c:	40f707b3          	sub	a5,a4,a5
ffffffe000201960:	fe043703          	ld	a4,-32(s0)
ffffffe000201964:	86be                	mv	a3,a5
ffffffe000201966:	0000b517          	auipc	a0,0xb
ffffffe00020196a:	69a50513          	addi	a0,a0,1690 # ffffffe00020d000 <swapper_pg_dir>
ffffffe00020196e:	0d2000ef          	jal	ra,ffffffe000201a40 <create_mapping>
    // 映射其他内存区域（可读可写）
    uint64_t pa_start = (uint64_t)&_sdata - PA2VA_OFFSET;
ffffffe000201972:	00004717          	auipc	a4,0x4
ffffffe000201976:	68e70713          	addi	a4,a4,1678 # ffffffe000206000 <TIMECLOCK>
ffffffe00020197a:	04100793          	li	a5,65
ffffffe00020197e:	07fe                	slli	a5,a5,0x1f
ffffffe000201980:	97ba                	add	a5,a5,a4
ffffffe000201982:	fcf43823          	sd	a5,-48(s0)
    uint64_t size = PHY_END - pa_start;
ffffffe000201986:	47c5                	li	a5,17
ffffffe000201988:	01b79713          	slli	a4,a5,0x1b
ffffffe00020198c:	fd043783          	ld	a5,-48(s0)
ffffffe000201990:	40f707b3          	sub	a5,a4,a5
ffffffe000201994:	fcf43423          	sd	a5,-56(s0)
    create_mapping(swapper_pg_dir, (uint64_t)&_sdata, 
ffffffe000201998:	00004797          	auipc	a5,0x4
ffffffe00020199c:	66878793          	addi	a5,a5,1640 # ffffffe000206000 <TIMECLOCK>
ffffffe0002019a0:	fd843703          	ld	a4,-40(s0)
ffffffe0002019a4:	fc843683          	ld	a3,-56(s0)
ffffffe0002019a8:	fd043603          	ld	a2,-48(s0)
ffffffe0002019ac:	85be                	mv	a1,a5
ffffffe0002019ae:	0000b517          	auipc	a0,0xb
ffffffe0002019b2:	65250513          	addi	a0,a0,1618 # ffffffe00020d000 <swapper_pg_dir>
ffffffe0002019b6:	08a000ef          	jal	ra,ffffffe000201a40 <create_mapping>
        pa_start, 
        size, perm_wrv);
    create_mapping(swapper_pg_dir, io_to_virt(VIRTIO_START), VIRTIO_START, VIRTIO_SIZE * VIRTIO_COUNT, PTE_W | PTE_R | PTE_V);
ffffffe0002019ba:	10001537          	lui	a0,0x10001
ffffffe0002019be:	ea5ff0ef          	jal	ra,ffffffe000201862 <io_to_virt>
ffffffe0002019c2:	87aa                	mv	a5,a0
ffffffe0002019c4:	471d                	li	a4,7
ffffffe0002019c6:	66a1                	lui	a3,0x8
ffffffe0002019c8:	10001637          	lui	a2,0x10001
ffffffe0002019cc:	85be                	mv	a1,a5
ffffffe0002019ce:	0000b517          	auipc	a0,0xb
ffffffe0002019d2:	63250513          	addi	a0,a0,1586 # ffffffe00020d000 <swapper_pg_dir>
ffffffe0002019d6:	06a000ef          	jal	ra,ffffffe000201a40 <create_mapping>
    Log("finish create_mapping");
ffffffe0002019da:	00004697          	auipc	a3,0x4
ffffffe0002019de:	a5e68693          	addi	a3,a3,-1442 # ffffffe000205438 <__func__.0>
ffffffe0002019e2:	04400613          	li	a2,68
ffffffe0002019e6:	00004597          	auipc	a1,0x4
ffffffe0002019ea:	a1a58593          	addi	a1,a1,-1510 # ffffffe000205400 <__func__.0+0x10>
ffffffe0002019ee:	00004517          	auipc	a0,0x4
ffffffe0002019f2:	a1a50513          	addi	a0,a0,-1510 # ffffffe000205408 <__func__.0+0x18>
ffffffe0002019f6:	62b000ef          	jal	ra,ffffffe000202820 <printk>
    // 设置 satp 寄存器，使用 swapper_pg_dir
    uint64_t swapper_pg_dir_pa = ((uint64_t)swapper_pg_dir - PA2VA_OFFSET) >> 12; //设置PPN
ffffffe0002019fa:	0000b717          	auipc	a4,0xb
ffffffe0002019fe:	60670713          	addi	a4,a4,1542 # ffffffe00020d000 <swapper_pg_dir>
ffffffe000201a02:	04100793          	li	a5,65
ffffffe000201a06:	07fe                	slli	a5,a5,0x1f
ffffffe000201a08:	97ba                	add	a5,a5,a4
ffffffe000201a0a:	83b1                	srli	a5,a5,0xc
ffffffe000201a0c:	fcf43023          	sd	a5,-64(s0)
    uint64_t satp_val = (8ULL << 60) | swapper_pg_dir_pa;//设置mode为SV39
ffffffe000201a10:	fc043703          	ld	a4,-64(s0)
ffffffe000201a14:	57fd                	li	a5,-1
ffffffe000201a16:	17fe                	slli	a5,a5,0x3f
ffffffe000201a18:	8fd9                	or	a5,a5,a4
ffffffe000201a1a:	faf43c23          	sd	a5,-72(s0)
    csr_write(satp, satp_val);
ffffffe000201a1e:	fb843783          	ld	a5,-72(s0)
ffffffe000201a22:	faf43823          	sd	a5,-80(s0)
ffffffe000201a26:	fb043783          	ld	a5,-80(s0)
ffffffe000201a2a:	18079073          	csrw	satp,a5
    // 刷新 TLB 和指令缓存
    asm volatile("sfence.vma zero, zero");
ffffffe000201a2e:	12000073          	sfence.vma
    asm volatile("fence.i");
ffffffe000201a32:	0000100f          	fence.i
}
ffffffe000201a36:	0001                	nop
ffffffe000201a38:	60a6                	ld	ra,72(sp)
ffffffe000201a3a:	6406                	ld	s0,64(sp)
ffffffe000201a3c:	6161                	addi	sp,sp,80
ffffffe000201a3e:	8082                	ret

ffffffe000201a40 <create_mapping>:
     * perm 为映射的权限（即页表项的低 8 位）
     * 
     * 创建多级页表的时候可以使用 kalloc() 来获取一页作为页表目录
     * 可以使用 V bit 来判断页表项是否存在
    **/
void create_mapping(uint64_t *pgtbl, uint64_t va, uint64_t pa, uint64_t sz, uint64_t perm) {
ffffffe000201a40:	7119                	addi	sp,sp,-128
ffffffe000201a42:	fc86                	sd	ra,120(sp)
ffffffe000201a44:	f8a2                	sd	s0,112(sp)
ffffffe000201a46:	0100                	addi	s0,sp,128
ffffffe000201a48:	faa43423          	sd	a0,-88(s0)
ffffffe000201a4c:	fab43023          	sd	a1,-96(s0)
ffffffe000201a50:	f8c43c23          	sd	a2,-104(s0)
ffffffe000201a54:	f8d43823          	sd	a3,-112(s0)
ffffffe000201a58:	f8e43423          	sd	a4,-120(s0)
    //Log("create_mapping: pgtbl = %x, va = %x, pa = %x, sz = %x, perm = %p\n", pgtbl, va, pa, sz, perm);
    for (uint64_t offset = 0; offset < sz; offset += PGSIZE) {
ffffffe000201a5c:	fe043423          	sd	zero,-24(s0)
ffffffe000201a60:	a239                	j	ffffffe000201b6e <create_mapping+0x12e>
        //打印页面数
        //Log("create_mapping: page = %d\n" ,offset/PGSIZE);
        uint64_t *current_pgtbl = pgtbl;  // 根页表
ffffffe000201a62:	fa843783          	ld	a5,-88(s0)
ffffffe000201a66:	fef43023          	sd	a5,-32(s0)
        uint64_t vpn[3] = {
            (va >> 12) & 0x1FF,        // VPN[0] 叶子页表index
ffffffe000201a6a:	fa043783          	ld	a5,-96(s0)
ffffffe000201a6e:	83b1                	srli	a5,a5,0xc
ffffffe000201a70:	1ff7f793          	andi	a5,a5,511
        uint64_t vpn[3] = {
ffffffe000201a74:	faf43c23          	sd	a5,-72(s0)
            (va >> 21) & 0x1FF,        // VPN[1] 第二级页表index
ffffffe000201a78:	fa043783          	ld	a5,-96(s0)
ffffffe000201a7c:	83d5                	srli	a5,a5,0x15
ffffffe000201a7e:	1ff7f793          	andi	a5,a5,511
        uint64_t vpn[3] = {
ffffffe000201a82:	fcf43023          	sd	a5,-64(s0)
            (va >> 30) & 0x1FF         // VPN[2] 根页表index
ffffffe000201a86:	fa043783          	ld	a5,-96(s0)
ffffffe000201a8a:	83f9                	srli	a5,a5,0x1e
ffffffe000201a8c:	1ff7f793          	andi	a5,a5,511
        uint64_t vpn[3] = {
ffffffe000201a90:	fcf43423          	sd	a5,-56(s0)
        };
        for (int level = 2; level > 0; --level) {
ffffffe000201a94:	4789                	li	a5,2
ffffffe000201a96:	fcf42e23          	sw	a5,-36(s0)
ffffffe000201a9a:	a061                	j	ffffffe000201b22 <create_mapping+0xe2>
            // 检查当前层级页表项是否有效
            if (!(current_pgtbl[vpn[level]] & 0x1)) {//1为valid位
ffffffe000201a9c:	fdc42783          	lw	a5,-36(s0)
ffffffe000201aa0:	078e                	slli	a5,a5,0x3
ffffffe000201aa2:	17c1                	addi	a5,a5,-16
ffffffe000201aa4:	97a2                	add	a5,a5,s0
ffffffe000201aa6:	fc87b783          	ld	a5,-56(a5)
ffffffe000201aaa:	078e                	slli	a5,a5,0x3
ffffffe000201aac:	fe043703          	ld	a4,-32(s0)
ffffffe000201ab0:	97ba                	add	a5,a5,a4
ffffffe000201ab2:	639c                	ld	a5,0(a5)
ffffffe000201ab4:	8b85                	andi	a5,a5,1
ffffffe000201ab6:	ef85                	bnez	a5,ffffffe000201aee <create_mapping+0xae>
                // 如果无效，分配一个新的页表
                uint64_t *new_table = (uint64_t *)kalloc();
ffffffe000201ab8:	c8dfe0ef          	jal	ra,ffffffe000200744 <kalloc>
ffffffe000201abc:	fca43823          	sd	a0,-48(s0)
                current_pgtbl[vpn[level]] = ((uint64_t)new_table - PA2VA_OFFSET) >> 12 << 10 | 0x1;
ffffffe000201ac0:	fd043703          	ld	a4,-48(s0)
ffffffe000201ac4:	04100793          	li	a5,65
ffffffe000201ac8:	07fe                	slli	a5,a5,0x1f
ffffffe000201aca:	97ba                	add	a5,a5,a4
ffffffe000201acc:	83b1                	srli	a5,a5,0xc
ffffffe000201ace:	00a79713          	slli	a4,a5,0xa
ffffffe000201ad2:	fdc42783          	lw	a5,-36(s0)
ffffffe000201ad6:	078e                	slli	a5,a5,0x3
ffffffe000201ad8:	17c1                	addi	a5,a5,-16
ffffffe000201ada:	97a2                	add	a5,a5,s0
ffffffe000201adc:	fc87b783          	ld	a5,-56(a5)
ffffffe000201ae0:	078e                	slli	a5,a5,0x3
ffffffe000201ae2:	fe043683          	ld	a3,-32(s0)
ffffffe000201ae6:	97b6                	add	a5,a5,a3
ffffffe000201ae8:	00176713          	ori	a4,a4,1
ffffffe000201aec:	e398                	sd	a4,0(a5)
            }
            // 将当前指针更新为下一层级页表
            current_pgtbl = (uint64_t *)((current_pgtbl[vpn[level]] >> 10 << 12) + PA2VA_OFFSET);
ffffffe000201aee:	fdc42783          	lw	a5,-36(s0)
ffffffe000201af2:	078e                	slli	a5,a5,0x3
ffffffe000201af4:	17c1                	addi	a5,a5,-16
ffffffe000201af6:	97a2                	add	a5,a5,s0
ffffffe000201af8:	fc87b783          	ld	a5,-56(a5)
ffffffe000201afc:	078e                	slli	a5,a5,0x3
ffffffe000201afe:	fe043703          	ld	a4,-32(s0)
ffffffe000201b02:	97ba                	add	a5,a5,a4
ffffffe000201b04:	639c                	ld	a5,0(a5)
ffffffe000201b06:	83a9                	srli	a5,a5,0xa
ffffffe000201b08:	00c79713          	slli	a4,a5,0xc
ffffffe000201b0c:	fbf00793          	li	a5,-65
ffffffe000201b10:	07fe                	slli	a5,a5,0x1f
ffffffe000201b12:	97ba                	add	a5,a5,a4
ffffffe000201b14:	fef43023          	sd	a5,-32(s0)
        for (int level = 2; level > 0; --level) {
ffffffe000201b18:	fdc42783          	lw	a5,-36(s0)
ffffffe000201b1c:	37fd                	addiw	a5,a5,-1
ffffffe000201b1e:	fcf42e23          	sw	a5,-36(s0)
ffffffe000201b22:	fdc42783          	lw	a5,-36(s0)
ffffffe000201b26:	2781                	sext.w	a5,a5
ffffffe000201b28:	f6f04ae3          	bgtz	a5,ffffffe000201a9c <create_mapping+0x5c>
        }
        // 在叶子页表中设置 PTE
        current_pgtbl[vpn[0]] = (pa >> 12 << 10) | perm;
ffffffe000201b2c:	f9843783          	ld	a5,-104(s0)
ffffffe000201b30:	83b1                	srli	a5,a5,0xc
ffffffe000201b32:	00a79693          	slli	a3,a5,0xa
ffffffe000201b36:	fb843783          	ld	a5,-72(s0)
ffffffe000201b3a:	078e                	slli	a5,a5,0x3
ffffffe000201b3c:	fe043703          	ld	a4,-32(s0)
ffffffe000201b40:	97ba                	add	a5,a5,a4
ffffffe000201b42:	f8843703          	ld	a4,-120(s0)
ffffffe000201b46:	8f55                	or	a4,a4,a3
ffffffe000201b48:	e398                	sd	a4,0(a5)
        // 更新下一页的虚拟地址和物理地址
        va += PGSIZE;
ffffffe000201b4a:	fa043703          	ld	a4,-96(s0)
ffffffe000201b4e:	6785                	lui	a5,0x1
ffffffe000201b50:	97ba                	add	a5,a5,a4
ffffffe000201b52:	faf43023          	sd	a5,-96(s0)
        pa += PGSIZE;
ffffffe000201b56:	f9843703          	ld	a4,-104(s0)
ffffffe000201b5a:	6785                	lui	a5,0x1
ffffffe000201b5c:	97ba                	add	a5,a5,a4
ffffffe000201b5e:	f8f43c23          	sd	a5,-104(s0)
    for (uint64_t offset = 0; offset < sz; offset += PGSIZE) {
ffffffe000201b62:	fe843703          	ld	a4,-24(s0)
ffffffe000201b66:	6785                	lui	a5,0x1
ffffffe000201b68:	97ba                	add	a5,a5,a4
ffffffe000201b6a:	fef43423          	sd	a5,-24(s0)
ffffffe000201b6e:	fe843703          	ld	a4,-24(s0)
ffffffe000201b72:	f9043783          	ld	a5,-112(s0)
ffffffe000201b76:	eef766e3          	bltu	a4,a5,ffffffe000201a62 <create_mapping+0x22>
    }
}
ffffffe000201b7a:	0001                	nop
ffffffe000201b7c:	0001                	nop
ffffffe000201b7e:	70e6                	ld	ra,120(sp)
ffffffe000201b80:	7446                	ld	s0,112(sp)
ffffffe000201b82:	6109                	addi	sp,sp,128
ffffffe000201b84:	8082                	ret

ffffffe000201b86 <start_kernel>:
#include "printk.h"

extern void test();
extern void schedule();

int start_kernel() {
ffffffe000201b86:	1141                	addi	sp,sp,-16
ffffffe000201b88:	e406                	sd	ra,8(sp)
ffffffe000201b8a:	e022                	sd	s0,0(sp)
ffffffe000201b8c:	0800                	addi	s0,sp,16
    printk("2024");
ffffffe000201b8e:	00004517          	auipc	a0,0x4
ffffffe000201b92:	8ba50513          	addi	a0,a0,-1862 # ffffffe000205448 <__func__.0+0x10>
ffffffe000201b96:	48b000ef          	jal	ra,ffffffe000202820 <printk>
    printk(" ZJU Operating System\n");
ffffffe000201b9a:	00004517          	auipc	a0,0x4
ffffffe000201b9e:	8b650513          	addi	a0,a0,-1866 # ffffffe000205450 <__func__.0+0x18>
ffffffe000201ba2:	47f000ef          	jal	ra,ffffffe000202820 <printk>
    schedule();
ffffffe000201ba6:	8ecff0ef          	jal	ra,ffffffe000200c92 <schedule>
    test();
ffffffe000201baa:	010000ef          	jal	ra,ffffffe000201bba <test>
    return 0;
ffffffe000201bae:	4781                	li	a5,0
}
ffffffe000201bb0:	853e                	mv	a0,a5
ffffffe000201bb2:	60a2                	ld	ra,8(sp)
ffffffe000201bb4:	6402                	ld	s0,0(sp)
ffffffe000201bb6:	0141                	addi	sp,sp,16
ffffffe000201bb8:	8082                	ret

ffffffe000201bba <test>:
//     printk("sscratch = 0x%lx\n", sscratch_value);
//     sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
//     __builtin_unreachable();
// }
extern struct task_struct *task[NR_TASKS];
void test() {
ffffffe000201bba:	1101                	addi	sp,sp,-32
ffffffe000201bbc:	ec06                	sd	ra,24(sp)
ffffffe000201bbe:	e822                	sd	s0,16(sp)
ffffffe000201bc0:	1000                	addi	s0,sp,32
    for(int i = 1; i < NR_TASKS; i++) {
ffffffe000201bc2:	4785                	li	a5,1
ffffffe000201bc4:	fef42623          	sw	a5,-20(s0)
ffffffe000201bc8:	a899                	j	ffffffe000201c1e <test+0x64>
        //Log("test\n");

        printk("SET [PID = %d PRIORITY = %d COUNTER = %d]\n", task[i]->pid, task[i]->priority, task[i]->counter);
ffffffe000201bca:	00009717          	auipc	a4,0x9
ffffffe000201bce:	47e70713          	addi	a4,a4,1150 # ffffffe00020b048 <task>
ffffffe000201bd2:	fec42783          	lw	a5,-20(s0)
ffffffe000201bd6:	078e                	slli	a5,a5,0x3
ffffffe000201bd8:	97ba                	add	a5,a5,a4
ffffffe000201bda:	639c                	ld	a5,0(a5)
ffffffe000201bdc:	6f8c                	ld	a1,24(a5)
ffffffe000201bde:	00009717          	auipc	a4,0x9
ffffffe000201be2:	46a70713          	addi	a4,a4,1130 # ffffffe00020b048 <task>
ffffffe000201be6:	fec42783          	lw	a5,-20(s0)
ffffffe000201bea:	078e                	slli	a5,a5,0x3
ffffffe000201bec:	97ba                	add	a5,a5,a4
ffffffe000201bee:	639c                	ld	a5,0(a5)
ffffffe000201bf0:	6b90                	ld	a2,16(a5)
ffffffe000201bf2:	00009717          	auipc	a4,0x9
ffffffe000201bf6:	45670713          	addi	a4,a4,1110 # ffffffe00020b048 <task>
ffffffe000201bfa:	fec42783          	lw	a5,-20(s0)
ffffffe000201bfe:	078e                	slli	a5,a5,0x3
ffffffe000201c00:	97ba                	add	a5,a5,a4
ffffffe000201c02:	639c                	ld	a5,0(a5)
ffffffe000201c04:	679c                	ld	a5,8(a5)
ffffffe000201c06:	86be                	mv	a3,a5
ffffffe000201c08:	00004517          	auipc	a0,0x4
ffffffe000201c0c:	86050513          	addi	a0,a0,-1952 # ffffffe000205468 <__func__.0+0x30>
ffffffe000201c10:	411000ef          	jal	ra,ffffffe000202820 <printk>
    for(int i = 1; i < NR_TASKS; i++) {
ffffffe000201c14:	fec42783          	lw	a5,-20(s0)
ffffffe000201c18:	2785                	addiw	a5,a5,1 # 1001 <PGSIZE+0x1>
ffffffe000201c1a:	fef42623          	sw	a5,-20(s0)
ffffffe000201c1e:	fec42783          	lw	a5,-20(s0)
ffffffe000201c22:	0007871b          	sext.w	a4,a5
ffffffe000201c26:	4785                	li	a5,1
ffffffe000201c28:	fae7d1e3          	bge	a5,a4,ffffffe000201bca <test+0x10>
    }
    printk("\n");
ffffffe000201c2c:	00004517          	auipc	a0,0x4
ffffffe000201c30:	86c50513          	addi	a0,a0,-1940 # ffffffe000205498 <__func__.0+0x60>
ffffffe000201c34:	3ed000ef          	jal	ra,ffffffe000202820 <printk>
    while (1);
ffffffe000201c38:	a001                	j	ffffffe000201c38 <test+0x7e>

ffffffe000201c3a <putc>:
// credit: 45gfg9 <45gfg9@45gfg9.net>

#include "printk.h"
#include "sbi.h"

int putc(int c) {
ffffffe000201c3a:	1101                	addi	sp,sp,-32
ffffffe000201c3c:	ec06                	sd	ra,24(sp)
ffffffe000201c3e:	e822                	sd	s0,16(sp)
ffffffe000201c40:	1000                	addi	s0,sp,32
ffffffe000201c42:	87aa                	mv	a5,a0
ffffffe000201c44:	fef42623          	sw	a5,-20(s0)
    sbi_debug_console_write_byte(c);
ffffffe000201c48:	fec42783          	lw	a5,-20(s0)
ffffffe000201c4c:	0ff7f793          	zext.b	a5,a5
ffffffe000201c50:	853e                	mv	a0,a5
ffffffe000201c52:	bfcff0ef          	jal	ra,ffffffe00020104e <sbi_debug_console_write_byte>
    return (char)c;
ffffffe000201c56:	fec42783          	lw	a5,-20(s0)
ffffffe000201c5a:	0ff7f793          	zext.b	a5,a5
ffffffe000201c5e:	2781                	sext.w	a5,a5
}
ffffffe000201c60:	853e                	mv	a0,a5
ffffffe000201c62:	60e2                	ld	ra,24(sp)
ffffffe000201c64:	6442                	ld	s0,16(sp)
ffffffe000201c66:	6105                	addi	sp,sp,32
ffffffe000201c68:	8082                	ret

ffffffe000201c6a <isspace>:
    bool sign;
    int width;
    int prec;
};

int isspace(int c) {
ffffffe000201c6a:	1101                	addi	sp,sp,-32
ffffffe000201c6c:	ec22                	sd	s0,24(sp)
ffffffe000201c6e:	1000                	addi	s0,sp,32
ffffffe000201c70:	87aa                	mv	a5,a0
ffffffe000201c72:	fef42623          	sw	a5,-20(s0)
    return c == ' ' || (c >= '\t' && c <= '\r');
ffffffe000201c76:	fec42783          	lw	a5,-20(s0)
ffffffe000201c7a:	0007871b          	sext.w	a4,a5
ffffffe000201c7e:	02000793          	li	a5,32
ffffffe000201c82:	02f70063          	beq	a4,a5,ffffffe000201ca2 <isspace+0x38>
ffffffe000201c86:	fec42783          	lw	a5,-20(s0)
ffffffe000201c8a:	0007871b          	sext.w	a4,a5
ffffffe000201c8e:	47a1                	li	a5,8
ffffffe000201c90:	00e7db63          	bge	a5,a4,ffffffe000201ca6 <isspace+0x3c>
ffffffe000201c94:	fec42783          	lw	a5,-20(s0)
ffffffe000201c98:	0007871b          	sext.w	a4,a5
ffffffe000201c9c:	47b5                	li	a5,13
ffffffe000201c9e:	00e7c463          	blt	a5,a4,ffffffe000201ca6 <isspace+0x3c>
ffffffe000201ca2:	4785                	li	a5,1
ffffffe000201ca4:	a011                	j	ffffffe000201ca8 <isspace+0x3e>
ffffffe000201ca6:	4781                	li	a5,0
}
ffffffe000201ca8:	853e                	mv	a0,a5
ffffffe000201caa:	6462                	ld	s0,24(sp)
ffffffe000201cac:	6105                	addi	sp,sp,32
ffffffe000201cae:	8082                	ret

ffffffe000201cb0 <strtol>:

long strtol(const char *restrict nptr, char **restrict endptr, int base) {
ffffffe000201cb0:	715d                	addi	sp,sp,-80
ffffffe000201cb2:	e486                	sd	ra,72(sp)
ffffffe000201cb4:	e0a2                	sd	s0,64(sp)
ffffffe000201cb6:	0880                	addi	s0,sp,80
ffffffe000201cb8:	fca43423          	sd	a0,-56(s0)
ffffffe000201cbc:	fcb43023          	sd	a1,-64(s0)
ffffffe000201cc0:	87b2                	mv	a5,a2
ffffffe000201cc2:	faf42e23          	sw	a5,-68(s0)
    long ret = 0;
ffffffe000201cc6:	fe043423          	sd	zero,-24(s0)
    bool neg = false;
ffffffe000201cca:	fe0403a3          	sb	zero,-25(s0)
    const char *p = nptr;
ffffffe000201cce:	fc843783          	ld	a5,-56(s0)
ffffffe000201cd2:	fcf43c23          	sd	a5,-40(s0)

    while (isspace(*p)) {
ffffffe000201cd6:	a031                	j	ffffffe000201ce2 <strtol+0x32>
        p++;
ffffffe000201cd8:	fd843783          	ld	a5,-40(s0)
ffffffe000201cdc:	0785                	addi	a5,a5,1
ffffffe000201cde:	fcf43c23          	sd	a5,-40(s0)
    while (isspace(*p)) {
ffffffe000201ce2:	fd843783          	ld	a5,-40(s0)
ffffffe000201ce6:	0007c783          	lbu	a5,0(a5)
ffffffe000201cea:	2781                	sext.w	a5,a5
ffffffe000201cec:	853e                	mv	a0,a5
ffffffe000201cee:	f7dff0ef          	jal	ra,ffffffe000201c6a <isspace>
ffffffe000201cf2:	87aa                	mv	a5,a0
ffffffe000201cf4:	f3f5                	bnez	a5,ffffffe000201cd8 <strtol+0x28>
    }

    if (*p == '-') {
ffffffe000201cf6:	fd843783          	ld	a5,-40(s0)
ffffffe000201cfa:	0007c783          	lbu	a5,0(a5)
ffffffe000201cfe:	873e                	mv	a4,a5
ffffffe000201d00:	02d00793          	li	a5,45
ffffffe000201d04:	00f71b63          	bne	a4,a5,ffffffe000201d1a <strtol+0x6a>
        neg = true;
ffffffe000201d08:	4785                	li	a5,1
ffffffe000201d0a:	fef403a3          	sb	a5,-25(s0)
        p++;
ffffffe000201d0e:	fd843783          	ld	a5,-40(s0)
ffffffe000201d12:	0785                	addi	a5,a5,1
ffffffe000201d14:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201d18:	a839                	j	ffffffe000201d36 <strtol+0x86>
    } else if (*p == '+') {
ffffffe000201d1a:	fd843783          	ld	a5,-40(s0)
ffffffe000201d1e:	0007c783          	lbu	a5,0(a5)
ffffffe000201d22:	873e                	mv	a4,a5
ffffffe000201d24:	02b00793          	li	a5,43
ffffffe000201d28:	00f71763          	bne	a4,a5,ffffffe000201d36 <strtol+0x86>
        p++;
ffffffe000201d2c:	fd843783          	ld	a5,-40(s0)
ffffffe000201d30:	0785                	addi	a5,a5,1
ffffffe000201d32:	fcf43c23          	sd	a5,-40(s0)
    }

    if (base == 0) {
ffffffe000201d36:	fbc42783          	lw	a5,-68(s0)
ffffffe000201d3a:	2781                	sext.w	a5,a5
ffffffe000201d3c:	e3ad                	bnez	a5,ffffffe000201d9e <strtol+0xee>
        if (*p == '0') {
ffffffe000201d3e:	fd843783          	ld	a5,-40(s0)
ffffffe000201d42:	0007c783          	lbu	a5,0(a5)
ffffffe000201d46:	873e                	mv	a4,a5
ffffffe000201d48:	03000793          	li	a5,48
ffffffe000201d4c:	04f71663          	bne	a4,a5,ffffffe000201d98 <strtol+0xe8>
            p++;
ffffffe000201d50:	fd843783          	ld	a5,-40(s0)
ffffffe000201d54:	0785                	addi	a5,a5,1
ffffffe000201d56:	fcf43c23          	sd	a5,-40(s0)
            if (*p == 'x' || *p == 'X') {
ffffffe000201d5a:	fd843783          	ld	a5,-40(s0)
ffffffe000201d5e:	0007c783          	lbu	a5,0(a5)
ffffffe000201d62:	873e                	mv	a4,a5
ffffffe000201d64:	07800793          	li	a5,120
ffffffe000201d68:	00f70b63          	beq	a4,a5,ffffffe000201d7e <strtol+0xce>
ffffffe000201d6c:	fd843783          	ld	a5,-40(s0)
ffffffe000201d70:	0007c783          	lbu	a5,0(a5)
ffffffe000201d74:	873e                	mv	a4,a5
ffffffe000201d76:	05800793          	li	a5,88
ffffffe000201d7a:	00f71b63          	bne	a4,a5,ffffffe000201d90 <strtol+0xe0>
                base = 16;
ffffffe000201d7e:	47c1                	li	a5,16
ffffffe000201d80:	faf42e23          	sw	a5,-68(s0)
                p++;
ffffffe000201d84:	fd843783          	ld	a5,-40(s0)
ffffffe000201d88:	0785                	addi	a5,a5,1
ffffffe000201d8a:	fcf43c23          	sd	a5,-40(s0)
ffffffe000201d8e:	a801                	j	ffffffe000201d9e <strtol+0xee>
            } else {
                base = 8;
ffffffe000201d90:	47a1                	li	a5,8
ffffffe000201d92:	faf42e23          	sw	a5,-68(s0)
ffffffe000201d96:	a021                	j	ffffffe000201d9e <strtol+0xee>
            }
        } else {
            base = 10;
ffffffe000201d98:	47a9                	li	a5,10
ffffffe000201d9a:	faf42e23          	sw	a5,-68(s0)
        }
    }

    while (1) {
        int digit;
        if (*p >= '0' && *p <= '9') {
ffffffe000201d9e:	fd843783          	ld	a5,-40(s0)
ffffffe000201da2:	0007c783          	lbu	a5,0(a5)
ffffffe000201da6:	873e                	mv	a4,a5
ffffffe000201da8:	02f00793          	li	a5,47
ffffffe000201dac:	02e7f563          	bgeu	a5,a4,ffffffe000201dd6 <strtol+0x126>
ffffffe000201db0:	fd843783          	ld	a5,-40(s0)
ffffffe000201db4:	0007c783          	lbu	a5,0(a5)
ffffffe000201db8:	873e                	mv	a4,a5
ffffffe000201dba:	03900793          	li	a5,57
ffffffe000201dbe:	00e7ec63          	bltu	a5,a4,ffffffe000201dd6 <strtol+0x126>
            digit = *p - '0';
ffffffe000201dc2:	fd843783          	ld	a5,-40(s0)
ffffffe000201dc6:	0007c783          	lbu	a5,0(a5)
ffffffe000201dca:	2781                	sext.w	a5,a5
ffffffe000201dcc:	fd07879b          	addiw	a5,a5,-48
ffffffe000201dd0:	fcf42a23          	sw	a5,-44(s0)
ffffffe000201dd4:	a885                	j	ffffffe000201e44 <strtol+0x194>
        } else if (*p >= 'a' && *p <= 'z') {
ffffffe000201dd6:	fd843783          	ld	a5,-40(s0)
ffffffe000201dda:	0007c783          	lbu	a5,0(a5)
ffffffe000201dde:	873e                	mv	a4,a5
ffffffe000201de0:	06000793          	li	a5,96
ffffffe000201de4:	02e7f563          	bgeu	a5,a4,ffffffe000201e0e <strtol+0x15e>
ffffffe000201de8:	fd843783          	ld	a5,-40(s0)
ffffffe000201dec:	0007c783          	lbu	a5,0(a5)
ffffffe000201df0:	873e                	mv	a4,a5
ffffffe000201df2:	07a00793          	li	a5,122
ffffffe000201df6:	00e7ec63          	bltu	a5,a4,ffffffe000201e0e <strtol+0x15e>
            digit = *p - ('a' - 10);
ffffffe000201dfa:	fd843783          	ld	a5,-40(s0)
ffffffe000201dfe:	0007c783          	lbu	a5,0(a5)
ffffffe000201e02:	2781                	sext.w	a5,a5
ffffffe000201e04:	fa97879b          	addiw	a5,a5,-87
ffffffe000201e08:	fcf42a23          	sw	a5,-44(s0)
ffffffe000201e0c:	a825                	j	ffffffe000201e44 <strtol+0x194>
        } else if (*p >= 'A' && *p <= 'Z') {
ffffffe000201e0e:	fd843783          	ld	a5,-40(s0)
ffffffe000201e12:	0007c783          	lbu	a5,0(a5)
ffffffe000201e16:	873e                	mv	a4,a5
ffffffe000201e18:	04000793          	li	a5,64
ffffffe000201e1c:	04e7ff63          	bgeu	a5,a4,ffffffe000201e7a <strtol+0x1ca>
ffffffe000201e20:	fd843783          	ld	a5,-40(s0)
ffffffe000201e24:	0007c783          	lbu	a5,0(a5)
ffffffe000201e28:	873e                	mv	a4,a5
ffffffe000201e2a:	05a00793          	li	a5,90
ffffffe000201e2e:	04e7e663          	bltu	a5,a4,ffffffe000201e7a <strtol+0x1ca>
            digit = *p - ('A' - 10);
ffffffe000201e32:	fd843783          	ld	a5,-40(s0)
ffffffe000201e36:	0007c783          	lbu	a5,0(a5)
ffffffe000201e3a:	2781                	sext.w	a5,a5
ffffffe000201e3c:	fc97879b          	addiw	a5,a5,-55
ffffffe000201e40:	fcf42a23          	sw	a5,-44(s0)
        } else {
            break;
        }

        if (digit >= base) {
ffffffe000201e44:	fd442783          	lw	a5,-44(s0)
ffffffe000201e48:	873e                	mv	a4,a5
ffffffe000201e4a:	fbc42783          	lw	a5,-68(s0)
ffffffe000201e4e:	2701                	sext.w	a4,a4
ffffffe000201e50:	2781                	sext.w	a5,a5
ffffffe000201e52:	02f75363          	bge	a4,a5,ffffffe000201e78 <strtol+0x1c8>
            break;
        }

        ret = ret * base + digit;
ffffffe000201e56:	fbc42703          	lw	a4,-68(s0)
ffffffe000201e5a:	fe843783          	ld	a5,-24(s0)
ffffffe000201e5e:	02f70733          	mul	a4,a4,a5
ffffffe000201e62:	fd442783          	lw	a5,-44(s0)
ffffffe000201e66:	97ba                	add	a5,a5,a4
ffffffe000201e68:	fef43423          	sd	a5,-24(s0)
        p++;
ffffffe000201e6c:	fd843783          	ld	a5,-40(s0)
ffffffe000201e70:	0785                	addi	a5,a5,1
ffffffe000201e72:	fcf43c23          	sd	a5,-40(s0)
    while (1) {
ffffffe000201e76:	b725                	j	ffffffe000201d9e <strtol+0xee>
            break;
ffffffe000201e78:	0001                	nop
    }

    if (endptr) {
ffffffe000201e7a:	fc043783          	ld	a5,-64(s0)
ffffffe000201e7e:	c791                	beqz	a5,ffffffe000201e8a <strtol+0x1da>
        *endptr = (char *)p;
ffffffe000201e80:	fc043783          	ld	a5,-64(s0)
ffffffe000201e84:	fd843703          	ld	a4,-40(s0)
ffffffe000201e88:	e398                	sd	a4,0(a5)
    }

    return neg ? -ret : ret;
ffffffe000201e8a:	fe744783          	lbu	a5,-25(s0)
ffffffe000201e8e:	0ff7f793          	zext.b	a5,a5
ffffffe000201e92:	c791                	beqz	a5,ffffffe000201e9e <strtol+0x1ee>
ffffffe000201e94:	fe843783          	ld	a5,-24(s0)
ffffffe000201e98:	40f007b3          	neg	a5,a5
ffffffe000201e9c:	a019                	j	ffffffe000201ea2 <strtol+0x1f2>
ffffffe000201e9e:	fe843783          	ld	a5,-24(s0)
}
ffffffe000201ea2:	853e                	mv	a0,a5
ffffffe000201ea4:	60a6                	ld	ra,72(sp)
ffffffe000201ea6:	6406                	ld	s0,64(sp)
ffffffe000201ea8:	6161                	addi	sp,sp,80
ffffffe000201eaa:	8082                	ret

ffffffe000201eac <puts_wo_nl>:

// puts without newline
static int puts_wo_nl(int (*putch)(int), const char *s) {
ffffffe000201eac:	7179                	addi	sp,sp,-48
ffffffe000201eae:	f406                	sd	ra,40(sp)
ffffffe000201eb0:	f022                	sd	s0,32(sp)
ffffffe000201eb2:	1800                	addi	s0,sp,48
ffffffe000201eb4:	fca43c23          	sd	a0,-40(s0)
ffffffe000201eb8:	fcb43823          	sd	a1,-48(s0)
    if (!s) {
ffffffe000201ebc:	fd043783          	ld	a5,-48(s0)
ffffffe000201ec0:	e799                	bnez	a5,ffffffe000201ece <puts_wo_nl+0x22>
        s = "(null)";
ffffffe000201ec2:	00003797          	auipc	a5,0x3
ffffffe000201ec6:	5de78793          	addi	a5,a5,1502 # ffffffe0002054a0 <__func__.0+0x68>
ffffffe000201eca:	fcf43823          	sd	a5,-48(s0)
    }
    const char *p = s;
ffffffe000201ece:	fd043783          	ld	a5,-48(s0)
ffffffe000201ed2:	fef43423          	sd	a5,-24(s0)
    while (*p) {
ffffffe000201ed6:	a839                	j	ffffffe000201ef4 <puts_wo_nl+0x48>
        putch(*p++);
ffffffe000201ed8:	fe843783          	ld	a5,-24(s0)
ffffffe000201edc:	00178713          	addi	a4,a5,1
ffffffe000201ee0:	fee43423          	sd	a4,-24(s0)
ffffffe000201ee4:	0007c783          	lbu	a5,0(a5)
ffffffe000201ee8:	0007871b          	sext.w	a4,a5
ffffffe000201eec:	fd843783          	ld	a5,-40(s0)
ffffffe000201ef0:	853a                	mv	a0,a4
ffffffe000201ef2:	9782                	jalr	a5
    while (*p) {
ffffffe000201ef4:	fe843783          	ld	a5,-24(s0)
ffffffe000201ef8:	0007c783          	lbu	a5,0(a5)
ffffffe000201efc:	fff1                	bnez	a5,ffffffe000201ed8 <puts_wo_nl+0x2c>
    }
    return p - s;
ffffffe000201efe:	fe843703          	ld	a4,-24(s0)
ffffffe000201f02:	fd043783          	ld	a5,-48(s0)
ffffffe000201f06:	40f707b3          	sub	a5,a4,a5
ffffffe000201f0a:	2781                	sext.w	a5,a5
}
ffffffe000201f0c:	853e                	mv	a0,a5
ffffffe000201f0e:	70a2                	ld	ra,40(sp)
ffffffe000201f10:	7402                	ld	s0,32(sp)
ffffffe000201f12:	6145                	addi	sp,sp,48
ffffffe000201f14:	8082                	ret

ffffffe000201f16 <print_dec_int>:

static int print_dec_int(int (*putch)(int), unsigned long num, bool is_signed, struct fmt_flags *flags) {
ffffffe000201f16:	7159                	addi	sp,sp,-112
ffffffe000201f18:	f486                	sd	ra,104(sp)
ffffffe000201f1a:	f0a2                	sd	s0,96(sp)
ffffffe000201f1c:	1880                	addi	s0,sp,112
ffffffe000201f1e:	faa43423          	sd	a0,-88(s0)
ffffffe000201f22:	fab43023          	sd	a1,-96(s0)
ffffffe000201f26:	87b2                	mv	a5,a2
ffffffe000201f28:	f8d43823          	sd	a3,-112(s0)
ffffffe000201f2c:	f8f40fa3          	sb	a5,-97(s0)
    if (is_signed && num == 0x8000000000000000UL) {
ffffffe000201f30:	f9f44783          	lbu	a5,-97(s0)
ffffffe000201f34:	0ff7f793          	zext.b	a5,a5
ffffffe000201f38:	c38d                	beqz	a5,ffffffe000201f5a <print_dec_int+0x44>
ffffffe000201f3a:	fa043703          	ld	a4,-96(s0)
ffffffe000201f3e:	57fd                	li	a5,-1
ffffffe000201f40:	17fe                	slli	a5,a5,0x3f
ffffffe000201f42:	00f71c63          	bne	a4,a5,ffffffe000201f5a <print_dec_int+0x44>
        // special case for 0x8000000000000000
        return puts_wo_nl(putch, "-9223372036854775808");
ffffffe000201f46:	00003597          	auipc	a1,0x3
ffffffe000201f4a:	56258593          	addi	a1,a1,1378 # ffffffe0002054a8 <__func__.0+0x70>
ffffffe000201f4e:	fa843503          	ld	a0,-88(s0)
ffffffe000201f52:	f5bff0ef          	jal	ra,ffffffe000201eac <puts_wo_nl>
ffffffe000201f56:	87aa                	mv	a5,a0
ffffffe000201f58:	a415                	j	ffffffe00020217c <print_dec_int+0x266>
    }

    if (flags->prec == 0 && num == 0) {
ffffffe000201f5a:	f9043783          	ld	a5,-112(s0)
ffffffe000201f5e:	47dc                	lw	a5,12(a5)
ffffffe000201f60:	e791                	bnez	a5,ffffffe000201f6c <print_dec_int+0x56>
ffffffe000201f62:	fa043783          	ld	a5,-96(s0)
ffffffe000201f66:	e399                	bnez	a5,ffffffe000201f6c <print_dec_int+0x56>
        return 0;
ffffffe000201f68:	4781                	li	a5,0
ffffffe000201f6a:	ac09                	j	ffffffe00020217c <print_dec_int+0x266>
    }

    bool neg = false;
ffffffe000201f6c:	fe0407a3          	sb	zero,-17(s0)

    if (is_signed && (long)num < 0) {
ffffffe000201f70:	f9f44783          	lbu	a5,-97(s0)
ffffffe000201f74:	0ff7f793          	zext.b	a5,a5
ffffffe000201f78:	cf91                	beqz	a5,ffffffe000201f94 <print_dec_int+0x7e>
ffffffe000201f7a:	fa043783          	ld	a5,-96(s0)
ffffffe000201f7e:	0007db63          	bgez	a5,ffffffe000201f94 <print_dec_int+0x7e>
        neg = true;
ffffffe000201f82:	4785                	li	a5,1
ffffffe000201f84:	fef407a3          	sb	a5,-17(s0)
        num = -num;
ffffffe000201f88:	fa043783          	ld	a5,-96(s0)
ffffffe000201f8c:	40f007b3          	neg	a5,a5
ffffffe000201f90:	faf43023          	sd	a5,-96(s0)
    }

    char buf[20];
    int decdigits = 0;
ffffffe000201f94:	fe042423          	sw	zero,-24(s0)

    bool has_sign_char = is_signed && (neg || flags->sign || flags->spaceflag);
ffffffe000201f98:	f9f44783          	lbu	a5,-97(s0)
ffffffe000201f9c:	0ff7f793          	zext.b	a5,a5
ffffffe000201fa0:	c395                	beqz	a5,ffffffe000201fc4 <print_dec_int+0xae>
ffffffe000201fa2:	fef44783          	lbu	a5,-17(s0)
ffffffe000201fa6:	0ff7f793          	zext.b	a5,a5
ffffffe000201faa:	eb99                	bnez	a5,ffffffe000201fc0 <print_dec_int+0xaa>
ffffffe000201fac:	f9043783          	ld	a5,-112(s0)
ffffffe000201fb0:	0057c783          	lbu	a5,5(a5)
ffffffe000201fb4:	e791                	bnez	a5,ffffffe000201fc0 <print_dec_int+0xaa>
ffffffe000201fb6:	f9043783          	ld	a5,-112(s0)
ffffffe000201fba:	0047c783          	lbu	a5,4(a5)
ffffffe000201fbe:	c399                	beqz	a5,ffffffe000201fc4 <print_dec_int+0xae>
ffffffe000201fc0:	4785                	li	a5,1
ffffffe000201fc2:	a011                	j	ffffffe000201fc6 <print_dec_int+0xb0>
ffffffe000201fc4:	4781                	li	a5,0
ffffffe000201fc6:	fcf40ba3          	sb	a5,-41(s0)
ffffffe000201fca:	fd744783          	lbu	a5,-41(s0)
ffffffe000201fce:	8b85                	andi	a5,a5,1
ffffffe000201fd0:	fcf40ba3          	sb	a5,-41(s0)

    do {
        buf[decdigits++] = num % 10 + '0';
ffffffe000201fd4:	fa043703          	ld	a4,-96(s0)
ffffffe000201fd8:	47a9                	li	a5,10
ffffffe000201fda:	02f777b3          	remu	a5,a4,a5
ffffffe000201fde:	0ff7f713          	zext.b	a4,a5
ffffffe000201fe2:	fe842783          	lw	a5,-24(s0)
ffffffe000201fe6:	0017869b          	addiw	a3,a5,1
ffffffe000201fea:	fed42423          	sw	a3,-24(s0)
ffffffe000201fee:	0307071b          	addiw	a4,a4,48
ffffffe000201ff2:	0ff77713          	zext.b	a4,a4
ffffffe000201ff6:	17c1                	addi	a5,a5,-16
ffffffe000201ff8:	97a2                	add	a5,a5,s0
ffffffe000201ffa:	fce78423          	sb	a4,-56(a5)
        num /= 10;
ffffffe000201ffe:	fa043703          	ld	a4,-96(s0)
ffffffe000202002:	47a9                	li	a5,10
ffffffe000202004:	02f757b3          	divu	a5,a4,a5
ffffffe000202008:	faf43023          	sd	a5,-96(s0)
    } while (num);
ffffffe00020200c:	fa043783          	ld	a5,-96(s0)
ffffffe000202010:	f3f1                	bnez	a5,ffffffe000201fd4 <print_dec_int+0xbe>

    if (flags->prec == -1 && flags->zeroflag) {
ffffffe000202012:	f9043783          	ld	a5,-112(s0)
ffffffe000202016:	47dc                	lw	a5,12(a5)
ffffffe000202018:	873e                	mv	a4,a5
ffffffe00020201a:	57fd                	li	a5,-1
ffffffe00020201c:	00f71d63          	bne	a4,a5,ffffffe000202036 <print_dec_int+0x120>
ffffffe000202020:	f9043783          	ld	a5,-112(s0)
ffffffe000202024:	0037c783          	lbu	a5,3(a5)
ffffffe000202028:	c799                	beqz	a5,ffffffe000202036 <print_dec_int+0x120>
        flags->prec = flags->width;
ffffffe00020202a:	f9043783          	ld	a5,-112(s0)
ffffffe00020202e:	4798                	lw	a4,8(a5)
ffffffe000202030:	f9043783          	ld	a5,-112(s0)
ffffffe000202034:	c7d8                	sw	a4,12(a5)
    }

    int written = 0;
ffffffe000202036:	fe042223          	sw	zero,-28(s0)

    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe00020203a:	f9043783          	ld	a5,-112(s0)
ffffffe00020203e:	4798                	lw	a4,8(a5)
ffffffe000202040:	fe842783          	lw	a5,-24(s0)
ffffffe000202044:	fcf42823          	sw	a5,-48(s0)
ffffffe000202048:	f9043783          	ld	a5,-112(s0)
ffffffe00020204c:	47dc                	lw	a5,12(a5)
ffffffe00020204e:	fcf42623          	sw	a5,-52(s0)
ffffffe000202052:	fd042783          	lw	a5,-48(s0)
ffffffe000202056:	85be                	mv	a1,a5
ffffffe000202058:	fcc42783          	lw	a5,-52(s0)
ffffffe00020205c:	863e                	mv	a2,a5
ffffffe00020205e:	0006069b          	sext.w	a3,a2
ffffffe000202062:	0005879b          	sext.w	a5,a1
ffffffe000202066:	00f6d363          	bge	a3,a5,ffffffe00020206c <print_dec_int+0x156>
ffffffe00020206a:	862e                	mv	a2,a1
ffffffe00020206c:	0006079b          	sext.w	a5,a2
ffffffe000202070:	40f707bb          	subw	a5,a4,a5
ffffffe000202074:	0007871b          	sext.w	a4,a5
ffffffe000202078:	fd744783          	lbu	a5,-41(s0)
ffffffe00020207c:	2781                	sext.w	a5,a5
ffffffe00020207e:	40f707bb          	subw	a5,a4,a5
ffffffe000202082:	fef42023          	sw	a5,-32(s0)
ffffffe000202086:	a005                	j	ffffffe0002020a6 <print_dec_int+0x190>
        putch(' ');
ffffffe000202088:	fa843783          	ld	a5,-88(s0)
ffffffe00020208c:	02000513          	li	a0,32
ffffffe000202090:	9782                	jalr	a5
        ++written;
ffffffe000202092:	fe442783          	lw	a5,-28(s0)
ffffffe000202096:	2785                	addiw	a5,a5,1
ffffffe000202098:	fef42223          	sw	a5,-28(s0)
    for (int i = flags->width - __MAX(decdigits, flags->prec) - has_sign_char; i > 0; i--) {
ffffffe00020209c:	fe042783          	lw	a5,-32(s0)
ffffffe0002020a0:	37fd                	addiw	a5,a5,-1
ffffffe0002020a2:	fef42023          	sw	a5,-32(s0)
ffffffe0002020a6:	fe042783          	lw	a5,-32(s0)
ffffffe0002020aa:	2781                	sext.w	a5,a5
ffffffe0002020ac:	fcf04ee3          	bgtz	a5,ffffffe000202088 <print_dec_int+0x172>
    }

    if (has_sign_char) {
ffffffe0002020b0:	fd744783          	lbu	a5,-41(s0)
ffffffe0002020b4:	0ff7f793          	zext.b	a5,a5
ffffffe0002020b8:	cf85                	beqz	a5,ffffffe0002020f0 <print_dec_int+0x1da>
        putch(neg ? '-' : flags->sign ? '+' : ' ');
ffffffe0002020ba:	fef44783          	lbu	a5,-17(s0)
ffffffe0002020be:	0ff7f793          	zext.b	a5,a5
ffffffe0002020c2:	c781                	beqz	a5,ffffffe0002020ca <print_dec_int+0x1b4>
ffffffe0002020c4:	02d00793          	li	a5,45
ffffffe0002020c8:	a819                	j	ffffffe0002020de <print_dec_int+0x1c8>
ffffffe0002020ca:	f9043783          	ld	a5,-112(s0)
ffffffe0002020ce:	0057c783          	lbu	a5,5(a5)
ffffffe0002020d2:	c781                	beqz	a5,ffffffe0002020da <print_dec_int+0x1c4>
ffffffe0002020d4:	02b00793          	li	a5,43
ffffffe0002020d8:	a019                	j	ffffffe0002020de <print_dec_int+0x1c8>
ffffffe0002020da:	02000793          	li	a5,32
ffffffe0002020de:	fa843703          	ld	a4,-88(s0)
ffffffe0002020e2:	853e                	mv	a0,a5
ffffffe0002020e4:	9702                	jalr	a4
        ++written;
ffffffe0002020e6:	fe442783          	lw	a5,-28(s0)
ffffffe0002020ea:	2785                	addiw	a5,a5,1
ffffffe0002020ec:	fef42223          	sw	a5,-28(s0)
    }

    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe0002020f0:	fe842783          	lw	a5,-24(s0)
ffffffe0002020f4:	fcf42e23          	sw	a5,-36(s0)
ffffffe0002020f8:	a005                	j	ffffffe000202118 <print_dec_int+0x202>
        putch('0');
ffffffe0002020fa:	fa843783          	ld	a5,-88(s0)
ffffffe0002020fe:	03000513          	li	a0,48
ffffffe000202102:	9782                	jalr	a5
        ++written;
ffffffe000202104:	fe442783          	lw	a5,-28(s0)
ffffffe000202108:	2785                	addiw	a5,a5,1
ffffffe00020210a:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits; i < flags->prec - has_sign_char; i++) {
ffffffe00020210e:	fdc42783          	lw	a5,-36(s0)
ffffffe000202112:	2785                	addiw	a5,a5,1
ffffffe000202114:	fcf42e23          	sw	a5,-36(s0)
ffffffe000202118:	f9043783          	ld	a5,-112(s0)
ffffffe00020211c:	47d8                	lw	a4,12(a5)
ffffffe00020211e:	fd744783          	lbu	a5,-41(s0)
ffffffe000202122:	2781                	sext.w	a5,a5
ffffffe000202124:	40f707bb          	subw	a5,a4,a5
ffffffe000202128:	0007871b          	sext.w	a4,a5
ffffffe00020212c:	fdc42783          	lw	a5,-36(s0)
ffffffe000202130:	2781                	sext.w	a5,a5
ffffffe000202132:	fce7c4e3          	blt	a5,a4,ffffffe0002020fa <print_dec_int+0x1e4>
    }

    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000202136:	fe842783          	lw	a5,-24(s0)
ffffffe00020213a:	37fd                	addiw	a5,a5,-1
ffffffe00020213c:	fcf42c23          	sw	a5,-40(s0)
ffffffe000202140:	a03d                	j	ffffffe00020216e <print_dec_int+0x258>
        putch(buf[i]);
ffffffe000202142:	fd842783          	lw	a5,-40(s0)
ffffffe000202146:	17c1                	addi	a5,a5,-16
ffffffe000202148:	97a2                	add	a5,a5,s0
ffffffe00020214a:	fc87c783          	lbu	a5,-56(a5)
ffffffe00020214e:	0007871b          	sext.w	a4,a5
ffffffe000202152:	fa843783          	ld	a5,-88(s0)
ffffffe000202156:	853a                	mv	a0,a4
ffffffe000202158:	9782                	jalr	a5
        ++written;
ffffffe00020215a:	fe442783          	lw	a5,-28(s0)
ffffffe00020215e:	2785                	addiw	a5,a5,1
ffffffe000202160:	fef42223          	sw	a5,-28(s0)
    for (int i = decdigits - 1; i >= 0; i--) {
ffffffe000202164:	fd842783          	lw	a5,-40(s0)
ffffffe000202168:	37fd                	addiw	a5,a5,-1
ffffffe00020216a:	fcf42c23          	sw	a5,-40(s0)
ffffffe00020216e:	fd842783          	lw	a5,-40(s0)
ffffffe000202172:	2781                	sext.w	a5,a5
ffffffe000202174:	fc07d7e3          	bgez	a5,ffffffe000202142 <print_dec_int+0x22c>
    }

    return written;
ffffffe000202178:	fe442783          	lw	a5,-28(s0)
}
ffffffe00020217c:	853e                	mv	a0,a5
ffffffe00020217e:	70a6                	ld	ra,104(sp)
ffffffe000202180:	7406                	ld	s0,96(sp)
ffffffe000202182:	6165                	addi	sp,sp,112
ffffffe000202184:	8082                	ret

ffffffe000202186 <vprintfmt>:

int vprintfmt(int (*putch)(int), const char *fmt, va_list vl) {
ffffffe000202186:	7131                	addi	sp,sp,-192
ffffffe000202188:	fd06                	sd	ra,184(sp)
ffffffe00020218a:	f922                	sd	s0,176(sp)
ffffffe00020218c:	0180                	addi	s0,sp,192
ffffffe00020218e:	f4a43c23          	sd	a0,-168(s0)
ffffffe000202192:	f4b43823          	sd	a1,-176(s0)
ffffffe000202196:	f4c43423          	sd	a2,-184(s0)
    static const char lowerxdigits[] = "0123456789abcdef";
    static const char upperxdigits[] = "0123456789ABCDEF";

    struct fmt_flags flags = {};
ffffffe00020219a:	f8043023          	sd	zero,-128(s0)
ffffffe00020219e:	f8043423          	sd	zero,-120(s0)

    int written = 0;
ffffffe0002021a2:	fe042623          	sw	zero,-20(s0)

    for (; *fmt; fmt++) {
ffffffe0002021a6:	a585                	j	ffffffe000202806 <vprintfmt+0x680>
        if (flags.in_format) {
ffffffe0002021a8:	f8044783          	lbu	a5,-128(s0)
ffffffe0002021ac:	60078563          	beqz	a5,ffffffe0002027b6 <vprintfmt+0x630>
            if (*fmt == '#') {
ffffffe0002021b0:	f5043783          	ld	a5,-176(s0)
ffffffe0002021b4:	0007c783          	lbu	a5,0(a5)
ffffffe0002021b8:	873e                	mv	a4,a5
ffffffe0002021ba:	02300793          	li	a5,35
ffffffe0002021be:	00f71663          	bne	a4,a5,ffffffe0002021ca <vprintfmt+0x44>
                flags.sharpflag = true;
ffffffe0002021c2:	4785                	li	a5,1
ffffffe0002021c4:	f8f40123          	sb	a5,-126(s0)
ffffffe0002021c8:	ad15                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else if (*fmt == '0') {
ffffffe0002021ca:	f5043783          	ld	a5,-176(s0)
ffffffe0002021ce:	0007c783          	lbu	a5,0(a5)
ffffffe0002021d2:	873e                	mv	a4,a5
ffffffe0002021d4:	03000793          	li	a5,48
ffffffe0002021d8:	00f71663          	bne	a4,a5,ffffffe0002021e4 <vprintfmt+0x5e>
                flags.zeroflag = true;
ffffffe0002021dc:	4785                	li	a5,1
ffffffe0002021de:	f8f401a3          	sb	a5,-125(s0)
ffffffe0002021e2:	ad29                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else if (*fmt == 'l' || *fmt == 'z' || *fmt == 't' || *fmt == 'j') {
ffffffe0002021e4:	f5043783          	ld	a5,-176(s0)
ffffffe0002021e8:	0007c783          	lbu	a5,0(a5)
ffffffe0002021ec:	873e                	mv	a4,a5
ffffffe0002021ee:	06c00793          	li	a5,108
ffffffe0002021f2:	02f70d63          	beq	a4,a5,ffffffe00020222c <vprintfmt+0xa6>
ffffffe0002021f6:	f5043783          	ld	a5,-176(s0)
ffffffe0002021fa:	0007c783          	lbu	a5,0(a5)
ffffffe0002021fe:	873e                	mv	a4,a5
ffffffe000202200:	07a00793          	li	a5,122
ffffffe000202204:	02f70463          	beq	a4,a5,ffffffe00020222c <vprintfmt+0xa6>
ffffffe000202208:	f5043783          	ld	a5,-176(s0)
ffffffe00020220c:	0007c783          	lbu	a5,0(a5)
ffffffe000202210:	873e                	mv	a4,a5
ffffffe000202212:	07400793          	li	a5,116
ffffffe000202216:	00f70b63          	beq	a4,a5,ffffffe00020222c <vprintfmt+0xa6>
ffffffe00020221a:	f5043783          	ld	a5,-176(s0)
ffffffe00020221e:	0007c783          	lbu	a5,0(a5)
ffffffe000202222:	873e                	mv	a4,a5
ffffffe000202224:	06a00793          	li	a5,106
ffffffe000202228:	00f71663          	bne	a4,a5,ffffffe000202234 <vprintfmt+0xae>
                // l: long, z: size_t, t: ptrdiff_t, j: intmax_t
                flags.longflag = true;
ffffffe00020222c:	4785                	li	a5,1
ffffffe00020222e:	f8f400a3          	sb	a5,-127(s0)
ffffffe000202232:	a3e9                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else if (*fmt == '+') {
ffffffe000202234:	f5043783          	ld	a5,-176(s0)
ffffffe000202238:	0007c783          	lbu	a5,0(a5)
ffffffe00020223c:	873e                	mv	a4,a5
ffffffe00020223e:	02b00793          	li	a5,43
ffffffe000202242:	00f71663          	bne	a4,a5,ffffffe00020224e <vprintfmt+0xc8>
                flags.sign = true;
ffffffe000202246:	4785                	li	a5,1
ffffffe000202248:	f8f402a3          	sb	a5,-123(s0)
ffffffe00020224c:	ab45                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else if (*fmt == ' ') {
ffffffe00020224e:	f5043783          	ld	a5,-176(s0)
ffffffe000202252:	0007c783          	lbu	a5,0(a5)
ffffffe000202256:	873e                	mv	a4,a5
ffffffe000202258:	02000793          	li	a5,32
ffffffe00020225c:	00f71663          	bne	a4,a5,ffffffe000202268 <vprintfmt+0xe2>
                flags.spaceflag = true;
ffffffe000202260:	4785                	li	a5,1
ffffffe000202262:	f8f40223          	sb	a5,-124(s0)
ffffffe000202266:	ab59                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else if (*fmt == '*') {
ffffffe000202268:	f5043783          	ld	a5,-176(s0)
ffffffe00020226c:	0007c783          	lbu	a5,0(a5)
ffffffe000202270:	873e                	mv	a4,a5
ffffffe000202272:	02a00793          	li	a5,42
ffffffe000202276:	00f71c63          	bne	a4,a5,ffffffe00020228e <vprintfmt+0x108>
                flags.width = va_arg(vl, int);
ffffffe00020227a:	f4843783          	ld	a5,-184(s0)
ffffffe00020227e:	00878713          	addi	a4,a5,8
ffffffe000202282:	f4e43423          	sd	a4,-184(s0)
ffffffe000202286:	439c                	lw	a5,0(a5)
ffffffe000202288:	f8f42423          	sw	a5,-120(s0)
ffffffe00020228c:	ab85                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else if (*fmt >= '1' && *fmt <= '9') {
ffffffe00020228e:	f5043783          	ld	a5,-176(s0)
ffffffe000202292:	0007c783          	lbu	a5,0(a5)
ffffffe000202296:	873e                	mv	a4,a5
ffffffe000202298:	03000793          	li	a5,48
ffffffe00020229c:	02e7fe63          	bgeu	a5,a4,ffffffe0002022d8 <vprintfmt+0x152>
ffffffe0002022a0:	f5043783          	ld	a5,-176(s0)
ffffffe0002022a4:	0007c783          	lbu	a5,0(a5)
ffffffe0002022a8:	873e                	mv	a4,a5
ffffffe0002022aa:	03900793          	li	a5,57
ffffffe0002022ae:	02e7e563          	bltu	a5,a4,ffffffe0002022d8 <vprintfmt+0x152>
                flags.width = strtol(fmt, (char **)&fmt, 10);
ffffffe0002022b2:	f5043783          	ld	a5,-176(s0)
ffffffe0002022b6:	f5040713          	addi	a4,s0,-176
ffffffe0002022ba:	4629                	li	a2,10
ffffffe0002022bc:	85ba                	mv	a1,a4
ffffffe0002022be:	853e                	mv	a0,a5
ffffffe0002022c0:	9f1ff0ef          	jal	ra,ffffffe000201cb0 <strtol>
ffffffe0002022c4:	87aa                	mv	a5,a0
ffffffe0002022c6:	2781                	sext.w	a5,a5
ffffffe0002022c8:	f8f42423          	sw	a5,-120(s0)
                fmt--;
ffffffe0002022cc:	f5043783          	ld	a5,-176(s0)
ffffffe0002022d0:	17fd                	addi	a5,a5,-1
ffffffe0002022d2:	f4f43823          	sd	a5,-176(s0)
ffffffe0002022d6:	a31d                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else if (*fmt == '.') {
ffffffe0002022d8:	f5043783          	ld	a5,-176(s0)
ffffffe0002022dc:	0007c783          	lbu	a5,0(a5)
ffffffe0002022e0:	873e                	mv	a4,a5
ffffffe0002022e2:	02e00793          	li	a5,46
ffffffe0002022e6:	04f71d63          	bne	a4,a5,ffffffe000202340 <vprintfmt+0x1ba>
                fmt++;
ffffffe0002022ea:	f5043783          	ld	a5,-176(s0)
ffffffe0002022ee:	0785                	addi	a5,a5,1
ffffffe0002022f0:	f4f43823          	sd	a5,-176(s0)
                if (*fmt == '*') {
ffffffe0002022f4:	f5043783          	ld	a5,-176(s0)
ffffffe0002022f8:	0007c783          	lbu	a5,0(a5)
ffffffe0002022fc:	873e                	mv	a4,a5
ffffffe0002022fe:	02a00793          	li	a5,42
ffffffe000202302:	00f71c63          	bne	a4,a5,ffffffe00020231a <vprintfmt+0x194>
                    flags.prec = va_arg(vl, int);
ffffffe000202306:	f4843783          	ld	a5,-184(s0)
ffffffe00020230a:	00878713          	addi	a4,a5,8
ffffffe00020230e:	f4e43423          	sd	a4,-184(s0)
ffffffe000202312:	439c                	lw	a5,0(a5)
ffffffe000202314:	f8f42623          	sw	a5,-116(s0)
ffffffe000202318:	a1d5                	j	ffffffe0002027fc <vprintfmt+0x676>
                } else {
                    flags.prec = strtol(fmt, (char **)&fmt, 10);
ffffffe00020231a:	f5043783          	ld	a5,-176(s0)
ffffffe00020231e:	f5040713          	addi	a4,s0,-176
ffffffe000202322:	4629                	li	a2,10
ffffffe000202324:	85ba                	mv	a1,a4
ffffffe000202326:	853e                	mv	a0,a5
ffffffe000202328:	989ff0ef          	jal	ra,ffffffe000201cb0 <strtol>
ffffffe00020232c:	87aa                	mv	a5,a0
ffffffe00020232e:	2781                	sext.w	a5,a5
ffffffe000202330:	f8f42623          	sw	a5,-116(s0)
                    fmt--;
ffffffe000202334:	f5043783          	ld	a5,-176(s0)
ffffffe000202338:	17fd                	addi	a5,a5,-1
ffffffe00020233a:	f4f43823          	sd	a5,-176(s0)
ffffffe00020233e:	a97d                	j	ffffffe0002027fc <vprintfmt+0x676>
                }
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe000202340:	f5043783          	ld	a5,-176(s0)
ffffffe000202344:	0007c783          	lbu	a5,0(a5)
ffffffe000202348:	873e                	mv	a4,a5
ffffffe00020234a:	07800793          	li	a5,120
ffffffe00020234e:	02f70463          	beq	a4,a5,ffffffe000202376 <vprintfmt+0x1f0>
ffffffe000202352:	f5043783          	ld	a5,-176(s0)
ffffffe000202356:	0007c783          	lbu	a5,0(a5)
ffffffe00020235a:	873e                	mv	a4,a5
ffffffe00020235c:	05800793          	li	a5,88
ffffffe000202360:	00f70b63          	beq	a4,a5,ffffffe000202376 <vprintfmt+0x1f0>
ffffffe000202364:	f5043783          	ld	a5,-176(s0)
ffffffe000202368:	0007c783          	lbu	a5,0(a5)
ffffffe00020236c:	873e                	mv	a4,a5
ffffffe00020236e:	07000793          	li	a5,112
ffffffe000202372:	26f71d63          	bne	a4,a5,ffffffe0002025ec <vprintfmt+0x466>
                bool is_long = *fmt == 'p' || flags.longflag;
ffffffe000202376:	f5043783          	ld	a5,-176(s0)
ffffffe00020237a:	0007c783          	lbu	a5,0(a5)
ffffffe00020237e:	873e                	mv	a4,a5
ffffffe000202380:	07000793          	li	a5,112
ffffffe000202384:	00f70563          	beq	a4,a5,ffffffe00020238e <vprintfmt+0x208>
ffffffe000202388:	f8144783          	lbu	a5,-127(s0)
ffffffe00020238c:	c399                	beqz	a5,ffffffe000202392 <vprintfmt+0x20c>
ffffffe00020238e:	4785                	li	a5,1
ffffffe000202390:	a011                	j	ffffffe000202394 <vprintfmt+0x20e>
ffffffe000202392:	4781                	li	a5,0
ffffffe000202394:	faf403a3          	sb	a5,-89(s0)
ffffffe000202398:	fa744783          	lbu	a5,-89(s0)
ffffffe00020239c:	8b85                	andi	a5,a5,1
ffffffe00020239e:	faf403a3          	sb	a5,-89(s0)

                unsigned long num = is_long ? va_arg(vl, unsigned long) : va_arg(vl, unsigned int);
ffffffe0002023a2:	fa744783          	lbu	a5,-89(s0)
ffffffe0002023a6:	0ff7f793          	zext.b	a5,a5
ffffffe0002023aa:	cb89                	beqz	a5,ffffffe0002023bc <vprintfmt+0x236>
ffffffe0002023ac:	f4843783          	ld	a5,-184(s0)
ffffffe0002023b0:	00878713          	addi	a4,a5,8
ffffffe0002023b4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002023b8:	639c                	ld	a5,0(a5)
ffffffe0002023ba:	a811                	j	ffffffe0002023ce <vprintfmt+0x248>
ffffffe0002023bc:	f4843783          	ld	a5,-184(s0)
ffffffe0002023c0:	00878713          	addi	a4,a5,8
ffffffe0002023c4:	f4e43423          	sd	a4,-184(s0)
ffffffe0002023c8:	439c                	lw	a5,0(a5)
ffffffe0002023ca:	1782                	slli	a5,a5,0x20
ffffffe0002023cc:	9381                	srli	a5,a5,0x20
ffffffe0002023ce:	fef43023          	sd	a5,-32(s0)

                if (flags.prec == 0 && num == 0 && *fmt != 'p') {
ffffffe0002023d2:	f8c42783          	lw	a5,-116(s0)
ffffffe0002023d6:	e385                	bnez	a5,ffffffe0002023f6 <vprintfmt+0x270>
ffffffe0002023d8:	fe043783          	ld	a5,-32(s0)
ffffffe0002023dc:	ef89                	bnez	a5,ffffffe0002023f6 <vprintfmt+0x270>
ffffffe0002023de:	f5043783          	ld	a5,-176(s0)
ffffffe0002023e2:	0007c783          	lbu	a5,0(a5)
ffffffe0002023e6:	873e                	mv	a4,a5
ffffffe0002023e8:	07000793          	li	a5,112
ffffffe0002023ec:	00f70563          	beq	a4,a5,ffffffe0002023f6 <vprintfmt+0x270>
                    flags.in_format = false;
ffffffe0002023f0:	f8040023          	sb	zero,-128(s0)
ffffffe0002023f4:	a121                	j	ffffffe0002027fc <vprintfmt+0x676>
                    continue;
                }

                // 0x prefix for pointers, or, if # flag is set and non-zero
                bool prefix = *fmt == 'p' || (flags.sharpflag && num != 0);
ffffffe0002023f6:	f5043783          	ld	a5,-176(s0)
ffffffe0002023fa:	0007c783          	lbu	a5,0(a5)
ffffffe0002023fe:	873e                	mv	a4,a5
ffffffe000202400:	07000793          	li	a5,112
ffffffe000202404:	00f70863          	beq	a4,a5,ffffffe000202414 <vprintfmt+0x28e>
ffffffe000202408:	f8244783          	lbu	a5,-126(s0)
ffffffe00020240c:	c791                	beqz	a5,ffffffe000202418 <vprintfmt+0x292>
ffffffe00020240e:	fe043783          	ld	a5,-32(s0)
ffffffe000202412:	c399                	beqz	a5,ffffffe000202418 <vprintfmt+0x292>
ffffffe000202414:	4785                	li	a5,1
ffffffe000202416:	a011                	j	ffffffe00020241a <vprintfmt+0x294>
ffffffe000202418:	4781                	li	a5,0
ffffffe00020241a:	faf40323          	sb	a5,-90(s0)
ffffffe00020241e:	fa644783          	lbu	a5,-90(s0)
ffffffe000202422:	8b85                	andi	a5,a5,1
ffffffe000202424:	faf40323          	sb	a5,-90(s0)

                int hexdigits = 0;
ffffffe000202428:	fc042e23          	sw	zero,-36(s0)
                const char *xdigits = *fmt == 'X' ? upperxdigits : lowerxdigits;
ffffffe00020242c:	f5043783          	ld	a5,-176(s0)
ffffffe000202430:	0007c783          	lbu	a5,0(a5)
ffffffe000202434:	873e                	mv	a4,a5
ffffffe000202436:	05800793          	li	a5,88
ffffffe00020243a:	00f71763          	bne	a4,a5,ffffffe000202448 <vprintfmt+0x2c2>
ffffffe00020243e:	00003797          	auipc	a5,0x3
ffffffe000202442:	08278793          	addi	a5,a5,130 # ffffffe0002054c0 <upperxdigits.1>
ffffffe000202446:	a029                	j	ffffffe000202450 <vprintfmt+0x2ca>
ffffffe000202448:	00003797          	auipc	a5,0x3
ffffffe00020244c:	09078793          	addi	a5,a5,144 # ffffffe0002054d8 <lowerxdigits.0>
ffffffe000202450:	f8f43c23          	sd	a5,-104(s0)
                char buf[2 * sizeof(unsigned long)];

                do {
                    buf[hexdigits++] = xdigits[num & 0xf];
ffffffe000202454:	fe043783          	ld	a5,-32(s0)
ffffffe000202458:	8bbd                	andi	a5,a5,15
ffffffe00020245a:	f9843703          	ld	a4,-104(s0)
ffffffe00020245e:	973e                	add	a4,a4,a5
ffffffe000202460:	fdc42783          	lw	a5,-36(s0)
ffffffe000202464:	0017869b          	addiw	a3,a5,1
ffffffe000202468:	fcd42e23          	sw	a3,-36(s0)
ffffffe00020246c:	00074703          	lbu	a4,0(a4)
ffffffe000202470:	17c1                	addi	a5,a5,-16
ffffffe000202472:	97a2                	add	a5,a5,s0
ffffffe000202474:	f8e78023          	sb	a4,-128(a5)
                    num >>= 4;
ffffffe000202478:	fe043783          	ld	a5,-32(s0)
ffffffe00020247c:	8391                	srli	a5,a5,0x4
ffffffe00020247e:	fef43023          	sd	a5,-32(s0)
                } while (num);
ffffffe000202482:	fe043783          	ld	a5,-32(s0)
ffffffe000202486:	f7f9                	bnez	a5,ffffffe000202454 <vprintfmt+0x2ce>

                if (flags.prec == -1 && flags.zeroflag) {
ffffffe000202488:	f8c42783          	lw	a5,-116(s0)
ffffffe00020248c:	873e                	mv	a4,a5
ffffffe00020248e:	57fd                	li	a5,-1
ffffffe000202490:	02f71263          	bne	a4,a5,ffffffe0002024b4 <vprintfmt+0x32e>
ffffffe000202494:	f8344783          	lbu	a5,-125(s0)
ffffffe000202498:	cf91                	beqz	a5,ffffffe0002024b4 <vprintfmt+0x32e>
                    flags.prec = flags.width - 2 * prefix;
ffffffe00020249a:	f8842703          	lw	a4,-120(s0)
ffffffe00020249e:	fa644783          	lbu	a5,-90(s0)
ffffffe0002024a2:	2781                	sext.w	a5,a5
ffffffe0002024a4:	0017979b          	slliw	a5,a5,0x1
ffffffe0002024a8:	2781                	sext.w	a5,a5
ffffffe0002024aa:	40f707bb          	subw	a5,a4,a5
ffffffe0002024ae:	2781                	sext.w	a5,a5
ffffffe0002024b0:	f8f42623          	sw	a5,-116(s0)
                }

                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe0002024b4:	f8842703          	lw	a4,-120(s0)
ffffffe0002024b8:	fa644783          	lbu	a5,-90(s0)
ffffffe0002024bc:	2781                	sext.w	a5,a5
ffffffe0002024be:	0017979b          	slliw	a5,a5,0x1
ffffffe0002024c2:	2781                	sext.w	a5,a5
ffffffe0002024c4:	40f707bb          	subw	a5,a4,a5
ffffffe0002024c8:	0007871b          	sext.w	a4,a5
ffffffe0002024cc:	fdc42783          	lw	a5,-36(s0)
ffffffe0002024d0:	f8f42a23          	sw	a5,-108(s0)
ffffffe0002024d4:	f8c42783          	lw	a5,-116(s0)
ffffffe0002024d8:	f8f42823          	sw	a5,-112(s0)
ffffffe0002024dc:	f9442783          	lw	a5,-108(s0)
ffffffe0002024e0:	85be                	mv	a1,a5
ffffffe0002024e2:	f9042783          	lw	a5,-112(s0)
ffffffe0002024e6:	863e                	mv	a2,a5
ffffffe0002024e8:	0006069b          	sext.w	a3,a2
ffffffe0002024ec:	0005879b          	sext.w	a5,a1
ffffffe0002024f0:	00f6d363          	bge	a3,a5,ffffffe0002024f6 <vprintfmt+0x370>
ffffffe0002024f4:	862e                	mv	a2,a1
ffffffe0002024f6:	0006079b          	sext.w	a5,a2
ffffffe0002024fa:	40f707bb          	subw	a5,a4,a5
ffffffe0002024fe:	fcf42c23          	sw	a5,-40(s0)
ffffffe000202502:	a005                	j	ffffffe000202522 <vprintfmt+0x39c>
                    putch(' ');
ffffffe000202504:	f5843783          	ld	a5,-168(s0)
ffffffe000202508:	02000513          	li	a0,32
ffffffe00020250c:	9782                	jalr	a5
                    ++written;
ffffffe00020250e:	fec42783          	lw	a5,-20(s0)
ffffffe000202512:	2785                	addiw	a5,a5,1
ffffffe000202514:	fef42623          	sw	a5,-20(s0)
                for (int i = flags.width - 2 * prefix - __MAX(hexdigits, flags.prec); i > 0; i--) {
ffffffe000202518:	fd842783          	lw	a5,-40(s0)
ffffffe00020251c:	37fd                	addiw	a5,a5,-1
ffffffe00020251e:	fcf42c23          	sw	a5,-40(s0)
ffffffe000202522:	fd842783          	lw	a5,-40(s0)
ffffffe000202526:	2781                	sext.w	a5,a5
ffffffe000202528:	fcf04ee3          	bgtz	a5,ffffffe000202504 <vprintfmt+0x37e>
                }

                if (prefix) {
ffffffe00020252c:	fa644783          	lbu	a5,-90(s0)
ffffffe000202530:	0ff7f793          	zext.b	a5,a5
ffffffe000202534:	cf8d                	beqz	a5,ffffffe00020256e <vprintfmt+0x3e8>
                    putch('0');
ffffffe000202536:	f5843783          	ld	a5,-168(s0)
ffffffe00020253a:	03000513          	li	a0,48
ffffffe00020253e:	9782                	jalr	a5
                    putch(*fmt == 'X' ? 'X' : 'x');
ffffffe000202540:	f5043783          	ld	a5,-176(s0)
ffffffe000202544:	0007c783          	lbu	a5,0(a5)
ffffffe000202548:	873e                	mv	a4,a5
ffffffe00020254a:	05800793          	li	a5,88
ffffffe00020254e:	00f71563          	bne	a4,a5,ffffffe000202558 <vprintfmt+0x3d2>
ffffffe000202552:	05800793          	li	a5,88
ffffffe000202556:	a019                	j	ffffffe00020255c <vprintfmt+0x3d6>
ffffffe000202558:	07800793          	li	a5,120
ffffffe00020255c:	f5843703          	ld	a4,-168(s0)
ffffffe000202560:	853e                	mv	a0,a5
ffffffe000202562:	9702                	jalr	a4
                    written += 2;
ffffffe000202564:	fec42783          	lw	a5,-20(s0)
ffffffe000202568:	2789                	addiw	a5,a5,2
ffffffe00020256a:	fef42623          	sw	a5,-20(s0)
                }

                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe00020256e:	fdc42783          	lw	a5,-36(s0)
ffffffe000202572:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202576:	a005                	j	ffffffe000202596 <vprintfmt+0x410>
                    putch('0');
ffffffe000202578:	f5843783          	ld	a5,-168(s0)
ffffffe00020257c:	03000513          	li	a0,48
ffffffe000202580:	9782                	jalr	a5
                    ++written;
ffffffe000202582:	fec42783          	lw	a5,-20(s0)
ffffffe000202586:	2785                	addiw	a5,a5,1
ffffffe000202588:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits; i < flags.prec; i++) {
ffffffe00020258c:	fd442783          	lw	a5,-44(s0)
ffffffe000202590:	2785                	addiw	a5,a5,1
ffffffe000202592:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202596:	f8c42703          	lw	a4,-116(s0)
ffffffe00020259a:	fd442783          	lw	a5,-44(s0)
ffffffe00020259e:	2781                	sext.w	a5,a5
ffffffe0002025a0:	fce7cce3          	blt	a5,a4,ffffffe000202578 <vprintfmt+0x3f2>
                }

                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe0002025a4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002025a8:	37fd                	addiw	a5,a5,-1
ffffffe0002025aa:	fcf42823          	sw	a5,-48(s0)
ffffffe0002025ae:	a03d                	j	ffffffe0002025dc <vprintfmt+0x456>
                    putch(buf[i]);
ffffffe0002025b0:	fd042783          	lw	a5,-48(s0)
ffffffe0002025b4:	17c1                	addi	a5,a5,-16
ffffffe0002025b6:	97a2                	add	a5,a5,s0
ffffffe0002025b8:	f807c783          	lbu	a5,-128(a5)
ffffffe0002025bc:	0007871b          	sext.w	a4,a5
ffffffe0002025c0:	f5843783          	ld	a5,-168(s0)
ffffffe0002025c4:	853a                	mv	a0,a4
ffffffe0002025c6:	9782                	jalr	a5
                    ++written;
ffffffe0002025c8:	fec42783          	lw	a5,-20(s0)
ffffffe0002025cc:	2785                	addiw	a5,a5,1
ffffffe0002025ce:	fef42623          	sw	a5,-20(s0)
                for (int i = hexdigits - 1; i >= 0; i--) {
ffffffe0002025d2:	fd042783          	lw	a5,-48(s0)
ffffffe0002025d6:	37fd                	addiw	a5,a5,-1
ffffffe0002025d8:	fcf42823          	sw	a5,-48(s0)
ffffffe0002025dc:	fd042783          	lw	a5,-48(s0)
ffffffe0002025e0:	2781                	sext.w	a5,a5
ffffffe0002025e2:	fc07d7e3          	bgez	a5,ffffffe0002025b0 <vprintfmt+0x42a>
                }

                flags.in_format = false;
ffffffe0002025e6:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'x' || *fmt == 'X' || *fmt == 'p') {
ffffffe0002025ea:	ac09                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe0002025ec:	f5043783          	ld	a5,-176(s0)
ffffffe0002025f0:	0007c783          	lbu	a5,0(a5)
ffffffe0002025f4:	873e                	mv	a4,a5
ffffffe0002025f6:	06400793          	li	a5,100
ffffffe0002025fa:	02f70463          	beq	a4,a5,ffffffe000202622 <vprintfmt+0x49c>
ffffffe0002025fe:	f5043783          	ld	a5,-176(s0)
ffffffe000202602:	0007c783          	lbu	a5,0(a5)
ffffffe000202606:	873e                	mv	a4,a5
ffffffe000202608:	06900793          	li	a5,105
ffffffe00020260c:	00f70b63          	beq	a4,a5,ffffffe000202622 <vprintfmt+0x49c>
ffffffe000202610:	f5043783          	ld	a5,-176(s0)
ffffffe000202614:	0007c783          	lbu	a5,0(a5)
ffffffe000202618:	873e                	mv	a4,a5
ffffffe00020261a:	07500793          	li	a5,117
ffffffe00020261e:	06f71763          	bne	a4,a5,ffffffe00020268c <vprintfmt+0x506>
                long num = flags.longflag ? va_arg(vl, long) : va_arg(vl, int);
ffffffe000202622:	f8144783          	lbu	a5,-127(s0)
ffffffe000202626:	cb89                	beqz	a5,ffffffe000202638 <vprintfmt+0x4b2>
ffffffe000202628:	f4843783          	ld	a5,-184(s0)
ffffffe00020262c:	00878713          	addi	a4,a5,8
ffffffe000202630:	f4e43423          	sd	a4,-184(s0)
ffffffe000202634:	639c                	ld	a5,0(a5)
ffffffe000202636:	a801                	j	ffffffe000202646 <vprintfmt+0x4c0>
ffffffe000202638:	f4843783          	ld	a5,-184(s0)
ffffffe00020263c:	00878713          	addi	a4,a5,8
ffffffe000202640:	f4e43423          	sd	a4,-184(s0)
ffffffe000202644:	439c                	lw	a5,0(a5)
ffffffe000202646:	faf43423          	sd	a5,-88(s0)

                written += print_dec_int(putch, num, *fmt != 'u', &flags);
ffffffe00020264a:	fa843583          	ld	a1,-88(s0)
ffffffe00020264e:	f5043783          	ld	a5,-176(s0)
ffffffe000202652:	0007c783          	lbu	a5,0(a5)
ffffffe000202656:	0007871b          	sext.w	a4,a5
ffffffe00020265a:	07500793          	li	a5,117
ffffffe00020265e:	40f707b3          	sub	a5,a4,a5
ffffffe000202662:	00f037b3          	snez	a5,a5
ffffffe000202666:	0ff7f793          	zext.b	a5,a5
ffffffe00020266a:	f8040713          	addi	a4,s0,-128
ffffffe00020266e:	86ba                	mv	a3,a4
ffffffe000202670:	863e                	mv	a2,a5
ffffffe000202672:	f5843503          	ld	a0,-168(s0)
ffffffe000202676:	8a1ff0ef          	jal	ra,ffffffe000201f16 <print_dec_int>
ffffffe00020267a:	87aa                	mv	a5,a0
ffffffe00020267c:	fec42703          	lw	a4,-20(s0)
ffffffe000202680:	9fb9                	addw	a5,a5,a4
ffffffe000202682:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202686:	f8040023          	sb	zero,-128(s0)
            } else if (*fmt == 'd' || *fmt == 'i' || *fmt == 'u') {
ffffffe00020268a:	aa8d                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else if (*fmt == 'n') {
ffffffe00020268c:	f5043783          	ld	a5,-176(s0)
ffffffe000202690:	0007c783          	lbu	a5,0(a5)
ffffffe000202694:	873e                	mv	a4,a5
ffffffe000202696:	06e00793          	li	a5,110
ffffffe00020269a:	04f71563          	bne	a4,a5,ffffffe0002026e4 <vprintfmt+0x55e>
                if (flags.longflag) {
ffffffe00020269e:	f8144783          	lbu	a5,-127(s0)
ffffffe0002026a2:	c385                	beqz	a5,ffffffe0002026c2 <vprintfmt+0x53c>
                    long *n = va_arg(vl, long *);
ffffffe0002026a4:	f4843783          	ld	a5,-184(s0)
ffffffe0002026a8:	00878713          	addi	a4,a5,8
ffffffe0002026ac:	f4e43423          	sd	a4,-184(s0)
ffffffe0002026b0:	639c                	ld	a5,0(a5)
ffffffe0002026b2:	faf43823          	sd	a5,-80(s0)
                    *n = written;
ffffffe0002026b6:	fec42703          	lw	a4,-20(s0)
ffffffe0002026ba:	fb043783          	ld	a5,-80(s0)
ffffffe0002026be:	e398                	sd	a4,0(a5)
ffffffe0002026c0:	a839                	j	ffffffe0002026de <vprintfmt+0x558>
                } else {
                    int *n = va_arg(vl, int *);
ffffffe0002026c2:	f4843783          	ld	a5,-184(s0)
ffffffe0002026c6:	00878713          	addi	a4,a5,8
ffffffe0002026ca:	f4e43423          	sd	a4,-184(s0)
ffffffe0002026ce:	639c                	ld	a5,0(a5)
ffffffe0002026d0:	faf43c23          	sd	a5,-72(s0)
                    *n = written;
ffffffe0002026d4:	fb843783          	ld	a5,-72(s0)
ffffffe0002026d8:	fec42703          	lw	a4,-20(s0)
ffffffe0002026dc:	c398                	sw	a4,0(a5)
                }
                flags.in_format = false;
ffffffe0002026de:	f8040023          	sb	zero,-128(s0)
ffffffe0002026e2:	aa29                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else if (*fmt == 's') {
ffffffe0002026e4:	f5043783          	ld	a5,-176(s0)
ffffffe0002026e8:	0007c783          	lbu	a5,0(a5)
ffffffe0002026ec:	873e                	mv	a4,a5
ffffffe0002026ee:	07300793          	li	a5,115
ffffffe0002026f2:	02f71a63          	bne	a4,a5,ffffffe000202726 <vprintfmt+0x5a0>
                const char *s = va_arg(vl, const char *);
ffffffe0002026f6:	f4843783          	ld	a5,-184(s0)
ffffffe0002026fa:	00878713          	addi	a4,a5,8
ffffffe0002026fe:	f4e43423          	sd	a4,-184(s0)
ffffffe000202702:	639c                	ld	a5,0(a5)
ffffffe000202704:	fcf43023          	sd	a5,-64(s0)
                written += puts_wo_nl(putch, s);
ffffffe000202708:	fc043583          	ld	a1,-64(s0)
ffffffe00020270c:	f5843503          	ld	a0,-168(s0)
ffffffe000202710:	f9cff0ef          	jal	ra,ffffffe000201eac <puts_wo_nl>
ffffffe000202714:	87aa                	mv	a5,a0
ffffffe000202716:	fec42703          	lw	a4,-20(s0)
ffffffe00020271a:	9fb9                	addw	a5,a5,a4
ffffffe00020271c:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202720:	f8040023          	sb	zero,-128(s0)
ffffffe000202724:	a8e1                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else if (*fmt == 'c') {
ffffffe000202726:	f5043783          	ld	a5,-176(s0)
ffffffe00020272a:	0007c783          	lbu	a5,0(a5)
ffffffe00020272e:	873e                	mv	a4,a5
ffffffe000202730:	06300793          	li	a5,99
ffffffe000202734:	02f71963          	bne	a4,a5,ffffffe000202766 <vprintfmt+0x5e0>
                int ch = va_arg(vl, int);
ffffffe000202738:	f4843783          	ld	a5,-184(s0)
ffffffe00020273c:	00878713          	addi	a4,a5,8
ffffffe000202740:	f4e43423          	sd	a4,-184(s0)
ffffffe000202744:	439c                	lw	a5,0(a5)
ffffffe000202746:	fcf42623          	sw	a5,-52(s0)
                putch(ch);
ffffffe00020274a:	fcc42703          	lw	a4,-52(s0)
ffffffe00020274e:	f5843783          	ld	a5,-168(s0)
ffffffe000202752:	853a                	mv	a0,a4
ffffffe000202754:	9782                	jalr	a5
                ++written;
ffffffe000202756:	fec42783          	lw	a5,-20(s0)
ffffffe00020275a:	2785                	addiw	a5,a5,1
ffffffe00020275c:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe000202760:	f8040023          	sb	zero,-128(s0)
ffffffe000202764:	a861                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else if (*fmt == '%') {
ffffffe000202766:	f5043783          	ld	a5,-176(s0)
ffffffe00020276a:	0007c783          	lbu	a5,0(a5)
ffffffe00020276e:	873e                	mv	a4,a5
ffffffe000202770:	02500793          	li	a5,37
ffffffe000202774:	00f71f63          	bne	a4,a5,ffffffe000202792 <vprintfmt+0x60c>
                putch('%');
ffffffe000202778:	f5843783          	ld	a5,-168(s0)
ffffffe00020277c:	02500513          	li	a0,37
ffffffe000202780:	9782                	jalr	a5
                ++written;
ffffffe000202782:	fec42783          	lw	a5,-20(s0)
ffffffe000202786:	2785                	addiw	a5,a5,1
ffffffe000202788:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe00020278c:	f8040023          	sb	zero,-128(s0)
ffffffe000202790:	a0b5                	j	ffffffe0002027fc <vprintfmt+0x676>
            } else {
                putch(*fmt);
ffffffe000202792:	f5043783          	ld	a5,-176(s0)
ffffffe000202796:	0007c783          	lbu	a5,0(a5)
ffffffe00020279a:	0007871b          	sext.w	a4,a5
ffffffe00020279e:	f5843783          	ld	a5,-168(s0)
ffffffe0002027a2:	853a                	mv	a0,a4
ffffffe0002027a4:	9782                	jalr	a5
                ++written;
ffffffe0002027a6:	fec42783          	lw	a5,-20(s0)
ffffffe0002027aa:	2785                	addiw	a5,a5,1
ffffffe0002027ac:	fef42623          	sw	a5,-20(s0)
                flags.in_format = false;
ffffffe0002027b0:	f8040023          	sb	zero,-128(s0)
ffffffe0002027b4:	a0a1                	j	ffffffe0002027fc <vprintfmt+0x676>
            }
        } else if (*fmt == '%') {
ffffffe0002027b6:	f5043783          	ld	a5,-176(s0)
ffffffe0002027ba:	0007c783          	lbu	a5,0(a5)
ffffffe0002027be:	873e                	mv	a4,a5
ffffffe0002027c0:	02500793          	li	a5,37
ffffffe0002027c4:	00f71d63          	bne	a4,a5,ffffffe0002027de <vprintfmt+0x658>
            flags = (struct fmt_flags) {.in_format = true, .prec = -1};
ffffffe0002027c8:	f8043023          	sd	zero,-128(s0)
ffffffe0002027cc:	f8043423          	sd	zero,-120(s0)
ffffffe0002027d0:	4785                	li	a5,1
ffffffe0002027d2:	f8f40023          	sb	a5,-128(s0)
ffffffe0002027d6:	57fd                	li	a5,-1
ffffffe0002027d8:	f8f42623          	sw	a5,-116(s0)
ffffffe0002027dc:	a005                	j	ffffffe0002027fc <vprintfmt+0x676>
        } else {
            putch(*fmt);
ffffffe0002027de:	f5043783          	ld	a5,-176(s0)
ffffffe0002027e2:	0007c783          	lbu	a5,0(a5)
ffffffe0002027e6:	0007871b          	sext.w	a4,a5
ffffffe0002027ea:	f5843783          	ld	a5,-168(s0)
ffffffe0002027ee:	853a                	mv	a0,a4
ffffffe0002027f0:	9782                	jalr	a5
            ++written;
ffffffe0002027f2:	fec42783          	lw	a5,-20(s0)
ffffffe0002027f6:	2785                	addiw	a5,a5,1
ffffffe0002027f8:	fef42623          	sw	a5,-20(s0)
    for (; *fmt; fmt++) {
ffffffe0002027fc:	f5043783          	ld	a5,-176(s0)
ffffffe000202800:	0785                	addi	a5,a5,1
ffffffe000202802:	f4f43823          	sd	a5,-176(s0)
ffffffe000202806:	f5043783          	ld	a5,-176(s0)
ffffffe00020280a:	0007c783          	lbu	a5,0(a5)
ffffffe00020280e:	98079de3          	bnez	a5,ffffffe0002021a8 <vprintfmt+0x22>
        }
    }

    return written;
ffffffe000202812:	fec42783          	lw	a5,-20(s0)
}
ffffffe000202816:	853e                	mv	a0,a5
ffffffe000202818:	70ea                	ld	ra,184(sp)
ffffffe00020281a:	744a                	ld	s0,176(sp)
ffffffe00020281c:	6129                	addi	sp,sp,192
ffffffe00020281e:	8082                	ret

ffffffe000202820 <printk>:

int printk(const char* s, ...) {
ffffffe000202820:	7159                	addi	sp,sp,-112
ffffffe000202822:	f406                	sd	ra,40(sp)
ffffffe000202824:	f022                	sd	s0,32(sp)
ffffffe000202826:	1800                	addi	s0,sp,48
ffffffe000202828:	fca43c23          	sd	a0,-40(s0)
ffffffe00020282c:	e40c                	sd	a1,8(s0)
ffffffe00020282e:	e810                	sd	a2,16(s0)
ffffffe000202830:	ec14                	sd	a3,24(s0)
ffffffe000202832:	f018                	sd	a4,32(s0)
ffffffe000202834:	f41c                	sd	a5,40(s0)
ffffffe000202836:	03043823          	sd	a6,48(s0)
ffffffe00020283a:	03143c23          	sd	a7,56(s0)
    int res = 0;
ffffffe00020283e:	fe042623          	sw	zero,-20(s0)
    va_list vl;
    va_start(vl, s);
ffffffe000202842:	04040793          	addi	a5,s0,64
ffffffe000202846:	fcf43823          	sd	a5,-48(s0)
ffffffe00020284a:	fd043783          	ld	a5,-48(s0)
ffffffe00020284e:	fc878793          	addi	a5,a5,-56
ffffffe000202852:	fef43023          	sd	a5,-32(s0)
    res = vprintfmt(putc, s, vl);
ffffffe000202856:	fe043783          	ld	a5,-32(s0)
ffffffe00020285a:	863e                	mv	a2,a5
ffffffe00020285c:	fd843583          	ld	a1,-40(s0)
ffffffe000202860:	fffff517          	auipc	a0,0xfffff
ffffffe000202864:	3da50513          	addi	a0,a0,986 # ffffffe000201c3a <putc>
ffffffe000202868:	91fff0ef          	jal	ra,ffffffe000202186 <vprintfmt>
ffffffe00020286c:	87aa                	mv	a5,a0
ffffffe00020286e:	fef42623          	sw	a5,-20(s0)
    va_end(vl);
    return res;
ffffffe000202872:	fec42783          	lw	a5,-20(s0)
}
ffffffe000202876:	853e                	mv	a0,a5
ffffffe000202878:	70a2                	ld	ra,40(sp)
ffffffe00020287a:	7402                	ld	s0,32(sp)
ffffffe00020287c:	6165                	addi	sp,sp,112
ffffffe00020287e:	8082                	ret

ffffffe000202880 <srand>:
#include "stdint.h"
#include "stdlib.h"

static uint64_t seed;

void srand(unsigned s) {
ffffffe000202880:	1101                	addi	sp,sp,-32
ffffffe000202882:	ec22                	sd	s0,24(sp)
ffffffe000202884:	1000                	addi	s0,sp,32
ffffffe000202886:	87aa                	mv	a5,a0
ffffffe000202888:	fef42623          	sw	a5,-20(s0)
    seed = s - 1;
ffffffe00020288c:	fec42783          	lw	a5,-20(s0)
ffffffe000202890:	37fd                	addiw	a5,a5,-1
ffffffe000202892:	2781                	sext.w	a5,a5
ffffffe000202894:	02079713          	slli	a4,a5,0x20
ffffffe000202898:	9301                	srli	a4,a4,0x20
ffffffe00020289a:	00008797          	auipc	a5,0x8
ffffffe00020289e:	77e78793          	addi	a5,a5,1918 # ffffffe00020b018 <seed>
ffffffe0002028a2:	e398                	sd	a4,0(a5)
}
ffffffe0002028a4:	0001                	nop
ffffffe0002028a6:	6462                	ld	s0,24(sp)
ffffffe0002028a8:	6105                	addi	sp,sp,32
ffffffe0002028aa:	8082                	ret

ffffffe0002028ac <rand>:

int rand(void) {
ffffffe0002028ac:	1141                	addi	sp,sp,-16
ffffffe0002028ae:	e422                	sd	s0,8(sp)
ffffffe0002028b0:	0800                	addi	s0,sp,16
    seed = 6364136223846793005ULL * seed + 1;
ffffffe0002028b2:	00008797          	auipc	a5,0x8
ffffffe0002028b6:	76678793          	addi	a5,a5,1894 # ffffffe00020b018 <seed>
ffffffe0002028ba:	6398                	ld	a4,0(a5)
ffffffe0002028bc:	00003797          	auipc	a5,0x3
ffffffe0002028c0:	c3478793          	addi	a5,a5,-972 # ffffffe0002054f0 <lowerxdigits.0+0x18>
ffffffe0002028c4:	639c                	ld	a5,0(a5)
ffffffe0002028c6:	02f707b3          	mul	a5,a4,a5
ffffffe0002028ca:	00178713          	addi	a4,a5,1
ffffffe0002028ce:	00008797          	auipc	a5,0x8
ffffffe0002028d2:	74a78793          	addi	a5,a5,1866 # ffffffe00020b018 <seed>
ffffffe0002028d6:	e398                	sd	a4,0(a5)
    return seed >> 33;
ffffffe0002028d8:	00008797          	auipc	a5,0x8
ffffffe0002028dc:	74078793          	addi	a5,a5,1856 # ffffffe00020b018 <seed>
ffffffe0002028e0:	639c                	ld	a5,0(a5)
ffffffe0002028e2:	9385                	srli	a5,a5,0x21
ffffffe0002028e4:	2781                	sext.w	a5,a5
}
ffffffe0002028e6:	853e                	mv	a0,a5
ffffffe0002028e8:	6422                	ld	s0,8(sp)
ffffffe0002028ea:	0141                	addi	sp,sp,16
ffffffe0002028ec:	8082                	ret

ffffffe0002028ee <memset>:
#include "string.h"
#include "stdint.h"

void *memset(void *dest, int c, uint64_t n) {
ffffffe0002028ee:	7139                	addi	sp,sp,-64
ffffffe0002028f0:	fc22                	sd	s0,56(sp)
ffffffe0002028f2:	0080                	addi	s0,sp,64
ffffffe0002028f4:	fca43c23          	sd	a0,-40(s0)
ffffffe0002028f8:	87ae                	mv	a5,a1
ffffffe0002028fa:	fcc43423          	sd	a2,-56(s0)
ffffffe0002028fe:	fcf42a23          	sw	a5,-44(s0)
    char *s = (char *)dest;
ffffffe000202902:	fd843783          	ld	a5,-40(s0)
ffffffe000202906:	fef43023          	sd	a5,-32(s0)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe00020290a:	fe043423          	sd	zero,-24(s0)
ffffffe00020290e:	a00d                	j	ffffffe000202930 <memset+0x42>
        s[i] = c;
ffffffe000202910:	fe043703          	ld	a4,-32(s0)
ffffffe000202914:	fe843783          	ld	a5,-24(s0)
ffffffe000202918:	97ba                	add	a5,a5,a4
ffffffe00020291a:	fd442703          	lw	a4,-44(s0)
ffffffe00020291e:	0ff77713          	zext.b	a4,a4
ffffffe000202922:	00e78023          	sb	a4,0(a5)
    for (uint64_t i = 0; i < n; ++i) {
ffffffe000202926:	fe843783          	ld	a5,-24(s0)
ffffffe00020292a:	0785                	addi	a5,a5,1
ffffffe00020292c:	fef43423          	sd	a5,-24(s0)
ffffffe000202930:	fe843703          	ld	a4,-24(s0)
ffffffe000202934:	fc843783          	ld	a5,-56(s0)
ffffffe000202938:	fcf76ce3          	bltu	a4,a5,ffffffe000202910 <memset+0x22>
    }
    return dest;
ffffffe00020293c:	fd843783          	ld	a5,-40(s0)
}
ffffffe000202940:	853e                	mv	a0,a5
ffffffe000202942:	7462                	ld	s0,56(sp)
ffffffe000202944:	6121                	addi	sp,sp,64
ffffffe000202946:	8082                	ret

ffffffe000202948 <memcpy>:

void *memcpy(void *dest, const void *src, uint64_t n) {
ffffffe000202948:	7139                	addi	sp,sp,-64
ffffffe00020294a:	fc22                	sd	s0,56(sp)
ffffffe00020294c:	0080                	addi	s0,sp,64
ffffffe00020294e:	fca43c23          	sd	a0,-40(s0)
ffffffe000202952:	fcb43823          	sd	a1,-48(s0)
ffffffe000202956:	fcc43423          	sd	a2,-56(s0)
    unsigned char *d = (unsigned char *)dest;
ffffffe00020295a:	fd843783          	ld	a5,-40(s0)
ffffffe00020295e:	fef43423          	sd	a5,-24(s0)
    const unsigned char *s = (const unsigned char *)src;
ffffffe000202962:	fd043783          	ld	a5,-48(s0)
ffffffe000202966:	fef43023          	sd	a5,-32(s0)
    while (n--) {
ffffffe00020296a:	a00d                	j	ffffffe00020298c <memcpy+0x44>
        *d++ = *s++;
ffffffe00020296c:	fe043703          	ld	a4,-32(s0)
ffffffe000202970:	00170793          	addi	a5,a4,1
ffffffe000202974:	fef43023          	sd	a5,-32(s0)
ffffffe000202978:	fe843783          	ld	a5,-24(s0)
ffffffe00020297c:	00178693          	addi	a3,a5,1
ffffffe000202980:	fed43423          	sd	a3,-24(s0)
ffffffe000202984:	00074703          	lbu	a4,0(a4)
ffffffe000202988:	00e78023          	sb	a4,0(a5)
    while (n--) {
ffffffe00020298c:	fc843783          	ld	a5,-56(s0)
ffffffe000202990:	fff78713          	addi	a4,a5,-1
ffffffe000202994:	fce43423          	sd	a4,-56(s0)
ffffffe000202998:	fbf1                	bnez	a5,ffffffe00020296c <memcpy+0x24>
    }
    return dest;
ffffffe00020299a:	fd843783          	ld	a5,-40(s0)
}
ffffffe00020299e:	853e                	mv	a0,a5
ffffffe0002029a0:	7462                	ld	s0,56(sp)
ffffffe0002029a2:	6121                	addi	sp,sp,64
ffffffe0002029a4:	8082                	ret

ffffffe0002029a6 <memcmp>:

int memcmp(void *dest, const void *src, uint64_t n) {
ffffffe0002029a6:	7139                	addi	sp,sp,-64
ffffffe0002029a8:	fc22                	sd	s0,56(sp)
ffffffe0002029aa:	0080                	addi	s0,sp,64
ffffffe0002029ac:	fca43c23          	sd	a0,-40(s0)
ffffffe0002029b0:	fcb43823          	sd	a1,-48(s0)
ffffffe0002029b4:	fcc43423          	sd	a2,-56(s0)
    unsigned char *d = (unsigned char *)dest;
ffffffe0002029b8:	fd843783          	ld	a5,-40(s0)
ffffffe0002029bc:	fef43423          	sd	a5,-24(s0)
    const unsigned char *s = (const unsigned char *)src;
ffffffe0002029c0:	fd043783          	ld	a5,-48(s0)
ffffffe0002029c4:	fef43023          	sd	a5,-32(s0)
    while (n--) {
ffffffe0002029c8:	a035                	j	ffffffe0002029f4 <memcmp+0x4e>
        if (*d++ != *s++) {
ffffffe0002029ca:	fe843783          	ld	a5,-24(s0)
ffffffe0002029ce:	00178713          	addi	a4,a5,1
ffffffe0002029d2:	fee43423          	sd	a4,-24(s0)
ffffffe0002029d6:	0007c683          	lbu	a3,0(a5)
ffffffe0002029da:	fe043783          	ld	a5,-32(s0)
ffffffe0002029de:	00178713          	addi	a4,a5,1
ffffffe0002029e2:	fee43023          	sd	a4,-32(s0)
ffffffe0002029e6:	0007c783          	lbu	a5,0(a5)
ffffffe0002029ea:	8736                	mv	a4,a3
ffffffe0002029ec:	00f70463          	beq	a4,a5,ffffffe0002029f4 <memcmp+0x4e>
            return 1;
ffffffe0002029f0:	4785                	li	a5,1
ffffffe0002029f2:	a809                	j	ffffffe000202a04 <memcmp+0x5e>
    while (n--) {
ffffffe0002029f4:	fc843783          	ld	a5,-56(s0)
ffffffe0002029f8:	fff78713          	addi	a4,a5,-1
ffffffe0002029fc:	fce43423          	sd	a4,-56(s0)
ffffffe000202a00:	f7e9                	bnez	a5,ffffffe0002029ca <memcmp+0x24>
        }
    }
    return 0;
ffffffe000202a02:	4781                	li	a5,0
}
ffffffe000202a04:	853e                	mv	a0,a5
ffffffe000202a06:	7462                	ld	s0,56(sp)
ffffffe000202a08:	6121                	addi	sp,sp,64
ffffffe000202a0a:	8082                	ret

ffffffe000202a0c <strlen>:

int strlen(const char *str) {
ffffffe000202a0c:	7179                	addi	sp,sp,-48
ffffffe000202a0e:	f422                	sd	s0,40(sp)
ffffffe000202a10:	1800                	addi	s0,sp,48
ffffffe000202a12:	fca43c23          	sd	a0,-40(s0)
    int len = 0;
ffffffe000202a16:	fe042623          	sw	zero,-20(s0)
    while (*str++)
ffffffe000202a1a:	a031                	j	ffffffe000202a26 <strlen+0x1a>
        len++;
ffffffe000202a1c:	fec42783          	lw	a5,-20(s0)
ffffffe000202a20:	2785                	addiw	a5,a5,1
ffffffe000202a22:	fef42623          	sw	a5,-20(s0)
    while (*str++)
ffffffe000202a26:	fd843783          	ld	a5,-40(s0)
ffffffe000202a2a:	00178713          	addi	a4,a5,1
ffffffe000202a2e:	fce43c23          	sd	a4,-40(s0)
ffffffe000202a32:	0007c783          	lbu	a5,0(a5)
ffffffe000202a36:	f3fd                	bnez	a5,ffffffe000202a1c <strlen+0x10>
    return len;
ffffffe000202a38:	fec42783          	lw	a5,-20(s0)
ffffffe000202a3c:	853e                	mv	a0,a5
ffffffe000202a3e:	7422                	ld	s0,40(sp)
ffffffe000202a40:	6145                	addi	sp,sp,48
ffffffe000202a42:	8082                	ret

ffffffe000202a44 <cluster_to_sector>:
struct fat32_volume fat32_volume;

uint8_t fat32_buf[VIRTIO_BLK_SECTOR_SIZE];
uint8_t fat32_table_buf[VIRTIO_BLK_SECTOR_SIZE];

uint64_t cluster_to_sector(uint64_t cluster) {
ffffffe000202a44:	1101                	addi	sp,sp,-32
ffffffe000202a46:	ec22                	sd	s0,24(sp)
ffffffe000202a48:	1000                	addi	s0,sp,32
ffffffe000202a4a:	fea43423          	sd	a0,-24(s0)
    return (cluster - 2) * fat32_volume.sec_per_cluster + fat32_volume.first_data_sec;
ffffffe000202a4e:	fe843783          	ld	a5,-24(s0)
ffffffe000202a52:	ffe78713          	addi	a4,a5,-2
ffffffe000202a56:	0000b797          	auipc	a5,0xb
ffffffe000202a5a:	7aa78793          	addi	a5,a5,1962 # ffffffe00020e200 <fat32_volume>
ffffffe000202a5e:	6b9c                	ld	a5,16(a5)
ffffffe000202a60:	02f70733          	mul	a4,a4,a5
ffffffe000202a64:	0000b797          	auipc	a5,0xb
ffffffe000202a68:	79c78793          	addi	a5,a5,1948 # ffffffe00020e200 <fat32_volume>
ffffffe000202a6c:	639c                	ld	a5,0(a5)
ffffffe000202a6e:	97ba                	add	a5,a5,a4
}
ffffffe000202a70:	853e                	mv	a0,a5
ffffffe000202a72:	6462                	ld	s0,24(sp)
ffffffe000202a74:	6105                	addi	sp,sp,32
ffffffe000202a76:	8082                	ret

ffffffe000202a78 <next_cluster>:

uint32_t next_cluster(uint64_t cluster) {
ffffffe000202a78:	7139                	addi	sp,sp,-64
ffffffe000202a7a:	fc06                	sd	ra,56(sp)
ffffffe000202a7c:	f822                	sd	s0,48(sp)
ffffffe000202a7e:	0080                	addi	s0,sp,64
ffffffe000202a80:	fca43423          	sd	a0,-56(s0)
    uint64_t fat_offset = cluster * 4;
ffffffe000202a84:	fc843783          	ld	a5,-56(s0)
ffffffe000202a88:	078a                	slli	a5,a5,0x2
ffffffe000202a8a:	fef43423          	sd	a5,-24(s0)
    uint64_t fat_sector = fat32_volume.first_fat_sec + fat_offset / VIRTIO_BLK_SECTOR_SIZE;
ffffffe000202a8e:	0000b797          	auipc	a5,0xb
ffffffe000202a92:	77278793          	addi	a5,a5,1906 # ffffffe00020e200 <fat32_volume>
ffffffe000202a96:	6798                	ld	a4,8(a5)
ffffffe000202a98:	fe843783          	ld	a5,-24(s0)
ffffffe000202a9c:	83a5                	srli	a5,a5,0x9
ffffffe000202a9e:	97ba                	add	a5,a5,a4
ffffffe000202aa0:	fef43023          	sd	a5,-32(s0)
    virtio_blk_read_sector(fat_sector, fat32_table_buf);
ffffffe000202aa4:	0000c597          	auipc	a1,0xc
ffffffe000202aa8:	97c58593          	addi	a1,a1,-1668 # ffffffe00020e420 <fat32_table_buf>
ffffffe000202aac:	fe043503          	ld	a0,-32(s0)
ffffffe000202ab0:	782010ef          	jal	ra,ffffffe000204232 <virtio_blk_read_sector>
    int index_in_sector = fat_offset % (VIRTIO_BLK_SECTOR_SIZE / sizeof(uint32_t));
ffffffe000202ab4:	fe843783          	ld	a5,-24(s0)
ffffffe000202ab8:	2781                	sext.w	a5,a5
ffffffe000202aba:	07f7f793          	andi	a5,a5,127
ffffffe000202abe:	fcf42e23          	sw	a5,-36(s0)
    return *(uint32_t*)(fat32_table_buf + index_in_sector);
ffffffe000202ac2:	fdc42703          	lw	a4,-36(s0)
ffffffe000202ac6:	0000c797          	auipc	a5,0xc
ffffffe000202aca:	95a78793          	addi	a5,a5,-1702 # ffffffe00020e420 <fat32_table_buf>
ffffffe000202ace:	97ba                	add	a5,a5,a4
ffffffe000202ad0:	439c                	lw	a5,0(a5)
}
ffffffe000202ad2:	853e                	mv	a0,a5
ffffffe000202ad4:	70e2                	ld	ra,56(sp)
ffffffe000202ad6:	7442                	ld	s0,48(sp)
ffffffe000202ad8:	6121                	addi	sp,sp,64
ffffffe000202ada:	8082                	ret

ffffffe000202adc <fat32_init>:

void fat32_init(uint64_t lba, uint64_t size) {
ffffffe000202adc:	dd010113          	addi	sp,sp,-560
ffffffe000202ae0:	22113423          	sd	ra,552(sp)
ffffffe000202ae4:	22813023          	sd	s0,544(sp)
ffffffe000202ae8:	1c00                	addi	s0,sp,560
ffffffe000202aea:	dca43c23          	sd	a0,-552(s0)
ffffffe000202aee:	dcb43823          	sd	a1,-560(s0)
    virtio_blk_read_sector(lba, (void*)&fat32_header);
ffffffe000202af2:	0000b597          	auipc	a1,0xb
ffffffe000202af6:	50e58593          	addi	a1,a1,1294 # ffffffe00020e000 <fat32_header>
ffffffe000202afa:	dd843503          	ld	a0,-552(s0)
ffffffe000202afe:	734010ef          	jal	ra,ffffffe000204232 <virtio_blk_read_sector>
    fat32_volume.first_fat_sec = lba+fat32_header.rsvd_sec_cnt; // 第一个FAT扇区号等于引导扇区加保留扇区数
ffffffe000202b02:	0000b797          	auipc	a5,0xb
ffffffe000202b06:	4fe78793          	addi	a5,a5,1278 # ffffffe00020e000 <fat32_header>
ffffffe000202b0a:	00e7d783          	lhu	a5,14(a5)
ffffffe000202b0e:	873e                	mv	a4,a5
ffffffe000202b10:	dd843783          	ld	a5,-552(s0)
ffffffe000202b14:	973e                	add	a4,a4,a5
ffffffe000202b16:	0000b797          	auipc	a5,0xb
ffffffe000202b1a:	6ea78793          	addi	a5,a5,1770 # ffffffe00020e200 <fat32_volume>
ffffffe000202b1e:	e798                	sd	a4,8(a5)
    fat32_volume.sec_per_cluster = fat32_header.sec_per_clus; // 每簇扇区数,直接读取
ffffffe000202b20:	0000b797          	auipc	a5,0xb
ffffffe000202b24:	4e078793          	addi	a5,a5,1248 # ffffffe00020e000 <fat32_header>
ffffffe000202b28:	00d7c783          	lbu	a5,13(a5)
ffffffe000202b2c:	873e                	mv	a4,a5
ffffffe000202b2e:	0000b797          	auipc	a5,0xb
ffffffe000202b32:	6d278793          	addi	a5,a5,1746 # ffffffe00020e200 <fat32_volume>
ffffffe000202b36:	eb98                	sd	a4,16(a5)
    fat32_volume.fat_sz = fat32_header.fat_sz32; // FAT大小,直接读取
ffffffe000202b38:	0000b797          	auipc	a5,0xb
ffffffe000202b3c:	4c878793          	addi	a5,a5,1224 # ffffffe00020e000 <fat32_header>
ffffffe000202b40:	53dc                	lw	a5,36(a5)
ffffffe000202b42:	02079713          	slli	a4,a5,0x20
ffffffe000202b46:	9301                	srli	a4,a4,0x20
ffffffe000202b48:	0000b797          	auipc	a5,0xb
ffffffe000202b4c:	6b878793          	addi	a5,a5,1720 # ffffffe00020e200 <fat32_volume>
ffffffe000202b50:	ef98                	sd	a4,24(a5)
    uint64_t total_fat_num=fat32_header.num_fats*fat32_volume.fat_sz; // FAT表数目
ffffffe000202b52:	0000b797          	auipc	a5,0xb
ffffffe000202b56:	4ae78793          	addi	a5,a5,1198 # ffffffe00020e000 <fat32_header>
ffffffe000202b5a:	0107c783          	lbu	a5,16(a5)
ffffffe000202b5e:	873e                	mv	a4,a5
ffffffe000202b60:	0000b797          	auipc	a5,0xb
ffffffe000202b64:	6a078793          	addi	a5,a5,1696 # ffffffe00020e200 <fat32_volume>
ffffffe000202b68:	6f9c                	ld	a5,24(a5)
ffffffe000202b6a:	02f707b3          	mul	a5,a4,a5
ffffffe000202b6e:	fef43423          	sd	a5,-24(s0)
    fat32_volume.first_data_sec = fat32_volume.first_fat_sec + total_fat_num; // 数据区起始扇区号
ffffffe000202b72:	0000b797          	auipc	a5,0xb
ffffffe000202b76:	68e78793          	addi	a5,a5,1678 # ffffffe00020e200 <fat32_volume>
ffffffe000202b7a:	6798                	ld	a4,8(a5)
ffffffe000202b7c:	fe843783          	ld	a5,-24(s0)
ffffffe000202b80:	973e                	add	a4,a4,a5
ffffffe000202b82:	0000b797          	auipc	a5,0xb
ffffffe000202b86:	67e78793          	addi	a5,a5,1662 # ffffffe00020e200 <fat32_volume>
ffffffe000202b8a:	e398                	sd	a4,0(a5)
    // if (first_four_bytes == 0x0FFFFFF8) {
    //     printk("FAT 表签名：0x%lx\n", first_four_bytes);
    // } else {
    //     printk("FAT 表签名不匹配。\n");
    // }
}
ffffffe000202b8c:	0001                	nop
ffffffe000202b8e:	22813083          	ld	ra,552(sp)
ffffffe000202b92:	22013403          	ld	s0,544(sp)
ffffffe000202b96:	23010113          	addi	sp,sp,560
ffffffe000202b9a:	8082                	ret

ffffffe000202b9c <is_fat32>:

int is_fat32(uint64_t lba) {
ffffffe000202b9c:	1101                	addi	sp,sp,-32
ffffffe000202b9e:	ec06                	sd	ra,24(sp)
ffffffe000202ba0:	e822                	sd	s0,16(sp)
ffffffe000202ba2:	1000                	addi	s0,sp,32
ffffffe000202ba4:	fea43423          	sd	a0,-24(s0)
    virtio_blk_read_sector(lba, (void*)&fat32_header);
ffffffe000202ba8:	0000b597          	auipc	a1,0xb
ffffffe000202bac:	45858593          	addi	a1,a1,1112 # ffffffe00020e000 <fat32_header>
ffffffe000202bb0:	fe843503          	ld	a0,-24(s0)
ffffffe000202bb4:	67e010ef          	jal	ra,ffffffe000204232 <virtio_blk_read_sector>
    if (fat32_header.boot_sector_signature != 0xaa55) {
ffffffe000202bb8:	0000b797          	auipc	a5,0xb
ffffffe000202bbc:	44878793          	addi	a5,a5,1096 # ffffffe00020e000 <fat32_header>
ffffffe000202bc0:	1fe7d783          	lhu	a5,510(a5)
ffffffe000202bc4:	0007871b          	sext.w	a4,a5
ffffffe000202bc8:	67ad                	lui	a5,0xb
ffffffe000202bca:	a5578793          	addi	a5,a5,-1451 # aa55 <PGSIZE+0x9a55>
ffffffe000202bce:	00f70463          	beq	a4,a5,ffffffe000202bd6 <is_fat32+0x3a>
        return 0;
ffffffe000202bd2:	4781                	li	a5,0
ffffffe000202bd4:	a011                	j	ffffffe000202bd8 <is_fat32+0x3c>
    }
    return 1;
ffffffe000202bd6:	4785                	li	a5,1
}
ffffffe000202bd8:	853e                	mv	a0,a5
ffffffe000202bda:	60e2                	ld	ra,24(sp)
ffffffe000202bdc:	6442                	ld	s0,16(sp)
ffffffe000202bde:	6105                	addi	sp,sp,32
ffffffe000202be0:	8082                	ret

ffffffe000202be2 <next_slash>:

int next_slash(const char* path) {  // util function to be used in fat32_open_file
ffffffe000202be2:	7179                	addi	sp,sp,-48
ffffffe000202be4:	f422                	sd	s0,40(sp)
ffffffe000202be6:	1800                	addi	s0,sp,48
ffffffe000202be8:	fca43c23          	sd	a0,-40(s0)
    int i = 0;
ffffffe000202bec:	fe042623          	sw	zero,-20(s0)
    while (path[i] != '\0' && path[i] != '/') {
ffffffe000202bf0:	a031                	j	ffffffe000202bfc <next_slash+0x1a>
        i++;
ffffffe000202bf2:	fec42783          	lw	a5,-20(s0)
ffffffe000202bf6:	2785                	addiw	a5,a5,1
ffffffe000202bf8:	fef42623          	sw	a5,-20(s0)
    while (path[i] != '\0' && path[i] != '/') {
ffffffe000202bfc:	fec42783          	lw	a5,-20(s0)
ffffffe000202c00:	fd843703          	ld	a4,-40(s0)
ffffffe000202c04:	97ba                	add	a5,a5,a4
ffffffe000202c06:	0007c783          	lbu	a5,0(a5)
ffffffe000202c0a:	cf89                	beqz	a5,ffffffe000202c24 <next_slash+0x42>
ffffffe000202c0c:	fec42783          	lw	a5,-20(s0)
ffffffe000202c10:	fd843703          	ld	a4,-40(s0)
ffffffe000202c14:	97ba                	add	a5,a5,a4
ffffffe000202c16:	0007c783          	lbu	a5,0(a5)
ffffffe000202c1a:	873e                	mv	a4,a5
ffffffe000202c1c:	02f00793          	li	a5,47
ffffffe000202c20:	fcf719e3          	bne	a4,a5,ffffffe000202bf2 <next_slash+0x10>
    }
    if (path[i] == '\0') {
ffffffe000202c24:	fec42783          	lw	a5,-20(s0)
ffffffe000202c28:	fd843703          	ld	a4,-40(s0)
ffffffe000202c2c:	97ba                	add	a5,a5,a4
ffffffe000202c2e:	0007c783          	lbu	a5,0(a5)
ffffffe000202c32:	e399                	bnez	a5,ffffffe000202c38 <next_slash+0x56>
        return -1;
ffffffe000202c34:	57fd                	li	a5,-1
ffffffe000202c36:	a019                	j	ffffffe000202c3c <next_slash+0x5a>
    }
    return i;
ffffffe000202c38:	fec42783          	lw	a5,-20(s0)
}
ffffffe000202c3c:	853e                	mv	a0,a5
ffffffe000202c3e:	7422                	ld	s0,40(sp)
ffffffe000202c40:	6145                	addi	sp,sp,48
ffffffe000202c42:	8082                	ret

ffffffe000202c44 <to_upper_case>:

void to_upper_case(char *str) {     // util function to be used in fat32_open_file
ffffffe000202c44:	7179                	addi	sp,sp,-48
ffffffe000202c46:	f422                	sd	s0,40(sp)
ffffffe000202c48:	1800                	addi	s0,sp,48
ffffffe000202c4a:	fca43c23          	sd	a0,-40(s0)
    for (int i = 0; str[i] != '\0'; i++) {
ffffffe000202c4e:	fe042623          	sw	zero,-20(s0)
ffffffe000202c52:	a8b9                	j	ffffffe000202cb0 <to_upper_case+0x6c>
        if (str[i] >= 'a' && str[i] <= 'z') {
ffffffe000202c54:	fec42783          	lw	a5,-20(s0)
ffffffe000202c58:	fd843703          	ld	a4,-40(s0)
ffffffe000202c5c:	97ba                	add	a5,a5,a4
ffffffe000202c5e:	0007c783          	lbu	a5,0(a5)
ffffffe000202c62:	873e                	mv	a4,a5
ffffffe000202c64:	06000793          	li	a5,96
ffffffe000202c68:	02e7ff63          	bgeu	a5,a4,ffffffe000202ca6 <to_upper_case+0x62>
ffffffe000202c6c:	fec42783          	lw	a5,-20(s0)
ffffffe000202c70:	fd843703          	ld	a4,-40(s0)
ffffffe000202c74:	97ba                	add	a5,a5,a4
ffffffe000202c76:	0007c783          	lbu	a5,0(a5)
ffffffe000202c7a:	873e                	mv	a4,a5
ffffffe000202c7c:	07a00793          	li	a5,122
ffffffe000202c80:	02e7e363          	bltu	a5,a4,ffffffe000202ca6 <to_upper_case+0x62>
            str[i] -= 32;
ffffffe000202c84:	fec42783          	lw	a5,-20(s0)
ffffffe000202c88:	fd843703          	ld	a4,-40(s0)
ffffffe000202c8c:	97ba                	add	a5,a5,a4
ffffffe000202c8e:	0007c703          	lbu	a4,0(a5)
ffffffe000202c92:	fec42783          	lw	a5,-20(s0)
ffffffe000202c96:	fd843683          	ld	a3,-40(s0)
ffffffe000202c9a:	97b6                	add	a5,a5,a3
ffffffe000202c9c:	3701                	addiw	a4,a4,-32
ffffffe000202c9e:	0ff77713          	zext.b	a4,a4
ffffffe000202ca2:	00e78023          	sb	a4,0(a5)
    for (int i = 0; str[i] != '\0'; i++) {
ffffffe000202ca6:	fec42783          	lw	a5,-20(s0)
ffffffe000202caa:	2785                	addiw	a5,a5,1
ffffffe000202cac:	fef42623          	sw	a5,-20(s0)
ffffffe000202cb0:	fec42783          	lw	a5,-20(s0)
ffffffe000202cb4:	fd843703          	ld	a4,-40(s0)
ffffffe000202cb8:	97ba                	add	a5,a5,a4
ffffffe000202cba:	0007c783          	lbu	a5,0(a5)
ffffffe000202cbe:	fbd9                	bnez	a5,ffffffe000202c54 <to_upper_case+0x10>
        }
    }
}
ffffffe000202cc0:	0001                	nop
ffffffe000202cc2:	0001                	nop
ffffffe000202cc4:	7422                	ld	s0,40(sp)
ffffffe000202cc6:	6145                	addi	sp,sp,48
ffffffe000202cc8:	8082                	ret

ffffffe000202cca <fat32_open_file>:

struct fat32_file fat32_open_file(const char *path) {
ffffffe000202cca:	d4010113          	addi	sp,sp,-704
ffffffe000202cce:	2a113c23          	sd	ra,696(sp)
ffffffe000202cd2:	2a813823          	sd	s0,688(sp)
ffffffe000202cd6:	2b213423          	sd	s2,680(sp)
ffffffe000202cda:	2b313023          	sd	s3,672(sp)
ffffffe000202cde:	0580                	addi	s0,sp,704
ffffffe000202ce0:	d4a43423          	sd	a0,-696(s0)
    struct fat32_file file;
    int slash1=next_slash(path);
ffffffe000202ce4:	d4843503          	ld	a0,-696(s0)
ffffffe000202ce8:	efbff0ef          	jal	ra,ffffffe000202be2 <next_slash>
ffffffe000202cec:	87aa                	mv	a5,a0
ffffffe000202cee:	fcf42823          	sw	a5,-48(s0)
    if (slash1 == -1) {
ffffffe000202cf2:	fd042783          	lw	a5,-48(s0)
ffffffe000202cf6:	0007871b          	sext.w	a4,a5
ffffffe000202cfa:	57fd                	li	a5,-1
ffffffe000202cfc:	02f71363          	bne	a4,a5,ffffffe000202d22 <fat32_open_file+0x58>
        printk("Invalid path: %s\n", path);
ffffffe000202d00:	d4843583          	ld	a1,-696(s0)
ffffffe000202d04:	00002517          	auipc	a0,0x2
ffffffe000202d08:	7f450513          	addi	a0,a0,2036 # ffffffe0002054f8 <lowerxdigits.0+0x20>
ffffffe000202d0c:	b15ff0ef          	jal	ra,ffffffe000202820 <printk>
        return file;
ffffffe000202d10:	f7043783          	ld	a5,-144(s0)
ffffffe000202d14:	f8f43023          	sd	a5,-128(s0)
ffffffe000202d18:	f7842783          	lw	a5,-136(s0)
ffffffe000202d1c:	f8f42423          	sw	a5,-120(s0)
ffffffe000202d20:	aca9                	j	ffffffe000202f7a <fat32_open_file+0x2b0>
    }
    int slash2=next_slash(path+slash1+1);
ffffffe000202d22:	fd042783          	lw	a5,-48(s0)
ffffffe000202d26:	0785                	addi	a5,a5,1
ffffffe000202d28:	d4843703          	ld	a4,-696(s0)
ffffffe000202d2c:	97ba                	add	a5,a5,a4
ffffffe000202d2e:	853e                	mv	a0,a5
ffffffe000202d30:	eb3ff0ef          	jal	ra,ffffffe000202be2 <next_slash>
ffffffe000202d34:	87aa                	mv	a5,a0
ffffffe000202d36:	fcf42623          	sw	a5,-52(s0)
    if (slash2 == -1) {
ffffffe000202d3a:	fcc42783          	lw	a5,-52(s0)
ffffffe000202d3e:	0007871b          	sext.w	a4,a5
ffffffe000202d42:	57fd                	li	a5,-1
ffffffe000202d44:	02f71363          	bne	a4,a5,ffffffe000202d6a <fat32_open_file+0xa0>
        printk("Invalid path: %s\n", path);
ffffffe000202d48:	d4843583          	ld	a1,-696(s0)
ffffffe000202d4c:	00002517          	auipc	a0,0x2
ffffffe000202d50:	7ac50513          	addi	a0,a0,1964 # ffffffe0002054f8 <lowerxdigits.0+0x20>
ffffffe000202d54:	acdff0ef          	jal	ra,ffffffe000202820 <printk>
        return file;
ffffffe000202d58:	f7043783          	ld	a5,-144(s0)
ffffffe000202d5c:	f8f43023          	sd	a5,-128(s0)
ffffffe000202d60:	f7842783          	lw	a5,-136(s0)
ffffffe000202d64:	f8f42423          	sw	a5,-120(s0)
ffffffe000202d68:	ac09                	j	ffffffe000202f7a <fat32_open_file+0x2b0>
    }
    slash2+=slash1+1;
ffffffe000202d6a:	fd042783          	lw	a5,-48(s0)
ffffffe000202d6e:	2785                	addiw	a5,a5,1
ffffffe000202d70:	2781                	sext.w	a5,a5
ffffffe000202d72:	fcc42703          	lw	a4,-52(s0)
ffffffe000202d76:	9fb9                	addw	a5,a5,a4
ffffffe000202d78:	fcf42623          	sw	a5,-52(s0)
    char name[11];
    memset(name, ' ', 11);
ffffffe000202d7c:	f6040793          	addi	a5,s0,-160
ffffffe000202d80:	462d                	li	a2,11
ffffffe000202d82:	02000593          	li	a1,32
ffffffe000202d86:	853e                	mv	a0,a5
ffffffe000202d88:	b67ff0ef          	jal	ra,ffffffe0002028ee <memset>
    const char* file_name=path+slash2+1;
ffffffe000202d8c:	fcc42783          	lw	a5,-52(s0)
ffffffe000202d90:	0785                	addi	a5,a5,1
ffffffe000202d92:	d4843703          	ld	a4,-696(s0)
ffffffe000202d96:	97ba                	add	a5,a5,a4
ffffffe000202d98:	fcf43023          	sd	a5,-64(s0)
    int len=strlen(file_name);
ffffffe000202d9c:	fc043503          	ld	a0,-64(s0)
ffffffe000202da0:	c6dff0ef          	jal	ra,ffffffe000202a0c <strlen>
ffffffe000202da4:	87aa                	mv	a5,a0
ffffffe000202da6:	faf42e23          	sw	a5,-68(s0)
    int i;
    for(i=0;i<len;i++)
ffffffe000202daa:	fc042e23          	sw	zero,-36(s0)
ffffffe000202dae:	a01d                	j	ffffffe000202dd4 <fat32_open_file+0x10a>
        name[i]=file_name[i];
ffffffe000202db0:	fdc42783          	lw	a5,-36(s0)
ffffffe000202db4:	fc043703          	ld	a4,-64(s0)
ffffffe000202db8:	97ba                	add	a5,a5,a4
ffffffe000202dba:	0007c703          	lbu	a4,0(a5)
ffffffe000202dbe:	fdc42783          	lw	a5,-36(s0)
ffffffe000202dc2:	1781                	addi	a5,a5,-32
ffffffe000202dc4:	97a2                	add	a5,a5,s0
ffffffe000202dc6:	f8e78023          	sb	a4,-128(a5)
    for(i=0;i<len;i++)
ffffffe000202dca:	fdc42783          	lw	a5,-36(s0)
ffffffe000202dce:	2785                	addiw	a5,a5,1
ffffffe000202dd0:	fcf42e23          	sw	a5,-36(s0)
ffffffe000202dd4:	fdc42783          	lw	a5,-36(s0)
ffffffe000202dd8:	873e                	mv	a4,a5
ffffffe000202dda:	fbc42783          	lw	a5,-68(s0)
ffffffe000202dde:	2701                	sext.w	a4,a4
ffffffe000202de0:	2781                	sext.w	a5,a5
ffffffe000202de2:	fcf747e3          	blt	a4,a5,ffffffe000202db0 <fat32_open_file+0xe6>
    to_upper_case(name);
ffffffe000202de6:	f6040793          	addi	a5,s0,-160
ffffffe000202dea:	853e                	mv	a0,a5
ffffffe000202dec:	e59ff0ef          	jal	ra,ffffffe000202c44 <to_upper_case>
    
    // 根目录簇
    uint32_t cluster=fat32_header.root_clus;
ffffffe000202df0:	0000b797          	auipc	a5,0xb
ffffffe000202df4:	21078793          	addi	a5,a5,528 # ffffffe00020e000 <fat32_header>
ffffffe000202df8:	57dc                	lw	a5,44(a5)
ffffffe000202dfa:	fcf42c23          	sw	a5,-40(s0)
    uint8_t sector_buffer[VIRTIO_BLK_SECTOR_SIZE];

    while (1) {
        uint64_t sector=cluster_to_sector(cluster);
ffffffe000202dfe:	fd846783          	lwu	a5,-40(s0)
ffffffe000202e02:	853e                	mv	a0,a5
ffffffe000202e04:	c41ff0ef          	jal	ra,ffffffe000202a44 <cluster_to_sector>
ffffffe000202e08:	faa43823          	sd	a0,-80(s0)
        // 遍历簇中每个扇区
        for(i=0;i<fat32_volume.sec_per_cluster;i++){
ffffffe000202e0c:	fc042e23          	sw	zero,-36(s0)
ffffffe000202e10:	a239                	j	ffffffe000202f1e <fat32_open_file+0x254>
            virtio_blk_read_sector(sector+i, sector_buffer);
ffffffe000202e12:	fdc42703          	lw	a4,-36(s0)
ffffffe000202e16:	fb043783          	ld	a5,-80(s0)
ffffffe000202e1a:	97ba                	add	a5,a5,a4
ffffffe000202e1c:	d6040713          	addi	a4,s0,-672
ffffffe000202e20:	85ba                	mv	a1,a4
ffffffe000202e22:	853e                	mv	a0,a5
ffffffe000202e24:	40e010ef          	jal	ra,ffffffe000204232 <virtio_blk_read_sector>
            struct fat32_dir_entry* dir_entry=(struct fat32_dir_entry*)sector_buffer;
ffffffe000202e28:	d6040793          	addi	a5,s0,-672
ffffffe000202e2c:	faf43023          	sd	a5,-96(s0)
            uint64_t entries_per_sector=VIRTIO_BLK_SECTOR_SIZE/sizeof(struct fat32_dir_entry);
ffffffe000202e30:	47c1                	li	a5,16
ffffffe000202e32:	f8f43c23          	sd	a5,-104(s0)
            // 遍历每个目录项
            for(int index=0;index<entries_per_sector;index++)
ffffffe000202e36:	fc042a23          	sw	zero,-44(s0)
ffffffe000202e3a:	a0f9                	j	ffffffe000202f08 <fat32_open_file+0x23e>
            {
                struct fat32_dir_entry* entry=dir_entry+index;
ffffffe000202e3c:	fd442783          	lw	a5,-44(s0)
ffffffe000202e40:	0796                	slli	a5,a5,0x5
ffffffe000202e42:	fa043703          	ld	a4,-96(s0)
ffffffe000202e46:	97ba                	add	a5,a5,a4
ffffffe000202e48:	f8f43823          	sd	a5,-112(s0)
                // 已遍历所有目录，未找到文件
                if(entry->name[0]==0)
ffffffe000202e4c:	f9043783          	ld	a5,-112(s0)
ffffffe000202e50:	0007c783          	lbu	a5,0(a5)
ffffffe000202e54:	e385                	bnez	a5,ffffffe000202e74 <fat32_open_file+0x1aa>
                {
                    file.cluster = 0;
ffffffe000202e56:	f6042823          	sw	zero,-144(s0)
                    file.dir.cluster = 0;
ffffffe000202e5a:	f6042a23          	sw	zero,-140(s0)
                    file.dir.index = 0;
ffffffe000202e5e:	f6042c23          	sw	zero,-136(s0)
                    return file;
ffffffe000202e62:	f7043783          	ld	a5,-144(s0)
ffffffe000202e66:	f8f43023          	sd	a5,-128(s0)
ffffffe000202e6a:	f7842783          	lw	a5,-136(s0)
ffffffe000202e6e:	f8f42423          	sw	a5,-120(s0)
ffffffe000202e72:	a221                	j	ffffffe000202f7a <fat32_open_file+0x2b0>
                }
                char entry_name[11];
                memcpy(entry_name,entry->name,11);
ffffffe000202e74:	f9043703          	ld	a4,-112(s0)
ffffffe000202e78:	d5040793          	addi	a5,s0,-688
ffffffe000202e7c:	462d                	li	a2,11
ffffffe000202e7e:	85ba                	mv	a1,a4
ffffffe000202e80:	853e                	mv	a0,a5
ffffffe000202e82:	ac7ff0ef          	jal	ra,ffffffe000202948 <memcpy>
                if(memcmp(entry_name,name,11)==0){
ffffffe000202e86:	f6040713          	addi	a4,s0,-160
ffffffe000202e8a:	d5040793          	addi	a5,s0,-688
ffffffe000202e8e:	462d                	li	a2,11
ffffffe000202e90:	85ba                	mv	a1,a4
ffffffe000202e92:	853e                	mv	a0,a5
ffffffe000202e94:	b13ff0ef          	jal	ra,ffffffe0002029a6 <memcmp>
ffffffe000202e98:	87aa                	mv	a5,a0
ffffffe000202e9a:	e3b5                	bnez	a5,ffffffe000202efe <fat32_open_file+0x234>
                    file.cluster = (entry->starthi << 16) | entry->startlow;
ffffffe000202e9c:	f9043783          	ld	a5,-112(s0)
ffffffe000202ea0:	0147d783          	lhu	a5,20(a5)
ffffffe000202ea4:	2781                	sext.w	a5,a5
ffffffe000202ea6:	0107979b          	slliw	a5,a5,0x10
ffffffe000202eaa:	0007871b          	sext.w	a4,a5
ffffffe000202eae:	f9043783          	ld	a5,-112(s0)
ffffffe000202eb2:	01a7d783          	lhu	a5,26(a5)
ffffffe000202eb6:	2781                	sext.w	a5,a5
ffffffe000202eb8:	8fd9                	or	a5,a5,a4
ffffffe000202eba:	2781                	sext.w	a5,a5
ffffffe000202ebc:	2781                	sext.w	a5,a5
ffffffe000202ebe:	f6f42823          	sw	a5,-144(s0)
                    file.dir.cluster = cluster;
ffffffe000202ec2:	fd842783          	lw	a5,-40(s0)
ffffffe000202ec6:	f6f42a23          	sw	a5,-140(s0)
                    file.dir.index = index+i*entries_per_sector;
ffffffe000202eca:	fdc42783          	lw	a5,-36(s0)
ffffffe000202ece:	0007871b          	sext.w	a4,a5
ffffffe000202ed2:	f9843783          	ld	a5,-104(s0)
ffffffe000202ed6:	2781                	sext.w	a5,a5
ffffffe000202ed8:	02f707bb          	mulw	a5,a4,a5
ffffffe000202edc:	0007871b          	sext.w	a4,a5
ffffffe000202ee0:	fd442783          	lw	a5,-44(s0)
ffffffe000202ee4:	9fb9                	addw	a5,a5,a4
ffffffe000202ee6:	2781                	sext.w	a5,a5
ffffffe000202ee8:	f6f42c23          	sw	a5,-136(s0)
                    return file;
ffffffe000202eec:	f7043783          	ld	a5,-144(s0)
ffffffe000202ef0:	f8f43023          	sd	a5,-128(s0)
ffffffe000202ef4:	f7842783          	lw	a5,-136(s0)
ffffffe000202ef8:	f8f42423          	sw	a5,-120(s0)
ffffffe000202efc:	a8bd                	j	ffffffe000202f7a <fat32_open_file+0x2b0>
            for(int index=0;index<entries_per_sector;index++)
ffffffe000202efe:	fd442783          	lw	a5,-44(s0)
ffffffe000202f02:	2785                	addiw	a5,a5,1
ffffffe000202f04:	fcf42a23          	sw	a5,-44(s0)
ffffffe000202f08:	fd442783          	lw	a5,-44(s0)
ffffffe000202f0c:	f9843703          	ld	a4,-104(s0)
ffffffe000202f10:	f2e7e6e3          	bltu	a5,a4,ffffffe000202e3c <fat32_open_file+0x172>
        for(i=0;i<fat32_volume.sec_per_cluster;i++){
ffffffe000202f14:	fdc42783          	lw	a5,-36(s0)
ffffffe000202f18:	2785                	addiw	a5,a5,1
ffffffe000202f1a:	fcf42e23          	sw	a5,-36(s0)
ffffffe000202f1e:	fdc42703          	lw	a4,-36(s0)
ffffffe000202f22:	0000b797          	auipc	a5,0xb
ffffffe000202f26:	2de78793          	addi	a5,a5,734 # ffffffe00020e200 <fat32_volume>
ffffffe000202f2a:	6b9c                	ld	a5,16(a5)
ffffffe000202f2c:	eef763e3          	bltu	a4,a5,ffffffe000202e12 <fat32_open_file+0x148>
                }
            }
        }
        // 获取下一个簇
        uint32_t next=next_cluster(cluster);
ffffffe000202f30:	fd846783          	lwu	a5,-40(s0)
ffffffe000202f34:	853e                	mv	a0,a5
ffffffe000202f36:	b43ff0ef          	jal	ra,ffffffe000202a78 <next_cluster>
ffffffe000202f3a:	87aa                	mv	a5,a0
ffffffe000202f3c:	faf42623          	sw	a5,-84(s0)
        if(next==0x0FFFFFF8) {
ffffffe000202f40:	fac42783          	lw	a5,-84(s0)
ffffffe000202f44:	0007871b          	sext.w	a4,a5
ffffffe000202f48:	100007b7          	lui	a5,0x10000
ffffffe000202f4c:	17e1                	addi	a5,a5,-8 # ffffff8 <PHY_SIZE+0x7fffff8>
ffffffe000202f4e:	02f71163          	bne	a4,a5,ffffffe000202f70 <fat32_open_file+0x2a6>
            // 已到达目录末尾
            file.cluster = 0;
ffffffe000202f52:	f6042823          	sw	zero,-144(s0)
            file.dir.cluster = 0;
ffffffe000202f56:	f6042a23          	sw	zero,-140(s0)
            file.dir.index = 0;
ffffffe000202f5a:	f6042c23          	sw	zero,-136(s0)
            return file;
ffffffe000202f5e:	f7043783          	ld	a5,-144(s0)
ffffffe000202f62:	f8f43023          	sd	a5,-128(s0)
ffffffe000202f66:	f7842783          	lw	a5,-136(s0)
ffffffe000202f6a:	f8f42423          	sw	a5,-120(s0)
ffffffe000202f6e:	a031                	j	ffffffe000202f7a <fat32_open_file+0x2b0>
        }
        cluster=next;
ffffffe000202f70:	fac42783          	lw	a5,-84(s0)
ffffffe000202f74:	fcf42c23          	sw	a5,-40(s0)
    while (1) {
ffffffe000202f78:	b559                	j	ffffffe000202dfe <fat32_open_file+0x134>
    }
}
ffffffe000202f7a:	4781                	li	a5,0
ffffffe000202f7c:	f8046683          	lwu	a3,-128(s0)
ffffffe000202f80:	577d                	li	a4,-1
ffffffe000202f82:	9301                	srli	a4,a4,0x20
ffffffe000202f84:	8f75                	and	a4,a4,a3
ffffffe000202f86:	56fd                	li	a3,-1
ffffffe000202f88:	1682                	slli	a3,a3,0x20
ffffffe000202f8a:	8ff5                	and	a5,a5,a3
ffffffe000202f8c:	8fd9                	or	a5,a5,a4
ffffffe000202f8e:	f8446703          	lwu	a4,-124(s0)
ffffffe000202f92:	1702                	slli	a4,a4,0x20
ffffffe000202f94:	56fd                	li	a3,-1
ffffffe000202f96:	9281                	srli	a3,a3,0x20
ffffffe000202f98:	8ff5                	and	a5,a5,a3
ffffffe000202f9a:	8fd9                	or	a5,a5,a4
ffffffe000202f9c:	4701                	li	a4,0
ffffffe000202f9e:	f8846603          	lwu	a2,-120(s0)
ffffffe000202fa2:	56fd                	li	a3,-1
ffffffe000202fa4:	9281                	srli	a3,a3,0x20
ffffffe000202fa6:	8ef1                	and	a3,a3,a2
ffffffe000202fa8:	567d                	li	a2,-1
ffffffe000202faa:	1602                	slli	a2,a2,0x20
ffffffe000202fac:	8f71                	and	a4,a4,a2
ffffffe000202fae:	8f55                	or	a4,a4,a3
ffffffe000202fb0:	893e                	mv	s2,a5
ffffffe000202fb2:	89ba                	mv	s3,a4
ffffffe000202fb4:	874a                	mv	a4,s2
ffffffe000202fb6:	87ce                	mv	a5,s3
ffffffe000202fb8:	853a                	mv	a0,a4
ffffffe000202fba:	85be                	mv	a1,a5
ffffffe000202fbc:	2b813083          	ld	ra,696(sp)
ffffffe000202fc0:	2b013403          	ld	s0,688(sp)
ffffffe000202fc4:	2a813903          	ld	s2,680(sp)
ffffffe000202fc8:	2a013983          	ld	s3,672(sp)
ffffffe000202fcc:	2c010113          	addi	sp,sp,704
ffffffe000202fd0:	8082                	ret

ffffffe000202fd2 <fat32_lseek>:

int64_t fat32_lseek(struct file* file, int64_t offset, uint64_t whence) {
ffffffe000202fd2:	d8010113          	addi	sp,sp,-640
ffffffe000202fd6:	26113c23          	sd	ra,632(sp)
ffffffe000202fda:	26813823          	sd	s0,624(sp)
ffffffe000202fde:	0500                	addi	s0,sp,640
ffffffe000202fe0:	d8a43c23          	sd	a0,-616(s0)
ffffffe000202fe4:	d8b43823          	sd	a1,-624(s0)
ffffffe000202fe8:	d8c43423          	sd	a2,-632(s0)
    int64_t ofs=0;
ffffffe000202fec:	fe043423          	sd	zero,-24(s0)

    // 获取目录项以获取文件大小
    uint32_t dir_cluster = file->fat32_file.dir.cluster;
ffffffe000202ff0:	d9843783          	ld	a5,-616(s0)
ffffffe000202ff4:	4f9c                	lw	a5,24(a5)
ffffffe000202ff6:	fef42223          	sw	a5,-28(s0)
    uint32_t dir_index = file->fat32_file.dir.index;
ffffffe000202ffa:	d9843783          	ld	a5,-616(s0)
ffffffe000202ffe:	4fdc                	lw	a5,28(a5)
ffffffe000203000:	fef42023          	sw	a5,-32(s0)
    uint8_t sector_buffer[VIRTIO_BLK_SECTOR_SIZE];
    struct fat32_dir_entry dir_entry;
    
    // 计算目录项所在的扇区
    int entries_per_sector = VIRTIO_BLK_SECTOR_SIZE / sizeof(struct fat32_dir_entry);
ffffffe000203004:	47c1                	li	a5,16
ffffffe000203006:	fcf42e23          	sw	a5,-36(s0)
    uint32_t sector_offset = dir_index / entries_per_sector;
ffffffe00020300a:	fdc42783          	lw	a5,-36(s0)
ffffffe00020300e:	fe042703          	lw	a4,-32(s0)
ffffffe000203012:	02f757bb          	divuw	a5,a4,a5
ffffffe000203016:	fcf42c23          	sw	a5,-40(s0)
    uint32_t entry_offset = dir_index % entries_per_sector;
ffffffe00020301a:	fdc42783          	lw	a5,-36(s0)
ffffffe00020301e:	fe042703          	lw	a4,-32(s0)
ffffffe000203022:	02f777bb          	remuw	a5,a4,a5
ffffffe000203026:	fcf42a23          	sw	a5,-44(s0)
    uint64_t dir_sector = cluster_to_sector(dir_cluster) + sector_offset;
ffffffe00020302a:	fe446783          	lwu	a5,-28(s0)
ffffffe00020302e:	853e                	mv	a0,a5
ffffffe000203030:	a15ff0ef          	jal	ra,ffffffe000202a44 <cluster_to_sector>
ffffffe000203034:	872a                	mv	a4,a0
ffffffe000203036:	fd846783          	lwu	a5,-40(s0)
ffffffe00020303a:	97ba                	add	a5,a5,a4
ffffffe00020303c:	fcf43423          	sd	a5,-56(s0)

    // 读取包含目录项的扇区
    virtio_blk_read_sector(dir_sector, sector_buffer);
ffffffe000203040:	dc040793          	addi	a5,s0,-576
ffffffe000203044:	85be                	mv	a1,a5
ffffffe000203046:	fc843503          	ld	a0,-56(s0)
ffffffe00020304a:	1e8010ef          	jal	ra,ffffffe000204232 <virtio_blk_read_sector>
    struct fat32_dir_entry* entries = (struct fat32_dir_entry*)sector_buffer;
ffffffe00020304e:	dc040793          	addi	a5,s0,-576
ffffffe000203052:	fcf43023          	sd	a5,-64(s0)
    dir_entry = entries[entry_offset];
ffffffe000203056:	fd446783          	lwu	a5,-44(s0)
ffffffe00020305a:	0796                	slli	a5,a5,0x5
ffffffe00020305c:	fc043703          	ld	a4,-64(s0)
ffffffe000203060:	97ba                	add	a5,a5,a4
ffffffe000203062:	4398                	lw	a4,0(a5)
ffffffe000203064:	88ba                	mv	a7,a4
ffffffe000203066:	43d8                	lw	a4,4(a5)
ffffffe000203068:	883a                	mv	a6,a4
ffffffe00020306a:	4798                	lw	a4,8(a5)
ffffffe00020306c:	853a                	mv	a0,a4
ffffffe00020306e:	47d8                	lw	a4,12(a5)
ffffffe000203070:	85ba                	mv	a1,a4
ffffffe000203072:	4b98                	lw	a4,16(a5)
ffffffe000203074:	863a                	mv	a2,a4
ffffffe000203076:	4bd8                	lw	a4,20(a5)
ffffffe000203078:	86ba                	mv	a3,a4
ffffffe00020307a:	4f98                	lw	a4,24(a5)
ffffffe00020307c:	4fdc                	lw	a5,28(a5)
ffffffe00020307e:	db142023          	sw	a7,-608(s0)
ffffffe000203082:	db042223          	sw	a6,-604(s0)
ffffffe000203086:	daa42423          	sw	a0,-600(s0)
ffffffe00020308a:	dab42623          	sw	a1,-596(s0)
ffffffe00020308e:	dac42823          	sw	a2,-592(s0)
ffffffe000203092:	dad42a23          	sw	a3,-588(s0)
ffffffe000203096:	dae42c23          	sw	a4,-584(s0)
ffffffe00020309a:	daf42e23          	sw	a5,-580(s0)

    if (whence == SEEK_SET) {
ffffffe00020309e:	d8843783          	ld	a5,-632(s0)
ffffffe0002030a2:	e791                	bnez	a5,ffffffe0002030ae <fat32_lseek+0xdc>
        ofs=offset;
ffffffe0002030a4:	d9043783          	ld	a5,-624(s0)
ffffffe0002030a8:	fef43423          	sd	a5,-24(s0)
ffffffe0002030ac:	a0a9                	j	ffffffe0002030f6 <fat32_lseek+0x124>
    } else if (whence == SEEK_CUR) {
ffffffe0002030ae:	d8843703          	ld	a4,-632(s0)
ffffffe0002030b2:	4785                	li	a5,1
ffffffe0002030b4:	00f71b63          	bne	a4,a5,ffffffe0002030ca <fat32_lseek+0xf8>
        ofs=file->cfo+offset;
ffffffe0002030b8:	d9843783          	ld	a5,-616(s0)
ffffffe0002030bc:	679c                	ld	a5,8(a5)
ffffffe0002030be:	d9043703          	ld	a4,-624(s0)
ffffffe0002030c2:	97ba                	add	a5,a5,a4
ffffffe0002030c4:	fef43423          	sd	a5,-24(s0)
ffffffe0002030c8:	a03d                	j	ffffffe0002030f6 <fat32_lseek+0x124>
    } else if (whence == SEEK_END) {
ffffffe0002030ca:	d8843703          	ld	a4,-632(s0)
ffffffe0002030ce:	4789                	li	a5,2
ffffffe0002030d0:	00f71c63          	bne	a4,a5,ffffffe0002030e8 <fat32_lseek+0x116>
        ofs=dir_entry.size+offset;
ffffffe0002030d4:	dbc42783          	lw	a5,-580(s0)
ffffffe0002030d8:	1782                	slli	a5,a5,0x20
ffffffe0002030da:	9381                	srli	a5,a5,0x20
ffffffe0002030dc:	d9043703          	ld	a4,-624(s0)
ffffffe0002030e0:	97ba                	add	a5,a5,a4
ffffffe0002030e2:	fef43423          	sd	a5,-24(s0)
ffffffe0002030e6:	a801                	j	ffffffe0002030f6 <fat32_lseek+0x124>
    } else {
        printk("fat32_lseek: whence not implemented\n");
ffffffe0002030e8:	00002517          	auipc	a0,0x2
ffffffe0002030ec:	42850513          	addi	a0,a0,1064 # ffffffe000205510 <lowerxdigits.0+0x38>
ffffffe0002030f0:	f30ff0ef          	jal	ra,ffffffe000202820 <printk>
        while (1);
ffffffe0002030f4:	a001                	j	ffffffe0002030f4 <fat32_lseek+0x122>
    }

    if(ofs<0||ofs>dir_entry.size)
ffffffe0002030f6:	fe843783          	ld	a5,-24(s0)
ffffffe0002030fa:	0007ca63          	bltz	a5,ffffffe00020310e <fat32_lseek+0x13c>
ffffffe0002030fe:	dbc42783          	lw	a5,-580(s0)
ffffffe000203102:	1782                	slli	a5,a5,0x20
ffffffe000203104:	9381                	srli	a5,a5,0x20
ffffffe000203106:	fe843703          	ld	a4,-24(s0)
ffffffe00020310a:	02e7d363          	bge	a5,a4,ffffffe000203130 <fat32_lseek+0x15e>
    {
        Err("fat32_lseek: ofs out of range\n");
ffffffe00020310e:	00002697          	auipc	a3,0x2
ffffffe000203112:	4ca68693          	addi	a3,a3,1226 # ffffffe0002055d8 <__func__.1>
ffffffe000203116:	0b100613          	li	a2,177
ffffffe00020311a:	00002597          	auipc	a1,0x2
ffffffe00020311e:	41e58593          	addi	a1,a1,1054 # ffffffe000205538 <lowerxdigits.0+0x60>
ffffffe000203122:	00002517          	auipc	a0,0x2
ffffffe000203126:	41e50513          	addi	a0,a0,1054 # ffffffe000205540 <lowerxdigits.0+0x68>
ffffffe00020312a:	ef6ff0ef          	jal	ra,ffffffe000202820 <printk>
ffffffe00020312e:	a001                	j	ffffffe00020312e <fat32_lseek+0x15c>
        while (1);
    }
    file->cfo=ofs;
ffffffe000203130:	d9843783          	ld	a5,-616(s0)
ffffffe000203134:	fe843703          	ld	a4,-24(s0)
ffffffe000203138:	e798                	sd	a4,8(a5)
    return file->cfo;
ffffffe00020313a:	d9843783          	ld	a5,-616(s0)
ffffffe00020313e:	679c                	ld	a5,8(a5)
}
ffffffe000203140:	853e                	mv	a0,a5
ffffffe000203142:	27813083          	ld	ra,632(sp)
ffffffe000203146:	27013403          	ld	s0,624(sp)
ffffffe00020314a:	28010113          	addi	sp,sp,640
ffffffe00020314e:	8082                	ret

ffffffe000203150 <fat32_table_sector_of_cluster>:

uint64_t fat32_table_sector_of_cluster(uint32_t cluster) {
ffffffe000203150:	1101                	addi	sp,sp,-32
ffffffe000203152:	ec22                	sd	s0,24(sp)
ffffffe000203154:	1000                	addi	s0,sp,32
ffffffe000203156:	87aa                	mv	a5,a0
ffffffe000203158:	fef42623          	sw	a5,-20(s0)
    return fat32_volume.first_fat_sec + cluster / (VIRTIO_BLK_SECTOR_SIZE / sizeof(uint32_t));
ffffffe00020315c:	0000b797          	auipc	a5,0xb
ffffffe000203160:	0a478793          	addi	a5,a5,164 # ffffffe00020e200 <fat32_volume>
ffffffe000203164:	6798                	ld	a4,8(a5)
ffffffe000203166:	fec42783          	lw	a5,-20(s0)
ffffffe00020316a:	0077d79b          	srliw	a5,a5,0x7
ffffffe00020316e:	2781                	sext.w	a5,a5
ffffffe000203170:	1782                	slli	a5,a5,0x20
ffffffe000203172:	9381                	srli	a5,a5,0x20
ffffffe000203174:	97ba                	add	a5,a5,a4
}
ffffffe000203176:	853e                	mv	a0,a5
ffffffe000203178:	6462                	ld	s0,24(sp)
ffffffe00020317a:	6105                	addi	sp,sp,32
ffffffe00020317c:	8082                	ret

ffffffe00020317e <fat32_read>:

int64_t fat32_read(struct file* file, void* buf, uint64_t len) {
ffffffe00020317e:	b3010113          	addi	sp,sp,-1232
ffffffe000203182:	4c113423          	sd	ra,1224(sp)
ffffffe000203186:	4c813023          	sd	s0,1216(sp)
ffffffe00020318a:	4d010413          	addi	s0,sp,1232
ffffffe00020318e:	b4a43423          	sd	a0,-1208(s0)
ffffffe000203192:	b4b43023          	sd	a1,-1216(s0)
ffffffe000203196:	b2c43c23          	sd	a2,-1224(s0)
    // 获取目录项以读取文件大小
    uint32_t dir_cluster = file->fat32_file.dir.cluster;
ffffffe00020319a:	b4843783          	ld	a5,-1208(s0)
ffffffe00020319e:	4f9c                	lw	a5,24(a5)
ffffffe0002031a0:	fcf42623          	sw	a5,-52(s0)
    uint32_t dir_index = file->fat32_file.dir.index;
ffffffe0002031a4:	b4843783          	ld	a5,-1208(s0)
ffffffe0002031a8:	4fdc                	lw	a5,28(a5)
ffffffe0002031aa:	fcf42423          	sw	a5,-56(s0)
    uint8_t sector_buffer[VIRTIO_BLK_SECTOR_SIZE];
    struct fat32_dir_entry dir_entry;

    // 计算目录项所在的扇区
    int entries_per_sector = VIRTIO_BLK_SECTOR_SIZE / sizeof(struct fat32_dir_entry);
ffffffe0002031ae:	47c1                	li	a5,16
ffffffe0002031b0:	fcf42223          	sw	a5,-60(s0)
    uint32_t sector_offset = dir_index / entries_per_sector;
ffffffe0002031b4:	fc442783          	lw	a5,-60(s0)
ffffffe0002031b8:	fc842703          	lw	a4,-56(s0)
ffffffe0002031bc:	02f757bb          	divuw	a5,a4,a5
ffffffe0002031c0:	fcf42023          	sw	a5,-64(s0)
    uint32_t entry_offset = dir_index % entries_per_sector;
ffffffe0002031c4:	fc442783          	lw	a5,-60(s0)
ffffffe0002031c8:	fc842703          	lw	a4,-56(s0)
ffffffe0002031cc:	02f777bb          	remuw	a5,a4,a5
ffffffe0002031d0:	faf42e23          	sw	a5,-68(s0)
    uint64_t dir_sector = cluster_to_sector(dir_cluster) + sector_offset;
ffffffe0002031d4:	fcc46783          	lwu	a5,-52(s0)
ffffffe0002031d8:	853e                	mv	a0,a5
ffffffe0002031da:	86bff0ef          	jal	ra,ffffffe000202a44 <cluster_to_sector>
ffffffe0002031de:	872a                	mv	a4,a0
ffffffe0002031e0:	fc046783          	lwu	a5,-64(s0)
ffffffe0002031e4:	97ba                	add	a5,a5,a4
ffffffe0002031e6:	faf43823          	sd	a5,-80(s0)

    // 读取包含目录项的扇区
    virtio_blk_read_sector(dir_sector, sector_buffer);
ffffffe0002031ea:	d7040793          	addi	a5,s0,-656
ffffffe0002031ee:	85be                	mv	a1,a5
ffffffe0002031f0:	fb043503          	ld	a0,-80(s0)
ffffffe0002031f4:	03e010ef          	jal	ra,ffffffe000204232 <virtio_blk_read_sector>
    struct fat32_dir_entry* entries = (struct fat32_dir_entry*)sector_buffer;
ffffffe0002031f8:	d7040793          	addi	a5,s0,-656
ffffffe0002031fc:	faf43423          	sd	a5,-88(s0)
    dir_entry = entries[entry_offset];
ffffffe000203200:	fbc46783          	lwu	a5,-68(s0)
ffffffe000203204:	0796                	slli	a5,a5,0x5
ffffffe000203206:	fa843703          	ld	a4,-88(s0)
ffffffe00020320a:	97ba                	add	a5,a5,a4
ffffffe00020320c:	4398                	lw	a4,0(a5)
ffffffe00020320e:	88ba                	mv	a7,a4
ffffffe000203210:	43d8                	lw	a4,4(a5)
ffffffe000203212:	883a                	mv	a6,a4
ffffffe000203214:	4798                	lw	a4,8(a5)
ffffffe000203216:	853a                	mv	a0,a4
ffffffe000203218:	47d8                	lw	a4,12(a5)
ffffffe00020321a:	85ba                	mv	a1,a4
ffffffe00020321c:	4b98                	lw	a4,16(a5)
ffffffe00020321e:	863a                	mv	a2,a4
ffffffe000203220:	4bd8                	lw	a4,20(a5)
ffffffe000203222:	86ba                	mv	a3,a4
ffffffe000203224:	4f98                	lw	a4,24(a5)
ffffffe000203226:	4fdc                	lw	a5,28(a5)
ffffffe000203228:	d5142823          	sw	a7,-688(s0)
ffffffe00020322c:	d5042a23          	sw	a6,-684(s0)
ffffffe000203230:	d4a42c23          	sw	a0,-680(s0)
ffffffe000203234:	d4b42e23          	sw	a1,-676(s0)
ffffffe000203238:	d6c42023          	sw	a2,-672(s0)
ffffffe00020323c:	d6d42223          	sw	a3,-668(s0)
ffffffe000203240:	d6e42423          	sw	a4,-664(s0)
ffffffe000203244:	d6f42623          	sw	a5,-660(s0)
    // 已达到文件末尾
    if(file->cfo>=dir_entry.size)
ffffffe000203248:	b4843783          	ld	a5,-1208(s0)
ffffffe00020324c:	6798                	ld	a4,8(a5)
ffffffe00020324e:	d6c42783          	lw	a5,-660(s0)
ffffffe000203252:	1782                	slli	a5,a5,0x20
ffffffe000203254:	9381                	srli	a5,a5,0x20
ffffffe000203256:	00f74463          	blt	a4,a5,ffffffe00020325e <fat32_read+0xe0>
    {
        return 0;
ffffffe00020325a:	4781                	li	a5,0
ffffffe00020325c:	a265                	j	ffffffe000203404 <fat32_read+0x286>
    }

    uint64_t bytes_read=len;
ffffffe00020325e:	b3843783          	ld	a5,-1224(s0)
ffffffe000203262:	fef43423          	sd	a5,-24(s0)
    // 检查越界
    if(bytes_read>dir_entry.size-file->cfo)
ffffffe000203266:	d6c42783          	lw	a5,-660(s0)
ffffffe00020326a:	02079713          	slli	a4,a5,0x20
ffffffe00020326e:	9301                	srli	a4,a4,0x20
ffffffe000203270:	b4843783          	ld	a5,-1208(s0)
ffffffe000203274:	679c                	ld	a5,8(a5)
ffffffe000203276:	40f707b3          	sub	a5,a4,a5
ffffffe00020327a:	873e                	mv	a4,a5
ffffffe00020327c:	fe843783          	ld	a5,-24(s0)
ffffffe000203280:	00f77e63          	bgeu	a4,a5,ffffffe00020329c <fat32_read+0x11e>
    {
        bytes_read=dir_entry.size-file->cfo;
ffffffe000203284:	d6c42783          	lw	a5,-660(s0)
ffffffe000203288:	02079713          	slli	a4,a5,0x20
ffffffe00020328c:	9301                	srli	a4,a4,0x20
ffffffe00020328e:	b4843783          	ld	a5,-1208(s0)
ffffffe000203292:	679c                	ld	a5,8(a5)
ffffffe000203294:	40f707b3          	sub	a5,a4,a5
ffffffe000203298:	fef43423          	sd	a5,-24(s0)
    }

    int64_t bytes_readed=0;
ffffffe00020329c:	fe043023          	sd	zero,-32(s0)
    int64_t current_ofs=file->cfo;
ffffffe0002032a0:	b4843783          	ld	a5,-1208(s0)
ffffffe0002032a4:	679c                	ld	a5,8(a5)
ffffffe0002032a6:	fcf43c23          	sd	a5,-40(s0)
    int32_t current_cluster=file->fat32_file.cluster;
ffffffe0002032aa:	b4843783          	ld	a5,-1208(s0)
ffffffe0002032ae:	4bdc                	lw	a5,20(a5)
ffffffe0002032b0:	faf42223          	sw	a5,-92(s0)

    // 开始读取文件
    while(bytes_read>0)
ffffffe0002032b4:	aa0d                	j	ffffffe0002033e6 <fat32_read+0x268>
    {
        // 计算当前簇偏移量
        uint64_t cluster_sz=fat32_volume.sec_per_cluster*VIRTIO_BLK_SECTOR_SIZE;
ffffffe0002032b6:	0000b797          	auipc	a5,0xb
ffffffe0002032ba:	f4a78793          	addi	a5,a5,-182 # ffffffe00020e200 <fat32_volume>
ffffffe0002032be:	6b9c                	ld	a5,16(a5)
ffffffe0002032c0:	07a6                	slli	a5,a5,0x9
ffffffe0002032c2:	f8f43c23          	sd	a5,-104(s0)
        uint64_t cluster_index=current_ofs/cluster_sz;
ffffffe0002032c6:	fd843703          	ld	a4,-40(s0)
ffffffe0002032ca:	f9843783          	ld	a5,-104(s0)
ffffffe0002032ce:	02f757b3          	divu	a5,a4,a5
ffffffe0002032d2:	f8f43823          	sd	a5,-112(s0)
        uint32_t cluster_ofs=current_ofs%cluster_sz;
ffffffe0002032d6:	fd843703          	ld	a4,-40(s0)
ffffffe0002032da:	f9843783          	ld	a5,-104(s0)
ffffffe0002032de:	02f777b3          	remu	a5,a4,a5
ffffffe0002032e2:	f8f42623          	sw	a5,-116(s0)

        // 定位目标簇
        uint32_t tmp_cluster=file->fat32_file.cluster;
ffffffe0002032e6:	b4843783          	ld	a5,-1208(s0)
ffffffe0002032ea:	4bdc                	lw	a5,20(a5)
ffffffe0002032ec:	fcf42a23          	sw	a5,-44(s0)
        for(int i=0;i<cluster_index;i++)
ffffffe0002032f0:	fc042823          	sw	zero,-48(s0)
ffffffe0002032f4:	a815                	j	ffffffe000203328 <fat32_read+0x1aa>
        {
            tmp_cluster=next_cluster(tmp_cluster);
ffffffe0002032f6:	fd446783          	lwu	a5,-44(s0)
ffffffe0002032fa:	853e                	mv	a0,a5
ffffffe0002032fc:	f7cff0ef          	jal	ra,ffffffe000202a78 <next_cluster>
ffffffe000203300:	87aa                	mv	a5,a0
ffffffe000203302:	fcf42a23          	sw	a5,-44(s0)
            // 已到达文件末尾
            if(tmp_cluster==0x0FFFFFF8)
ffffffe000203306:	fd442783          	lw	a5,-44(s0)
ffffffe00020330a:	0007871b          	sext.w	a4,a5
ffffffe00020330e:	100007b7          	lui	a5,0x10000
ffffffe000203312:	17e1                	addi	a5,a5,-8 # ffffff8 <PHY_SIZE+0x7fffff8>
ffffffe000203314:	00f71563          	bne	a4,a5,ffffffe00020331e <fat32_read+0x1a0>
            {
                return bytes_readed;
ffffffe000203318:	fe043783          	ld	a5,-32(s0)
ffffffe00020331c:	a0e5                	j	ffffffe000203404 <fat32_read+0x286>
        for(int i=0;i<cluster_index;i++)
ffffffe00020331e:	fd042783          	lw	a5,-48(s0)
ffffffe000203322:	2785                	addiw	a5,a5,1
ffffffe000203324:	fcf42823          	sw	a5,-48(s0)
ffffffe000203328:	fd042783          	lw	a5,-48(s0)
ffffffe00020332c:	f9043703          	ld	a4,-112(s0)
ffffffe000203330:	fce7e3e3          	bltu	a5,a4,ffffffe0002032f6 <fat32_read+0x178>
            }
        }
        current_cluster=tmp_cluster;
ffffffe000203334:	fd442783          	lw	a5,-44(s0)
ffffffe000203338:	faf42223          	sw	a5,-92(s0)
        
        // 计算目标扇区
        uint64_t sector_num=cluster_to_sector(current_cluster);
ffffffe00020333c:	fa442783          	lw	a5,-92(s0)
ffffffe000203340:	853e                	mv	a0,a5
ffffffe000203342:	f02ff0ef          	jal	ra,ffffffe000202a44 <cluster_to_sector>
ffffffe000203346:	f8a43023          	sd	a0,-128(s0)
        uint8_t sector_buffer[VIRTIO_BLK_SECTOR_SIZE];
        // 目标扇区偏移量
        uint32_t sector_index=cluster_ofs/VIRTIO_BLK_SECTOR_SIZE;
ffffffe00020334a:	f8c42783          	lw	a5,-116(s0)
ffffffe00020334e:	0097d79b          	srliw	a5,a5,0x9
ffffffe000203352:	f6f42e23          	sw	a5,-132(s0)
        // 目标扇区内偏移量
        uint32_t sector_ofs=cluster_ofs%VIRTIO_BLK_SECTOR_SIZE;
ffffffe000203356:	f8c42783          	lw	a5,-116(s0)
ffffffe00020335a:	1ff7f793          	andi	a5,a5,511
ffffffe00020335e:	f6f42c23          	sw	a5,-136(s0)
        // 读取目标扇区
        virtio_blk_read_sector(sector_num+sector_index, sector_buffer);
ffffffe000203362:	f7c46703          	lwu	a4,-132(s0)
ffffffe000203366:	f8043783          	ld	a5,-128(s0)
ffffffe00020336a:	97ba                	add	a5,a5,a4
ffffffe00020336c:	b5040713          	addi	a4,s0,-1200
ffffffe000203370:	85ba                	mv	a1,a4
ffffffe000203372:	853e                	mv	a0,a5
ffffffe000203374:	6bf000ef          	jal	ra,ffffffe000204232 <virtio_blk_read_sector>
        // 复制字节数计算
        uint64_t copy_len=(VIRTIO_BLK_SECTOR_SIZE-sector_ofs<bytes_read)?VIRTIO_BLK_SECTOR_SIZE-sector_ofs:bytes_read;
ffffffe000203378:	20000793          	li	a5,512
ffffffe00020337c:	f7842703          	lw	a4,-136(s0)
ffffffe000203380:	9f99                	subw	a5,a5,a4
ffffffe000203382:	2781                	sext.w	a5,a5
ffffffe000203384:	02079713          	slli	a4,a5,0x20
ffffffe000203388:	9301                	srli	a4,a4,0x20
ffffffe00020338a:	fe843783          	ld	a5,-24(s0)
ffffffe00020338e:	00f77363          	bgeu	a4,a5,ffffffe000203394 <fat32_read+0x216>
ffffffe000203392:	87ba                	mv	a5,a4
ffffffe000203394:	f6f43823          	sd	a5,-144(s0)
        // 复制字节
        // memcpy((uint8_t*)buf+bytes_readed,sector_buffer+sector_ofs,copy_len);
        memcpy(buf+bytes_readed,sector_buffer+sector_ofs,copy_len);
ffffffe000203398:	fe043783          	ld	a5,-32(s0)
ffffffe00020339c:	b4043703          	ld	a4,-1216(s0)
ffffffe0002033a0:	00f706b3          	add	a3,a4,a5
ffffffe0002033a4:	f7846783          	lwu	a5,-136(s0)
ffffffe0002033a8:	b5040713          	addi	a4,s0,-1200
ffffffe0002033ac:	97ba                	add	a5,a5,a4
ffffffe0002033ae:	f7043603          	ld	a2,-144(s0)
ffffffe0002033b2:	85be                	mv	a1,a5
ffffffe0002033b4:	8536                	mv	a0,a3
ffffffe0002033b6:	d92ff0ef          	jal	ra,ffffffe000202948 <memcpy>
        bytes_readed+=copy_len;
ffffffe0002033ba:	fe043703          	ld	a4,-32(s0)
ffffffe0002033be:	f7043783          	ld	a5,-144(s0)
ffffffe0002033c2:	97ba                	add	a5,a5,a4
ffffffe0002033c4:	fef43023          	sd	a5,-32(s0)
        current_ofs+=copy_len;
ffffffe0002033c8:	fd843703          	ld	a4,-40(s0)
ffffffe0002033cc:	f7043783          	ld	a5,-144(s0)
ffffffe0002033d0:	97ba                	add	a5,a5,a4
ffffffe0002033d2:	fcf43c23          	sd	a5,-40(s0)
        bytes_read-=copy_len;
ffffffe0002033d6:	fe843703          	ld	a4,-24(s0)
ffffffe0002033da:	f7043783          	ld	a5,-144(s0)
ffffffe0002033de:	40f707b3          	sub	a5,a4,a5
ffffffe0002033e2:	fef43423          	sd	a5,-24(s0)
    while(bytes_read>0)
ffffffe0002033e6:	fe843783          	ld	a5,-24(s0)
ffffffe0002033ea:	ec0796e3          	bnez	a5,ffffffe0002032b6 <fat32_read+0x138>
    }

    file->cfo+=bytes_readed;
ffffffe0002033ee:	b4843783          	ld	a5,-1208(s0)
ffffffe0002033f2:	6798                	ld	a4,8(a5)
ffffffe0002033f4:	fe043783          	ld	a5,-32(s0)
ffffffe0002033f8:	973e                	add	a4,a4,a5
ffffffe0002033fa:	b4843783          	ld	a5,-1208(s0)
ffffffe0002033fe:	e798                	sd	a4,8(a5)
    return bytes_readed;
ffffffe000203400:	fe043783          	ld	a5,-32(s0)
}
ffffffe000203404:	853e                	mv	a0,a5
ffffffe000203406:	4c813083          	ld	ra,1224(sp)
ffffffe00020340a:	4c013403          	ld	s0,1216(sp)
ffffffe00020340e:	4d010113          	addi	sp,sp,1232
ffffffe000203412:	8082                	ret

ffffffe000203414 <fat32_write>:


int64_t fat32_write(struct file* file, const void* buf, uint64_t len) {
ffffffe000203414:	d4010113          	addi	sp,sp,-704
ffffffe000203418:	2a113c23          	sd	ra,696(sp)
ffffffe00020341c:	2a813823          	sd	s0,688(sp)
ffffffe000203420:	0580                	addi	s0,sp,704
ffffffe000203422:	d4a43c23          	sd	a0,-680(s0)
ffffffe000203426:	d4b43823          	sd	a1,-688(s0)
ffffffe00020342a:	d4c43423          	sd	a2,-696(s0)
    // 获取目录项以读取文件大小
    uint32_t dir_cluster = file->fat32_file.dir.cluster;
ffffffe00020342e:	d5843783          	ld	a5,-680(s0)
ffffffe000203432:	4f9c                	lw	a5,24(a5)
ffffffe000203434:	fcf42a23          	sw	a5,-44(s0)
    uint32_t dir_index = file->fat32_file.dir.index;
ffffffe000203438:	d5843783          	ld	a5,-680(s0)
ffffffe00020343c:	4fdc                	lw	a5,28(a5)
ffffffe00020343e:	fcf42823          	sw	a5,-48(s0)
    uint8_t sector_buffer[VIRTIO_BLK_SECTOR_SIZE];
    struct fat32_dir_entry dir_entry;

    // 计算目录项所在的扇区
    int entries_per_sector = VIRTIO_BLK_SECTOR_SIZE / sizeof(struct fat32_dir_entry);
ffffffe000203442:	47c1                	li	a5,16
ffffffe000203444:	fcf42623          	sw	a5,-52(s0)
    uint32_t sector_offset = dir_index / entries_per_sector;
ffffffe000203448:	fcc42783          	lw	a5,-52(s0)
ffffffe00020344c:	fd042703          	lw	a4,-48(s0)
ffffffe000203450:	02f757bb          	divuw	a5,a4,a5
ffffffe000203454:	fcf42423          	sw	a5,-56(s0)
    uint32_t entry_offset = dir_index % entries_per_sector;
ffffffe000203458:	fcc42783          	lw	a5,-52(s0)
ffffffe00020345c:	fd042703          	lw	a4,-48(s0)
ffffffe000203460:	02f777bb          	remuw	a5,a4,a5
ffffffe000203464:	fcf42223          	sw	a5,-60(s0)
    uint64_t dir_sector = cluster_to_sector(dir_cluster) + sector_offset;
ffffffe000203468:	fd446783          	lwu	a5,-44(s0)
ffffffe00020346c:	853e                	mv	a0,a5
ffffffe00020346e:	dd6ff0ef          	jal	ra,ffffffe000202a44 <cluster_to_sector>
ffffffe000203472:	872a                	mv	a4,a0
ffffffe000203474:	fc846783          	lwu	a5,-56(s0)
ffffffe000203478:	97ba                	add	a5,a5,a4
ffffffe00020347a:	faf43c23          	sd	a5,-72(s0)

    // 读取包含目录项的扇区
    virtio_blk_read_sector(dir_sector, sector_buffer);
ffffffe00020347e:	d8040793          	addi	a5,s0,-640
ffffffe000203482:	85be                	mv	a1,a5
ffffffe000203484:	fb843503          	ld	a0,-72(s0)
ffffffe000203488:	5ab000ef          	jal	ra,ffffffe000204232 <virtio_blk_read_sector>
    struct fat32_dir_entry* entries = (struct fat32_dir_entry*)sector_buffer;
ffffffe00020348c:	d8040793          	addi	a5,s0,-640
ffffffe000203490:	faf43823          	sd	a5,-80(s0)
    dir_entry = entries[entry_offset];
ffffffe000203494:	fc446783          	lwu	a5,-60(s0)
ffffffe000203498:	0796                	slli	a5,a5,0x5
ffffffe00020349a:	fb043703          	ld	a4,-80(s0)
ffffffe00020349e:	97ba                	add	a5,a5,a4
ffffffe0002034a0:	4398                	lw	a4,0(a5)
ffffffe0002034a2:	88ba                	mv	a7,a4
ffffffe0002034a4:	43d8                	lw	a4,4(a5)
ffffffe0002034a6:	883a                	mv	a6,a4
ffffffe0002034a8:	4798                	lw	a4,8(a5)
ffffffe0002034aa:	853a                	mv	a0,a4
ffffffe0002034ac:	47d8                	lw	a4,12(a5)
ffffffe0002034ae:	85ba                	mv	a1,a4
ffffffe0002034b0:	4b98                	lw	a4,16(a5)
ffffffe0002034b2:	863a                	mv	a2,a4
ffffffe0002034b4:	4bd8                	lw	a4,20(a5)
ffffffe0002034b6:	86ba                	mv	a3,a4
ffffffe0002034b8:	4f98                	lw	a4,24(a5)
ffffffe0002034ba:	4fdc                	lw	a5,28(a5)
ffffffe0002034bc:	d7142023          	sw	a7,-672(s0)
ffffffe0002034c0:	d7042223          	sw	a6,-668(s0)
ffffffe0002034c4:	d6a42423          	sw	a0,-664(s0)
ffffffe0002034c8:	d6b42623          	sw	a1,-660(s0)
ffffffe0002034cc:	d6c42823          	sw	a2,-656(s0)
ffffffe0002034d0:	d6d42a23          	sw	a3,-652(s0)
ffffffe0002034d4:	d6e42c23          	sw	a4,-648(s0)
ffffffe0002034d8:	d6f42e23          	sw	a5,-644(s0)

    // 检查越界
    if(file->cfo+len>dir_entry.size)
ffffffe0002034dc:	d5843783          	ld	a5,-680(s0)
ffffffe0002034e0:	679c                	ld	a5,8(a5)
ffffffe0002034e2:	873e                	mv	a4,a5
ffffffe0002034e4:	d4843783          	ld	a5,-696(s0)
ffffffe0002034e8:	973e                	add	a4,a4,a5
ffffffe0002034ea:	d7c42783          	lw	a5,-644(s0)
ffffffe0002034ee:	1782                	slli	a5,a5,0x20
ffffffe0002034f0:	9381                	srli	a5,a5,0x20
ffffffe0002034f2:	02e7f363          	bgeu	a5,a4,ffffffe000203518 <fat32_write+0x104>
    {
        Err("fat32_write: write out of range\n");
ffffffe0002034f6:	00002697          	auipc	a3,0x2
ffffffe0002034fa:	0f268693          	addi	a3,a3,242 # ffffffe0002055e8 <__func__.0>
ffffffe0002034fe:	12000613          	li	a2,288
ffffffe000203502:	00002597          	auipc	a1,0x2
ffffffe000203506:	03658593          	addi	a1,a1,54 # ffffffe000205538 <lowerxdigits.0+0x60>
ffffffe00020350a:	00002517          	auipc	a0,0x2
ffffffe00020350e:	06e50513          	addi	a0,a0,110 # ffffffe000205578 <lowerxdigits.0+0xa0>
ffffffe000203512:	b0eff0ef          	jal	ra,ffffffe000202820 <printk>
ffffffe000203516:	a001                	j	ffffffe000203516 <fat32_write+0x102>
        return -1;
    }

    uint64_t bytes_written=0;
ffffffe000203518:	fe043423          	sd	zero,-24(s0)
    int64_t current_ofs=file->cfo;
ffffffe00020351c:	d5843783          	ld	a5,-680(s0)
ffffffe000203520:	679c                	ld	a5,8(a5)
ffffffe000203522:	fef43023          	sd	a5,-32(s0)
    int32_t current_cluster=file->fat32_file.cluster;
ffffffe000203526:	d5843783          	ld	a5,-680(s0)
ffffffe00020352a:	4bdc                	lw	a5,20(a5)
ffffffe00020352c:	fcf42e23          	sw	a5,-36(s0)
    uint64_t cluster_sz=fat32_volume.sec_per_cluster*VIRTIO_BLK_SECTOR_SIZE;
ffffffe000203530:	0000b797          	auipc	a5,0xb
ffffffe000203534:	cd078793          	addi	a5,a5,-816 # ffffffe00020e200 <fat32_volume>
ffffffe000203538:	6b9c                	ld	a5,16(a5)
ffffffe00020353a:	07a6                	slli	a5,a5,0x9
ffffffe00020353c:	faf43423          	sd	a5,-88(s0)
    uint64_t cluster_index=file->cfo/cluster_sz;
ffffffe000203540:	d5843783          	ld	a5,-680(s0)
ffffffe000203544:	679c                	ld	a5,8(a5)
ffffffe000203546:	873e                	mv	a4,a5
ffffffe000203548:	fa843783          	ld	a5,-88(s0)
ffffffe00020354c:	02f757b3          	divu	a5,a4,a5
ffffffe000203550:	faf43023          	sd	a5,-96(s0)
    // 定位目标簇
    for(int i=0;i<cluster_index;i++)
ffffffe000203554:	fc042c23          	sw	zero,-40(s0)
ffffffe000203558:	a889                	j	ffffffe0002035aa <fat32_write+0x196>
    {
        current_cluster=next_cluster(current_cluster);
ffffffe00020355a:	fdc42783          	lw	a5,-36(s0)
ffffffe00020355e:	853e                	mv	a0,a5
ffffffe000203560:	d18ff0ef          	jal	ra,ffffffe000202a78 <next_cluster>
ffffffe000203564:	87aa                	mv	a5,a0
ffffffe000203566:	2781                	sext.w	a5,a5
ffffffe000203568:	fcf42e23          	sw	a5,-36(s0)
        // 已到达文件末尾
        if(current_cluster==0x0FFFFFF8)
ffffffe00020356c:	fdc42783          	lw	a5,-36(s0)
ffffffe000203570:	0007871b          	sext.w	a4,a5
ffffffe000203574:	100007b7          	lui	a5,0x10000
ffffffe000203578:	17e1                	addi	a5,a5,-8 # ffffff8 <PHY_SIZE+0x7fffff8>
ffffffe00020357a:	02f71363          	bne	a4,a5,ffffffe0002035a0 <fat32_write+0x18c>
        {
            Err("Invalid cluster\n");
ffffffe00020357e:	00002697          	auipc	a3,0x2
ffffffe000203582:	06a68693          	addi	a3,a3,106 # ffffffe0002055e8 <__func__.0>
ffffffe000203586:	13000613          	li	a2,304
ffffffe00020358a:	00002597          	auipc	a1,0x2
ffffffe00020358e:	fae58593          	addi	a1,a1,-82 # ffffffe000205538 <lowerxdigits.0+0x60>
ffffffe000203592:	00002517          	auipc	a0,0x2
ffffffe000203596:	01e50513          	addi	a0,a0,30 # ffffffe0002055b0 <lowerxdigits.0+0xd8>
ffffffe00020359a:	a86ff0ef          	jal	ra,ffffffe000202820 <printk>
ffffffe00020359e:	a001                	j	ffffffe00020359e <fat32_write+0x18a>
    for(int i=0;i<cluster_index;i++)
ffffffe0002035a0:	fd842783          	lw	a5,-40(s0)
ffffffe0002035a4:	2785                	addiw	a5,a5,1
ffffffe0002035a6:	fcf42c23          	sw	a5,-40(s0)
ffffffe0002035aa:	fd842783          	lw	a5,-40(s0)
ffffffe0002035ae:	fa043703          	ld	a4,-96(s0)
ffffffe0002035b2:	fae7e4e3          	bltu	a5,a4,ffffffe00020355a <fat32_write+0x146>
            return -1;
        }
    }
    // 开始写入文件
    while(len>0)
ffffffe0002035b6:	a2a9                	j	ffffffe000203700 <fat32_write+0x2ec>
    {
        // 计算当前扇区偏移量
        uint64_t cluster_ofs=file->cfo%cluster_sz;
ffffffe0002035b8:	d5843783          	ld	a5,-680(s0)
ffffffe0002035bc:	679c                	ld	a5,8(a5)
ffffffe0002035be:	873e                	mv	a4,a5
ffffffe0002035c0:	fa843783          	ld	a5,-88(s0)
ffffffe0002035c4:	02f777b3          	remu	a5,a4,a5
ffffffe0002035c8:	f8f43c23          	sd	a5,-104(s0)
        uint32_t sector_index=cluster_ofs/VIRTIO_BLK_SECTOR_SIZE;
ffffffe0002035cc:	f9843783          	ld	a5,-104(s0)
ffffffe0002035d0:	83a5                	srli	a5,a5,0x9
ffffffe0002035d2:	f8f42a23          	sw	a5,-108(s0)
        uint32_t sector_ofs=cluster_ofs%VIRTIO_BLK_SECTOR_SIZE;
ffffffe0002035d6:	f9843783          	ld	a5,-104(s0)
ffffffe0002035da:	2781                	sext.w	a5,a5
ffffffe0002035dc:	1ff7f793          	andi	a5,a5,511
ffffffe0002035e0:	f8f42823          	sw	a5,-112(s0)

        // 计算目标扇区
        uint64_t sector_num=cluster_to_sector(current_cluster)+sector_index;
ffffffe0002035e4:	fdc42783          	lw	a5,-36(s0)
ffffffe0002035e8:	853e                	mv	a0,a5
ffffffe0002035ea:	c5aff0ef          	jal	ra,ffffffe000202a44 <cluster_to_sector>
ffffffe0002035ee:	872a                	mv	a4,a0
ffffffe0002035f0:	f9446783          	lwu	a5,-108(s0)
ffffffe0002035f4:	97ba                	add	a5,a5,a4
ffffffe0002035f6:	f8f43423          	sd	a5,-120(s0)
        virtio_blk_read_sector(sector_num, sector_buffer);
ffffffe0002035fa:	d8040793          	addi	a5,s0,-640
ffffffe0002035fe:	85be                	mv	a1,a5
ffffffe000203600:	f8843503          	ld	a0,-120(s0)
ffffffe000203604:	42f000ef          	jal	ra,ffffffe000204232 <virtio_blk_read_sector>
        // 复制字节数计算
        uint64_t copy_len=(VIRTIO_BLK_SECTOR_SIZE-sector_ofs<len)?VIRTIO_BLK_SECTOR_SIZE-sector_ofs:len;
ffffffe000203608:	20000793          	li	a5,512
ffffffe00020360c:	f9042703          	lw	a4,-112(s0)
ffffffe000203610:	9f99                	subw	a5,a5,a4
ffffffe000203612:	2781                	sext.w	a5,a5
ffffffe000203614:	02079713          	slli	a4,a5,0x20
ffffffe000203618:	9301                	srli	a4,a4,0x20
ffffffe00020361a:	d4843783          	ld	a5,-696(s0)
ffffffe00020361e:	00f77363          	bgeu	a4,a5,ffffffe000203624 <fat32_write+0x210>
ffffffe000203622:	87ba                	mv	a5,a4
ffffffe000203624:	f8f43023          	sd	a5,-128(s0)
        // 复制字节
        memcpy(sector_buffer+sector_ofs,buf+bytes_written,copy_len);
ffffffe000203628:	f9046783          	lwu	a5,-112(s0)
ffffffe00020362c:	d8040713          	addi	a4,s0,-640
ffffffe000203630:	00f706b3          	add	a3,a4,a5
ffffffe000203634:	d5043703          	ld	a4,-688(s0)
ffffffe000203638:	fe843783          	ld	a5,-24(s0)
ffffffe00020363c:	97ba                	add	a5,a5,a4
ffffffe00020363e:	f8043603          	ld	a2,-128(s0)
ffffffe000203642:	85be                	mv	a1,a5
ffffffe000203644:	8536                	mv	a0,a3
ffffffe000203646:	b02ff0ef          	jal	ra,ffffffe000202948 <memcpy>
        virtio_blk_write_sector(sector_num, sector_buffer);
ffffffe00020364a:	d8040793          	addi	a5,s0,-640
ffffffe00020364e:	85be                	mv	a1,a5
ffffffe000203650:	f8843503          	ld	a0,-120(s0)
ffffffe000203654:	439000ef          	jal	ra,ffffffe00020428c <virtio_blk_write_sector>

        bytes_written+=copy_len;
ffffffe000203658:	fe843703          	ld	a4,-24(s0)
ffffffe00020365c:	f8043783          	ld	a5,-128(s0)
ffffffe000203660:	97ba                	add	a5,a5,a4
ffffffe000203662:	fef43423          	sd	a5,-24(s0)
        current_ofs+=copy_len;
ffffffe000203666:	fe043703          	ld	a4,-32(s0)
ffffffe00020366a:	f8043783          	ld	a5,-128(s0)
ffffffe00020366e:	97ba                	add	a5,a5,a4
ffffffe000203670:	fef43023          	sd	a5,-32(s0)
        len-=copy_len;
ffffffe000203674:	d4843703          	ld	a4,-696(s0)
ffffffe000203678:	f8043783          	ld	a5,-128(s0)
ffffffe00020367c:	40f707b3          	sub	a5,a4,a5
ffffffe000203680:	d4f43423          	sd	a5,-696(s0)

        // 如果扇区写满,定位下一扇区
        if(sector_ofs+copy_len==VIRTIO_BLK_SECTOR_SIZE)
ffffffe000203684:	f9046703          	lwu	a4,-112(s0)
ffffffe000203688:	f8043783          	ld	a5,-128(s0)
ffffffe00020368c:	973e                	add	a4,a4,a5
ffffffe00020368e:	20000793          	li	a5,512
ffffffe000203692:	06f71763          	bne	a4,a5,ffffffe000203700 <fat32_write+0x2ec>
        {
            sector_index++;
ffffffe000203696:	f9442783          	lw	a5,-108(s0)
ffffffe00020369a:	2785                	addiw	a5,a5,1
ffffffe00020369c:	f8f42a23          	sw	a5,-108(s0)
            sector_ofs=0;
ffffffe0002036a0:	f8042823          	sw	zero,-112(s0)
            // 定位下一簇
            if(sector_index>=fat32_volume.sec_per_cluster)
ffffffe0002036a4:	f9446703          	lwu	a4,-108(s0)
ffffffe0002036a8:	0000b797          	auipc	a5,0xb
ffffffe0002036ac:	b5878793          	addi	a5,a5,-1192 # ffffffe00020e200 <fat32_volume>
ffffffe0002036b0:	6b9c                	ld	a5,16(a5)
ffffffe0002036b2:	04f76763          	bltu	a4,a5,ffffffe000203700 <fat32_write+0x2ec>
            {
                current_cluster=next_cluster(current_cluster);
ffffffe0002036b6:	fdc42783          	lw	a5,-36(s0)
ffffffe0002036ba:	853e                	mv	a0,a5
ffffffe0002036bc:	bbcff0ef          	jal	ra,ffffffe000202a78 <next_cluster>
ffffffe0002036c0:	87aa                	mv	a5,a0
ffffffe0002036c2:	2781                	sext.w	a5,a5
ffffffe0002036c4:	fcf42e23          	sw	a5,-36(s0)
                // 已到达文件末尾
                if(current_cluster==0x0FFFFFF8)
ffffffe0002036c8:	fdc42783          	lw	a5,-36(s0)
ffffffe0002036cc:	0007871b          	sext.w	a4,a5
ffffffe0002036d0:	100007b7          	lui	a5,0x10000
ffffffe0002036d4:	17e1                	addi	a5,a5,-8 # ffffff8 <PHY_SIZE+0x7fffff8>
ffffffe0002036d6:	02f71363          	bne	a4,a5,ffffffe0002036fc <fat32_write+0x2e8>
                {
                    Err("Invalid cluster\n");
ffffffe0002036da:	00002697          	auipc	a3,0x2
ffffffe0002036de:	f0e68693          	addi	a3,a3,-242 # ffffffe0002055e8 <__func__.0>
ffffffe0002036e2:	15500613          	li	a2,341
ffffffe0002036e6:	00002597          	auipc	a1,0x2
ffffffe0002036ea:	e5258593          	addi	a1,a1,-430 # ffffffe000205538 <lowerxdigits.0+0x60>
ffffffe0002036ee:	00002517          	auipc	a0,0x2
ffffffe0002036f2:	ec250513          	addi	a0,a0,-318 # ffffffe0002055b0 <lowerxdigits.0+0xd8>
ffffffe0002036f6:	92aff0ef          	jal	ra,ffffffe000202820 <printk>
ffffffe0002036fa:	a001                	j	ffffffe0002036fa <fat32_write+0x2e6>
                    return -1;
                }
                sector_index=0;
ffffffe0002036fc:	f8042a23          	sw	zero,-108(s0)
    while(len>0)
ffffffe000203700:	d4843783          	ld	a5,-696(s0)
ffffffe000203704:	ea079ae3          	bnez	a5,ffffffe0002035b8 <fat32_write+0x1a4>
            }
        }
    }

    file->cfo+=bytes_written;
ffffffe000203708:	d5843783          	ld	a5,-680(s0)
ffffffe00020370c:	679c                	ld	a5,8(a5)
ffffffe00020370e:	873e                	mv	a4,a5
ffffffe000203710:	fe843783          	ld	a5,-24(s0)
ffffffe000203714:	97ba                	add	a5,a5,a4
ffffffe000203716:	873e                	mv	a4,a5
ffffffe000203718:	d5843783          	ld	a5,-680(s0)
ffffffe00020371c:	e798                	sd	a4,8(a5)
    return bytes_written;
ffffffe00020371e:	fe843783          	ld	a5,-24(s0)
ffffffe000203722:	853e                	mv	a0,a5
ffffffe000203724:	2b813083          	ld	ra,696(sp)
ffffffe000203728:	2b013403          	ld	s0,688(sp)
ffffffe00020372c:	2c010113          	addi	sp,sp,704
ffffffe000203730:	8082                	ret

ffffffe000203732 <file_init>:
#include "mm.h"
#include "string.h"
#include "printk.h"
#include "fat32.h"

struct files_struct *file_init() {
ffffffe000203732:	1101                	addi	sp,sp,-32
ffffffe000203734:	ec06                	sd	ra,24(sp)
ffffffe000203736:	e822                	sd	s0,16(sp)
ffffffe000203738:	1000                	addi	s0,sp,32
    // todo: alloc pages for files_struct, and initialize stdin, stdout, stderr
    int pages = sizeof(struct files_struct) / PGSIZE + 1;
ffffffe00020373a:	4785                	li	a5,1
ffffffe00020373c:	fef42423          	sw	a5,-24(s0)
    struct files_struct *ret = alloc_pages(pages);
ffffffe000203740:	fe842783          	lw	a5,-24(s0)
ffffffe000203744:	853e                	mv	a0,a5
ffffffe000203746:	f83fc0ef          	jal	ra,ffffffe0002006c8 <alloc_pages>
ffffffe00020374a:	fea43023          	sd	a0,-32(s0)
    //赋值stdin
    ret->fd_array[0].opened = 1;
ffffffe00020374e:	fe043783          	ld	a5,-32(s0)
ffffffe000203752:	4705                	li	a4,1
ffffffe000203754:	c398                	sw	a4,0(a5)
    ret->fd_array[0].perms = FILE_READABLE;
ffffffe000203756:	fe043783          	ld	a5,-32(s0)
ffffffe00020375a:	4705                	li	a4,1
ffffffe00020375c:	c3d8                	sw	a4,4(a5)
    ret->fd_array[0].cfo = 0;
ffffffe00020375e:	fe043783          	ld	a5,-32(s0)
ffffffe000203762:	0007b423          	sd	zero,8(a5)
    ret->fd_array[0].lseek = NULL;
ffffffe000203766:	fe043783          	ld	a5,-32(s0)
ffffffe00020376a:	0207b023          	sd	zero,32(a5)
    ret->fd_array[0].write = NULL;
ffffffe00020376e:	fe043783          	ld	a5,-32(s0)
ffffffe000203772:	0207b423          	sd	zero,40(a5)
    ret->fd_array[0].read =  stdin_read;
ffffffe000203776:	fe043783          	ld	a5,-32(s0)
ffffffe00020377a:	00000717          	auipc	a4,0x0
ffffffe00020377e:	39c70713          	addi	a4,a4,924 # ffffffe000203b16 <stdin_read>
ffffffe000203782:	fb98                	sd	a4,48(a5)
    //赋值stdout
    ret->fd_array[1].opened = 1;
ffffffe000203784:	fe043783          	ld	a5,-32(s0)
ffffffe000203788:	4705                	li	a4,1
ffffffe00020378a:	08e7a423          	sw	a4,136(a5)
    ret->fd_array[1].perms = FILE_WRITABLE;
ffffffe00020378e:	fe043783          	ld	a5,-32(s0)
ffffffe000203792:	4709                	li	a4,2
ffffffe000203794:	08e7a623          	sw	a4,140(a5)
    ret->fd_array[1].cfo = 0;
ffffffe000203798:	fe043783          	ld	a5,-32(s0)
ffffffe00020379c:	0807b823          	sd	zero,144(a5)
    ret->fd_array[1].lseek = NULL;
ffffffe0002037a0:	fe043783          	ld	a5,-32(s0)
ffffffe0002037a4:	0a07b423          	sd	zero,168(a5)
    ret->fd_array[1].write = stdout_write;
ffffffe0002037a8:	fe043783          	ld	a5,-32(s0)
ffffffe0002037ac:	00000717          	auipc	a4,0x0
ffffffe0002037b0:	3c870713          	addi	a4,a4,968 # ffffffe000203b74 <stdout_write>
ffffffe0002037b4:	fbd8                	sd	a4,176(a5)
    ret->fd_array[1].read =  NULL;
ffffffe0002037b6:	fe043783          	ld	a5,-32(s0)
ffffffe0002037ba:	0a07bc23          	sd	zero,184(a5)
    //赋值stderr
    ret->fd_array[2].opened = 1;
ffffffe0002037be:	fe043783          	ld	a5,-32(s0)
ffffffe0002037c2:	4705                	li	a4,1
ffffffe0002037c4:	10e7a823          	sw	a4,272(a5)
    ret->fd_array[2].perms = FILE_WRITABLE;
ffffffe0002037c8:	fe043783          	ld	a5,-32(s0)
ffffffe0002037cc:	4709                	li	a4,2
ffffffe0002037ce:	10e7aa23          	sw	a4,276(a5)
    ret->fd_array[2].cfo = 0;
ffffffe0002037d2:	fe043783          	ld	a5,-32(s0)
ffffffe0002037d6:	1007bc23          	sd	zero,280(a5)
    ret->fd_array[2].lseek = NULL;
ffffffe0002037da:	fe043783          	ld	a5,-32(s0)
ffffffe0002037de:	1207b823          	sd	zero,304(a5)
    ret->fd_array[2].write = stderr_write;
ffffffe0002037e2:	fe043783          	ld	a5,-32(s0)
ffffffe0002037e6:	00000717          	auipc	a4,0x0
ffffffe0002037ea:	45270713          	addi	a4,a4,1106 # ffffffe000203c38 <stderr_write>
ffffffe0002037ee:	12e7bc23          	sd	a4,312(a5)
    ret->fd_array[2].read =  NULL;
ffffffe0002037f2:	fe043783          	ld	a5,-32(s0)
ffffffe0002037f6:	1407b023          	sd	zero,320(a5)
    for(int i=3;i<MAX_FILE_NUMBER;i++)
ffffffe0002037fa:	478d                	li	a5,3
ffffffe0002037fc:	fef42623          	sw	a5,-20(s0)
ffffffe000203800:	a00d                	j	ffffffe000203822 <file_init+0xf0>
        ret->fd_array[i].opened = 0;
ffffffe000203802:	fe043683          	ld	a3,-32(s0)
ffffffe000203806:	fec42703          	lw	a4,-20(s0)
ffffffe00020380a:	87ba                	mv	a5,a4
ffffffe00020380c:	0792                	slli	a5,a5,0x4
ffffffe00020380e:	97ba                	add	a5,a5,a4
ffffffe000203810:	078e                	slli	a5,a5,0x3
ffffffe000203812:	97b6                	add	a5,a5,a3
ffffffe000203814:	0007a023          	sw	zero,0(a5)
    for(int i=3;i<MAX_FILE_NUMBER;i++)
ffffffe000203818:	fec42783          	lw	a5,-20(s0)
ffffffe00020381c:	2785                	addiw	a5,a5,1
ffffffe00020381e:	fef42623          	sw	a5,-20(s0)
ffffffe000203822:	fec42783          	lw	a5,-20(s0)
ffffffe000203826:	0007871b          	sext.w	a4,a5
ffffffe00020382a:	47bd                	li	a5,15
ffffffe00020382c:	fce7dbe3          	bge	a5,a4,ffffffe000203802 <file_init+0xd0>
    return ret;
ffffffe000203830:	fe043783          	ld	a5,-32(s0)
}
ffffffe000203834:	853e                	mv	a0,a5
ffffffe000203836:	60e2                	ld	ra,24(sp)
ffffffe000203838:	6442                	ld	s0,16(sp)
ffffffe00020383a:	6105                	addi	sp,sp,32
ffffffe00020383c:	8082                	ret

ffffffe00020383e <get_fs_type>:

uint32_t get_fs_type(const char *filename) {
ffffffe00020383e:	7179                	addi	sp,sp,-48
ffffffe000203840:	f406                	sd	ra,40(sp)
ffffffe000203842:	f022                	sd	s0,32(sp)
ffffffe000203844:	1800                	addi	s0,sp,48
ffffffe000203846:	fca43c23          	sd	a0,-40(s0)
    uint32_t ret;
    if (memcmp(filename, "/fat32/", 7) == 0) {
ffffffe00020384a:	461d                	li	a2,7
ffffffe00020384c:	00002597          	auipc	a1,0x2
ffffffe000203850:	dac58593          	addi	a1,a1,-596 # ffffffe0002055f8 <__func__.0+0x10>
ffffffe000203854:	fd843503          	ld	a0,-40(s0)
ffffffe000203858:	94eff0ef          	jal	ra,ffffffe0002029a6 <memcmp>
ffffffe00020385c:	87aa                	mv	a5,a0
ffffffe00020385e:	e789                	bnez	a5,ffffffe000203868 <get_fs_type+0x2a>
        ret = FS_TYPE_FAT32;
ffffffe000203860:	4785                	li	a5,1
ffffffe000203862:	fef42623          	sw	a5,-20(s0)
ffffffe000203866:	a01d                	j	ffffffe00020388c <get_fs_type+0x4e>
    } else if (memcmp(filename, "/ext2/", 6) == 0) {
ffffffe000203868:	4619                	li	a2,6
ffffffe00020386a:	00002597          	auipc	a1,0x2
ffffffe00020386e:	d9658593          	addi	a1,a1,-618 # ffffffe000205600 <__func__.0+0x18>
ffffffe000203872:	fd843503          	ld	a0,-40(s0)
ffffffe000203876:	930ff0ef          	jal	ra,ffffffe0002029a6 <memcmp>
ffffffe00020387a:	87aa                	mv	a5,a0
ffffffe00020387c:	e789                	bnez	a5,ffffffe000203886 <get_fs_type+0x48>
        ret = FS_TYPE_EXT2;
ffffffe00020387e:	4789                	li	a5,2
ffffffe000203880:	fef42623          	sw	a5,-20(s0)
ffffffe000203884:	a021                	j	ffffffe00020388c <get_fs_type+0x4e>
    } else {
        ret = -1;
ffffffe000203886:	57fd                	li	a5,-1
ffffffe000203888:	fef42623          	sw	a5,-20(s0)
    }
    return ret;
ffffffe00020388c:	fec42783          	lw	a5,-20(s0)
}
ffffffe000203890:	853e                	mv	a0,a5
ffffffe000203892:	70a2                	ld	ra,40(sp)
ffffffe000203894:	7402                	ld	s0,32(sp)
ffffffe000203896:	6145                	addi	sp,sp,48
ffffffe000203898:	8082                	ret

ffffffe00020389a <file_open>:

int32_t file_open(struct file* file, const char* path, int flags) {
ffffffe00020389a:	7139                	addi	sp,sp,-64
ffffffe00020389c:	fc06                	sd	ra,56(sp)
ffffffe00020389e:	f822                	sd	s0,48(sp)
ffffffe0002038a0:	f426                	sd	s1,40(sp)
ffffffe0002038a2:	0080                	addi	s0,sp,64
ffffffe0002038a4:	fca43c23          	sd	a0,-40(s0)
ffffffe0002038a8:	fcb43823          	sd	a1,-48(s0)
ffffffe0002038ac:	87b2                	mv	a5,a2
ffffffe0002038ae:	fcf42623          	sw	a5,-52(s0)
    file->opened = 1;
ffffffe0002038b2:	fd843783          	ld	a5,-40(s0)
ffffffe0002038b6:	4705                	li	a4,1
ffffffe0002038b8:	c398                	sw	a4,0(a5)
    file->perms = flags;
ffffffe0002038ba:	fcc42703          	lw	a4,-52(s0)
ffffffe0002038be:	fd843783          	ld	a5,-40(s0)
ffffffe0002038c2:	c3d8                	sw	a4,4(a5)
    file->cfo = 0;
ffffffe0002038c4:	fd843783          	ld	a5,-40(s0)
ffffffe0002038c8:	0007b423          	sd	zero,8(a5)
    file->fs_type = get_fs_type(path);
ffffffe0002038cc:	fd043503          	ld	a0,-48(s0)
ffffffe0002038d0:	f6fff0ef          	jal	ra,ffffffe00020383e <get_fs_type>
ffffffe0002038d4:	87aa                	mv	a5,a0
ffffffe0002038d6:	0007871b          	sext.w	a4,a5
ffffffe0002038da:	fd843783          	ld	a5,-40(s0)
ffffffe0002038de:	cb98                	sw	a4,16(a5)
    memcpy(file->path, path, strlen(path) + 1);
ffffffe0002038e0:	fd843783          	ld	a5,-40(s0)
ffffffe0002038e4:	03878493          	addi	s1,a5,56
ffffffe0002038e8:	fd043503          	ld	a0,-48(s0)
ffffffe0002038ec:	920ff0ef          	jal	ra,ffffffe000202a0c <strlen>
ffffffe0002038f0:	87aa                	mv	a5,a0
ffffffe0002038f2:	2785                	addiw	a5,a5,1
ffffffe0002038f4:	2781                	sext.w	a5,a5
ffffffe0002038f6:	863e                	mv	a2,a5
ffffffe0002038f8:	fd043583          	ld	a1,-48(s0)
ffffffe0002038fc:	8526                	mv	a0,s1
ffffffe0002038fe:	84aff0ef          	jal	ra,ffffffe000202948 <memcpy>

    if (file->fs_type == FS_TYPE_FAT32) {
ffffffe000203902:	fd843783          	ld	a5,-40(s0)
ffffffe000203906:	4b9c                	lw	a5,16(a5)
ffffffe000203908:	873e                	mv	a4,a5
ffffffe00020390a:	4785                	li	a5,1
ffffffe00020390c:	06f71063          	bne	a4,a5,ffffffe00020396c <file_open+0xd2>
        file->lseek = fat32_lseek;
ffffffe000203910:	fd843783          	ld	a5,-40(s0)
ffffffe000203914:	fffff717          	auipc	a4,0xfffff
ffffffe000203918:	6be70713          	addi	a4,a4,1726 # ffffffe000202fd2 <fat32_lseek>
ffffffe00020391c:	f398                	sd	a4,32(a5)
        file->write = fat32_write;
ffffffe00020391e:	fd843783          	ld	a5,-40(s0)
ffffffe000203922:	00000717          	auipc	a4,0x0
ffffffe000203926:	af270713          	addi	a4,a4,-1294 # ffffffe000203414 <fat32_write>
ffffffe00020392a:	f798                	sd	a4,40(a5)
        file->read = fat32_read;
ffffffe00020392c:	fd843783          	ld	a5,-40(s0)
ffffffe000203930:	00000717          	auipc	a4,0x0
ffffffe000203934:	84e70713          	addi	a4,a4,-1970 # ffffffe00020317e <fat32_read>
ffffffe000203938:	fb98                	sd	a4,48(a5)
        file->fat32_file = fat32_open_file(path);
ffffffe00020393a:	fd843483          	ld	s1,-40(s0)
ffffffe00020393e:	fd043503          	ld	a0,-48(s0)
ffffffe000203942:	b88ff0ef          	jal	ra,ffffffe000202cca <fat32_open_file>
ffffffe000203946:	872a                	mv	a4,a0
ffffffe000203948:	87ae                	mv	a5,a1
ffffffe00020394a:	c8d8                	sw	a4,20(s1)
ffffffe00020394c:	02075693          	srli	a3,a4,0x20
ffffffe000203950:	cc94                	sw	a3,24(s1)
ffffffe000203952:	ccdc                	sw	a5,28(s1)
        // todo: check if fat32_file is valid (i.e. successfully opened) and return
        if (file->fat32_file.cluster == 0) {
ffffffe000203954:	fd843783          	ld	a5,-40(s0)
ffffffe000203958:	4bdc                	lw	a5,20(a5)
ffffffe00020395a:	e3b1                	bnez	a5,ffffffe00020399e <file_open+0x104>
            printk(RED "fat3_file invalid\n" CLEAR);
ffffffe00020395c:	00002517          	auipc	a0,0x2
ffffffe000203960:	cac50513          	addi	a0,a0,-852 # ffffffe000205608 <__func__.0+0x20>
ffffffe000203964:	ebdfe0ef          	jal	ra,ffffffe000202820 <printk>
            return -1;
ffffffe000203968:	57fd                	li	a5,-1
ffffffe00020396a:	a815                	j	ffffffe00020399e <file_open+0x104>
        }
    } else if (file->fs_type == FS_TYPE_EXT2) {
ffffffe00020396c:	fd843783          	ld	a5,-40(s0)
ffffffe000203970:	4b9c                	lw	a5,16(a5)
ffffffe000203972:	873e                	mv	a4,a5
ffffffe000203974:	4789                	li	a5,2
ffffffe000203976:	00f71a63          	bne	a4,a5,ffffffe00020398a <file_open+0xf0>
        printk(RED "Unsupport ext2\n" CLEAR);
ffffffe00020397a:	00002517          	auipc	a0,0x2
ffffffe00020397e:	cae50513          	addi	a0,a0,-850 # ffffffe000205628 <__func__.0+0x40>
ffffffe000203982:	e9ffe0ef          	jal	ra,ffffffe000202820 <printk>
        return -1;
ffffffe000203986:	57fd                	li	a5,-1
ffffffe000203988:	a819                	j	ffffffe00020399e <file_open+0x104>
    } else {
        printk(RED "Unknown fs type: %s\n" CLEAR, path);
ffffffe00020398a:	fd043583          	ld	a1,-48(s0)
ffffffe00020398e:	00002517          	auipc	a0,0x2
ffffffe000203992:	cba50513          	addi	a0,a0,-838 # ffffffe000205648 <__func__.0+0x60>
ffffffe000203996:	e8bfe0ef          	jal	ra,ffffffe000202820 <printk>
        return -1;
ffffffe00020399a:	57fd                	li	a5,-1
ffffffe00020399c:	a009                	j	ffffffe00020399e <file_open+0x104>
    }
ffffffe00020399e:	853e                	mv	a0,a5
ffffffe0002039a0:	70e2                	ld	ra,56(sp)
ffffffe0002039a2:	7442                	ld	s0,48(sp)
ffffffe0002039a4:	74a2                	ld	s1,40(sp)
ffffffe0002039a6:	6121                	addi	sp,sp,64
ffffffe0002039a8:	8082                	ret

ffffffe0002039aa <mbr_init>:
#include "fat32.h"

uint8_t mbr_buf[VIRTIO_BLK_SECTOR_SIZE];
struct partition_info partitions[MBR_MAX_PARTITIONS];

void mbr_init() {
ffffffe0002039aa:	7179                	addi	sp,sp,-48
ffffffe0002039ac:	f406                	sd	ra,40(sp)
ffffffe0002039ae:	f022                	sd	s0,32(sp)
ffffffe0002039b0:	1800                	addi	s0,sp,48
    virtio_blk_read_sector(0, mbr_buf);
ffffffe0002039b2:	0000b597          	auipc	a1,0xb
ffffffe0002039b6:	c6e58593          	addi	a1,a1,-914 # ffffffe00020e620 <mbr_buf>
ffffffe0002039ba:	4501                	li	a0,0
ffffffe0002039bc:	077000ef          	jal	ra,ffffffe000204232 <virtio_blk_read_sector>
    struct mbr_layout *mbr = (struct mbr_layout *)mbr_buf;
ffffffe0002039c0:	0000b797          	auipc	a5,0xb
ffffffe0002039c4:	c6078793          	addi	a5,a5,-928 # ffffffe00020e620 <mbr_buf>
ffffffe0002039c8:	fef43023          	sd	a5,-32(s0)
    for (int i = 0; i < 4; i++) {
ffffffe0002039cc:	fe042623          	sw	zero,-20(s0)
ffffffe0002039d0:	a869                	j	ffffffe000203a6a <mbr_init+0xc0>
        if (mbr->partition_table[i].type == 0x83) {
ffffffe0002039d2:	fe043703          	ld	a4,-32(s0)
ffffffe0002039d6:	fec42783          	lw	a5,-20(s0)
ffffffe0002039da:	07ed                	addi	a5,a5,27
ffffffe0002039dc:	0792                	slli	a5,a5,0x4
ffffffe0002039de:	97ba                	add	a5,a5,a4
ffffffe0002039e0:	0127c783          	lbu	a5,18(a5)
ffffffe0002039e4:	873e                	mv	a4,a5
ffffffe0002039e6:	08300793          	li	a5,131
ffffffe0002039ea:	06f71b63          	bne	a4,a5,ffffffe000203a60 <mbr_init+0xb6>
            uint32_t lba = mbr->partition_table[i].lba_first_sector;
ffffffe0002039ee:	fe043703          	ld	a4,-32(s0)
ffffffe0002039f2:	fec42783          	lw	a5,-20(s0)
ffffffe0002039f6:	07ed                	addi	a5,a5,27
ffffffe0002039f8:	0792                	slli	a5,a5,0x4
ffffffe0002039fa:	97ba                	add	a5,a5,a4
ffffffe0002039fc:	0167c703          	lbu	a4,22(a5)
ffffffe000203a00:	0177c683          	lbu	a3,23(a5)
ffffffe000203a04:	06a2                	slli	a3,a3,0x8
ffffffe000203a06:	8f55                	or	a4,a4,a3
ffffffe000203a08:	0187c683          	lbu	a3,24(a5)
ffffffe000203a0c:	06c2                	slli	a3,a3,0x10
ffffffe000203a0e:	8f55                	or	a4,a4,a3
ffffffe000203a10:	0197c783          	lbu	a5,25(a5)
ffffffe000203a14:	07e2                	slli	a5,a5,0x18
ffffffe000203a16:	8fd9                	or	a5,a5,a4
ffffffe000203a18:	fcf42e23          	sw	a5,-36(s0)
            partition_init(i + 1, lba, mbr->partition_table[i].sector_count);
ffffffe000203a1c:	fec42783          	lw	a5,-20(s0)
ffffffe000203a20:	2785                	addiw	a5,a5,1
ffffffe000203a22:	0007851b          	sext.w	a0,a5
ffffffe000203a26:	fdc46583          	lwu	a1,-36(s0)
ffffffe000203a2a:	fe043703          	ld	a4,-32(s0)
ffffffe000203a2e:	fec42783          	lw	a5,-20(s0)
ffffffe000203a32:	07ed                	addi	a5,a5,27
ffffffe000203a34:	0792                	slli	a5,a5,0x4
ffffffe000203a36:	97ba                	add	a5,a5,a4
ffffffe000203a38:	01a7c703          	lbu	a4,26(a5)
ffffffe000203a3c:	01b7c683          	lbu	a3,27(a5)
ffffffe000203a40:	06a2                	slli	a3,a3,0x8
ffffffe000203a42:	8f55                	or	a4,a4,a3
ffffffe000203a44:	01c7c683          	lbu	a3,28(a5)
ffffffe000203a48:	06c2                	slli	a3,a3,0x10
ffffffe000203a4a:	8f55                	or	a4,a4,a3
ffffffe000203a4c:	01d7c783          	lbu	a5,29(a5)
ffffffe000203a50:	07e2                	slli	a5,a5,0x18
ffffffe000203a52:	8fd9                	or	a5,a5,a4
ffffffe000203a54:	2781                	sext.w	a5,a5
ffffffe000203a56:	1782                	slli	a5,a5,0x20
ffffffe000203a58:	9381                	srli	a5,a5,0x20
ffffffe000203a5a:	863e                	mv	a2,a5
ffffffe000203a5c:	028000ef          	jal	ra,ffffffe000203a84 <partition_init>
    for (int i = 0; i < 4; i++) {
ffffffe000203a60:	fec42783          	lw	a5,-20(s0)
ffffffe000203a64:	2785                	addiw	a5,a5,1
ffffffe000203a66:	fef42623          	sw	a5,-20(s0)
ffffffe000203a6a:	fec42783          	lw	a5,-20(s0)
ffffffe000203a6e:	0007871b          	sext.w	a4,a5
ffffffe000203a72:	478d                	li	a5,3
ffffffe000203a74:	f4e7dfe3          	bge	a5,a4,ffffffe0002039d2 <mbr_init+0x28>
        }
    }
}
ffffffe000203a78:	0001                	nop
ffffffe000203a7a:	0001                	nop
ffffffe000203a7c:	70a2                	ld	ra,40(sp)
ffffffe000203a7e:	7402                	ld	s0,32(sp)
ffffffe000203a80:	6145                	addi	sp,sp,48
ffffffe000203a82:	8082                	ret

ffffffe000203a84 <partition_init>:

void partition_init(int partion_number, uint64_t start_lba, uint64_t sector_count) {
ffffffe000203a84:	7179                	addi	sp,sp,-48
ffffffe000203a86:	f406                	sd	ra,40(sp)
ffffffe000203a88:	f022                	sd	s0,32(sp)
ffffffe000203a8a:	1800                	addi	s0,sp,48
ffffffe000203a8c:	87aa                	mv	a5,a0
ffffffe000203a8e:	feb43023          	sd	a1,-32(s0)
ffffffe000203a92:	fcc43c23          	sd	a2,-40(s0)
ffffffe000203a96:	fef42623          	sw	a5,-20(s0)
    if (is_fat32(start_lba)) {
ffffffe000203a9a:	fe043503          	ld	a0,-32(s0)
ffffffe000203a9e:	8feff0ef          	jal	ra,ffffffe000202b9c <is_fat32>
ffffffe000203aa2:	87aa                	mv	a5,a0
ffffffe000203aa4:	c385                	beqz	a5,ffffffe000203ac4 <partition_init+0x40>
        fat32_init(start_lba, sector_count);
ffffffe000203aa6:	fd843583          	ld	a1,-40(s0)
ffffffe000203aaa:	fe043503          	ld	a0,-32(s0)
ffffffe000203aae:	82eff0ef          	jal	ra,ffffffe000202adc <fat32_init>
        printk("...fat32 partition #%d init done!\n", partion_number);
ffffffe000203ab2:	fec42783          	lw	a5,-20(s0)
ffffffe000203ab6:	85be                	mv	a1,a5
ffffffe000203ab8:	00002517          	auipc	a0,0x2
ffffffe000203abc:	bb050513          	addi	a0,a0,-1104 # ffffffe000205668 <__func__.0+0x80>
ffffffe000203ac0:	d61fe0ef          	jal	ra,ffffffe000202820 <printk>
    }
}
ffffffe000203ac4:	0001                	nop
ffffffe000203ac6:	70a2                	ld	ra,40(sp)
ffffffe000203ac8:	7402                	ld	s0,32(sp)
ffffffe000203aca:	6145                	addi	sp,sp,48
ffffffe000203acc:	8082                	ret

ffffffe000203ace <uart_getchar>:
#include "vfs.h"
#include "sbi.h"
#include "defs.h"
#include "printk.h"

char uart_getchar() {
ffffffe000203ace:	7179                	addi	sp,sp,-48
ffffffe000203ad0:	f406                	sd	ra,40(sp)
ffffffe000203ad2:	f022                	sd	s0,32(sp)
ffffffe000203ad4:	1800                	addi	s0,sp,48
    char ret;
    while (1) {
        struct sbiret sbi_result = sbi_debug_console_read(1, ((uint64_t)&ret - PA2VA_OFFSET), 0);
ffffffe000203ad6:	fef40713          	addi	a4,s0,-17
ffffffe000203ada:	04100793          	li	a5,65
ffffffe000203ade:	07fe                	slli	a5,a5,0x1f
ffffffe000203ae0:	97ba                	add	a5,a5,a4
ffffffe000203ae2:	4601                	li	a2,0
ffffffe000203ae4:	85be                	mv	a1,a5
ffffffe000203ae6:	4505                	li	a0,1
ffffffe000203ae8:	d02fd0ef          	jal	ra,ffffffe000200fea <sbi_debug_console_read>
ffffffe000203aec:	872a                	mv	a4,a0
ffffffe000203aee:	87ae                	mv	a5,a1
ffffffe000203af0:	fce43c23          	sd	a4,-40(s0)
ffffffe000203af4:	fef43023          	sd	a5,-32(s0)
        if (sbi_result.error == 0 && sbi_result.value == 1) {
ffffffe000203af8:	fd843783          	ld	a5,-40(s0)
ffffffe000203afc:	ffe9                	bnez	a5,ffffffe000203ad6 <uart_getchar+0x8>
ffffffe000203afe:	fe043703          	ld	a4,-32(s0)
ffffffe000203b02:	4785                	li	a5,1
ffffffe000203b04:	fcf719e3          	bne	a4,a5,ffffffe000203ad6 <uart_getchar+0x8>
            break;
        }
    }
    return ret;
ffffffe000203b08:	fef44783          	lbu	a5,-17(s0)
}
ffffffe000203b0c:	853e                	mv	a0,a5
ffffffe000203b0e:	70a2                	ld	ra,40(sp)
ffffffe000203b10:	7402                	ld	s0,32(sp)
ffffffe000203b12:	6145                	addi	sp,sp,48
ffffffe000203b14:	8082                	ret

ffffffe000203b16 <stdin_read>:

int64_t stdin_read(struct file *file, void *buf, uint64_t len) {
ffffffe000203b16:	715d                	addi	sp,sp,-80
ffffffe000203b18:	e486                	sd	ra,72(sp)
ffffffe000203b1a:	e0a2                	sd	s0,64(sp)
ffffffe000203b1c:	0880                	addi	s0,sp,80
ffffffe000203b1e:	fca43423          	sd	a0,-56(s0)
ffffffe000203b22:	fcb43023          	sd	a1,-64(s0)
ffffffe000203b26:	fac43c23          	sd	a2,-72(s0)
    char *buffer = (char *) buf;
ffffffe000203b2a:	fc043783          	ld	a5,-64(s0)
ffffffe000203b2e:	fef43023          	sd	a5,-32(s0)
    uint64_t bytes_read = 0;
ffffffe000203b32:	fe043423          	sd	zero,-24(s0)
    // 读取 len 个字符
    while (bytes_read < len) {
ffffffe000203b36:	a01d                	j	ffffffe000203b5c <stdin_read+0x46>
        // 获取一个字符
        char c = uart_getchar();
ffffffe000203b38:	f97ff0ef          	jal	ra,ffffffe000203ace <uart_getchar>
ffffffe000203b3c:	87aa                	mv	a5,a0
ffffffe000203b3e:	fcf40fa3          	sb	a5,-33(s0)

        // 将字符存入缓冲区
        buffer[bytes_read++] = c;
ffffffe000203b42:	fe843783          	ld	a5,-24(s0)
ffffffe000203b46:	00178713          	addi	a4,a5,1
ffffffe000203b4a:	fee43423          	sd	a4,-24(s0)
ffffffe000203b4e:	fe043703          	ld	a4,-32(s0)
ffffffe000203b52:	97ba                	add	a5,a5,a4
ffffffe000203b54:	fdf44703          	lbu	a4,-33(s0)
ffffffe000203b58:	00e78023          	sb	a4,0(a5)
    while (bytes_read < len) {
ffffffe000203b5c:	fe843703          	ld	a4,-24(s0)
ffffffe000203b60:	fb843783          	ld	a5,-72(s0)
ffffffe000203b64:	fcf76ae3          	bltu	a4,a5,ffffffe000203b38 <stdin_read+0x22>

    }
}
ffffffe000203b68:	0001                	nop
ffffffe000203b6a:	853e                	mv	a0,a5
ffffffe000203b6c:	60a6                	ld	ra,72(sp)
ffffffe000203b6e:	6406                	ld	s0,64(sp)
ffffffe000203b70:	6161                	addi	sp,sp,80
ffffffe000203b72:	8082                	ret

ffffffe000203b74 <stdout_write>:

int64_t stdout_write(struct file *file, const void *buf, uint64_t len) {
ffffffe000203b74:	711d                	addi	sp,sp,-96
ffffffe000203b76:	ec86                	sd	ra,88(sp)
ffffffe000203b78:	e8a2                	sd	s0,80(sp)
ffffffe000203b7a:	e4a6                	sd	s1,72(sp)
ffffffe000203b7c:	1080                	addi	s0,sp,96
ffffffe000203b7e:	faa43c23          	sd	a0,-72(s0)
ffffffe000203b82:	fab43823          	sd	a1,-80(s0)
ffffffe000203b86:	fac43423          	sd	a2,-88(s0)
ffffffe000203b8a:	868a                	mv	a3,sp
ffffffe000203b8c:	84b6                	mv	s1,a3
    char to_print[len + 1];
ffffffe000203b8e:	fa843683          	ld	a3,-88(s0)
ffffffe000203b92:	0685                	addi	a3,a3,1
ffffffe000203b94:	8636                	mv	a2,a3
ffffffe000203b96:	167d                	addi	a2,a2,-1 # 10000fff <PHY_SIZE+0x8000fff>
ffffffe000203b98:	fcc43823          	sd	a2,-48(s0)
ffffffe000203b9c:	8e36                	mv	t3,a3
ffffffe000203b9e:	4e81                	li	t4,0
ffffffe000203ba0:	03de5613          	srli	a2,t3,0x3d
ffffffe000203ba4:	003e9893          	slli	a7,t4,0x3
ffffffe000203ba8:	011668b3          	or	a7,a2,a7
ffffffe000203bac:	003e1813          	slli	a6,t3,0x3
ffffffe000203bb0:	8336                	mv	t1,a3
ffffffe000203bb2:	4381                	li	t2,0
ffffffe000203bb4:	03d35613          	srli	a2,t1,0x3d
ffffffe000203bb8:	00339793          	slli	a5,t2,0x3
ffffffe000203bbc:	8fd1                	or	a5,a5,a2
ffffffe000203bbe:	00331713          	slli	a4,t1,0x3
ffffffe000203bc2:	00f68793          	addi	a5,a3,15
ffffffe000203bc6:	8391                	srli	a5,a5,0x4
ffffffe000203bc8:	0792                	slli	a5,a5,0x4
ffffffe000203bca:	40f10133          	sub	sp,sp,a5
ffffffe000203bce:	878a                	mv	a5,sp
ffffffe000203bd0:	87be                	mv	a5,a5
ffffffe000203bd2:	fcf43423          	sd	a5,-56(s0)
    for (int i = 0; i < len; i++) {
ffffffe000203bd6:	fc042e23          	sw	zero,-36(s0)
ffffffe000203bda:	a025                	j	ffffffe000203c02 <stdout_write+0x8e>
        to_print[i] = ((const char *)buf)[i];
ffffffe000203bdc:	fdc42783          	lw	a5,-36(s0)
ffffffe000203be0:	fb043703          	ld	a4,-80(s0)
ffffffe000203be4:	97ba                	add	a5,a5,a4
ffffffe000203be6:	0007c703          	lbu	a4,0(a5)
ffffffe000203bea:	fc843683          	ld	a3,-56(s0)
ffffffe000203bee:	fdc42783          	lw	a5,-36(s0)
ffffffe000203bf2:	97b6                	add	a5,a5,a3
ffffffe000203bf4:	00e78023          	sb	a4,0(a5)
    for (int i = 0; i < len; i++) {
ffffffe000203bf8:	fdc42783          	lw	a5,-36(s0)
ffffffe000203bfc:	2785                	addiw	a5,a5,1
ffffffe000203bfe:	fcf42e23          	sw	a5,-36(s0)
ffffffe000203c02:	fdc42783          	lw	a5,-36(s0)
ffffffe000203c06:	fa843703          	ld	a4,-88(s0)
ffffffe000203c0a:	fce7e9e3          	bltu	a5,a4,ffffffe000203bdc <stdout_write+0x68>
    }
    to_print[len] = 0;
ffffffe000203c0e:	fc843703          	ld	a4,-56(s0)
ffffffe000203c12:	fa843783          	ld	a5,-88(s0)
ffffffe000203c16:	97ba                	add	a5,a5,a4
ffffffe000203c18:	00078023          	sb	zero,0(a5)
    return printk(buf);
ffffffe000203c1c:	fb043503          	ld	a0,-80(s0)
ffffffe000203c20:	c01fe0ef          	jal	ra,ffffffe000202820 <printk>
ffffffe000203c24:	87aa                	mv	a5,a0
ffffffe000203c26:	8126                	mv	sp,s1
}
ffffffe000203c28:	853e                	mv	a0,a5
ffffffe000203c2a:	fa040113          	addi	sp,s0,-96
ffffffe000203c2e:	60e6                	ld	ra,88(sp)
ffffffe000203c30:	6446                	ld	s0,80(sp)
ffffffe000203c32:	64a6                	ld	s1,72(sp)
ffffffe000203c34:	6125                	addi	sp,sp,96
ffffffe000203c36:	8082                	ret

ffffffe000203c38 <stderr_write>:

int64_t stderr_write(struct file *file, const void *buf, uint64_t len) {
ffffffe000203c38:	711d                	addi	sp,sp,-96
ffffffe000203c3a:	ec86                	sd	ra,88(sp)
ffffffe000203c3c:	e8a2                	sd	s0,80(sp)
ffffffe000203c3e:	e4a6                	sd	s1,72(sp)
ffffffe000203c40:	1080                	addi	s0,sp,96
ffffffe000203c42:	faa43c23          	sd	a0,-72(s0)
ffffffe000203c46:	fab43823          	sd	a1,-80(s0)
ffffffe000203c4a:	fac43423          	sd	a2,-88(s0)
ffffffe000203c4e:	868a                	mv	a3,sp
ffffffe000203c50:	84b6                	mv	s1,a3
    char to_print[len + 1];
ffffffe000203c52:	fa843683          	ld	a3,-88(s0)
ffffffe000203c56:	0685                	addi	a3,a3,1
ffffffe000203c58:	8636                	mv	a2,a3
ffffffe000203c5a:	167d                	addi	a2,a2,-1
ffffffe000203c5c:	fcc43823          	sd	a2,-48(s0)
ffffffe000203c60:	8e36                	mv	t3,a3
ffffffe000203c62:	4e81                	li	t4,0
ffffffe000203c64:	03de5613          	srli	a2,t3,0x3d
ffffffe000203c68:	003e9893          	slli	a7,t4,0x3
ffffffe000203c6c:	011668b3          	or	a7,a2,a7
ffffffe000203c70:	003e1813          	slli	a6,t3,0x3
ffffffe000203c74:	8336                	mv	t1,a3
ffffffe000203c76:	4381                	li	t2,0
ffffffe000203c78:	03d35613          	srli	a2,t1,0x3d
ffffffe000203c7c:	00339793          	slli	a5,t2,0x3
ffffffe000203c80:	8fd1                	or	a5,a5,a2
ffffffe000203c82:	00331713          	slli	a4,t1,0x3
ffffffe000203c86:	00f68793          	addi	a5,a3,15
ffffffe000203c8a:	8391                	srli	a5,a5,0x4
ffffffe000203c8c:	0792                	slli	a5,a5,0x4
ffffffe000203c8e:	40f10133          	sub	sp,sp,a5
ffffffe000203c92:	878a                	mv	a5,sp
ffffffe000203c94:	87be                	mv	a5,a5
ffffffe000203c96:	fcf43423          	sd	a5,-56(s0)
    for (int i = 0; i < len; i++) {
ffffffe000203c9a:	fc042e23          	sw	zero,-36(s0)
ffffffe000203c9e:	a025                	j	ffffffe000203cc6 <stderr_write+0x8e>
        to_print[i] = ((const char *)buf)[i];
ffffffe000203ca0:	fdc42783          	lw	a5,-36(s0)
ffffffe000203ca4:	fb043703          	ld	a4,-80(s0)
ffffffe000203ca8:	97ba                	add	a5,a5,a4
ffffffe000203caa:	0007c703          	lbu	a4,0(a5)
ffffffe000203cae:	fc843683          	ld	a3,-56(s0)
ffffffe000203cb2:	fdc42783          	lw	a5,-36(s0)
ffffffe000203cb6:	97b6                	add	a5,a5,a3
ffffffe000203cb8:	00e78023          	sb	a4,0(a5)
    for (int i = 0; i < len; i++) {
ffffffe000203cbc:	fdc42783          	lw	a5,-36(s0)
ffffffe000203cc0:	2785                	addiw	a5,a5,1
ffffffe000203cc2:	fcf42e23          	sw	a5,-36(s0)
ffffffe000203cc6:	fdc42783          	lw	a5,-36(s0)
ffffffe000203cca:	fa843703          	ld	a4,-88(s0)
ffffffe000203cce:	fce7e9e3          	bltu	a5,a4,ffffffe000203ca0 <stderr_write+0x68>
    }
    to_print[len] = 0;
ffffffe000203cd2:	fc843703          	ld	a4,-56(s0)
ffffffe000203cd6:	fa843783          	ld	a5,-88(s0)
ffffffe000203cda:	97ba                	add	a5,a5,a4
ffffffe000203cdc:	00078023          	sb	zero,0(a5)
    return printk(buf);
ffffffe000203ce0:	fb043503          	ld	a0,-80(s0)
ffffffe000203ce4:	b3dfe0ef          	jal	ra,ffffffe000202820 <printk>
ffffffe000203ce8:	87aa                	mv	a5,a0
ffffffe000203cea:	8126                	mv	sp,s1
}
ffffffe000203cec:	853e                	mv	a0,a5
ffffffe000203cee:	fa040113          	addi	sp,s0,-96
ffffffe000203cf2:	60e6                	ld	ra,88(sp)
ffffffe000203cf4:	6446                	ld	s0,80(sp)
ffffffe000203cf6:	64a6                	ld	s1,72(sp)
ffffffe000203cf8:	6125                	addi	sp,sp,96
ffffffe000203cfa:	8082                	ret

ffffffe000203cfc <in32>:
static inline uint32_t in32(uint32_t *memory_address) {
ffffffe000203cfc:	7179                	addi	sp,sp,-48
ffffffe000203cfe:	f422                	sd	s0,40(sp)
ffffffe000203d00:	1800                	addi	s0,sp,48
ffffffe000203d02:	fca43c23          	sd	a0,-40(s0)
    asm volatile (
ffffffe000203d06:	fd843783          	ld	a5,-40(s0)
ffffffe000203d0a:	439c                	lw	a5,0(a5)
ffffffe000203d0c:	fef42623          	sw	a5,-20(s0)
    return result;
ffffffe000203d10:	fec42783          	lw	a5,-20(s0)
}
ffffffe000203d14:	853e                	mv	a0,a5
ffffffe000203d16:	7422                	ld	s0,40(sp)
ffffffe000203d18:	6145                	addi	sp,sp,48
ffffffe000203d1a:	8082                	ret

ffffffe000203d1c <memory_barrier>:
static inline void memory_barrier() {
ffffffe000203d1c:	1141                	addi	sp,sp,-16
ffffffe000203d1e:	e422                	sd	s0,8(sp)
ffffffe000203d20:	0800                	addi	s0,sp,16
    asm volatile ("fence rw, rw"); // Full memory fence for both read and write
ffffffe000203d22:	0330000f          	fence	rw,rw
}
ffffffe000203d26:	0001                	nop
ffffffe000203d28:	6422                	ld	s0,8(sp)
ffffffe000203d2a:	0141                	addi	sp,sp,16
ffffffe000203d2c:	8082                	ret

ffffffe000203d2e <io_to_virt>:
static inline uint64_t io_to_virt(uint64_t pa) {
ffffffe000203d2e:	1101                	addi	sp,sp,-32
ffffffe000203d30:	ec22                	sd	s0,24(sp)
ffffffe000203d32:	1000                	addi	s0,sp,32
ffffffe000203d34:	fea43423          	sd	a0,-24(s0)
    return pa + IOMAP_OFFSET;
ffffffe000203d38:	fe843703          	ld	a4,-24(s0)
ffffffe000203d3c:	57e5                	li	a5,-7
ffffffe000203d3e:	178e                	slli	a5,a5,0x23
ffffffe000203d40:	97ba                	add	a5,a5,a4
}
ffffffe000203d42:	853e                	mv	a0,a5
ffffffe000203d44:	6462                	ld	s0,24(sp)
ffffffe000203d46:	6105                	addi	sp,sp,32
ffffffe000203d48:	8082                	ret

ffffffe000203d4a <virtio_blk_driver_init>:

volatile struct virtio_regs * virtio_blk_regs = NULL;
struct vring virtio_blk_ring;
uint64_t virtio_blk_capacity;

void virtio_blk_driver_init() {
ffffffe000203d4a:	1141                	addi	sp,sp,-16
ffffffe000203d4c:	e406                	sd	ra,8(sp)
ffffffe000203d4e:	e022                	sd	s0,0(sp)
ffffffe000203d50:	0800                	addi	s0,sp,16
    virtio_blk_regs->Status = 0;
ffffffe000203d52:	00007797          	auipc	a5,0x7
ffffffe000203d56:	2ce78793          	addi	a5,a5,718 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203d5a:	639c                	ld	a5,0(a5)
ffffffe000203d5c:	0607a823          	sw	zero,112(a5)
    virtio_blk_regs->Status |= DEVICE_ACKNOWLEDGE;
ffffffe000203d60:	00007797          	auipc	a5,0x7
ffffffe000203d64:	2c078793          	addi	a5,a5,704 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203d68:	639c                	ld	a5,0(a5)
ffffffe000203d6a:	5bbc                	lw	a5,112(a5)
ffffffe000203d6c:	0007871b          	sext.w	a4,a5
ffffffe000203d70:	00007797          	auipc	a5,0x7
ffffffe000203d74:	2b078793          	addi	a5,a5,688 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203d78:	639c                	ld	a5,0(a5)
ffffffe000203d7a:	00176713          	ori	a4,a4,1
ffffffe000203d7e:	2701                	sext.w	a4,a4
ffffffe000203d80:	dbb8                	sw	a4,112(a5)
    virtio_blk_regs->Status |= DEVICE_DRIVER;
ffffffe000203d82:	00007797          	auipc	a5,0x7
ffffffe000203d86:	29e78793          	addi	a5,a5,670 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203d8a:	639c                	ld	a5,0(a5)
ffffffe000203d8c:	5bbc                	lw	a5,112(a5)
ffffffe000203d8e:	0007871b          	sext.w	a4,a5
ffffffe000203d92:	00007797          	auipc	a5,0x7
ffffffe000203d96:	28e78793          	addi	a5,a5,654 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203d9a:	639c                	ld	a5,0(a5)
ffffffe000203d9c:	00276713          	ori	a4,a4,2
ffffffe000203da0:	2701                	sext.w	a4,a4
ffffffe000203da2:	dbb8                	sw	a4,112(a5)
    memory_barrier();
ffffffe000203da4:	f79ff0ef          	jal	ra,ffffffe000203d1c <memory_barrier>
}
ffffffe000203da8:	0001                	nop
ffffffe000203daa:	60a2                	ld	ra,8(sp)
ffffffe000203dac:	6402                	ld	s0,0(sp)
ffffffe000203dae:	0141                	addi	sp,sp,16
ffffffe000203db0:	8082                	ret

ffffffe000203db2 <virtio_blk_feature_init>:

void virtio_blk_feature_init() {
ffffffe000203db2:	1141                	addi	sp,sp,-16
ffffffe000203db4:	e406                	sd	ra,8(sp)
ffffffe000203db6:	e022                	sd	s0,0(sp)
ffffffe000203db8:	0800                	addi	s0,sp,16
    virtio_blk_regs->DeviceFeaturesSel = 0;
ffffffe000203dba:	00007797          	auipc	a5,0x7
ffffffe000203dbe:	26678793          	addi	a5,a5,614 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203dc2:	639c                	ld	a5,0(a5)
ffffffe000203dc4:	0007aa23          	sw	zero,20(a5)
    virtio_blk_regs->DeviceFeaturesSel = 1;
ffffffe000203dc8:	00007797          	auipc	a5,0x7
ffffffe000203dcc:	25878793          	addi	a5,a5,600 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203dd0:	639c                	ld	a5,0(a5)
ffffffe000203dd2:	4705                	li	a4,1
ffffffe000203dd4:	cbd8                	sw	a4,20(a5)
    virtio_blk_regs->DriverFeaturesSel = 0;
ffffffe000203dd6:	00007797          	auipc	a5,0x7
ffffffe000203dda:	24a78793          	addi	a5,a5,586 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203dde:	639c                	ld	a5,0(a5)
ffffffe000203de0:	0207a223          	sw	zero,36(a5)
    virtio_blk_regs->DriverFeatures = 0x30000200;
ffffffe000203de4:	00007797          	auipc	a5,0x7
ffffffe000203de8:	23c78793          	addi	a5,a5,572 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203dec:	639c                	ld	a5,0(a5)
ffffffe000203dee:	30000737          	lui	a4,0x30000
ffffffe000203df2:	20070713          	addi	a4,a4,512 # 30000200 <PHY_SIZE+0x28000200>
ffffffe000203df6:	d398                	sw	a4,32(a5)
    virtio_blk_regs->DriverFeaturesSel = 1;
ffffffe000203df8:	00007797          	auipc	a5,0x7
ffffffe000203dfc:	22878793          	addi	a5,a5,552 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203e00:	639c                	ld	a5,0(a5)
ffffffe000203e02:	4705                	li	a4,1
ffffffe000203e04:	d3d8                	sw	a4,36(a5)
    virtio_blk_regs->DriverFeatures = 0x0;
ffffffe000203e06:	00007797          	auipc	a5,0x7
ffffffe000203e0a:	21a78793          	addi	a5,a5,538 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203e0e:	639c                	ld	a5,0(a5)
ffffffe000203e10:	0207a023          	sw	zero,32(a5)
    virtio_blk_regs->Status |= DEVICE_FEATURES_OK;
ffffffe000203e14:	00007797          	auipc	a5,0x7
ffffffe000203e18:	20c78793          	addi	a5,a5,524 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203e1c:	639c                	ld	a5,0(a5)
ffffffe000203e1e:	5bbc                	lw	a5,112(a5)
ffffffe000203e20:	0007871b          	sext.w	a4,a5
ffffffe000203e24:	00007797          	auipc	a5,0x7
ffffffe000203e28:	1fc78793          	addi	a5,a5,508 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203e2c:	639c                	ld	a5,0(a5)
ffffffe000203e2e:	00876713          	ori	a4,a4,8
ffffffe000203e32:	2701                	sext.w	a4,a4
ffffffe000203e34:	dbb8                	sw	a4,112(a5)
    memory_barrier();
ffffffe000203e36:	ee7ff0ef          	jal	ra,ffffffe000203d1c <memory_barrier>
}
ffffffe000203e3a:	0001                	nop
ffffffe000203e3c:	60a2                	ld	ra,8(sp)
ffffffe000203e3e:	6402                	ld	s0,0(sp)
ffffffe000203e40:	0141                	addi	sp,sp,16
ffffffe000203e42:	8082                	ret

ffffffe000203e44 <virtio_blk_queue_init>:

void virtio_blk_queue_init() {
ffffffe000203e44:	7139                	addi	sp,sp,-64
ffffffe000203e46:	fc06                	sd	ra,56(sp)
ffffffe000203e48:	f822                	sd	s0,48(sp)
ffffffe000203e4a:	0080                	addi	s0,sp,64
    virtio_blk_ring.num = VIRTIO_QUEUE_SIZE;
ffffffe000203e4c:	0000b797          	auipc	a5,0xb
ffffffe000203e50:	a0478793          	addi	a5,a5,-1532 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000203e54:	4741                	li	a4,16
ffffffe000203e56:	00e79023          	sh	a4,0(a5)
    
    uint64_t size_of_descs = VIRTIO_QUEUE_SIZE * sizeof(struct virtio_desc);
ffffffe000203e5a:	10000793          	li	a5,256
ffffffe000203e5e:	fef43023          	sd	a5,-32(s0)
    uint64_t size_of_avail = sizeof(struct virtio_avail);
ffffffe000203e62:	02600793          	li	a5,38
ffffffe000203e66:	fcf43c23          	sd	a5,-40(s0)
    uint64_t size_of_used = sizeof(struct virtio_used);
ffffffe000203e6a:	08800793          	li	a5,136
ffffffe000203e6e:	fcf43823          	sd	a5,-48(s0)

    uint64_t pages = alloc_pages(3);
ffffffe000203e72:	450d                	li	a0,3
ffffffe000203e74:	855fc0ef          	jal	ra,ffffffe0002006c8 <alloc_pages>
ffffffe000203e78:	87aa                	mv	a5,a0
ffffffe000203e7a:	fcf43423          	sd	a5,-56(s0)
    virtio_blk_ring.desc = (struct virtio_desc*)(pages);
ffffffe000203e7e:	fc843703          	ld	a4,-56(s0)
ffffffe000203e82:	0000b797          	auipc	a5,0xb
ffffffe000203e86:	9ce78793          	addi	a5,a5,-1586 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000203e8a:	e798                	sd	a4,8(a5)
    virtio_blk_ring.avail = (struct virtio_avail*)(pages + PGSIZE);
ffffffe000203e8c:	fc843703          	ld	a4,-56(s0)
ffffffe000203e90:	6785                	lui	a5,0x1
ffffffe000203e92:	97ba                	add	a5,a5,a4
ffffffe000203e94:	873e                	mv	a4,a5
ffffffe000203e96:	0000b797          	auipc	a5,0xb
ffffffe000203e9a:	9ba78793          	addi	a5,a5,-1606 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000203e9e:	eb98                	sd	a4,16(a5)
    virtio_blk_ring.used = (struct virtio_used*)(pages + 2*PGSIZE);
ffffffe000203ea0:	fc843703          	ld	a4,-56(s0)
ffffffe000203ea4:	6789                	lui	a5,0x2
ffffffe000203ea6:	97ba                	add	a5,a5,a4
ffffffe000203ea8:	873e                	mv	a4,a5
ffffffe000203eaa:	0000b797          	auipc	a5,0xb
ffffffe000203eae:	9a678793          	addi	a5,a5,-1626 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000203eb2:	ef98                	sd	a4,24(a5)
    virtio_blk_ring.avail->flags = VIRTQ_AVAIL_F_NO_INTERRUPT;
ffffffe000203eb4:	0000b797          	auipc	a5,0xb
ffffffe000203eb8:	99c78793          	addi	a5,a5,-1636 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000203ebc:	6b9c                	ld	a5,16(a5)
ffffffe000203ebe:	4705                	li	a4,1
ffffffe000203ec0:	00e79023          	sh	a4,0(a5)

    for (int i = 1; i < VIRTIO_QUEUE_SIZE; i++) {
ffffffe000203ec4:	4785                	li	a5,1
ffffffe000203ec6:	fef42623          	sw	a5,-20(s0)
ffffffe000203eca:	a035                	j	ffffffe000203ef6 <virtio_blk_queue_init+0xb2>
        virtio_blk_ring.desc[i - 1].next = i;
ffffffe000203ecc:	0000b797          	auipc	a5,0xb
ffffffe000203ed0:	98478793          	addi	a5,a5,-1660 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000203ed4:	6798                	ld	a4,8(a5)
ffffffe000203ed6:	fec42783          	lw	a5,-20(s0)
ffffffe000203eda:	0792                	slli	a5,a5,0x4
ffffffe000203edc:	17c1                	addi	a5,a5,-16
ffffffe000203ede:	97ba                	add	a5,a5,a4
ffffffe000203ee0:	fec42703          	lw	a4,-20(s0)
ffffffe000203ee4:	1742                	slli	a4,a4,0x30
ffffffe000203ee6:	9341                	srli	a4,a4,0x30
ffffffe000203ee8:	00e79723          	sh	a4,14(a5)
    for (int i = 1; i < VIRTIO_QUEUE_SIZE; i++) {
ffffffe000203eec:	fec42783          	lw	a5,-20(s0)
ffffffe000203ef0:	2785                	addiw	a5,a5,1
ffffffe000203ef2:	fef42623          	sw	a5,-20(s0)
ffffffe000203ef6:	fec42783          	lw	a5,-20(s0)
ffffffe000203efa:	0007871b          	sext.w	a4,a5
ffffffe000203efe:	47bd                	li	a5,15
ffffffe000203f00:	fce7d6e3          	bge	a5,a4,ffffffe000203ecc <virtio_blk_queue_init+0x88>
    }

    virtio_blk_regs->QueueSel = 0;
ffffffe000203f04:	00007797          	auipc	a5,0x7
ffffffe000203f08:	11c78793          	addi	a5,a5,284 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203f0c:	639c                	ld	a5,0(a5)
ffffffe000203f0e:	0207a823          	sw	zero,48(a5)
    virtio_blk_regs->QueueNum = VIRTIO_QUEUE_SIZE;
ffffffe000203f12:	00007797          	auipc	a5,0x7
ffffffe000203f16:	10e78793          	addi	a5,a5,270 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203f1a:	639c                	ld	a5,0(a5)
ffffffe000203f1c:	4741                	li	a4,16
ffffffe000203f1e:	df98                	sw	a4,56(a5)
    virtio_blk_regs->QueueAvailLow = 0xffffffff & virt_to_phys((uint64_t)virtio_blk_ring.avail);
ffffffe000203f20:	0000b797          	auipc	a5,0xb
ffffffe000203f24:	93078793          	addi	a5,a5,-1744 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000203f28:	6b9c                	ld	a5,16(a5)
ffffffe000203f2a:	0007869b          	sext.w	a3,a5
ffffffe000203f2e:	00007797          	auipc	a5,0x7
ffffffe000203f32:	0f278793          	addi	a5,a5,242 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203f36:	639c                	ld	a5,0(a5)
ffffffe000203f38:	80000737          	lui	a4,0x80000
ffffffe000203f3c:	9f35                	addw	a4,a4,a3
ffffffe000203f3e:	2701                	sext.w	a4,a4
ffffffe000203f40:	08e7a823          	sw	a4,144(a5)
    virtio_blk_regs->QueueAvailHigh = virt_to_phys((uint64_t)virtio_blk_ring.avail) >> 32;
ffffffe000203f44:	0000b797          	auipc	a5,0xb
ffffffe000203f48:	90c78793          	addi	a5,a5,-1780 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000203f4c:	6b9c                	ld	a5,16(a5)
ffffffe000203f4e:	873e                	mv	a4,a5
ffffffe000203f50:	04100793          	li	a5,65
ffffffe000203f54:	07fe                	slli	a5,a5,0x1f
ffffffe000203f56:	97ba                	add	a5,a5,a4
ffffffe000203f58:	0207d713          	srli	a4,a5,0x20
ffffffe000203f5c:	00007797          	auipc	a5,0x7
ffffffe000203f60:	0c478793          	addi	a5,a5,196 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203f64:	639c                	ld	a5,0(a5)
ffffffe000203f66:	2701                	sext.w	a4,a4
ffffffe000203f68:	08e7aa23          	sw	a4,148(a5)
    virtio_blk_regs->QueueDescLow = 0xffffffff & virt_to_phys((uint64_t)virtio_blk_ring.desc);
ffffffe000203f6c:	0000b797          	auipc	a5,0xb
ffffffe000203f70:	8e478793          	addi	a5,a5,-1820 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000203f74:	679c                	ld	a5,8(a5)
ffffffe000203f76:	0007869b          	sext.w	a3,a5
ffffffe000203f7a:	00007797          	auipc	a5,0x7
ffffffe000203f7e:	0a678793          	addi	a5,a5,166 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203f82:	639c                	ld	a5,0(a5)
ffffffe000203f84:	80000737          	lui	a4,0x80000
ffffffe000203f88:	9f35                	addw	a4,a4,a3
ffffffe000203f8a:	2701                	sext.w	a4,a4
ffffffe000203f8c:	08e7a023          	sw	a4,128(a5)
    virtio_blk_regs->QueueDescHigh = virt_to_phys((uint64_t)virtio_blk_ring.desc) >> 32;
ffffffe000203f90:	0000b797          	auipc	a5,0xb
ffffffe000203f94:	8c078793          	addi	a5,a5,-1856 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000203f98:	679c                	ld	a5,8(a5)
ffffffe000203f9a:	873e                	mv	a4,a5
ffffffe000203f9c:	04100793          	li	a5,65
ffffffe000203fa0:	07fe                	slli	a5,a5,0x1f
ffffffe000203fa2:	97ba                	add	a5,a5,a4
ffffffe000203fa4:	0207d713          	srli	a4,a5,0x20
ffffffe000203fa8:	00007797          	auipc	a5,0x7
ffffffe000203fac:	07878793          	addi	a5,a5,120 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203fb0:	639c                	ld	a5,0(a5)
ffffffe000203fb2:	2701                	sext.w	a4,a4
ffffffe000203fb4:	08e7a223          	sw	a4,132(a5)
    virtio_blk_regs->QueueUsedLow = 0xffffffff & virt_to_phys((uint64_t)virtio_blk_ring.used);
ffffffe000203fb8:	0000b797          	auipc	a5,0xb
ffffffe000203fbc:	89878793          	addi	a5,a5,-1896 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000203fc0:	6f9c                	ld	a5,24(a5)
ffffffe000203fc2:	0007869b          	sext.w	a3,a5
ffffffe000203fc6:	00007797          	auipc	a5,0x7
ffffffe000203fca:	05a78793          	addi	a5,a5,90 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203fce:	639c                	ld	a5,0(a5)
ffffffe000203fd0:	80000737          	lui	a4,0x80000
ffffffe000203fd4:	9f35                	addw	a4,a4,a3
ffffffe000203fd6:	2701                	sext.w	a4,a4
ffffffe000203fd8:	0ae7a023          	sw	a4,160(a5)
    virtio_blk_regs->QueueUsedHigh = virt_to_phys((uint64_t)virtio_blk_ring.used) >> 32;
ffffffe000203fdc:	0000b797          	auipc	a5,0xb
ffffffe000203fe0:	87478793          	addi	a5,a5,-1932 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000203fe4:	6f9c                	ld	a5,24(a5)
ffffffe000203fe6:	873e                	mv	a4,a5
ffffffe000203fe8:	04100793          	li	a5,65
ffffffe000203fec:	07fe                	slli	a5,a5,0x1f
ffffffe000203fee:	97ba                	add	a5,a5,a4
ffffffe000203ff0:	0207d713          	srli	a4,a5,0x20
ffffffe000203ff4:	00007797          	auipc	a5,0x7
ffffffe000203ff8:	02c78793          	addi	a5,a5,44 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000203ffc:	639c                	ld	a5,0(a5)
ffffffe000203ffe:	2701                	sext.w	a4,a4
ffffffe000204000:	0ae7a223          	sw	a4,164(a5)
    memory_barrier();
ffffffe000204004:	d19ff0ef          	jal	ra,ffffffe000203d1c <memory_barrier>

    virtio_blk_regs->QueueReady = 1;
ffffffe000204008:	00007797          	auipc	a5,0x7
ffffffe00020400c:	01878793          	addi	a5,a5,24 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000204010:	639c                	ld	a5,0(a5)
ffffffe000204012:	4705                	li	a4,1
ffffffe000204014:	c3f8                	sw	a4,68(a5)
    memory_barrier();
ffffffe000204016:	d07ff0ef          	jal	ra,ffffffe000203d1c <memory_barrier>
}
ffffffe00020401a:	0001                	nop
ffffffe00020401c:	70e2                	ld	ra,56(sp)
ffffffe00020401e:	7442                	ld	s0,48(sp)
ffffffe000204020:	6121                	addi	sp,sp,64
ffffffe000204022:	8082                	ret

ffffffe000204024 <virtio_blk_config_init>:

void virtio_blk_config_init() {
ffffffe000204024:	1101                	addi	sp,sp,-32
ffffffe000204026:	ec22                	sd	s0,24(sp)
ffffffe000204028:	1000                	addi	s0,sp,32
    volatile struct virtio_blk_config *config = (struct virtio_blk_config*)(&virtio_blk_regs->Config);
ffffffe00020402a:	00007797          	auipc	a5,0x7
ffffffe00020402e:	ff678793          	addi	a5,a5,-10 # ffffffe00020b020 <virtio_blk_regs>
ffffffe000204032:	639c                	ld	a5,0(a5)
ffffffe000204034:	10078793          	addi	a5,a5,256
ffffffe000204038:	fef43423          	sd	a5,-24(s0)
    uint64_t capacity = ((uint64_t)config->capacity_hi << 32) | config->capacity_lo;
ffffffe00020403c:	fe843783          	ld	a5,-24(s0)
ffffffe000204040:	43dc                	lw	a5,4(a5)
ffffffe000204042:	2781                	sext.w	a5,a5
ffffffe000204044:	1782                	slli	a5,a5,0x20
ffffffe000204046:	9381                	srli	a5,a5,0x20
ffffffe000204048:	02079713          	slli	a4,a5,0x20
ffffffe00020404c:	fe843783          	ld	a5,-24(s0)
ffffffe000204050:	439c                	lw	a5,0(a5)
ffffffe000204052:	2781                	sext.w	a5,a5
ffffffe000204054:	1782                	slli	a5,a5,0x20
ffffffe000204056:	9381                	srli	a5,a5,0x20
ffffffe000204058:	8fd9                	or	a5,a5,a4
ffffffe00020405a:	fef43023          	sd	a5,-32(s0)
}
ffffffe00020405e:	0001                	nop
ffffffe000204060:	6462                	ld	s0,24(sp)
ffffffe000204062:	6105                	addi	sp,sp,32
ffffffe000204064:	8082                	ret

ffffffe000204066 <virtio_blk_cmd>:

char virtio_blk_status;
struct virtio_blk_req virtio_blk_req;

void virtio_blk_cmd(uint32_t type, uint32_t sector, void* buf) {
ffffffe000204066:	1101                	addi	sp,sp,-32
ffffffe000204068:	ec06                	sd	ra,24(sp)
ffffffe00020406a:	e822                	sd	s0,16(sp)
ffffffe00020406c:	1000                	addi	s0,sp,32
ffffffe00020406e:	87aa                	mv	a5,a0
ffffffe000204070:	872e                	mv	a4,a1
ffffffe000204072:	fec43023          	sd	a2,-32(s0)
ffffffe000204076:	fef42623          	sw	a5,-20(s0)
ffffffe00020407a:	87ba                	mv	a5,a4
ffffffe00020407c:	fef42423          	sw	a5,-24(s0)
	virtio_blk_req.type = type;
ffffffe000204080:	0000a797          	auipc	a5,0xa
ffffffe000204084:	7f078793          	addi	a5,a5,2032 # ffffffe00020e870 <virtio_blk_req>
ffffffe000204088:	fec42703          	lw	a4,-20(s0)
ffffffe00020408c:	c398                	sw	a4,0(a5)
    virtio_blk_req.sector = sector;
ffffffe00020408e:	fe846703          	lwu	a4,-24(s0)
ffffffe000204092:	0000a797          	auipc	a5,0xa
ffffffe000204096:	7de78793          	addi	a5,a5,2014 # ffffffe00020e870 <virtio_blk_req>
ffffffe00020409a:	e798                	sd	a4,8(a5)

    virtio_blk_ring.desc[0].addr = virt_to_phys((uint64_t)&virtio_blk_req);
ffffffe00020409c:	0000a697          	auipc	a3,0xa
ffffffe0002040a0:	7d468693          	addi	a3,a3,2004 # ffffffe00020e870 <virtio_blk_req>
ffffffe0002040a4:	0000a797          	auipc	a5,0xa
ffffffe0002040a8:	7ac78793          	addi	a5,a5,1964 # ffffffe00020e850 <virtio_blk_ring>
ffffffe0002040ac:	679c                	ld	a5,8(a5)
ffffffe0002040ae:	04100713          	li	a4,65
ffffffe0002040b2:	077e                	slli	a4,a4,0x1f
ffffffe0002040b4:	9736                	add	a4,a4,a3
ffffffe0002040b6:	e398                	sd	a4,0(a5)
    virtio_blk_ring.desc[0].len = sizeof(struct virtio_blk_req);
ffffffe0002040b8:	0000a797          	auipc	a5,0xa
ffffffe0002040bc:	79878793          	addi	a5,a5,1944 # ffffffe00020e850 <virtio_blk_ring>
ffffffe0002040c0:	679c                	ld	a5,8(a5)
ffffffe0002040c2:	4741                	li	a4,16
ffffffe0002040c4:	c798                	sw	a4,8(a5)
    virtio_blk_ring.desc[0].flags = VIRTQ_DESC_F_NEXT;
ffffffe0002040c6:	0000a797          	auipc	a5,0xa
ffffffe0002040ca:	78a78793          	addi	a5,a5,1930 # ffffffe00020e850 <virtio_blk_ring>
ffffffe0002040ce:	679c                	ld	a5,8(a5)
ffffffe0002040d0:	4705                	li	a4,1
ffffffe0002040d2:	00e79623          	sh	a4,12(a5)
    virtio_blk_ring.desc[0].next = 1;
ffffffe0002040d6:	0000a797          	auipc	a5,0xa
ffffffe0002040da:	77a78793          	addi	a5,a5,1914 # ffffffe00020e850 <virtio_blk_ring>
ffffffe0002040de:	679c                	ld	a5,8(a5)
ffffffe0002040e0:	4705                	li	a4,1
ffffffe0002040e2:	00e79723          	sh	a4,14(a5)

    virtio_blk_ring.desc[1].addr = virt_to_phys((uint64_t)buf);
ffffffe0002040e6:	fe043683          	ld	a3,-32(s0)
ffffffe0002040ea:	0000a797          	auipc	a5,0xa
ffffffe0002040ee:	76678793          	addi	a5,a5,1894 # ffffffe00020e850 <virtio_blk_ring>
ffffffe0002040f2:	679c                	ld	a5,8(a5)
ffffffe0002040f4:	07c1                	addi	a5,a5,16
ffffffe0002040f6:	04100713          	li	a4,65
ffffffe0002040fa:	077e                	slli	a4,a4,0x1f
ffffffe0002040fc:	9736                	add	a4,a4,a3
ffffffe0002040fe:	e398                	sd	a4,0(a5)
    virtio_blk_ring.desc[1].len = VIRTIO_BLK_SECTOR_SIZE;
ffffffe000204100:	0000a797          	auipc	a5,0xa
ffffffe000204104:	75078793          	addi	a5,a5,1872 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000204108:	679c                	ld	a5,8(a5)
ffffffe00020410a:	07c1                	addi	a5,a5,16
ffffffe00020410c:	20000713          	li	a4,512
ffffffe000204110:	c798                	sw	a4,8(a5)
    if (type == VIRTIO_BLK_T_IN) {
ffffffe000204112:	fec42783          	lw	a5,-20(s0)
ffffffe000204116:	2781                	sext.w	a5,a5
ffffffe000204118:	eb99                	bnez	a5,ffffffe00020412e <virtio_blk_cmd+0xc8>
        virtio_blk_ring.desc[1].flags = VIRTQ_DESC_F_WRITE | VIRTQ_DESC_F_NEXT; 
ffffffe00020411a:	0000a797          	auipc	a5,0xa
ffffffe00020411e:	73678793          	addi	a5,a5,1846 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000204122:	679c                	ld	a5,8(a5)
ffffffe000204124:	07c1                	addi	a5,a5,16
ffffffe000204126:	470d                	li	a4,3
ffffffe000204128:	00e79623          	sh	a4,12(a5)
ffffffe00020412c:	a811                	j	ffffffe000204140 <virtio_blk_cmd+0xda>
    } else {
        virtio_blk_ring.desc[1].flags = VIRTQ_DESC_F_NEXT;
ffffffe00020412e:	0000a797          	auipc	a5,0xa
ffffffe000204132:	72278793          	addi	a5,a5,1826 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000204136:	679c                	ld	a5,8(a5)
ffffffe000204138:	07c1                	addi	a5,a5,16
ffffffe00020413a:	4705                	li	a4,1
ffffffe00020413c:	00e79623          	sh	a4,12(a5)
    }
    virtio_blk_ring.desc[1].next = 2;
ffffffe000204140:	0000a797          	auipc	a5,0xa
ffffffe000204144:	71078793          	addi	a5,a5,1808 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000204148:	679c                	ld	a5,8(a5)
ffffffe00020414a:	07c1                	addi	a5,a5,16
ffffffe00020414c:	4709                	li	a4,2
ffffffe00020414e:	00e79723          	sh	a4,14(a5)

    virtio_blk_ring.desc[2].addr = virt_to_phys((uint64_t)&virtio_blk_status);
ffffffe000204152:	00007697          	auipc	a3,0x7
ffffffe000204156:	ede68693          	addi	a3,a3,-290 # ffffffe00020b030 <virtio_blk_status>
ffffffe00020415a:	0000a797          	auipc	a5,0xa
ffffffe00020415e:	6f678793          	addi	a5,a5,1782 # ffffffe00020e850 <virtio_blk_ring>
ffffffe000204162:	679c                	ld	a5,8(a5)
ffffffe000204164:	02078793          	addi	a5,a5,32
ffffffe000204168:	04100713          	li	a4,65
ffffffe00020416c:	077e                	slli	a4,a4,0x1f
ffffffe00020416e:	9736                	add	a4,a4,a3
ffffffe000204170:	e398                	sd	a4,0(a5)
    virtio_blk_ring.desc[2].len = sizeof(virtio_blk_status);
ffffffe000204172:	0000a797          	auipc	a5,0xa
ffffffe000204176:	6de78793          	addi	a5,a5,1758 # ffffffe00020e850 <virtio_blk_ring>
ffffffe00020417a:	679c                	ld	a5,8(a5)
ffffffe00020417c:	02078793          	addi	a5,a5,32
ffffffe000204180:	4705                	li	a4,1
ffffffe000204182:	c798                	sw	a4,8(a5)
    virtio_blk_ring.desc[2].flags = VIRTQ_DESC_F_WRITE;
ffffffe000204184:	0000a797          	auipc	a5,0xa
ffffffe000204188:	6cc78793          	addi	a5,a5,1740 # ffffffe00020e850 <virtio_blk_ring>
ffffffe00020418c:	679c                	ld	a5,8(a5)
ffffffe00020418e:	02078793          	addi	a5,a5,32
ffffffe000204192:	4709                	li	a4,2
ffffffe000204194:	00e79623          	sh	a4,12(a5)

    virtio_blk_regs->Status |= DEVICE_DRIVER_OK;
ffffffe000204198:	00007797          	auipc	a5,0x7
ffffffe00020419c:	e8878793          	addi	a5,a5,-376 # ffffffe00020b020 <virtio_blk_regs>
ffffffe0002041a0:	639c                	ld	a5,0(a5)
ffffffe0002041a2:	5bbc                	lw	a5,112(a5)
ffffffe0002041a4:	0007871b          	sext.w	a4,a5
ffffffe0002041a8:	00007797          	auipc	a5,0x7
ffffffe0002041ac:	e7878793          	addi	a5,a5,-392 # ffffffe00020b020 <virtio_blk_regs>
ffffffe0002041b0:	639c                	ld	a5,0(a5)
ffffffe0002041b2:	00476713          	ori	a4,a4,4
ffffffe0002041b6:	2701                	sext.w	a4,a4
ffffffe0002041b8:	dbb8                	sw	a4,112(a5)

    virtio_blk_ring.avail->ring[(virtio_blk_ring.avail->idx + 1) % VIRTIO_QUEUE_SIZE] = 0;
ffffffe0002041ba:	0000a797          	auipc	a5,0xa
ffffffe0002041be:	69678793          	addi	a5,a5,1686 # ffffffe00020e850 <virtio_blk_ring>
ffffffe0002041c2:	6b94                	ld	a3,16(a5)
ffffffe0002041c4:	0000a797          	auipc	a5,0xa
ffffffe0002041c8:	68c78793          	addi	a5,a5,1676 # ffffffe00020e850 <virtio_blk_ring>
ffffffe0002041cc:	6b9c                	ld	a5,16(a5)
ffffffe0002041ce:	0027d783          	lhu	a5,2(a5)
ffffffe0002041d2:	2781                	sext.w	a5,a5
ffffffe0002041d4:	2785                	addiw	a5,a5,1
ffffffe0002041d6:	2781                	sext.w	a5,a5
ffffffe0002041d8:	873e                	mv	a4,a5
ffffffe0002041da:	41f7579b          	sraiw	a5,a4,0x1f
ffffffe0002041de:	01c7d79b          	srliw	a5,a5,0x1c
ffffffe0002041e2:	9f3d                	addw	a4,a4,a5
ffffffe0002041e4:	8b3d                	andi	a4,a4,15
ffffffe0002041e6:	40f707bb          	subw	a5,a4,a5
ffffffe0002041ea:	2781                	sext.w	a5,a5
ffffffe0002041ec:	0786                	slli	a5,a5,0x1
ffffffe0002041ee:	97b6                	add	a5,a5,a3
ffffffe0002041f0:	00079223          	sh	zero,4(a5)
    virtio_blk_ring.avail->idx += 1;
ffffffe0002041f4:	0000a797          	auipc	a5,0xa
ffffffe0002041f8:	65c78793          	addi	a5,a5,1628 # ffffffe00020e850 <virtio_blk_ring>
ffffffe0002041fc:	6b9c                	ld	a5,16(a5)
ffffffe0002041fe:	0027d703          	lhu	a4,2(a5)
ffffffe000204202:	0000a797          	auipc	a5,0xa
ffffffe000204206:	64e78793          	addi	a5,a5,1614 # ffffffe00020e850 <virtio_blk_ring>
ffffffe00020420a:	6b9c                	ld	a5,16(a5)
ffffffe00020420c:	2705                	addiw	a4,a4,1 # ffffffff80000001 <VM_END+0x80000001>
ffffffe00020420e:	1742                	slli	a4,a4,0x30
ffffffe000204210:	9341                	srli	a4,a4,0x30
ffffffe000204212:	00e79123          	sh	a4,2(a5)

    virtio_blk_regs->QueueNotify = 0;
ffffffe000204216:	00007797          	auipc	a5,0x7
ffffffe00020421a:	e0a78793          	addi	a5,a5,-502 # ffffffe00020b020 <virtio_blk_regs>
ffffffe00020421e:	639c                	ld	a5,0(a5)
ffffffe000204220:	0407a823          	sw	zero,80(a5)
    memory_barrier();
ffffffe000204224:	af9ff0ef          	jal	ra,ffffffe000203d1c <memory_barrier>
}
ffffffe000204228:	0001                	nop
ffffffe00020422a:	60e2                	ld	ra,24(sp)
ffffffe00020422c:	6442                	ld	s0,16(sp)
ffffffe00020422e:	6105                	addi	sp,sp,32
ffffffe000204230:	8082                	ret

ffffffe000204232 <virtio_blk_read_sector>:

void virtio_blk_read_sector(uint64_t sector, void *buf) {
ffffffe000204232:	7179                	addi	sp,sp,-48
ffffffe000204234:	f406                	sd	ra,40(sp)
ffffffe000204236:	f022                	sd	s0,32(sp)
ffffffe000204238:	1800                	addi	s0,sp,48
ffffffe00020423a:	fca43c23          	sd	a0,-40(s0)
ffffffe00020423e:	fcb43823          	sd	a1,-48(s0)
    uint64_t original_idx = virtio_blk_ring.used->idx;
ffffffe000204242:	0000a797          	auipc	a5,0xa
ffffffe000204246:	60e78793          	addi	a5,a5,1550 # ffffffe00020e850 <virtio_blk_ring>
ffffffe00020424a:	6f9c                	ld	a5,24(a5)
ffffffe00020424c:	0027d783          	lhu	a5,2(a5)
ffffffe000204250:	fef43423          	sd	a5,-24(s0)
    virtio_blk_cmd(VIRTIO_BLK_T_IN, sector, buf);
ffffffe000204254:	fd843783          	ld	a5,-40(s0)
ffffffe000204258:	2781                	sext.w	a5,a5
ffffffe00020425a:	fd043603          	ld	a2,-48(s0)
ffffffe00020425e:	85be                	mv	a1,a5
ffffffe000204260:	4501                	li	a0,0
ffffffe000204262:	e05ff0ef          	jal	ra,ffffffe000204066 <virtio_blk_cmd>
    while (1) {
        if (virtio_blk_ring.used->idx != original_idx) {
ffffffe000204266:	0000a797          	auipc	a5,0xa
ffffffe00020426a:	5ea78793          	addi	a5,a5,1514 # ffffffe00020e850 <virtio_blk_ring>
ffffffe00020426e:	6f9c                	ld	a5,24(a5)
ffffffe000204270:	0027d783          	lhu	a5,2(a5)
ffffffe000204274:	873e                	mv	a4,a5
ffffffe000204276:	fe843783          	ld	a5,-24(s0)
ffffffe00020427a:	00e79363          	bne	a5,a4,ffffffe000204280 <virtio_blk_read_sector+0x4e>
ffffffe00020427e:	b7e5                	j	ffffffe000204266 <virtio_blk_read_sector+0x34>
            break;
ffffffe000204280:	0001                	nop
        }
    }
}
ffffffe000204282:	0001                	nop
ffffffe000204284:	70a2                	ld	ra,40(sp)
ffffffe000204286:	7402                	ld	s0,32(sp)
ffffffe000204288:	6145                	addi	sp,sp,48
ffffffe00020428a:	8082                	ret

ffffffe00020428c <virtio_blk_write_sector>:

void virtio_blk_write_sector(uint64_t sector, const void *buf) {
ffffffe00020428c:	7179                	addi	sp,sp,-48
ffffffe00020428e:	f406                	sd	ra,40(sp)
ffffffe000204290:	f022                	sd	s0,32(sp)
ffffffe000204292:	1800                	addi	s0,sp,48
ffffffe000204294:	fca43c23          	sd	a0,-40(s0)
ffffffe000204298:	fcb43823          	sd	a1,-48(s0)
    uint64_t original_idx = virtio_blk_ring.used->idx;
ffffffe00020429c:	0000a797          	auipc	a5,0xa
ffffffe0002042a0:	5b478793          	addi	a5,a5,1460 # ffffffe00020e850 <virtio_blk_ring>
ffffffe0002042a4:	6f9c                	ld	a5,24(a5)
ffffffe0002042a6:	0027d783          	lhu	a5,2(a5)
ffffffe0002042aa:	fef43423          	sd	a5,-24(s0)
    virtio_blk_cmd(VIRTIO_BLK_T_OUT, sector, (void*)buf);
ffffffe0002042ae:	fd843783          	ld	a5,-40(s0)
ffffffe0002042b2:	2781                	sext.w	a5,a5
ffffffe0002042b4:	fd043603          	ld	a2,-48(s0)
ffffffe0002042b8:	85be                	mv	a1,a5
ffffffe0002042ba:	4505                	li	a0,1
ffffffe0002042bc:	dabff0ef          	jal	ra,ffffffe000204066 <virtio_blk_cmd>
    while (1) {
        if (virtio_blk_ring.used->idx != original_idx) {
ffffffe0002042c0:	0000a797          	auipc	a5,0xa
ffffffe0002042c4:	59078793          	addi	a5,a5,1424 # ffffffe00020e850 <virtio_blk_ring>
ffffffe0002042c8:	6f9c                	ld	a5,24(a5)
ffffffe0002042ca:	0027d783          	lhu	a5,2(a5)
ffffffe0002042ce:	873e                	mv	a4,a5
ffffffe0002042d0:	fe843783          	ld	a5,-24(s0)
ffffffe0002042d4:	00e79363          	bne	a5,a4,ffffffe0002042da <virtio_blk_write_sector+0x4e>
ffffffe0002042d8:	b7e5                	j	ffffffe0002042c0 <virtio_blk_write_sector+0x34>
            break;
ffffffe0002042da:	0001                	nop
        }
    }
}
ffffffe0002042dc:	0001                	nop
ffffffe0002042de:	70a2                	ld	ra,40(sp)
ffffffe0002042e0:	7402                	ld	s0,32(sp)
ffffffe0002042e2:	6145                	addi	sp,sp,48
ffffffe0002042e4:	8082                	ret

ffffffe0002042e6 <virtio_blk_init>:

void virtio_blk_init() {
ffffffe0002042e6:	de010113          	addi	sp,sp,-544
ffffffe0002042ea:	20113c23          	sd	ra,536(sp)
ffffffe0002042ee:	20813823          	sd	s0,528(sp)
ffffffe0002042f2:	1400                	addi	s0,sp,544
    // First, tell the device that the driver is ok
    virtio_blk_driver_init();
ffffffe0002042f4:	a57ff0ef          	jal	ra,ffffffe000203d4a <virtio_blk_driver_init>
    // Second, initialize the features
    virtio_blk_feature_init();
ffffffe0002042f8:	abbff0ef          	jal	ra,ffffffe000203db2 <virtio_blk_feature_init>
    // Then, initialize the configs
    virtio_blk_config_init();
ffffffe0002042fc:	d29ff0ef          	jal	ra,ffffffe000204024 <virtio_blk_config_init>
    // Now, start initialize the vring
    virtio_blk_queue_init();
ffffffe000204300:	b45ff0ef          	jal	ra,ffffffe000203e44 <virtio_blk_queue_init>

    char buf[VIRTIO_BLK_SECTOR_SIZE];

    virtio_blk_read_sector(0, buf);
ffffffe000204304:	df040793          	addi	a5,s0,-528
ffffffe000204308:	85be                	mv	a1,a5
ffffffe00020430a:	4501                	li	a0,0
ffffffe00020430c:	f27ff0ef          	jal	ra,ffffffe000204232 <virtio_blk_read_sector>

    // test if the disk is added properly
    char boot_signature[2];
    boot_signature[0] = buf[510];
ffffffe000204310:	fee44783          	lbu	a5,-18(s0)
ffffffe000204314:	def40423          	sb	a5,-536(s0)
    boot_signature[1] = buf[511];
ffffffe000204318:	fef44783          	lbu	a5,-17(s0)
ffffffe00020431c:	def404a3          	sb	a5,-535(s0)

    if (boot_signature[0] != 0x55 || boot_signature[1] != 0xaa) {
ffffffe000204320:	de844783          	lbu	a5,-536(s0)
ffffffe000204324:	873e                	mv	a4,a5
ffffffe000204326:	05500793          	li	a5,85
ffffffe00020432a:	00f71963          	bne	a4,a5,ffffffe00020433c <virtio_blk_init+0x56>
ffffffe00020432e:	de944783          	lbu	a5,-535(s0)
ffffffe000204332:	873e                	mv	a4,a5
ffffffe000204334:	0aa00793          	li	a5,170
ffffffe000204338:	02f70363          	beq	a4,a5,ffffffe00020435e <virtio_blk_init+0x78>
        Err("[S] mbr boot signature not found!");
ffffffe00020433c:	00001697          	auipc	a3,0x1
ffffffe000204340:	3c468693          	addi	a3,a3,964 # ffffffe000205700 <__func__.0>
ffffffe000204344:	08a00613          	li	a2,138
ffffffe000204348:	00001597          	auipc	a1,0x1
ffffffe00020434c:	34858593          	addi	a1,a1,840 # ffffffe000205690 <__func__.0+0xa8>
ffffffe000204350:	00001517          	auipc	a0,0x1
ffffffe000204354:	35050513          	addi	a0,a0,848 # ffffffe0002056a0 <__func__.0+0xb8>
ffffffe000204358:	cc8fe0ef          	jal	ra,ffffffe000202820 <printk>
ffffffe00020435c:	a001                	j	ffffffe00020435c <virtio_blk_init+0x76>
    }

    printk("...virtio_blk_init done!\n");
ffffffe00020435e:	00001517          	auipc	a0,0x1
ffffffe000204362:	38250513          	addi	a0,a0,898 # ffffffe0002056e0 <__func__.0+0xf8>
ffffffe000204366:	cbafe0ef          	jal	ra,ffffffe000202820 <printk>
}
ffffffe00020436a:	0001                	nop
ffffffe00020436c:	21813083          	ld	ra,536(sp)
ffffffe000204370:	21013403          	ld	s0,528(sp)
ffffffe000204374:	22010113          	addi	sp,sp,544
ffffffe000204378:	8082                	ret

ffffffe00020437a <virtio_dev_test>:

int virtio_dev_test(uint64_t virtio_addr) {
ffffffe00020437a:	7179                	addi	sp,sp,-48
ffffffe00020437c:	f406                	sd	ra,40(sp)
ffffffe00020437e:	f022                	sd	s0,32(sp)
ffffffe000204380:	1800                	addi	s0,sp,48
ffffffe000204382:	fca43c23          	sd	a0,-40(s0)
    void *virtio_space = (char*)(virtio_addr);
ffffffe000204386:	fd843783          	ld	a5,-40(s0)
ffffffe00020438a:	fef43423          	sd	a5,-24(s0)

    struct virtio_regs *virtio_header = virtio_space;
ffffffe00020438e:	fe843783          	ld	a5,-24(s0)
ffffffe000204392:	fef43023          	sd	a5,-32(s0)
    if (in32(&virtio_header->DeviceID) == ID_VIRTIO_BLK) {
ffffffe000204396:	fe043783          	ld	a5,-32(s0)
ffffffe00020439a:	07a1                	addi	a5,a5,8
ffffffe00020439c:	853e                	mv	a0,a5
ffffffe00020439e:	95fff0ef          	jal	ra,ffffffe000203cfc <in32>
ffffffe0002043a2:	87aa                	mv	a5,a0
ffffffe0002043a4:	2781                	sext.w	a5,a5
ffffffe0002043a6:	873e                	mv	a4,a5
ffffffe0002043a8:	4789                	li	a5,2
ffffffe0002043aa:	00f71963          	bne	a4,a5,ffffffe0002043bc <virtio_dev_test+0x42>
        virtio_blk_regs = virtio_space;
ffffffe0002043ae:	00007797          	auipc	a5,0x7
ffffffe0002043b2:	c7278793          	addi	a5,a5,-910 # ffffffe00020b020 <virtio_blk_regs>
ffffffe0002043b6:	fe843703          	ld	a4,-24(s0)
ffffffe0002043ba:	e398                	sd	a4,0(a5)
    }

    return 0;
ffffffe0002043bc:	4781                	li	a5,0
}
ffffffe0002043be:	853e                	mv	a0,a5
ffffffe0002043c0:	70a2                	ld	ra,40(sp)
ffffffe0002043c2:	7402                	ld	s0,32(sp)
ffffffe0002043c4:	6145                	addi	sp,sp,48
ffffffe0002043c6:	8082                	ret

ffffffe0002043c8 <virtio_dev_init>:

void virtio_dev_init() {
ffffffe0002043c8:	1101                	addi	sp,sp,-32
ffffffe0002043ca:	ec06                	sd	ra,24(sp)
ffffffe0002043cc:	e822                	sd	s0,16(sp)
ffffffe0002043ce:	1000                	addi	s0,sp,32
    for (int i = 0; i < VIRTIO_COUNT; i++) {
ffffffe0002043d0:	fe042623          	sw	zero,-20(s0)
ffffffe0002043d4:	a815                	j	ffffffe000204408 <virtio_dev_init+0x40>
        uint64_t addr = VIRTIO_START + i * VIRTIO_SIZE;
ffffffe0002043d6:	fec42783          	lw	a5,-20(s0)
ffffffe0002043da:	873e                	mv	a4,a5
ffffffe0002043dc:	67c1                	lui	a5,0x10
ffffffe0002043de:	2785                	addiw	a5,a5,1 # 10001 <PGSIZE+0xf001>
ffffffe0002043e0:	9fb9                	addw	a5,a5,a4
ffffffe0002043e2:	2781                	sext.w	a5,a5
ffffffe0002043e4:	00c7979b          	slliw	a5,a5,0xc
ffffffe0002043e8:	2781                	sext.w	a5,a5
ffffffe0002043ea:	fef43023          	sd	a5,-32(s0)
        virtio_dev_test(io_to_virt(addr));
ffffffe0002043ee:	fe043503          	ld	a0,-32(s0)
ffffffe0002043f2:	93dff0ef          	jal	ra,ffffffe000203d2e <io_to_virt>
ffffffe0002043f6:	87aa                	mv	a5,a0
ffffffe0002043f8:	853e                	mv	a0,a5
ffffffe0002043fa:	f81ff0ef          	jal	ra,ffffffe00020437a <virtio_dev_test>
    for (int i = 0; i < VIRTIO_COUNT; i++) {
ffffffe0002043fe:	fec42783          	lw	a5,-20(s0)
ffffffe000204402:	2785                	addiw	a5,a5,1
ffffffe000204404:	fef42623          	sw	a5,-20(s0)
ffffffe000204408:	fec42783          	lw	a5,-20(s0)
ffffffe00020440c:	0007871b          	sext.w	a4,a5
ffffffe000204410:	479d                	li	a5,7
ffffffe000204412:	fce7d2e3          	bge	a5,a4,ffffffe0002043d6 <virtio_dev_init+0xe>
    }

    if (virtio_blk_regs) {
ffffffe000204416:	00007797          	auipc	a5,0x7
ffffffe00020441a:	c0a78793          	addi	a5,a5,-1014 # ffffffe00020b020 <virtio_blk_regs>
ffffffe00020441e:	639c                	ld	a5,0(a5)
ffffffe000204420:	c399                	beqz	a5,ffffffe000204426 <virtio_dev_init+0x5e>
        virtio_blk_init();
ffffffe000204422:	ec5ff0ef          	jal	ra,ffffffe0002042e6 <virtio_blk_init>
    }
ffffffe000204426:	0001                	nop
ffffffe000204428:	60e2                	ld	ra,24(sp)
ffffffe00020442a:	6442                	ld	s0,16(sp)
ffffffe00020442c:	6105                	addi	sp,sp,32
ffffffe00020442e:	8082                	ret
