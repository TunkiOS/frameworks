#import <AppKit/AppKit.h>
#import <QTKit/QTKitDefines.h>

@class CIImage;
@class QTCaptureConnection, QTCaptureSession;

NS_ASSUME_NONNULL_BEGIN

@interface QTCaptureView : NSView
- (nullable QTCaptureSession *)captureSession;
- (void)setCaptureSession:(QTCaptureSession *)captureSession;
- (NSArray *)availableVideoPreviewConnections;
- (nullable QTCaptureConnection *)videoPreviewConnection;
- (void)setVideoPreviewConnection:(QTCaptureConnection *)videoPreviewConnection;
- (nullable NSColor *)fillColor;
- (void)setFillColor:(nullable NSColor *)fillColor;
- (BOOL)preservesAspectRatio;
- (void)setPreservesAspectRatio:(BOOL)preservesAspectRatio;
- (NSRect)previewBounds;
- (nullable id)delegate;
- (void)setDelegate:(nullable id)delegate;
@end

@interface NSObject (QTCaptureView_Delegate)
- (nullable CIImage *)view:(QTCaptureView *)view willDisplayImage:(CIImage *)image;
@end

NS_ASSUME_NONNULL_END
