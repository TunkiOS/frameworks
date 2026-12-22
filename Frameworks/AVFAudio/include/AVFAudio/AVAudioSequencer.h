#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFAudio/AVAudioTypes.h>
#import <CoreMIDI/MIDIServices.h>

@class AVAudioUnit;
@class AVAudioTime;
@class AVAudioEngine;
@class AVMusicTrack;
@class AVAudioSequencer;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVMusicSequenceLoadOptions : NSUInteger;
typedef enum AVMusicSequenceLoadOptions AVMusicSequenceLoadOptions;

enum AVMusicSequenceLoadOptions : NSUInteger {
    AVMusicSequenceLoadSMF_PreserveTracks = 0,
    AVMusicSequenceLoadSMF_ChannelsToTracks = (1UL << 0)
};

struct _AVBeatRange {
    AVMusicTimeStamp start;
    AVMusicTimeStamp length;
};
typedef struct _AVBeatRange AVBeatRange;
typedef NSString *AVAudioSequencerInfoDictionaryKey API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos) __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyAlbum API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyApproximateDurationInSeconds API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyArtist API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyChannelLayout API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyComments API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyComposer API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyCopyright API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyEncodingApplication API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyGenre API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyISRC API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyKeySignature API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyLyricist API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyNominalBitRate API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyRecordedDate API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeySourceBitDepth API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeySourceEncoder API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeySubTitle API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyTempo API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyTimeSignature API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyTitle API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyTrackNumber API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyYear API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
typedef void (^AVAudioSequencerUserCallback)(AVMusicTrack * _Nonnull __strong, NSData * _Nonnull __strong, AVMusicTimeStamp) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioSequencer : NSObject {
@protected
    void *_impl;
}
- (nonnull instancetype)init API_UNAVAILABLE(tvos);
- (nonnull instancetype)initWithAudioEngine:(nonnull AVAudioEngine *)engine;
- (BOOL)loadFromURL:(nonnull NSURL *)fileURL options:(AVMusicSequenceLoadOptions)options error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)loadFromData:(nonnull NSData *)data options:(AVMusicSequenceLoadOptions)options error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)writeToURL:(nonnull NSURL *)fileURL SMPTEResolution:(NSInteger)resolution replaceExisting:(BOOL)replace error:(NSError * _Nullable * _Nullable)outError;
- (nonnull NSData *)dataWithSMPTEResolution:(NSInteger)SMPTEResolution error:(NSError * _Nullable * _Nullable)outError;
- (NSTimeInterval)secondsForBeats:(AVMusicTimeStamp)beats;
- (AVMusicTimeStamp)beatsForSeconds:(NSTimeInterval)seconds;
- (void)reverseEvents API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
- (nonnull AVMusicTrack *)createAndAppendTrack API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
- (BOOL)removeTrack:(nonnull AVMusicTrack *)track API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
- (void)setUserCallback:(AVAudioSequencerUserCallback _Nullable)userCallback API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NSArray<AVMusicTrack *> * _Nonnull tracks;
@property (readonly, nonatomic) AVMusicTrack * _Nonnull tempoTrack;
@property (readonly, nonatomic) NSDictionary<NSString *,id> * _Nonnull userInfo;
@end

API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioSequencer(AVAudioSequencer_Player)
@property (nonatomic) NSTimeInterval currentPositionInSeconds;
@property (nonatomic) NSTimeInterval currentPositionInBeats;
@property (readonly, getter=isPlaying, nonatomic) BOOL playing;
@property (nonatomic) float rate;
- (UInt64)hostTimeForBeats:(AVMusicTimeStamp)inBeats error:(NSError * _Nullable * _Nullable)outError;
- (AVMusicTimeStamp)beatsForHostTime:(UInt64)inHostTime error:(NSError * _Nullable * _Nullable)outError;
- (void)prepareToPlay;
- (BOOL)startAndReturnError:(NSError * _Nullable * _Nullable)outError;
- (void)stop;
@end

enum __attribute__((enum_extensibility(open))) AVMusicTrackLoopCount : NSInteger;
typedef enum AVMusicTrackLoopCount AVMusicTrackLoopCount;

enum API_AVAILABLE(macos(10.10)) AVMusicTrackLoopCount : NSInteger {
    AVMusicTrackLoopCountForever = -1
};

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVMusicTrack : NSObject {
@protected
    void *_impl;
}
@property (retain, nonatomic, nullable) AVAudioUnit *destinationAudioUnit;
@property (nonatomic) MIDIEndpointRef destinationMIDIEndpoint;
@property (nonatomic) AVBeatRange loopRange;
@property (getter=isLoopingEnabled, nonatomic) BOOL loopingEnabled;
@property (nonatomic) NSInteger numberOfLoops;
@property (nonatomic) AVMusicTimeStamp offsetTime;
@property (getter=isMuted, nonatomic) BOOL muted;
@property (getter=isSoloed, nonatomic) BOOL soloed;
@property (nonatomic) AVMusicTimeStamp lengthInBeats;
@property (nonatomic) NSTimeInterval lengthInSeconds;
@property (readonly, nonatomic) NSUInteger timeResolution;
@end

@class AVMusicEvent;
typedef void (^AVMusicEventEnumerationBlock)(AVMusicEvent * _Nonnull __strong, AVMusicTimeStamp * _Nonnull, BOOL * _Nonnull);

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMusicTrack(AVMusicTrackEditor)
@property (readwrite) BOOL usesAutomatedParameters;
- (void)addEvent:(nonnull AVMusicEvent *)event atBeat:(AVMusicTimeStamp)beat;
- (void)moveEventsInRange:(AVBeatRange)range byAmount:(AVMusicTimeStamp)beatAmount;
- (void)clearEventsInRange:(AVBeatRange)range;
- (void)cutEventsInRange:(AVBeatRange)range;
- (void)copyEventsInRange:(AVBeatRange)range fromTrack:(nonnull AVMusicTrack *)sourceTrack insertAtBeat:(AVMusicTimeStamp)insertStartBeat;
- (void)copyAndMergeEventsInRange:(AVBeatRange)range fromTrack:(nonnull AVMusicTrack *)sourceTrack mergeAtBeat:(AVMusicTimeStamp)mergeStartBeat;
- (void)enumerateEventsInRange:(AVBeatRange)range usingBlock:(nonnull AVMusicEventEnumerationBlock)block;
@end

#ifdef __cplusplus
}
#endif
