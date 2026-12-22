#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol MEContentBlocker <NSObject>
- (nonnull NSData *)contentRulesJSON;
@end

#ifdef __cplusplus
}
#endif
