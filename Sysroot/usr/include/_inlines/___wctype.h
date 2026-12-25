/* Inline functions of <___wctype.h>: the C standard's wide character
 * classes and case conversion. */
#ifndef _SYSROOT_INLINES____WCTYPE_H_
#define _SYSROOT_INLINES____WCTYPE_H_

__BEGIN_DECLS

/* A letter or a digit. */
__DARWIN_WCTYPE_TOP_inline int
iswalnum(wint_t _wc)
{
    return __istype(_wc, _CTYPE_A | _CTYPE_D);
}

/* A letter. */
__DARWIN_WCTYPE_TOP_inline int
iswalpha(wint_t _wc)
{
    return __istype(_wc, _CTYPE_A);
}

/* A control character. */
__DARWIN_WCTYPE_TOP_inline int
iswcntrl(wint_t _wc)
{
    return __istype(_wc, _CTYPE_C);
}

/* Printable and visible. */
__DARWIN_WCTYPE_TOP_inline int
iswgraph(wint_t _wc)
{
    return __istype(_wc, _CTYPE_G);
}

/* A lower-case letter. */
__DARWIN_WCTYPE_TOP_inline int
iswlower(wint_t _wc)
{
    return __istype(_wc, _CTYPE_L);
}

/* Printable, space included. */
__DARWIN_WCTYPE_TOP_inline int
iswprint(wint_t _wc)
{
    return __istype(_wc, _CTYPE_R);
}

/* Printable, and neither space, letter nor digit. */
__DARWIN_WCTYPE_TOP_inline int
iswpunct(wint_t _wc)
{
    return __istype(_wc, _CTYPE_P);
}

/* White space. */
__DARWIN_WCTYPE_TOP_inline int
iswspace(wint_t _wc)
{
    return __istype(_wc, _CTYPE_S);
}

/* An upper-case letter. */
__DARWIN_WCTYPE_TOP_inline int
iswupper(wint_t _wc)
{
    return __istype(_wc, _CTYPE_U);
}

/* One of 0 to 9, whatever the locale. */
__DARWIN_WCTYPE_TOP_inline int
iswdigit(wint_t _wc)
{
    return __isctype(_wc, _CTYPE_D);
}

/* One of 0 to 9, a to f and A to F, whatever the locale. */
__DARWIN_WCTYPE_TOP_inline int
iswxdigit(wint_t _wc)
{
    return __isctype(_wc, _CTYPE_X);
}

/* Whether _wc has the class that wctype() gave. */
__DARWIN_WCTYPE_TOP_inline int
iswctype(wint_t _wc, wctype_t _charclass)
{
    return __istype(_wc, _charclass);
}

/* The other case of a letter; any other character as it is. */
__DARWIN_WCTYPE_TOP_inline wint_t
towlower(wint_t _wc)
{
    return __tolower(_wc);
}

/* The other case of a letter; any other character as it is. */
__DARWIN_WCTYPE_TOP_inline wint_t
towupper(wint_t _wc)
{
    return __toupper(_wc);
}

__END_DECLS

#endif
