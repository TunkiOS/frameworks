#import "Internal.h"

/// The contexts by their references, which don't keep them.
static NSMapTable *contexts;

@interface JSValue (Making)
- (instancetype)initWithRef:(JSValueRef)ref context:(JSContext *)context;
@end

@implementation JSContext {
    JSGlobalContextRef _ref;
    JSVirtualMachine *_virtualMachine;
    JSCWrappers *_wrappers;
    void (^_exceptionHandler)(JSContext *, JSValue *);
    /// Protected. It isn't a JSValue, which would keep this context.
    JSValueRef _exception;
    NSMapTable *_values;
}

/// Takes the reference as its own.
- (instancetype)initWithOwnedRef:(JSGlobalContextRef)ref virtualMachine:(JSVirtualMachine *)virtualMachine {
    if (!ref || !(self = [super init])) return nil;
    _ref = ref;
    _virtualMachine = virtualMachine;
    _values = [NSMapTable mapTableWithKeyOptions:NSPointerFunctionsOpaqueMemory | NSPointerFunctionsOpaquePersonality valueOptions:NSPointerFunctionsWeakMemory];
    _exceptionHandler = ^(JSContext *context, JSValue *exception) { context.exception = exception; };
    _wrappers = [[JSCWrappers alloc] initWithContext:self];
    @synchronized(JSContext.class) {
        if (!contexts) contexts = [NSMapTable mapTableWithKeyOptions:NSPointerFunctionsOpaqueMemory | NSPointerFunctionsOpaquePersonality valueOptions:NSPointerFunctionsWeakMemory];
        NSMapInsert(contexts, ref, (__bridge void *)self);
    }
    return self;
}

- (instancetype)init { return [self initWithVirtualMachine:[JSVirtualMachine new]]; }

- (instancetype)initWithVirtualMachine:(JSVirtualMachine *)virtualMachine {
    JSContextGroupRef group = virtualMachine.group;
    return [self initWithOwnedRef:group ? JSGlobalContextCreateInGroup(group, NULL) : NULL virtualMachine:virtualMachine];
}

+ (JSContext *)contextWithJSGlobalContextRef:(JSGlobalContextRef)ref {
    if (!ref) return nil;
    @synchronized(JSContext.class) {
        JSContext *context = contexts ? (__bridge id)NSMapGet(contexts, ref) : nil;
        if (context) return context;
        return [[self alloc] initWithOwnedRef:JSGlobalContextRetain(ref) virtualMachine:[JSVirtualMachine virtualMachineWithGroup:JSContextGetGroup(ref)]];
    }
}

- (void)dealloc {
    if (!_ref) return;
    @synchronized(JSContext.class) {
        if (!NSMapGet(contexts, _ref)) NSMapRemove(contexts, _ref);
    }
    if (_exception) JSValueUnprotect(_ref, _exception);
    [_wrappers invalidate];
    JSGlobalContextRelease(_ref);
    JSCReleaseCollected();
}

- (JSGlobalContextRef)JSGlobalContextRef { return _ref; }
- (JSVirtualMachine *)virtualMachine { return _virtualMachine; }
- (JSCWrappers *)wrappers { return _wrappers; }

- (NSString *)name {
    JSStringRef name = JSGlobalContextCopyName(_ref);
    if (!name) return nil;
    NSString *string = CFBridgingRelease(JSStringCopyCFString(NULL, name));
    JSStringRelease(name);
    return string;
}

- (void)setName:(NSString *)value {
    JSStringRef name = value ? JSStringCreateWithCFString((__bridge CFStringRef)value) : NULL;
    JSGlobalContextSetName(_ref, name);
    if (name) JSStringRelease(name);
}

- (BOOL)isInspectable { return JSGlobalContextIsInspectable(_ref); }
- (void)setInspectable:(BOOL)value { JSGlobalContextSetInspectable(_ref, value); }

// MARK: Values

