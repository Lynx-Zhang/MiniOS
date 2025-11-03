# 通过 export 导出环境变量，供所有子 `Makefile` 使用
export

# 定义 RISC-V 交叉编译工具链的前缀，`CROSS` 表示使用 `riscv64-linux-gnu-` 工具链
CROSS	:=	riscv64-linux-gnu-
# 定义编译器、链接器、目标文件转换和反汇编工具
GCC		:=	$(CROSS)gcc        # 使用 RISC-V GCC 编译器
LD		:=	$(CROSS)ld         # 使用 RISC-V 链接器
OBJCOPY	:=	$(CROSS)objcopy    # 使用 objcopy 工具转换目标文件格式
OBJDUMP	:=	$(CROSS)objdump    # 使用 objdump 工具生成反汇编文件

# 定义 RISC-V 的 ISA（指令集架构）和 ABI（应用二进制接口）
ISA		:=	rv64imafdc_zifencei       # RV64 指令集，支持整数、乘法、原子指令、浮点数和双精度浮点数
ABI		:=	lp64              # Linux 平台 64 位 ABI

# 包含路径，INCLUDE 变量包含项目根目录下的 include 和 arch/riscv/include 目录
INCLUDE	:=	-I $(shell pwd)/include -I $(shell pwd)/arch/riscv/include

# C 编译选项，指定架构、ABI、模型、禁止内置函数、使用静态链接库等
CF		:=	-march=$(ISA) -mabi=$(ABI) -mcmodel=medany -fno-builtin -ffunction-sections -fdata-sections \
	-nostartfiles -nostdlib -nostdinc -static -lgcc -Wl,--nmagic -Wl,--gc-sections -g -fno-pie
# 最终的 C 编译选项，包含了 CF 和 INCLUDE 中定义的内容
TEST_SCHED  :=  0
LOG     := 1
CFLAG   :=  $(CF) $(INCLUDE) -DTEST_SCHED=$(TEST_SCHED) -DLOG=$(LOG)

# .PHONY 表示后面列出的目标是伪目标，不是文件
.PHONY: all run debug clean

# 默认目标是 all，先执行 clean，再编译 lib、init 和 arch/riscv 目录下的代码
all: clean
	$(MAKE) -C lib all       # 进入 lib 目录执行 Makefile 中的 all 目标
	$(MAKE) -C init all      # 进入 init 目录执行 Makefile 中的 all 目标
	$(MAKE) -C user all      # 进入 user 目录执行 Makefile 中的 all 目标
	$(MAKE) -C fs all      # 进入 fs 目录执行 Makefile 中的 all 目标
	$(MAKE) -C arch/riscv all # 进入 arch/riscv 目录执行 Makefile 中的 all 目标
	@echo -e '\n'Build Finished OK  # 打印 Build Finished OK 表示编译完成

# 运行目标 run，首先执行 all 目标编译项目，随后启动 QEMU 模拟器运行 vmlinux 内核映像
# run: all
# 	@echo Launch qemu...    # 打印 Launch qemu... 提示信息
# 	@qemu-system-riscv64 -nographic -machine virt -kernel vmlinux -bios default  # 启动 QEMU

# # 调试目标 debug，执行 all 目标编译项目，然后启动 QEMU 进入调试模式
# debug: all
# 	@pkill qemu-system-riscv64 || true  # 终止所有正在运行的 QEMU 进程
# 	@echo Launch qemu for debug...  # 打印 Launch qemu for debug 提示信息
# 	@qemu-system-riscv64 -nographic -machine virt -kernel vmlinux -bios default -S -s # 进入调试模式 (-S 暂停 CPU，-s 启动 GDB 远程调试)

run: all
	@echo Launch qemu...
	@qemu-system-riscv64 -nographic -machine virt -kernel vmlinux -bios default \
		-global virtio-mmio.force-legacy=false \
		-drive file=disk.img,if=none,format=raw,id=hd0 \
		-device virtio-blk-device,drive=hd0

debug: all
	@echo Launch qemu for debug...
	@qemu-system-riscv64 -nographic -machine virt -kernel vmlinux -bios default \
		-global virtio-mmio.force-legacy=false \
		-drive file=disk.img,if=none,format=raw,id=hd0 \
		-device virtio-blk-device,drive=hd0 -S -s
# 清理目标，递归调用 lib、init 和 arch/riscv 目录中的 clean 目标，并删除生成的文件
clean:
	$(MAKE) -C lib clean    # 进入 lib 目录执行 Makefile 中的 clean 目标
	$(MAKE) -C init clean   # 进入 init 目录执行 Makefile 中的 clean 目标
	$(MAKE) -C arch/riscv clean # 进入 arch/riscv 目录执行 Makefile 中的 clean 目标
	$(MAKE) -C user clean
	$(MAKE) -C fs clean
	$(shell test -f vmlinux && rm vmlinux)      # 如果存在 vmlinux 文件，则删除
	$(shell test -f vmlinux.asm && rm vmlinux.asm) # 如果存在 vmlinux.asm 文件，则删除
	$(shell test -f System.map && rm System.map)  # 如果存在 System.map 文件，则删除
	@echo -e '\n'Clean Finished  # 打印 Clean Finished 表示清理完成
