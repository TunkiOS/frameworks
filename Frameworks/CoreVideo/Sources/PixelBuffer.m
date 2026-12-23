// CVPixelBuffer: pictures in memory.
#import "Internal.h"

@implementation CVXMemory {
    void *_allocation;
    CFAllocatorRef _allocator;
}

/// The properties of a surface with a layout.
static NSDictionary *SurfaceProperties(CVXLayout *layout, CVXFormat *format, size_t width, size_t height, NSDictionary *wishes) {
    NSMutableDictionary *properties = [@{(id)kIOSurfaceName: @"CoreVideo"} mutableCopy];
    if ([wishes isKindOfClass:NSDictionary.class]) [properties addEntriesFromDictionary:wishes];
    [properties addEntriesFromDictionary:@{
        (id)kIOSurfaceWidth: @(width),
        (id)kIOSurfaceHeight: @(height),
        (id)kIOSurfacePixelFormat: @(format.code),
        (id)kIOSurfaceAllocSize: @(layout.allocationSize),
        (id)kIOSurfaceBytesPerRow: @(layout.bytesPerRow),
    }];
    if (!layout.isPlanar) {
        properties[(id)kIOSurfaceBytesPerElement] = @([layout bytesPerBlockOfPlane:0]);
        properties[(id)kIOSurfaceElementWidth] = @([layout blockWidthOfPlane:0]);
        properties[(id)kIOSurfaceOffset] = @(layout.baseOffset);
        return properties;
    }
    NSMutableArray *planes = [NSMutableArray array];
    for (NSInteger plane = 0; plane < layout.planeCount; plane++) {
        [planes addObject:@{
            (id)kIOSurfacePlaneWidth: @([layout widthOfPlane:plane]),
            (id)kIOSurfacePlaneHeight: @([layout heightOfPlane:plane]),
            (id)kIOSurfacePlaneBytesPerRow: @([layout bytesPerRowOfPlane:plane]),
            (id)kIOSurfacePlaneOffset: @([layout offsetOfPlane:plane]),
            (id)kIOSurfacePlaneSize: @([layout bytesPerRowOfPlane:plane] * [layout heightOfPlane:plane]),
            (id)kIOSurfacePlaneBytesPerElement: @([layout bytesPerBlockOfPlane:plane]),
            (id)kIOSurfacePlaneElementWidth: @([layout blockWidthOfPlane:plane]),
        }];
    }
    properties[(id)kIOSurfacePlaneInfo] = planes;
    return properties;
}

+ (instancetype)memoryForLayout:(CVXLayout *)layout
                         format:(CVXFormat *)format
                          width:(size_t)width
                         height:(size_t)height
                     attributes:(NSDictionary *)attributes
                      allocator:(CFAllocatorRef)allocator {
    CVXMemory *memory = [CVXMemory new];
    memory->_layout = layout;
    memory->_format = format;
    memory->_width = width;
    memory->_height = height;
    if ([CVXRules attributesNeedSurface:attributes]) {
        NSDictionary *wishes = attributes[(id)kCVPixelBufferIOSurfacePropertiesKey];
        memory->_surface = IOSurfaceCreate((__bridge CFDictionaryRef)SurfaceProperties(layout, format, width, height, wishes));
        if (!memory->_surface) return nil;
        // The address of a surface without planes is that of its first pixel.
        memory->_start = (uint8_t *)IOSurfaceGetBaseAddress(memory->_surface) - layout.baseOffset;
        if (layout.isPlanar) {
            IOSurfaceLock(memory->_surface, 0, NULL);
            memcpy(memory->_start, layout.header.bytes, layout.header.length);
            IOSurfaceUnlock(memory->_surface, 0, NULL);
        }
        return memory;
    }
    // Large ones start with a page, as other code maps them.
    size_t alignment = layout.allocationSize < 0x4000 ? 64 : 0x4000, size = layout.allocationSize + alignment;
    if (allocator) {
        memory->_allocator = (CFAllocatorRef)CFRetain(allocator);
        memory->_allocation = CFAllocatorAllocate(allocator, size, 0);
        if (memory->_allocation) memset(memory->_allocation, 0, size);
    } else {
        memory->_allocation = calloc(1, size);
    }
    if (!memory->_allocation) return nil;
    memory->_start = (uint8_t *)(((uintptr_t)memory->_allocation + alignment - 1) / alignment * alignment);
    memcpy(memory->_start, layout.header.bytes, layout.header.length);
    return memory;
}

