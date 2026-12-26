/* The Mach-O images loaded in this program. See dyld(3). An index is good
 * only until another thread loads or unloads something. */
#ifndef _SYSROOT_MACH_O_DYLD_H
#define _SYSROOT_MACH_O_DYLD_H

#include <mach-o/loader.h>
#include <stdint.h>
#include <sys/cdefs.h>

__BEGIN_DECLS

extern uint32_t _dyld_image_count(void);

/* An image's header, how far it was moved from the address it was linked
 * at, and its path. Null or 0 if there is no such image. */
extern const struct mach_header *_dyld_get_image_header(uint32_t index);
extern intptr_t _dyld_get_image_vmaddr_slide(uint32_t index);
extern const char *_dyld_get_image_name(uint32_t index);

/* Calls a function for each image there is and each one loaded later, or
 * for each one unloaded. */
extern void _dyld_register_func_for_add_image(void (*added)(const struct mach_header *header, intptr_t slide));
extern void _dyld_register_func_for_remove_image(void (*removed)(const struct mach_header *header, intptr_t slide));

/* The versions of a library: the one loaded, and the one linked with. -1 if
 * there is none. */
extern int32_t NSVersionOfRunTimeLibrary(const char *library);
extern int32_t NSVersionOfLinkTimeLibrary(const char *library);

/* Copies the program's path. If it does not fit, returns -1 and sets *size
 * to what is needed. */
extern int _NSGetExecutablePath(char *path, uint32_t *size);

__END_DECLS

#endif
