/* Inline function and function-like macros of <_stdio.h>. The macros are
 * here because the header first declares functions of the same names. */
#ifndef _SYSROOT_INLINES__STDIO_H_
#define _SYSROOT_INLINES__STDIO_H_

__BEGIN_DECLS

/* Write one character. _w goes down by one for each character put in the
 * buffer: from the room there is to 0 when all of it is buffered, and from 0
 * to _lbfsize, a negative number, when lines are (seen on macOS 27, where
 * fprintf() relies on it). Where no room is left, and at the end of a line
 * that is to be written out, the library takes over. */
__header_always_inline int
__sputc(int _c, FILE *_p)
{
    const unsigned char _byte = (unsigned char)_c;
    if (_p->_w > (_byte == '\n' ? 0 : _p->_lbfsize)) {
        unsigned char *_LIBC_UNSAFE_INDEXABLE _at = _p->_p;
        --_p->_w;
        _p->_p = _at + 1;
        *_LIBC_FORGE_PTR(_at, 1) = _byte;
        return _byte;
    }
    return __swbuf(_c, _p);
}

__END_DECLS

/* Read one character: the buffer's next, or, when none is left (_r), the
 * library's after it refills the buffer. */
#define __sgetc(p) \
    ((p)->_r > 0 ? (--(p)->_r, (int)*_LIBC_FORGE_PTR((p)->_p++, 1)) : __srget(p))

/* The stream's state, without its lock. */
#define __sfeof(p) (((p)->_flags & __SEOF) != 0)
#define __sferror(p) (((p)->_flags & __SERR) != 0)
#define __sclearerr(p) ((void)((p)->_flags &= ~(__SEOF | __SERR)))
#define __sfileno(p) ((p)->_file)

/* POSIX's unlocked character functions; the stream may be evaluated more
 * than once. */
#define getc_unlocked(fp) __sgetc(fp)
#define putc_unlocked(x, fp) __sputc(x, fp)
#define getchar_unlocked() getc_unlocked(stdin)
#define putchar_unlocked(x) putc_unlocked(x, stdout)

#if !defined(_POSIX_C_SOURCE) || defined(_DARWIN_C_SOURCE)
/* A stream that only reads, or only writes, through the function fn. */
#define fropen(cookie, fn) funopen(cookie, fn, 0, 0, 0)
#define fwopen(cookie, fn) funopen(cookie, 0, fn, 0, 0)

#define feof_unlocked(p) __sfeof(p)
#define ferror_unlocked(p) __sferror(p)
#define clearerr_unlocked(p) __sclearerr(p)
#define fileno_unlocked(p) __sfileno(p)
#endif

#endif
