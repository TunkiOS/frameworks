#import "Internal.h"
#import <objc/runtime.h>

@implementation JSValue {
    JSContext *_context;
    JSValueRef _ref;
}

- (instancetype)init { return nil; }

- (instancetype)initWithRef:(JSValueRef)ref context:(JSContext *)context {
    if ((self = [super init])) {
        _context = context;
        _ref = ref;
        JSValueProtect(context.JSGlobalContextRef, ref);
    }
    return self;
}

- (void)dealloc {
    if (!_ref) return;
    [_context forgetValueWithRef:_ref];
    JSValueUnprotect(_context.JSGlobalContextRef, _ref);
}

- (JSContext *)context { return _context; }
- (JSValueRef)JSValueRef { return _ref; }

- (NSString *)description {
    id object = JSCWrappedObject(_context.JSGlobalContextRef, _ref);
    return object && !object_isClass(object) ? [object description] : self.toString;
}

/// The value a call gave: undefined after an exception, and nil if there was no call.
static JSValue *Checked(JSContext *context, JSValueRef value, JSValueRef exception) {
    if ([context handle:exception]) return [JSValue valueWithUndefinedInContext:context];
    return [context valueWithRef:value];
}

// MARK: Making values

+ (JSValue *)valueWithJSValueRef:(JSValueRef)value inContext:(JSContext *)context { return [context valueWithRef:value]; }
+ (JSValue *)valueWithObject:(id)value inContext:(JSContext *)context { return context ? [context valueWithRef:JSCValueFromObject(context, value)] : nil; }
+ (JSValue *)valueWithBool:(BOOL)value inContext:(JSContext *)context { return context ? [context valueWithRef:JSValueMakeBoolean(context.JSGlobalContextRef, value)] : nil; }
+ (JSValue *)valueWithDouble:(double)value inContext:(JSContext *)context { return context ? [context valueWithRef:JSValueMakeNumber(context.JSGlobalContextRef, value)] : nil; }
+ (JSValue *)valueWithInt32:(int32_t)value inContext:(JSContext *)context { return [self valueWithDouble:value inContext:context]; }
+ (JSValue *)valueWithUInt32:(uint32_t)value inContext:(JSContext *)context { return [self valueWithDouble:value inContext:context]; }
+ (JSValue *)valueWithNullInContext:(JSContext *)context { return context ? [context valueWithRef:JSValueMakeNull(context.JSGlobalContextRef)] : nil; }
+ (JSValue *)valueWithUndefinedInContext:(JSContext *)context { return context ? [context valueWithRef:JSValueMakeUndefined(context.JSGlobalContextRef)] : nil; }
+ (JSValue *)valueWithNewObjectInContext:(JSContext *)context { return context ? [context valueWithRef:JSObjectMake(context.JSGlobalContextRef, NULL, NULL)] : nil; }
+ (JSValue *)valueWithNewArrayInContext:(JSContext *)context { return context ? [context valueWithRef:JSObjectMakeArray(context.JSGlobalContextRef, 0, NULL, NULL)] : nil; }

+ (JSValue *)valueWithNewRegularExpressionFromPattern:(NSString *)pattern flags:(NSString *)flags inContext:(JSContext *)context {
    if (!context) return nil;
    JSContextRef ref = context.JSGlobalContextRef;
    JSValueRef arguments[] = {JSCMakeString(ref, pattern ?: @""), JSCMakeString(ref, flags ?: @"")}, exception = NULL;
    JSValueRef result = JSObjectMakeRegExp(ref, 2, arguments, &exception);
    return Checked(context, result, exception);
}

+ (JSValue *)valueWithNewErrorFromMessage:(NSString *)message inContext:(JSContext *)context {
    if (!context) return nil;
    JSContextRef ref = context.JSGlobalContextRef;
    JSValueRef text = JSCMakeString(ref, message ?: @"");
    return [context valueWithRef:JSObjectMakeError(ref, 1, &text, NULL)];
}

+ (JSValue *)valueWithNewSymbolFromDescription:(NSString *)description inContext:(JSContext *)context {
    if (!context) return nil;
    JSStringRef text = JSStringCreateWithCFString((__bridge CFStringRef)(description ?: @""));
    JSValueRef symbol = JSValueMakeSymbol(context.JSGlobalContextRef, text);
    JSStringRelease(text);
    return [context valueWithRef:symbol];
}

