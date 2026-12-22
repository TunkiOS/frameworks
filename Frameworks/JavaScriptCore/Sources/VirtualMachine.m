#import "Internal.h"
#import <objc/runtime.h>

static NSMapTable *machines;

/// Stops keeping a managed value when the owner it was kept for goes.
HIDDEN @interface JSCOwnership : NSObject {
@public
    NSMapTable<JSManagedValue *, NSNumber *> *_values;
}
@end
@implementation JSCOwnership
- (void)dealloc {
    for (JSManagedValue *value in _values) {
        for (NSUInteger count = [_values objectForKey:value].unsignedIntegerValue; count; count--) [value stopKeeping];
    }
}
@end

@implementation JSVirtualMachine {
    JSContextGroupRef _group;
}

/// Takes the group as its own.
- (instancetype)initWithOwnedGroup:(JSContextGroupRef)group {
    if (!group) return nil;
    if ((self = [super init])) {
        _group = group;
        @synchronized(JSVirtualMachine.class) {
            if (!machines) machines = [NSMapTable mapTableWithKeyOptions:NSPointerFunctionsOpaqueMemory | NSPointerFunctionsOpaquePersonality valueOptions:NSPointerFunctionsWeakMemory];
            NSMapInsert(machines, group, (__bridge void *)self);
        }
    }
    return self;
}

- (instancetype)init { return [self initWithOwnedGroup:JSContextGroupCreate()]; }

+ (JSVirtualMachine *)virtualMachineWithGroup:(JSContextGroupRef)group {
    @synchronized(JSVirtualMachine.class) {
        JSVirtualMachine *machine = machines ? (__bridge id)NSMapGet(machines, group) : nil;
        return machine ?: [[self alloc] initWithOwnedGroup:JSContextGroupRetain(group)];
    }
}

- (void)dealloc {
    if (!_group) return;
    @synchronized(JSVirtualMachine.class) {
        // Another may have been made for the group while this one went.
        if (!NSMapGet(machines, _group)) NSMapRemove(machines, _group);
    }
    JSContextGroupRelease(_group);
    JSCReleaseCollected();
}

- (JSContextGroupRef)group { return _group; }

static const char ownershipKey;

- (void)addManagedReference:(id)object withOwner:(id)owner {
    if (![object isKindOfClass:JSManagedValue.class] || !owner) return;
    @synchronized(self) {
        JSCOwnership *ownership = objc_getAssociatedObject(owner, &ownershipKey);
        if (!ownership) {
            ownership = [JSCOwnership new];
            ownership->_values = [NSMapTable mapTableWithKeyOptions:NSPointerFunctionsWeakMemory | NSPointerFunctionsObjectPointerPersonality valueOptions:NSPointerFunctionsStrongMemory];
            objc_setAssociatedObject(owner, &ownershipKey, ownership, OBJC_ASSOCIATION_RETAIN);
        }
        [ownership->_values setObject:@([ownership->_values objectForKey:object].unsignedIntegerValue + 1) forKey:object];
        [object keep];
    }
}

- (void)removeManagedReference:(id)object withOwner:(id)owner {
    if (![object isKindOfClass:JSManagedValue.class] || !owner) return;
    @synchronized(self) {
        JSCOwnership *ownership = objc_getAssociatedObject(owner, &ownershipKey);
        NSUInteger count = [ownership->_values objectForKey:object].unsignedIntegerValue;
        if (!count) return;
        if (count == 1) [ownership->_values removeObjectForKey:object];
        else [ownership->_values setObject:@(count - 1) forKey:object];
        [object stopKeeping];
    }
}
@end

@implementation JSManagedValue {
    __weak JSContext *_context;
    /// A value that isn't an object, which needn't be weak and is protected, or a weak reference, or NULL.
    JSValueRef _value;
    JSObjectRef _reference;
    /// The object while it is kept, protected.
    JSObjectRef _kept;
    NSUInteger _keepers;
}

+ (JSManagedValue *)managedValueWithValue:(JSValue *)value { return [[self alloc] initWithValue:value]; }

+ (JSManagedValue *)managedValueWithValue:(JSValue *)value andOwner:(id)owner {
    JSManagedValue *managed = [[self alloc] initWithValue:value];
    [value.context.virtualMachine addManagedReference:managed withOwner:owner];
    return managed;
}

- (instancetype)init { return [self initWithValue:nil]; }

- (instancetype)initWithValue:(JSValue *)value {
    if (!(self = [super init]) || !value) return self;
    _context = value.context;
    JSContextRef ref = value.context.JSGlobalContextRef;
    if (JSValueIsObject(ref, value.JSValueRef)) _reference = [value.context.wrappers newWeakReferenceTo:JSValueToObject(ref, value.JSValueRef, NULL)];
    if (!_reference) {
        _value = value.JSValueRef;
        JSValueProtect(ref, _value);
    }
    return self;
}

- (void)dealloc {
    // With the context, its values went too.
    JSContext *context = _context;
    if (!context) return;
    if (_value) JSValueUnprotect(context.JSGlobalContextRef, _value);
    if (_reference) JSValueUnprotect(context.JSGlobalContextRef, _reference);
    if (_kept) JSValueUnprotect(context.JSGlobalContextRef, _kept);
}

- (JSValue *)value {
    JSContext *context = _context;
    if (!context) return nil;
    return [context valueWithRef:_value ?: _reference ? [context.wrappers targetOfWeakReference:_reference] : NULL];
}

- (void)keep {
    @synchronized(self) {
        JSContext *context = _context;
        if (_keepers++ || !context || !_reference) return;
        _kept = [context.wrappers targetOfWeakReference:_reference];
        if (_kept) JSValueProtect(context.JSGlobalContextRef, _kept);
    }
}

- (void)stopKeeping {
    @synchronized(self) {
        if (--_keepers || !_kept) return;
        JSContext *context = _context;
        if (context) JSValueUnprotect(context.JSGlobalContextRef, _kept);
        _kept = NULL;
    }
}
@end
