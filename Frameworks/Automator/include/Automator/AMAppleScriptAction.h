#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Automator/AMBundleAction.h>
#import <OSAKit/OSAScript.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface AMAppleScriptAction : AMBundleAction {
@private
    OSAScript *_script;
}
@property (copy, nonatomic, nullable) OSAScript *script API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
