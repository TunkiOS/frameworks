/* Alerts from a program without an interface: the options that say what is
 * in one. See "CFUserNotification" in Apple's Core Foundation
 * documentation. */
#ifndef _SYSROOT_CF_USERNOTIFICATION_H
#define _SYSROOT_CF_USERNOTIFICATION_H

#include <CoreFoundation/CFBase.h>

/* The icon. */
CF_ENUM(CFOptionFlags) {
    kCFUserNotificationStopAlertLevel = 0,
    kCFUserNotificationNoteAlertLevel = 1,
    kCFUserNotificationCautionAlertLevel = 2,
    kCFUserNotificationPlainAlertLevel = 3
};

/* An alert no button is needed to end, and round buttons for check boxes. */
CF_ENUM(CFOptionFlags) {
    kCFUserNotificationNoDefaultButtonFlag = 1UL << 5,
    kCFUserNotificationUseRadioButtonsFlag = 1UL << 6
};

/* The button that ended it. */
CF_ENUM(CFOptionFlags) {
    kCFUserNotificationDefaultResponse = 0,
    kCFUserNotificationAlternateResponse = 1,
    kCFUserNotificationOtherResponse = 2,
    kCFUserNotificationCancelResponse = 3
};

/* A box that is checked, a text field that hides what is typed (from bit 8
 * and bit 16 on, one bit each), and the chosen item of a menu (from 24). */
CF_INLINE CFOptionFlags CFUserNotificationCheckBoxChecked(CFIndex box) { return (CFOptionFlags)0x100 << box; }
CF_INLINE CFOptionFlags CFUserNotificationSecureTextField(CFIndex field) { return (CFOptionFlags)0x10000 << field; }
CF_INLINE CFOptionFlags CFUserNotificationPopUpSelection(CFIndex item) { return (CFOptionFlags)item << 24; }

#endif
