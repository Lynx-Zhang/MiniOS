# 获取所有的 .c 文件
C_SRC       = $(sort $(wildcard *.c))
# 将 .c 文件生成对应的 .o 文件
OBJ		    = $(patsubst %.c,%.o,$(C_SRC))
# 目标：生成所有的 .o 文件
all: $(OBJ)
# 规则：将 .c 文件编译为 .o 文件
%.o: %.c
	${GCC} ${CFLAG} -c $<
# 清理生成的 .o 文件
clean:
	$(shell rm *.o 2>/dev/null)

