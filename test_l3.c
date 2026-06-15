/*
 * test_l3.c — Cache Write Latency Micro-benchmark (x86-64 / AArch64)
 *
 * Methodology (Molka et al., MICRO'09 / MSPC'14):
 *   A — Pointer-chasing write (≈ RFO cost ≈ cache load latency)
 *   B — Cold random write + barrier (store-completion latency)
 *
 * Build:  gcc -O2 -o test_l3 test_l3.c -Wall
 * Run:    taskset -c 0 ./test_l3
 *
 * Cache auto-detected from sysfs (x86) or env vars (ARM MPSoC):
 *   L1D_KB=32 L2_KB=1024 L3_MB=0 taskset -c 0 ./test_l3
 */

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#define CACHE_LINE  64

/* ================================================================
 *  Architecture-specific: cycle counter + store fence
 * ================================================================ */

#if defined(__x86_64__) || defined(__i386__)

static inline uint64_t cc(void) {
    uint32_t lo, hi;
    asm volatile("lfence\n\trdtsc" : "=a"(lo), "=d"(hi));
    return ((uint64_t)hi << 32) | lo;
}
static inline uint64_t cc_l(void) {  /* light, no lfence */
    uint32_t lo, hi;
    asm volatile("rdtsc" : "=a"(lo), "=d"(hi));
    return ((uint64_t)hi << 32) | lo;
}
static inline void sfence(void) { asm volatile("mfence":::"memory"); }

#elif defined(__aarch64__)

static inline uint64_t cc(void) {
    uint64_t v;
    asm volatile("isb\n\tmrs %0, cntvct_el0" : "=r"(v));
    return v;
}
static inline uint64_t cc_l(void) {
    uint64_t v;
    asm volatile("mrs %0, cntvct_el0" : "=r"(v));
    return v;
}
static inline uint64_t cntfrq(void) {
    uint64_t v;
    asm volatile("mrs %0, cntfrq_el0" : "=r"(v));
    return v;
}
static inline void sfence(void) { asm volatile("dsb sy":::"memory"); }

#else
#error "Only x86-64 and AArch64 supported"
#endif

/* ================================================================
 *  Helpers
 * ================================================================ */

static inline uint64_t ns_now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * 1000000000UL + ts.tv_nsec;
}

static inline unsigned int lcg(unsigned int *s) {
    return (*s = *s * 1103515245U + 12345U);
}
static inline unsigned int rmod(unsigned int *s, unsigned int m) {
    return ((lcg(s) >> 16) % m);
}

static int read_sysfs(const char *path) {
    FILE *fp = fopen(path, "r");
    if (!fp) return -1;
    char b[32]; int v = -1;
    if (fgets(b, sizeof(b), fp)) v = atoi(b);
    fclose(fp); return v;
}

/* ================================================================
 *  Cache auto-detection
 * ================================================================ */

static int L1D = 32, L2 = 1024, L3 = 0;  /* KB, KB, MB (fallback defaults) */
static int cache_from_sysfs = 0;

static void detect_cache(void) {
    char p[128];
    for (int idx = 0; idx < 8; idx++) {
        snprintf(p, sizeof(p),
                 "/sys/devices/system/cpu/cpu0/cache/index%d/level", idx);
        int lvl = read_sysfs(p); if (lvl < 0) continue;
        snprintf(p, sizeof(p),
                 "/sys/devices/system/cpu/cpu0/cache/index%d/size", idx);
        int sz = read_sysfs(p);  if (sz < 0) continue;
        snprintf(p, sizeof(p),
                 "/sys/devices/system/cpu/cpu0/cache/index%d/type", idx);
        FILE *fp = fopen(p, "r"); char t[32] = "";
        if (fp) { (void)!fgets(t, sizeof(t), fp); t[strcspn(t,"\n")]=0; fclose(fp); }
        if (lvl == 1 && !strcmp(t, "Data"))    { L1D = sz; cache_from_sysfs = 1; }
        if (lvl == 2 && !strcmp(t, "Unified")) { L2  = sz; cache_from_sysfs = 1; }
        if (lvl == 3 && !strcmp(t, "Unified")) { L3  = (sz>=1024)?sz/1024:sz;
                                                  cache_from_sysfs = 1; }
    }
    /* Env override (takes priority, needed for platforms w/o sysfs cache) */
    char *e;
    if ((e = getenv("L1D_KB"))) L1D = atoi(e);
    if ((e = getenv("L2_KB")))  L2  = atoi(e);
    if ((e = getenv("L3_MB")))  L3  = atoi(e);
}

