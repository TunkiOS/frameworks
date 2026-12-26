/* Regular expressions. POSIX <regex.h>, and macOS's forms for text of a given
 * length and for wide characters; see regex(3) and re_format(7). */
#ifndef _SYSROOT_REGEX_H
#define _SYSROOT_REGEX_H

#include <_darwin/types.h>

typedef __darwin_size_t size_t;
#ifndef __cplusplus
typedef __darwin_wchar_t wchar_t;
#endif

/* A compiled expression: how many parts in parentheses it has, and with
 * REG_PEND the end of its text. The rest is the library's. */
typedef struct {
    int re_magic;
    size_t re_nsub;
    const char *re_endp;
    struct re_guts *re_g;
} regex_t;

/* Where a match, or a part of one, is in the text: -1 for a part that is
 * not in it. */
typedef __darwin_off_t regoff_t;
typedef struct {
    regoff_t rm_so;
    regoff_t rm_eo;
} regmatch_t;

/* How to compile: the older syntax or the current one, without telling
 * upper case from lower, without places, a line at a time, all characters
 * for themselves, a text that re_endp ends, the smallest repetition by
 * default, and with macOS's additions to the syntax. */
#define REG_BASIC 0
#define REG_EXTENDED 0x1
#define REG_ICASE 0x2
#define REG_NOSUB 0x4
#define REG_NEWLINE 0x8
#define REG_NOSPEC 0x10
#define REG_LITERAL REG_NOSPEC
#define REG_PEND 0x20
#define REG_MINIMAL 0x40
#define REG_UNGREEDY REG_MINIMAL
#define REG_DUMP 0x80
#define REG_ENHANCED 0x100

/* How to match: the text does not start or end a line, its place is in the
 * first match's; and which of the library's ways to use. */
#define REG_NOTBOL 0x1
#define REG_NOTEOL 0x2
#define REG_STARTEND 0x4
#define REG_TRACE 0x100
#define REG_LARGE 0x200
#define REG_BACKR 0x400
#define REG_BACKTRACKING_MATCHER REG_BACKR

/* Results. */
#define REG_ENOSYS (-1)
#define REG_NOMATCH 1
#define REG_BADPAT 2
#define REG_ECOLLATE 3
#define REG_ECTYPE 4
#define REG_EESCAPE 5
#define REG_ESUBREG 6
#define REG_EBRACK 7
#define REG_EPAREN 8
#define REG_EBRACE 9
#define REG_BADBR 10
#define REG_ERANGE 11
#define REG_ESPACE 12
#define REG_BADRPT 13
#define REG_EMPTY 14
#define REG_ASSERT 15
#define REG_INVARG 16
#define REG_ILLSEQ 17
#define REG_BADMAX 18

/* For regerror(): a result's name for its number, and the reverse. */
#define REG_ATOI 0xff
#define REG_ITOA 0x100

__BEGIN_DECLS

int regcomp(regex_t *_SYSROOT_RESTRICT, const char *_SYSROOT_RESTRICT pattern, int flags);
int regexec(const regex_t *_SYSROOT_RESTRICT, const char *_SYSROOT_RESTRICT text, size_t count,
            regmatch_t *_SYSROOT_RESTRICT places, int flags);
size_t regerror(int result, const regex_t *_SYSROOT_RESTRICT, char *_SYSROOT_RESTRICT message, size_t size);
void regfree(regex_t *);

/* With the length of the pattern or the text before the last arguments. */
int regncomp(regex_t *_SYSROOT_RESTRICT, const char *_SYSROOT_RESTRICT pattern, size_t length, int flags);
int regnexec(const regex_t *_SYSROOT_RESTRICT, const char *_SYSROOT_RESTRICT text, size_t length, size_t count,
             regmatch_t *_SYSROOT_RESTRICT places, int flags);

/* Of wide characters. */
int regwcomp(regex_t *_SYSROOT_RESTRICT, const wchar_t *_SYSROOT_RESTRICT pattern, int flags);
int regwexec(const regex_t *_SYSROOT_RESTRICT, const wchar_t *_SYSROOT_RESTRICT text, size_t count,
             regmatch_t *_SYSROOT_RESTRICT places, int flags);
int regwncomp(regex_t *_SYSROOT_RESTRICT, const wchar_t *_SYSROOT_RESTRICT pattern, size_t length, int flags);
int regwnexec(const regex_t *_SYSROOT_RESTRICT, const wchar_t *_SYSROOT_RESTRICT text, size_t length, size_t count,
              regmatch_t *_SYSROOT_RESTRICT places, int flags);

__END_DECLS

#endif
