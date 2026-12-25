/* Inline functions of <xlocale/_wctype.h>: the wide character classes beyond
 * those of <___wctype.h>, in a given locale. */
#ifndef _SYSROOT_INLINES_XLOCALE__WCTYPE_H_
#define _SYSROOT_INLINES_XLOCALE__WCTYPE_H_

__BEGIN_DECLS

/* A space or a tab, or what the locale counts as one. */
__DARWIN_WCTYPE_TOP_inline int
iswblank_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_B, _l);
}

/* A hexadecimal digit, in any script the locale has. */
__DARWIN_WCTYPE_TOP_inline int
iswhexnumber_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_X, _l);
}

/* An ideogram. */
__DARWIN_WCTYPE_TOP_inline int
iswideogram_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_I, _l);
}

/* A digit, in any script the locale has. */
__DARWIN_WCTYPE_TOP_inline int
iswnumber_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_D, _l);
}

/* A phonogram. */
__DARWIN_WCTYPE_TOP_inline int
iswphonogram_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_Q, _l);
}

/* A special character, such as a fraction. */
__DARWIN_WCTYPE_TOP_inline int
iswspecial_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, _CTYPE_T, _l);
}

/* A character the locale knows: one with any class at all. The low four
 * bits of the entry are a digit's value, not a class. */
__DARWIN_WCTYPE_TOP_inline int
iswrune_l(wint_t _wc, locale_t _l)
{
    return __istype_l(_wc, ~0xFUL, _l);
}

__END_DECLS

#endif