- (void)dealloc {
    if (_surface) CFRelease(_surface);
    if (!_allocator) free(_allocation);
    else {
        if (_allocation) CFAllocatorDeallocate(_allocator, _allocation);
        CFRelease(_allocator);
    }
}
@end

typedef struct {
    uint8_t *base;
    size_t width, height, bytesPerRow;
} Plane;

@implementation CVXPixelBuffer {
    CVXMemory *_memory;
    CVXPool *_pool;
    NSDictionary *_creationAttributes;
    // One for a picture without planes too.
    Plane *_planes;
    size_t _planesInMemory;
    uint8_t *_base;
    size_t _bytesPerRow, _dataSize;
    NSArray<NSNumber *> *_edges;
    os_unfair_lock _countLock;
    size_t _lockCount;
    dispatch_block_t _release;
}

+ (CFTypeID)typeID {
    static CFTypeID type;
    return CVXType("CVPixelBuffer", &type);
}

- (instancetype)initWithWidth:(size_t)width height:(size_t)height code:(OSType)code planes:(size_t)count {
    if ((self = [super init])) {
        _width = width;
        _height = height;
        _code = code;
        _isPlanar = count > 0;
        _planesInMemory = MAX(count, 1);
        _planes = calloc(_planesInMemory, sizeof(Plane));
        _edges = @[@0, @0, @0, @0];
        _countLock = OS_UNFAIR_LOCK_INIT;
    }
    return self;
}

- (instancetype)initWithMemory:(CVXMemory *)memory attributes:(NSDictionary *)attributes pool:(CVXPool *)pool {
    CVXLayout *layout = memory.layout;
    self = [self initWithWidth:memory.width height:memory.height code:memory.format.code planes:layout.isPlanar ? layout.planeCount : 0];
    if (!self) return nil;
    _memory = memory;
    _pool = pool;
    _surface = memory.surface;
    _base = memory.start + layout.baseOffset;
    _bytesPerRow = layout.bytesPerRow;
    _dataSize = layout.dataSize;
    _edges = layout.edgeNumbers;
    for (size_t plane = 0; plane < _planesInMemory; plane++) {
        _planes[plane] = (Plane){memory.start + [layout offsetOfPlane:plane], [layout widthOfPlane:plane], [layout heightOfPlane:plane],
                                 [layout bytesPerRowOfPlane:plane]};
    }
    [self setCreationAttributes:attributes details:pool ? nil : memory.format.details];
    if (_surface) IOSurfaceIncrementUseCount(_surface);
    return self;
}

- (void)setCreationAttributes:(NSDictionary *)attributes details:(NSDictionary *)details {
    NSMutableDictionary *all = attributes ? [attributes mutableCopy] : [NSMutableDictionary dictionary];
    if (details) all[@"PixelFormatDescription"] = details;
    _creationAttributes = [all copy];
}

- (void)dealloc {
    if (_surface) {
        IOSurfaceDecrementUseCount(_surface);
        if (!_memory) CFRelease(_surface);
    }
    if (_release) _release();
    if (_pool) [_pool takeBack:_memory];
    free(_planes);
}

- (CGSize)encodedSize { return CGSizeMake(_width, _height); }
- (size_t)planeCount { return _isPlanar ? _planesInMemory : 0; }
- (size_t)bytesPerRow { return _bytesPerRow; }
- (size_t)dataSize { return _dataSize; }
- (NSArray<NSNumber *> *)edges { return _edges; }
- (NSDictionary *)creationAttributes { return _creationAttributes; }

