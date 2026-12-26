/* Streams: C11 7.21, stdio(3), and what POSIX and the BSDs add. The variants
 * that take a locale are in <xlocale.h>, wide characters in <wchar.h>. */
#ifndef _SYSROOT_STDIO_H
#define _SYSROOT_STDIO_H

#include <_darwin/types.h>
#define __need_NULL
#include <stddef.h>
#include <sys/stdio.h>

typedef __darwin_size_t size_t;
typedef __darwin_ssize_t ssize_t;
typedef __darwin_off_t off_t;
typedef __builtin_va_list va_list;
typedef __darwin_off_t fpos_t;

/* A stream. Programs use the functions below and never a field; the layout
 * is here because a FILE has a size, which Swift needs to have a pointer to
 * one. */
struct __sbuf {
    unsigned char *_base;
    int _size;
};
struct __sFILEX;
typedef struct __sFILE {
    unsigned char *_p; /* the next byte in the buffer */
    int _r;            /* what is left to read */
    int _w;            /* the room left to write */
    short _flags;
    short _file; /* the descriptor */
    struct __sbuf _bf;
    int _lbfsize;

    /* What funopen was given. */
    void *_cookie;
    int (*_Nullable _close)(void *);
    int (*_Nullable _read)(void *, char *, int);
    fpos_t (*_Nullable _seek)(void *, fpos_t, int);
    int (*_Nullable _write)(void *, const char *, int);

    /* Bytes pushed back, small buffers, and the place in the file. */
    struct __sbuf _ub;
    struct __sFILEX *_extra;
    int _ur;
    unsigned char _ubuf[3];
    unsigned char _nbuf[1];
    struct __sbuf _lb;
    int _blksize;
    fpos_t _offset;
} FILE;

#define EOF (-1)

/* fseek's origins. */
#define SEEK_SET 0
#define SEEK_CUR 1
#define SEEK_END 2

/* setvbuf's modes: a full buffer, a line, none. */
#define _IOFBF 0
#define _IOLBF 1
#define _IONBF 2

/* Limits. */
#define BUFSIZ 1024
#define FILENAME_MAX 1024
#define FOPEN_MAX 20
#define L_ctermid 1024
#define L_tmpnam 1024
#define TMP_MAX 308915776
#define P_tmpdir "/var/tmp/"

__BEGIN_DECLS

/* The standard streams. */
extern FILE *__stdinp;
extern FILE *__stdoutp;
extern FILE *__stderrp;
#define stdin __stdinp
#define stdout __stdoutp
#define stderr __stderrp

/* Opening and closing. */
FILE *fopen(const char *_SYSROOT_RESTRICT path, const char *_SYSROOT_RESTRICT mode);
FILE *freopen(const char *_SYSROOT_RESTRICT path, const char *_SYSROOT_RESTRICT mode, FILE *_SYSROOT_RESTRICT stream);
FILE *fdopen(int descriptor, const char *mode);
FILE *fmemopen(void *_SYSROOT_RESTRICT memory, size_t size, const char *_SYSROOT_RESTRICT mode);
FILE *open_memstream(char **memory, size_t *size);
FILE *funopen(const void *cookie, int (*_Nullable reader)(void *, char *, int), int (*_Nullable writer)(void *, const char *, int),
              fpos_t (*_Nullable seeker)(void *, fpos_t, int), int (*_Nullable closer)(void *));
FILE *popen(const char *command, const char *mode);
int pclose(FILE *stream);
int fclose(FILE *stream);
int fileno(FILE *stream);

/* Buffers. */
int fflush(FILE *stream);
int fpurge(FILE *stream);
void setbuf(FILE *_SYSROOT_RESTRICT stream, char *_SYSROOT_RESTRICT buffer);
void setbuffer(FILE *stream, char *buffer, int size);
int setlinebuf(FILE *stream);
int setvbuf(FILE *_SYSROOT_RESTRICT stream, char *_SYSROOT_RESTRICT buffer, int mode, size_t size);

/* State. */
int feof(FILE *stream);
int ferror(FILE *stream);
void clearerr(FILE *stream);
void perror(const char *prefix);

/* Position. */
int fseek(FILE *stream, long offset, int origin);
int fseeko(FILE *stream, off_t offset, int origin);
long ftell(FILE *stream);
off_t ftello(FILE *stream);
int fgetpos(FILE *_SYSROOT_RESTRICT stream, fpos_t *position);
int fsetpos(FILE *stream, const fpos_t *position);
void rewind(FILE *stream);

