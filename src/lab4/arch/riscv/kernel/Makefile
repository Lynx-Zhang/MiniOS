# 寻找所有的汇编文件 (.S) 并排序
ASM_SRC		= $(sort $(wildcard *.S))
# 寻找所有的 C 文件 (.c) 并排序
C_SRC       = $(sort $(wildcard *.c))
# 将 .S 和 .c 文件转换为 .o 文件的列表
OBJ		    = $(patsubst %.S,%.o,$(ASM_SRC)) $(patsubst %.c,%.o,$(C_SRC))

# 构建所有的目标文件 .o
all: $(OBJ)

# 将 .S 汇编文件编译为 .o 文件
%.o: %.S
	${GCC} ${CFLAG} -c $<

# 将 .c C 文件编译为 .o 文件
%.o: %.c
	${GCC} ${CFLAG} -c $<

# 清理 .o 文件
clean:
	$(shell rm *.o 2>/dev/null)
