// Placeholder bodies for what JavaScriptCore declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <JavaScriptCore/JavaScriptCore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "JavaScriptCore: %s is not implemented\n", name);
    abort();
}

JSValueRef _Nonnull JSBigIntCreateWithDouble(JSContextRef _Nonnull ctx, double value, JSValueRef _Nullable * _Nullable exception) { Stop(__func__); }
JSValueRef _Nonnull JSBigIntCreateWithInt64(JSContextRef _Nonnull ctx, int64_t integer, JSValueRef _Nullable * _Nullable exception) { Stop(__func__); }
JSValueRef _Nonnull JSBigIntCreateWithString(JSContextRef _Nonnull ctx, JSStringRef _Nonnull string, JSValueRef _Nullable * _Nullable exception) { Stop(__func__); }
JSValueRef _Nonnull JSBigIntCreateWithUInt64(JSContextRef _Nonnull ctx, uint64_t integer, JSValueRef _Nullable * _Nullable exception) { Stop(__func__); }
bool JSCheckScriptSyntax(JSContextRef ctx, JSStringRef script, JSStringRef sourceURL, int startingLineNumber, JSValueRef *exception) { Stop(__func__); }
JSClassRef JSClassCreate(const JSClassDefinition *definition) { Stop(__func__); }
void JSClassRelease(JSClassRef jsClass) { Stop(__func__); }
JSClassRef JSClassRetain(JSClassRef jsClass) { Stop(__func__); }
JSGlobalContextRef JSContextGetGlobalContext(JSContextRef ctx) { Stop(__func__); }
JSObjectRef JSContextGetGlobalObject(JSContextRef ctx) { Stop(__func__); }
JSContextGroupRef JSContextGetGroup(JSContextRef ctx) { Stop(__func__); }
JSContextGroupRef JSContextGroupCreate(void) { Stop(__func__); }
void JSContextGroupRelease(JSContextGroupRef group) { Stop(__func__); }
JSContextGroupRef JSContextGroupRetain(JSContextGroupRef group) { Stop(__func__); }
JSValueRef JSEvaluateScript(JSContextRef ctx, JSStringRef script, JSObjectRef thisObject, JSStringRef sourceURL, int startingLineNumber, JSValueRef *exception) { Stop(__func__); }
void JSGarbageCollect(JSContextRef ctx) { Stop(__func__); }
JSStringRef JSGlobalContextCopyName(JSGlobalContextRef ctx) { Stop(__func__); }
JSGlobalContextRef JSGlobalContextCreate(JSClassRef globalObjectClass) { Stop(__func__); }
JSGlobalContextRef JSGlobalContextCreateInGroup(JSContextGroupRef group, JSClassRef globalObjectClass) { Stop(__func__); }
bool JSGlobalContextIsInspectable(JSGlobalContextRef ctx) { Stop(__func__); }
void JSGlobalContextRelease(JSGlobalContextRef ctx) { Stop(__func__); }
JSGlobalContextRef JSGlobalContextRetain(JSGlobalContextRef ctx) { Stop(__func__); }
void JSGlobalContextSetInspectable(JSGlobalContextRef ctx, bool inspectable) { Stop(__func__); }
void JSGlobalContextSetName(JSGlobalContextRef ctx, JSStringRef name) { Stop(__func__); }
JSObjectRef JSObjectCallAsConstructor(JSContextRef ctx, JSObjectRef object, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) { Stop(__func__); }
JSValueRef JSObjectCallAsFunction(JSContextRef ctx, JSObjectRef object, JSObjectRef thisObject, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) { Stop(__func__); }
JSPropertyNameArrayRef JSObjectCopyPropertyNames(JSContextRef ctx, JSObjectRef object) { Stop(__func__); }
bool JSObjectDeleteProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName, JSValueRef *exception) { Stop(__func__); }
bool JSObjectDeletePropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef *exception) { Stop(__func__); }
size_t JSObjectGetArrayBufferByteLength(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { Stop(__func__); }
void *JSObjectGetArrayBufferBytesPtr(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { Stop(__func__); }
void *JSObjectGetPrivate(JSObjectRef object) { Stop(__func__); }
JSValueRef JSObjectGetProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName, JSValueRef *exception) { Stop(__func__); }
JSValueRef JSObjectGetPropertyAtIndex(JSContextRef ctx, JSObjectRef object, unsigned int propertyIndex, JSValueRef *exception) { Stop(__func__); }
JSValueRef JSObjectGetPropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef *exception) { Stop(__func__); }
JSValueRef JSObjectGetPrototype(JSContextRef ctx, JSObjectRef object) { Stop(__func__); }
JSObjectRef JSObjectGetTypedArrayBuffer(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { Stop(__func__); }
size_t JSObjectGetTypedArrayByteLength(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { Stop(__func__); }
size_t JSObjectGetTypedArrayByteOffset(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { Stop(__func__); }
void *JSObjectGetTypedArrayBytesPtr(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { Stop(__func__); }
size_t JSObjectGetTypedArrayLength(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { Stop(__func__); }
bool JSObjectHasProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName) { Stop(__func__); }
bool JSObjectHasPropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef *exception) { Stop(__func__); }
bool JSObjectIsConstructor(JSContextRef ctx, JSObjectRef object) { Stop(__func__); }
bool JSObjectIsFunction(JSContextRef ctx, JSObjectRef object) { Stop(__func__); }
JSObjectRef JSObjectMake(JSContextRef ctx, JSClassRef jsClass, void *data) { Stop(__func__); }
JSObjectRef JSObjectMakeArray(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) { Stop(__func__); }
JSObjectRef JSObjectMakeArrayBufferWithBytesNoCopy(JSContextRef ctx, void *bytes, size_t byteLength, JSTypedArrayBytesDeallocator bytesDeallocator, void *deallocatorContext, JSValueRef *exception) { Stop(__func__); }
JSObjectRef JSObjectMakeConstructor(JSContextRef ctx, JSClassRef jsClass, JSObjectCallAsConstructorCallback callAsConstructor) { Stop(__func__); }
JSObjectRef JSObjectMakeDate(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) { Stop(__func__); }
JSObjectRef JSObjectMakeDeferredPromise(JSContextRef ctx, JSObjectRef *resolve, JSObjectRef *reject, JSValueRef *exception) { Stop(__func__); }
JSObjectRef JSObjectMakeError(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) { Stop(__func__); }
JSObjectRef JSObjectMakeFunction(JSContextRef ctx, JSStringRef name, unsigned int parameterCount, const JSStringRef parameterNames[], JSStringRef body, JSStringRef sourceURL, int startingLineNumber, JSValueRef *exception) { Stop(__func__); }
JSObjectRef JSObjectMakeFunctionWithCallback(JSContextRef ctx, JSStringRef name, JSObjectCallAsFunctionCallback callAsFunction) { Stop(__func__); }
JSObjectRef JSObjectMakeRegExp(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) { Stop(__func__); }
JSObjectRef JSObjectMakeTypedArray(JSContextRef ctx, JSTypedArrayType arrayType, size_t length, JSValueRef *exception) { Stop(__func__); }
JSObjectRef JSObjectMakeTypedArrayWithArrayBuffer(JSContextRef ctx, JSTypedArrayType arrayType, JSObjectRef buffer, JSValueRef *exception) { Stop(__func__); }
JSObjectRef JSObjectMakeTypedArrayWithArrayBufferAndOffset(JSContextRef ctx, JSTypedArrayType arrayType, JSObjectRef buffer, size_t byteOffset, size_t length, JSValueRef *exception) { Stop(__func__); }
JSObjectRef JSObjectMakeTypedArrayWithBytesNoCopy(JSContextRef ctx, JSTypedArrayType arrayType, void *bytes, size_t byteLength, JSTypedArrayBytesDeallocator bytesDeallocator, void *deallocatorContext, JSValueRef *exception) { Stop(__func__); }
bool JSObjectSetPrivate(JSObjectRef object, void *data) { Stop(__func__); }
void JSObjectSetProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName, JSValueRef value, JSPropertyAttributes attributes, JSValueRef *exception) { Stop(__func__); }
void JSObjectSetPropertyAtIndex(JSContextRef ctx, JSObjectRef object, unsigned int propertyIndex, JSValueRef value, JSValueRef *exception) { Stop(__func__); }
void JSObjectSetPropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef value, JSPropertyAttributes attributes, JSValueRef *exception) { Stop(__func__); }
void JSObjectSetPrototype(JSContextRef ctx, JSObjectRef object, JSValueRef value) { Stop(__func__); }
void JSPropertyNameAccumulatorAddName(JSPropertyNameAccumulatorRef accumulator, JSStringRef propertyName) { Stop(__func__); }
size_t JSPropertyNameArrayGetCount(JSPropertyNameArrayRef array) { Stop(__func__); }
JSStringRef JSPropertyNameArrayGetNameAtIndex(JSPropertyNameArrayRef array, size_t index) { Stop(__func__); }
void JSPropertyNameArrayRelease(JSPropertyNameArrayRef array) { Stop(__func__); }
JSPropertyNameArrayRef JSPropertyNameArrayRetain(JSPropertyNameArrayRef array) { Stop(__func__); }
CFStringRef JSStringCopyCFString(CFAllocatorRef alloc, JSStringRef string) { Stop(__func__); }
JSStringRef JSStringCreateWithCFString(CFStringRef string) { Stop(__func__); }
JSStringRef JSStringCreateWithCharacters(const JSChar *chars, size_t numChars) { Stop(__func__); }
JSStringRef JSStringCreateWithUTF8CString(const char *string) { Stop(__func__); }
const JSChar *JSStringGetCharactersPtr(JSStringRef string) { Stop(__func__); }
size_t JSStringGetLength(JSStringRef string) { Stop(__func__); }
size_t JSStringGetMaximumUTF8CStringSize(JSStringRef string) { Stop(__func__); }
size_t JSStringGetUTF8CString(JSStringRef string, char *buffer, size_t bufferSize) { Stop(__func__); }
bool JSStringIsEqual(JSStringRef a, JSStringRef b) { Stop(__func__); }
bool JSStringIsEqualToUTF8CString(JSStringRef a, const char *b) { Stop(__func__); }
void JSStringRelease(JSStringRef string) { Stop(__func__); }
JSStringRef JSStringRetain(JSStringRef string) { Stop(__func__); }
JSRelationCondition JSValueCompare(JSContextRef _Nonnull ctx, JSValueRef _Nonnull left, JSValueRef _Nonnull right, JSValueRef _Nullable * _Nullable exception) { Stop(__func__); }
JSRelationCondition JSValueCompareDouble(JSContextRef _Nonnull ctx, JSValueRef _Nonnull left, double right, JSValueRef _Nullable * _Nullable exception) { Stop(__func__); }
JSRelationCondition JSValueCompareInt64(JSContextRef _Nonnull ctx, JSValueRef _Nonnull left, int64_t right, JSValueRef _Nullable * _Nullable exception) { Stop(__func__); }
JSRelationCondition JSValueCompareUInt64(JSContextRef _Nonnull ctx, JSValueRef _Nonnull left, uint64_t right, JSValueRef _Nullable * _Nullable exception) { Stop(__func__); }
JSStringRef _Null_unspecified JSValueCreateJSONString(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, unsigned int indent, JSValueRef _Null_unspecified * _Null_unspecified exception) { Stop(__func__); }
JSType JSValueGetType(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }
JSTypedArrayType JSValueGetTypedArrayType(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSValueRef _Null_unspecified * _Null_unspecified exception) { Stop(__func__); }
bool JSValueIsArray(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }
bool JSValueIsBigInt(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value) { Stop(__func__); }
bool JSValueIsBoolean(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }
bool JSValueIsDate(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }
bool JSValueIsEqual(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified a, JSValueRef _Null_unspecified b, JSValueRef _Null_unspecified * _Null_unspecified exception) { Stop(__func__); }
bool JSValueIsInstanceOfConstructor(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSObjectRef _Null_unspecified constructor, JSValueRef _Null_unspecified * _Null_unspecified exception) { Stop(__func__); }
bool JSValueIsNull(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }
bool JSValueIsNumber(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }
bool JSValueIsObject(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }
bool JSValueIsObjectOfClass(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSClassRef _Null_unspecified jsClass) { Stop(__func__); }
bool JSValueIsStrictEqual(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified a, JSValueRef _Null_unspecified b) { Stop(__func__); }
bool JSValueIsString(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }
bool JSValueIsSymbol(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }
bool JSValueIsUndefined(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }
JSValueRef _Null_unspecified JSValueMakeBoolean(JSContextRef _Null_unspecified ctx, bool boolean) { Stop(__func__); }
JSValueRef _Null_unspecified JSValueMakeFromJSONString(JSContextRef _Null_unspecified ctx, JSStringRef _Null_unspecified string) { Stop(__func__); }
JSValueRef _Null_unspecified JSValueMakeNull(JSContextRef _Null_unspecified ctx) { Stop(__func__); }
JSValueRef _Null_unspecified JSValueMakeNumber(JSContextRef _Null_unspecified ctx, double number) { Stop(__func__); }
JSValueRef _Null_unspecified JSValueMakeString(JSContextRef _Null_unspecified ctx, JSStringRef _Null_unspecified string) { Stop(__func__); }
JSValueRef _Null_unspecified JSValueMakeSymbol(JSContextRef _Null_unspecified ctx, JSStringRef _Null_unspecified description) { Stop(__func__); }
JSValueRef _Null_unspecified JSValueMakeUndefined(JSContextRef _Null_unspecified ctx) { Stop(__func__); }
void JSValueProtect(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }
bool JSValueToBoolean(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }
int32_t JSValueToInt32(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value, JSValueRef _Nullable * _Nullable exception) { Stop(__func__); }
int64_t JSValueToInt64(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value, JSValueRef _Nullable * _Nullable exception) { Stop(__func__); }
double JSValueToNumber(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSValueRef _Null_unspecified * _Null_unspecified exception) { Stop(__func__); }
JSObjectRef _Null_unspecified JSValueToObject(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSValueRef _Null_unspecified * _Null_unspecified exception) { Stop(__func__); }
JSStringRef _Null_unspecified JSValueToStringCopy(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value, JSValueRef _Null_unspecified * _Null_unspecified exception) { Stop(__func__); }
uint32_t JSValueToUInt32(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value, JSValueRef _Nullable * _Nullable exception) { Stop(__func__); }
uint64_t JSValueToUInt64(JSContextRef _Nonnull ctx, JSValueRef _Nonnull value, JSValueRef _Nullable * _Nullable exception) { Stop(__func__); }
void JSValueUnprotect(JSContextRef _Null_unspecified ctx, JSValueRef _Null_unspecified value) { Stop(__func__); }

@implementation JSContext
- (instancetype)init { Stop(__func__); }
- (instancetype)initWithVirtualMachine:(JSVirtualMachine *)virtualMachine { Stop(__func__); }
- (JSValue *)evaluateScript:(NSString *)script { Stop(__func__); }
- (JSValue *)evaluateScript:(NSString *)script withSourceURL:(NSURL *)sourceURL { Stop(__func__); }
+ (JSContext *)currentContext { Stop(__func__); }
+ (JSValue *)currentCallee { Stop(__func__); }
+ (JSValue *)currentThis { Stop(__func__); }
+ (NSArray *)currentArguments { Stop(__func__); }
- (JSValue *)globalObject { Stop(__func__); }
- (JSValue *)exception { Stop(__func__); }
- (void)setException:(JSValue *)value { Stop(__func__); }
- (void (^)(JSContext *__strong, JSValue *))exceptionHandler { Stop(__func__); }
- (void)setExceptionHandler:(void (^)(JSContext *__strong, JSValue *))value { Stop(__func__); }
- (JSVirtualMachine *)virtualMachine { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (BOOL)isInspectable { Stop(__func__); }
- (void)setInspectable:(BOOL)value { Stop(__func__); }
- (JSValue *)objectForKeyedSubscript:(id)key { Stop(__func__); }
- (void)setObject:(id)object forKeyedSubscript:(NSObject<NSCopying> *)key { Stop(__func__); }
+ (JSContext *)contextWithJSGlobalContextRef:(JSGlobalContextRef)jsGlobalContextRef { Stop(__func__); }
- (JSGlobalContextRef)JSGlobalContextRef { Stop(__func__); }
@end

@implementation JSManagedValue
+ (JSManagedValue *)managedValueWithValue:(JSValue *)value { Stop(__func__); }
+ (JSManagedValue *)managedValueWithValue:(JSValue *)value andOwner:(id)owner { Stop(__func__); }
- (instancetype)initWithValue:(JSValue *)value { Stop(__func__); }
- (JSValue *)value { Stop(__func__); }
@end

@implementation JSValue
- (JSContext *)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithObject:(id _Null_unspecified)value inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithBool:(BOOL)value inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithDouble:(double)value inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithInt32:(int32_t)value inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithUInt32:(uint32_t)value inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithNewObjectInContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithNewArrayInContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithNewRegularExpressionFromPattern:(NSString * _Null_unspecified)pattern flags:(NSString * _Null_unspecified)flags inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithNewErrorFromMessage:(NSString * _Null_unspecified)message inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithNewPromiseInContext:(JSContext * _Null_unspecified)context fromExecutor:(void (^ _Null_unspecified)(JSValue * _Null_unspecified __strong, JSValue * _Null_unspecified))callback { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithNewPromiseResolvedWithResult:(id _Null_unspecified)result inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithNewPromiseRejectedWithReason:(id _Null_unspecified)reason inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithNewSymbolFromDescription:(NSString * _Null_unspecified)description inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (nullable JSValue *)valueWithNewBigIntFromString:(nonnull NSString *)string inContext:(nonnull JSContext *)context { Stop(__func__); }
+ (nullable JSValue *)valueWithNewBigIntFromInt64:(int64_t)int64 inContext:(nonnull JSContext *)context { Stop(__func__); }
+ (nullable JSValue *)valueWithNewBigIntFromUInt64:(uint64_t)uint64 inContext:(nonnull JSContext *)context { Stop(__func__); }
+ (nullable JSValue *)valueWithNewBigIntFromDouble:(double)value inContext:(nonnull JSContext *)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithNullInContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithUndefinedInContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
- (id _Null_unspecified)toObject { Stop(__func__); }
- (id _Null_unspecified)toObjectOfClass:(Class _Null_unspecified)expectedClass { Stop(__func__); }
- (BOOL)toBool { Stop(__func__); }
- (double)toDouble { Stop(__func__); }
- (int32_t)toInt32 { Stop(__func__); }
- (uint32_t)toUInt32 { Stop(__func__); }
- (int64_t)toInt64 { Stop(__func__); }
- (uint64_t)toUInt64 { Stop(__func__); }
- (NSNumber * _Null_unspecified)toNumber { Stop(__func__); }
- (NSString * _Null_unspecified)toString { Stop(__func__); }
- (NSDate * _Null_unspecified)toDate { Stop(__func__); }
- (NSArray * _Null_unspecified)toArray { Stop(__func__); }
- (NSDictionary * _Null_unspecified)toDictionary { Stop(__func__); }
- (BOOL)isUndefined { Stop(__func__); }
- (BOOL)isNull { Stop(__func__); }
- (BOOL)isBoolean { Stop(__func__); }
- (BOOL)isNumber { Stop(__func__); }
- (BOOL)isString { Stop(__func__); }
- (BOOL)isObject { Stop(__func__); }
- (BOOL)isArray { Stop(__func__); }
- (BOOL)isDate { Stop(__func__); }
- (BOOL)isSymbol { Stop(__func__); }
- (BOOL)isBigInt { Stop(__func__); }
- (BOOL)isInstanceOf:(id _Null_unspecified)value { Stop(__func__); }
- (BOOL)isEqualToObject:(id _Null_unspecified)value { Stop(__func__); }
- (BOOL)isEqualWithTypeCoercionToObject:(id _Null_unspecified)value { Stop(__func__); }
- (JSRelationCondition)compareJSValue:(nonnull JSValue *)other { Stop(__func__); }
- (JSRelationCondition)compareInt64:(int64_t)other { Stop(__func__); }
- (JSRelationCondition)compareUInt64:(uint64_t)other { Stop(__func__); }
- (JSRelationCondition)compareDouble:(double)other { Stop(__func__); }
- (JSValue * _Null_unspecified)callWithArguments:(NSArray * _Null_unspecified)arguments { Stop(__func__); }
- (JSValue * _Null_unspecified)constructWithArguments:(NSArray * _Null_unspecified)arguments { Stop(__func__); }
- (JSValue * _Null_unspecified)invokeMethod:(NSString * _Null_unspecified)method withArguments:(NSArray * _Null_unspecified)arguments { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithPoint:(CGPoint)point inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithRange:(NSRange)range inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithRect:(CGRect)rect inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithSize:(CGSize)size inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
- (CGPoint)toPoint { Stop(__func__); }
- (NSRange)toRange { Stop(__func__); }
- (CGRect)toRect { Stop(__func__); }
- (CGSize)toSize { Stop(__func__); }
- (JSValue * _Null_unspecified)valueForProperty:(JSValueProperty)property { Stop(__func__); }
- (void)setValue:(id _Null_unspecified)value forProperty:(JSValueProperty)property { Stop(__func__); }
- (BOOL)deleteProperty:(JSValueProperty)property { Stop(__func__); }
- (BOOL)hasProperty:(JSValueProperty)property { Stop(__func__); }
- (void)defineProperty:(JSValueProperty)property descriptor:(id _Null_unspecified)descriptor { Stop(__func__); }
- (JSValue * _Null_unspecified)valueAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)setValue:(id _Null_unspecified)value atIndex:(NSUInteger)index { Stop(__func__); }
- (JSValue * _Null_unspecified)objectForKeyedSubscript:(id _Null_unspecified)key { Stop(__func__); }
- (JSValue * _Null_unspecified)objectAtIndexedSubscript:(NSUInteger)index { Stop(__func__); }
- (void)setObject:(id _Null_unspecified)object forKeyedSubscript:(id _Null_unspecified)key { Stop(__func__); }
- (void)setObject:(id _Null_unspecified)object atIndexedSubscript:(NSUInteger)index { Stop(__func__); }
+ (JSValue * _Null_unspecified)valueWithJSValueRef:(JSValueRef _Null_unspecified)value inContext:(JSContext * _Null_unspecified)context { Stop(__func__); }
- (JSValueRef)JSValueRef { Stop(__func__); }
@end

@implementation JSVirtualMachine
- (instancetype)init { Stop(__func__); }
- (void)addManagedReference:(id)object withOwner:(id)owner { Stop(__func__); }
- (void)removeManagedReference:(id)object withOwner:(id)owner { Stop(__func__); }
@end
