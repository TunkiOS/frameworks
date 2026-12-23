#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JavaScriptCore.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// Contexts that can share values. Only one thread at a time can be in it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface JSVirtualMachine : NSObject
/// Makes a virtual machine with no contexts.
- (instancetype)init;
/// Says that an owner refers to an object, so that values in it are kept.
- (void)addManagedReference:(id)object withOwner:(id)owner;
/// Says that an owner no longer refers to an object.
- (void)removeManagedReference:(id)object withOwner:(id)owner;
@end

#endif

#ifdef __cplusplus
}
#endif
