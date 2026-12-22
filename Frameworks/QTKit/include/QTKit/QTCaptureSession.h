#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

@class QTCaptureInput, QTCaptureOutput;

NS_ASSUME_NONNULL_BEGIN

QTKIT_EXTERN NSString * const QTCaptureSessionRuntimeErrorNotification;
QTKIT_EXTERN NSString * const QTCaptureSessionErrorKey;

@interface QTCaptureSession : NSObject
- (NSArray *)inputs;
- (BOOL)addInput:(QTCaptureInput *)input error:(NSError **)errorPtr;
- (void)removeInput:(QTCaptureInput *)input;
- (NSArray *)outputs;
- (BOOL)addOutput:(QTCaptureOutput *)output error:(NSError **)errorPtr;
- (void)removeOutput:(QTCaptureOutput *)output;
- (BOOL)isRunning;
- (void)startRunning;
- (void)stopRunning;
@end

NS_ASSUME_NONNULL_END
