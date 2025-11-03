#include "sbi.h"
#include "printk.h"
#include "defs.h"

void test() {
    int i = 0;
    while (1) {
        if ((++i) % 100000000 == 0) {
            // uint64_t sscratch;
            // csr_read(sscratch);
            printk("kernel is running!\n");
            // printk("original: 0x%016lx\n", sscratch);
            // csr_write(sscratch, 0x123456789abcdef0);
            // printk("after write 0x123456789abcdef0, new: 0x%016lx\n", sscratch);

            // uint64_t sstatus;
            // csr_read(sstatus);
            // printk("sstatus in kernal: 0x%016lx\n", sstatus);
            i = 0;
        }
    }
}