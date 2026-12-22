#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>
#import <IOSurface/IOSurface.h>
#import <AppKit/NSBitmapImageRep.h>

#define HAS_NS_BITMAP_HEADER 1

#import <CoreVideo/CoreVideo.h>
#import <Metal/Metal.h>
#import <ParavirtualizedGraphics/PGDefines.h>

typedef struct {
    uint16_t x;
    uint16_t y;
} PGDisplayCoord_t API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@protocol PGDisplay;
typedef void (^PGDisplayModeChangeHandler)(PGDisplayCoord_t, OSType) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
typedef void (^PGDisplayNewFrameEventHandler)(void) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
typedef void (^PGDisplayCursorGlyphHandler)(NSBitmapImageRep * _Nonnull __strong, PGDisplayCoord_t) API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios);
typedef void (^PGDisplayCursorShowHandler)(BOOL) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
typedef void (^PGDisplayCursorMoveHandler)(void) API_AVAILABLE(macos(11.1)) API_UNAVAILABLE(ios, tvos);

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos)
@interface PGDisplayDescriptor : NSObject
@property (readwrite, copy, nonatomic, nullable) NSString *name API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, nonatomic) NSSize sizeInMillimeters API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, retain, nonatomic, nullable) dispatch_queue_t queue API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nullable) PGDisplayModeChangeHandler modeChangeHandler API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nullable) PGDisplayNewFrameEventHandler newFrameEventHandler API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nullable) PGDisplayCursorGlyphHandler cursorGlyphHandler API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios);
@property (readwrite, copy, nonatomic, nullable) PGDisplayCursorShowHandler cursorShowHandler API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nullable) PGDisplayCursorMoveHandler cursorMoveHandler API_AVAILABLE(macos(11.1)) API_UNAVAILABLE(ios, tvos);
@end

API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos)
@interface PGDisplayMode : NSObject
@property (readonly, nonatomic) PGDisplayCoord_t sizeInPixels API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic) double refreshRate API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
- (nullable PGDisplayMode *)initWithSizeInPixels:(PGDisplayCoord_t)sizeInPixels refreshRateInHz:(double)refreshRateInHz API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@end

API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos)
@protocol PGDisplay <NSObject>
@property (readonly, nonatomic, nullable) NSString *name API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic) NSSize sizeInMillimeters API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic, nullable) dispatch_queue_t queue API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic, nullable) PGDisplayModeChangeHandler modeChangeHandler API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic, nullable) PGDisplayNewFrameEventHandler newFrameEventHandler API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic, nullable) PGDisplayCursorGlyphHandler cursorGlyphHandler API_OBSOLETED("No longer supported.", macos(11.0, 27.0, 27.0)) API_UNAVAILABLE(ios);
@property (readonly, nonatomic, nullable) PGDisplayCursorShowHandler cursorShowHandler API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic, nullable) PGDisplayCursorMoveHandler cursorMoveHandler API_AVAILABLE(macos(11.1)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic) PGDisplayCoord_t cursorPosition API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic) uint32_t serialNum API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic) NSUInteger port API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic) MTLTextureUsage minimumTextureUsage API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic) NSUInteger guestPresentCount API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readonly, nonatomic) NSUInteger hostPresentCount API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@property (readwrite, copy, nonatomic, nonnull) NSArray<PGDisplayMode *> *modeList API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
- (bool)encodeCurrentFrameToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer texture:(id<MTLTexture> _Nonnull)texture region:(MTLRegion)region API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, tvos);
@end

#ifdef __cplusplus
}
#endif
