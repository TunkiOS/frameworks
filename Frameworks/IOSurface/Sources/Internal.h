// What the sources of IOSurface share.
#import <Foundation/Foundation.h>
#import <IOKit/IOReturn.h>
#import <IOSurface/IOSurface.h>
#import <IOSurface/IOSurfaceAPI.h>
#import <IOSurface/IOSurfaceObjC.h>

#define HIDDEN __attribute__((visibility("hidden")))

/// How memory is used, and what a component of a pixel is. Written in Swift, over the private module.
HIDDEN @interface IOSFXLayout : NSObject
/// The layout for some properties, or nil if there can be none.
- (nullable instancetype)initWithProperties:(nonnull NSDictionary *)properties pageSize:(NSInteger)pageSize;
@property (readonly) NSInteger width, height, bytesPerElement, bytesPerRow, elementWidth, elementHeight, offset;
@property (readonly) NSInteger allocationSize, planeCount, subsampling;
@property (readonly) uint32_t pixelFormat;
@property (readonly) BOOL allowsPixelSizeCasting;
// Of a plane, where 0 is the surface itself if it has no planes. All are 0 for a plane that isn't there.
- (NSInteger)widthOfPlane:(NSInteger)plane;
- (NSInteger)heightOfPlane:(NSInteger)plane;
- (NSInteger)bytesPerElementOfPlane:(NSInteger)plane;
- (NSInteger)bytesPerRowOfPlane:(NSInteger)plane;
- (NSInteger)elementWidthOfPlane:(NSInteger)plane;
- (NSInteger)elementHeightOfPlane:(NSInteger)plane;
/// Where it starts in the memory, or -1.
- (NSInteger)offsetOfPlane:(NSInteger)plane;
- (NSInteger)componentsOfPlane:(NSInteger)plane;
- (NSInteger)nameOfComponent:(NSInteger)component plane:(NSInteger)plane;
- (NSInteger)typeOfComponent:(NSInteger)component plane:(NSInteger)plane;
- (NSInteger)rangeOfComponent:(NSInteger)component plane:(NSInteger)plane;
- (NSInteger)bitDepthOfComponent:(NSInteger)component plane:(NSInteger)plane;
- (NSInteger)bitOffsetOfComponent:(NSInteger)component plane:(NSInteger)plane;
+ (NSInteger)alignmentOf:(nonnull NSString *)property pageSize:(NSInteger)pageSize;
+ (NSInteger)maximumOf:(nonnull NSString *)property;
+ (NSInteger)align:(NSInteger)value for:(nonnull NSString *)property pageSize:(NSInteger)pageSize;
@end

/// Counts the locks on a surface. Written in Swift, over the private module.
HIDDEN @interface IOSFXLocks : NSObject
- (BOOL)lock:(uint32_t)options;
- (BOOL)unlock:(uint32_t)options;
@end

/// A surface's memory, with what is known about it. All IOSurface objects of a program for one surface share it.
HIDDEN @interface IOSFXSurface : NSObject
/// A new surface, or nil if the properties make none.
+ (nullable instancetype)surfaceWithProperties:(nonnull NSDictionary *)properties;
/// The surface whose memory a port stands for, or nil.
+ (nullable instancetype)surfaceForPort:(mach_port_t)port;
/// The surface whose memory an XPC object has, or nil.
+ (nullable instancetype)surfaceForXPCObject:(nonnull xpc_object_t)object;
/// The surface with a number, if this program has it.
+ (nullable instancetype)surfaceWithID:(IOSurfaceID)number;

@property (readonly, nonnull) IOSFXLayout *layout;
@property (readonly) IOSurfaceID number;
@property (readonly, nonnull) uint8_t *base;
@property (readonly) uint32_t seed;
/// Another right to a port that stands for the memory. The caller owns it.
- (mach_port_t)makePort;
- (nonnull xpc_object_t)makeXPCObject;

- (kern_return_t)lock:(IOSurfaceLockOptions)options seed:(nullable uint32_t *)seed;
- (kern_return_t)unlock:(IOSurfaceLockOptions)options seed:(nullable uint32_t *)seed;

/// How often this program uses it, and whether any does.
@property (readonly) int32_t localUseCount;
@property (readonly) BOOL inUse;
- (void)use;
- (void)endUse;
- (kern_return_t)setPurgeable:(uint32_t)state old:(nullable uint32_t *)old;

- (nullable id)valueForName:(nonnull NSString *)name;
- (void)setValue:(nullable id)value forName:(nonnull NSString *)name;
- (void)addValues:(nonnull NSDictionary *)values;
- (nonnull NSDictionary *)allValues;
- (void)removeAllValues;
@end

/// The surface behind an object.
HIDDEN IOSFXSurface *_Nullable IOSFXSurfaceOf(IOSurface *_Nullable object);
/// An object for a surface.
HIDDEN IOSurface *_Nullable IOSFXObjectFor(IOSFXSurface *_Nullable surface);
/// What CFGetTypeID says for a surface.
HIDDEN extern const CFTypeID IOSFXTypeID;
