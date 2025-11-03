#include "mm.h"
#include "defs.h"
#include "elf.h"
#include "proc.h"
#include "stdlib.h"
#include "printk.h"
#include "string.h"

extern void __dummy();
extern char _sramdisk[];

extern uint64_t _stext, _etext, _srodata, _erodata, _sdata, _edata, _sbss, _ebss,_ekernel;
extern uint64_t swapper_pg_dir[512] __attribute__((__aligned__(0x1000)));

struct task_struct *idle;           // idle process
struct task_struct *current;        // 指向当前运行线程的 task_struct
struct task_struct *task[NR_TASKS]; // 线程数组，所有的线程都保存在此

#define SPP_BIT 8
#define SPIE_BIT 5
#define SUM_BIT 18

void my_memcpy(void *dest, const void *src, size_t n) {
    char *d = dest; // 将目标地址转换为字符指针
    const char *s = src; // 将源地址转换为字符指针
    for (size_t i = 0; i < n; i++) {
        d[i] = s[i]; // 逐字节复制内容
    }
}



// void load_program(struct task_struct *task) {
//     Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
//     Elf64_Phdr *phdrs = (Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);
//     for (int i = 0; i < ehdr->e_phnum; ++i) {
//         Elf64_Phdr *phdr = phdrs + i;
//         if (phdr->p_type == PT_LOAD) {
//             // 分配对齐的物理页
//             void *mem = alloc_pages((phdr->p_memsz + PGSIZE - 1) / PGSIZE);

//             // 计算源地址在 ELF 文件中的偏移
//             uint64_t src_addr = _sramdisk + phdr->p_offset;

//             // 计算目标地址并拷贝数据
//             my_memcpy(mem, src_addr, phdr->p_filesz);

//             // 创建映射
//             create_mapping(task->pgd, phdr->p_vaddr, (uint64_t)mem, phdr->p_memsz,0x1f);
//         }
//     }

//     // 设置程序的入口，直接使用原始的入口地址
//     task->thread.sepc = ehdr->e_entry;  // 使用原始的入口地址
// }



