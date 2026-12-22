#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IdentityLookup/ILBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos)
@interface ILCommunication : NSObject <NSSecureCoding>
@property (readonly, copy, nonatomic, nullable) NSString *sender;
@property (readonly, copy, nonatomic) NSDate * _Nonnull dateReceived;
- (BOOL)isEqualToCommunication:(nonnull ILCommunication *)communication NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
