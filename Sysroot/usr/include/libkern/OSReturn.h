/* The results of the kernel libraries' functions, among them those that load
 * kernel extensions. They are Mach error codes of a system of their own,
 * 0x37. */
#ifndef _SYSROOT_LIBKERN_OSRETURN_H
#define _SYSROOT_LIBKERN_OSRETURN_H

#include <mach/error.h>

typedef kern_return_t OSReturn;

/* The system's part of the code, and its subsystems'. */
#define sys_libkern err_system(0x37)
#define sub_libkern_common err_sub(0)
#define sub_libkern_metaclass err_sub(1)
#define sub_libkern_reserved err_sub(-1)
#define libkern_common_err(code) (sys_libkern | sub_libkern_common | (code))
#define libkern_metaclass_err(code) (sys_libkern | sub_libkern_metaclass | (code))

#define kOSReturnSuccess KERN_SUCCESS
#define kOSReturnError libkern_common_err(1)

/* What went wrong with the classes of an extension. */
#define kOSMetaClassInternal libkern_metaclass_err(1)
#define kOSMetaClassHasInstances libkern_metaclass_err(2)
#define kOSMetaClassNoInit libkern_metaclass_err(3)
#define kOSMetaClassNoTempData libkern_metaclass_err(4)
#define kOSMetaClassNoDicts libkern_metaclass_err(5)
#define kOSMetaClassNoKModSet libkern_metaclass_err(6)
#define kOSMetaClassNoInsKModSet libkern_metaclass_err(7)
#define kOSMetaClassNoSuper libkern_metaclass_err(8)
#define kOSMetaClassInstNoSuper libkern_metaclass_err(9)
#define kOSMetaClassDuplicateClass libkern_metaclass_err(10)
#define kOSMetaClassNoKext libkern_metaclass_err(11)

#endif
