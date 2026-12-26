/* Wide characters and strings: C11 7.29, wmemchr(3), multibyte(3) and the
 * pages of the functions. The variants that take a locale are in
 * <xlocale.h>. */
#ifndef _SYSROOT_WCHAR_H
#define _SYSROOT_WCHAR_H

#include <_darwin/types.h>
#include <stdio.h>
#include <time.h>
#include <wctype.h>

#ifndef __cplusplus
typedef __darwin_wchar_t wchar_t;
#endif
typedef __darwin_mbstate_t mbstate_t;

#ifndef WCHAR_MIN
#define WCHAR_MIN (-__WCHAR_MAX__ - 1)
#define WCHAR_MAX __WCHAR_MAX__
#endif

__BEGIN_DECLS

/* Strings. */
size_t wcslen(const wchar_t *text);
size_t wcsnlen(const wchar_t *text, size_t limit);
wchar_t *wcscpy(wchar_t *_SYSROOT_RESTRICT destination, const wchar_t *_SYSROOT_RESTRICT source);
wchar_t *wcsncpy(wchar_t *_SYSROOT_RESTRICT destination, const wchar_t *_SYSROOT_RESTRICT source, size_t size);
wchar_t *wcscat(wchar_t *_SYSROOT_RESTRICT destination, const wchar_t *_SYSROOT_RESTRICT source);
wchar_t *wcsncat(wchar_t *_SYSROOT_RESTRICT destination, const wchar_t *_SYSROOT_RESTRICT source, size_t limit);
size_t wcslcpy(wchar_t *destination, const wchar_t *source, size_t size);
size_t wcslcat(wchar_t *destination, const wchar_t *source, size_t size);
wchar_t *wcsdup(const wchar_t *text);
int wcscmp(const wchar_t *left, const wchar_t *right);
int wcsncmp(const wchar_t *left, const wchar_t *right, size_t limit);
int wcscoll(const wchar_t *left, const wchar_t *right);
size_t wcsxfrm(wchar_t *_SYSROOT_RESTRICT destination, const wchar_t *_SYSROOT_RESTRICT source, size_t size);
wchar_t *wcschr(const wchar_t *text, wchar_t character);
wchar_t *wcsrchr(const wchar_t *text, wchar_t character);
wchar_t *wcspbrk(const wchar_t *text, const wchar_t *characters);
wchar_t *wcsstr(const wchar_t *_SYSROOT_RESTRICT text, const wchar_t *_SYSROOT_RESTRICT wanted);
size_t wcsspn(const wchar_t *text, const wchar_t *accepted);
size_t wcscspn(const wchar_t *text, const wchar_t *rejected);
wchar_t *wcstok(wchar_t *_SYSROOT_RESTRICT text, const wchar_t *_SYSROOT_RESTRICT separators, wchar_t **_SYSROOT_RESTRICT state);

/* Arrays. */
wchar_t *wmemchr(const wchar_t *memory, wchar_t character, size_t count);
int wmemcmp(const wchar_t *left, const wchar_t *right, size_t count);
wchar_t *wmemcpy(wchar_t *_SYSROOT_RESTRICT destination, const wchar_t *_SYSROOT_RESTRICT source, size_t count);
wchar_t *wmemmove(wchar_t *destination, const wchar_t *source, size_t count);
wchar_t *wmemset(wchar_t *memory, wchar_t character, size_t count);

/* To and from the locale's multibyte characters. */
wint_t btowc(int byte);
int wctob(wint_t character);
int mbsinit(const mbstate_t *state);
size_t mbrlen(const char *_SYSROOT_RESTRICT bytes, size_t size, mbstate_t *_SYSROOT_RESTRICT state);
size_t mbrtowc(wchar_t *_SYSROOT_RESTRICT character, const char *_SYSROOT_RESTRICT bytes, size_t size, mbstate_t *_SYSROOT_RESTRICT state);
size_t wcrtomb(char *_SYSROOT_RESTRICT bytes, wchar_t character, mbstate_t *_SYSROOT_RESTRICT state);
size_t mbsrtowcs(wchar_t *_SYSROOT_RESTRICT text, const char **_SYSROOT_RESTRICT bytes, size_t count, mbstate_t *_SYSROOT_RESTRICT state);
size_t mbsnrtowcs(wchar_t *_SYSROOT_RESTRICT text, const char **_SYSROOT_RESTRICT bytes, size_t size, size_t count, mbstate_t *_SYSROOT_RESTRICT state);
size_t wcsrtombs(char *_SYSROOT_RESTRICT bytes, const wchar_t **_SYSROOT_RESTRICT text, size_t size, mbstate_t *_SYSROOT_RESTRICT state);
size_t wcsnrtombs(char *_SYSROOT_RESTRICT bytes, const wchar_t **_SYSROOT_RESTRICT text, size_t count, size_t size, mbstate_t *_SYSROOT_RESTRICT state);

