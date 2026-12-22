#pragma once
#include <os/availability.h>
#include <WebKit/WKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((swift_attr("@MainActor"))) __attribute__((swift_name("WKContentWorld.Configuration"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0))
@interface WKContentWorldConfiguration : NSObject <NSCopying, NSSecureCoding>
@property (nonatomic) BOOL allowAccessingClosedShadowRoots;
@property (getter=isAutofillScriptingEnabled, nonatomic) BOOL autofillScriptingEnabled __attribute__((swift_name("autofillScriptingEnabled")));
@property (getter=isElementUserInfoEnabled, nonatomic) BOOL elementUserInfoEnabled __attribute__((swift_name("elementUserInfoEnabled")));
@property (getter=isLegacyBuiltinOverridesEnabled, nonatomic) BOOL legacyBuiltinOverridesEnabled __attribute__((swift_name("legacyBuiltinOverridesEnabled")));
@property (getter=isNodeSnapshotCreationEnabled, nonatomic) BOOL nodeSnapshotCreationEnabled __attribute__((swift_name("nodeSnapshotCreationEnabled")));
@property (getter=isJSHandleCreationEnabled, nonatomic, setter=setJSHandleCreationEnabled:) BOOL jsHandleCreationEnabled __attribute__((swift_name("jsHandleCreationEnabled")));
@property (getter=isInspectable, nonatomic) BOOL inspectable __attribute__((swift_name("isInspectable")));
@end

#endif

#ifdef __cplusplus
}
#endif
