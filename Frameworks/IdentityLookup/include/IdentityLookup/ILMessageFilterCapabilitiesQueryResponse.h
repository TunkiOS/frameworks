#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IdentityLookup/ILBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macCatalyst(16.0)) API_UNAVAILABLE(tvos, macos, watchos)
@interface ILMessageFilterCapabilitiesQueryResponse : NSObject <NSSecureCoding>
@property (copy, nonatomic) NSArray<NSNumber *> * _Nonnull transactionalSubActions;
@property (copy, nonatomic) NSArray<NSNumber *> * _Nonnull promotionalSubActions;
@end

#ifdef __cplusplus
}
#endif