void task_init(void) {
    srand(2024);
    // 1. 调用 kalloc() 为 idle 分配一个物理页
    idle=(struct task_struct *)kalloc();
    // 2. 设置 state 为 TASK_RUNNING;
    idle->state = TASK_RUNNING;
    // 3. 由于 idle 不参与调度，可以将其 counter / priority 设置为 0
    idle->counter = 0;
    idle->priority = 0;
    // 4. 设置 idle 的 pid 为 0
    idle->pid = 0;
    // 5. 将 current 和 task[0] 指向 idle
    current = idle;
    task[0] = idle;

    // 1. 参考 idle 的设置，为 task[1] ~ task[NR_TASKS - 1] 进行初始化
    // 2. 其中每个线程的 state 为 TASK_RUNNING, 此外，counter 和 priority 进行如下赋值：
    //     - counter  = 0;
    //     - priority = rand() 产生的随机数（控制范围在 [PRIORITY_MIN, PRIORITY_MAX] 之间）
    // 3. 为 task[1] ~ task[NR_TASKS - 1] 设置 thread_struct 中的 ra 和 sp
    //     - ra 设置为 __dummy（见 4.2.2）的地址
    //     - sp 设置为该线程申请的物理页的高地址
    for(int i = 1; i < NR_TASKS; i++) {
        task[i] = (struct task_struct *)kalloc();
        task[i]->state = TASK_RUNNING;
        task[i]->counter = 0;
        //printk("task[%d] counter: %d\n", i, task[i]->counter);
        task[i]->priority = rand() % (PRIORITY_MAX - PRIORITY_MIN + 1) + PRIORITY_MIN;
        task[i]->pid = i;
        //printk("task[%d] priority: %d\n", i, task[i]->priority);
        task[i]->thread.ra = (uint64_t)&__dummy;
        //Log("task[%d] ra: %p\n", i, task[i]->thread.ra);
        task[i]->thread.sp = (uint64_t)task[i] + PGSIZE;
        //Log("task[%d] sp: %p\n", i, task[i]->thread.sp);
        // task[i]->thread.sepc = (uint64_t)USER_START;
        // Log("task[%d] sepc: %p\n", i, task[i]->thread.sepc);
        task[i]->thread.sstatus = (uint64_t) (0 << SPP_BIT) | (1 << SPIE_BIT) | (1 << SUM_BIT);
        // Log("task[%d] sstatus: %p\n", i, task[i]->thread.sstatus);
        task[i]->thread.sscratch = (uint64_t)USER_END;
        // Log("task[%d] sscratch: %p\n", i, task[i]->thread.sscratch);
        uint64_t* pgd_va = (uint64_t *)alloc_page(); // 申请页目录表
        uint64_t perm_VRW = (1 << 0) | (1 << 1) | (1 << 2) ; // V R W
        my_memcpy(pgd_va, swapper_pg_dir, PGSIZE); // 复制页表内容

        // uint64_t uapp_size = (uint64_t)&_sbss-(uint64_t)_sramdisk; // uapp的大小
        // uint64_t num_pages = (uapp_size + PGSIZE - 1) / PGSIZE; 
        // uint64_t *uapp=(uint64_t *)alloc_pages(num_pages); // 申请uapp的物理页
        // my_memcpy(uapp, _sramdisk, uapp_size); // 复制uapp的内容
        // create_mapping(pgd_va, USER_START, (uint64_t)uapp-PA2VA_OFFSET,uapp_size, 0x1f); // U X W R V
        
        Elf64_Ehdr *ehdr = (Elf64_Ehdr *)_sramdisk;
        Elf64_Phdr *phdrs = (Elf64_Phdr *)(_sramdisk + ehdr->e_phoff);
        // Log("e_entry: %x\n", ehdr->e_entry);
        for (int i = 0; i < ehdr->e_phnum; ++i) {
            Elf64_Phdr *phdr = phdrs + i;
            if (phdr->p_type == PT_LOAD) {
                uint64_t ofs=phdr->p_vaddr%PGSIZE;
                // 分配对齐的物理页
                void *mem = alloc_pages((phdr->p_memsz + PGSIZE - 1+ofs) / PGSIZE);

                // 计算源地址在 ELF 文件中的偏移
                uint64_t src_addr = _sramdisk + phdr->p_offset;

                // 计算目标地址并拷贝数据
                my_memcpy(mem+ofs, src_addr, phdr->p_filesz);
                // Log("phdr->p_vaddr: %x\n", phdr->p_vaddr);
                // Log("phdr->p_memsz: %x\n", phdr->p_memsz);
                // 创建映射
                create_mapping(pgd_va, phdr->p_vaddr, (uint64_t)mem-PA2VA_OFFSET, phdr->p_memsz,0x1f);
            }
        }
        // 设置程序的入口，直接使用原始的入口地址
        task[i]->thread.sepc = ehdr->e_entry;  // 入口地址


        uint64_t *user_stack = (uint64_t *)alloc_page(); // 申请用户栈
        create_mapping(pgd_va, USER_END-PGSIZE, (uint64_t)user_stack-PA2VA_OFFSET, PGSIZE, 0x17); // U W R V
        task[i]->pgd = (uint64_t)pgd_va-PA2VA_OFFSET; // 设置线程的页目录表地址
        task[i]->files = file_init();
    }
    mbr_init();
    printk("...task_init done!\n");
}

extern void __switch_to(struct task_struct *prev, struct task_struct *next);
void switch_to(struct task_struct *next) {
    // 打印当前线程和下一个线程的 PID
    //printk("current: %d, next: %d\n", current->pid, next->pid);
    if (next != current) { // 如果下一个线程和当前线程不同
        //printk("enter switch_to\n");
        struct task_struct *prev = current; // 记录当前线程
        current = next; // 切换 current 到下一个线程
         printk("switch to [PID = %d PRIORITY = %d COUNTER = %d]\n", current->pid, current->priority, current->counter);
        __switch_to(prev, next); // 调用汇编实现的上下文切换  
        //printk("quit from _switch_to\n");
    }
}

// 1. 如果当前线程是 idle 线程或当前线程时间片耗尽则直接进行调度
// 2. 否则对当前线程的运行剩余时间减 1，若剩余时间仍然大于 0 则直接返回，否则进行调度
void do_timer() {
    //printk("enter do_timer current counter: %d\n", current->counter);
    // 打印当前线程的状态
    //printk("current thread: %d, idle thread: %d\n", current->pid, idle->pid);
    if (current == idle || current->counter == 0) {
        //printk("Counter reached zero or less; calling schedule.\n");
        schedule();
    } else {
        current->counter--;
        //printk("Counter after decrement: %d\n", current->counter);
        if( current->counter > 0) return;
        else{
            schedule();
        }
    }
}

