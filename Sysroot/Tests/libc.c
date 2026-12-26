/* What the inline functions and macros of the sysroot's C library headers
   do. libc.txt is what the macOS SDK's give, on macOS 27.0;
   Scripts/test-sysroot-headers.sh compares both with it. */
#include <architecture/byte_order.h>
#include <arpa/inet.h>
#include <Block.h>
#include <ctype.h>
#include <errno.h>
#include <libkern/OSByteOrder.h>
#include <locale.h>
#include <math.h>
#include <netinet/in.h>
#include <os/availability.h>
#include <os/lock.h>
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
#include <tgmath.h>
#include <unistd.h>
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
    int samples[] = { 0, 0x0100, 0xff00, 9, 0x8b, 0x117f, 0x137f, 0xffff, -1, -128 };
    for (int i = 0; i < 10; i++) {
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
    /* Descriptors no set has room for leave the memory round it alone. */
    struct { int before; fd_set set; int after; } fenced = { 0 };
    int outside[] = { 1023, 1024, 1030, 5000, -1 };
    for (int i = 0; i < 5; i++) FD_SET(outside[i], &fenced.set);
    printf("fd_set outside:");
    for (int i = 0; i < 5; i++) printf(" %d", !!FD_ISSET(outside[i], &fenced.set));
    printf(" | %d %x %d\n", fenced.before, fenced.set.fds_bits[31], fenced.after);
    /* QUIRK: a set that is not on the stack may be longer than an fd_set. */
    fd_set *longer = calloc(20, sizeof(fd_set));
    int far[] = { 1024, 1500, 20000, -1 };
    printf("fd_set allocated:");
    for (int i = 0; i < 4; i++) {
        FD_SET(far[i], longer);
        printf(" %d", !!FD_ISSET(far[i], longer));
        FD_CLR(far[i], longer);
        printf("%d", !!FD_ISSET(far[i], longer));
    }
    printf("\n");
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
    printf("type-generic: %zu %zu %zu %g\n", sizeof(sin(1.0f)), sizeof(fabs(1.0)), sizeof(sqrt(1.0f * I)), creal(exp(0.0 * I)));
    printf("swaps: %x %x %llx %x %x\n", OSSwapInt16(0x1234), OSSwapHostToBigInt32(0x12345678),
           (unsigned long long)OSSwapInt64(0x123456789abcdefULL), htons(0x1234), ntohl(0x12345678));
    unsigned char raw[8] = { 1, 2, 3, 4, 5, 6, 7, 8 };
    printf("reads: %x %x %llx\n", OSReadBigInt16(raw, 1), OSReadLittleInt32(raw, 2), (unsigned long long)OSReadBigInt64(raw, 0));
    /* QUIRK: NeXT's long has 32 bits. */
    unsigned long wide = 0x0102030405060708;
    printf("NX: %lx %lx %lx %lx %lx %llx %x\n", NXSwapLong(wide), NXSwapHostLongToBig(wide), NXSwapHostLongToLittle(wide),
           NXSwapLittleLongToHost(wide), NXSwapBigLongToHost(5), NXSwapLongLong(wide), NXSwapInt(5));
    int8_t small;
    bool over = os_add_overflow(100, 100, &small);
    printf("overflow: %d %d", over, small);
    over = os_mul_and_add_overflow(5, 5, 2, &small);
    printf(" %d %d", over, small);
    small = 127;
    over = os_inc_overflow(&small);
    printf(" | %d %d", over, small);
    over = os_dec_overflow(&small);
    printf(" %d %d\n", over, small);
    printf("largest: %a\n", (double)MAXFLOAT);
}

API_AVAILABLE_BEGIN(macos(10.15), ios(13.0))
static int available(int value) { return value + 1; }
API_DEPRECATED_BEGIN("nested", ios(2.0, 3.0))
struct nested { int value; };
API_DEPRECATED_END
API_AVAILABLE_END

/* Blocks written out with commas, and a lock's first value. */
static void blocks(void) {
    int (^sum)(void) = Block_copy(^{ int a = 1, b = 2; return available(a) + b; });
    printf("block: %d\n", sum());
    Block_release(sum);
    os_unfair_lock lock = OS_UNFAIR_LOCK_INIT;
    os_unfair_lock_lock(&lock);
    printf("lock: %d", os_unfair_lock_trylock(&lock));
    os_unfair_lock_unlock(&lock);
    printf(" %d\n", os_unfair_lock_trylock(&lock));
}

