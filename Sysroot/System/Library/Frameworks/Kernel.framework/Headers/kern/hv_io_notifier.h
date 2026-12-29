/* The flags of a notifier on a guest's I/O port, which Hypervisor's
 * hv_ion_flags_t names again for x86_64. */
#ifndef _SYSROOT_KERN_HV_IO_NOTIFIER_H
#define _SYSROOT_KERN_HV_IO_NOTIFIER_H

enum {
    kHV_ION_NONE = 0,
    kHV_ION_ANY_VALUE = 1 << 1,
    kHV_ION_ANY_SIZE = 1 << 2,
    kHV_ION_EXIT_FULL = 1 << 3
};

#endif
