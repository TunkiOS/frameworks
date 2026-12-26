/* The C library's functions with a locale of their own instead of the
 * current one: xlocale(3). The locale comes last, or before the format if
 * arguments follow it; a null one is the C locale. */
#ifndef _SYSROOT_XLOCALE_H
#define _SYSROOT_XLOCALE_H

#include <ctype.h>
#include <langinfo.h>
#include <locale.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <wchar.h>
#include <wctype.h>

__BEGIN_DECLS

/* Locales. */
struct lconv *localeconv_l(locale_t locale);
char *nl_langinfo_l(nl_item item, locale_t locale);
const char *querylocale(int categories, locale_t locale);

/* MB_CUR_MAX for a locale, and for the thread's: <stdlib.h>'s is the
 * process's. */
int ___mb_cur_max(void);
int ___mb_cur_max_l(locale_t locale);
#undef MB_CUR_MAX
#define MB_CUR_MAX ___mb_cur_max()
#define MB_CUR_MAX_L(locale) ___mb_cur_max_l(locale)

/* Characters. */
int isalnum_l(int character, locale_t locale);
int isalpha_l(int character, locale_t locale);
int isblank_l(int character, locale_t locale);
int iscntrl_l(int character, locale_t locale);
int isdigit_l(int character, locale_t locale);
int isgraph_l(int character, locale_t locale);
int islower_l(int character, locale_t locale);
int isprint_l(int character, locale_t locale);
int ispunct_l(int character, locale_t locale);
int isspace_l(int character, locale_t locale);
int isupper_l(int character, locale_t locale);
int isxdigit_l(int character, locale_t locale);
int tolower_l(int character, locale_t locale);
int toupper_l(int character, locale_t locale);

/* Wide characters. */
int iswalnum_l(wint_t character, locale_t locale);
int iswalpha_l(wint_t character, locale_t locale);
int iswblank_l(wint_t character, locale_t locale);
int iswcntrl_l(wint_t character, locale_t locale);
int iswdigit_l(wint_t character, locale_t locale);
int iswgraph_l(wint_t character, locale_t locale);
int iswlower_l(wint_t character, locale_t locale);
int iswprint_l(wint_t character, locale_t locale);
int iswpunct_l(wint_t character, locale_t locale);
int iswspace_l(wint_t character, locale_t locale);
int iswupper_l(wint_t character, locale_t locale);
int iswxdigit_l(wint_t character, locale_t locale);
wint_t towlower_l(wint_t character, locale_t locale);
wint_t towupper_l(wint_t character, locale_t locale);
wctype_t wctype_l(const char *name, locale_t locale);
int iswctype_l(wint_t character, wctype_t type, locale_t locale);
wctrans_t wctrans_l(const char *name, locale_t locale);
wint_t towctrans_l(wint_t character, wctrans_t mapping, locale_t locale);

/* Strings and dates. */
int strcasecmp_l(const char *left, const char *right, locale_t locale);
int strncasecmp_l(const char *left, const char *right, size_t limit, locale_t locale);
char *strcasestr_l(const char *text, const char *wanted, locale_t locale);
int strcoll_l(const char *left, const char *right, locale_t locale);
size_t strxfrm_l(char *destination, const char *source, size_t size, locale_t locale);
int wcscoll_l(const wchar_t *left, const wchar_t *right, locale_t locale);
size_t wcsxfrm_l(wchar_t *_SYSROOT_RESTRICT destination, const wchar_t *_SYSROOT_RESTRICT source, size_t size, locale_t locale);
size_t strftime_l(char *_SYSROOT_RESTRICT text, size_t size, const char *_SYSROOT_RESTRICT format, const struct tm *_SYSROOT_RESTRICT date, locale_t locale);
char *strptime_l(const char *_SYSROOT_RESTRICT text, const char *_SYSROOT_RESTRICT format, struct tm *_SYSROOT_RESTRICT date, locale_t locale);
size_t wcsftime_l(wchar_t *_SYSROOT_RESTRICT text, size_t size, const wchar_t *_SYSROOT_RESTRICT format, const struct tm *_SYSROOT_RESTRICT date, locale_t locale);

/* Text to numbers. */
int atoi_l(const char *text, locale_t locale);
double atof_l(const char *text, locale_t locale);
long strtol_l(const char *text, char **end, int base, locale_t locale);
long long strtoll_l(const char *text, char **end, int base, locale_t locale);
unsigned long strtoul_l(const char *text, char **end, int base, locale_t locale);
unsigned long long strtoull_l(const char *text, char **end, int base, locale_t locale);
float strtof_l(const char *text, char **end, locale_t locale);
double strtod_l(const char *text, char **end, locale_t locale);
long double strtold_l(const char *text, char **end, locale_t locale);
float wcstof_l(const wchar_t *_SYSROOT_RESTRICT text, wchar_t **_SYSROOT_RESTRICT end, locale_t locale);
double wcstod_l(const wchar_t *_SYSROOT_RESTRICT text, wchar_t **_SYSROOT_RESTRICT end, locale_t locale);

