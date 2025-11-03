#include <stdint.h>
#include <stddef.h>
#include "proc.h"
#include "printk.h"
unsigned int sys_write(unsigned int fd, const char* buf, size_t count);
unsigned int sys_getpid();