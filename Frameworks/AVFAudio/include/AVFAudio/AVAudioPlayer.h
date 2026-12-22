#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioFormat.h>
#import <AVFAudio/AVAudioSettings.h>
#import <AVFAudio/AVAudioSession.h>

@class NSData;
@class NSURL;
@class NSError;
@class AVAudioSessionChannelDescription;
@class CASpatialAudioExperience;
@protocol AVAudioPlayerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7), ios(2.2), watchos(3.0), tvos(9.0))
@interface AVAudioPlayer : NSObject {
@private
    id _impl;
}
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url fileTypeHint:(NSString * _Nullable)utiString error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
- (nullable instancetype)initWithData:(nonnull NSData *)data fileTypeHint:(NSString * _Nullable)utiString error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
- (BOOL)prepareToPlay;
- (BOOL)play;
- (BOOL)playAtTime:(NSTimeInterval)time API_AVAILABLE(macos(10.7), ios(4.0), watchos(2.0), tvos(9.0));
- (void)pause;
- (void)stop;
@property (readonly, getter=isPlaying) BOOL playing;
@property (readonly) NSUInteger numberOfChannels;
@property (readonly) NSTimeInterval duration;
@property (copy, nullable) NSString *currentDevice API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, watchos);
@property (weak, nullable) id<AVAudioPlayerDelegate> delegate;
@property (readonly, nullable) NSURL *url;
@property (readonly, nullable) NSData *data;
@property float pan API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(2.0));
@property float volume;
- (void)setVolume:(float)volume fadeDuration:(NSTimeInterval)duration API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));
@property BOOL enableRate API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(2.0));
@property float rate API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(2.0));
@property NSTimeInterval currentTime;
@property (readonly) NSTimeInterval deviceCurrentTime API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(2.0));
@property NSInteger numberOfLoops;
@property (readonly) NSDictionary<NSString *,id> * _Nonnull settings API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(2.0));
@property (readonly) AVAudioFormat * _Nonnull format API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@property (getter=isMeteringEnabled) BOOL meteringEnabled;
- (void)updateMeters;
- (float)peakPowerForChannel:(NSUInteger)channelNumber;
- (float)averagePowerForChannel:(NSUInteger)channelNumber;
@property (copy, nonatomic, nullable) NSArray<AVAudioSessionChannelDescription *> *channelAssignments API_AVAILABLE(ios(7.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (copy, nonnull) CASpatialAudioExperience *intendedSpatialExperience __attribute__((swift_private)) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, macos, tvos, watchos);
@end

@protocol AVAudioPlayerDelegate <NSObject>
@optional
- (void)audioPlayerDidFinishPlaying:(nonnull AVAudioPlayer *)player successfully:(BOOL)flag;
- (void)audioPlayerDecodeErrorDidOccur:(nonnull AVAudioPlayer *)player error:(NSError * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
