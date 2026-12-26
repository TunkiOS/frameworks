/* select(2) with descriptors past FD_SETSIZE, which a program that asks for
   them before the first include may use, with sets it allocates itself.
   select.txt is what the macOS SDK's headers give, on macOS 27.0. */
#define _DARWIN_UNLIMITED_SELECT
#include <stdio.h>
#include <stdlib.h>
#include <sys/resource.h>
#include <sys/select.h>
#include <unistd.h>

int main(void) {
    struct rlimit limit;
    getrlimit(RLIMIT_NOFILE, &limit);
    limit.rlim_cur = 2048;
    int ends[2], limited = setrlimit(RLIMIT_NOFILE, &limit), piped = pipe(ends);
    int far = dup2(ends[0], 1500);
    fd_set *set = calloc(2, sizeof(fd_set));
    struct timeval soon = { 0, 100000 };
    FD_SET(far, set);
    printf("set up: %d %d %d %d\n", limited, piped, far, !!FD_ISSET(far, set));
    printf("nothing to read: %d %d\n", select(far + 1, set, NULL, NULL, &soon), !!FD_ISSET(far, set));
    (void)!write(ends[1], "x", 1);
    FD_SET(far, set);
    printf("a byte to read: %d %d\n", select(far + 1, set, NULL, NULL, &soon), !!FD_ISSET(far, set));
    struct timespec now = { 0, 0 };
    printf("pselect: %d\n", pselect(far + 1, set, NULL, NULL, &now, NULL));
    FD_CLR(far, set);
    printf("cleared: %d\n", !!FD_ISSET(far, set));
    return 0;
}
