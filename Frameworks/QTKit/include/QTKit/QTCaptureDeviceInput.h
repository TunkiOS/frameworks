#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTCaptureInput.h>

@class QTCaptureDevice;

NS_ASSUME_NONNULL_BEGIN

@interface QTCaptureDeviceInput : QTCaptureInput
+ (nullable id)deviceInputWithDevice:(QTCaptureDevice *)device;
- (nullable instancetype)initWithDevice:(QTCaptureDevice *)device;
- (nullable QTCaptureDevice *)device;
@end

NS_ASSUME_NONNULL_END
