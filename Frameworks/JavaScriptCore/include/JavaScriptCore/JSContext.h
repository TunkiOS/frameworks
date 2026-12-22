#pragma once
#include <os/availability.h>
#include <JavaScriptCore/JavaScript.h>
#include <JavaScriptCore/WebKitAvailability.h>
#ifdef __OBJC__

@class JSScript;
@class JSVirtualMachine;
@class JSValue;
@class JSContext;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// A place where scripts run, with its own global object.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9), ios(7.0))
@interface JSContext : NSObject
/// Makes a context in a new virtual machine.
- (instancetype)init;
/// Makes a context in a virtual machine.
- (instancetype)initWithVirtualMachine:(JSVirtualMachine *)virtualMachine;
/// Runs a script and returns the value of its last statement.
- (JSValue *)evaluateScript:(NSString *)script;
/// Runs a script. The URL is for messages and debuggers.
- (JSValue *)evaluateScript:(NSString *)script withSourceURL:(NSURL *)sourceURL API_AVAILABLE(macos(10.10), ios(8.0));
/// The context of the script that called the block or method that runs now, or nil.
+ (JSContext *)currentContext;
/// The function that the script called, or nil.
+ (JSValue *)currentCallee API_AVAILABLE(macos(10.10), ios(8.0));
/// The value of `this` in the call from the script, or nil.
+ (JSValue *)currentThis;
/// The arguments of the call from the script, or nil.
+ (NSArray *)currentArguments;
/// The object whose properties are the global variables.
@property (readonly, strong) JSValue *globalObject;
/// What was thrown and not caught. Setting it in a block throws it in the script.
@property (strong) JSValue *exception;
/// What to do with something that was thrown. At first it is kept in `exception`.
@property (copy) void (^exceptionHandler)(JSContext *__strong, JSValue *);
/// The virtual machine that the context is in.
@property (readonly, strong) JSVirtualMachine *virtualMachine;
/// A name for people who debug.
@property (copy) NSString *name API_AVAILABLE(ios(8.0), macos(10.10));
/// Whether a debugger may look into the context. It may not at first.
@property (getter=isInspectable, nonatomic) BOOL inspectable __attribute__((swift_name("isInspectable"))) API_AVAILABLE(ios(16.4), macos(13.3));
@end

/// Global variables as subscripts.
@interface JSContext(SubscriptSupport)
/// The value of a global variable.
- (JSValue *)objectForKeyedSubscript:(id)key;
/// Sets a global variable.
- (void)setObject:(id)object forKeyedSubscript:(NSObject<NSCopying> *)key;
@end

/// The way to and from the C functions.
@interface JSContext(JSContextRefSupport)
/// The object for a context of the C functions.
+ (JSContext *)contextWithJSGlobalContextRef:(JSGlobalContextRef)jsGlobalContextRef;
/// The context for the C functions.
@property (readonly) JSGlobalContextRef JSGlobalContextRef;
@end

#endif

#ifdef __cplusplus
}
#endif
