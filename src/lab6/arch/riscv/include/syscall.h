#ifndef _SYSCALL_H
#define _SYSCALL_H

#include <stdint.h>
#include <stddef.h>
#include "proc.h"
#include "printk.h"
#include "fs.h"
#include "vfs.h"

#define SYS_READ   63
#define SYS_WRITE   64
#define SYS_GETPID  172
#define SYS_CLONE   220
#define SYS_OPENAT  56
#define SYS_CLOSE   57
#define SYS_LSEEK   62



int64_t sys_write(uint64_t fd, const char *buf, uint64_t len);
int64_t sys_read(uint64_t fd, void *buf, uint64_t len);
int64_t sys_lseek(uint64_t fd, uint64_t offset, uint64_t whence);
int64_t sys_openat(uint64_t dirfd, const char *pathname, uint64_t flags);
int64_t sys_close(uint64_t fd);
unsigned int sys_getpid();

#endif
