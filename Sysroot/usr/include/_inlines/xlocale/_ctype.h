/* Inline functions of <xlocale/_ctype.h>: those of <_ctype.h>, in the
 * locale given rather than the current one. */
#ifndef _SYSROOT_INLINES_XLOCALE__CTYPE_H_
#define _SYSROOT_INLINES_XLOCALE__CTYPE_H_

__BEGIN_DECLS

/* Whether _c has one of the classes _f in locale _l; as in __istype, the
 * C locale speaks for the seven-bit characters. */
__DARWIN_CTYPE_inline int
__istype_l(__darwin_ct_rune_t _c, unsigned long _f, locale_t _l)
{
    if (_c >= 0 && _c <= 0x7F)
        return __isctype(_c, _f);
    return __maskrune_l(_c, _f, _l) != 0;
}

/* Case conversion by the locale's tables. */
__DARWIN_CTYPE_inline __darwin_ct_rune_t
__toupper_l(__darwin_ct_rune_t _c, locale_t _l)
{
    return ___toupper_l(_c, _l);
}

/* Case conversion by the locale's tables. */
__DARWIN_CTYPE_inline __darwin_ct_rune_t
__tolower_l(__darwin_ct_rune_t _c, locale_t _l)
{
    return ___tolower_l(_c, _l);
}

/* Columns _c takes on a terminal: the count the locale's entry has, one for
 * another printable character, -1 for an unprintable one. */
__DARWIN_CTYPE_inline int
__wcwidth_l(__darwin_ct_rune_t _c, locale_t _l)
{
    unsigned int _w = (unsigned int)__maskrune_l(_c, _CTYPE_SWM | _CTYPE_R, _l);
    if (_c == 0)
        return 0;
    if (_w & (unsigned int)_CTYPE_SWM)
        return (int)(_w >> _CTYPE_SWS);
    return (_w & _CTYPE_R) ? 1 : -1;
}

/* A letter or a digit. */
__DARWIN_CTYPE_TOP_inline int
isalnum_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_A | _CTYPE_D, l);
}

/* A letter. */
__DARWIN_CTYPE_TOP_inline int
isalpha_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_A, l);
}

/* A control character. */
__DARWIN_CTYPE_TOP_inline int
iscntrl_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_C, l);
}

/* Printable and visible. */
__DARWIN_CTYPE_TOP_inline int
isgraph_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_G, l);
}

/* A lower-case letter. */
__DARWIN_CTYPE_TOP_inline int
islower_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_L, l);
}

/* Printable, space included. */
__DARWIN_CTYPE_TOP_inline int
isprint_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_R, l);
}

/* Printable, and neither space, letter nor digit. */
__DARWIN_CTYPE_TOP_inline int
ispunct_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_P, l);
}

/* White space. */
__DARWIN_CTYPE_TOP_inline int
isspace_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_S, l);
}

/* An upper-case letter. */
__DARWIN_CTYPE_TOP_inline int
isupper_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_U, l);
}

/* A space or a tab, or what the locale counts as one. */
__DARWIN_CTYPE_TOP_inline int
isblank_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_B, l);
}

/* A digit, in any script the locale has: unlike the function without a
 * locale, this one asks the locale given. */
__DARWIN_CTYPE_TOP_inline int
isdigit_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_D, l);
}

/* A hexadecimal digit, in any script the locale has. */
__DARWIN_CTYPE_TOP_inline int
isxdigit_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_X, l);
}

/* A hexadecimal digit, in any script the locale has. */
__DARWIN_CTYPE_TOP_inline int
ishexnumber_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_X, l);
}

/* An ideogram. */
__DARWIN_CTYPE_TOP_inline int
isideogram_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_I, l);
}

/* A digit, in any script the locale has. */
__DARWIN_CTYPE_TOP_inline int
isnumber_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_D, l);
}

/* A phonogram. */
__DARWIN_CTYPE_TOP_inline int
isphonogram_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_Q, l);
}

/* A special character, such as a fraction. */
__DARWIN_CTYPE_TOP_inline int
isspecial_l(int c, locale_t l)
{
    return __istype_l(c, _CTYPE_T, l);
}

/* A character the locale knows: one with any class at all. The low four
 * bits of the entry are a digit's value, not a class. */
__DARWIN_CTYPE_TOP_inline int
isrune_l(int c, locale_t l)
{
    return __istype_l(c, ~0xFUL, l);
}

/* The other case of a letter; any other character as it is. */
__DARWIN_CTYPE_TOP_inline int
tolower_l(int c, locale_t l)
{
    return __tolower_l(c, l);
}

/* The other case of a letter; any other character as it is. */
__DARWIN_CTYPE_TOP_inline int
toupper_l(int c, locale_t l)
{
    return __toupper_l(c, l);
}

/* The value of a hexadecimal digit, 0 for anything else. */
__DARWIN_CTYPE_TOP_inline int
digittoint_l(int c, locale_t l)
{
    return __maskrune_l(c, 0xF, l);
}

__END_DECLS

#endif