static void network(void) {
    struct in6_addr loopback = IN6ADDR_LOOPBACK_INIT, mapped = { { { 0 } } }, link = { { { 0xfe, 0x80 } } }, multi = { { { 0xff, 2 } } };
    mapped.s6_addr[10] = mapped.s6_addr[11] = 0xff;
    mapped.s6_addr[12] = 127;
    struct in6_addr *all[] = { &loopback, &mapped, &link, &multi };
    for (int i = 0; i < 4; i++)
        printf("in6 %d: %d%d%d%d%d\n", i, !!IN6_IS_ADDR_LOOPBACK(all[i]), !!IN6_IS_ADDR_V4MAPPED(all[i]), !!IN6_IS_ADDR_LINKLOCAL(all[i]),
               !!IN6_IS_ADDR_MULTICAST(all[i]), !!IN6_IS_ADDR_UNSPECIFIED(all[i]));
    for (int scope = 0; scope < 16; scope++) {
        multi.s6_addr[1] = scope | 0x10;
        printf("%s%d", scope ? "" : "in6 reach: ", IN6_IS_ADDR_MC_NODELOCAL(&multi) ? 1 : IN6_IS_ADDR_MC_LINKLOCAL(&multi) ? 2
               : IN6_IS_ADDR_MC_SITELOCAL(&multi) ? 3 : IN6_IS_ADDR_MC_ORGLOCAL(&multi) ? 4 : IN6_IS_ADDR_MC_GLOBAL(&multi) ? 5 : 0);
    }
    printf("\n");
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

    /* The ends: into and out of an empty list, before the first, after the
       last, and one list after another. */
    struct item more[4];
    for (int i = 0; i < 4; i++) more[i].value = 10 + i;
    struct tails others = TAILQ_HEAD_INITIALIZER(others);
    printf("empty: %d %d", TAILQ_LAST(&others, tails) == NULL, STAILQ_EMPTY(&singles));
    TAILQ_INSERT_TAIL(&others, &more[1], tail);
    TAILQ_INSERT_BEFORE(&more[1], &more[0], tail);
    TAILQ_INSERT_AFTER(&others, &more[1], &more[2], tail);
    printf(" | %d %d", TAILQ_PREV(&more[0], tails, tail) == NULL, TAILQ_PREV(&more[2], tails, tail)->value);
    TAILQ_CONCAT(&tails, &others, tail);
    TAILQ_INSERT_TAIL(&tails, &more[3], tail);
    printf(" | %d", TAILQ_EMPTY(&others));
    TAILQ_FOREACH_REVERSE(each, &tails, tails, tail) printf(" %d", each->value);
    each = LIST_FIRST(&lists);
    LIST_INSERT_BEFORE(each, &more[0], list);
    LIST_INSERT_AFTER(&more[0], &more[1], list);
    printf(" |");
    LIST_FOREACH(each, &lists, list) printf(" %d", each->value);
    printf(" | %d", STAILQ_LAST(&singles, item, single)->value);
    STAILQ_REMOVE(&singles, &items[4], item, single);
    STAILQ_INSERT_TAIL(&singles, &more[2], single);
    STAILQ_INSERT_AFTER(&singles, &more[2], &more[3], single);
    STAILQ_FOREACH(each, &singles, single) printf(" %d", each->value);
    printf(" %d\n", STAILQ_LAST(&singles, item, single)->value);
    /* The members by their names, which programs use. */
    each = tails.tqh_first;
    printf("members: %d %d %d", each->tail.tqe_next->value, *each->tail.tqe_prev == each, *tails.tqh_last == NULL);
    printf(" %d %d", lists.lh_first->list.le_next->value, *lists.lh_first->list.le_prev == lists.lh_first);
    printf(" %d %d\n", singles.stqh_first->single.stqe_next->value, *singles.stqh_last == NULL);
}

static void times(void) {
    struct timeval a = { 1, 600000 }, b = { 2, 700000 }, sum, difference;
    timeradd(&a, &b, &sum);
    timersub(&b, &a, &difference);
    printf("times: %ld.%06d %ld.%06d %d %d\n", (long)sum.tv_sec, sum.tv_usec, (long)difference.tv_sec, difference.tv_usec,
           timercmp(&a, &b, <), !!timerisset(&a));
}

/* POSIX's options, which programs test with #if. */
static void options(void) {
    long values[] = {
        (long)_POSIX_THREADS, (long)_POSIX_THREAD_ATTR_STACKADDR, (long)_POSIX_THREAD_ATTR_STACKSIZE,
        (long)_POSIX_THREAD_PROCESS_SHARED, (long)_POSIX_THREAD_SAFE_FUNCTIONS, (long)_POSIX_READER_WRITER_LOCKS,
        (long)_POSIX_MAPPED_FILES, (long)_POSIX_SPAWN, (long)_POSIX_BARRIERS, (long)_POSIX_CLOCK_SELECTION,
        (long)_POSIX_MONOTONIC_CLOCK, (long)_POSIX_SEMAPHORES, (long)_POSIX_SHARED_MEMORY_OBJECTS,
        (long)_POSIX_SPIN_LOCKS, (long)_POSIX_THREAD_CPUTIME, (long)_POSIX_THREAD_PRIORITY_SCHEDULING,
        (long)_POSIX_THREAD_PRIO_INHERIT, (long)_POSIX_THREAD_PRIO_PROTECT, (long)_POSIX_THREAD_SPORADIC_SERVER,
        (long)_POSIX_TIMEOUTS, (long)_POSIX_TIMERS
    };
    printf("options:");
    for (unsigned i = 0; i < sizeof values / sizeof *values; i++) printf(" %ld", values[i]);
    printf("\n");
}

int main(void) {
    setlocale(LC_ALL, "C");
    characters();
    statuses();
    sets();
    numbers();
    network();
    queues();
    blocks();
    times();
    options();
    return 0;
}
