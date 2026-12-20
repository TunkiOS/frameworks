#pragma once
#import <PushKit/PKDefines.h>

NS_ASSUME_NONNULL_BEGIN
/// Credentials assigned to one push notification type.
API_AVAILABLE(macos(10.15), macCatalyst(13.0), ios(8.0), watchos(6.0), tvos(13.0), visionos(1.0))
@interface PKPushCredentials : NSObject
/// The push type that owns this token.
@property(readonly, copy) PKPushType type;
/// The token bytes.
@property(readonly, copy) NSData *token;
@end
NS_ASSUME_NONNULL_END
