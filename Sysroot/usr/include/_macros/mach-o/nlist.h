/* Fields of a symbol table entry's n_desc, for <mach-o/nlist.h>. */
#ifndef _SYSROOT_MACROS_MACH_O_NLIST_H_
#define _SYSROOT_MACROS_MACH_O_NLIST_H_

/* A common symbol's alignment, as a power of two, is in bits 8 to 11. */
#define GET_COMM_ALIGN(n_desc) (((n_desc) >> 8) & 0xf)
#define SET_COMM_ALIGN(n_desc, align) (n_desc) = (((n_desc) & ~0xf00) | (((align) & 0xf) << 8))

/* The library an undefined symbol is bound to, by its load command's
   position, is in the high byte (the two-level namespace). */
#define GET_LIBRARY_ORDINAL(n_desc) (((n_desc) >> 8) & 0xff)
#define SET_LIBRARY_ORDINAL(n_desc, ordinal) (n_desc) = (((n_desc) & 0xff) | (((ordinal) & 0xff) << 8))

#endif
