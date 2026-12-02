#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <string.h>
#include <sys/utsname.h>

static void print_cpu(void) {
    FILE *f = fopen("/proc/cpuinfo", "r");
    char line[512];
    if (!f) { puts("CPU: unavailable"); return; }
    while (fgets(line, sizeof line, f)) {
        if (strncmp(line, "model name", 10) == 0 ||
            strncmp(line, "Processor", 9) == 0 ||
            strncmp(line, "Hardware", 8) == 0) {
            char *colon = strchr(line, ':');
            if (colon) {
                char *value = colon + 1;
                while (*value == ' ' || *value == '\t') value++;
                line[strcspn(line, "\r\n")] = '\0';
                printf("CPU: %s\n", value);
                fclose(f);
                return;
            }
        }
    }
    fclose(f);
    puts("CPU: not reported by kernel");
}

static void print_memory(void) {
    FILE *f = fopen("/proc/meminfo", "r");
    char key[64], unit[16];
    unsigned long long value;
    if (!f) { puts("RAM: unavailable"); return; }
    while (fscanf(f, "%63s %llu %15s", key, &value, unit) == 3) {
        if (strcmp(key, "MemTotal:") == 0) {
            printf("RAM: %llu MiB\n", value / 1024ULL);
            break;
        }
    }
    fclose(f);
}

int main(void) {
    struct utsname u;
    double uptime = 0.0;
    FILE *f;
    puts("OS-anything — system information");
    puts("---------------------------------");
    if (uname(&u) == 0)
        printf("Kernel: %s %s\nArchitecture: %s\n", u.sysname, u.release, u.machine);
    print_cpu();
    print_memory();
    f = fopen("/proc/uptime", "r");
    if (f) {
        if (fscanf(f, "%lf", &uptime) == 1)
            printf("Uptime: %.0f minutes\n", uptime / 60.0);
        fclose(f);
    }
    return 0;
}
