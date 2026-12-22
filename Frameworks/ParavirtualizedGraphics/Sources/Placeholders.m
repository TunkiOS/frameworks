// Placeholder bodies for what ParavirtualizedGraphics declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ParavirtualizedGraphics/ParavirtualizedGraphics.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOSurface\"");
__asm__(".linker_option \"-framework\", \"Metal\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ParavirtualizedGraphics: %s is not implemented\n", name);
    abort();
}

NSURL * _Nonnull PGCopyOptionROMURL(void) { Stop(__func__); }
id<PGDevice> _Nullable PGCreateDeviceWithDescriptor(PGDeviceDescriptor * _Nonnull descriptor) { Stop(__func__); }
uint32_t PGMaxDisplayPortCount(void) { Stop(__func__); }

@implementation PGDeviceDescriptor
- (id<MTLDevice>)device { Stop(__func__); }
- (void)setDevice:(id<MTLDevice>)value { Stop(__func__); }
- (size_t)mmioLength { Stop(__func__); }
- (void)setMmioLength:(size_t)value { Stop(__func__); }
- (PGCreateTask)createTask { Stop(__func__); }
- (void)setCreateTask:(PGCreateTask)value { Stop(__func__); }
- (PGDestroyTask)destroyTask { Stop(__func__); }
- (void)setDestroyTask:(PGDestroyTask)value { Stop(__func__); }
- (PGMapMemory)mapMemory { Stop(__func__); }
- (void)setMapMemory:(PGMapMemory)value { Stop(__func__); }
- (PGUnmapMemory)unmapMemory { Stop(__func__); }
- (void)setUnmapMemory:(PGUnmapMemory)value { Stop(__func__); }
- (PGReadMemory)readMemory { Stop(__func__); }
- (void)setReadMemory:(PGReadMemory)value { Stop(__func__); }
- (PGRaiseInterrupt)raiseInterrupt { Stop(__func__); }
- (void)setRaiseInterrupt:(PGRaiseInterrupt)value { Stop(__func__); }
- (PGAddTraceRange)addTraceRange { Stop(__func__); }
- (void)setAddTraceRange:(PGAddTraceRange)value { Stop(__func__); }
- (PGRemoveTraceRange)removeTraceRange { Stop(__func__); }
- (void)setRemoveTraceRange:(PGRemoveTraceRange)value { Stop(__func__); }
- (uint32_t)displayPortCount { Stop(__func__); }
- (void)setDisplayPortCount:(uint32_t)value { Stop(__func__); }
@end

@implementation PGDisplayDescriptor
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSSize)sizeInMillimeters { Stop(__func__); }
- (void)setSizeInMillimeters:(NSSize)value { Stop(__func__); }
- (dispatch_queue_t)queue { Stop(__func__); }
- (void)setQueue:(dispatch_queue_t)value { Stop(__func__); }
- (PGDisplayModeChangeHandler)modeChangeHandler { Stop(__func__); }
- (void)setModeChangeHandler:(PGDisplayModeChangeHandler)value { Stop(__func__); }
- (PGDisplayNewFrameEventHandler)newFrameEventHandler { Stop(__func__); }
- (void)setNewFrameEventHandler:(PGDisplayNewFrameEventHandler)value { Stop(__func__); }
- (PGDisplayCursorGlyphHandler)cursorGlyphHandler { Stop(__func__); }
- (void)setCursorGlyphHandler:(PGDisplayCursorGlyphHandler)value { Stop(__func__); }
- (PGDisplayCursorShowHandler)cursorShowHandler { Stop(__func__); }
- (void)setCursorShowHandler:(PGDisplayCursorShowHandler)value { Stop(__func__); }
- (PGDisplayCursorMoveHandler)cursorMoveHandler { Stop(__func__); }
- (void)setCursorMoveHandler:(PGDisplayCursorMoveHandler)value { Stop(__func__); }
@end

@implementation PGDisplayMode
- (PGDisplayCoord_t)sizeInPixels { Stop(__func__); }
- (double)refreshRate { Stop(__func__); }
- (nullable PGDisplayMode *)initWithSizeInPixels:(PGDisplayCoord_t)sizeInPixels refreshRateInHz:(double)refreshRateInHz { Stop(__func__); }
@end
