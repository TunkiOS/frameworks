#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKBackForwardListItem : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy) NSURL * _Nonnull URL;
@property (readonly, copy, nullable) NSString *title;
@property (readonly, copy) NSURL * _Nonnull initialURL;
@end

#ifdef __cplusplus
}
#endif
