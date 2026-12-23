// The memory of surfaces. A few pages before the surface's own tell what it is, so that another program that gets the memory,
// by a port or an XPC object, finds the same surface. The seed, the number of uses and the purgeable state are kept there too.
#import "Internal.h"
#import <mach/mach.h>
#import <stdatomic.h>

/// The start of the memory.
typedef struct {
    uint64_t magic;
    /// The bytes of everything, and those before the surface.
    uint64_t total, head;
    /// Tells surfaces of two programs apart that have the same number.
    uuid_t token;
    uint32_t number;
    /// The bytes of the properties, a property list that follows.
    uint32_t described;
    _Atomic uint32_t seed;
    _Atomic int32_t uses;
    _Atomic uint32_t purgeable;
} Head;

static const uint64_t Magic = 0x3165636166727553; // "Surface1"
static NSString *const CreationKey = @"CreationProperties";
static NSString *const NameKey = @"IOSurfaceName";

@implementation IOSFXSurface {
    Head *_head;
    uint8_t *_base;
    mach_port_t _entry;
    IOSFXLocks *_locks;
    NSMutableDictionary<NSString *, id> *_values;
    int32_t _uses;
}

/// The surfaces of this program by number, as long as something uses them. Lock it to use it.
static NSMapTable<NSNumber *, IOSFXSurface *> *Known(void) {
    static NSMapTable *table;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ table = [NSMapTable strongToWeakObjectsMapTable]; });
    return table;
}

static vm_size_t RoundUp(vm_size_t size) { return (size + vm_page_size - 1) / vm_page_size * vm_page_size; }

/// The surface that some memory has, which it then owns. The memory isn't mapped any more if there is none, or if it is known already.
+ (instancetype)surfaceInMemory:(Head *)head size:(vm_size_t)size entry:(mach_port_t)entry properties:(NSDictionary *)properties {
    NSMapTable *known = Known();
    @synchronized(known) {
        IOSFXSurface *surface = [known objectForKey:@(head->number)];
        if (surface && !uuid_compare(surface->_head->token, head->token)) {
            vm_deallocate(mach_task_self(), (vm_address_t)head, size);
            if (entry) mach_port_deallocate(mach_task_self(), entry);
            return surface;
        }
        surface = [self new];
        surface->_head = head, surface->_entry = entry;
        surface->_layout = [[IOSFXLayout alloc] initWithProperties:properties pageSize:vm_page_size];
        // Another program wrote this, so it is believed only if it fits.
        if (!surface->_layout || head->total != size || head->head >= size || RoundUp(surface->_layout.allocationSize) > size - head->head) return nil;
        surface->_base = (uint8_t *)head + head->head;
        surface->_locks = [IOSFXLocks new];
        surface->_values = [@{CreationKey: properties, NameKey: properties[NameKey] ?: @"", @"HorizontalDisparityAdjustment": @0} mutableCopy];
        [known setObject:surface forKey:@(head->number)];
        return surface;
    }
}

- (void)dealloc {
    if (!_head) return;
    if (_uses && _head->total) atomic_fetch_sub(&_head->uses, _uses);
    vm_deallocate(mach_task_self(), (vm_address_t)_head, _head->total);
    if (_entry) mach_port_deallocate(mach_task_self(), _entry);
}