- (Plane)plane:(size_t)index { return index < _planesInMemory ? _planes[index] : (Plane){0}; }

- (BOOL)isLocked {
    os_unfair_lock_lock(&_countLock);
    BOOL isLocked = _lockCount > 0;
    os_unfair_lock_unlock(&_countLock);
    return isLocked;
}

- (void *)base { return _base; }

- (CVReturn)lock:(CVPixelBufferLockFlags)flags {
    if (_surface && IOSurfaceLock(_surface, flags & kCVPixelBufferLock_ReadOnly ? kIOSurfaceLockReadOnly : 0, NULL) != 0) return kCVReturnError;
    os_unfair_lock_lock(&_countLock);
    _lockCount++;
    os_unfair_lock_unlock(&_countLock);
    return kCVReturnSuccess;
}

- (CVReturn)unlock:(CVPixelBufferLockFlags)flags {
    os_unfair_lock_lock(&_countLock);
    BOOL wasLocked = _lockCount > 0;
    if (wasLocked) _lockCount--;
    os_unfair_lock_unlock(&_countLock);
    if (!wasLocked) return kCVReturnError;
    if (_surface && IOSurfaceUnlock(_surface, flags & kCVPixelBufferLock_ReadOnly ? kIOSurfaceLockReadOnly : 0, NULL) != 0) return kCVReturnError;
    return kCVReturnSuccess;
}

- (BOOL)allows:(NSDictionary *)attributes {
    NSMutableArray *rows = [NSMutableArray array], *offsets = [NSMutableArray array];
    for (size_t plane = 0; plane < _planesInMemory; plane++) {
        [rows addObject:@(_planes[plane].bytesPerRow)];
        [offsets addObject:@(_planes[plane].base - _base)];
    }
    return [CVXRules attributes:attributes allowWidth:_width height:_height code:_code rows:rows offsets:offsets isPlanar:_isPlanar
                          edges:_edges surface:_surface != NULL];
}

- (CVReturn)fillEdges {
    CVFillExtendedPixelsCallBackData callback = {0};
    NSData *data = [CVXFormat formatForCode:_code].details[(id)kCVPixelFormatFillExtendedPixelsCallback];
    if ([data isKindOfClass:NSData.class] && data.length == sizeof callback) memcpy(&callback, data.bytes, sizeof callback);
    if ([self lock:0] != kCVReturnSuccess) return kCVReturnError;
    BOOL done = YES;
    if (callback.fillCallBack) done = callback.fillCallBack((__bridge CVPixelBufferRef)self, callback.refCon);
    // The memory of others has no edges.
    else if (_memory) for (size_t plane = 0; plane < _planesInMemory; plane++) [_memory.layout fillEdgesOfPlane:plane around:_planes[plane].base];
    [self unlock:0];
    return done ? kCVReturnSuccess : kCVReturnError;
}

/// A buffer in the memory of a program, which gets it back when the buffer goes.
+ (instancetype)bufferWithBytes:(uint8_t *)bytes
                       dataSize:(size_t)dataSize
                    bytesPerRow:(size_t)bytesPerRow
                          width:(size_t)width
                         height:(size_t)height
                         format:(CVXFormat *)format
                         planes:(size_t)count
                          bases:(void *const *)bases
                         widths:(const size_t *)widths
                        heights:(const size_t *)heights
                           rows:(const size_t *)rows
                     attributes:(NSDictionary *)attributes
                        release:(dispatch_block_t)release {
    CVXPixelBuffer *buffer = [[self alloc] initWithWidth:width height:height code:format.code planes:count];
    buffer->_base = bytes;
    buffer->_dataSize = dataSize;
    buffer->_bytesPerRow = bytesPerRow;
    if (!count) buffer->_planes[0] = (Plane){bytes, width, height, bytesPerRow};
    for (size_t plane = 0; plane < count; plane++) buffer->_planes[plane] = (Plane){bases[plane], widths[plane], heights[plane], rows[plane]};
    [buffer setCreationAttributes:attributes details:format.details];
    buffer->_release = release;
    return buffer;
}

