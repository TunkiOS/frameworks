#import "Internal.h"
#import <dlfcn.h>
#import <objc/message.h>
#import <objc/runtime.h>
#import <os/lock.h>

// MARK: What is called

/// A method, or a block, that JavaScript calls.
HIDDEN @interface JSCMethod : NSObject {
@public
    SEL _selector;
    /// The class whose objects it is called on, or nil for a method of a class and for a block.
    Class _class;
    /// The class it is called on, or the block.
    id _target;
    NSMethodSignature *_signature;
    /// The types of the result and then of the arguments that JavaScript gives.
    NSData *_kinds;
    NSArray<NSString *> *_classNames;
    BOOL _returnsOwned;
}
@end

@implementation JSCMethod
/// nil if a type is one that JavaScript has nothing for. The first `implicit` arguments aren't JavaScript's.
- (instancetype)initWithEncoding:(NSString *)encoding implicit:(NSUInteger)implicit {
    if (!(self = [super init])) return nil;
    NSMutableData *kinds = [NSMutableData data];
    NSMutableArray *names = [NSMutableArray array];
    NSArray<NSString *> *types = JSCEncodings(encoding);
    for (NSUInteger i = 0; i < types.count; i++) {
        if (i > 0 && i <= implicit) continue;
        NSString *name = nil;
        char kind = JSCKind(types[i], &name);
        if (!kind || (kind == 'v' && i > 0)) return nil;
        [kinds appendBytes:&kind length:1];
        [names addObject:name ?: @""];
    }
    if (!kinds.length) return nil;
    _kinds = kinds;
    _classNames = names;
    _signature = [NSMethodSignature signatureWithObjCTypes:encoding.UTF8String];
    return self;
}
@end

/// The object for an argument that is declared to be of a class.
static id ObjectOfClass(JSContext *context, JSValueRef value, NSString *name, JSValueRef *exception) {
    JSContextRef ref = context.JSGlobalContextRef;
    if (!name.length || [name isEqualToString:@"NSObject"]) return JSCObjectFromValue(context, value);
    if ([name isEqualToString:@"JSValue"]) return [context valueWithRef:value];
    if ([name isEqualToString:@"NSString"]) return JSCStringFromValue(ref, value, exception);
    if ([name isEqualToString:@"NSNumber"]) return @(JSValueToNumber(ref, value, exception));
    if ([name isEqualToString:@"NSDate"]) return [NSDate dateWithTimeIntervalSince1970:JSValueToNumber(ref, value, exception) / 1000];
    if ([name isEqualToString:@"NSArray"]) return JSCArrayFromValue(context, value, exception);
    if ([name isEqualToString:@"NSDictionary"]) return JSCDictionaryFromValue(context, value, exception);
    if (JSValueIsNull(ref, value) || JSValueIsUndefined(ref, value)) return nil;
    id object = JSCObjectFromValue(context, value);
    if ([object isKindOfClass:NSClassFromString(name)]) return object;
    *exception = JSCMakeTypeError(ref, @"Argument does not match Objective-C Class");
    return nil;
}

/// Puts a value into an invocation, and what must live until the call into `alive`.
static void SetArgument(NSInvocation *call, NSInteger index, JSContext *context, JSValueRef value, char kind, NSString *class, NSMutableArray *alive,
                        JSValueRef *exception) {
    JSContextRef ref = context.JSGlobalContextRef;
#define SET(type, expression) { type argument = (expression); [call setArgument:&argument atIndex:index]; break; }
#define NUMBER JSValueToNumber(ref, value, exception)
    switch (kind) {
    case 'B': SET(bool, JSValueToBoolean(ref, value))
    case 'c': case 'C': SET(int8_t, (int8_t)JSCToInt32(NUMBER))
    case 's': case 'S': SET(int16_t, (int16_t)JSCToInt32(NUMBER))
    case 'i': case 'I': SET(int32_t, JSCToInt32(NUMBER))
    case 'q': SET(int64_t, JSCToClampedInt64(NUMBER))
    case 'Q': SET(uint64_t, JSCToClampedUInt64(NUMBER))
    case 'f': SET(float, (float)NUMBER)
    case 'd': SET(double, NUMBER)
    case 'P': SET(CGPoint, [context valueWithRef:value].toPoint)
    case 'Z': SET(CGSize, [context valueWithRef:value].toSize)
    case 'R': SET(CGRect, [context valueWithRef:value].toRect)
    case 'N': SET(NSRange, [context valueWithRef:value].toRange)
    default: {
        id object = ObjectOfClass(context, value, class, exception);
        if (object) [alive addObject:object];
        [call setArgument:&object atIndex:index];
    }
    }
#undef NUMBER
#undef SET
}

