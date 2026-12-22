#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTCaptureOutput.h>

NS_ASSUME_NONNULL_BEGIN

/// Plays the sound of a session.
@interface QTCaptureAudioPreviewOutput : QTCaptureOutput
/// Core Audio's identifier of the device that plays it. Nil, as at first, is for the default one.
- (nullable NSString *)outputDeviceUniqueID;
/// Plays it on another device.
- (void)setOutputDeviceUniqueID:(nullable NSString *)uniqueID;
/// From 0, which is silent, to 1, which it is at first.
- (float)volume;
/// Makes it louder or softer. The sound of other outputs stays as it is.
- (void)setVolume:(float)volume;
@end

NS_ASSUME_NONNULL_END