/* Blocks. */
size_t fread(void *_SYSROOT_RESTRICT items, size_t size, size_t count, FILE *_SYSROOT_RESTRICT stream);
size_t fwrite(const void *_SYSROOT_RESTRICT items, size_t size, size_t count, FILE *_SYSROOT_RESTRICT stream);

/* Characters and lines. */
int fgetc(FILE *stream);
int getc(FILE *stream);
int getchar(void);
int ungetc(int character, FILE *stream);
int fputc(int character, FILE *stream);
int putc(int character, FILE *stream);
int putchar(int character);
char *fgets(char *_SYSROOT_RESTRICT text, int size, FILE *stream);
char *gets(char *text) __deprecated_msg("gets() cannot know the size of its buffer; use fgets().");
int fputs(const char *_SYSROOT_RESTRICT text, FILE *_SYSROOT_RESTRICT stream);
int puts(const char *text);
ssize_t getdelim(char **_SYSROOT_RESTRICT line, size_t *_SYSROOT_RESTRICT capacity, int delimiter, FILE *_SYSROOT_RESTRICT stream);
ssize_t getline(char **_SYSROOT_RESTRICT line, size_t *_SYSROOT_RESTRICT capacity, FILE *_SYSROOT_RESTRICT stream);
char *fgetln(FILE *stream, size_t *length);

/* Locking a stream, and the functions for one that is locked. */
void flockfile(FILE *stream);
int ftrylockfile(FILE *stream);
void funlockfile(FILE *stream);
int getc_unlocked(FILE *stream);
int getchar_unlocked(void);
int putc_unlocked(int character, FILE *stream);
int putchar_unlocked(int character);

/* Formatted output: printf(3). */
int printf(const char *_SYSROOT_RESTRICT format, ...) __printflike(1, 2);
int fprintf(FILE *_SYSROOT_RESTRICT stream, const char *_SYSROOT_RESTRICT format, ...) __printflike(2, 3);
int dprintf(int descriptor, const char *_SYSROOT_RESTRICT format, ...) __printflike(2, 3);
int sprintf(char *_SYSROOT_RESTRICT text, const char *_SYSROOT_RESTRICT format, ...) __printflike(2, 3);
int snprintf(char *_SYSROOT_RESTRICT text, size_t size, const char *_SYSROOT_RESTRICT format, ...) __printflike(3, 4);
int asprintf(char **_SYSROOT_RESTRICT text, const char *_SYSROOT_RESTRICT format, ...) __printflike(2, 3);
int vprintf(const char *_SYSROOT_RESTRICT format, va_list arguments) __printflike(1, 0);
int vfprintf(FILE *_SYSROOT_RESTRICT stream, const char *_SYSROOT_RESTRICT format, va_list arguments) __printflike(2, 0);
int vdprintf(int descriptor, const char *_SYSROOT_RESTRICT format, va_list arguments) __printflike(2, 0);
int vsprintf(char *_SYSROOT_RESTRICT text, const char *_SYSROOT_RESTRICT format, va_list arguments) __printflike(2, 0);
int vsnprintf(char *_SYSROOT_RESTRICT text, size_t size, const char *_SYSROOT_RESTRICT format, va_list arguments) __printflike(3, 0);
int vasprintf(char **_SYSROOT_RESTRICT text, const char *_SYSROOT_RESTRICT format, va_list arguments) __printflike(2, 0);

/* Formatted input: scanf(3). */
int scanf(const char *_SYSROOT_RESTRICT format, ...) __scanflike(1, 2);
int fscanf(FILE *_SYSROOT_RESTRICT stream, const char *_SYSROOT_RESTRICT format, ...) __scanflike(2, 3);
int sscanf(const char *_SYSROOT_RESTRICT text, const char *_SYSROOT_RESTRICT format, ...) __scanflike(2, 3);
int vscanf(const char *_SYSROOT_RESTRICT format, va_list arguments) __scanflike(1, 0);
int vfscanf(FILE *_SYSROOT_RESTRICT stream, const char *_SYSROOT_RESTRICT format, va_list arguments) __scanflike(2, 0);
int vsscanf(const char *_SYSROOT_RESTRICT text, const char *_SYSROOT_RESTRICT format, va_list arguments) __scanflike(2, 0);

/* Files by name. */
int remove(const char *path);
int rename(const char *from, const char *to);
FILE *tmpfile(void);
char *tmpnam(char *path);
char *tempnam(const char *directory, const char *prefix);
char *ctermid(char *path);

__END_DECLS

#endif
