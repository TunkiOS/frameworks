/* Locales: C11 7.11, setlocale(3), localeconv(3), and POSIX's locale
 * objects, newlocale(3). */
#ifndef _SYSROOT_LOCALE_PUBLIC_H
#define _SYSROOT_LOCALE_PUBLIC_H

#include <_darwin/locale.h>
#include <_darwin/types.h>
#define __need_NULL
#include <stddef.h>

/* Categories, for setlocale... */
#define LC_ALL 0
#define LC_COLLATE 1
#define LC_CTYPE 2
#define LC_MONETARY 3
#define LC_NUMERIC 4
#define LC_TIME 5
#define LC_MESSAGES 6

/* ...and as sets, for newlocale. Their bits are in another order. */
#define LC_COLLATE_MASK 0x01
#define LC_CTYPE_MASK 0x02
#define LC_MESSAGES_MASK 0x04
#define LC_MONETARY_MASK 0x08
#define LC_NUMERIC_MASK 0x10
#define LC_TIME_MASK 0x20
#define LC_ALL_MASK 0x3f

/* The process's locale, as uselocale returns it, and the C locale. */
#define LC_GLOBAL_LOCALE ((locale_t)-1)
#define LC_C_LOCALE ((locale_t)0)

/* How a locale writes numbers and amounts of money. */
struct lconv {
    char *decimal_point;
    char *thousands_sep;
    char *grouping;
    char *int_curr_symbol;
    char *currency_symbol;
    char *mon_decimal_point;
    char *mon_thousands_sep;
    char *mon_grouping;
    char *positive_sign;
    char *negative_sign;
    char int_frac_digits;
    char frac_digits;
    char p_cs_precedes;
    char p_sep_by_space;
    char n_cs_precedes;
    char n_sep_by_space;
    char p_sign_posn;
    char n_sign_posn;
    char int_p_cs_precedes;
    char int_n_cs_precedes;
    char int_p_sep_by_space;
    char int_n_sep_by_space;
    char int_p_sign_posn;
    char int_n_sign_posn;
};

__BEGIN_DECLS

char *setlocale(int category, const char *name);
struct lconv *localeconv(void);

locale_t newlocale(int categories, const char *name, locale_t base);
locale_t duplocale(locale_t locale);
int freelocale(locale_t locale);
locale_t uselocale(locale_t locale);

__END_DECLS

#endif
