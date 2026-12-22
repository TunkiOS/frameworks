#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface WKSecurityOrigin : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSString * _Nonnull protocol;
@property (readonly, copy, nonatomic) NSString * _Nonnull host;
@property (readonly, nonatomic) NSInteger port;
@end

#ifdef __cplusplus
}
#endif