+ (instancetype)surfaceWithProperties:(NSDictionary *)given {
    NSMutableDictionary *properties = [given mutableCopy];
    if (!properties[NameKey]) properties[NameKey] = @(getprogname() ?: "");
    if (!properties[(id)kIOSurfacePixelSizeCastingAllowed]) properties[(id)kIOSurfacePixelSizeCastingAllowed] = @YES;
    IOSFXLayout *layout = [[IOSFXLayout alloc] initWithProperties:properties pageSize:vm_page_size];
    if (!layout) return nil;
    // What isn't of a kind that a property list can have stays in this program.
    NSMutableDictionary *shared = [NSMutableDictionary dictionary];
    [properties enumerateKeysAndObjectsUsingBlock:^(NSString *key, id value, BOOL *stop) {
        if ([key isKindOfClass:NSString.class] && [NSPropertyListSerialization propertyList:value isValidForFormat:NSPropertyListBinaryFormat_v1_0]) shared[key] = value;
    }];
    NSData *description = [NSPropertyListSerialization dataWithPropertyList:shared format:NSPropertyListBinaryFormat_v1_0 options:0 error:nil];
    if (!description || description.length > UINT32_MAX) return nil;

    vm_size_t head = RoundUp(sizeof(Head) + description.length), size = head + RoundUp(layout.allocationSize);
    memory_object_size_t entrySize = size;
    mach_port_t entry = MACH_PORT_NULL;
    const vm_prot_t all = VM_PROT_READ | VM_PROT_WRITE;
    if (mach_make_memory_entry_64(mach_task_self(), &entrySize, 0, MAP_MEM_NAMED_CREATE | all, &entry, MACH_PORT_NULL)) return nil;
    vm_address_t address = 0;
    if (vm_map(mach_task_self(), &address, size, 0, VM_FLAGS_ANYWHERE, entry, 0, FALSE, all, all, VM_INHERIT_DEFAULT)) {
        mach_port_deallocate(mach_task_self(), entry);
        return nil;
    }
    static _Atomic uint32_t last;
    Head *start = (Head *)address;
    start->total = size, start->head = head;
    // The program's own number and a count, as there is nobody to ask for a number that is free everywhere.
    start->number = (uint32_t)getpid() << 16 | (atomic_fetch_add(&last, 1) + 1 & 0xffff);
    uuid_generate(start->token);
    start->described = (uint32_t)description.length;
    memcpy(start + 1, description.bytes, description.length);
    start->magic = Magic;
    return [self surfaceInMemory:start size:size entry:entry properties:properties];
}

/// The properties that memory tells, or nil if there is no surface in it. The size is of what can be read.
static NSDictionary *PropertiesIn(const Head *head, vm_size_t size) {
    if (size < sizeof(Head) || head->magic != Magic || head->described > size - sizeof(Head)) return nil;
    NSData *description = [NSData dataWithBytes:head + 1 length:head->described];
    id properties = [NSPropertyListSerialization propertyListWithData:description options:NSPropertyListImmutable format:NULL error:nil];
    return [properties isKindOfClass:NSDictionary.class] ? properties : nil;
}

+ (instancetype)surfaceForPort:(mach_port_t)port {
    if (!MACH_PORT_VALID(port)) return nil;
    const vm_prot_t all = VM_PROT_READ | VM_PROT_WRITE;
    vm_address_t first = 0, address = 0;
    if (vm_map(mach_task_self(), &first, vm_page_size, 0, VM_FLAGS_ANYWHERE, port, 0, FALSE, VM_PROT_READ, all, VM_INHERIT_NONE)) return nil;
    const Head *start = (const Head *)first;
    vm_size_t size = start->magic == Magic ? start->total : 0;
    vm_deallocate(mach_task_self(), first, vm_page_size);
    if (size < vm_page_size || vm_map(mach_task_self(), &address, size, 0, VM_FLAGS_ANYWHERE, port, 0, FALSE, all, all, VM_INHERIT_DEFAULT)) return nil;
    NSDictionary *properties = PropertiesIn((Head *)address, size);
    if (!properties || mach_port_mod_refs(mach_task_self(), port, MACH_PORT_RIGHT_SEND, 1)) {
        vm_deallocate(mach_task_self(), address, size);
        return nil;
    }
    return [self surfaceInMemory:(Head *)address size:size entry:port properties:properties];
}

