#import "Internal.h"

@implementation WebUndefined

+ (WebUndefined *)undefined {
    static WebUndefined *undefined;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ undefined = [super allocWithZone:NULL]; });
    return undefined;
}
/// There is only one.
+ (instancetype)allocWithZone:(NSZone *)zone { return [self undefined]; }
- (id)copyWithZone:(NSZone *)zone { return self; }
- (void)encodeWithCoder:(NSCoder *)coder {}
- (instancetype)initWithCoder:(NSCoder *)coder { return self; }
- (NSString *)description { return @"undefined"; }

@end

/// Holds what programs give the page. Without an engine there is nothing else in it, and nobody runs its scripts.
@implementation WebScriptObject {
    NSMutableDictionary<NSString *, id> *_values;
}

- (instancetype)initForWindow {
    if ((self = [super init])) _values = [NSMutableDictionary new];
    return self;
}
- (void)removeAllValues { [_values removeAllObjects]; }

/// QUIRK: it is YES even if no script runs. Observed on macOS 27.0; `testScripting` pins it.
+ (BOOL)throwException:(NSString *)message { return YES; }
- (void)setException:(NSString *)description {}

- (void)setValue:(id)value forKey:(NSString *)key { _values[key] = value; }
- (id)valueForKey:(NSString *)key { return _values[key] ?: WebUndefined.undefined; }
- (void)removeWebScriptKey:(NSString *)name { [_values removeObjectForKey:name]; }
- (id)webScriptValueAtIndex:(unsigned int)index { return [self valueForKey:@(index).stringValue]; }
- (void)setWebScriptValueAtIndex:(unsigned int)index value:(id)value { [self setValue:value forKey:@(index).stringValue]; }

- (id)callWebScriptMethod:(NSString *)name withArguments:(NSArray *)arguments { return WebUndefined.undefined; }
- (id)evaluateWebScript:(NSString *)script { return WebUndefined.undefined; }
- (NSString *)stringRepresentation { return @"[object Window]"; }
- (JSObjectRef)JSObject { return NULL; }
- (JSValue *)JSValue { return nil; }

@end