/* Numbers and dates. */
long wcstol(const wchar_t *_SYSROOT_RESTRICT text, wchar_t **_SYSROOT_RESTRICT end, int base);
long long wcstoll(const wchar_t *_SYSROOT_RESTRICT text, wchar_t **_SYSROOT_RESTRICT end, int base);
unsigned long wcstoul(const wchar_t *_SYSROOT_RESTRICT text, wchar_t **_SYSROOT_RESTRICT end, int base);
unsigned long long wcstoull(const wchar_t *_SYSROOT_RESTRICT text, wchar_t **_SYSROOT_RESTRICT end, int base);
float wcstof(const wchar_t *_SYSROOT_RESTRICT text, wchar_t **_SYSROOT_RESTRICT end);
double wcstod(const wchar_t *_SYSROOT_RESTRICT text, wchar_t **_SYSROOT_RESTRICT end);
long double wcstold(const wchar_t *_SYSROOT_RESTRICT text, wchar_t **_SYSROOT_RESTRICT end);
size_t wcsftime(wchar_t *_SYSROOT_RESTRICT text, size_t size, const wchar_t *_SYSROOT_RESTRICT format, const struct tm *_SYSROOT_RESTRICT date);

/* The columns text takes on a terminal. */
int wcwidth(wchar_t character);
int wcswidth(const wchar_t *text, size_t limit);

/* Streams. */
int fwide(FILE *stream, int mode);
wint_t fgetwc(FILE *stream);
wint_t getwc(FILE *stream);
wint_t getwchar(void);
wint_t ungetwc(wint_t character, FILE *stream);
wchar_t *fgetws(wchar_t *_SYSROOT_RESTRICT text, int size, FILE *_SYSROOT_RESTRICT stream);
wint_t fputwc(wchar_t character, FILE *stream);
wint_t putwc(wchar_t character, FILE *stream);
wint_t putwchar(wchar_t character);
int fputws(const wchar_t *_SYSROOT_RESTRICT text, FILE *_SYSROOT_RESTRICT stream);

int wprintf(const wchar_t *_SYSROOT_RESTRICT format, ...);
int fwprintf(FILE *_SYSROOT_RESTRICT stream, const wchar_t *_SYSROOT_RESTRICT format, ...);
int swprintf(wchar_t *_SYSROOT_RESTRICT text, size_t size, const wchar_t *_SYSROOT_RESTRICT format, ...);
int vwprintf(const wchar_t *_SYSROOT_RESTRICT format, __darwin_va_list arguments);
int vfwprintf(FILE *_SYSROOT_RESTRICT stream, const wchar_t *_SYSROOT_RESTRICT format, __darwin_va_list arguments);
int vswprintf(wchar_t *_SYSROOT_RESTRICT text, size_t size, const wchar_t *_SYSROOT_RESTRICT format, __darwin_va_list arguments);
int wscanf(const wchar_t *_SYSROOT_RESTRICT format, ...);
int fwscanf(FILE *_SYSROOT_RESTRICT stream, const wchar_t *_SYSROOT_RESTRICT format, ...);
int swscanf(const wchar_t *_SYSROOT_RESTRICT text, const wchar_t *_SYSROOT_RESTRICT format, ...);
int vwscanf(const wchar_t *_SYSROOT_RESTRICT format, __darwin_va_list arguments);
int vfwscanf(FILE *_SYSROOT_RESTRICT stream, const wchar_t *_SYSROOT_RESTRICT format, __darwin_va_list arguments);
int vswscanf(const wchar_t *_SYSROOT_RESTRICT text, const wchar_t *_SYSROOT_RESTRICT format, __darwin_va_list arguments);

__END_DECLS

#endif
