/* What the inline functions and macros of the sysroot's C library headers
   do. libc.txt is what the macOS SDK's give, on macOS 27.0;
   Scripts/test-sysroot-headers.sh compares both with it. */
#include <arpa/inet.h>
#include <ctype.h>
#include <errno.h>
#include <libkern/OSByteOrder.h>
#include <locale.h>
#include <math.h>
#include <netinet/in.h>
#include <os/overflow.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/queue.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <sys/wait.h>
#include <wctype.h>

#define CLASS(name) do { \
    unsigned hash = 0; \
    for (int c = -1; c < 256; c++) hash = hash * 31 + (name(c) != 0); \
    printf(#name " %u\n", hash); \
} while (0)

static void characters(void) {
    CLASS(isalnum); CLASS(isalpha); CLASS(isblank); CLASS(iscntrl); CLASS(isdigit); CLASS(isgraph); CLASS(islower);
    CLASS(isprint); CLASS(ispunct); CLASS(isspace); CLASS(isupper); CLASS(isxdigit); CLASS(isascii);
    CLASS(iswalpha); CLASS(iswdigit); CLASS(iswpunct); CLASS(iswspace); CLASS(iswupper);
    unsigned hash = 0;
    for (int c = -1; c < 256; c++) hash = (hash * 31 + toupper(c)) * 31 + tolower(c);
    printf("case %u\n", hash);
}

/* QUIRK: how wait packs a status, which POSIX leaves open: the exit code in
   the second byte, the signal in the low seven bits, a core dump in the
   eighth, and 0x7f there for a stopped process. */
static void statuses(void) {
    int samples[] = { 0, 0x0100, 0xff00, 9, 0x8b, 0x117f, 0x137f, 0xffff };
    for (int i = 0; i < 8; i++) {
        int s = samples[i];
        printf("wait %04x: %d %d %d %d %d %d %d %d\n", s, !!WIFEXITED(s), WEXITSTATUS(s), !!WIFSIGNALED(s), WTERMSIG(s),
               !!WIFSTOPPED(s), WSTOPSIG(s), !!WIFCONTINUED(s), !!WCOREDUMP(s));
    }
    int modes[] = { S_IFREG, S_IFDIR, S_IFLNK, S_IFIFO, S_IFSOCK, S_IFCHR, S_IFBLK };
    for (int i = 0; i < 7; i++) {
        mode_t m = modes[i] | 0644;
        printf("mode %o: %d%d%d%d%d%d%d\n", m, !!S_ISREG(m), !!S_ISDIR(m), !!S_ISLNK(m), !!S_ISFIFO(m), !!S_ISSOCK(m),
               !!S_ISCHR(m), !!S_ISBLK(m));
    }
}

static void sets(void) {
    fd_set descriptors;
    FD_ZERO(&descriptors);
    FD_SET(3, &descriptors);
    FD_SET(100, &descriptors);
    FD_CLR(3, &descriptors);
    printf("fd_set: %d %d %x\n", !!FD_ISSET(3, &descriptors), !!FD_ISSET(100, &descriptors), descriptors.fds_bits[3]);
    sigset_t signals;
    sigemptyset(&signals);
    sigaddset(&signals, SIGINT);
    sigaddset(&signals, SIGUSR2);
    sigdelset(&signals, SIGINT);
    printf("sigset: %x %d %d", signals, sigismember(&signals, SIGINT), sigismember(&signals, SIGUSR2));
    sigfillset(&signals);
    printf(" %x\n", signals);
}

static void numbers(void) {
    volatile double zero = 0, one = 1;
    double samples[] = { 0, -0.0, 1, -1, one / zero, -one / zero, zero / zero, 4.9e-324 };
    for (int i = 0; i < 8; i++) {
        double x = samples[i];
        printf("%d%d%d%d%d class %d\n", !!isfinite(x), !!isinf(x), !!isnan(x), !!isnormal(x), !!signbit(x), fpclassify(x));
    }
    printf("compare: %d %d %d\n", !!isless(1.0, 2.0), !!isgreaterequal(1.0, 2.0), !!isunordered(samples[6], 1.0));
    printf("swaps: %x %x %llx %x %x\n", OSSwapInt16(0x1234), OSSwapHostToBigInt32(0x12345678),
           (unsigned long long)OSSwapInt64(0x123456789abcdefULL), htons(0x1234), ntohl(0x12345678));
    unsigned char raw[8] = { 1, 2, 3, 4, 5, 6, 7, 8 };
    printf("reads: %x %x %llx\n", OSReadBigInt16(raw, 1), OSReadLittleInt32(raw, 2), (unsigned long long)OSReadBigInt64(raw, 0));
    int8_t small;
    bool over = os_add_overflow(100, 100, &small);
    printf("overflow: %d %d", over, small);
    over = os_mul_and_add_overflow(5, 5, 2, &small);
    printf(" %d %d\n", over, small);
}

