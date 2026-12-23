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

/// Plays a file or data.
API_AVAILABLE(macos(10.7), ios(2.2), watchos(3.0), tvos(9.0))
@interface AVAudioPlayer : NSObject {
@private
    id _impl;
}
/// Opens a file; nil if it holds no sound that can be read.
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)outError;
/// Uses data that holds what a file would.
- (nullable instancetype)initWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)outError;
/// Opens a file, with a hint at its type, which isn't needed here.
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url fileTypeHint:(NSString * _Nullable)utiString error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
/// Uses data, with a hint at its type, which isn't needed here.
- (nullable instancetype)initWithData:(nonnull NSData *)data fileTypeHint:(NSString * _Nullable)utiString error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
/// Gets the device ready, so that playing starts sooner.
- (BOOL)prepareToPlay;
/// Plays from the current time.
- (BOOL)play;
/// Plays once the device's time is what is given.
- (BOOL)playAtTime:(NSTimeInterval)time API_AVAILABLE(macos(10.7), ios(4.0), watchos(2.0), tvos(9.0));
/// Stops, ready to go on.
- (void)pause;
/// Stops, and lets go of the device. The current time stays.
- (void)stop;
/// Whether it plays.
@property (readonly, getter=isPlaying) BOOL playing;
/// How many channels the sound has.
@property (readonly) NSUInteger numberOfChannels;
/// How long the sound is, in seconds.
@property (readonly) NSTimeInterval duration;
/// The name of the device to play with. It is kept; there is one device here.
@property (copy, nullable) NSString *currentDevice API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, watchos);
/// Who is told of the end.
@property (weak, nullable) id<AVAudioPlayerDelegate> delegate;
/// The file it plays; nil for data.
@property (readonly, nullable) NSURL *url;
/// The data it plays; nil for a file.
@property (readonly, nullable) NSData *data;
/// From -1, all left, to 1, all right.
@property float pan API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(2.0));
/// How loud it is, from 0 to 1.
@property float volume;
/// Moves to another volume over some seconds.
- (void)setVolume:(float)volume fadeDuration:(NSTimeInterval)duration API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));
/// Whether the rate counts.
@property BOOL enableRate API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(2.0));
/// How fast it plays, with the pitch unchanged; 1 is as usual.
@property float rate API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(2.0));
/// Where it is in the sound, in seconds.
@property NSTimeInterval currentTime;
/// The time of the device, in seconds, for starting several players together.
@property (readonly) NSTimeInterval deviceCurrentTime API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(2.0));
/// How often it is repeated after the first time; a negative number is without end.
@property NSInteger numberOfLoops;
/// The settings of the sound.
@property (readonly) NSDictionary<NSString *,id> * _Nonnull settings API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(2.0));
/// The format of the sound.
@property (readonly) AVAudioFormat * _Nonnull format API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
/// Whether levels are measured.
@property (getter=isMeteringEnabled) BOOL meteringEnabled;
/// Measures the levels anew, for the two methods that give them.
- (void)updateMeters;
/// The highest level of a channel at the last measuring, in decibels; -160 is silence.
- (float)peakPowerForChannel:(NSUInteger)channelNumber;
/// The average level of a channel at the last measuring, in decibels; -160 is silence.
- (float)averagePowerForChannel:(NSUInteger)channelNumber;
/// Which channels of the device are used. Nil, as nothing here can be chosen.
@property (copy, nonatomic, nullable) NSArray<AVAudioSessionChannelDescription *> *channelAssignments API_AVAILABLE(ios(7.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// How the sound is to be placed around somebody. It is kept, and changes nothing here.
@property (copy, nonnull) CASpatialAudioExperience *intendedSpatialExperience __attribute__((swift_private)) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, macos, tvos, watchos);
@end

/// What a player tells.
@protocol AVAudioPlayerDelegate <NSObject>
@optional
/// The sound came to its end.
- (void)audioPlayerDidFinishPlaying:(nonnull AVAudioPlayer *)player successfully:(BOOL)flag;
/// Something in the sound couldn't be read.
- (void)audioPlayerDecodeErrorDidOccur:(nonnull AVAudioPlayer *)player error:(NSError * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
