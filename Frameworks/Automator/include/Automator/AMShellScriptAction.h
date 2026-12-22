#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Automator/AMBundleAction.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface AMShellScriptAction : AMBundleAction
@property (readonly, atomic) BOOL remapLineEndings API_UNAVAILABLE(ios);
@property (readonly, copy, atomic) NSString * _Nonnull inputFieldSeparator API_UNAVAILABLE(ios);
@property (readonly, copy, atomic) NSString * _Nonnull outputFieldSeparator API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
