#import <QuartzCore/QuartzCore.h>
#import <QTKit/QTKitDefines.h>

@class QTCaptureSession;

NS_ASSUME_NONNULL_BEGIN

/// A layer that shows what a session captures.
@interface QTCaptureLayer : CALayer
/// A layer that shows what a session captures.
+ (nullable id)layerWithSession:(QTCaptureSession *)session;
/// Shows what a session captures.
- (nullable instancetype)initWithSession:(QTCaptureSession *)session;
/// Shows another session, or none.
- (void)setSession:(nullable QTCaptureSession *)session;
/// The session it shows.
- (nullable QTCaptureSession *)session;
@end

NS_ASSUME_NONNULL_END
