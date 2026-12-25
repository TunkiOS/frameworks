/* Inline functions of <xlocale/___wctype.h>: the C standard's wide character
 * classes and case conversion, in a given locale. */
#ifndef _SYSROOT_INLINES_XLOCALE____WCTYPE_H_
#define _SYSROOT_INLINES_XLOCALE____WCTYPE_H_

__BEGIN_DECLS

/* A letter or a digit. */
__DARWIN_WCTYPE_TOP_inline int
iswalnum_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_A | _CTYPE_D, _l);
}

/* A letter. */
__DARWIN_WCTYPE_TOP_inline int
iswalpha_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_A, _l);
}

/* A control character. */
__DARWIN_WCTYPE_TOP_inline int
iswcntrl_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_C, _l);
}

/* Printable and visible. */
__DARWIN_WCTYPE_TOP_inline int
iswgraph_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_G, _l);
}

/* A lower-case letter. */
__DARWIN_WCTYPE_TOP_inline int
iswlower_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_L, _l);
}

/* Printable, space included. */
__DARWIN_WCTYPE_TOP_inline int
iswprint_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_R, _l);
}

/* Printable, and neither space, letter nor digit. */
__DARWIN_WCTYPE_TOP_inline int
iswpunct_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_P, _l);
}

/* White space. */
__DARWIN_WCTYPE_TOP_inline int
iswspace_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_S, _l);
}

/* An upper-case letter. */
__DARWIN_WCTYPE_TOP_inline int
iswupper_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_U, _l);
}

/* A digit, in any script the locale has: unlike the function without a
 * locale, this one asks the locale given. */
__DARWIN_WCTYPE_TOP_inline int
iswdigit_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_D, _l);
}

/* A hexadecimal digit, in any script the locale has. */
__DARWIN_WCTYPE_TOP_inline int
iswxdigit_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_X, _l);
}

/* Whether _wc has the class that wctype_l() gave. */
__DARWIN_WCTYPE_TOP_inline int
iswctype_l(wint_t _wc, wctype_t _charclass, locale_t _l)
{
    return __istype_l(_wc, _charclass, _l);
}

/* The other case of a letter; any other character as it is. */
__DARWIN_WCTYPE_TOP_inline wint_t
towlower_l(wint_t _wc, locale_t _l)
{
    return __tolower_l(_wc, _l);
}

/* The other case of a letter; any other character as it is. */
__DARWIN_WCTYPE_TOP_inline wint_t
towupper_l(wint_t _wc, locale_t _l)
{
    return __toupper_l(_wc, _l);
}

__END_DECLS

#endif
