#pragma once
#import <PushKit/PKDefines.h>

NS_ASSUME_NONNULL_BEGIN
/// A delivered push notification's data.
API_AVAILABLE(macos(10.15), macCatalyst(13.0), ios(8.0), watchos(6.0), tvos(13.0), visionos(1.0))
@interface PKPushPayload : NSObject
/// Notification type.
@property(readonly, copy) PKPushType type;
/// The key-value contents of the push.
@property(readonly, copy) NSDictionary *dictionaryPayload;
@end
NS_ASSUME_NONNULL_END
