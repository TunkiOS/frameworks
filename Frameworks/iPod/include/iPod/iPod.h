/// The iPods that are connected as disks.
///
/// The framework has no public header or documentation. The names are the ones the SDK's stub exports; the types follow from how
/// programs are known to call them.
#ifndef IPOD_IPOD_H
#define IPOD_IPOD_H

#include <CoreFoundation/CoreFoundation.h>

CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

#define IPOD_EXPORT CF_EXPORT __attribute__((visibility("default")))

/// An iPod that is connected, or was. References to the same one are equal.
typedef const struct CF_BRIDGED_TYPE(id) __iPod *iPodRef;
/// The switches that are kept for an iPod.
typedef struct CF_BRIDGED_MUTABLE_TYPE(id) __iPodPreference *iPodPreferenceRef;

/// The results of the functions. Success is 0.
enum {
    /// There is no iPod.
    kiPodNoneConnectedError = -25170,
    /// An argument is missing or of another kind.
    kiPodParameterError = -25171,
    /// The iPod or what was asked of it isn't there any more.
    kiPodNotFoundError = -25179,
};

/// Called when an iPod comes or goes.
typedef void (*iPodCallback)(iPodRef _Nullable iPod, int event, CFTypeRef _Nullable information, void *_Nullable context);

/// The Core Foundation type of `iPodRef`.
IPOD_EXPORT CFTypeID iPodGetTypeID(void);
/// The Core Foundation type of `iPodPreferenceRef`.
IPOD_EXPORT CFTypeID iPodPreferenceGetTypeID(void);

/// Asks for calls on a run loop. No events are sent yet.
IPOD_EXPORT int iPodRegisterWithServer(CFRunLoopRef _Nullable runLoop, CFTypeRef _Nullable modes, iPodCallback _Nullable callback, void *_Nullable context);
/// Takes the registration back.
IPOD_EXPORT int iPodUnregisterFromServer(void);

/// The iPods that are mounted now, in an array that the caller releases.
IPOD_EXPORT int iPodCopyConnected(CFArrayRef _Nullable *_Nullable CF_RETURNS_RETAINED iPods);
/// The number that tells an iPod from others, or 0.
IPOD_EXPORT uint64_t iPodGetUniqueID(iPodRef _Nullable iPod);
/// The URL of the directory that the iPod is mounted at.
IPOD_EXPORT int iPodCopyMountpoint(iPodRef _Nullable iPod, CFURLRef _Nullable *_Nullable CF_RETURNS_RETAINED url);
/// The iPod's name, which is its volume's.
IPOD_EXPORT int iPodCopyName(iPodRef _Nullable iPod, CFStringRef _Nullable *_Nullable CF_RETURNS_RETAINED name);
/// The revision that the device reports.
IPOD_EXPORT int iPodCopyRevision(iPodRef _Nullable iPod, CFStringRef _Nullable *_Nullable CF_RETURNS_RETAINED revision);

/// Keeps other programs from using the iPod. The name is spelled like this in the system's library.
IPOD_EXPORT int iPodAquireLock(iPodRef _Nullable iPod);
/// Lets other programs use the iPod again.
IPOD_EXPORT int iPodReleaseLock(iPodRef _Nullable iPod);

/// A copy of the switches of an iPod.
IPOD_EXPORT int iPodCopyPreferences(iPodRef _Nullable iPod, iPodPreferenceRef _Nullable *_Nullable CF_RETURNS_RETAINED preferences);
/// Keeps switches for an iPod.
IPOD_EXPORT int iPodSetPreferences(iPodRef _Nullable iPod, iPodPreferenceRef _Nullable preferences);
/// Reads a switch, from 1 to 3. Others leave the value as it is.
IPOD_EXPORT void iPodPreferenceGetValue(iPodPreferenceRef _Nullable preferences, int key, uint8_t *_Nullable value);
/// Changes a switch, from 1 to 3, in this copy.
IPOD_EXPORT void iPodPreferenceSetValue(iPodPreferenceRef _Nullable preferences, int key, const uint8_t *_Nullable value);

CF_ASSUME_NONNULL_END
CF_EXTERN_C_END

#endif