/// A new promise, whose functions are given to the block. An exception it leaves rejects the promise.
+ (JSValue *)valueWithNewPromiseInContext:(JSContext *)context fromExecutor:(void (^)(JSValue *, JSValue *))callback {
    if (!context) return nil;
    JSObjectRef resolve = NULL, reject = NULL;
    JSValueRef exception = NULL;
    JSObjectRef promise = JSObjectMakeDeferredPromise(context.JSGlobalContextRef, &resolve, &reject, &exception);
    if (exception || !promise) return Checked(context, NULL, exception);
    JSValue *result = [context valueWithRef:promise], *rejection = [context valueWithRef:reject];
    JSValue *before = context.exception;
    context.exception = nil;
    callback([context valueWithRef:resolve], rejection);
    JSValue *thrown = context.exception;
    context.exception = before;
    if (thrown) [rejection callWithArguments:@[thrown]];
    return result;
}

+ (JSValue *)valueWithNewPromiseResolvedWithResult:(id)result inContext:(JSContext *)context {
    return [self valueWithNewPromiseInContext:context fromExecutor:^(JSValue *resolve, JSValue *reject) { [resolve callWithArguments:result ? @[result] : @[]]; }];
}

+ (JSValue *)valueWithNewPromiseRejectedWithReason:(id)reason inContext:(JSContext *)context {
    return [self valueWithNewPromiseInContext:context fromExecutor:^(JSValue *resolve, JSValue *reject) { [reject callWithArguments:reason ? @[reason] : @[]]; }];
}

/// A number that isn't one gives nil and an exception.
static JSValue *BigInt(JSContext *context, JSValueRef (^make)(JSContextRef ref, JSValueRef *exception)) {
    if (!context) return nil;
    JSValueRef exception = NULL, value = make(context.JSGlobalContextRef, &exception);
    return [context handle:exception] ? nil : [context valueWithRef:value];
}

+ (JSValue *)valueWithNewBigIntFromString:(NSString *)string inContext:(JSContext *)context {
    JSStringRef text = JSStringCreateWithCFString((__bridge CFStringRef)string);
    JSValue *value = BigInt(context, ^(JSContextRef ref, JSValueRef *exception) { return JSBigIntCreateWithString(ref, text, exception); });
    JSStringRelease(text);
    return value;
}
+ (JSValue *)valueWithNewBigIntFromInt64:(int64_t)int64 inContext:(JSContext *)context {
    return BigInt(context, ^(JSContextRef ref, JSValueRef *exception) { return JSBigIntCreateWithInt64(ref, int64, exception); });
}
+ (JSValue *)valueWithNewBigIntFromUInt64:(uint64_t)uint64 inContext:(JSContext *)context {
    return BigInt(context, ^(JSContextRef ref, JSValueRef *exception) { return JSBigIntCreateWithUInt64(ref, uint64, exception); });
}
+ (JSValue *)valueWithNewBigIntFromDouble:(double)value inContext:(JSContext *)context {
    return BigInt(context, ^(JSContextRef ref, JSValueRef *exception) { return JSBigIntCreateWithDouble(ref, value, exception); });
}

// MARK: Conversion

- (id)toObject { return JSCObjectFromValue(_context, _ref); }

- (id)toObjectOfClass:(Class)expectedClass {
    id object = self.toObject;
    return [object isKindOfClass:expectedClass] ? object : nil;
}

- (BOOL)toBool { return JSValueToBoolean(_context.JSGlobalContextRef, _ref); }

- (double)toDouble {
    JSValueRef exception = NULL;
    double number = JSValueToNumber(_context.JSGlobalContextRef, _ref, &exception);
    return [_context handle:exception] ? NAN : number;
}

- (int32_t)toInt32 { return JSCToInt32(self.toDouble); }
- (uint32_t)toUInt32 { return (uint32_t)JSCToInt32(self.toDouble); }

- (int64_t)toInt64 {
    JSValueRef exception = NULL;
    int64_t number = JSValueToInt64(_context.JSGlobalContextRef, _ref, &exception);
    return [_context handle:exception] ? 0 : number;
}

- (uint64_t)toUInt64 {
    JSValueRef exception = NULL;
    uint64_t number = JSValueToUInt64(_context.JSGlobalContextRef, _ref, &exception);
    return [_context handle:exception] ? 0 : number;
}

- (NSNumber *)toNumber { return self.isBoolean ? @(self.toBool) : @(self.toDouble); }

- (NSString *)toString {
    JSValueRef exception = NULL;
    NSString *string = JSCStringFromValue(_context.JSGlobalContextRef, _ref, &exception);
    return [_context handle:exception] ? nil : string;
}

- (NSDate *)toDate { return [NSDate dateWithTimeIntervalSince1970:self.toDouble / 1000]; }

- (NSArray *)toArray {
    JSValueRef exception = NULL;
    NSArray *array = JSCArrayFromValue(_context, _ref, &exception);
    return [_context handle:exception] ? nil : array;
}

- (NSDictionary *)toDictionary {
    JSValueRef exception = NULL;
    NSDictionary *dictionary = JSCDictionaryFromValue(_context, _ref, &exception);
    return [_context handle:exception] ? nil : dictionary;
}

