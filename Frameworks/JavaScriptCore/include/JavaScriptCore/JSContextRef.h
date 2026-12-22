#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JSObjectRef.h>
#include <JavaScriptCore/JSValueRef.h>
#include <JavaScriptCore/WebKitAvailability.h>
#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Makes a group with no contexts.
__attribute__((visibility("default"))) JSContextGroupRef JSContextGroupCreate(void) API_AVAILABLE(macos(10.6), ios(7.0));
/// Keeps a group.
__attribute__((visibility("default"))) JSContextGroupRef JSContextGroupRetain(JSContextGroupRef group) API_AVAILABLE(macos(10.6), ios(7.0));
/// Lets go of a group.
__attribute__((visibility("default"))) void JSContextGroupRelease(JSContextGroupRef group) API_AVAILABLE(macos(10.6), ios(7.0));
/// Makes a context in a group of its own. The class of the global object may be NULL.
__attribute__((visibility("default"))) JSGlobalContextRef JSGlobalContextCreate(JSClassRef globalObjectClass) API_AVAILABLE(macos(10.5), ios(7.0));
/// Makes a context in a group, or in a new one if that is NULL.
__attribute__((visibility("default"))) JSGlobalContextRef JSGlobalContextCreateInGroup(JSContextGroupRef group, JSClassRef globalObjectClass) API_AVAILABLE(macos(10.6), ios(7.0));
/// Keeps a context.
__attribute__((visibility("default"))) JSGlobalContextRef JSGlobalContextRetain(JSGlobalContextRef ctx);
/// Lets go of a context.
__attribute__((visibility("default"))) void JSGlobalContextRelease(JSGlobalContextRef ctx);
/// The object whose properties are the global variables.
__attribute__((visibility("default"))) JSObjectRef JSContextGetGlobalObject(JSContextRef ctx);
/// The group that a context is in.
__attribute__((visibility("default"))) JSContextGroupRef JSContextGetGroup(JSContextRef ctx) API_AVAILABLE(macos(10.6), ios(7.0));
/// The global context that a context belongs to.
__attribute__((visibility("default"))) JSGlobalContextRef JSContextGetGlobalContext(JSContextRef ctx) API_AVAILABLE(macos(10.7), ios(7.0));
/// A context's name, which the caller releases, or NULL.
__attribute__((visibility("default"))) JSStringRef JSGlobalContextCopyName(JSGlobalContextRef ctx) API_AVAILABLE(macos(10.10), ios(8.0));
/// Gives a context a name, for people who debug.
__attribute__((visibility("default"))) void JSGlobalContextSetName(JSGlobalContextRef ctx, JSStringRef name) API_AVAILABLE(macos(10.10), ios(8.0));
/// Whether a debugger may look into a context.
__attribute__((visibility("default"))) bool JSGlobalContextIsInspectable(JSGlobalContextRef ctx) API_AVAILABLE(macos(13.3), ios(16.4));
/// Says whether a debugger may look into a context.
__attribute__((visibility("default"))) void JSGlobalContextSetInspectable(JSGlobalContextRef ctx, bool inspectable) API_AVAILABLE(macos(13.3), ios(16.4));

#ifdef __cplusplus
}
#endif
