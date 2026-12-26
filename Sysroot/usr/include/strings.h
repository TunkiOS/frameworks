/* The string functions POSIX keeps apart from <string.h>: strcasecmp(3),
 * ffs(3), and the older bcopy(3), bzero(3), bcmp(3) and index(3). */
#ifndef _SYSROOT_STRINGS_H
#define _SYSROOT_STRINGS_H

#include <_darwin/types.h>

typedef __darwin_size_t size_t;

__BEGIN_DECLS

int strcasecmp(const char *left, const char *right);
int strncasecmp(const char *left, const char *right, size_t limit);

/* The number, from 1, of the lowest or highest bit set; 0 if none is. */
int ffs(int value);
int ffsl(long value);
int ffsll(long long value);
int fls(int value);
int flsl(long value);
int flsll(long long value);

int bcmp(const void *left, const void *right, size_t size);
void bcopy(const void *source, void *destination, size_t size);
void bzero(void *memory, size_t size);
char *index(const char *text, int character);
char *rindex(const char *text, int character);

__END_DECLS

#endif