// MARK: Kinds and comparisons

- (BOOL)isUndefined { return JSValueIsUndefined(_context.JSGlobalContextRef, _ref); }
- (BOOL)isNull { return JSValueIsNull(_context.JSGlobalContextRef, _ref); }
- (BOOL)isBoolean { return JSValueIsBoolean(_context.JSGlobalContextRef, _ref); }
- (BOOL)isNumber { return JSValueIsNumber(_context.JSGlobalContextRef, _ref); }
- (BOOL)isString { return JSValueIsString(_context.JSGlobalContextRef, _ref); }
- (BOOL)isObject { return JSValueIsObject(_context.JSGlobalContextRef, _ref); }
- (BOOL)isArray { return JSValueIsArray(_context.JSGlobalContextRef, _ref); }
- (BOOL)isDate { return JSValueIsDate(_context.JSGlobalContextRef, _ref); }
- (BOOL)isSymbol { return JSValueIsSymbol(_context.JSGlobalContextRef, _ref); }
- (BOOL)isBigInt { return JSValueIsBigInt(_context.JSGlobalContextRef, _ref); }

- (BOOL)isEqualToObject:(id)value { return JSValueIsStrictEqual(_context.JSGlobalContextRef, _ref, JSCValueFromObject(_context, value)); }

- (BOOL)isEqualWithTypeCoercionToObject:(id)value {
    JSValueRef exception = NULL;
    bool isEqual = JSValueIsEqual(_context.JSGlobalContextRef, _ref, JSCValueFromObject(_context, value), &exception);
    return ![_context handle:exception] && isEqual;
}

- (BOOL)isInstanceOf:(id)value {
    JSContextRef ref = _context.JSGlobalContextRef;
    JSValueRef exception = NULL;
    JSObjectRef constructor = JSValueToObject(ref, JSCValueFromObject(_context, value), &exception);
    bool isInstance = constructor && JSValueIsInstanceOfConstructor(ref, _ref, constructor, &exception);
    return ![_context handle:exception] && isInstance;
}

- (JSRelationCondition)relation:(JSRelationCondition (^)(JSContextRef ref, JSValueRef *exception))compare {
    JSValueRef exception = NULL;
    JSRelationCondition condition = compare(_context.JSGlobalContextRef, &exception);
    return [_context handle:exception] ? kJSRelationConditionUndefined : condition;
}
- (JSRelationCondition)compareJSValue:(JSValue *)other {
    return [self relation:^(JSContextRef ref, JSValueRef *exception) { return JSValueCompare(ref, self->_ref, other.JSValueRef, exception); }];
}
- (JSRelationCondition)compareInt64:(int64_t)other {
    return [self relation:^(JSContextRef ref, JSValueRef *exception) { return JSValueCompareInt64(ref, self->_ref, other, exception); }];
}
- (JSRelationCondition)compareUInt64:(uint64_t)other {
    return [self relation:^(JSContextRef ref, JSValueRef *exception) { return JSValueCompareUInt64(ref, self->_ref, other, exception); }];
}
- (JSRelationCondition)compareDouble:(double)other {
    return [self relation:^(JSContextRef ref, JSValueRef *exception) { return JSValueCompareDouble(ref, self->_ref, other, exception); }];
}

// MARK: Calls

/// Calls the block with this value's object, and with the arguments converted, and gives the result.
- (JSValue *)withArguments:(NSArray *)arguments call:(JSValueRef (^)(JSObjectRef object, const JSValueRef *values, JSValueRef *exception))call {
    JSContextRef ref = _context.JSGlobalContextRef;
    JSValueRef exception = NULL, result = NULL;
    // The values are the elements of an array, which keeps them until the call is over.
    NSMutableArray<JSValue *> *kept = [NSMutableArray array];
    JSValueRef *values = calloc(MAX(arguments.count, 1), sizeof(JSValueRef));
    for (NSUInteger i = 0; i < arguments.count; i++) {
        [kept addObject:[JSValue valueWithObject:arguments[i] inContext:_context]];
        values[i] = kept[i].JSValueRef;
    }
    JSObjectRef object = JSValueToObject(ref, _ref, &exception);
    if (object) result = call(object, values, &exception);
    free(values);
    return Checked(_context, result, exception);
}

- (JSValue *)callWithArguments:(NSArray *)arguments {
    return [self withArguments:arguments call:^(JSObjectRef object, const JSValueRef *values, JSValueRef *exception) {
        return JSObjectCallAsFunction(self->_context.JSGlobalContextRef, object, NULL, arguments.count, values, exception);
    }];
}

- (JSValue *)constructWithArguments:(NSArray *)arguments {
    return [self withArguments:arguments call:^JSValueRef(JSObjectRef object, const JSValueRef *values, JSValueRef *exception) {
        return JSObjectCallAsConstructor(self->_context.JSGlobalContextRef, object, arguments.count, values, exception);
    }];
}