static const char *fsz(size_t sz) {
    static char b[20];
    if (sz < 1024*1024) snprintf(b, sizeof(b), "%zuKB", sz/1024);
    else                snprintf(b, sizeof(b), "%zuMB", sz/(1024*1024));
    return b;
}
static const char *lvl(size_t sz) {
    if (sz <= (size_t)L1D * 1024)          return "L1";
    if (sz <= (size_t)L2  * 1024)          return "L2";
    if (L3 > 0 && sz <= (size_t)L3 * 1024 * 1024) return "L3";
    return "MEM";
}

/* ================================================================
 *  Main
 * ================================================================ */

int main(void) {
    int i; unsigned int rng;
    uint64_t c0, c1;

    detect_cache();

    /* ── Frequency calibration ── */
    double tfreq;   /* timer freq (GHz) — for ticks → ns  */
    double cfreq;   /* CPU freq (GHz)   — for ns → cycles */

#if defined(__aarch64__)
    tfreq = (double)cntfrq() / 1e9;
    {
        int khz = read_sysfs(
            "/sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq");
        if (khz < 0)
            khz = read_sysfs(
                "/sys/devices/system/cpu/cpu0/cpufreq/scaling_max_freq");
        cfreq = (khz > 0) ? (double)khz / 1e6 : tfreq;
    }
#else
    {
        uint64_t t0 = ns_now(), c0x = cc();
        usleep(100000);
        uint64_t t1 = ns_now(), c1x = cc();
        cfreq = tfreq = (double)(c1x - c0x) / (t1 - t0);
    }
#endif

    printf("=== Cache Write Latency Benchmark ===\n");
    printf("L1d=%-4dKB L2=%-4dKB ", L1D, L2);
    if (L3 > 0) printf("L3=%-5dMB ", L3);
    else        printf("L3=none(LLC=L2) ");
    printf(" line=%dB\n", CACHE_LINE);
    printf("Timer=%.1f MHz  CPU=%.0f MHz\n", tfreq * 1000, cfreq * 1000);
    if (!cache_from_sysfs)
        printf("WARNING: sysfs cache info unavailable — using defaults/env vars.\n"
               "  Set: L1D_KB=XX L2_KB=XX L3_MB=XX ./test_l3\n");
    printf("\n");

    /* ── Build buffer-size array ── */
    size_t szs[32]; int N = 0;
    size_t cand[] = {
        16*1024, (size_t)L1D*1024, 64*1024, 128*1024, 256*1024,
        512*1024, (size_t)L2*1024, (size_t)L2*1024*2,
        4*1024*1024, 8*1024*1024, 16*1024*1024,
        32*1024*1024, 64*1024*1024, 128*1024*1024,
    };
    if (L3 > 0) {
        cand[10] = (size_t)L3 * 1024 * 1024 / 2;
        cand[11] = (size_t)L3 * 1024 * 1024;
        cand[12] = (size_t)L3 * 1024 * 1024 * 3 / 2;
    }
    for (i = 0; i < (int)(sizeof(cand)/sizeof(cand[0])); i++) {
        if (cand[i] == 0 || cand[i] > (size_t)1*1024*1024*1024) continue;
        int dup = 0;
        for (int j = 0; j < N; j++)
            if (szs[j] == cand[i]) { dup = 1; break; }
        if (!dup) szs[N++] = cand[i];
    }
    /* insertion-sort */
    for (i = 0; i < N-1; i++)
        for (int j = i+1; j < N; j++)
            if (szs[i] > szs[j]) { size_t t = szs[i]; szs[i]=szs[j]; szs[j]=t; }

    /* ============================================================
     * Method A: Pointer-Chasing Write (≈ RFO cost)
     * ============================================================ */
    printf("══ A: Pointer-Chasing Write (≈ RFO cost) ══\n\n");
    printf("%-8s | %8s | %8s | %s\n", "Size", "ns/step", "cycles", "Source");
    printf("-------------------------------------------\n");

    for (int s = 0; s < N; s++) {
        size_t sz = szs[s], n = sz / CACHE_LINE;
        if (n < 4) continue;

        volatile uint8_t *buf;
        if (posix_memalign((void**)&buf, CACHE_LINE, sz)) continue;
        memset((void*)buf, 0, sz);

        /* Random-permuted linked list */
        unsigned int *p = malloc(n * sizeof(unsigned int));
        for (i = 0; i < (int)n; i++) p[i] = (unsigned int)i;
        rng = (unsigned int)(sz + 0xCAFE);
        for (i = (int)n-1; i > 0; i--) {
            unsigned int j = rmod(&rng, (unsigned int)(i+1));
            unsigned int t = p[i]; p[i]=p[j]; p[j]=t;
        }
        for (i = 0; i < (int)n-1; i++)
            *(uint64_t*)(uintptr_t)&buf[p[i]*CACHE_LINE] =
                (uint64_t)(uintptr_t)&buf[p[i+1]*CACHE_LINE];
        *(uint64_t*)(uintptr_t)&buf[p[n-1]*CACHE_LINE] =
            (uint64_t)(uintptr_t)&buf[p[0]*CACHE_LINE];
        unsigned int first = p[0]; free(p);

        int warmup = (int)n;   /* full traversal: warm up every line */
        int steps  = (int)n;   /* full traversal: measure every line */

        /* Warm-up */
        volatile uint64_t *cur =
            (volatile uint64_t*)(uintptr_t)&buf[first*CACHE_LINE];
        for (i = 0; i < warmup; i++)
            cur = (volatile uint64_t*)(uintptr_t)*cur;

        /* Measured pass */
        cur = (volatile uint64_t*)(uintptr_t)&buf[first*CACHE_LINE];
        c0 = cc();
        for (i = 0; i < steps; i++) {
            uint64_t next = *cur;
            ((volatile uint8_t*)cur)[8] = (uint8_t)i;
            cur = (volatile uint64_t*)(uintptr_t)next;
        }
        c1 = cc();

        double ns = (double)(c1 - c0) / steps / tfreq;
        double cy = ns * cfreq;  /* CPU cycles */
        printf("%-8s | %8.2f | %8.1f | %s\n", fsz(sz), ns, cy, lvl(sz));
        free((void*)buf);
    }

    /* ============================================================
     * Method B: Cold Random Write + barrier (store completion)
     * ============================================================ */
    printf("\n══ B: Cold Write + barrier (store completion) ══\n\n");
    printf("%-8s | %10s | %10s | %10s | %s\n",
           "Size", "ns/w+bar", "ns(RFO)", "cycles", "Source");
    printf("---------------------------------------------------------\n");

    /* Calibrate barrier */
    uint64_t bt = 0;
    for (i = 0; i < 50000; i++) {
        c0 = cc_l(); sfence(); bt += cc_l() - c0;
    }
    double bar_ns = (double)bt / 50000 / tfreq;

    for (int s = 0; s < N; s++) {
        size_t sz = szs[s], n = sz / CACHE_LINE;
        int samples = (int)(n > 200000 ? 200000 : n);

        volatile uint8_t *buf;
        if (posix_memalign((void**)&buf, CACHE_LINE, sz)) continue;
        memset((void*)buf, 0, sz);  /* cold */

        /* Pre-build random access order */
        unsigned int *ord = malloc(samples * sizeof(unsigned int));
        for (i = 0; i < samples; i++) ord[i] = (unsigned int)i;
        rng = (unsigned int)(sz + 0x12345);
        for (i = samples-1; i > 0; i--) {
            unsigned int j = rmod(&rng, (unsigned int)(i+1));
            unsigned int t = ord[i]; ord[i]=ord[j]; ord[j]=t;
        }

        c0 = cc();
        for (i = 0; i < samples; i++) {
            buf[ord[i] * CACHE_LINE] = (uint8_t)i;
            sfence();
        }
        c1 = cc();

        double ns_avg = (double)(c1 - c0) / samples / tfreq;
        double ns_rfo = ns_avg - bar_ns;
        printf("%-8s | %10.2f | %10.2f | %10.1f | %s\n",
               fsz(sz), ns_avg, ns_rfo > 0 ? ns_rfo : 0.0,
               ns_rfo * cfreq, lvl(sz));
        free(ord); free((void*)buf);
    }

    printf("\n══ Summary ══\n");
    printf("A ≈ RFO cost (≈ cache load latency).\n");
    printf("B = store completion (RFO + %.1f ns barrier).\n", bar_ns);
    printf("L1d=%dKB L2=%dKB %s\n", L1D, L2,
           L3 > 0 ? "" : "LLC=L2 (no L3)");
    return 0;
}
