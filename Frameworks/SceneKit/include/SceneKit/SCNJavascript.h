#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class JSContext;

#ifdef __cplusplus
extern "C" {
#endif

/// Gives a JavaScript context SceneKit's classes, functions and constants.
__attribute__((visibility("default"))) extern void SCNExportJavaScriptModule(JSContext * _Nonnull context) API_AVAILABLE(macos(10.10));

#ifdef __cplusplus
}
#endif
