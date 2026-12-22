#import <AppKit/AppKit.h>
#import <QTKit/QTKitDefines.h>

@class CIImage;
@class QTCaptureConnection, QTCaptureSession;

NS_ASSUME_NONNULL_BEGIN

/// A view that shows what a session captures.
@interface QTCaptureView : NSView
/// The session whose pictures it shows.
- (nullable QTCaptureSession *)captureSession;
/// Shows another session, or none.
- (void)setCaptureSession:(nullable QTCaptureSession *)captureSession;
/// The connections it can show, one for each of the session's sources of pictures.
- (NSArray *)availableVideoPreviewConnections;
/// The one it shows: the first, unless another was chosen.
- (nullable QTCaptureConnection *)videoPreviewConnection;
/// Shows another. Raises an exception for one that isn't available.
- (void)setVideoPreviewConnection:(QTCaptureConnection *)videoPreviewConnection;
/// What is around the pictures: black at first. Nil leaves what is behind the view.
- (nullable NSColor *)fillColor;
/// Puts something else around the pictures.
- (void)setFillColor:(nullable NSColor *)fillColor;
/// Whether pictures keep their shape, as at first, or fill the view.
- (BOOL)preservesAspectRatio;
/// Keeps the pictures' shape, or fills the view with them.
- (void)setPreservesAspectRatio:(BOOL)preservesAspectRatio;
/// Where in the view the pictures are. Subclasses can put them elsewhere.
- (NSRect)previewBounds;
/// Who may change each picture. It isn't retained.
- (nullable id)delegate;
/// Asks another about pictures, or no one.
- (void)setDelegate:(nullable id)delegate;
@end

/// What a delegate can do.
@interface NSObject (QTCaptureView_Delegate)
/// What to show in place of a picture. Nil shows the picture as it is.
- (nullable CIImage *)view:(QTCaptureView *)view willDisplayImage:(CIImage *)image;
@end

NS_ASSUME_NONNULL_END
