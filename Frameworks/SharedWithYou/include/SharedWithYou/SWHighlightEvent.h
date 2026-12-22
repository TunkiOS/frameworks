#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0))
@protocol SWHighlightEvent <NSObject, NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) NSURL * _Nonnull highlightURL;
@end

#ifdef __cplusplus
}
#endif
