#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)) __attribute__((swift_name("PKStrokeRenderStateReference")))
@interface PKStrokeRenderState : NSObject <NSCopying, NSSecureCoding>
@property (assign, nonatomic) CGPoint grainOffset;
@end

#ifdef __cplusplus
}
#endif
