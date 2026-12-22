#pragma once
#include <os/availability.h>
#import <IdentityLookup/ILClassificationRequest.h>

@class ILCallCommunication;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos)
@interface ILCallClassificationRequest : ILClassificationRequest <NSSecureCoding>
@property (readonly, copy, nonatomic) NSArray<ILCallCommunication *> * _Nonnull callCommunications;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