static JSValueRef Result(NSInvocation *call, JSContext *context, char kind, BOOL isOwned) {
    JSContextRef ref = context.JSGlobalContextRef;
#define GET(type, expression) { type result; [call getReturnValue:&result]; return (expression); }
#define NUMBER(type) GET(type, JSValueMakeNumber(ref, (double)result))
    switch (kind) {
    case 'v': return JSValueMakeUndefined(ref);
    case 'B': GET(bool, JSValueMakeBoolean(ref, result))
    case 'c': NUMBER(int8_t)
    case 'C': NUMBER(uint8_t)
    case 's': NUMBER(int16_t)
    case 'S': NUMBER(uint16_t)
    case 'i': NUMBER(int32_t)
    case 'I': NUMBER(uint32_t)
    case 'q': NUMBER(int64_t)
    case 'Q': NUMBER(uint64_t)
    case 'f': NUMBER(float)
    case 'd': NUMBER(double)
    case 'P': GET(CGPoint, [JSValue valueWithPoint:result inContext:context].JSValueRef)
    case 'Z': GET(CGSize, [JSValue valueWithSize:result inContext:context].JSValueRef)
    case 'R': GET(CGRect, [JSValue valueWithRect:result inContext:context].JSValueRef)
    case 'N': GET(NSRange, [JSValue valueWithRange:result inContext:context].JSValueRef)
    default: {
        void *result = NULL;
        [call getReturnValue:&result];
        id object = isOwned ? (__bridge_transfer id)result : (__bridge id)result;
        return JSCValueFromObject(context, object);
    }
    }
#undef NUMBER
#undef GET
}

/// Calls the method on a target with JavaScript's arguments. An initializer takes what `alloc` gave, and gives the object.
static JSValueRef Call(JSCMethod *method, void *target, JSContext *context, size_t count, const JSValueRef *arguments, JSValueRef *exception) {
    NSInvocation *call = [NSInvocation invocationWithMethodSignature:method->_signature];
    NSMutableArray *alive = [NSMutableArray array];
    const char *kinds = method->_kinds.bytes;
    NSInteger implicit = method->_selector ? 2 : 1;
    [call setArgument:&target atIndex:0];
    if (method->_selector) call.selector = method->_selector;
    for (NSUInteger i = 1; i < method->_kinds.length; i++) {
        JSValueRef argument = i <= count ? arguments[i - 1] : JSValueMakeUndefined(context.JSGlobalContextRef);
        SetArgument(call, (NSInteger)i - 1 + implicit, context, argument, kinds[i], method->_classNames[i], alive, exception);
        if (*exception) return NULL;
    }
    [call invoke];
    return Result(call, context, kinds[0], method->_returnsOwned);
}

// MARK: Objects that JavaScript has

/// What collected wrappers stood for. A finalizer runs while the engine collects, when nothing may call it, as the
/// objects' own dealloc could: they are released later.
static os_unfair_lock collectedLock = OS_UNFAIR_LOCK_INIT;
static CFMutableArrayRef collected;

static void Finalize(JSObjectRef object) {
    CFTypeRef held = JSObjectGetPrivate(object);
    if (!held) return;
    // The array doesn't retain: it has the wrapper's own reference.
    os_unfair_lock_lock(&collectedLock);
    if (!collected) collected = CFArrayCreateMutable(NULL, 0, NULL);
    CFArrayAppendValue(collected, held);
    os_unfair_lock_unlock(&collectedLock);
}

void JSCReleaseCollected(void) {
    os_unfair_lock_lock(&collectedLock);
    CFMutableArrayRef objects = collected;
    collected = NULL;
    os_unfair_lock_unlock(&collectedLock);
    if (!objects) return;
    for (CFIndex i = 0; i < CFArrayGetCount(objects); i++) CFRelease(CFArrayGetValueAtIndex(objects, i));
    CFRelease(objects);
}

static __thread JSCFrame *currentFrame;
JSCFrame *JSCCurrentFrame(void) { return currentFrame; }

