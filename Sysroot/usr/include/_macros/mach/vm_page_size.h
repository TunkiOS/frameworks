/* Function-like macros of <mach/vm_page_size.h>: rounding to page bounds. */
#ifndef _SYSROOT_MACROS_MACH_VM_PAGE_SIZE_H_
#define _SYSROOT_MACROS_MACH_VM_PAGE_SIZE_H_

/* Down, or up, to a multiple of the page whose size less one is `mask`,
 * computed in `type`. */
#define __sysroot_page_down(type, x, mask) ((type)(x) & ~(type)(mask))
#define __sysroot_page_up(type, x, mask) (((type)(x) + (type)(mask)) & ~(type)(mask))

/* The pages of this process: in the size of a pointer, and in 64 bits. */
#define trunc_page(x) __sysroot_page_down(vm_offset_t, x, vm_page_mask)
#define round_page(x) __sysroot_page_up(vm_offset_t, x, vm_page_mask)
#define mach_vm_trunc_page(x) __sysroot_page_down(mach_vm_offset_t, x, vm_page_mask)
#define mach_vm_round_page(x) __sysroot_page_up(mach_vm_offset_t, x, vm_page_mask)

/* The kernel's pages, which can be of another size. */
#define trunc_page_kernel(x) __sysroot_page_down(vm_offset_t, x, vm_kernel_page_mask)
#define round_page_kernel(x) __sysroot_page_up(vm_offset_t, x, vm_kernel_page_mask)

#endif
