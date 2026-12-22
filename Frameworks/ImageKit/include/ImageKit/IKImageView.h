#pragma once
#include <os/availability.h>
#import <AppKit/NSView.h>
#import <QuartzCore/QuartzCore.h>
#import <ImageKit/ImageKitBase.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const IKToolModeNone;
extern NSString *const IKToolModeMove;
extern NSString *const IKToolModeSelect;
extern NSString *const IKToolModeSelectRect;
extern NSString *const IKToolModeSelectEllipse;
extern NSString *const IKToolModeSelectLasso;
extern NSString *const IKToolModeCrop;
extern NSString *const IKToolModeRotate;
extern NSString *const IKToolModeAnnotate;
extern NSString *const IKOverlayTypeBackground;
extern NSString *const IKOverlayTypeImage;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface IKImageView : NSView {
@private
    void *_privateData;
}
@property (assign) id delegate;
@property CGFloat zoomFactor;
@property CGFloat rotationAngle;
@property (copy) NSString *currentToolMode;
@property BOOL autoresizes;
@property BOOL hasHorizontalScroller;
@property BOOL hasVerticalScroller;
@property BOOL autohidesScrollers;
@property BOOL supportsDragAndDrop;
@property BOOL editable;
@property BOOL doubleClickOpensImageEditPanel;
@property (assign) CIFilter *imageCorrection;
@property (assign) NSColor *backgroundColor;
- (void)setImage:(CGImageRef)image imageProperties:(NSDictionary *)metaData;
- (void)setImageWithURL:(NSURL *)url;
- (CGImageRef)image;
- (NSSize)imageSize;
- (NSDictionary *)imageProperties;
- (void)setRotationAngle:(CGFloat)rotationAngle centerPoint:(NSPoint)centerPoint;
- (void)rotateImageLeft:(id)sender __attribute__((ibaction));
- (void)rotateImageRight:(id)sender __attribute__((ibaction));
- (void)setImageZoomFactor:(CGFloat)zoomFactor centerPoint:(NSPoint)centerPoint;
- (void)zoomImageToRect:(NSRect)rect;
- (void)zoomImageToFit:(id)sender __attribute__((ibaction));
- (void)zoomImageToActualSize:(id)sender __attribute__((ibaction));
- (void)zoomIn:(id)sender __attribute__((ibaction));
- (void)zoomOut:(id)sender __attribute__((ibaction));
- (void)flipImageHorizontal:(id)sender __attribute__((ibaction));
- (void)flipImageVertical:(id)sender __attribute__((ibaction));
- (void)crop:(id)sender __attribute__((ibaction));
- (void)setOverlay:(CALayer *)layer forType:(NSString *)layerType;
- (CALayer *)overlayForType:(NSString *)layerType;
- (void)scrollToPoint:(NSPoint)point;
- (void)scrollToRect:(NSRect)rect;
- (NSPoint)convertViewPointToImagePoint:(NSPoint)viewPoint;
- (NSRect)convertViewRectToImageRect:(NSRect)viewRect;
- (NSPoint)convertImagePointToViewPoint:(NSPoint)imagePoint;
- (NSRect)convertImageRectToViewRect:(NSRect)imageRect;
@end

#ifdef __cplusplus
}
#endif
