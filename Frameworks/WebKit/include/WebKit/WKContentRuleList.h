#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface WKContentRuleList : NSObject
@property (readonly, copy, nonatomic) NSString *identifier;
@end

#ifdef __cplusplus
}
#endif
