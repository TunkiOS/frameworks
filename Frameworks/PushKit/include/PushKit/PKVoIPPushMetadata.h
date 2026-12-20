#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
/// Information associated with an incoming VoIP push notification.
API_AVAILABLE(macos(26.4), macCatalyst(26.4), ios(26.4), watchos(26.4))
@interface PKVoIPPushMetadata : NSObject
/// Whether the recipient is required to report an incoming call.
@property(readonly) BOOL mustReport;
@end
NS_ASSUME_NONNULL_END
