#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of the errors below.
extern NSString *const UNErrorDomain API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0));
enum __attribute__((enum_extensibility(open))) UNErrorCode : NSInteger;
typedef enum UNErrorCode UNErrorCode;

/// What went wrong.
enum API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0), tvos(10.0)) UNErrorCode : NSInteger {
    /// The user doesn't let the program show notifications.
    UNErrorCodeNotificationsNotAllowed = 1,
    /// The file isn't there.
    UNErrorCodeAttachmentInvalidURL = 100,
    /// The file is of a type that can't be shown.
    UNErrorCodeAttachmentUnrecognizedType,
    /// The file is too large.
    UNErrorCodeAttachmentInvalidFileSize,
    /// The file isn't among those that notifications keep.
    UNErrorCodeAttachmentNotInDataStore,
    /// The file couldn't be moved to those that notifications keep.
    UNErrorCodeAttachmentMoveIntoDataStoreFailed,
    /// The file can't be read.
    UNErrorCodeAttachmentCorrupt,
    /// The trigger would never go off.
    UNErrorCodeNotificationInvalidNoDate = 1400,
    /// There is nothing to show.
    UNErrorCodeNotificationInvalidNoContent,
    /// The object may not change the content.
    UNErrorCodeContentProvidingObjectNotAllowed = 1500,
    /// The object can't change the content as it is.
    UNErrorCodeContentProvidingInvalid,
    /// The number for the badge can't be used.
    UNErrorCodeBadgeInputInvalid = 1600
};

#ifdef __cplusplus
}
#endif
