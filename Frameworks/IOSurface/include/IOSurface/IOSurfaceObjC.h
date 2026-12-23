#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <IOSurface/IOSurfaceTypes.h>
#include <IOSurface/IOSurfaceRef.h>
#include <Foundation/Foundation.h>

/// Names a property a surface is made with.
typedef NSString *IOSurfacePropertyKey __attribute__((swift_wrapper(enum)));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
/// Key for the bytes of memory to get.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyAllocSize API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
/// Key for the width in pixels.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyWidth API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the height in pixels.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyHeight API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bytes from one row of elements to the next. Usually it is worked out.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyBytesPerRow API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bytes of an element, which is 1 unless it is given.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyBytesPerElement API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for how many pixels wide an element is, which is 1 unless it is given.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyElementWidth API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for how many pixels high an element is, which is 1 unless it is given.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyElementHeight API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bytes in front of the contents.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyOffset API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for an array with a dictionary for each plane.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneInfo API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the width of a plane in pixels.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneWidth API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the height of a plane in pixels.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneHeight API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bytes from one row of a plane to the next. Usually it is worked out.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneBytesPerRow API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for where a plane starts in the memory. Usually that is the next free page.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneOffset API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bytes that a plane takes. Usually it is worked out.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneSize API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the address of a plane. A surface can't be made with it.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneBase API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the bytes of an element of a plane, which is 1 unless it is given.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneBytesPerElement API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for how many pixels wide an element of a plane is.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneElementWidth API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for how many pixels high an element of a plane is.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneElementHeight API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for how the processor's cache is used. Here it has no effect.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyCacheMode API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for the code of the pixel format.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPixelFormat API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for whether pixels may be viewed as ones of another size, which is so unless it is given.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPixelSizeCastingAllowed API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
/// Key for a name that helps to tell surfaces apart. It is the program's name unless it is given.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyName API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

/// Memory for an image that programs and processors can share.
API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0)) NS_SWIFT_SENDABLE
@interface IOSurface : NSObject <NSSecureCoding> {
@private
    void *_impl;
}
/// Makes a surface, or answers nil if the properties describe none. A width and a height, or a size of memory, are needed.
- (nullable instancetype)initWithProperties:(nonnull NSDictionary<IOSurfacePropertyKey, id NS_SWIFT_SENDABLE> *)properties;
/// Starts access by the processor. A lock that isn't read-only raises the seed.
- (kern_return_t)lockWithOptions:(IOSurfaceLockOptions)options seed:(nullable uint32_t *)seed;
/// Ends access that was started with the same options. Fails if there was none.
- (kern_return_t)unlockWithOptions:(IOSurfaceLockOptions)options seed:(nullable uint32_t *)seed;
/// The bytes of memory that the surface has.
@property (readonly) NSInteger allocationSize;
/// The width in pixels.
@property (readonly) NSInteger width;
/// The height in pixels.
@property (readonly) NSInteger height;
/// Where the contents start in memory. Use it between a lock and its unlock.
@property (readonly, nonnull) void *baseAddress __attribute__((objc_returns_inner_pointer));
/// The code of the pixel format that the surface was made with, or 0.
@property (readonly) OSType pixelFormat;
/// The bytes from one row to the next.
@property (readonly) NSInteger bytesPerRow;
/// The bytes of an element.
@property (readonly) NSInteger bytesPerElement;
/// The width of an element in pixels.
@property (readonly) NSInteger elementWidth;
/// The height of an element in pixels.
@property (readonly) NSInteger elementHeight;
/// The number of the surface.
@property (readonly) uint32_t surfaceID API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
/// A count that rises whenever the surface is locked for writing.
@property (readonly) uint32_t seed;
/// How many planes there are, which is 0 for a surface that isn't split into planes.
@property (readonly) NSUInteger planeCount;
/// The width of a plane in pixels. Throws if there is no such plane.
- (NSInteger)widthOfPlaneAtIndex:(NSUInteger)planeIndex;
/// The height of a plane in pixels. Throws if there is no such plane.
- (NSInteger)heightOfPlaneAtIndex:(NSUInteger)planeIndex;
/// The bytes from one row of a plane to the next. Throws if there is no such plane.
- (NSInteger)bytesPerRowOfPlaneAtIndex:(NSUInteger)planeIndex;
/// The bytes of an element of a plane. Throws if there is no such plane.
- (NSInteger)bytesPerElementOfPlaneAtIndex:(NSUInteger)planeIndex;
/// The width of an element of a plane in pixels. Throws if there is no such plane.
- (NSInteger)elementWidthOfPlaneAtIndex:(NSUInteger)planeIndex;
/// The height of an element of a plane in pixels. Throws if there is no such plane.
- (NSInteger)elementHeightOfPlaneAtIndex:(NSUInteger)planeIndex;
/// Where a plane starts in memory. Throws if there is no such plane.
- (nonnull void *)baseAddressOfPlaneAtIndex:(NSUInteger)planeIndex __attribute__((objc_returns_inner_pointer));
/// Attaches a value under a key. This doesn't change how the memory is laid out.
- (void)setAttachment:(nonnull id NS_SWIFT_SENDABLE)anObject forKey:(nonnull NSString *)key;
/// The value attached under a key, or nil.
- (nullable id NS_SWIFT_SENDABLE)attachmentForKey:(nonnull NSString *)key;
/// Takes away the value under a key.
- (void)removeAttachmentForKey:(nonnull NSString *)key;
/// Attaches every value of a dictionary, next to those that are there.
- (void)setAllAttachments:(nonnull NSDictionary<NSString *, id NS_SWIFT_SENDABLE> *)dict;
/// All attached values, with the properties it was made with under `CreationProperties`.
- (nullable NSDictionary<NSString *, id NS_SWIFT_SENDABLE> *)allAttachments;
/// Takes away the values that were attached.
- (void)removeAllAttachments;
/// Whether any program uses the surface.
@property (readonly, getter=isInUse) BOOL inUse;
/// Says that this program uses the surface once more.
- (void)incrementUseCount;
/// Ends one use by this program.
- (void)decrementUseCount;
/// How many uses by this program haven't ended.
@property (readonly) int32_t localUseCount;
/// Whether a graphics processor may view the pixels as ones of another size.
@property (readonly) BOOL allowsPixelSizeCasting;
/// Changes whether the system may take the memory back, and gives the state before.
- (kern_return_t)setPurgeable:(IOSurfacePurgeabilityState)newState oldState:(IOSurfacePurgeabilityState * _Nullable)oldState API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
@end

/// An older name of ``IOSurfacePropertyKeyAllocSize``.
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyAllocSizeKey API_DEPRECATED("No longer supported.", macos(10.12, 10.14), ios(11.0, 12.0), watchos(4.0, 5.0), tvos(11.0, 12.0));
#endif

#ifdef __cplusplus
}
#endif
