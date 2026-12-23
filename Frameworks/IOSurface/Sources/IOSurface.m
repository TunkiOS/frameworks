// The class.
#import "Internal.h"

// QUIRK: CFGetTypeID asks an Objective-C object's _cfTypeID. Observed on macOS 27.0; testObjects pins that it gives this number.
const CFTypeID IOSFXTypeID = 0x494F5301;

@interface IOSurface ()
- (instancetype)initWithSurface:(IOSFXSurface *)surface;
@end

/// The surface, if it has the plane or is one without planes that is asked for the first. Throws otherwise.
static IOSFXSurface *Planar(IOSurface *object, SEL selector, NSUInteger plane) {
    IOSFXSurface *surface = IOSFXSurfaceOf(object);
    NSUInteger count = surface.layout.planeCount;
    // QUIRK: the name and words of these were observed on macOS 27.0, and testPlanes pins them.
    if (!count) [NSException raise:NSGenericException format:@"*** -[IOSurface %@]: surface is not planar", NSStringFromSelector(selector)];
    if (plane >= count) [NSException raise:NSRangeException format:@"*** -[IOSurface %@]: plane index (%lu) out of bounds (%lu)",
                         NSStringFromSelector(selector), (unsigned long)plane, (unsigned long)count];
    return surface;
}

@implementation IOSurface

- (instancetype)initWithSurface:(IOSFXSurface *)surface {
    if (!surface || !(self = [super init])) return nil;
    _impl = (void *)CFBridgingRetain(surface);
    return self;
}

- (instancetype)init { return [self initWithProperties:@{}]; }
- (instancetype)initWithProperties:(NSDictionary<IOSurfacePropertyKey, id> *)properties {
    return [self initWithSurface:[IOSFXSurface surfaceWithProperties:properties]];
}

- (void)dealloc { if (_impl) CFRelease(_impl); }

IOSFXSurface *IOSFXSurfaceOf(IOSurface *object) { return object ? (__bridge IOSFXSurface *)object->_impl : nil; }
IOSurface *IOSFXObjectFor(IOSFXSurface *surface) { return [[IOSurface alloc] initWithSurface:surface]; }

- (CFTypeID)_cfTypeID { return IOSFXTypeID; }
- (BOOL)isEqual:(id)other { return [other isKindOfClass:IOSurface.class] && IOSFXSurfaceOf(self) == IOSFXSurfaceOf(other); }
- (NSUInteger)hash { return self.surfaceID; }

- (NSString *)description {
    OSType format = self.pixelFormat;
    char letters[5] = {format >> 24, format >> 16, format >> 8, format};
    BOOL named = YES;
    for (int i = 0; i < 4; i++) named = named && letters[i] >= 0x20 && letters[i] < 0x7f;
    NSString *kind = named ? @(letters) : [NSString stringWithFormat:@"%u", format];
    return [NSString stringWithFormat:@"<IOSurface: %p>\n    id =  0x%08x \n    width =  %ld \n    height =  %ld \n    pixelFormat = %5s \n    name =  %@",
            self, self.surfaceID, (long)self.width, (long)self.height, kind.UTF8String, [self attachmentForKey:@"IOSurfaceName"]];
}

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    if (![coder isKindOfClass:NSXPCCoder.class]) [NSException raise:NSInvalidArgumentException format:@"This object may only be encoded by an NSXPCCoder."];
    [(NSXPCCoder *)coder encodeXPCObject:[IOSFXSurfaceOf(self) makeXPCObject] forKey:@"surface"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if (![coder isKindOfClass:NSXPCCoder.class]) [NSException raise:NSInvalidArgumentException format:@"This object may only be decoded by an NSXPCCoder."];
    xpc_object_t memory = [(NSXPCCoder *)coder decodeXPCObjectOfType:XPC_TYPE_SHMEM forKey:@"surface"];
    return [self initWithSurface:memory ? [IOSFXSurface surfaceForXPCObject:memory] : nil];
}

- (kern_return_t)lockWithOptions:(IOSurfaceLockOptions)options seed:(uint32_t *)seed { return [IOSFXSurfaceOf(self) lock:options seed:seed]; }
- (kern_return_t)unlockWithOptions:(IOSurfaceLockOptions)options seed:(uint32_t *)seed { return [IOSFXSurfaceOf(self) unlock:options seed:seed]; }

