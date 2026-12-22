#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An image, sound or movie that is shown with a notification.
API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationAttachment : NSObject <NSCopying, NSSecureCoding>
/// What tells it from others.
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
/// Where the file is.
@property (readonly, copy, atomic) NSURL * _Nonnull URL;
/// The type of the file.
@property (readonly, copy, atomic) NSString * _Nonnull type;
/// Makes an attachment of a file. An empty identifier becomes a new one.
+ (nullable instancetype)attachmentWithIdentifier:(nonnull NSString *)identifier URL:(nonnull NSURL *)URL options:(nullable NSDictionary *)options error:(NSError * _Nullable * _Nullable)error;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

/// The type of the file, if it isn't what the name says.
extern NSString *const UNNotificationAttachmentOptionsTypeHintKey API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);
/// Whether the notification has no small image of the file.
extern NSString *const UNNotificationAttachmentOptionsThumbnailHiddenKey API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);
/// The part of the image to show, from 0 to 1, as a dictionary of a rectangle.
extern NSString *const UNNotificationAttachmentOptionsThumbnailClippingRectKey API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);
/// Which frame to show, as seconds or the number of a frame.
extern NSString *const UNNotificationAttachmentOptionsThumbnailTimeKey API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);

#ifdef __cplusplus
}
#endif
