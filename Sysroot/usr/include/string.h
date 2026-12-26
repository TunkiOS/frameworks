/* Memory and strings: C11 7.24, string(3), and what POSIX and the BSDs add,
 * each with a manual page of its own name. */
#ifndef _SYSROOT_STRING_H
#define _SYSROOT_STRING_H

#include <_darwin/types.h>
#include <strings.h>
#define __need_NULL
#include <stddef.h>

typedef int errno_t;
typedef __darwin_size_t rsize_t;
typedef __darwin_ssize_t ssize_t;

__BEGIN_DECLS

/* Memory. */
void *memchr(const void *memory, int byte, size_t size);
int memcmp(const void *left, const void *right, size_t size);
void *memcpy(void *destination, const void *source, size_t size);
void *memmove(void *destination, const void *source, size_t size);
void *memset(void *memory, int byte, size_t size);
errno_t memset_s(void *memory, rsize_t capacity, int byte, rsize_t size);
void *memccpy(void *destination, const void *source, int last, size_t size);
void *memmem(const void *memory, size_t size, const void *wanted, size_t wanted_size);
void memset_pattern4(void *memory, const void *pattern, size_t size);
void memset_pattern8(void *memory, const void *pattern, size_t size);
void memset_pattern16(void *memory, const void *pattern, size_t size);

/* Length, copying and joining. */
size_t strlen(const char *text);
size_t strnlen(const char *text, size_t limit);
char *strcpy(char *destination, const char *source);
char *strncpy(char *destination, const char *source, size_t size);
char *strcat(char *destination, const char *source);
char *strncat(char *destination, const char *source, size_t limit);
char *stpcpy(char *destination, const char *source);
char *stpncpy(char *destination, const char *source, size_t size);
size_t strlcpy(char *destination, const char *source, size_t size);
size_t strlcat(char *destination, const char *source, size_t size);
char *strdup(const char *text);
char *strndup(const char *text, size_t limit);

/* Comparing. */
int strcmp(const char *left, const char *right);
int strncmp(const char *left, const char *right, size_t limit);
int strcoll(const char *left, const char *right);
size_t strxfrm(char *destination, const char *source, size_t size);

/* Searching and splitting. */
char *strchr(const char *text, int character);
char *strrchr(const char *text, int character);
char *strpbrk(const char *text, const char *characters);
char *strstr(const char *text, const char *wanted);
char *strcasestr(const char *text, const char *wanted);
char *strnstr(const char *text, const char *wanted, size_t limit);
size_t strspn(const char *text, const char *accepted);
size_t strcspn(const char *text, const char *rejected);
char *strtok(char *text, const char *separators);
char *strtok_r(char *text, const char *separators, char **state);
char *strsep(char **text, const char *separators);

/* The words for an error, a signal and a file's mode. */
char *strerror(int error);
int strerror_r(int error, char *buffer, size_t size);
char *strsignal(int signal);
void strmode(int mode, char *text);

__END_DECLS

#endif