- (NSInteger)allocationSize { return IOSFXSurfaceOf(self).layout.allocationSize; }
- (NSInteger)width { return IOSFXSurfaceOf(self).layout.width; }
- (NSInteger)height { return IOSFXSurfaceOf(self).layout.height; }
- (void *)baseAddress { return IOSurfaceGetBaseAddress((__bridge IOSurfaceRef)self); }
- (OSType)pixelFormat { return IOSFXSurfaceOf(self).layout.pixelFormat; }
- (NSInteger)bytesPerRow { return IOSFXSurfaceOf(self).layout.bytesPerRow; }
- (NSInteger)bytesPerElement { return IOSFXSurfaceOf(self).layout.bytesPerElement; }
- (NSInteger)elementWidth { return IOSFXSurfaceOf(self).layout.elementWidth; }
- (NSInteger)elementHeight { return IOSFXSurfaceOf(self).layout.elementHeight; }
- (uint32_t)surfaceID { return IOSFXSurfaceOf(self).number; }
- (uint32_t)seed { return IOSFXSurfaceOf(self).seed; }
- (NSUInteger)planeCount { return IOSFXSurfaceOf(self).layout.planeCount; }

- (NSInteger)widthOfPlaneAtIndex:(NSUInteger)plane { return [Planar(self, _cmd, plane).layout widthOfPlane:plane]; }
- (NSInteger)heightOfPlaneAtIndex:(NSUInteger)plane { return [Planar(self, _cmd, plane).layout heightOfPlane:plane]; }
- (NSInteger)bytesPerRowOfPlaneAtIndex:(NSUInteger)plane { return [Planar(self, _cmd, plane).layout bytesPerRowOfPlane:plane]; }
- (NSInteger)bytesPerElementOfPlaneAtIndex:(NSUInteger)plane { return [Planar(self, _cmd, plane).layout bytesPerElementOfPlane:plane]; }
- (NSInteger)elementWidthOfPlaneAtIndex:(NSUInteger)plane { return [Planar(self, _cmd, plane).layout elementWidthOfPlane:plane]; }
- (NSInteger)elementHeightOfPlaneAtIndex:(NSUInteger)plane { return [Planar(self, _cmd, plane).layout elementHeightOfPlane:plane]; }
- (void *)baseAddressOfPlaneAtIndex:(NSUInteger)plane {
    IOSFXSurface *surface = Planar(self, _cmd, plane);
    return surface.base + [surface.layout offsetOfPlane:plane];
}

- (void)setAttachment:(id)object forKey:(NSString *)key { [IOSFXSurfaceOf(self) setValue:object forName:key]; }
- (id)attachmentForKey:(NSString *)key { return [IOSFXSurfaceOf(self) valueForName:key]; }
- (void)removeAttachmentForKey:(NSString *)key { [IOSFXSurfaceOf(self) setValue:nil forName:key]; }
- (void)setAllAttachments:(NSDictionary<NSString *, id> *)attachments { [IOSFXSurfaceOf(self) addValues:attachments]; }
- (NSDictionary<NSString *, id> *)allAttachments { return [IOSFXSurfaceOf(self) allValues]; }
- (void)removeAllAttachments { [IOSFXSurfaceOf(self) removeAllValues]; }

- (BOOL)isInUse { return IOSFXSurfaceOf(self).inUse; }
- (void)incrementUseCount { [IOSFXSurfaceOf(self) use]; }
- (void)decrementUseCount { [IOSFXSurfaceOf(self) endUse]; }
- (int32_t)localUseCount { return IOSFXSurfaceOf(self).localUseCount; }
- (BOOL)allowsPixelSizeCasting { return IOSFXSurfaceOf(self).layout.allowsPixelSizeCasting; }
- (kern_return_t)setPurgeable:(IOSurfacePurgeabilityState)state oldState:(IOSurfacePurgeabilityState *)old {
    return [IOSFXSurfaceOf(self) setPurgeable:state old:old];
}
@end
