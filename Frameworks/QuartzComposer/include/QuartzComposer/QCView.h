#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <QuartzComposer/QCRenderer.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const QCViewDidStartRenderingNotification API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
extern NSString *const QCViewDidStopRenderingNotification API_DEPRECATED("No longer supported.", macos(10.4, 10.15));

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCView : NSView <QCCompositionRenderer> {
@private
    void *_QCViewPrivate;
}
- (BOOL)loadCompositionFromFile:(NSString *)path;
- (BOOL)loadComposition:(QCComposition *)composition;
- (QCComposition *)loadedComposition;
- (void)unloadComposition;
- (void)setAutostartsRendering:(BOOL)flag;
- (BOOL)autostartsRendering;
- (void)setEraseColor:(NSColor *)color;
- (NSColor *)eraseColor;
- (void)setEventForwardingMask:(NSUInteger)mask;
- (NSUInteger)eventForwardingMask;
- (void)setMaxRenderingFrameRate:(float)maxFPS;
- (float)maxRenderingFrameRate;
- (void)erase;
- (BOOL)startRendering;
- (BOOL)renderAtTime:(NSTimeInterval)time arguments:(NSDictionary *)arguments;
- (void)pauseRendering;
- (BOOL)isPausedRendering;
- (void)resumeRendering;
- (void)stopRendering;
- (BOOL)isRendering;
- (NSImage *)snapshotImage;
- (id)createSnapshotImageOfType:(NSString *)type __attribute__((ns_returns_retained));
- (NSOpenGLContext *)openGLContext;
- (NSOpenGLPixelFormat *)openGLPixelFormat;
@end

@interface QCView(IBExtensions)
- (void)start:(id)sender __attribute__((ibaction));
- (void)stop:(id)sender __attribute__((ibaction));
- (void)play:(id)sender __attribute__((ibaction));
@end

#ifdef __cplusplus
}
#endif
