/* Inline functions of <_wctype.h>: the wide character classes beyond
 * those of <___wctype.h>. */
#ifndef _SYSROOT_INLINES__WCTYPE_H_
#define _SYSROOT_INLINES__WCTYPE_H_

__BEGIN_DECLS

/* A space or a tab, or what the locale counts as one. */
__DARWIN_WCTYPE_TOP_inline int
iswblank(wint_t _wc)
{
    return __istype(_wc, _CTYPE_B);
}

/* A hexadecimal digit, in any script the locale has. */
__DARWIN_WCTYPE_TOP_inline int
iswhexnumber(wint_t _wc)
{
    return __istype(_wc, _CTYPE_X);
}

/* An ideogram. */
__DARWIN_WCTYPE_TOP_inline int
iswideogram(wint_t _wc)
{
    return __istype(_wc, _CTYPE_I);
}

/* A digit, in any script the locale has. */
__DARWIN_WCTYPE_TOP_inline int
iswnumber(wint_t _wc)
{
    return __istype(_wc, _CTYPE_D);
}

/* A phonogram. */
__DARWIN_WCTYPE_TOP_inline int
iswphonogram(wint_t _wc)
{
    return __istype(_wc, _CTYPE_Q);
}

/* A special character, such as a fraction. */
__DARWIN_WCTYPE_TOP_inline int
iswspecial(wint_t _wc)
{
    return __istype(_wc, _CTYPE_T);
}

/* A character the locale knows: one with any class at all. The low four
 * bits of the entry are a digit's value, not a class. */
__DARWIN_WCTYPE_TOP_inline int
iswrune(wint_t _wc)
{
    return __istype(_wc, ~0xFUL);
}

/* In the seven-bit range. */
__DARWIN_WCTYPE_TOP_inline int
iswascii(wint_t _wc)
{
    return _wc >= 0 && _wc <= 0x7F;
}

__END_DECLS

#endif
