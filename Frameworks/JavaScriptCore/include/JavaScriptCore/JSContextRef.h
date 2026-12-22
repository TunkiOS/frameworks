#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JSObjectRef.h>
#include <JavaScriptCore/JSValueRef.h>
#include <JavaScriptCore/WebKitAvailability.h>
#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) JSContextGroupRef JSContextGroupCreate(void) API_AVAILABLE(macos(10.6), ios(7.0));
__attribute__((visibility("default"))) JSContextGroupRef JSContextGroupRetain(JSContextGroupRef group) API_AVAILABLE(macos(10.6), ios(7.0));
__attribute__((visibility("default"))) void JSContextGroupRelease(JSContextGroupRef group) API_AVAILABLE(macos(10.6), ios(7.0));
__attribute__((visibility("default"))) JSGlobalContextRef JSGlobalContextCreate(JSClassRef globalObjectClass) API_AVAILABLE(macos(10.5), ios(7.0));
__attribute__((visibility("default"))) JSGlobalContextRef JSGlobalContextCreateInGroup(JSContextGroupRef group, JSClassRef globalObjectClass) API_AVAILABLE(macos(10.6), ios(7.0));
__attribute__((visibility("default"))) JSGlobalContextRef JSGlobalContextRetain(JSGlobalContextRef ctx);
__attribute__((visibility("default"))) void JSGlobalContextRelease(JSGlobalContextRef ctx);
__attribute__((visibility("default"))) JSObjectRef JSContextGetGlobalObject(JSContextRef ctx);
__attribute__((visibility("default"))) JSContextGroupRef JSContextGetGroup(JSContextRef ctx) API_AVAILABLE(macos(10.6), ios(7.0));
__attribute__((visibility("default"))) JSGlobalContextRef JSContextGetGlobalContext(JSContextRef ctx) API_AVAILABLE(macos(10.7), ios(7.0));
__attribute__((visibility("default"))) JSStringRef JSGlobalContextCopyName(JSGlobalContextRef ctx) API_AVAILABLE(macos(10.10), ios(8.0));
__attribute__((visibility("default"))) void JSGlobalContextSetName(JSGlobalContextRef ctx, JSStringRef name) API_AVAILABLE(macos(10.10), ios(8.0));
__attribute__((visibility("default"))) bool JSGlobalContextIsInspectable(JSGlobalContextRef ctx) API_AVAILABLE(macos(13.3), ios(16.4));
__attribute__((visibility("default"))) void JSGlobalContextSetInspectable(JSGlobalContextRef ctx, bool inspectable) API_AVAILABLE(macos(13.3), ios(16.4));

#ifdef __cplusplus
}
#endif