static JSValueRef Called(JSContextRef ref, JSObjectRef function, JSObjectRef thisObject, size_t count, const JSValueRef arguments[], JSValueRef *exception,
                         BOOL constructs);

static JSValueRef CalledAsFunction(JSContextRef ref, JSObjectRef function, JSObjectRef thisObject, size_t count, const JSValueRef arguments[], JSValueRef *exception) {
    return Called(ref, function, thisObject, count, arguments, exception, NO);
}
static JSObjectRef CalledAsConstructor(JSContextRef ref, JSObjectRef function, size_t count, const JSValueRef arguments[], JSValueRef *exception) {
    JSValueRef result = Called(ref, function, NULL, count, arguments, exception, YES);
    return result && JSValueIsObject(ref, result) ? JSValueToObject(ref, result, NULL) : NULL;
}
static bool HasInstance(JSContextRef ref, JSObjectRef constructor, JSValueRef instance, JSValueRef *exception) {
    return [JSCWrappedObject(ref, instance) isKindOfClass:(__bridge Class)JSObjectGetPrivate(constructor)];
}

/// The classes of the wrappers, from which those with other names derive. Their objects' private data is an object that
/// they own: what a wrapper stands for, a JSCMethod for a function, and a class for a constructor.
static JSClassRef MakeClass(const char *name, JSClassRef parent, BOOL isCallable, BOOL isConstructor) {
    JSClassDefinition definition = kJSClassDefinitionEmpty;
    definition.attributes = kJSClassAttributeNoAutomaticPrototype;
    definition.className = name;
    definition.parentClass = parent;
    if (!parent) definition.finalize = Finalize;
    if (isCallable) {
        definition.callAsFunction = CalledAsFunction;
        definition.callAsConstructor = CalledAsConstructor;
    }
    if (isConstructor) definition.hasInstance = HasInstance;
    return JSClassCreate(&definition);
}
static JSClassRef WrapperClass(void) {
    static JSClassRef class;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ class = MakeClass("Object", NULL, NO, NO); });
    return class;
}
static JSClassRef FunctionClass(void) {
    static JSClassRef class;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ class = MakeClass("Function", NULL, YES, NO); });
    return class;
}
static JSClassRef ConstructorClass(void) {
    static JSClassRef class;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ class = MakeClass("Object", NULL, NO, YES); });
    return class;
}

static JSObjectRef MakeHolder(JSContextRef ref, JSClassRef class, id object) { return JSObjectMake(ref, class, (void *)CFBridgingRetain(object)); }

static id Held(JSContextRef ref, JSValueRef value, JSClassRef class) {
    if (!value || !JSValueIsObjectOfClass(ref, value, class)) return nil;
    return (__bridge id)JSObjectGetPrivate(JSValueToObject(ref, value, NULL));
}

id JSCWrappedObject(JSContextRef ref, JSValueRef value) {
    id object = Held(ref, value, WrapperClass()) ?: Held(ref, value, ConstructorClass());
    if (object) return object;
    JSCMethod *method = Held(ref, value, FunctionClass());
    return method && !method->_selector ? method->_target : nil;
}

/// The constructor that a class exports: the initializer of its protocols or, without one, of its superclass's.
static JSCMethod *InitializerOf(Class class);

static JSValueRef Called(JSContextRef ref, JSObjectRef function, JSObjectRef thisObject, size_t count, const JSValueRef arguments[], JSValueRef *exception,
                         BOOL constructs) {
    JSCReleaseCollected();
    JSContext *context = [JSContext contextWithJSGlobalContextRef:JSContextGetGlobalContext(ref)];
    JSCFrame frame = {currentFrame, context, function, thisObject, count, arguments};
    currentFrame = &frame;
    JSValueRef result = [context callWithFrame:&frame exception:exception body:^JSValueRef(JSValueRef *thrown) {
        Class class = Held(ref, function, ConstructorClass());
        if (class) {
            if (!constructs) {
                *thrown = JSCMakeTypeError(ref, @"Cannot call a class constructor without |new|");
                return NULL;
            }
            JSValueRef made = Call(InitializerOf(class), (__bridge_retained void *)[class alloc], context, count, arguments, thrown);
            if (made && !JSValueIsObject(ref, made)) *thrown = JSCMakeTypeError(ref, @"The initializer gave no object");
            return made;
        }
        JSCMethod *method = Held(ref, function, FunctionClass());
        if (!method->_selector) {
            JSValueRef made = Call(method, (__bridge void *)method->_target, context, count, arguments, thrown);
            if (constructs && made && !JSValueIsObject(ref, made)) {
                *thrown = JSCMakeTypeError(ref, @"Objective-C blocks called as constructors must return an object.");
            }
            return made;
        }
        if (constructs) {
            *thrown = JSCMakeTypeError(ref, @"An Objective-C method is not a constructor");
            return NULL;
        }
        id target = method->_target;
        if (method->_class) {
            target = Held(ref, thisObject, WrapperClass());
            if (![target isKindOfClass:method->_class]) {
                *thrown = JSCMakeTypeError(ref, @"self type check failed for Objective-C instance method");
                return NULL;
            }
        }
        return Call(method, (__bridge void *)target, context, count, arguments, thrown);
    }];
    currentFrame = frame.previous;
    return result;
}

