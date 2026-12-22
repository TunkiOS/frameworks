#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <IOSurface/IOSurfaceTypes.h>
#include <IOSurface/IOSurfaceRef.h>
#include <Foundation/Foundation.h>

typedef NSString *IOSurfacePropertyKey __attribute__((swift_wrapper(enum)));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyAllocSize API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyWidth API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyHeight API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyBytesPerRow API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyBytesPerElement API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyElementWidth API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyElementHeight API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyOffset API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneInfo API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneWidth API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneHeight API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneBytesPerRow API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneOffset API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneSize API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneBase API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneBytesPerElement API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneElementWidth API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPlaneElementHeight API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyCacheMode API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPixelFormat API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyPixelSizeCastingAllowed API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0));
extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyKeyName API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));

API_AVAILABLE(macos(10.12), ios(11.0), watchos(4.0), tvos(11.0))
@interface IOSurface : NSObject <NSSecureCoding> {
@private
    void *_impl;
}
- (nullable instancetype)initWithProperties:(nonnull NSDictionary<IOSurfacePropertyKey,id> *)properties;
- (kern_return_t)lockWithOptions:(IOSurfaceLockOptions)options seed:(nullable uint32_t *)seed;
- (kern_return_t)unlockWithOptions:(IOSurfaceLockOptions)options seed:(nullable uint32_t *)seed;
@property (readonly) NSInteger allocationSize;
@property (readonly) NSInteger width;
@property (readonly) NSInteger height;
@property (readonly) void *baseAddress __attribute__((objc_returns_inner_pointer));
@property (readonly) OSType pixelFormat;
@property (readonly) NSInteger bytesPerRow;
@property (readonly) NSInteger bytesPerElement;
@property (readonly) NSInteger elementWidth;
@property (readonly) NSInteger elementHeight;
@property (readonly) uint32_t surfaceID API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@property (readonly) uint32_t seed;
@property (readonly) NSUInteger planeCount;
- (NSInteger)widthOfPlaneAtIndex:(NSUInteger)planeIndex;
- (NSInteger)heightOfPlaneAtIndex:(NSUInteger)planeIndex;
- (NSInteger)bytesPerRowOfPlaneAtIndex:(NSUInteger)planeIndex;
- (NSInteger)bytesPerElementOfPlaneAtIndex:(NSUInteger)planeIndex;
- (NSInteger)elementWidthOfPlaneAtIndex:(NSUInteger)planeIndex;
- (NSInteger)elementHeightOfPlaneAtIndex:(NSUInteger)planeIndex;
- (nonnull void *)baseAddressOfPlaneAtIndex:(NSUInteger)planeIndex __attribute__((objc_returns_inner_pointer));
- (void)setAttachment:(nonnull id)anObject forKey:(nonnull NSString *)key;
- (nullable id)attachmentForKey:(nonnull NSString *)key;
- (void)removeAttachmentForKey:(nonnull NSString *)key;
- (void)setAllAttachments:(nonnull NSDictionary<NSString *,id> *)dict;
- (nullable NSDictionary<NSString *,id> *)allAttachments;
- (void)removeAllAttachments;
@property (readonly, getter=isInUse) BOOL inUse;
- (void)incrementUseCount;
- (void)decrementUseCount;
@property (readonly) int32_t localUseCount;
@property (readonly) BOOL allowsPixelSizeCasting;
- (kern_return_t)setPurgeable:(IOSurfacePurgeabilityState)newState oldState:(IOSurfacePurgeabilityState * _Nullable)oldState API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
@end

extern IOSurfacePropertyKey _Nonnull IOSurfacePropertyAllocSizeKey API_DEPRECATED("No longer supported.", macos(10.12, 10.14), ios(11.0, 12.0), watchos(4.0, 5.0), tvos(11.0, 12.0));
#endif

#ifdef __cplusplus
}
#endif
