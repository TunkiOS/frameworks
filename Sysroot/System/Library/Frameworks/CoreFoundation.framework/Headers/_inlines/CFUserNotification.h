/* The inline functions of <CoreFoundation/CFUserNotification.h>: flags that
   take the number of a check box, text field or pop-up item. */
#ifndef _SYSROOT_INLINES_COREFOUNDATION_CFUSERNOTIFICATION_H_
#define _SYSROOT_INLINES_COREFOUNDATION_CFUSERNOTIFICATION_H_

#define __sysroot_cf_notification API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos)

/* Check box i is checked. */
CF_INLINE CFOptionFlags CFUserNotificationCheckBoxChecked(CFIndex i) __sysroot_cf_notification;
CF_INLINE CFOptionFlags CFUserNotificationCheckBoxChecked(CFIndex i) { return (CFOptionFlags)1 << (8 + i); }

/* Text field i shows no characters. */
CF_INLINE CFOptionFlags CFUserNotificationSecureTextField(CFIndex i) __sysroot_cf_notification;
CF_INLINE CFOptionFlags CFUserNotificationSecureTextField(CFIndex i) { return (CFOptionFlags)1 << (16 + i); }

/* Item n of the pop-up is selected. */
CF_INLINE CFOptionFlags CFUserNotificationPopUpSelection(CFIndex n) __sysroot_cf_notification;
CF_INLINE CFOptionFlags CFUserNotificationPopUpSelection(CFIndex n) { return (CFOptionFlags)n << 24; }

#undef __sysroot_cf_notification

#endif
