#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) __attribute__((visibility("default")))
@interface SWHighlight : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) id<NSSecureCoding,NSCopying> _Nonnull identifier;
@property (readonly, copy, nonatomic) NSURL * _Nonnull URL;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