/*
调度时选择 counter 最大的线程运行
如果所有线程 counter 都为 0，则令所有线程 counter = priority
即优先级越高，运行的时间越长，且越先运行
设置完后需要重新进行调度
最后通过 switch_to 切换到下一个线程
*/
void schedule() {
    //printk("enter schedual\n");
    int max = 0;
    int flag = 0;
    for (int i = 1; i < NR_TASKS; i++) {
        if (task[i]->counter > task[max]->counter) {
            max = i;
        }
    }
    if (task[max]->counter == 0) {
        for (int i = 1; i < NR_TASKS; i++) {
            task[i]->counter = task[i]->priority;
        }
        flag=1;
    }
    //重新选择 counter 最大的线程运行
    if(flag==1){
        for(int i = 1; i < NR_TASKS; i++) {
            if (task[i]->counter > task[max]->counter) {
                max = i;
            }
        }
    }
    switch_to(task[max]);
}
#if TEST_SCHED
#define MAX_OUTPUT ((NR_TASKS - 1) * 10)
char tasks_output[MAX_OUTPUT];
int tasks_output_index = 0;
char expected_output[] = "2222222222111111133334222222222211111113";
#include "sbi.h"
#endif

void dummy() {
    uint64_t MOD = 1000000007;          // 定义一个大素数，用于局部变量的取模操作
    uint64_t auto_inc_local_var = 0;    // 定义一个自动递增的局部变量，用于计数
    int last_counter = -1;              // 上次检测到的 counter 值，初始化为 -1
    // 进入无限循环，模拟线程持续运行
    while (1) {
        // 如果上次的 counter 值是 -1（表示初次进入）或者当前线程的 counter 值与上次不同，且 counter 大于 0
        if ((last_counter == -1 || current->counter != last_counter) && current->counter > 0) {
            //打印lastcounter
            //Log("last counter: %d\n", last_counter);
            // 如果当前线程的 counter 值为 1，即将被调度切换
            if (current->counter == 1) {
                --(current->counter);   // 强制将 counter 值减为 0
            }
            // 更新 last_counter 的值为当前线程的 counter
            last_counter = current->counter;
            // 增加局部变量 auto_inc_local_var，并对 MOD 取模以防止溢出
            auto_inc_local_var = (auto_inc_local_var + 1) % MOD;
            // 打印当前线程的 PID 和 auto_inc_local_var 的值
            printk("[PID = %d] is running. auto_inc_local_var = %d current counter = %d\n", current->pid, auto_inc_local_var, current->counter);
            #if TEST_SCHED
            // 如果宏 TEST_SCHED 定义，则执行下面的调度测试逻辑
            tasks_output[tasks_output_index++] = current->pid + '0';   // 将当前线程的 PID 以字符形式记录到 tasks_output 数组中
            // 如果输出缓冲区已满
            if (tasks_output_index == MAX_OUTPUT) {
                // 遍历整个缓冲区，与预期输出 expected_output 进行比较
                for (int i = 0; i < MAX_OUTPUT; ++i) {
                    if (tasks_output[i] != expected_output[i]) {   // 如果有一个字符不匹配，打印测试失败信息
                        printk("\033[31mTest failed!\033[0m\n");
                        printk("\033[31m    Expected: %s\033[0m\n", expected_output);
                        printk("\033[31m    Got:      %s\033[0m\n", tasks_output);
                        // 测试失败，调用 sbi_system_reset 函数进行系统关机或重启
                        sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
                    }
                }
                // 如果所有输出匹配，打印测试通过信息
                printk("\033[32mTest passed!\033[0m\n");
                printk("\033[32m    Output: %s\033[0m\n", expected_output);
                // 测试通过，调用 sbi_system_reset 函数进行系统关机或重启
                sbi_system_reset(SBI_SRST_RESET_TYPE_SHUTDOWN, SBI_SRST_RESET_REASON_NONE);
            }
            #endif
        }
    }
}



