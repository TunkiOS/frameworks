#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JSBase.h>
#include <JavaScriptCore/WebKitAvailability.h>
#ifdef __OBJC__

@class JSValue;
@class JSContext;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// A value that is kept as long as an owner can be reached, without a cycle that never goes away.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface JSManagedValue : NSObject
/// Makes one that keeps the value weakly.
+ (JSManagedValue *)managedValueWithValue:(JSValue *)value;
/// Makes one that keeps the value as long as the owner is there.
+ (JSManagedValue *)managedValueWithValue:(JSValue *)value andOwner:(id)owner API_AVAILABLE(macos(10.10), ios(8.0));
/// Makes one that keeps the value weakly.
- (instancetype)initWithValue:(JSValue *)value;
/// The value, or nil if it has gone away.
@property (readonly, strong) JSValue *value;
@end

#endif

#ifdef __cplusplus
}
#endif
