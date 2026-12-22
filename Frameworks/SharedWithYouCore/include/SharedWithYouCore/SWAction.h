#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWAction : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic) NSUUID * _Nonnull uuid;
@property (readonly, getter=isComplete, nonatomic) BOOL complete;
- (void)fulfill;
- (void)fail;
@end

#ifdef __cplusplus
}
#endif
