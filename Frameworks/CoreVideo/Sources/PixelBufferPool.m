// CVPixelBufferPool: buffers that use the same memory one after the other.
#import "Internal.h"

@implementation CVXPool {
    os_unfair_lock _lock;
    CVXShelf *_shelf;
    size_t _width, _height;
    OSType _code;
}

- (CFTypeID)_cfTypeID { return CVPixelBufferPoolGetTypeID(); }

- (instancetype)initWithAttributes:(NSDictionary *)attributes bufferAttributes:(NSDictionary *)bufferAttributes {
    NSNumber *width = bufferAttributes[(id)kCVPixelBufferWidthKey], *height = bufferAttributes[(id)kCVPixelBufferHeightKey];
    NSNumber *code = [CVXRules formatInAttributes:bufferAttributes];
    if (![width isKindOfClass:NSNumber.class] || ![height isKindOfClass:NSNumber.class] || width.integerValue <= 0 || height.integerValue <= 0 || !code)
        return nil;
    if ((self = [super init])) {
        _lock = OS_UNFAIR_LOCK_INIT;
        _shelf = [[CVXShelf alloc] initWithAttributes:attributes];
        _attributes = [attributes copy];
        _bufferAttributes = [bufferAttributes copy];
        _width = width.unsignedLongValue;
        _height = height.unsignedLongValue;
        _code = code.unsignedIntValue;
    }
    return self;
}

- (CVReturn)makeBuffer:(CVXPixelBuffer *__strong *)out threshold:(NSInteger)threshold {
    os_unfair_lock_lock(&_lock);
    BOOL isAllowed = [_shelf takeWithThreshold:threshold];
    CVXMemory *memory = nil;
    if (isAllowed) memory = [_shelf memoryPassing:^BOOL(CVXMemory *free) {
        // Another program may still show a picture that was in the surface.
        return !free.surface || !IOSurfaceIsInUse(free.surface);
    }];
    os_unfair_lock_unlock(&_lock);
    if (!isAllowed) return kCVReturnWouldExceedAllocationThreshold;
    if (!memory) {
        CVReturn result = CVXCreatePixelBuffer(_width, _height, _code, _bufferAttributes, &memory);
        if (result != kCVReturnSuccess) {
            os_unfair_lock_lock(&_lock);
            [_shelf giveBack:nil];
            os_unfair_lock_unlock(&_lock);
            return result;
        }
    }
    CVXPixelBuffer *buffer = [[CVXPixelBuffer alloc] initWithMemory:memory attributes:_bufferAttributes pool:self];
    // QUIRK: the attachments that the attributes name are those of a pool's buffers, but not of one that is created alone. Observed on
    // macOS 27.0; testPools pins it.
    NSDictionary *shared = _bufferAttributes[(id)kCVBufferPropagatedAttachmentsKey], *own = _bufferAttributes[(id)kCVBufferNonPropagatedAttachmentsKey];
    if ([shared isKindOfClass:NSDictionary.class]) [buffer setAttachments:shared mode:kCVAttachmentMode_ShouldPropagate];
    if ([own isKindOfClass:NSDictionary.class]) [buffer setAttachments:own mode:kCVAttachmentMode_ShouldNotPropagate];
    *out = buffer;
    return kCVReturnSuccess;
}

- (void)takeBack:(CVXMemory *)memory {
    os_unfair_lock_lock(&_lock);
    [_shelf giveBack:memory];
    os_unfair_lock_unlock(&_lock);
}

- (void)flush:(BOOL)all {
    os_unfair_lock_lock(&_lock);
    if (all) [_shelf removeAll];
    else [_shelf removeAged];
    os_unfair_lock_unlock(&_lock);
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<CVPixelBufferPool %p poolAttributes=%@ pixelBufferAttributes=%@ inUse=%ld free=%ld>", self, _attributes,
                                      _bufferAttributes, (long)_shelf.inUse, (long)_shelf.freeCount];
}
@end

NS_RETURNS_RETAINED static CVXPool *Pool(CVPixelBufferPoolRef pool) { return CVXObject(pool, CVXPool.class); }

CFTypeID CVPixelBufferPoolGetTypeID(void) {
    static CFTypeID type;
    return CVXType("CVPixelBufferPool", &type);
}
CVPixelBufferPoolRef CVPixelBufferPoolRetain(CVPixelBufferPoolRef pool) { return pool ? (CVPixelBufferPoolRef)CFRetain(pool) : NULL; }

void CVPixelBufferPoolRelease(CVPixelBufferPoolRef pool) {
    if (pool) CFRelease(pool);
}

CVReturn CVPixelBufferPoolCreate(CFAllocatorRef allocator, CFDictionaryRef attributes, CFDictionaryRef bufferAttributes, CVPixelBufferPoolRef *out) {
    if (!out) return kCVReturnInvalidArgument;
    CVXPool *pool = [[CVXPool alloc] initWithAttributes:(__bridge NSDictionary *)attributes bufferAttributes:(__bridge NSDictionary *)bufferAttributes];
    *out = (CVPixelBufferPoolRef)CFBridgingRetain(pool);
    return pool ? kCVReturnSuccess : kCVReturnInvalidPixelBufferAttributes;
}

CFDictionaryRef CVPixelBufferPoolGetAttributes(CVPixelBufferPoolRef pool) { return (__bridge CFDictionaryRef)Pool(pool).attributes; }
CFDictionaryRef CVPixelBufferPoolGetPixelBufferAttributes(CVPixelBufferPoolRef pool) { return (__bridge CFDictionaryRef)Pool(pool).bufferAttributes; }

CVReturn CVPixelBufferPoolCreatePixelBuffer(CFAllocatorRef allocator, CVPixelBufferPoolRef pool, CVPixelBufferRef *out) {
    return CVPixelBufferPoolCreatePixelBufferWithAuxAttributes(allocator, pool, NULL, out);
}

CVReturn CVPixelBufferPoolCreatePixelBufferWithAuxAttributes(CFAllocatorRef allocator, CVPixelBufferPoolRef pool, CFDictionaryRef auxiliary,
                                                             CVPixelBufferRef *out) {
    CVXPool *object = Pool(pool);
    if (!object || !out) return kCVReturnInvalidArgument;
    *out = NULL;
    NSNumber *threshold = ((__bridge NSDictionary *)auxiliary)[(id)kCVPixelBufferPoolAllocationThresholdKey];
    CVXPixelBuffer *buffer = nil;
    CVReturn result = [object makeBuffer:&buffer threshold:[threshold isKindOfClass:NSNumber.class] ? MAX(threshold.integerValue, 0) : -1];
    *out = (CVPixelBufferRef)CFBridgingRetain(buffer);
    return result;
}

void CVPixelBufferPoolFlush(CVPixelBufferPoolRef pool, CVPixelBufferPoolFlushFlags options) {
    [Pool(pool) flush:(options & kCVPixelBufferPoolFlushExcessBuffers) != 0];
}