+ (instancetype)surfaceForXPCObject:(xpc_object_t)object {
    if (xpc_get_type(object) != XPC_TYPE_SHMEM) return nil;
    void *region = NULL;
    vm_size_t size = xpc_shmem_map(object, &region);
    if (!size) return nil;
    NSDictionary *properties = PropertiesIn(region, size);
    if (!properties) {
        vm_deallocate(mach_task_self(), (vm_address_t)region, size);
        return nil;
    }
    return [self surfaceInMemory:region size:size entry:MACH_PORT_NULL properties:properties];
}

+ (instancetype)surfaceWithID:(IOSurfaceID)number {
    NSMapTable *known = Known();
    @synchronized(known) { return [known objectForKey:@(number)]; }
}

- (IOSurfaceID)number { return _head->number; }
- (uint8_t *)base { return _base; }
- (uint32_t)seed { return atomic_load(&_head->seed); }

- (mach_port_t)makePort {
    memory_object_size_t size = _head->total;
    mach_port_t port = MACH_PORT_NULL;
    const vm_prot_t all = VM_PROT_READ | VM_PROT_WRITE;
    // An entry for a part of another one, which here is all of it, is a port of its own.
    kern_return_t result = _entry ? mach_make_memory_entry_64(mach_task_self(), &size, 0, all, &port, _entry)
                                  : mach_make_memory_entry_64(mach_task_self(), &size, (memory_object_offset_t)_head, MAP_MEM_VM_SHARE | all, &port, MACH_PORT_NULL);
    return result ? MACH_PORT_NULL : port;
}

- (xpc_object_t)makeXPCObject { return xpc_shmem_create(_head, _head->total); }

- (kern_return_t)lock:(IOSurfaceLockOptions)options seed:(uint32_t *)seed {
    @synchronized(self) {
        if ([_locks lock:options]) atomic_fetch_add(&_head->seed, 1);
        if (seed) *seed = self.seed;
    }
    return kIOReturnSuccess;
}

- (kern_return_t)unlock:(IOSurfaceLockOptions)options seed:(uint32_t *)seed {
    @synchronized(self) {
        if (![_locks unlock:options]) return kIOReturnBadArgument;
        if (seed) *seed = self.seed;
    }
    return kIOReturnSuccess;
}

- (int32_t)localUseCount { @synchronized(self) { return _uses; } }
- (BOOL)inUse { return atomic_load(&_head->uses) > 0; }

- (void)use {
    @synchronized(self) { _uses++; }
    atomic_fetch_add(&_head->uses, 1);
}

- (void)endUse {
    @synchronized(self) {
        if (!_uses) return;
        _uses--;
    }
    atomic_fetch_sub(&_head->uses, 1);
}

- (kern_return_t)setPurgeable:(uint32_t)state old:(uint32_t *)old {
    if (state > kIOSurfacePurgeableKeepCurrent) {
        if (old) *old = 0;
        return kIOReturnBadArgument;
    }
    uint32_t before = state == kIOSurfacePurgeableKeepCurrent ? atomic_load(&_head->purgeable) : atomic_exchange(&_head->purgeable, state);
    if (old) *old = before;
    return kIOReturnSuccess;
}

- (id)valueForName:(NSString *)name { @synchronized(self) { return _values[name]; } }

- (void)setValue:(id)value forName:(NSString *)name {
    if ([name isEqual:CreationKey]) return;
    @synchronized(self) { _values[name] = value; }
}

- (void)addValues:(NSDictionary *)values {
    [values enumerateKeysAndObjectsUsingBlock:^(NSString *name, id value, BOOL *stop) { [self setValue:value forName:name]; }];
}

- (NSDictionary *)allValues { @synchronized(self) { return [_values copy]; } }

- (void)removeAllValues {
    // QUIRK: these three stay, with the name that was set last. Observed on macOS 27.0; testValues pins it.
    @synchronized(self) { _values = [[_values dictionaryWithValuesForKeys:@[CreationKey, NameKey, @"HorizontalDisparityAdjustment"]] mutableCopy]; }
}
@end
