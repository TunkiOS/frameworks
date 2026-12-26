/* Classes of wide characters: C11 7.30, iswalnum(3), wctype(3),
 * towctrans(3). The variants that take a locale are in <xlocale.h>. */
#ifndef _SYSROOT_WCTYPE_H
#define _SYSROOT_WCTYPE_H

#include <_darwin/types.h>

typedef __darwin_wint_t wint_t;
typedef __darwin_wctype_t wctype_t;
typedef __darwin_wctrans_t wctrans_t;

#ifndef WEOF
#define WEOF ((__darwin_wint_t)-1)
#endif

__BEGIN_DECLS

int iswalnum(wint_t character);
int iswalpha(wint_t character);
int iswblank(wint_t character);
int iswcntrl(wint_t character);
int iswdigit(wint_t character);
int iswgraph(wint_t character);
int iswlower(wint_t character);
int iswprint(wint_t character);
int iswpunct(wint_t character);
int iswspace(wint_t character);
int iswupper(wint_t character);
int iswxdigit(wint_t character);
wint_t towlower(wint_t character);
wint_t towupper(wint_t character);

/* Classes and mappings by name. */
wctype_t wctype(const char *name);
int iswctype(wint_t character, wctype_t type);
wctrans_t wctrans(const char *name);
wint_t towctrans(wint_t character, wctrans_t mapping);

__END_DECLS

#endif
