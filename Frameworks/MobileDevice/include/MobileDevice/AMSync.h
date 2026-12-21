#ifndef MOBILEDEVICE_AMSYNC_H
#define MOBILEDEVICE_AMSYNC_H

#include <CoreFoundation/CoreFoundation.h>

CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/** Whether sync services are on; they never are here. Returns 0 on success. */
CF_EXPORT int AMSIsSyncServicesEnabled(uint8_t *enabled);

/** The data class settings of a target: an empty dictionary the caller releases. Returns 0 on success, 3 for a zero target. */
CF_EXPORT int AMSGetDataClassInfoForTarget(intptr_t target, CFDictionaryRef _Nullable *_Nonnull info);

/** The backups that can restore to a device: an empty array the caller releases. Returns 0 on success. */
CF_EXPORT int AMSCopySourcesForRestoreCompatibleWith(intptr_t device, CFArrayRef _Nullable *_Nonnull sources);

CF_ASSUME_NONNULL_END
CF_EXTERN_C_END

#endif
