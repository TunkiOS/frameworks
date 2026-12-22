// Placeholder bodies for what IOSurface declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <IOSurface/IOSurface.h>
#import <IOSurface/IOSurfaceAPI.h>
#import <IOSurface/IOSurfaceBase.h>
#import <IOSurface/IOSurfaceObjC.h>
#import <IOSurface/IOSurfaceRef.h>
#import <IOSurface/IOSurfaceTypes.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOKit\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "IOSurface: %s is not implemented\n", name);
    abort();
}

size_t IOSurfaceAlignProperty(CFStringRef _Nonnull property, size_t value) { Stop(__func__); }
Boolean IOSurfaceAllowsPixelSizeCasting(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
CFDictionaryRef _Nullable IOSurfaceCopyAllValues(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
CFTypeRef _Nullable IOSurfaceCopyValue(IOSurfaceRef _Nonnull buffer, CFStringRef _Nonnull key) { Stop(__func__); }
IOSurfaceRef _Nullable IOSurfaceCreate(CFDictionaryRef _Nonnull properties) { Stop(__func__); }
mach_port_t IOSurfaceCreateMachPort(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
xpc_object_t _Nonnull IOSurfaceCreateXPCObject(IOSurfaceRef _Nonnull aSurface) { Stop(__func__); }
void IOSurfaceDecrementUseCount(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
size_t IOSurfaceGetAllocSize(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
void * _Nonnull IOSurfaceGetBaseAddress(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
void * _Nonnull IOSurfaceGetBaseAddressOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) { Stop(__func__); }
size_t IOSurfaceGetBitDepthOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) { Stop(__func__); }
size_t IOSurfaceGetBitOffsetOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) { Stop(__func__); }
size_t IOSurfaceGetBytesPerElement(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
size_t IOSurfaceGetBytesPerElementOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) { Stop(__func__); }
size_t IOSurfaceGetBytesPerRow(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
size_t IOSurfaceGetBytesPerRowOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) { Stop(__func__); }
size_t IOSurfaceGetElementHeight(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
size_t IOSurfaceGetElementHeightOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) { Stop(__func__); }
size_t IOSurfaceGetElementWidth(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
size_t IOSurfaceGetElementWidthOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) { Stop(__func__); }
size_t IOSurfaceGetHeight(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
size_t IOSurfaceGetHeightOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) { Stop(__func__); }
IOSurfaceID IOSurfaceGetID(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
IOSurfaceComponentName IOSurfaceGetNameOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) { Stop(__func__); }
size_t IOSurfaceGetNumberOfComponentsOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) { Stop(__func__); }
OSType IOSurfaceGetPixelFormat(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
size_t IOSurfaceGetPlaneCount(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
size_t IOSurfaceGetPropertyAlignment(CFStringRef _Nonnull property) { Stop(__func__); }
size_t IOSurfaceGetPropertyMaximum(CFStringRef _Nonnull property) { Stop(__func__); }
IOSurfaceComponentRange IOSurfaceGetRangeOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) { Stop(__func__); }
uint32_t IOSurfaceGetSeed(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
IOSurfaceSubsampling IOSurfaceGetSubsampling(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
CFTypeID IOSurfaceGetTypeID(void) { Stop(__func__); }
IOSurfaceComponentType IOSurfaceGetTypeOfComponentOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex, size_t componentIndex) { Stop(__func__); }
int32_t IOSurfaceGetUseCount(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
size_t IOSurfaceGetWidth(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
size_t IOSurfaceGetWidthOfPlane(IOSurfaceRef _Nonnull buffer, size_t planeIndex) { Stop(__func__); }
void IOSurfaceIncrementUseCount(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
Boolean IOSurfaceIsInUse(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
kern_return_t IOSurfaceLock(IOSurfaceRef _Nonnull buffer, IOSurfaceLockOptions options, uint32_t * _Nullable seed) { Stop(__func__); }
IOSurfaceRef _Nullable IOSurfaceLookup(IOSurfaceID csid) { Stop(__func__); }
IOSurfaceRef _Nullable IOSurfaceLookupFromMachPort(mach_port_t port) { Stop(__func__); }
IOSurfaceRef _Nullable IOSurfaceLookupFromXPCObject(xpc_object_t _Nonnull xobj) { Stop(__func__); }
void IOSurfaceRemoveAllValues(IOSurfaceRef _Nonnull buffer) { Stop(__func__); }
void IOSurfaceRemoveValue(IOSurfaceRef _Nonnull buffer, CFStringRef _Nonnull key) { Stop(__func__); }
kern_return_t IOSurfaceSetOwnershipIdentity(IOSurfaceRef _Nonnull buffer, task_id_token_t task_id_token, int newLedgerTag, uint32_t newLedgerOptions) { Stop(__func__); }
kern_return_t IOSurfaceSetPurgeable(IOSurfaceRef _Nonnull buffer, uint32_t newState, uint32_t * _Nullable oldState) { Stop(__func__); }
void IOSurfaceSetValue(IOSurfaceRef _Nonnull buffer, CFStringRef _Nonnull key, CFTypeRef _Nonnull value) { Stop(__func__); }
void IOSurfaceSetValues(IOSurfaceRef _Nonnull buffer, CFDictionaryRef _Nonnull keysAndValues) { Stop(__func__); }
kern_return_t IOSurfaceUnlock(IOSurfaceRef _Nonnull buffer, IOSurfaceLockOptions options, uint32_t * _Nullable seed) { Stop(__func__); }

@implementation IOSurface
- (nullable instancetype)initWithProperties:(nonnull NSDictionary<IOSurfacePropertyKey,id> *)properties { Stop(__func__); }
- (kern_return_t)lockWithOptions:(IOSurfaceLockOptions)options seed:(nullable uint32_t *)seed { Stop(__func__); }
- (kern_return_t)unlockWithOptions:(IOSurfaceLockOptions)options seed:(nullable uint32_t *)seed { Stop(__func__); }
- (NSInteger)allocationSize { Stop(__func__); }
- (NSInteger)width { Stop(__func__); }
- (NSInteger)height { Stop(__func__); }
- (void *)baseAddress { Stop(__func__); }
- (OSType)pixelFormat { Stop(__func__); }
- (NSInteger)bytesPerRow { Stop(__func__); }
- (NSInteger)bytesPerElement { Stop(__func__); }
- (NSInteger)elementWidth { Stop(__func__); }
- (NSInteger)elementHeight { Stop(__func__); }
- (uint32_t)surfaceID { Stop(__func__); }
- (uint32_t)seed { Stop(__func__); }
- (NSUInteger)planeCount { Stop(__func__); }
- (NSInteger)widthOfPlaneAtIndex:(NSUInteger)planeIndex { Stop(__func__); }
- (NSInteger)heightOfPlaneAtIndex:(NSUInteger)planeIndex { Stop(__func__); }
- (NSInteger)bytesPerRowOfPlaneAtIndex:(NSUInteger)planeIndex { Stop(__func__); }
- (NSInteger)bytesPerElementOfPlaneAtIndex:(NSUInteger)planeIndex { Stop(__func__); }
- (NSInteger)elementWidthOfPlaneAtIndex:(NSUInteger)planeIndex { Stop(__func__); }
- (NSInteger)elementHeightOfPlaneAtIndex:(NSUInteger)planeIndex { Stop(__func__); }
- (nonnull void *)baseAddressOfPlaneAtIndex:(NSUInteger)planeIndex { Stop(__func__); }
- (void)setAttachment:(nonnull id)anObject forKey:(nonnull NSString *)key { Stop(__func__); }
- (nullable id)attachmentForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)removeAttachmentForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)setAllAttachments:(nonnull NSDictionary<NSString *,id> *)dict { Stop(__func__); }
- (nullable NSDictionary<NSString *,id> *)allAttachments { Stop(__func__); }
- (void)removeAllAttachments { Stop(__func__); }
- (BOOL)isInUse { Stop(__func__); }
- (void)incrementUseCount { Stop(__func__); }
- (void)decrementUseCount { Stop(__func__); }
- (int32_t)localUseCount { Stop(__func__); }
- (BOOL)allowsPixelSizeCasting { Stop(__func__); }
- (kern_return_t)setPurgeable:(IOSurfacePurgeabilityState)newState oldState:(IOSurfacePurgeabilityState * _Nullable)oldState { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end