+ (instancetype)bufferWithSurface:(IOSurfaceRef)surface format:(CVXFormat *)format attributes:(NSDictionary *)attributes {
    size_t count = IOSurfaceGetPlaneCount(surface);
    CVXPixelBuffer *buffer = [[self alloc] initWithWidth:IOSurfaceGetWidth(surface) height:IOSurfaceGetHeight(surface) code:format.code planes:count];
    buffer->_surface = (IOSurfaceRef)CFRetain(surface);
    IOSurfaceIncrementUseCount(surface);
    buffer->_base = IOSurfaceGetBaseAddress(surface);
    buffer->_dataSize = IOSurfaceGetAllocSize(surface);
    buffer->_bytesPerRow = IOSurfaceGetBytesPerRow(surface);
    if (!count) buffer->_planes[0] = (Plane){buffer->_base, buffer.width, buffer.height, buffer->_bytesPerRow};
    for (size_t plane = 0; plane < count; plane++) {
        buffer->_planes[plane] = (Plane){IOSurfaceGetBaseAddressOfPlane(surface, plane), IOSurfaceGetWidthOfPlane(surface, plane),
                                         IOSurfaceGetHeightOfPlane(surface, plane), IOSurfaceGetBytesPerRowOfPlane(surface, plane)};
    }
    NSMutableDictionary *all = [@{
        (id)kCVPixelBufferExtendedPixelsLeftKey: @0,
        (id)kCVPixelBufferExtendedPixelsRightKey: @0,
        (id)kCVPixelBufferExtendedPixelsTopKey: @0,
        (id)kCVPixelBufferExtendedPixelsBottomKey: @0,
    } mutableCopy];
    if (attributes) [all addEntriesFromDictionary:attributes];
    [buffer setCreationAttributes:all details:format.details];
    return buffer;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<CVPixelBuffer %p width=%zu height=%zu bytesPerRow=%zu pixelFormat=%@ iosurface=%p planes=%zu>", self, _width,
                                      _height, _bytesPerRow, [CVXFormat textForCode:_code], _surface, self.planeCount];
}
@end

CVReturn CVXCreatePixelBuffer(size_t width, size_t height, OSType code, NSDictionary *attributes, CVXMemory *__strong *out) {
    CVXFormat *format = [CVXFormat formatForCode:code];
    if (!format) return kCVReturnInvalidPixelFormat;
    CVReturn result;
    CVXLayout *layout = [CVXLayout layoutForFormat:format width:width height:height attributes:attributes result:&result];
    if (!layout) return result;
    id allocator = attributes[(id)kCVPixelBufferMemoryAllocatorKey];
    if (allocator && CFGetTypeID((__bridge CFTypeRef)allocator) != CFAllocatorGetTypeID()) allocator = nil;
    *out = [CVXMemory memoryForLayout:layout format:format width:width height:height attributes:attributes allocator:(__bridge CFAllocatorRef)allocator];
    return *out ? kCVReturnSuccess : kCVReturnAllocationFailed;
}

CFTypeID CVPixelBufferGetTypeID(void) { return CVXPixelBuffer.typeID; }
CVPixelBufferRef CVPixelBufferRetain(CVPixelBufferRef buffer) { return CVBufferRetain(buffer); }
void CVPixelBufferRelease(CVPixelBufferRef buffer) { CVBufferRelease(buffer); }

CVReturn CVPixelBufferCreate(CFAllocatorRef allocator, size_t width, size_t height, OSType code, CFDictionaryRef attributes, CVPixelBufferRef *out) {
    if (!out || !width || !height) return kCVReturnInvalidArgument;
    *out = NULL;
    CVXMemory *memory;
    CVReturn result = CVXCreatePixelBuffer(width, height, code, (__bridge NSDictionary *)attributes, &memory);
    if (result != kCVReturnSuccess) return result;
    *out = (CVPixelBufferRef)CFBridgingRetain([[CVXPixelBuffer alloc] initWithMemory:memory attributes:(__bridge NSDictionary *)attributes pool:nil]);
    return kCVReturnSuccess;
}

