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

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9), ios(7.0))
@interface JSContext : NSObject
- (instancetype)init;
- (instancetype)initWithVirtualMachine:(JSVirtualMachine *)virtualMachine;
- (JSValue *)evaluateScript:(NSString *)script;
- (JSValue *)evaluateScript:(NSString *)script withSourceURL:(NSURL *)sourceURL API_AVAILABLE(macos(10.10), ios(8.0));
+ (JSContext *)currentContext;
+ (JSValue *)currentCallee API_AVAILABLE(macos(10.10), ios(8.0));
+ (JSValue *)currentThis;
+ (NSArray *)currentArguments;
@property (readonly, strong) JSValue *globalObject;
@property (strong) JSValue *exception;
@property (copy) void (^exceptionHandler)(JSContext *__strong, JSValue *);
@property (readonly, strong) JSVirtualMachine *virtualMachine;
@property (copy) NSString *name API_AVAILABLE(ios(8.0), macos(10.10));
@property (getter=isInspectable, nonatomic) BOOL inspectable __attribute__((swift_name("isInspectable"))) API_AVAILABLE(ios(16.4), macos(13.3));
@end

@interface JSContext(SubscriptSupport)
- (JSValue *)objectForKeyedSubscript:(id)key;
- (void)setObject:(id)object forKeyedSubscript:(NSObject<NSCopying> *)key;
@end

@interface JSContext(JSContextRefSupport)
+ (JSContext *)contextWithJSGlobalContextRef:(JSGlobalContextRef)jsGlobalContextRef;
@property (readonly) JSGlobalContextRef JSGlobalContextRef;
@end

#endif

#ifdef __cplusplus
}
#endif
