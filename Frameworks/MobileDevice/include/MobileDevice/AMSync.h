#ifndef MOBILEDEVICE_AMSYNC_H
#define MOBILEDEVICE_AMSYNC_H

#include <CoreFoundation/CoreFoundation.h>

CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/** Whether sync services are on; they always are here. Returns 0 on success. */
CF_EXPORT int AMSIsSyncServicesEnabled(uint8_t *enabled);

/** The data class settings of a target: an empty dictionary the caller releases. Returns 0 on success, 3 for a zero target. */
CF_EXPORT int AMSGetDataClassInfoForTarget(intptr_t target, CFDictionaryRef _Nullable *_Nonnull info);

/** The backups that can restore to a device: the Info.plist of each backup in the
    MobileSync backup folder of the home folder, in an array the caller releases.
    Returns 0 on success. */
CF_EXPORT int AMSCopySourcesForRestoreCompatibleWith(intptr_t device, CFArrayRef _Nullable *_Nonnull sources);

/** Called as a backup goes, with the target given to AMSBackupWithOptions and the percent done. */
typedef void (*AMSBackupProgressCallback)(intptr_t target, int percent, void *_Nullable context);

/** Backs a device up, by its identifier (the first attached device when it names none
    attached), over its mobilebackup2 service into the MobileSync backup folder of the
    home folder, calling progress as it goes. Starts a session on the device if it has
    none, and leaves it open. The options and reserved argument are ignored. Returns 0
    when the backup finished whole, 1 when it failed, and 3 when there is no device. */
CF_EXPORT int AMSBackupWithOptions(intptr_t target, CFStringRef _Nullable device, CFDictionaryRef _Nullable options,
                                   intptr_t reserved, AMSBackupProgressCallback _Nullable progress, void *_Nullable context);

CF_ASSUME_NONNULL_END
CF_EXTERN_C_END

#endif
