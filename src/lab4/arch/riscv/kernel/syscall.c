#include "syscall.h"
extern struct task_struct *current;
unsigned int sys_write(unsigned int fd, const char *buf, size_t count)
{
    // Log("sys_write fd:%d, buf:%c, count:%d", fd, buf, count);
    if(fd != 1)
    {
        return 0;
    }
    char temp[count];
    int i;
    for(i = 0; i < count; i++)
    {
        temp[i] = buf[i];
    }
    return printk("%s", temp);

}

unsigned int sys_getpid()
{
    // Log("sys_getpid=%d", current->pid);
    return current->pid;
}