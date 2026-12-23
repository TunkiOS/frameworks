#import "Internal.h"

JSValueRef JSCMakeString(JSContextRef context, NSString *string) {
    JSStringRef text = JSStringCreateWithCFString((__bridge CFStringRef)string);
    JSValueRef value = JSValueMakeString(context, text);
    JSStringRelease(text);
    return value;
}

NSString *JSCStringFromValue(JSContextRef context, JSValueRef value, JSValueRef *exception) {
    JSStringRef text = JSValueToStringCopy(context, value, exception);
    if (!text) return nil;
    NSString *string = CFBridgingRelease(JSStringCopyCFString(NULL, text));
    JSStringRelease(text);
    return string;
}

JSValueRef JSCGetProperty(JSContextRef context, JSValueRef object, NSString *name) {
    JSObjectRef target = JSValueToObject(context, object, NULL);
    JSStringRef key = JSStringCreateWithCFString((__bridge CFStringRef)name);
    JSValueRef value = target ? JSObjectGetProperty(context, target, key, NULL) : NULL;
    JSStringRelease(key);
    return value ?: JSValueMakeUndefined(context);
}

JSValueRef JSCMakeTypeError(JSContextRef context, NSString *message) {
    JSObjectRef constructor = JSValueToObject(context, JSCGetProperty(context, JSContextGetGlobalObject(context), @"TypeError"), NULL);
    JSValueRef text = JSCMakeString(context, message);
    JSObjectRef error = constructor ? JSObjectCallAsConstructor(context, constructor, 1, &text, NULL) : NULL;
    return error ?: JSObjectMakeError(context, 1, &text, NULL);
}

// MARK: From Objective-C

/// Converts an object. `made` has the arrays and dictionaries that were met, so that one in itself stays so.
static JSValueRef ValueFromObject(JSContext *context, id object, NSMapTable *made) {
    JSContextRef ref = context.JSGlobalContextRef;
    if (!object) return JSValueMakeUndefined(ref);
    if ([object isKindOfClass:JSValue.class]) {
        JSValue *value = object;
        if (value.context.virtualMachine == context.virtualMachine) return value.JSValueRef;
        // Values don't go from one machine to another, but what they stand for does.
        return ValueFromObject(context, value.toObject, made);
    }
    if (object == (id)kCFBooleanTrue || object == (id)kCFBooleanFalse) return JSValueMakeBoolean(ref, object == (id)kCFBooleanTrue);
    if ([object isKindOfClass:NSString.class]) return JSCMakeString(ref, object);
    if ([object isKindOfClass:NSNumber.class]) return JSValueMakeNumber(ref, [object doubleValue]);
    if ([object isKindOfClass:NSNull.class]) return JSValueMakeNull(ref);
    if ([object isKindOfClass:NSDate.class]) {
        JSValueRef time = JSValueMakeNumber(ref, [object timeIntervalSince1970] * 1000);
        return JSObjectMakeDate(ref, 1, &time, NULL);
    }
    BOOL isArray = [object isKindOfClass:NSArray.class];
    if (isArray || [object isKindOfClass:NSDictionary.class]) {
        JSObjectRef result = (JSObjectRef)NSMapGet(made, (__bridge void *)object);
        if (result) return result;
        result = isArray ? JSObjectMakeArray(ref, 0, NULL, NULL) : JSObjectMake(ref, NULL, NULL);
        // The outermost is kept, and has the others.
        BOOL isOutermost = !NSCountMapTable(made);
        if (isOutermost) JSValueProtect(ref, result);
        NSMapInsert(made, (__bridge void *)object, result);
        if (isArray) {
            unsigned index = 0;
            for (id element in object) JSObjectSetPropertyAtIndex(ref, result, index++, ValueFromObject(context, element, made), NULL);
        } else {
            for (id key in object) {
                // A key that isn't a string has no name in JavaScript.
                if (![key isKindOfClass:NSString.class]) continue;
                JSStringRef name = JSStringCreateWithCFString((__bridge CFStringRef)key);
                JSObjectSetProperty(ref, result, name, ValueFromObject(context, [object objectForKey:key], made), kJSPropertyAttributeNone, NULL);
                JSStringRelease(name);
            }
        }
        if (isOutermost) JSValueUnprotect(ref, result);
        return result;
    }
    return [context.wrappers functionForBlock:object] ?: [context.wrappers wrapperForObject:object];
}

static NSMapTable *PointerTable(NSPointerFunctionsOptions values) {
    return [NSMapTable mapTableWithKeyOptions:NSPointerFunctionsOpaqueMemory | NSPointerFunctionsOpaquePersonality valueOptions:values];
}

JSValueRef JSCValueFromObject(JSContext *context, id object) {
    return ValueFromObject(context, object, PointerTable(NSPointerFunctionsOpaqueMemory | NSPointerFunctionsOpaquePersonality));
}

// MARK: From JavaScript

static id ObjectFromValue(JSContext *context, JSValueRef value, NSMapTable *made);

