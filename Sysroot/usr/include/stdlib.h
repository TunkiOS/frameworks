/* Numbers, memory, sorting, random numbers and the process: C11 7.22, and
 * what POSIX and the BSDs add. Each function has its manual page. */
#ifndef _SYSROOT_STDLIB_H
#define _SYSROOT_STDLIB_H

#include <_darwin/types.h>
#include <alloca.h>
#include <stdint.h>
#include <sys/wait.h> /* POSIX: what system() returns is taken apart by its macros */
#define __need_NULL
#include <stddef.h>

typedef __darwin_size_t size_t;
#ifndef __cplusplus
typedef __darwin_wchar_t wchar_t;
#endif

#define EXIT_SUCCESS 0
#define EXIT_FAILURE 1
#define RAND_MAX 0x7fffffff

typedef struct {
    int quot;
    int rem;
} div_t;
typedef struct {
    long quot;
    long rem;
} ldiv_t;
typedef struct {
    long long quot;
    long long rem;
} lldiv_t;

__BEGIN_DECLS

/* The most bytes a character takes in the current locale. */
extern int __mb_cur_max;
#define MB_CUR_MAX __mb_cur_max

/* Memory: malloc(3), posix_memalign(3). */
void *malloc(size_t size) __result_use_check;
void *calloc(size_t count, size_t size) __result_use_check;
void *realloc(void *block, size_t size) __result_use_check;
void *reallocf(void *block, size_t size) __result_use_check;
void *valloc(size_t size) __result_use_check;
void *aligned_alloc(size_t alignment, size_t size) __result_use_check;
int posix_memalign(void **block, size_t alignment, size_t size);
void free(void *block);

/* The same with a number for the type of what is stored, which the allocator
 * uses to keep unlike types apart. The compiler computes it; the Swift
 * runtime passes its own. */
typedef unsigned long long malloc_type_id_t;
void *malloc_type_malloc(size_t size, malloc_type_id_t type) __result_use_check;
void *malloc_type_calloc(size_t count, size_t size, malloc_type_id_t type) __result_use_check;
void *malloc_type_realloc(void *block, size_t size, malloc_type_id_t type) __result_use_check;
void *malloc_type_valloc(size_t size, malloc_type_id_t type) __result_use_check;
void *malloc_type_aligned_alloc(size_t alignment, size_t size, malloc_type_id_t type) __result_use_check;
int malloc_type_posix_memalign(void **block, size_t alignment, size_t size, malloc_type_id_t type);
void malloc_type_free(void *block, malloc_type_id_t type);

/* The end of the process. */
void abort(void) __dead2 __cold;
void exit(int status) __dead2;
void _Exit(int status) __dead2;
void quick_exit(int status) __dead2;
int atexit(void (*_Nonnull function)(void));
int at_quick_exit(void (*function)(void));

/* Integers. */
int abs(int value) __pure2;
long labs(long value) __pure2;
long long llabs(long long value) __pure2;
div_t div(int numerator, int denominator) __pure2;
ldiv_t ldiv(long numerator, long denominator) __pure2;
lldiv_t lldiv(long long numerator, long long denominator) __pure2;

/* Text to numbers. */
int atoi(const char *text);
long atol(const char *text);
long long atoll(const char *text);
double atof(const char *text);
long strtol(const char *text, char **end, int base);
long long strtoll(const char *text, char **end, int base);
unsigned long strtoul(const char *text, char **end, int base);
unsigned long long strtoull(const char *text, char **end, int base);
float strtof(const char *text, char **end);
double strtod(const char *text, char **end);
long double strtold(const char *text, char **end);
long long strtonum(const char *text, long long least, long long most, const char **problem);

/* Sorting and searching. */
void qsort(void *items, size_t count, size_t size, int (*_Nonnull compare)(const void *, const void *));
void qsort_r(void *items, size_t count, size_t size, void *context, int (*_Nonnull compare)(void *, const void *, const void *));
int heapsort(void *items, size_t count, size_t size, int (*_Nonnull compare)(const void *, const void *));
int mergesort(void *items, size_t count, size_t size, int (*_Nonnull compare)(const void *, const void *));
void *bsearch(const void *key, const void *items, size_t count, size_t size, int (*_Nonnull compare)(const void *, const void *));

/* Random numbers. */
uint32_t arc4random(void);
uint32_t arc4random_uniform(uint32_t bound);
void arc4random_buf(void *memory, size_t size);
int rand(void);
int rand_r(unsigned *seed);
void srand(unsigned seed);
long random(void);
void srandom(unsigned seed);
void srandomdev(void);
char *initstate(unsigned seed, char *state, size_t size);
char *setstate(const char *state);
double drand48(void);
long lrand48(void);
long mrand48(void);
void srand48(long seed);

/* Multibyte characters. */
int mblen(const char *bytes, size_t size);
int mbtowc(wchar_t *_SYSROOT_RESTRICT character, const char *_SYSROOT_RESTRICT bytes, size_t size);
int wctomb(char *bytes, wchar_t character);
size_t mbstowcs(wchar_t *_SYSROOT_RESTRICT text, const char *_SYSROOT_RESTRICT bytes, size_t count);
size_t wcstombs(char *_SYSROOT_RESTRICT bytes, const wchar_t *_SYSROOT_RESTRICT text, size_t size);

/* The environment, other programs, and this one's name. */
char *getenv(const char *name);
int setenv(const char *name, const char *value, int replace);
int unsetenv(const char *name);
int putenv(char *assignment);
int system(const char *command);
const char *getprogname(void);
void setprogname(const char *name);
int getloadavg(double averages[], int count);

/* Paths and files with a new name: the X's at the end are replaced. */
char *realpath(const char *_SYSROOT_RESTRICT path, char *_SYSROOT_RESTRICT resolved) _SYSROOT_EXTSN(realpath);
char *mktemp(char *path);
int mkstemp(char *path);
int mkstemps(char *path, int suffix);
char *mkdtemp(char *path);

/* Pseudo-terminals: posix_openpt(3). */
int posix_openpt(int flags);
int grantpt(int descriptor);
int unlockpt(int descriptor);
char *ptsname(int descriptor);

__END_DECLS

#endif
