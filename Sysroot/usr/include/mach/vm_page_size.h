/* The size of a page of memory, which differs between machines and is read
 * when the program starts. See getpagesize(3). */
#ifndef _SYSROOT_MACH_VM_PAGE_SIZE_H
#define _SYSROOT_MACH_VM_PAGE_SIZE_H

#include <mach/vm_types.h>

__BEGIN_DECLS

/* The program's page: its size, the size less one, and its logarithm. */
extern vm_size_t vm_page_size;
extern vm_size_t vm_page_mask;
extern int vm_page_shift;

/* The kernel's page. */
extern vm_size_t vm_kernel_page_size;

__END_DECLS

#endif
