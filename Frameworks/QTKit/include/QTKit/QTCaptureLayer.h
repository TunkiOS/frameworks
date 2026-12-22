#import <QuartzCore/QuartzCore.h>
#import <QTKit/QTKitDefines.h>

@class QTCaptureSession;

NS_ASSUME_NONNULL_BEGIN

@interface QTCaptureLayer : CALayer
+ (nullable id)layerWithSession:(QTCaptureSession *)session;
- (nullable instancetype)initWithSession:(QTCaptureSession *)session;
- (void)setSession:(nullable QTCaptureSession *)session;
- (nullable QTCaptureSession *)session;
@end

NS_ASSUME_NONNULL_END
