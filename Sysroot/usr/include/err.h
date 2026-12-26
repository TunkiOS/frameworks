/* Messages on standard error, prefixed with the program's name: err(3).
 * err... exits and warn... returns; ...c takes an error number instead of
 * errno, and ...x mentions none. */
#ifndef _SYSROOT_ERR_H
#define _SYSROOT_ERR_H

#include <_darwin/types.h>

__BEGIN_DECLS

void err(int status, const char *format, ...) __dead2 __printflike(2, 3);
void errc(int status, int error, const char *format, ...) __dead2 __printflike(3, 4);
void errx(int status, const char *format, ...) __dead2 __printflike(2, 3);
void warn(const char *format, ...) __printflike(1, 2);
void warnc(int error, const char *format, ...) __printflike(2, 3);
void warnx(const char *format, ...) __printflike(1, 2);

void verr(int status, const char *format, __darwin_va_list arguments) __dead2 __printflike(2, 0);
void verrc(int status, int error, const char *format, __darwin_va_list arguments) __dead2 __printflike(3, 0);
void verrx(int status, const char *format, __darwin_va_list arguments) __dead2 __printflike(2, 0);
void vwarn(const char *format, __darwin_va_list arguments) __printflike(1, 0);
void vwarnc(int error, const char *format, __darwin_va_list arguments) __printflike(2, 0);
void vwarnx(const char *format, __darwin_va_list arguments) __printflike(1, 0);

/* Where the messages go (a FILE *), and what runs before an exit. */
void err_set_file(void *stream);
void err_set_exit(void (*_Nullable handler)(int));

__END_DECLS

#endif
