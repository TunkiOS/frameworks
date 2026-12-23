// The devices of the platform library, and what all of their objects have in common.
#import "Objects.h"
#include <dlfcn.h>

#pragma mark Failures

void MetalLog(id object, SEL selector, NSString *problem) {
    static NSMutableSet *said;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ said = [NSMutableSet set]; });
    NSString *line = [NSString stringWithFormat:@"Metal: -[%@ %@]: %@", [object class], NSStringFromSelector(selector), problem];
    @synchronized (said) {
        // The same thing tends to go wrong in every frame.
        if ([said containsObject:line] || said.count > 1000) return;
        [said addObject:line];
    }
    NSLog(@"%@", line);
}

NSString *MetalText(const TKPMetalOperations *operations, char *message) {
    if (!message) return @"The platform library cannot do this.";
    NSString *text = @(message);
    operations->string_free(message);
    return text ?: @"Unknown error";
}

void MetalReport(id object, SEL selector, const TKPMetalOperations *operations, char *message, BOOL isKnown) {
    MetalLog(object, selector, isKnown && !message ? @"failed" : MetalText(operations, message));
}

NSError *MetalError(NSErrorDomain domain, NSInteger code, NSString *text) {
    return [NSError errorWithDomain:domain code:code userInfo:@{NSLocalizedDescriptionKey: text}];
}

#pragma mark Objects

@implementation MetalObject
- (instancetype)initWithDevice:(MetalDevice *)device handle:(TKPMetal_handle)handle release:(void (*)(TKPMetal_handle))release {
    if (!(self = [super init])) return nil;
    _device = (MetalDevice<MTLDevice> *)device;
    _operations = device ? device->_operations : NULL;
    _handle = handle;
    _release = release;
    return self;
}
- (void)dealloc {
    if (_handle && _release) _release(_handle);
}

/// The methods of the class's protocols that it doesn't have.
- (NSMethodSignature *)methodSignatureForSelector:(SEL)selector {
    NSMethodSignature *signature = [super methodSignatureForSelector:selector];
    for (Class class = [self class]; !signature && class && class != MetalObject.class; class = class_getSuperclass(class)) {
        unsigned count = 0;
        Protocol *__unsafe_unretained *protocols = class_copyProtocolList(class, &count);
        for (unsigned index = 0; index < count && !signature; index++) {
            struct objc_method_description method = protocol_getMethodDescription(protocols[index], selector, YES, YES);
            if (method.types) signature = [NSMethodSignature signatureWithObjCTypes:method.types];
        }
        free(protocols);
    }
    return signature;
}
- (void)forwardInvocation:(NSInvocation *)invocation {
    MetalLog(self, invocation.selector, @"not available");
    NSMethodSignature *signature = invocation.methodSignature;
    if (signature.methodReturnLength) [invocation setReturnValue:[NSMutableData dataWithLength:signature.methodReturnLength].mutableBytes];
    if (![NSStringFromSelector(invocation.selector) hasSuffix:@"rror:"]) return;
    NSError *__autoreleasing *error = NULL;
    [invocation getArgument:&error atIndex:signature.numberOfArguments - 1];
    if (error) *error = MetalError(MTLDeviceErrorDomain, MTLDeviceErrorNotSupported, @"This device does not support the feature.");
}
- (NSString *)description {
    NSString *label = self.label;
    return label ? [NSString stringWithFormat:@"%@ label = %@", super.description, label] : super.description;
}
@end

TKPMetal_handle MetalHandle(id object, Class class) {
    return [object isKindOfClass:class] ? ((MetalObject *)object)->_handle : NULL;
}

#pragma mark Devices

/// The platform library that TKP_PLATFORM_LIBRARY names, or the default.
static const TKPMetalInterface *Platform(void) {
    const char *path = getenv("TKP_PLATFORM_LIBRARY");
    void *library = dlopen(path ?: "libTunkiPlatform.dylib", RTLD_NOW | RTLD_LOCAL);
    TKPGetInterfaceFunction getInterface = library ? (TKPGetInterfaceFunction)dlsym(library, "TKPGetInterface") : NULL;
    const TKPInterface *table = getInterface ? getInterface(kTKPVersion) : NULL;
    if (!table || !table->extension) return NULL;
    const TKPMetalInterface *metal = table->extension(kTKPMetalExtension, kTKPMetalVersion);
    return metal && metal->size >= sizeof *metal && metal->openDevice ? metal : NULL;
}

/// The devices, which a program has one object each for as long as it runs. The default is first.
static NSArray<id<MTLDevice>> *Devices(void) {
    static NSArray *devices;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSMutableArray *found = [NSMutableArray array];
        const TKPMetalInterface *platform = Platform();
        TKPMetalDevice device = {0};
        while (platform && found.count < 16 && platform->openDevice(found.count, &device) == kTKPStatusSuccess && device.operations && device.handle) {
            MetalDevice *object = [MetalDevice alloc];
            object->_operations = device.operations;
            [found addObject:[object initWithDevice:nil handle:device.handle release:device.operations->device_release]];
            device = (TKPMetalDevice){0};
        }
        devices = [found copy];
    });
    return devices;
}

id<MTLDevice> MTLCreateSystemDefaultDevice(void) { return Devices().firstObject; }
NSArray<id<MTLDevice>> *MTLCopyAllDevices(void) { return Devices(); }

// Devices don't come and go, so the handler is never called.
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
NSArray<id<MTLDevice>> *MTLCopyAllDevicesWithObserver(id<NSObject> *observer, MTLDeviceNotificationHandler handler) {
    if (observer) *observer = [NSObject new];
    return Devices();
}
void MTLRemoveDeviceObserver(id<NSObject> observer) {}
#endif

#pragma mark Compressed files

// Files that Metal compresses are not written.
size_t MTLIOCompressionContextDefaultChunkSize(void) { return 64 * 1024; }
MTLIOCompressionContext MTLIOCreateCompressionContext(const char *path, MTLIOCompressionMethod type, size_t chunkSize) { return NULL; }
void MTLIOCompressionContextAppendData(MTLIOCompressionContext context, const void *data, size_t size) {}
MTLIOCompressionStatus MTLIOFlushAndDestroyCompressionContext(MTLIOCompressionContext context) { return MTLIOCompressionStatusError; }

#pragma mark What the machine is certified for

@implementation NSProcessInfo (NSDeviceCertification)
// Apple certifies devices, and this may be any.
- (BOOL)isDeviceCertifiedFor:(NSDeviceCertification)performanceTier { return NO; }
- (BOOL)hasPerformanceProfile:(NSProcessPerformanceProfile)performanceProfile { return NO; }
@end
