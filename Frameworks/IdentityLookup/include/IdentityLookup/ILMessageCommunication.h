#pragma once
#include <os/availability.h>
#import <IdentityLookup/ILCommunication.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos)
@interface ILMessageCommunication : ILCommunication
@property (readonly, copy, nonatomic, nullable) NSString *messageBody;
- (BOOL)isEqualToMessageCommunication:(nonnull ILMessageCommunication *)communication NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
