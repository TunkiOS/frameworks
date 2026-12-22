#pragma once
#include <os/availability.h>
#import <MPSFunctions/MPSFunctionTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0))
@interface MPSFunction : NSObject <NSCopying, NSSecureCoding>
+ (BOOL)supportsSecureCoding;
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder;
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
@property (readonly, retain, nonatomic) NSString * _Nonnull name;
@property (readonly, retain, nonatomic) id<MTLDevice> _Nonnull device;
@property (readonly, retain, nonatomic, nullable) id<MTLFunction> function;
@property (readonly, retain, nonatomic, nullable) NSError *error;
- (NSString * _Nonnull)functionPrototype;
@end

#ifdef __cplusplus
}
#endif
