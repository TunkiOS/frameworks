/* The contents of a loaded image's segments and sections. See
 * getsectiondata(3). */
#ifndef _SYSROOT_MACH_O_GETSECT_H
#define _SYSROOT_MACH_O_GETSECT_H

#include <mach-o/loader.h>
#include <stdint.h>
#include <sys/cdefs.h>

__BEGIN_DECLS

/* Where it is in memory, with its size in *size; null if there is none. */
extern uint8_t *getsectiondata(const struct mach_header_64 *image, const char *segment, const char *section,
                               unsigned long *size);
extern uint8_t *getsegmentdata(const struct mach_header_64 *image, const char *segment, unsigned long *size);

__END_DECLS

#endif
