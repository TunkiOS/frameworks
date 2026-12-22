#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The answer to a request. The subclasses are the kinds.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INIntentResponse : NSObject <NSCopying, NSSecureCoding>
/// What the app opens with.
@property (readwrite, copy, nonatomic, nullable) NSUserActivity *userActivity;
@end

#ifdef __cplusplus
}
#endif
