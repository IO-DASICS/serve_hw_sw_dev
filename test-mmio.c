#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <unistd.h>
#include <time.h>

#define ITERATIONS 10000000  // 测试循环次数
#define MMIO_PHYS_ADDR 0xd0080000
#define PAGE_SIZE 4096

// 获取纳秒级时间的函数
static inline uint64_t get_nanos() {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * 1000000000L + ts.tv_nsec;
}

int main() {
    int fd;
    void *mmio_base;
    volatile uint32_t *mmio_ptr;
    volatile uint32_t l1_var = 0; // 局部变量，通常驻留在 L1 或寄存器中
    uint64_t start, end;
    double l1_rd_avg, l1_wr_avg, mmio_rd_avg, mmio_wr_avg;

    // 1. 准备 MMIO 映射
    fd = open("/dev/mem", O_RDWR | O_SYNC);
    if (fd < 0) {
        perror("无法打开 /dev/mem (请使用 sudo)");
        return -1;
    }

    // 将物理地址映射到用户空间
    // 注意：mmap 需要按页对齐
    off_t offset = MMIO_PHYS_ADDR & ~(PAGE_SIZE - 1);
    size_t mapped_size = PAGE_SIZE;
    mmio_base = mmap(NULL, mapped_size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, offset);
    
    if (mmio_base == MAP_FAILED) {
        perror("mmap 失败");
        close(fd);
        return -1;
    }

    // 计算目标地址在映射页内的偏移
    mmio_ptr = (volatile uint32_t *)((char *)mmio_base + (MMIO_PHYS_ADDR & (PAGE_SIZE - 1)));

    printf("开始性能对比测试 (迭代次数: %d)...\n\n", ITERATIONS);

    // --- L1 Cache 测试 ---
    
    // L1 写测试
    start = get_nanos();
    for (int i = 0; i < ITERATIONS; i++) {
        l1_var = i;
    }
    end = get_nanos();
    l1_wr_avg = (double)(end - start) / ITERATIONS;

    // L1 读测试
    uint32_t temp;
    start = get_nanos();
    for (int i = 0; i < ITERATIONS; i++) {
        temp = l1_var;
    }
    end = get_nanos();
    l1_rd_avg = (double)(end - start) / ITERATIONS;
    (void)temp; // 防止警告

    // --- MMIO 测试 ---

    // MMIO 写测试
    start = get_nanos();
    for (int i = 0; i < ITERATIONS; i++) {
        *mmio_ptr = i;
    }
    end = get_nanos();
    mmio_wr_avg = (double)(end - start) / ITERATIONS;

    // MMIO 读测试
    start = get_nanos();
    for (int i = 0; i < ITERATIONS; i++) {
        temp = *mmio_ptr;
    }
    end = get_nanos();
    mmio_rd_avg = (double)(end - start) / ITERATIONS;

    // --- 结果输出 ---
    printf("测试对象 | 操作类型 | 平均延迟 (ns)\n");
    printf("-----------------------------------\n");
    printf("L1 Cache | Write    | %.2f\n", l1_wr_avg);
    printf("L1 Cache | Read     | %.2f\n", l1_rd_avg);
    printf("MMIO     | Write    | %.2f\n", mmio_wr_avg);
    printf("MMIO     | Read     | %.2f\n", mmio_rd_avg);

    printf("\n瓶颈分析:\n");
    printf("读操作倍数差异: %.1fx\n", mmio_rd_avg / l1_rd_avg);
    printf("写操作倍数差异: %.1fx\n", mmio_wr_avg / l1_wr_avg);

    // 清理
    munmap(mmio_base, mapped_size);
    close(fd);

    return 0;
}