static NSArray *ElementsOf(JSContext *context, JSObjectRef object, NSMapTable *made, JSValueRef *exception) {
    JSContextRef ref = context.JSGlobalContextRef;
    NSMutableArray *array = [NSMutableArray array];
    NSMapInsert(made, object, (__bridge void *)array);
    JSStringRef name = JSStringCreateWithUTF8CString("length");
    JSValueRef length = JSObjectGetProperty(ref, object, name, exception);
    JSStringRelease(name);
    unsigned count = length ? (unsigned)JSCToInt32(JSValueToNumber(ref, length, exception)) : 0;
    for (unsigned index = 0; index < count && !*exception; index++) {
        JSValueRef element = JSObjectGetPropertyAtIndex(ref, object, index, exception);
        [array addObject:(element ? ObjectFromValue(context, element, made) : nil) ?: NSNull.null];
    }
    return array;
}

static NSDictionary *PropertiesOf(JSContext *context, JSObjectRef object, NSMapTable *made, JSValueRef *exception) {
    JSContextRef ref = context.JSGlobalContextRef;
    NSMutableDictionary *dictionary = [NSMutableDictionary dictionary];
    NSMapInsert(made, object, (__bridge void *)dictionary);
    JSPropertyNameArrayRef names = JSObjectCopyPropertyNames(ref, object);
    size_t count = JSPropertyNameArrayGetCount(names);
    for (size_t index = 0; index < count && !*exception; index++) {
        JSStringRef name = JSPropertyNameArrayGetNameAtIndex(names, index);
        JSValueRef element = JSObjectGetProperty(ref, object, name, exception);
        // An undefined property is left out.
        id converted = element ? ObjectFromValue(context, element, made) : nil;
        if (converted) dictionary[(__bridge_transfer NSString *)JSStringCopyCFString(NULL, name)] = converted;
    }
    JSPropertyNameArrayRelease(names);
    return dictionary;
}

/// Converts a value. `made` has what objects became, so that one in itself stays so. They are protected meanwhile, as a
/// getter may give an object that nothing else has.
static id ObjectFromValue(JSContext *context, JSValueRef value, NSMapTable *made) {
    JSContextRef ref = context.JSGlobalContextRef;
    switch (JSValueGetType(ref, value)) {
    case kJSTypeNull: return NSNull.null;
    case kJSTypeBoolean: return JSValueToBoolean(ref, value) ? @YES : @NO;
    case kJSTypeNumber: return @(JSValueToNumber(ref, value, NULL));
    case kJSTypeString: return JSCStringFromValue(ref, value, NULL);
    case kJSTypeObject: break;
    default: return nil;
    }
    id wrapped = JSCWrappedObject(ref, value);
    if (wrapped) return wrapped;
    JSObjectRef object = JSValueToObject(ref, value, NULL);
    id result = (__bridge id)NSMapGet(made, object);
    if (result) return result;
    if (JSValueIsDate(ref, value)) return [NSDate dateWithTimeIntervalSince1970:JSValueToNumber(ref, value, NULL) / 1000];
    JSValueRef exception = NULL;
    JSValueProtect(ref, object);
    result = JSValueIsArray(ref, value) ? ElementsOf(context, object, made, &exception) : PropertiesOf(context, object, made, &exception);
    [context handle:exception];
    return result;
}

/// Runs a conversion with a new table of what was made, whose keys are protected until it is done.
static id Converting(JSContext *context, id (^body)(NSMapTable *made)) {
    NSMapTable *made = PointerTable(NSPointerFunctionsStrongMemory);
    id result = body(made);
    NSMapEnumerator objects = NSEnumerateMapTable(made);
    void *object, *converted;
    while (NSNextMapEnumeratorPair(&objects, &object, &converted)) JSValueUnprotect(context.JSGlobalContextRef, object);
    NSEndMapTableEnumeration(&objects);
    return result;
}

id JSCObjectFromValue(JSContext *context, JSValueRef value) {
    return Converting(context, ^(NSMapTable *made) { return ObjectFromValue(context, value, made); });
}

/// The object of a value to read, or NULL, with an exception unless the value is null or undefined.
static JSObjectRef ObjectToRead(JSContext *context, JSValueRef value, NSString *class, JSValueRef *exception) {
    JSContextRef ref = context.JSGlobalContextRef;
    if (JSValueIsObject(ref, value)) return JSValueToObject(ref, value, exception);
    if (!JSValueIsNull(ref, value) && !JSValueIsUndefined(ref, value)) {
        *exception = JSCMakeTypeError(ref, [@"Cannot convert primitive to " stringByAppendingString:class]);
    }
    return NULL;
}

NSArray *JSCArrayFromValue(JSContext *context, JSValueRef value, JSValueRef *exception) {
    id wrapped = JSCWrappedObject(context.JSGlobalContextRef, value);
    if ([wrapped isKindOfClass:NSArray.class]) return wrapped;
    JSObjectRef object = ObjectToRead(context, value, @"NSArray", exception);
    if (!object) return nil;
    return Converting(context, ^(NSMapTable *made) {
        JSValueProtect(context.JSGlobalContextRef, object);
        return ElementsOf(context, object, made, exception);
    });
}

NSDictionary *JSCDictionaryFromValue(JSContext *context, JSValueRef value, JSValueRef *exception) {
    id wrapped = JSCWrappedObject(context.JSGlobalContextRef, value);
    if ([wrapped isKindOfClass:NSDictionary.class]) return wrapped;
    JSObjectRef object = ObjectToRead(context, value, @"NSDictionary", exception);
    if (!object) return nil;
    return Converting(context, ^(NSMapTable *made) {
        JSValueProtect(context.JSGlobalContextRef, object);
        return PropertiesOf(context, object, made, exception);
    });
}
