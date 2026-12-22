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

API_AVAILABLE(macos(10.7), ios(3.0), watchos(4.0), tvos(17.0))
@interface AVAudioRecorder : NSObject {
@private
    void *_impl;
}
- (nullable instancetype)initWithURL:(nonnull NSURL *)url settings:(nonnull NSDictionary<NSString *,id> *)settings error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initWithURL:(nonnull NSURL *)url format:(nonnull AVAudioFormat *)format error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.12), ios(10.0), watchos(4.0), tvos(17.0));
- (BOOL)prepareToRecord;
- (BOOL)record;
- (BOOL)recordAtTime:(NSTimeInterval)time API_AVAILABLE(macos(10.9), ios(6.0), watchos(4.0), tvos(17.0));
- (BOOL)recordForDuration:(NSTimeInterval)duration;
- (BOOL)recordAtTime:(NSTimeInterval)time forDuration:(NSTimeInterval)duration API_AVAILABLE(macos(10.9), ios(6.0), watchos(4.0), tvos(17.0));
- (void)pause;
- (void)stop;
- (BOOL)deleteRecording;
@property (readonly, getter=isRecording) BOOL recording;
@property (readonly) NSURL * _Nonnull url;
@property (readonly) NSDictionary<NSString *,id> * _Nonnull settings;
@property (readonly) AVAudioFormat * _Nonnull format API_AVAILABLE(ios(10.0), macos(10.12), tvos(17.0), watchos(4.0));
@property (weak, nullable) id<AVAudioRecorderDelegate> delegate;
@property (readonly) NSTimeInterval currentTime;
@property (readonly) NSTimeInterval deviceCurrentTime API_AVAILABLE(ios(6.0), macos(10.9), tvos(17.0), watchos(4.0));
@property (getter=isMeteringEnabled) BOOL meteringEnabled;
- (void)updateMeters;
- (float)peakPowerForChannel:(NSUInteger)channelNumber;
- (float)averagePowerForChannel:(NSUInteger)channelNumber;
@property (copy, nonatomic, nullable) NSArray<AVAudioSessionChannelDescription *> *channelAssignments API_AVAILABLE(ios(7.0), tvos(17.0), watchos(4.0)) API_UNAVAILABLE(macos);
@end

API_AVAILABLE(ios(3.0), macos(10.7), tvos(17.0), watchos(4.0))
@protocol AVAudioRecorderDelegate <NSObject>
@optional
- (void)audioRecorderDidFinishRecording:(nonnull AVAudioRecorder *)recorder successfully:(BOOL)flag;
- (void)audioRecorderEncodeErrorDidOccur:(nonnull AVAudioRecorder *)recorder error:(NSError * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