// MARK: What classes export

/// The class's own protocols, and those they adopt, that are to be exported.
///
/// QUIRK: only a protocol that adopts JSExport itself is, and not one that adopts such a protocol. Observed on macOS 27.0;
/// the test is "protocols" in Tests/main.swift.
static NSArray<Protocol *> *ExportedProtocols(Class class) {
    NSMutableArray<Protocol *> *waiting = [NSMutableArray array], *exported = [NSMutableArray array], *seen = [NSMutableArray array];
    unsigned count = 0;
    Protocol *__unsafe_unretained *list = class_copyProtocolList(class, &count);
    for (unsigned i = 0; i < count; i++) [waiting addObject:list[i]];
    free(list);
    while (waiting.count) {
        Protocol *protocol = waiting.firstObject;
        [waiting removeObjectAtIndex:0];
        if ([seen containsObject:protocol]) continue;
        [seen addObject:protocol];
        list = protocol_copyProtocolList(protocol, &count);
        for (unsigned i = 0; i < count; i++) {
            if (protocol_isEqual(list[i], @protocol(JSExport))) [exported addObject:protocol];
            else [waiting addObject:list[i]];
        }
        free(list);
    }
    return exported;
}

/// The encoding of a protocol's method, with the names of classes if the runtime gives them.
static NSString *EncodingOf(Protocol *protocol, struct objc_method_description method, BOOL isRequired, BOOL isInstance) {
    static const char *(*extended)(Protocol *, SEL, BOOL, BOOL);
    static dispatch_once_t once;
    dispatch_once(&once, ^{ extended = dlsym(RTLD_DEFAULT, "_protocol_getMethodTypeEncoding"); });
    const char *encoding = extended ? extended(protocol, method.name, isRequired, isInstance) : NULL;
    return @(encoding ?: method.types);
}

static void EachMethod(Protocol *protocol, BOOL isRequired, BOOL isInstance, void (^body)(NSString *selector, struct objc_method_description method)) {
    unsigned count = 0;
    struct objc_method_description *methods = protocol_copyMethodDescriptionList(protocol, isRequired, isInstance, &count);
    for (unsigned i = 0; i < count; i++) body(NSStringFromSelector(methods[i].name), methods[i]);
    free(methods);
}

/// The initializers that the class's own protocols declare.
static NSArray<JSCMethod *> *OwnInitializers(Class class) {
    NSMutableDictionary<NSString *, JSCMethod *> *found = [NSMutableDictionary dictionary];
    for (Protocol *protocol in ExportedProtocols(class)) {
        EachMethod(protocol, YES, YES, ^(NSString *selector, struct objc_method_description description) {
            if (!JSCIsInitializer(selector)) return;
            JSCMethod *method = [[JSCMethod alloc] initWithEncoding:EncodingOf(protocol, description, YES, YES) implicit:2];
            if (!method) return;
            method->_selector = description.name;
            method->_returnsOwned = YES;
            found[selector] = method;
        });
    }
    NSMutableArray *initializers = [NSMutableArray array];
    for (NSString *selector in [found.allKeys sortedArrayUsingSelector:@selector(compare:)]) [initializers addObject:found[selector]];
    return initializers;
}

static JSCMethod *InitializerOf(Class class) {
    for (; class; class = class_getSuperclass(class)) {
        JSCMethod *initializer = OwnInitializers(class).firstObject;
        if (initializer) return initializer;
    }
    return nil;
}

