#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Accessibility/AXFoundation.h>
#import <Accessibility/AXTechnology.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an assistive technology asks of the program.
API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_name("AccessibilityRequest"))) __attribute__((visibility("default")))
@interface AXRequest : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
/// Always nil: no assistive technology asks for anything.
@property (readonly, nonatomic, class, nullable) AXRequest *currentRequest __attribute__((swift_name("current")));
/// Who asks.
@property (readonly, nonatomic) AXTechnology _Nonnull technology;
@end

#ifdef __cplusplus
}
#endif
