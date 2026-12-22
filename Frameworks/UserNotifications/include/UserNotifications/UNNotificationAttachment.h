#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos)
@interface UNNotificationAttachment : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
@property (readonly, copy, atomic) NSURL * _Nonnull URL;
@property (readonly, copy, atomic) NSString * _Nonnull type;
+ (nullable instancetype)attachmentWithIdentifier:(nonnull NSString *)identifier URL:(nonnull NSURL *)URL options:(nullable NSDictionary *)options error:(NSError * _Nullable * _Nullable)error;
- (nonnull instancetype)init __attribute__((unavailable));
@end

extern NSString *const UNNotificationAttachmentOptionsTypeHintKey API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);
extern NSString *const UNNotificationAttachmentOptionsThumbnailHiddenKey API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);
extern NSString *const UNNotificationAttachmentOptionsThumbnailClippingRectKey API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);
extern NSString *const UNNotificationAttachmentOptionsThumbnailTimeKey API_AVAILABLE(macos(10.14), ios(10.0), watchos(3.0)) API_UNAVAILABLE(tvos);

#ifdef __cplusplus
}
#endif
