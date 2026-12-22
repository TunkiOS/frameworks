#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioFormat.h>
#import <AVFAudio/AVAudioSettings.h>
#import <AVFAudio/AVAudioSession.h>

@protocol AVAudioRecorderDelegate;
@class NSURL;
@class NSError;

#ifdef __cplusplus
extern "C" {
#endif

/// Records into a file.
API_AVAILABLE(macos(10.7), ios(3.0), watchos(4.0), tvos(17.0))
@interface AVAudioRecorder : NSObject {
@private
    void *_impl;
}
/// Makes a recorder for a file with some settings.
- (nullable instancetype)initWithURL:(nonnull NSURL *)url settings:(nonnull NSDictionary<NSString *,id> *)settings error:(NSError * _Nullable * _Nullable)outError;
/// Makes a recorder for a file with a format.
- (nullable instancetype)initWithURL:(nonnull NSURL *)url format:(nonnull AVAudioFormat *)format error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.12), ios(10.0), watchos(4.0), tvos(17.0));
/// Makes the file and gets the device ready. An old file is replaced.
- (BOOL)prepareToRecord;
/// Records, or goes on.
- (BOOL)record;
/// Records once the device's time is what is given.
- (BOOL)recordAtTime:(NSTimeInterval)time API_AVAILABLE(macos(10.9), ios(6.0), watchos(4.0), tvos(17.0));
/// Records for some seconds.
- (BOOL)recordForDuration:(NSTimeInterval)duration;
/// Records for some seconds from a time of the device.
- (BOOL)recordAtTime:(NSTimeInterval)time forDuration:(NSTimeInterval)duration API_AVAILABLE(macos(10.9), ios(6.0), watchos(4.0), tvos(17.0));
/// Stops, ready to go on.
- (void)pause;
/// Stops and finishes the file.
- (void)stop;
/// Deletes the file. No while it is being written.
- (BOOL)deleteRecording;
/// Whether it records.
@property (readonly, getter=isRecording) BOOL recording;
/// Where the file is.
@property (readonly) NSURL * _Nonnull url;
/// The settings of the file.
@property (readonly) NSDictionary<NSString *,id> * _Nonnull settings;
/// The format of the file.
@property (readonly) AVAudioFormat * _Nonnull format API_AVAILABLE(ios(10.0), macos(10.12), tvos(17.0), watchos(4.0));
/// Who is told of the end.
@property (weak, nullable) id<AVAudioRecorderDelegate> delegate;
/// How much is recorded, in seconds.
@property (readonly) NSTimeInterval currentTime;
/// The time of the device, in seconds, for starting several recorders together.
@property (readonly) NSTimeInterval deviceCurrentTime API_AVAILABLE(ios(6.0), macos(10.9), tvos(17.0), watchos(4.0));
/// Whether levels are measured.
@property (getter=isMeteringEnabled) BOOL meteringEnabled;
/// Measures the levels anew, for the two methods that give them.
- (void)updateMeters;
/// The highest level of a channel at the last measuring, in decibels; -160 is silence.
- (float)peakPowerForChannel:(NSUInteger)channelNumber;
/// The average level of a channel at the last measuring, in decibels; -160 is silence.
- (float)averagePowerForChannel:(NSUInteger)channelNumber;
/// Which channels of the device are used. Nil, as nothing here can be chosen.
@property (copy, nonatomic, nullable) NSArray<AVAudioSessionChannelDescription *> *channelAssignments API_AVAILABLE(ios(7.0), tvos(17.0), watchos(4.0)) API_UNAVAILABLE(macos);
@end

/// What a recorder tells.
API_AVAILABLE(ios(3.0), macos(10.7), tvos(17.0), watchos(4.0))
@protocol AVAudioRecorderDelegate <NSObject>
@optional
/// The recording was stopped or came to its end.
- (void)audioRecorderDidFinishRecording:(nonnull AVAudioRecorder *)recorder successfully:(BOOL)flag;
/// Something couldn't be written.
- (void)audioRecorderEncodeErrorDidOccur:(nonnull AVAudioRecorder *)recorder error:(NSError * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
