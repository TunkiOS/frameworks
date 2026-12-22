#import "Internal.h"
#import <dlfcn.h>

// The C interface. An engine that runs JavaScript has the same functions, as every build of WebKit's does, and these call
// it. Without an engine, or a function it lacks, they do nothing and give 0 or NULL.

#pragma clang diagnostic ignored "-Wnullability-completeness"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wnonnull"

static void *Engine(void) {
    static void *engine;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        Dl_info info;
        NSString *image = dladdr(&kJSClassDefinitionEmpty, &info) ? @(info.dli_fname) : nil;
        NSArray *paths = JSCEnginePaths(image.stringByDeletingLastPathComponent);
        for (NSString *path in paths) {
            engine = dlopen(path.fileSystemRepresentation, RTLD_LAZY | RTLD_LOCAL | RTLD_FIRST);
            if (engine) return;
        }
        NSLog(@"JavaScriptCore: there is no engine to run JavaScript at %@", [paths componentsJoinedByString:@", "]);
    });
    return engine;
}

/// The engine's function, which is looked up once and kept in the slot, or NULL.
static void *Find(_Atomic(void *) *slot, const char *name) {
    static const char missing;
    void *function = *slot;
    if (!function) {
        void *engine = Engine();
        function = engine ? dlsym(engine, name) : NULL;
        if (engine && !function) NSLog(@"JavaScriptCore: the engine has no %s", name);
        *slot = function = function ?: (void *)&missing;
    }
    return function == &missing ? NULL : function;
}

#define LOOK_UP(name) static _Atomic(void *) slot; __typeof__(&name) function = Find(&slot, #name)
#define CALL(name) LOOK_UP(name); if (function) function
#define RETURN(name) LOOK_UP(name); if (!function) return 0; return function

