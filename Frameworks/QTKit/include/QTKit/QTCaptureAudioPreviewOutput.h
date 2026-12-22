#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTCaptureOutput.h>

NS_ASSUME_NONNULL_BEGIN

@interface QTCaptureAudioPreviewOutput : QTCaptureOutput
- (nullable NSString *)outputDeviceUniqueID;
- (void)setOutputDeviceUniqueID:(nullable NSString *)uniqueID;
- (float)volume;
- (void)setVolume:(float)volume;
@end

NS_ASSUME_NONNULL_END