/* Multibyte characters. */
int mbtowc_l(wchar_t *_SYSROOT_RESTRICT character, const char *_SYSROOT_RESTRICT bytes, size_t size, locale_t locale);
size_t mbstowcs_l(wchar_t *_SYSROOT_RESTRICT text, const char *_SYSROOT_RESTRICT bytes, size_t count, locale_t locale);
size_t wcstombs_l(char *bytes, const wchar_t *_SYSROOT_RESTRICT text, size_t size, locale_t locale);
wint_t btowc_l(int byte, locale_t locale);
int wctob_l(wint_t character, locale_t locale);
size_t mbrlen_l(const char *_SYSROOT_RESTRICT bytes, size_t size, mbstate_t *_SYSROOT_RESTRICT state, locale_t locale);
size_t mbrtowc_l(wchar_t *_SYSROOT_RESTRICT character, const char *_SYSROOT_RESTRICT bytes, size_t size, mbstate_t *_SYSROOT_RESTRICT state, locale_t locale);
size_t wcrtomb_l(char *_SYSROOT_RESTRICT bytes, wchar_t character, mbstate_t *_SYSROOT_RESTRICT state, locale_t locale);
size_t mbsrtowcs_l(wchar_t *_SYSROOT_RESTRICT text, const char **_SYSROOT_RESTRICT bytes, size_t count, mbstate_t *_SYSROOT_RESTRICT state, locale_t locale);
size_t mbsnrtowcs_l(wchar_t *_SYSROOT_RESTRICT text, const char **_SYSROOT_RESTRICT bytes, size_t size, size_t count, mbstate_t *_SYSROOT_RESTRICT state, locale_t locale);
size_t wcsrtombs_l(char *_SYSROOT_RESTRICT bytes, const wchar_t **_SYSROOT_RESTRICT text, size_t size, mbstate_t *_SYSROOT_RESTRICT state, locale_t locale);
size_t wcsnrtombs_l(char *_SYSROOT_RESTRICT bytes, const wchar_t **_SYSROOT_RESTRICT text, size_t count, size_t size, mbstate_t *_SYSROOT_RESTRICT state, locale_t locale);

/* Formatted output and input. */
int printf_l(locale_t _SYSROOT_RESTRICT locale, const char *_SYSROOT_RESTRICT format, ...) __printflike(2, 3);
int fprintf_l(FILE *_SYSROOT_RESTRICT stream, locale_t _SYSROOT_RESTRICT locale, const char *_SYSROOT_RESTRICT format, ...) __printflike(3, 4);
int sprintf_l(char *_SYSROOT_RESTRICT text, locale_t _SYSROOT_RESTRICT locale, const char *_SYSROOT_RESTRICT format, ...) __printflike(3, 4);
int snprintf_l(char *_SYSROOT_RESTRICT text, size_t size, locale_t _SYSROOT_RESTRICT locale, const char *_SYSROOT_RESTRICT format, ...) __printflike(4, 5);
int asprintf_l(char **_SYSROOT_RESTRICT text, locale_t _SYSROOT_RESTRICT locale, const char *_SYSROOT_RESTRICT format, ...) __printflike(3, 4);
int vprintf_l(locale_t _SYSROOT_RESTRICT locale, const char *_SYSROOT_RESTRICT format, va_list arguments) __printflike(2, 0);
int vfprintf_l(FILE *_SYSROOT_RESTRICT stream, locale_t _SYSROOT_RESTRICT locale, const char *_SYSROOT_RESTRICT format, va_list arguments) __printflike(3, 0);
int vsprintf_l(char *_SYSROOT_RESTRICT text, locale_t _SYSROOT_RESTRICT locale, const char *_SYSROOT_RESTRICT format, va_list arguments) __printflike(3, 0);
int vsnprintf_l(char *_SYSROOT_RESTRICT text, size_t size, locale_t _SYSROOT_RESTRICT locale, const char *_SYSROOT_RESTRICT format, va_list arguments) __printflike(4, 0);
int vasprintf_l(char **_SYSROOT_RESTRICT text, locale_t _SYSROOT_RESTRICT locale, const char *_SYSROOT_RESTRICT format, va_list arguments) __printflike(3, 0);
int sscanf_l(const char *_SYSROOT_RESTRICT text, locale_t _SYSROOT_RESTRICT locale, const char *_SYSROOT_RESTRICT format, ...) __scanflike(3, 4);
int vsscanf_l(const char *_SYSROOT_RESTRICT text, locale_t _SYSROOT_RESTRICT locale, const char *_SYSROOT_RESTRICT format, va_list arguments) __scanflike(3, 0);

__END_DECLS

#endif