CVReturn CVPixelBufferCreateWithBytes(CFAllocatorRef allocator, size_t width, size_t height, OSType code, void *bytes, size_t bytesPerRow,
                                      CVPixelBufferReleaseBytesCallback release, void *context, CFDictionaryRef attributes, CVPixelBufferRef *out) {
    if (!out || !bytes || !width || !height) return kCVReturnInvalidArgument;
    CVXFormat *format = [CVXFormat formatForCode:code];
    if (!format) return kCVReturnInvalidPixelFormat;
    size_t size;
    if (__builtin_mul_overflow(bytesPerRow, height, &size)) return kCVReturnInvalidArgument;
    dispatch_block_t done = release ? ^{ release(context, bytes); } : nil;
    *out = (CVPixelBufferRef)CFBridgingRetain([CVXPixelBuffer bufferWithBytes:bytes dataSize:size bytesPerRow:bytesPerRow width:width height:height
                                                                      format:format planes:0 bases:NULL widths:NULL heights:NULL rows:NULL
                                                                  attributes:(__bridge NSDictionary *)attributes release:done]);
    return kCVReturnSuccess;
}

CVReturn CVPixelBufferCreateWithPlanarBytes(CFAllocatorRef allocator, size_t width, size_t height, OSType code, void *data, size_t size, size_t count,
                                            void **bases, size_t *widths, size_t *heights, size_t *rows, CVPixelBufferReleasePlanarBytesCallback release,
                                            void *context, CFDictionaryRef attributes, CVPixelBufferRef *out) {
    if (!out || !width || !height || !count || !bases || !widths || !heights || !rows) return kCVReturnInvalidArgument;
    CVXFormat *format = [CVXFormat formatForCode:code];
    if (!format) return kCVReturnInvalidPixelFormat;
    if (!data) size = 0;
    dispatch_block_t done = nil;
    if (release) {
        NSData *addresses = [NSData dataWithBytes:bases length:count * sizeof(void *)];
        done = ^{ release(context, data, size, count, (const void **)addresses.bytes); };
    }
    *out = (CVPixelBufferRef)CFBridgingRetain([CVXPixelBuffer bufferWithBytes:data dataSize:size bytesPerRow:size / height width:width height:height
                                                                      format:format planes:count bases:bases widths:widths heights:heights rows:rows
                                                                  attributes:(__bridge NSDictionary *)attributes release:done]);
    return kCVReturnSuccess;
}

CVReturn CVPixelBufferCreateWithIOSurface(CFAllocatorRef allocator, IOSurfaceRef surface, CFDictionaryRef attributes, CVPixelBufferRef *out) {
    if (!out || !surface) return kCVReturnInvalidArgument;
    CVXFormat *format = [CVXFormat formatForCode:IOSurfaceGetPixelFormat(surface)];
    if (!format) return kCVReturnInvalidPixelFormat;
    *out = (CVPixelBufferRef)CFBridgingRetain([CVXPixelBuffer bufferWithSurface:surface format:format attributes:(__bridge NSDictionary *)attributes]);
    return kCVReturnSuccess;
}

IOSurfaceRef CVPixelBufferGetIOSurface(CVPixelBufferRef buffer) { return CVXPixelBufferOf(buffer).surface; }

CVReturn CVPixelBufferLockBaseAddress(CVPixelBufferRef buffer, CVPixelBufferLockFlags flags) {
    CVXPixelBuffer *object = CVXPixelBufferOf(buffer);
    return object ? [object lock:flags] : kCVReturnInvalidArgument;
}

CVReturn CVPixelBufferUnlockBaseAddress(CVPixelBufferRef buffer, CVPixelBufferLockFlags flags) {
    CVXPixelBuffer *object = CVXPixelBufferOf(buffer);
    return object ? [object unlock:flags] : kCVReturnInvalidArgument;
}

