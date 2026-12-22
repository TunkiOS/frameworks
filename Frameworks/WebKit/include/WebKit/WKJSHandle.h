#pragma once
#include <os/availability.h>
#include <WebKit/WKFoundation.h>
#ifdef __OBJC__

@class WKContentWorld;
@class WKFrameInfo;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0))
@interface WKJSHandle : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy, nonatomic) WKFrameInfo * _Nonnull sourceFrame;
@property (readonly, nonatomic, weak) WKContentWorld * _Nullable contentWorld;
- (void)getWindowProxyFrameWithCompletionHandler:(nonnull void (^)(WKFrameInfo * _Nullable))completionHandler __attribute__((swift_async_name("getter:windowProxyFrame()")));
@end

#else
API_UNAVAILABLE(ios) int (id);
#endif

#ifdef __cplusplus
}
#endif