JSValueRef JSBigIntCreateWithDouble(JSContextRef ctx, double value, JSValueRef *exception) { RETURN(JSBigIntCreateWithDouble)(ctx, value, exception); }
JSValueRef JSBigIntCreateWithInt64(JSContextRef ctx, int64_t integer, JSValueRef *exception) { RETURN(JSBigIntCreateWithInt64)(ctx, integer, exception); }
JSValueRef JSBigIntCreateWithString(JSContextRef ctx, JSStringRef string, JSValueRef *exception) { RETURN(JSBigIntCreateWithString)(ctx, string, exception); }
JSValueRef JSBigIntCreateWithUInt64(JSContextRef ctx, uint64_t integer, JSValueRef *exception) { RETURN(JSBigIntCreateWithUInt64)(ctx, integer, exception); }
bool JSCheckScriptSyntax(JSContextRef ctx, JSStringRef script, JSStringRef sourceURL, int startingLineNumber, JSValueRef *exception) { RETURN(JSCheckScriptSyntax)(ctx, script, sourceURL, startingLineNumber, exception); }
JSClassRef JSClassCreate(const JSClassDefinition *definition) { RETURN(JSClassCreate)(definition); }
void JSClassRelease(JSClassRef jsClass) { CALL(JSClassRelease)(jsClass); }
JSClassRef JSClassRetain(JSClassRef jsClass) { RETURN(JSClassRetain)(jsClass); }
JSGlobalContextRef JSContextGetGlobalContext(JSContextRef ctx) { RETURN(JSContextGetGlobalContext)(ctx); }
JSObjectRef JSContextGetGlobalObject(JSContextRef ctx) { RETURN(JSContextGetGlobalObject)(ctx); }
JSContextGroupRef JSContextGetGroup(JSContextRef ctx) { RETURN(JSContextGetGroup)(ctx); }
JSContextGroupRef JSContextGroupCreate(void) { RETURN(JSContextGroupCreate)(); }
void JSContextGroupRelease(JSContextGroupRef group) { CALL(JSContextGroupRelease)(group); }
JSContextGroupRef JSContextGroupRetain(JSContextGroupRef group) { RETURN(JSContextGroupRetain)(group); }
JSValueRef JSEvaluateScript(JSContextRef ctx, JSStringRef script, JSObjectRef thisObject, JSStringRef sourceURL, int startingLineNumber, JSValueRef *exception) { RETURN(JSEvaluateScript)(ctx, script, thisObject, sourceURL, startingLineNumber, exception); }
void JSGarbageCollect(JSContextRef ctx) { CALL(JSGarbageCollect)(ctx); }
JSStringRef JSGlobalContextCopyName(JSGlobalContextRef ctx) { RETURN(JSGlobalContextCopyName)(ctx); }
JSGlobalContextRef JSGlobalContextCreate(JSClassRef globalObjectClass) { RETURN(JSGlobalContextCreate)(globalObjectClass); }
JSGlobalContextRef JSGlobalContextCreateInGroup(JSContextGroupRef group, JSClassRef globalObjectClass) { RETURN(JSGlobalContextCreateInGroup)(group, globalObjectClass); }
bool JSGlobalContextIsInspectable(JSGlobalContextRef ctx) { RETURN(JSGlobalContextIsInspectable)(ctx); }
void JSGlobalContextRelease(JSGlobalContextRef ctx) { CALL(JSGlobalContextRelease)(ctx); }
JSGlobalContextRef JSGlobalContextRetain(JSGlobalContextRef ctx) { RETURN(JSGlobalContextRetain)(ctx); }
void JSGlobalContextSetInspectable(JSGlobalContextRef ctx, bool inspectable) { CALL(JSGlobalContextSetInspectable)(ctx, inspectable); }
void JSGlobalContextSetName(JSGlobalContextRef ctx, JSStringRef name) { CALL(JSGlobalContextSetName)(ctx, name); }
JSObjectRef JSObjectCallAsConstructor(JSContextRef ctx, JSObjectRef object, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) { RETURN(JSObjectCallAsConstructor)(ctx, object, argumentCount, arguments, exception); }
JSValueRef JSObjectCallAsFunction(JSContextRef ctx, JSObjectRef object, JSObjectRef thisObject, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) { RETURN(JSObjectCallAsFunction)(ctx, object, thisObject, argumentCount, arguments, exception); }
JSPropertyNameArrayRef JSObjectCopyPropertyNames(JSContextRef ctx, JSObjectRef object) { RETURN(JSObjectCopyPropertyNames)(ctx, object); }
bool JSObjectDeleteProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName, JSValueRef *exception) { RETURN(JSObjectDeleteProperty)(ctx, object, propertyName, exception); }
bool JSObjectDeletePropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef *exception) { RETURN(JSObjectDeletePropertyForKey)(ctx, object, propertyKey, exception); }
size_t JSObjectGetArrayBufferByteLength(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { RETURN(JSObjectGetArrayBufferByteLength)(ctx, object, exception); }
void *JSObjectGetArrayBufferBytesPtr(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { RETURN(JSObjectGetArrayBufferBytesPtr)(ctx, object, exception); }
void *JSObjectGetPrivate(JSObjectRef object) { RETURN(JSObjectGetPrivate)(object); }
JSValueRef JSObjectGetProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName, JSValueRef *exception) { RETURN(JSObjectGetProperty)(ctx, object, propertyName, exception); }
JSValueRef JSObjectGetPropertyAtIndex(JSContextRef ctx, JSObjectRef object, unsigned int propertyIndex, JSValueRef *exception) { RETURN(JSObjectGetPropertyAtIndex)(ctx, object, propertyIndex, exception); }
JSValueRef JSObjectGetPropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef *exception) { RETURN(JSObjectGetPropertyForKey)(ctx, object, propertyKey, exception); }
JSValueRef JSObjectGetPrototype(JSContextRef ctx, JSObjectRef object) { RETURN(JSObjectGetPrototype)(ctx, object); }
JSObjectRef JSObjectGetTypedArrayBuffer(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { RETURN(JSObjectGetTypedArrayBuffer)(ctx, object, exception); }
size_t JSObjectGetTypedArrayByteLength(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { RETURN(JSObjectGetTypedArrayByteLength)(ctx, object, exception); }
size_t JSObjectGetTypedArrayByteOffset(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { RETURN(JSObjectGetTypedArrayByteOffset)(ctx, object, exception); }
void *JSObjectGetTypedArrayBytesPtr(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { RETURN(JSObjectGetTypedArrayBytesPtr)(ctx, object, exception); }
size_t JSObjectGetTypedArrayLength(JSContextRef ctx, JSObjectRef object, JSValueRef *exception) { RETURN(JSObjectGetTypedArrayLength)(ctx, object, exception); }
bool JSObjectHasProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName) { RETURN(JSObjectHasProperty)(ctx, object, propertyName); }
bool JSObjectHasPropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef *exception) { RETURN(JSObjectHasPropertyForKey)(ctx, object, propertyKey, exception); }
bool JSObjectIsConstructor(JSContextRef ctx, JSObjectRef object) { RETURN(JSObjectIsConstructor)(ctx, object); }
bool JSObjectIsFunction(JSContextRef ctx, JSObjectRef object) { RETURN(JSObjectIsFunction)(ctx, object); }
JSObjectRef JSObjectMake(JSContextRef ctx, JSClassRef jsClass, void *data) { RETURN(JSObjectMake)(ctx, jsClass, data); }
JSObjectRef JSObjectMakeArray(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) { RETURN(JSObjectMakeArray)(ctx, argumentCount, arguments, exception); }
JSObjectRef JSObjectMakeArrayBufferWithBytesNoCopy(JSContextRef ctx, void *bytes, size_t byteLength, JSTypedArrayBytesDeallocator bytesDeallocator, void *deallocatorContext, JSValueRef *exception) { RETURN(JSObjectMakeArrayBufferWithBytesNoCopy)(ctx, bytes, byteLength, bytesDeallocator, deallocatorContext, exception); }
JSObjectRef JSObjectMakeConstructor(JSContextRef ctx, JSClassRef jsClass, JSObjectCallAsConstructorCallback callAsConstructor) { RETURN(JSObjectMakeConstructor)(ctx, jsClass, callAsConstructor); }
JSObjectRef JSObjectMakeDate(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) { RETURN(JSObjectMakeDate)(ctx, argumentCount, arguments, exception); }
JSObjectRef JSObjectMakeDeferredPromise(JSContextRef ctx, JSObjectRef *resolve, JSObjectRef *reject, JSValueRef *exception) { RETURN(JSObjectMakeDeferredPromise)(ctx, resolve, reject, exception); }
JSObjectRef JSObjectMakeError(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) { RETURN(JSObjectMakeError)(ctx, argumentCount, arguments, exception); }
JSObjectRef JSObjectMakeFunction(JSContextRef ctx, JSStringRef name, unsigned int parameterCount, const JSStringRef parameterNames[], JSStringRef body, JSStringRef sourceURL, int startingLineNumber, JSValueRef *exception) { RETURN(JSObjectMakeFunction)(ctx, name, parameterCount, parameterNames, body, sourceURL, startingLineNumber, exception); }
JSObjectRef JSObjectMakeFunctionWithCallback(JSContextRef ctx, JSStringRef name, JSObjectCallAsFunctionCallback callAsFunction) { RETURN(JSObjectMakeFunctionWithCallback)(ctx, name, callAsFunction); }
JSObjectRef JSObjectMakeRegExp(JSContextRef ctx, size_t argumentCount, const JSValueRef arguments[], JSValueRef *exception) { RETURN(JSObjectMakeRegExp)(ctx, argumentCount, arguments, exception); }
JSObjectRef JSObjectMakeTypedArray(JSContextRef ctx, JSTypedArrayType arrayType, size_t length, JSValueRef *exception) { RETURN(JSObjectMakeTypedArray)(ctx, arrayType, length, exception); }
JSObjectRef JSObjectMakeTypedArrayWithArrayBuffer(JSContextRef ctx, JSTypedArrayType arrayType, JSObjectRef buffer, JSValueRef *exception) { RETURN(JSObjectMakeTypedArrayWithArrayBuffer)(ctx, arrayType, buffer, exception); }
JSObjectRef JSObjectMakeTypedArrayWithArrayBufferAndOffset(JSContextRef ctx, JSTypedArrayType arrayType, JSObjectRef buffer, size_t byteOffset, size_t length, JSValueRef *exception) { RETURN(JSObjectMakeTypedArrayWithArrayBufferAndOffset)(ctx, arrayType, buffer, byteOffset, length, exception); }
JSObjectRef JSObjectMakeTypedArrayWithBytesNoCopy(JSContextRef ctx, JSTypedArrayType arrayType, void *bytes, size_t byteLength, JSTypedArrayBytesDeallocator bytesDeallocator, void *deallocatorContext, JSValueRef *exception) { RETURN(JSObjectMakeTypedArrayWithBytesNoCopy)(ctx, arrayType, bytes, byteLength, bytesDeallocator, deallocatorContext, exception); }
bool JSObjectSetPrivate(JSObjectRef object, void *data) { RETURN(JSObjectSetPrivate)(object, data); }
void JSObjectSetProperty(JSContextRef ctx, JSObjectRef object, JSStringRef propertyName, JSValueRef value, JSPropertyAttributes attributes, JSValueRef *exception) { CALL(JSObjectSetProperty)(ctx, object, propertyName, value, attributes, exception); }
void JSObjectSetPropertyAtIndex(JSContextRef ctx, JSObjectRef object, unsigned int propertyIndex, JSValueRef value, JSValueRef *exception) { CALL(JSObjectSetPropertyAtIndex)(ctx, object, propertyIndex, value, exception); }
void JSObjectSetPropertyForKey(JSContextRef ctx, JSObjectRef object, JSValueRef propertyKey, JSValueRef value, JSPropertyAttributes attributes, JSValueRef *exception) { CALL(JSObjectSetPropertyForKey)(ctx, object, propertyKey, value, attributes, exception); }
void JSObjectSetPrototype(JSContextRef ctx, JSObjectRef object, JSValueRef value) { CALL(JSObjectSetPrototype)(ctx, object, value); }
void JSPropertyNameAccumulatorAddName(JSPropertyNameAccumulatorRef accumulator, JSStringRef propertyName) { CALL(JSPropertyNameAccumulatorAddName)(accumulator, propertyName); }
size_t JSPropertyNameArrayGetCount(JSPropertyNameArrayRef array) { RETURN(JSPropertyNameArrayGetCount)(array); }
JSStringRef JSPropertyNameArrayGetNameAtIndex(JSPropertyNameArrayRef array, size_t index) { RETURN(JSPropertyNameArrayGetNameAtIndex)(array, index); }
void JSPropertyNameArrayRelease(JSPropertyNameArrayRef array) { CALL(JSPropertyNameArrayRelease)(array); }
JSPropertyNameArrayRef JSPropertyNameArrayRetain(JSPropertyNameArrayRef array) { RETURN(JSPropertyNameArrayRetain)(array); }
JSStringRef JSStringCreateWithCharacters(const JSChar *chars, size_t numChars) { RETURN(JSStringCreateWithCharacters)(chars, numChars); }
JSStringRef JSStringCreateWithUTF8CString(const char *string) { RETURN(JSStringCreateWithUTF8CString)(string); }
const JSChar *JSStringGetCharactersPtr(JSStringRef string) { RETURN(JSStringGetCharactersPtr)(string); }
size_t JSStringGetLength(JSStringRef string) { RETURN(JSStringGetLength)(string); }
size_t JSStringGetMaximumUTF8CStringSize(JSStringRef string) { RETURN(JSStringGetMaximumUTF8CStringSize)(string); }
size_t JSStringGetUTF8CString(JSStringRef string, char *buffer, size_t bufferSize) { RETURN(JSStringGetUTF8CString)(string, buffer, bufferSize); }
bool JSStringIsEqual(JSStringRef a, JSStringRef b) { RETURN(JSStringIsEqual)(a, b); }
bool JSStringIsEqualToUTF8CString(JSStringRef a, const char *b) { RETURN(JSStringIsEqualToUTF8CString)(a, b); }
void JSStringRelease(JSStringRef string) { CALL(JSStringRelease)(string); }
JSStringRef JSStringRetain(JSStringRef string) { RETURN(JSStringRetain)(string); }
JSRelationCondition JSValueCompare(JSContextRef ctx, JSValueRef left, JSValueRef right, JSValueRef *exception) { RETURN(JSValueCompare)(ctx, left, right, exception); }
JSRelationCondition JSValueCompareDouble(JSContextRef ctx, JSValueRef left, double right, JSValueRef *exception) { RETURN(JSValueCompareDouble)(ctx, left, right, exception); }
JSRelationCondition JSValueCompareInt64(JSContextRef ctx, JSValueRef left, int64_t right, JSValueRef *exception) { RETURN(JSValueCompareInt64)(ctx, left, right, exception); }
JSRelationCondition JSValueCompareUInt64(JSContextRef ctx, JSValueRef left, uint64_t right, JSValueRef *exception) { RETURN(JSValueCompareUInt64)(ctx, left, right, exception); }
JSStringRef JSValueCreateJSONString(JSContextRef ctx, JSValueRef value, unsigned int indent, JSValueRef *exception) { RETURN(JSValueCreateJSONString)(ctx, value, indent, exception); }
JSType JSValueGetType(JSContextRef ctx, JSValueRef value) { RETURN(JSValueGetType)(ctx, value); }
JSTypedArrayType JSValueGetTypedArrayType(JSContextRef ctx, JSValueRef value, JSValueRef *exception) { RETURN(JSValueGetTypedArrayType)(ctx, value, exception); }
bool JSValueIsArray(JSContextRef ctx, JSValueRef value) { RETURN(JSValueIsArray)(ctx, value); }
bool JSValueIsBigInt(JSContextRef ctx, JSValueRef value) { RETURN(JSValueIsBigInt)(ctx, value); }
bool JSValueIsBoolean(JSContextRef ctx, JSValueRef value) { RETURN(JSValueIsBoolean)(ctx, value); }
bool JSValueIsDate(JSContextRef ctx, JSValueRef value) { RETURN(JSValueIsDate)(ctx, value); }
bool JSValueIsEqual(JSContextRef ctx, JSValueRef a, JSValueRef b, JSValueRef *exception) { RETURN(JSValueIsEqual)(ctx, a, b, exception); }
bool JSValueIsInstanceOfConstructor(JSContextRef ctx, JSValueRef value, JSObjectRef constructor, JSValueRef *exception) { RETURN(JSValueIsInstanceOfConstructor)(ctx, value, constructor, exception); }
bool JSValueIsNull(JSContextRef ctx, JSValueRef value) { RETURN(JSValueIsNull)(ctx, value); }
bool JSValueIsNumber(JSContextRef ctx, JSValueRef value) { RETURN(JSValueIsNumber)(ctx, value); }
bool JSValueIsObject(JSContextRef ctx, JSValueRef value) { RETURN(JSValueIsObject)(ctx, value); }
bool JSValueIsObjectOfClass(JSContextRef ctx, JSValueRef value, JSClassRef jsClass) { RETURN(JSValueIsObjectOfClass)(ctx, value, jsClass); }
bool JSValueIsStrictEqual(JSContextRef ctx, JSValueRef a, JSValueRef b) { RETURN(JSValueIsStrictEqual)(ctx, a, b); }
bool JSValueIsString(JSContextRef ctx, JSValueRef value) { RETURN(JSValueIsString)(ctx, value); }
bool JSValueIsSymbol(JSContextRef ctx, JSValueRef value) { RETURN(JSValueIsSymbol)(ctx, value); }
bool JSValueIsUndefined(JSContextRef ctx, JSValueRef value) { RETURN(JSValueIsUndefined)(ctx, value); }
JSValueRef JSValueMakeBoolean(JSContextRef ctx, bool boolean) { RETURN(JSValueMakeBoolean)(ctx, boolean); }
JSValueRef JSValueMakeFromJSONString(JSContextRef ctx, JSStringRef string) { RETURN(JSValueMakeFromJSONString)(ctx, string); }
JSValueRef JSValueMakeNull(JSContextRef ctx) { RETURN(JSValueMakeNull)(ctx); }
JSValueRef JSValueMakeNumber(JSContextRef ctx, double number) { RETURN(JSValueMakeNumber)(ctx, number); }
JSValueRef JSValueMakeString(JSContextRef ctx, JSStringRef string) { RETURN(JSValueMakeString)(ctx, string); }
JSValueRef JSValueMakeSymbol(JSContextRef ctx, JSStringRef description) { RETURN(JSValueMakeSymbol)(ctx, description); }
JSValueRef JSValueMakeUndefined(JSContextRef ctx) { RETURN(JSValueMakeUndefined)(ctx); }
void JSValueProtect(JSContextRef ctx, JSValueRef value) { CALL(JSValueProtect)(ctx, value); }
bool JSValueToBoolean(JSContextRef ctx, JSValueRef value) { RETURN(JSValueToBoolean)(ctx, value); }
int32_t JSValueToInt32(JSContextRef ctx, JSValueRef value, JSValueRef *exception) { RETURN(JSValueToInt32)(ctx, value, exception); }
int64_t JSValueToInt64(JSContextRef ctx, JSValueRef value, JSValueRef *exception) { RETURN(JSValueToInt64)(ctx, value, exception); }
double JSValueToNumber(JSContextRef ctx, JSValueRef value, JSValueRef *exception) { RETURN(JSValueToNumber)(ctx, value, exception); }
JSObjectRef JSValueToObject(JSContextRef ctx, JSValueRef value, JSValueRef *exception) { RETURN(JSValueToObject)(ctx, value, exception); }
JSStringRef JSValueToStringCopy(JSContextRef ctx, JSValueRef value, JSValueRef *exception) { RETURN(JSValueToStringCopy)(ctx, value, exception); }
uint32_t JSValueToUInt32(JSContextRef ctx, JSValueRef value, JSValueRef *exception) { RETURN(JSValueToUInt32)(ctx, value, exception); }
uint64_t JSValueToUInt64(JSContextRef ctx, JSValueRef value, JSValueRef *exception) { RETURN(JSValueToUInt64)(ctx, value, exception); }
void JSValueUnprotect(JSContextRef ctx, JSValueRef value) { CALL(JSValueUnprotect)(ctx, value); }

// These two are written here, as only the engines for Apple's systems have them.

CFStringRef JSStringCopyCFString(CFAllocatorRef alloc, JSStringRef string) {
    return string ? CFStringCreateWithCharacters(alloc, JSStringGetCharactersPtr(string), (CFIndex)JSStringGetLength(string)) : NULL;
}

JSStringRef JSStringCreateWithCFString(CFStringRef string) {
    CFIndex length = CFStringGetLength(string);
    UniChar *characters = malloc(MAX(length, 1) * sizeof(UniChar));
    CFStringGetCharacters(string, CFRangeMake(0, length), characters);
    JSStringRef result = JSStringCreateWithCharacters(characters, (size_t)length);
    free(characters);
    return result;
}
