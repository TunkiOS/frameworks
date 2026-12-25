/* Inline functions of <_ctype.h>: classification and case conversion,
 * over the runtime's lookup of a character's classes (__maskrune). */
#ifndef _SYSROOT_INLINES__CTYPE_H_
#define _SYSROOT_INLINES__CTYPE_H_

__BEGIN_DECLS

/* Whether _c has one of the classes _f in the C locale, where only single
 * bytes have any. */
__DARWIN_CTYPE_inline __darwin_ct_rune_t
__isctype(__darwin_ct_rune_t _c, unsigned long _f)
{
    if (_c < 0 || _c >= _CACHED_RUNES)
        return 0;
    return (_DefaultRuneLocale.__runetype[_c] & _f) != 0;
}

/* The same in the current locale. The seven-bit characters have their classes
 * from the C locale in every other one: isgraph('~') holds in ja_JP.SJIS,
 * whose own table has no entry for it (seen on macOS 27). */
__DARWIN_CTYPE_inline int
__istype(__darwin_ct_rune_t _c, unsigned long _f)
{
    if (_c >= 0 && _c <= 0x7F)
        return __isctype(_c, _f);
    return __maskrune(_c, _f) != 0;
}

/* Columns _c takes on a terminal: the count the locale's entry has, one for
 * another printable character, -1 for an unprintable one. */
__DARWIN_CTYPE_inline int
__wcwidth(__darwin_ct_rune_t _c)
{
    unsigned int _w = (unsigned int)__maskrune(_c, _CTYPE_SWM | _CTYPE_R);
    if (_c == 0)
        return 0;
    if (_w & (unsigned int)_CTYPE_SWM)
        return (int)(_w >> _CTYPE_SWS);
    return (_w & _CTYPE_R) ? 1 : -1;
}

/* In the seven-bit range. */
__DARWIN_CTYPE_TOP_inline int
isascii(int _c)
{
    return _c >= 0 && _c <= 0x7F;
}

/* The low seven bits. */
__DARWIN_CTYPE_TOP_inline int
toascii(int _c)
{
    return _c & 0x7F;
}

/* A letter or a digit. */
__DARWIN_CTYPE_TOP_inline int
isalnum(int _c)
{
    return __istype(_c, _CTYPE_A | _CTYPE_D);
}

/* A letter. */
__DARWIN_CTYPE_TOP_inline int
isalpha(int _c)
{
    return __istype(_c, _CTYPE_A);
}

/* A control character. */
__DARWIN_CTYPE_TOP_inline int
iscntrl(int _c)
{
    return __istype(_c, _CTYPE_C);
}

/* Printable and visible. */
__DARWIN_CTYPE_TOP_inline int
isgraph(int _c)
{
    return __istype(_c, _CTYPE_G);
}

/* A lower-case letter. */
__DARWIN_CTYPE_TOP_inline int
islower(int _c)
{
    return __istype(_c, _CTYPE_L);
}

/* Printable, space included. */
__DARWIN_CTYPE_TOP_inline int
isprint(int _c)
{
    return __istype(_c, _CTYPE_R);
}

/* Printable, and neither space, letter nor digit. */
__DARWIN_CTYPE_TOP_inline int
ispunct(int _c)
{
    return __istype(_c, _CTYPE_P);
}

/* White space. */
__DARWIN_CTYPE_TOP_inline int
isspace(int _c)
{
    return __istype(_c, _CTYPE_S);
}

/* An upper-case letter. */
__DARWIN_CTYPE_TOP_inline int
isupper(int _c)
{
    return __istype(_c, _CTYPE_U);
}

/* A space or a tab, or what the locale counts as one. */
__DARWIN_CTYPE_TOP_inline int
isblank(int _c)
{
    return __istype(_c, _CTYPE_B);
}

/* One of 0 to 9, whatever the locale. */
__DARWIN_CTYPE_TOP_inline int
isdigit(int _c)
{
    return __isctype(_c, _CTYPE_D);
}

/* One of 0 to 9, a to f and A to F, whatever the locale. */
__DARWIN_CTYPE_TOP_inline int
isxdigit(int _c)
{
    return __isctype(_c, _CTYPE_X);
}

/* A hexadecimal digit, in any script the locale has. */
__DARWIN_CTYPE_TOP_inline int
ishexnumber(int _c)
{
    return __istype(_c, _CTYPE_X);
}

/* An ideogram. */
__DARWIN_CTYPE_TOP_inline int
isideogram(int _c)
{
    return __istype(_c, _CTYPE_I);
}

/* A digit, in any script the locale has. */
__DARWIN_CTYPE_TOP_inline int
isnumber(int _c)
{
    return __istype(_c, _CTYPE_D);
}

/* A phonogram. */
__DARWIN_CTYPE_TOP_inline int
isphonogram(int _c)
{
    return __istype(_c, _CTYPE_Q);
}

/* A special character, such as a fraction. */
__DARWIN_CTYPE_TOP_inline int
isspecial(int _c)
{
    return __istype(_c, _CTYPE_T);
}

/* A character the locale knows: one with any class at all. The low four
 * bits of the entry are a digit's value, not a class. */
__DARWIN_CTYPE_TOP_inline int
isrune(int _c)
{
    return __istype(_c, ~0xFUL);
}

/* The other case of a letter; any other character as it is. */
__DARWIN_CTYPE_TOP_inline int
tolower(int _c)
{
    return __tolower(_c);
}

/* The other case of a letter; any other character as it is. */
__DARWIN_CTYPE_TOP_inline int
toupper(int _c)
{
    return __toupper(_c);
}

/* The value of a hexadecimal digit, 0 for anything else. */
__DARWIN_CTYPE_TOP_inline int
digittoint(int _c)
{
    return __maskrune(_c, 0xF);
}

__END_DECLS

#endif