- (JSValue *)invokeMethod:(NSString *)method withArguments:(NSArray *)arguments {
    JSContextRef ref = _context.JSGlobalContextRef;
    return [self withArguments:arguments call:^JSValueRef(JSObjectRef object, const JSValueRef *values, JSValueRef *exception) {
        JSValueRef property = JSObjectGetPropertyForKey(ref, object, JSCMakeString(ref, method), exception);
        JSObjectRef function = property && !*exception ? JSValueToObject(ref, property, exception) : NULL;
        return function ? JSObjectCallAsFunction(ref, function, object, arguments.count, values, exception) : NULL;
    }];
}

// MARK: Properties

- (JSValue *)valueForProperty:(JSValueProperty)property {
    return [self withArguments:nil call:^JSValueRef(JSObjectRef object, const JSValueRef *values, JSValueRef *exception) {
        return JSObjectGetPropertyForKey(self->_context.JSGlobalContextRef, object, JSCValueFromObject(self->_context, property), exception);
    }];
}

- (void)setValue:(id)value forProperty:(JSValueProperty)property {
    [self withArguments:nil call:^JSValueRef(JSObjectRef object, const JSValueRef *values, JSValueRef *exception) {
        JSValue *converted = [JSValue valueWithObject:value inContext:self->_context];
        JSObjectSetPropertyForKey(self->_context.JSGlobalContextRef, object, JSCValueFromObject(self->_context, property), converted.JSValueRef, kJSPropertyAttributeNone, exception);
        return NULL;
    }];
}

- (BOOL)deleteProperty:(JSValueProperty)property {
    __block bool isDeleted = false;
    [self withArguments:nil call:^JSValueRef(JSObjectRef object, const JSValueRef *values, JSValueRef *exception) {
        isDeleted = JSObjectDeletePropertyForKey(self->_context.JSGlobalContextRef, object, JSCValueFromObject(self->_context, property), exception);
        return NULL;
    }];
    return isDeleted;
}

- (BOOL)hasProperty:(JSValueProperty)property {
    __block bool isThere = false;
    [self withArguments:nil call:^JSValueRef(JSObjectRef object, const JSValueRef *values, JSValueRef *exception) {
        isThere = JSObjectHasPropertyForKey(self->_context.JSGlobalContextRef, object, JSCValueFromObject(self->_context, property), exception);
        return NULL;
    }];
    return isThere;
}

- (void)defineProperty:(JSValueProperty)property descriptor:(id)descriptor {
    [_context[@"Object"] invokeMethod:@"defineProperty" withArguments:@[self, property, descriptor ?: @{}]];
}

- (JSValue *)valueAtIndex:(NSUInteger)index { return [self valueForProperty:@(index)]; }
- (void)setValue:(id)value atIndex:(NSUInteger)index { [self setValue:value forProperty:@(index)]; }
- (JSValue *)objectForKeyedSubscript:(id)key { return [self valueForProperty:key]; }
- (JSValue *)objectAtIndexedSubscript:(NSUInteger)index { return [self valueAtIndex:index]; }
- (void)setObject:(id)object forKeyedSubscript:(id)key { [self setValue:object forProperty:key]; }
- (void)setObject:(id)object atIndexedSubscript:(NSUInteger)index { [self setValue:object atIndex:index]; }

// MARK: Structures

+ (JSValue *)valueWithPoint:(CGPoint)point inContext:(JSContext *)context { return [self valueWithObject:@{@"x": @(point.x), @"y": @(point.y)} inContext:context]; }
+ (JSValue *)valueWithRange:(NSRange)range inContext:(JSContext *)context {
    return [self valueWithObject:@{@"location": @(range.location), @"length": @(range.length)} inContext:context];
}
+ (JSValue *)valueWithRect:(CGRect)rect inContext:(JSContext *)context {
    return [self valueWithObject:@{@"x": @(rect.origin.x), @"y": @(rect.origin.y), @"width": @(rect.size.width), @"height": @(rect.size.height)} inContext:context];
}
+ (JSValue *)valueWithSize:(CGSize)size inContext:(JSContext *)context {
    return [self valueWithObject:@{@"width": @(size.width), @"height": @(size.height)} inContext:context];
}

- (CGPoint)toPoint { return CGPointMake(self[@"x"].toDouble, self[@"y"].toDouble); }
- (NSRange)toRange { return NSMakeRange(JSCToClampedUInt64(self[@"location"].toDouble), JSCToClampedUInt64(self[@"length"].toDouble)); }
- (CGRect)toRect { return (CGRect){self.toPoint, self.toSize}; }
- (CGSize)toSize { return CGSizeMake(self[@"width"].toDouble, self[@"height"].toDouble); }
@end
