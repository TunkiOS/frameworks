#pragma once
#include <os/availability.h>
#import <SafariServices/SFFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15))
@interface SFUniversalLink : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithWebpageURL:(nonnull NSURL *)url;
@property (readonly) NSURL * _Nonnull webpageURL;
@property (readonly) NSURL * _Nonnull applicationURL;
@property (getter=isEnabled) BOOL enabled;
@end

#ifdef __cplusplus
}
#endif
