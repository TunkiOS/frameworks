#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSPerson : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithDisplayName:(nullable NSString *)displayName handles:(nonnull NSArray<NSString *> *)handles handleIdentifier:(nonnull NSString *)handleIdentifier;
@property (readonly, nullable) NSString *displayName;
@property (readonly) NSArray<NSString *> * _Nonnull handles;
@property (readonly) NSString * _Nonnull handleIdentifier;
@property (copy, nullable) NSString *contactIdentifier;
@end

#ifdef __cplusplus
}
#endif
