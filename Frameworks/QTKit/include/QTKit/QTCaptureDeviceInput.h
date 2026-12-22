#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTCaptureInput.h>

@class QTCaptureDevice;

NS_ASSUME_NONNULL_BEGIN

/// Brings the media of a device into a session.
@interface QTCaptureDeviceInput : QTCaptureInput
/// An input for a device, which must be open.
+ (nullable id)deviceInputWithDevice:(QTCaptureDevice *)device;
/// Raises an exception if the device isn't open.
- (nullable instancetype)initWithDevice:(QTCaptureDevice *)device;
/// The device.
- (nullable QTCaptureDevice *)device;
@end

NS_ASSUME_NONNULL_END
