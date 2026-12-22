#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <JavaScriptCore/JSBase.h>
#import <WebKit/WebKitAvailability.h>

@interface NSObject(WebScripting)
+ (NSString *)webScriptNameForSelector:(SEL)selector API_AVAILABLE(macos(10.4));
+ (BOOL)isSelectorExcludedFromWebScript:(SEL)selector API_AVAILABLE(macos(10.4));
+ (NSString *)webScriptNameForKey:(const char *)name API_AVAILABLE(macos(10.4));
+ (BOOL)isKeyExcludedFromWebScript:(const char *)name API_AVAILABLE(macos(10.4));
- (id)invokeUndefinedMethodFromWebScript:(NSString *)name withArguments:(NSArray *)arguments API_AVAILABLE(macos(10.4));
- (id)invokeDefaultMethodWithArguments:(NSArray *)arguments API_AVAILABLE(macos(10.4));
- (void)finalizeForWebScript API_AVAILABLE(macos(10.4));
@end

@class JSValue;
@class WebScriptObjectPrivate;
@class WebFrame;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface WebScriptObject : NSObject {
@private
    WebScriptObjectPrivate *_private;
}
+ (BOOL)throwException:(NSString *)exceptionMessage;
- (JSObjectRef)JSObject API_AVAILABLE(macos(10.5));
- (id)callWebScriptMethod:(NSString *)name withArguments:(NSArray *)arguments;
- (id)evaluateWebScript:(NSString *)script;
- (void)removeWebScriptKey:(NSString *)name;
- (NSString *)stringRepresentation;
- (id)webScriptValueAtIndex:(unsigned int)index;
- (void)setWebScriptValueAtIndex:(unsigned int)index value:(id)value;
- (void)setException:(NSString *)description;
- (JSValue *)JSValue;
@end

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface WebUndefined : NSObject <NSCoding, NSCopying>
+ (WebUndefined *)undefined;
@end

#ifdef __cplusplus
}
#endif
