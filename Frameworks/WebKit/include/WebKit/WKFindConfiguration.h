#pragma once
#include <os/availability.h>
#include <WebKit/WKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.15.4), ios(13.4))
@interface WKFindConfiguration : NSObject <NSCopying>
@property (nonatomic) BOOL backwards;
@property (nonatomic) BOOL caseSensitive;
@property (nonatomic) BOOL wraps;
@end

#endif

#ifdef __cplusplus
}
#endif