/// The prototype and the constructor of a class in a context.
HIDDEN @interface JSCClassInfo : NSObject {
@public
    JSObjectRef _prototype, _constructor;
    JSClassRef _wrapperClass;
}
@end
@implementation JSCClassInfo
@end

@implementation JSCWrappers {
    __unsafe_unretained JSContext *_context;
    JSGlobalContextRef _ref;
    NSMapTable<Class, JSCClassInfo *> *_classes;
    /// Weak references to the wrappers, by the objects they stand for. A wrapper has its object, so an address is that of
    /// another object only after the wrapper went.
    NSMapTable *_wrappers;
    NSUInteger _limit;
    /// JavaScript's own functions.
    JSObjectRef _defineProperty, _weakReference, _dereference, _functionPrototype;
}

- (instancetype)initWithContext:(JSContext *)context {
    if (!(self = [super init])) return nil;
    _context = context;
    _ref = context.JSGlobalContextRef;
    _classes = [NSMapTable strongToStrongObjectsMapTable];
    NSPointerFunctionsOptions pointers = NSPointerFunctionsOpaqueMemory | NSPointerFunctionsOpaquePersonality;
    _wrappers = [NSMapTable mapTableWithKeyOptions:pointers valueOptions:pointers];
    _limit = 64;
    // They are taken before any script can change them.
    JSValueRef global = JSContextGetGlobalObject(_ref);
    _defineProperty = [self keep:JSCGetProperty(_ref, JSCGetProperty(_ref, global, @"Object"), @"defineProperty")];
    _functionPrototype = [self keep:JSCGetProperty(_ref, JSCGetProperty(_ref, global, @"Function"), @"prototype")];
    _weakReference = [self keep:JSCGetProperty(_ref, global, @"WeakRef")];
    if (_weakReference) _dereference = [self keep:JSCGetProperty(_ref, JSCGetProperty(_ref, _weakReference, @"prototype"), @"deref")];
    return self;
}

/// Protects an object. NULL if the value isn't one.
- (JSObjectRef)keep:(JSValueRef)value {
    if (!JSValueIsObject(_ref, value)) return NULL;
    JSValueProtect(_ref, value);
    return JSValueToObject(_ref, value, NULL);
}

- (void)invalidate {
    @synchronized(self) {
        for (Class class in _classes) {
            JSCClassInfo *info = [_classes objectForKey:class];
            JSValueUnprotect(_ref, info->_prototype);
            JSValueUnprotect(_ref, info->_constructor);
            if (info->_wrapperClass) JSClassRelease(info->_wrapperClass);
        }
        [_classes removeAllObjects];
        NSMapEnumerator wrappers = NSEnumerateMapTable(_wrappers);
        void *object, *reference;
        while (NSNextMapEnumeratorPair(&wrappers, &object, &reference)) JSValueUnprotect(_ref, reference);
        NSEndMapTableEnumeration(&wrappers);
        [_wrappers removeAllObjects];
        JSObjectRef own[] = {_defineProperty, _weakReference, _dereference, _functionPrototype};
        for (int i = 0; i < 4; i++) if (own[i]) JSValueUnprotect(_ref, own[i]);
        _defineProperty = _weakReference = _dereference = _functionPrototype = NULL;
    }
}

// MARK: Weak references

- (JSObjectRef)newWeakReferenceTo:(JSObjectRef)object {
    if (!_dereference) return NULL;
    JSValueRef argument = object;
    JSObjectRef reference = JSObjectCallAsConstructor(_ref, _weakReference, 1, &argument, NULL);
    if (reference) JSValueProtect(_ref, reference);
    return reference;
}

- (JSObjectRef)targetOfWeakReference:(JSObjectRef)reference {
    JSValueRef target = _dereference ? JSObjectCallAsFunction(_ref, _dereference, reference, 0, NULL, NULL) : NULL;
    return target && JSValueIsObject(_ref, target) ? JSValueToObject(_ref, target, NULL) : NULL;
}

/// Forgets the wrappers that were collected, when there are twice as many as were left the last time.
- (void)sweep {
    if (NSCountMapTable(_wrappers) < _limit) return;
    NSMutableArray<NSValue *> *gone = [NSMutableArray array];
    NSMapEnumerator wrappers = NSEnumerateMapTable(_wrappers);
    void *object, *reference;
    while (NSNextMapEnumeratorPair(&wrappers, &object, &reference)) {
        if (![self targetOfWeakReference:reference]) [gone addObject:[NSValue valueWithPointer:object]];
    }
    NSEndMapTableEnumeration(&wrappers);
    for (NSValue *key in gone) {
        JSValueUnprotect(_ref, NSMapGet(_wrappers, key.pointerValue));
        NSMapRemove(_wrappers, key.pointerValue);
    }
    _limit = MAX(64, NSCountMapTable(_wrappers) * 2);
}