static void network(void) {
    struct in6_addr loopback = IN6ADDR_LOOPBACK_INIT, mapped = { { { 0 } } }, link = { { { 0xfe, 0x80 } } }, multi = { { { 0xff, 2 } } };
    mapped.s6_addr[10] = mapped.s6_addr[11] = 0xff;
    mapped.s6_addr[12] = 127;
    struct in6_addr *all[] = { &loopback, &mapped, &link, &multi };
    for (int i = 0; i < 4; i++)
        printf("in6 %d: %d%d%d%d%d\n", i, !!IN6_IS_ADDR_LOOPBACK(all[i]), !!IN6_IS_ADDR_V4MAPPED(all[i]), !!IN6_IS_ADDR_LINKLOCAL(all[i]),
               !!IN6_IS_ADDR_MULTICAST(all[i]), !!IN6_IS_ADDR_UNSPECIFIED(all[i]));
    char room[CMSG_SPACE(sizeof(int)) * 2] = { 0 };
    struct msghdr message = { .msg_control = room, .msg_controllen = sizeof(room) };
    struct cmsghdr *first = CMSG_FIRSTHDR(&message);
    first->cmsg_len = CMSG_LEN(sizeof(int));
    printf("cmsg: %lu %lu %ld %ld\n", (unsigned long)CMSG_SPACE(4), (unsigned long)CMSG_LEN(4), (long)((char *)CMSG_DATA(first) - room),
           (long)((char *)CMSG_NXTHDR(&message, first) - room));
    printf("ioctl: %lx %lx\n", (unsigned long)TIOCGWINSZ, (unsigned long)FIONREAD);
}

struct item { int value; TAILQ_ENTRY(item) tail; LIST_ENTRY(item) list; STAILQ_ENTRY(item) single; };

static void queues(void) {
    TAILQ_HEAD(tails, item) tails = TAILQ_HEAD_INITIALIZER(tails);
    LIST_HEAD(lists, item) lists = LIST_HEAD_INITIALIZER(lists);
    STAILQ_HEAD(singles, item) singles = STAILQ_HEAD_INITIALIZER(singles);
    struct item items[5], *each, *next;
    for (int i = 0; i < 5; i++) {
        items[i].value = i;
        if (i % 2) TAILQ_INSERT_HEAD(&tails, &items[i], tail); else TAILQ_INSERT_TAIL(&tails, &items[i], tail);
        LIST_INSERT_HEAD(&lists, &items[i], list);
        STAILQ_INSERT_TAIL(&singles, &items[i], single);
    }
    TAILQ_REMOVE(&tails, &items[0], tail);
    TAILQ_INSERT_AFTER(&tails, &items[3], &items[0], tail);
    LIST_REMOVE(&items[2], list);
    STAILQ_REMOVE(&singles, &items[2], item, single);
    STAILQ_REMOVE_HEAD(&singles, single);
    printf("queues:");
    TAILQ_FOREACH(each, &tails, tail) printf(" %d", each->value);
    printf(" |");
    TAILQ_FOREACH_REVERSE(each, &tails, tails, tail) printf(" %d", each->value);
    printf(" |");
    LIST_FOREACH_SAFE(each, &lists, list, next) printf(" %d", each->value);
    printf(" |");
    STAILQ_FOREACH(each, &singles, single) printf(" %d", each->value);
    printf(" | %d %d\n", TAILQ_LAST(&tails, tails)->value, TAILQ_EMPTY(&tails));
}

static void times(void) {
    struct timeval a = { 1, 600000 }, b = { 2, 700000 }, sum, difference;
    timeradd(&a, &b, &sum);
    timersub(&b, &a, &difference);
    printf("times: %ld.%06d %ld.%06d %d %d\n", (long)sum.tv_sec, sum.tv_usec, (long)difference.tv_sec, difference.tv_usec,
           timercmp(&a, &b, <), !!timerisset(&a));
}

int main(void) {
    setlocale(LC_ALL, "C");
    characters();
    statuses();
    sets();
    numbers();
    network();
    queues();
    times();
    return 0;
}
