#pragma once
#include <os/availability.h>
#import <IdentityLookup/ILClassificationRequest.h>

@class ILMessageCommunication;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(13.0)) API_UNAVAILABLE(tvos, macos, watchos)
@interface ILMessageClassificationRequest : ILClassificationRequest <NSSecureCoding>
@property (readonly, copy, nonatomic) NSArray<ILMessageCommunication *> * _Nonnull messageCommunications;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