// MARK: Making objects

- (JSObjectRef)functionFor:(JSCMethod *)method {
    JSObjectRef function = MakeHolder(_ref, FunctionClass(), method);
    // So it has call, apply and bind.
    if (_functionPrototype) JSObjectSetPrototype(_ref, function, _functionPrototype);
    return function;
}

- (void)set:(NSString *)name of:(JSObjectRef)object to:(JSValueRef)value {
    JSStringRef key = JSStringCreateWithCFString((__bridge CFStringRef)name);
    JSObjectSetProperty(_ref, object, key, value, kJSPropertyAttributeDontEnum, NULL);
    JSStringRelease(key);
}

- (JSObjectRef)functionForBlock:(id)block {
    static Class blockClass;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ blockClass = NSClassFromString(@"NSBlock"); });
    if (![block isKindOfClass:blockClass]) return NULL;
    // The layout is of the blocks' published ABI: the signature follows the size, and the two functions for blocks that
    // are copied and disposed of by them.
    struct Block { void *isa; int flags; int reserved; void *invoke; const void **descriptor; } *layout = (__bridge void *)block;
    enum { HasHelpers = 1 << 25, HasSignature = 1 << 30 };
    if (!(layout->flags & HasSignature)) return NULL;
    const char *encoding = layout->descriptor[layout->flags & HasHelpers ? 4 : 2];
    JSCMethod *method = encoding ? [[JSCMethod alloc] initWithEncoding:@(encoding) implicit:1] : nil;
    if (!method) return NULL;
    method->_target = [block copy];
    return [self functionFor:method];
}

/// Puts what the class's own protocols export on its prototype, or its constructor for the class's methods.
- (void)exportMethodsOf:(Class)class to:(JSObjectRef)object isInstance:(BOOL)isInstance {
    for (Protocol *protocol in ExportedProtocols(class)) {
        NSMutableSet<NSString *> *accessors = [NSMutableSet set];
        unsigned count = 0;
        objc_property_t *properties = isInstance ? protocol_copyPropertyList(protocol, &count) : NULL;
        for (unsigned i = 0; i < count; i++) [self exportProperty:properties[i] of:class to:object accessors:accessors];
        free(properties);

        NSMutableDictionary<NSString *, NSString *> *names = [NSMutableDictionary dictionary];
        EachMethod(protocol, NO, isInstance, ^(NSString *selector, struct objc_method_description description) {
            NSArray<NSString *> *renaming = JSCRenaming(selector);
            if (renaming) names[renaming[0]] = renaming[1];
        });
        EachMethod(protocol, YES, isInstance, ^(NSString *selector, struct objc_method_description description) {
            if ([accessors containsObject:selector] || (isInstance && JSCIsInitializer(selector))) return;
            JSCMethod *method = [[JSCMethod alloc] initWithEncoding:EncodingOf(protocol, description, YES, isInstance) implicit:2];
            if (!method) return;
            method->_selector = description.name;
            method->_class = isInstance ? class : nil;
            method->_target = isInstance ? nil : class;
            method->_returnsOwned = JSCReturnsOwned(selector);
            [self set:names[selector] ?: JSCExportedName(selector) of:object to:[self functionFor:method]];
        });
    }
}

