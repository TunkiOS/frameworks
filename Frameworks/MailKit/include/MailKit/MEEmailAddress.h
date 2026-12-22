#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEEmailAddress : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) NSString * _Nonnull rawString;
@property (readonly, copy, nonatomic, nullable) NSString *addressString;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithRawString:(nonnull NSString *)rawString;
@end

#ifdef __cplusplus
}
#endif
