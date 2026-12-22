#pragma once
#include <os/availability.h>
#include <WebKit/WKFoundation.h>
#ifdef __OBJC__

@class WKContentWorldConfiguration;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface WKContentWorld : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic, class) WKContentWorld * _Nonnull pageWorld;
@property (readonly, nonatomic, class) WKContentWorld * _Nonnull defaultClientWorld;
+ (nonnull WKContentWorld *)worldWithConfiguration:(nonnull WKContentWorldConfiguration *)configuration __attribute__((swift_name("init(configuration:)"))) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0));
+ (nonnull WKContentWorld *)worldWithName:(nonnull NSString *)name __attribute__((swift_name("world(name:)")));
@property (readonly, copy, nonatomic, nullable) NSString *name;
@end

#else
API_UNAVAILABLE(ios) int (id);
API_UNAVAILABLE(ios) int (WKContentWorld);
API_UNAVAILABLE(ios) int (WKContentWorld);
#endif

#ifdef __cplusplus
}
#endif