- (JSValue *)valueWithRef:(JSValueRef)ref {
    if (!ref) return nil;
    @synchronized(_values) {
        JSValue *value = (__bridge id)NSMapGet(_values, ref);
        if (value) return value;
        value = [[JSValue alloc] initWithRef:ref context:self];
        NSMapInsert(_values, ref, (__bridge void *)value);
        return value;
    }
}

- (void)forgetValueWithRef:(JSValueRef)ref {
    @synchronized(_values) {
        if (!NSMapGet(_values, ref)) NSMapRemove(_values, ref);
    }
}

- (JSValue *)globalObject { return [self valueWithRef:JSContextGetGlobalObject(_ref)]; }
- (JSValue *)objectForKeyedSubscript:(id)key { return [self.globalObject objectForKeyedSubscript:key]; }
- (void)setObject:(id)object forKeyedSubscript:(NSObject<NSCopying> *)key { [self.globalObject setObject:object forKeyedSubscript:key]; }

- (JSValue *)evaluateScript:(NSString *)script { return [self evaluateScript:script withSourceURL:nil]; }

- (JSValue *)evaluateScript:(NSString *)script withSourceURL:(NSURL *)sourceURL {
    JSCReleaseCollected();
    JSStringRef source = JSStringCreateWithCFString((__bridge CFStringRef)(script ?: @""));
    JSStringRef address = sourceURL ? JSStringCreateWithCFString((__bridge CFStringRef)sourceURL.absoluteString) : NULL;
    JSValueRef exception = NULL;
    JSValueRef result = JSEvaluateScript(_ref, source, NULL, address, 1, &exception);
    JSStringRelease(source);
    if (address) JSStringRelease(address);
    if ([self handle:exception] || !result) result = JSValueMakeUndefined(_ref);
    return [self valueWithRef:result];
}

// MARK: Exceptions

- (JSValue *)exception { return [self valueWithRef:_exception]; }

- (void)setException:(JSValue *)value {
    JSValueRef old = _exception;
    _exception = value ? JSCValueFromObject(self, value) : NULL;
    if (_exception) JSValueProtect(_ref, _exception);
    if (old) JSValueUnprotect(_ref, old);
}

- (void (^)(JSContext *, JSValue *))exceptionHandler { return _exceptionHandler; }
- (void)setExceptionHandler:(void (^)(JSContext *, JSValue *))value { _exceptionHandler = [value copy]; }

- (BOOL)handle:(JSValueRef)exception {
    if (!exception) return NO;
    JSValue *value = [self valueWithRef:exception];
    // Without a handler it is left where the first one puts it.
    if (_exceptionHandler) _exceptionHandler(self, value);
    else self.exception = value;
    return YES;
}

// MARK: Calls from JavaScript

- (JSValueRef)callWithFrame:(JSCFrame *)frame exception:(JSValueRef *)exception body:(JSValueRef (^)(JSValueRef *))body {
    JSValue *before = self.exception;
    self.exception = nil;
    JSValueRef thrown = NULL, result = body(&thrown);
    if (!thrown && _exception) thrown = _exception;
    if (thrown && exception) *exception = thrown;
    self.exception = before;
    return thrown ? JSValueMakeUndefined(_ref) : result;
}

+ (JSContext *)currentContext {
    JSCFrame *frame = JSCCurrentFrame();
    return frame ? frame->context : nil;
}

+ (JSValue *)currentCallee {
    JSCFrame *frame = JSCCurrentFrame();
    return frame ? [frame->context valueWithRef:frame->callee] : nil;
}

+ (JSValue *)currentThis {
    JSCFrame *frame = JSCCurrentFrame();
    if (!frame) return nil;
    return [frame->context valueWithRef:frame->thisObject ?: JSValueMakeUndefined(frame->context.JSGlobalContextRef)];
}

+ (NSArray *)currentArguments {
    JSCFrame *frame = JSCCurrentFrame();
    if (!frame) return nil;
    NSMutableArray *arguments = [NSMutableArray array];
    for (size_t i = 0; i < frame->count; i++) [arguments addObject:[frame->context valueWithRef:frame->arguments[i]]];
    return arguments;
}
@end
