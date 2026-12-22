#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

@class QTCaptureInput, QTCaptureOutput;

NS_ASSUME_NONNULL_BEGIN

/// Posted when something goes wrong while a session runs, or when it can't start. User info has the error.
QTKIT_EXTERN NSString * const QTCaptureSessionRuntimeErrorNotification;
/// User info: the error.
QTKIT_EXTERN NSString * const QTCaptureSessionErrorKey;

/// Sends the media of its inputs to its outputs while it runs.
@interface QTCaptureSession : NSObject
/// The inputs that were added.
- (NSArray *)inputs;
/// Adds an input that no session has, for an open device that no other session uses.
- (BOOL)addInput:(QTCaptureInput *)input error:(NSError **)errorPtr;
/// Takes an input out.
- (void)removeInput:(QTCaptureInput *)input;
/// The outputs that were added.
- (NSArray *)outputs;
/// Adds an output that no session has.
- (BOOL)addOutput:(QTCaptureOutput *)output error:(NSError **)errorPtr;
/// Takes an output out. What it records ends.
- (void)removeOutput:(QTCaptureOutput *)output;
/// Whether it runs.
- (BOOL)isRunning;
/// Starts the devices.
- (void)startRunning;
/// Stops the devices, and ends what is being recorded.
- (void)stopRunning;
@end

NS_ASSUME_NONNULL_END