size_t CVPixelBufferGetWidth(CVPixelBufferRef buffer) { return CVXPixelBufferOf(buffer).width; }
size_t CVPixelBufferGetHeight(CVPixelBufferRef buffer) { return CVXPixelBufferOf(buffer).height; }
OSType CVPixelBufferGetPixelFormatType(CVPixelBufferRef buffer) { return CVXPixelBufferOf(buffer).code; }
size_t CVPixelBufferGetBytesPerRow(CVPixelBufferRef buffer) { return CVXPixelBufferOf(buffer).bytesPerRow; }
size_t CVPixelBufferGetDataSize(CVPixelBufferRef buffer) { return CVXPixelBufferOf(buffer).dataSize; }
Boolean CVPixelBufferIsPlanar(CVPixelBufferRef buffer) { return CVXPixelBufferOf(buffer).isPlanar; }
size_t CVPixelBufferGetPlaneCount(CVPixelBufferRef buffer) { return CVXPixelBufferOf(buffer).planeCount; }

// QUIRK: there is no address as long as the buffer isn't locked. Observed on macOS 27.0; testLocks pins it.
void *CVPixelBufferGetBaseAddress(CVPixelBufferRef buffer) {
    CVXPixelBuffer *object = CVXPixelBufferOf(buffer);
    return object.isLocked ? object.base : NULL;
}

static Plane PlaneOf(CVPixelBufferRef buffer, size_t index) {
    CVXPixelBuffer *object = CVXPixelBufferOf(buffer);
    return object ? [object plane:index] : (Plane){0};
}

void *CVPixelBufferGetBaseAddressOfPlane(CVPixelBufferRef buffer, size_t index) {
    return CVXPixelBufferOf(buffer).isLocked ? PlaneOf(buffer, index).base : NULL;
}

size_t CVPixelBufferGetWidthOfPlane(CVPixelBufferRef buffer, size_t index) { return PlaneOf(buffer, index).width; }
size_t CVPixelBufferGetHeightOfPlane(CVPixelBufferRef buffer, size_t index) { return PlaneOf(buffer, index).height; }
size_t CVPixelBufferGetBytesPerRowOfPlane(CVPixelBufferRef buffer, size_t index) { return PlaneOf(buffer, index).bytesPerRow; }

void CVPixelBufferGetExtendedPixels(CVPixelBufferRef buffer, size_t *left, size_t *right, size_t *top, size_t *bottom) {
    NSArray<NSNumber *> *edges = CVXPixelBufferOf(buffer).edges;
    if (left) *left = edges[0].unsignedLongValue;
    if (right) *right = edges[1].unsignedLongValue;
    if (top) *top = edges[2].unsignedLongValue;
    if (bottom) *bottom = edges[3].unsignedLongValue;
}

CVReturn CVPixelBufferFillExtendedPixels(CVPixelBufferRef buffer) {
    CVXPixelBuffer *object = CVXPixelBufferOf(buffer);
    return object ? [object fillEdges] : kCVReturnInvalidArgument;
}

CFDictionaryRef CVPixelBufferCopyCreationAttributes(CVPixelBufferRef buffer) { return CFBridgingRetain(CVXPixelBufferOf(buffer).creationAttributes); }

Boolean CVPixelBufferIsCompatibleWithAttributes(CVPixelBufferRef buffer, CFDictionaryRef attributes) {
    CVXPixelBuffer *object = CVXPixelBufferOf(buffer);
    return object && (!attributes || [object allows:(__bridge NSDictionary *)attributes]);
}

CVReturn CVPixelBufferCreateResolvedAttributesDictionary(CFAllocatorRef allocator, CFArrayRef attributes, CFDictionaryRef *out) {
    if (!out || !attributes) return kCVReturnInvalidArgument;
    for (id one in (__bridge NSArray *)attributes) if (![one isKindOfClass:NSDictionary.class]) return kCVReturnInvalidArgument;
    CVReturn result;
    *out = CFBridgingRetain([CVXRules resolveAttributes:(__bridge NSArray *)attributes result:&result]);
    return result;
}
