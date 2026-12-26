/* Classes of single-byte characters: C11 7.4, ctype(3). The variants that
 * take a locale are in <xlocale.h>. */
#ifndef _SYSROOT_CTYPE_H
#define _SYSROOT_CTYPE_H

#include <sys/cdefs.h>

/* The classes as bits, for libc++'s std::ctype_base. A character's bits are
 * in the C library's tables. */
#define _CTYPE_A 0x00000100L /* letter */
#define _CTYPE_C 0x00000200L /* control */
#define _CTYPE_D 0x00000400L /* decimal digit */
#define _CTYPE_G 0x00000800L /* visible */
#define _CTYPE_L 0x00001000L /* lower case */
#define _CTYPE_P 0x00002000L /* punctuation */
#define _CTYPE_S 0x00004000L /* white space */
#define _CTYPE_U 0x00008000L /* upper case */
#define _CTYPE_X 0x00010000L /* hexadecimal digit */
#define _CTYPE_B 0x00020000L /* blank: space or tab */
#define _CTYPE_R 0x00040000L /* printable */
#define _CTYPE_I 0x00080000L /* ideogram */
#define _CTYPE_T 0x00100000L /* special */
#define _CTYPE_Q 0x00200000L /* phonogram */

/* How many characters those tables hold directly. */
#define _CACHED_RUNES (1 << 8)

__BEGIN_DECLS

int isalnum(int character);
int isalpha(int character);
int isblank(int character);
int iscntrl(int character);
int isdigit(int character);
int isgraph(int character);
int islower(int character);
int isprint(int character);
int ispunct(int character);
int isspace(int character);
int isupper(int character);
int isxdigit(int character);
int tolower(int character);
int toupper(int character);

/* 7-bit characters: isascii(3), toascii(3). */
int isascii(int character);
int toascii(int character);

__END_DECLS

#endif
