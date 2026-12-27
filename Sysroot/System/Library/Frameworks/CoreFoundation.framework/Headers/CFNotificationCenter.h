/* Notifications: sending a name, with an object or a dictionary, to whoever
 * observes it, in this program or in others. See "CFNotificationCenter" in
 * Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_NOTIFICATIONCENTER_H
#define _SYSROOT_CF_NOTIFICATIONCENTER_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFDictionary.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

typedef CFStringRef CFNotificationName CF_EXTENSIBLE_STRING_ENUM;

struct CF_BRIDGED_MUTABLE_TYPE(id) __CFNotificationCenter;
typedef struct __CFNotificationCenter *CFNotificationCenterRef;

/* This program's, the login session's, and notify(3)'s. */
CF_EXPORT CFTypeID CFNotificationCenterGetTypeID(void);
CF_EXPORT CFNotificationCenterRef CFNotificationCenterGetLocalCenter(void);
CF_EXPORT CFNotificationCenterRef CFNotificationCenterGetDistributedCenter(void);
CF_EXPORT CFNotificationCenterRef CFNotificationCenterGetDarwinNotifyCenter(void);

/* Observing. The behaviour says what becomes of notifications from other
 * programs while this one is suspended. */
typedef void (*CFNotificationCallback)(CFNotificationCenterRef center, void *observer, CFNotificationName name,
                                       const void *object, CFDictionaryRef information);
typedef CF_ENUM(CFIndex, CFNotificationSuspensionBehavior) {
    CFNotificationSuspensionBehaviorDrop = 1,
    CFNotificationSuspensionBehaviorCoalesce = 2,
    CFNotificationSuspensionBehaviorHold = 3,
    CFNotificationSuspensionBehaviorDeliverImmediately = 4
};
CF_EXPORT void CFNotificationCenterAddObserver(CFNotificationCenterRef center, const void *observer,
                                               CFNotificationCallback callback, CFStringRef name,
                                               const void *object, CFNotificationSuspensionBehavior behavior);
CF_EXPORT void CFNotificationCenterRemoveObserver(CFNotificationCenterRef center, const void *observer,
                                                  CFNotificationName name, const void *object);
CF_EXPORT void CFNotificationCenterRemoveEveryObserver(CFNotificationCenterRef center, const void *observer);

/* Posting. */
CF_ENUM(CFOptionFlags) {
    kCFNotificationDeliverImmediately = 1UL,
    kCFNotificationPostToAllSessions = 2UL
};
CF_EXPORT void CFNotificationCenterPostNotification(CFNotificationCenterRef center, CFNotificationName name,
                                                    const void *object, CFDictionaryRef information,
                                                    Boolean immediately);
CF_EXPORT void CFNotificationCenterPostNotificationWithOptions(CFNotificationCenterRef center,
                                                               CFNotificationName name, const void *object,
                                                               CFDictionaryRef information, CFOptionFlags options);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
