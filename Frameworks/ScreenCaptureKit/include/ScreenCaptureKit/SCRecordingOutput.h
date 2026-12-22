#pragma once
#include <os/availability.h>
#import <CoreMedia/CMTime.h>
#import <AVFoundation/AVVideoSettings.h>
#import <AVFoundation/AVMediaFormat.h>

@class SCRecordingOutput;
@class SCPreviewViewController;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0))
@interface SCRecordingOutputConfiguration : NSObject
@property (copy, nonatomic) NSURL * _Nonnull outputURL;
@property (copy, nonatomic) AVVideoCodecType _Nonnull videoCodecType;
@property (copy, nonatomic) AVFileType _Nonnull outputFileType;
@property (readonly, nonatomic) NSArray<AVVideoCodecType> * _Nonnull availableVideoCodecTypes;
@property (readonly, nonatomic) NSArray<AVFileType> * _Nonnull availableOutputFileTypes;
@property (assign, nonatomic) BOOL mixesAudioWithMicrophone API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), visionos(27.0));
@end

API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(15.0), tvos(27.0), visionos(27.0))
@protocol SCRecordingOutputDelegate <NSObject>
@optional
- (void)recordingOutputDidStartRecording:(nonnull SCRecordingOutput *)recordingOutput;
- (void)recordingOutput:(nonnull SCRecordingOutput *)recordingOutput didFailWithError:(nonnull NSError *)error;
- (void)recordingOutputDidFinishRecording:(nonnull SCRecordingOutput *)recordingOutput;
@end

API_AVAILABLE(macos(15.0), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0))
@interface SCRecordingOutput : NSObject
@property (readonly, nonatomic) CMTime recordedDuration;
@property (readonly, nonatomic) NSInteger recordedFileSize;
- (nonnull instancetype)initWithConfiguration:(nonnull SCRecordingOutputConfiguration *)recordingOutputConfiguration delegate:(nonnull id<SCRecordingOutputDelegate>)delegate;
@end

#ifdef __cplusplus
}
#endif