- (void)exportProperty:(objc_property_t)property of:(Class)class to:(JSObjectRef)object accessors:(NSMutableSet<NSString *> *)accessors {
    NSString *name = @(property_getName(property));
    NSString *(^attribute)(const char *) = ^NSString *(const char *key) {
        char *value = property_copyAttributeValue(property, key);
        NSString *text = value ? @(value) : nil;
        free(value);
        return text;
    };
    NSString *type = attribute("T"), *getter = attribute("G") ?: name, *setter = nil;
    if (!attribute("R")) {
        setter = attribute("S") ?: [NSString stringWithFormat:@"set%@%@:", [name substringToIndex:1].uppercaseString, [name substringFromIndex:1]];
    }
    [accessors addObject:getter];
    if (setter) [accessors addObject:setter];
    JSValueRef (^function)(NSString *, NSString *) = ^JSValueRef(NSString *selector, NSString *encoding) {
        JSCMethod *method = selector ? [[JSCMethod alloc] initWithEncoding:encoding implicit:2] : nil;
        if (!method) return NULL;
        method->_selector = NSSelectorFromString(selector);
        method->_class = class;
        method->_returnsOwned = JSCReturnsOwned(selector);
        return [self functionFor:method];
    };
    JSValueRef get = function(getter, [type stringByAppendingString:@"@:"]), set = function(setter, [@"v@:" stringByAppendingString:type]);
    if (!get || !_defineProperty) return;
    JSObjectRef descriptor = JSObjectMake(_ref, NULL, NULL);
    [self set:@"get" of:descriptor to:get];
    if (set) [self set:@"set" of:descriptor to:set];
    [self set:@"configurable" of:descriptor to:JSValueMakeBoolean(_ref, true)];
    JSValueRef arguments[] = {object, JSCMakeString(_ref, name), descriptor};
    JSObjectCallAsFunction(_ref, _defineProperty, NULL, 3, arguments, NULL);
}

- (JSCClassInfo *)infoOf:(Class)class {
    JSCClassInfo *info = [_classes objectForKey:class];
    if (info) return info;
    Class superclass = class_getSuperclass(class);
    if (superclass && class_getName(class)[0] == '_') {
        // A class behind another, as of a class cluster, is that one.
        return [self infoOf:superclass];
    }
    info = [JSCClassInfo new];
    if (!superclass) {
        // The root class is JavaScript's own.
        info->_constructor = [self keep:JSCGetProperty(_ref, JSContextGetGlobalObject(_ref), @"Object")];
        info->_prototype = [self keep:JSObjectGetPrototype(_ref, JSObjectMake(_ref, NULL, NULL))];
        [_classes setObject:info forKey:class];
        return info;
    }
    JSCClassInfo *parent = [self infoOf:superclass];
    const char *name = class_getName(class);
    info->_wrapperClass = MakeClass(name, WrapperClass(), NO, NO);
    info->_prototype = [self keep:JSObjectMake(_ref, NULL, NULL)];
    JSObjectSetPrototype(_ref, info->_prototype, parent->_prototype);

    NSUInteger initializers = OwnInitializers(class).count;
    if (initializers > 1) NSLog(@"JavaScriptCore: %s exports %lu initializers, and only the first is used", name, (unsigned long)initializers);
    BOOL isCallable = InitializerOf(class) != nil;
    NSString *constructorName = isCallable ? @(name) : [@(name) stringByAppendingString:@"Constructor"];
    JSClassRef constructorClass = MakeClass(constructorName.UTF8String, ConstructorClass(), isCallable, NO);
    info->_constructor = [self keep:MakeHolder(_ref, constructorClass, class)];
    JSClassRelease(constructorClass);
    if (isCallable && _functionPrototype) JSObjectSetPrototype(_ref, info->_constructor, _functionPrototype);
    [self set:@"prototype" of:info->_constructor to:info->_prototype];
    [self set:@"constructor" of:info->_prototype to:info->_constructor];
    [_classes setObject:info forKey:class];
    [self exportMethodsOf:class to:info->_prototype isInstance:YES];
    [self exportMethodsOf:class to:info->_constructor isInstance:NO];
    return info;
}

- (JSObjectRef)wrapperForObject:(id)object {
    JSCReleaseCollected();
    @synchronized(self) {
        if (object_isClass(object)) return [self infoOf:object]->_constructor;
        void *key = (__bridge void *)object;
        JSObjectRef reference = NSMapGet(_wrappers, key);
        JSObjectRef wrapper = reference ? [self targetOfWeakReference:reference] : NULL;
        if (wrapper) return wrapper;
        if (reference) JSValueUnprotect(_ref, reference);
        NSMapRemove(_wrappers, key);
        [self sweep];
        JSCClassInfo *info = [self infoOf:object_getClass(object)];
        wrapper = MakeHolder(_ref, info->_wrapperClass ?: WrapperClass(), object);
        JSObjectSetPrototype(_ref, wrapper, info->_prototype);
        reference = [self newWeakReferenceTo:wrapper];
        if (reference) NSMapInsert(_wrappers, key, reference);
        return wrapper;
    }
}
@end
