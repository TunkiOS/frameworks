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

/// How a MIDI file becomes tracks.
enum AVMusicSequenceLoadOptions : NSUInteger {
    /// Each track of the file is one.
    AVMusicSequenceLoadSMF_PreserveTracks = 0,
    /// Each channel is one.
    AVMusicSequenceLoadSMF_ChannelsToTracks = (1UL << 0)
};

/// Some beats.
struct _AVBeatRange {
    /// The first beat.
    AVMusicTimeStamp start;
    /// How many beats there are.
    AVMusicTimeStamp length;
};
/// Some beats.
typedef struct _AVBeatRange AVBeatRange;
/// Makes a range out of where it starts and how long it is, in beats.
NS_INLINE AVBeatRange AVMakeBeatRange(AVMusicTimeStamp start, AVMusicTimeStamp length) { return (AVBeatRange){start, length}; }
/// The names of what is known about a piece of music.
typedef NSString *AVAudioSequencerInfoDictionaryKey API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos) __attribute__((swift_wrapper(enum)));
/// The music's album.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyAlbum API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// About how long it is, in seconds.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyApproximateDurationInSeconds API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's artist.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyArtist API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's channel layout.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyChannelLayout API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's comments.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyComments API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's composer.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyComposer API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's copyright.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyCopyright API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's encoding application.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyEncodingApplication API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's genre.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyGenre API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's ISRC.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyISRC API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's key signature.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyKeySignature API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's lyricist.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyLyricist API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's nominal bit rate.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyNominalBitRate API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's recorded date.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyRecordedDate API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's source bit depth.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeySourceBitDepth API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's source encoder.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeySourceEncoder API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's sub title.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeySubTitle API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's tempo.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyTempo API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's time signature.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyTimeSignature API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's title.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyTitle API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's track number.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyTrackNumber API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The music's year.
__attribute__((visibility("default"))) extern AVAudioSequencerInfoDictionaryKey AVAudioSequencerInfoDictionaryKeyYear API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// Gets the data of a user event of a track when it is its turn.
typedef void (^AVAudioSequencerUserCallback)(AVMusicTrack * _Nonnull __strong, NSData * _Nonnull __strong, AVMusicTimeStamp) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);

/// Plays the notes of a MIDI file with an engine's instruments.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioSequencer : NSObject {
@protected
    void *_impl;
}
/// Makes one without an engine, which can hold music and not play it.
- (nonnull instancetype)init API_UNAVAILABLE(tvos);
/// Makes one for the instruments of an engine.
- (nonnull instancetype)initWithAudioEngine:(nonnull AVAudioEngine *)engine;
/// Reads a MIDI file, instead of what there is.
- (BOOL)loadFromURL:(nonnull NSURL *)fileURL options:(AVMusicSequenceLoadOptions)options error:(NSError * _Nullable * _Nullable)outError;
/// Reads what a MIDI file holds, instead of what there is.
- (BOOL)loadFromData:(nonnull NSData *)data options:(AVMusicSequenceLoadOptions)options error:(NSError * _Nullable * _Nullable)outError;
/// Writes a MIDI file, with beats, or with steps of time if there is a resolution.
- (BOOL)writeToURL:(nonnull NSURL *)fileURL SMPTEResolution:(NSInteger)resolution replaceExisting:(BOOL)replace error:(NSError * _Nullable * _Nullable)outError;
/// What such a file would hold.
- (nonnull NSData *)dataWithSMPTEResolution:(NSInteger)SMPTEResolution error:(NSError * _Nullable * _Nullable)outError;
/// When a beat is, with the tempos before it.
- (NSTimeInterval)secondsForBeats:(AVMusicTimeStamp)beats;
/// The beat at a time.
- (AVMusicTimeStamp)beatsForSeconds:(NSTimeInterval)seconds;
/// Turns the music around, the last note first.
- (void)reverseEvents API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// Adds a track without events.
- (nonnull AVMusicTrack *)createAndAppendTrack API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// Takes a track out. No if it isn't one of these.
- (BOOL)removeTrack:(nonnull AVMusicTrack *)track API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// Sets what gets the data of user events.
- (void)setUserCallback:(AVAudioSequencerUserCallback _Nullable)userCallback API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The tracks, without that of the tempo.
@property (readonly, nonatomic) NSArray<AVMusicTrack *> * _Nonnull tracks;
/// The track that holds the tempos.
@property (readonly, nonatomic) AVMusicTrack * _Nonnull tempoTrack;
/// What the file says about the music.
@property (readonly, nonatomic) NSDictionary<NSString *,id> * _Nonnull userInfo;
@end

/// What plays it.
API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioSequencer(AVAudioSequencer_Player)
/// Where it is, in seconds.
@property (nonatomic) NSTimeInterval currentPositionInSeconds;
/// Where it is, in beats.
@property (nonatomic) NSTimeInterval currentPositionInBeats;
/// Whether it plays.
@property (readonly, getter=isPlaying, nonatomic) BOOL playing;
/// How fast it plays; 1 is as usual.
@property (nonatomic) float rate;
/// The host time of a beat, while it plays.
- (UInt64)hostTimeForBeats:(AVMusicTimeStamp)inBeats error:(NSError * _Nullable * _Nullable)outError;
/// The beat at a host time, while it plays.
- (AVMusicTimeStamp)beatsForHostTime:(UInt64)inHostTime error:(NSError * _Nullable * _Nullable)outError;
/// Gets ready, so that playing starts sooner.
- (void)prepareToPlay;
/// Plays from the current position. The engine has to run.
- (BOOL)startAndReturnError:(NSError * _Nullable * _Nullable)outError;
/// Stops, and stays where it is.
- (void)stop;
@end

enum __attribute__((enum_extensibility(open))) AVMusicTrackLoopCount : NSInteger;
typedef enum AVMusicTrackLoopCount AVMusicTrackLoopCount;

/// How often a track is repeated.
enum API_AVAILABLE(macos(10.10)) AVMusicTrackLoopCount : NSInteger {
    /// Without end.
    AVMusicTrackLoopCountForever = -1
};

/// The events of one voice.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVMusicTrack : NSObject {
@protected
    void *_impl;
}
/// The instrument that plays them.
@property (retain, nonatomic, nullable) AVAudioUnit *destinationAudioUnit;
/// The MIDI device or program that gets them instead.
@property (nonatomic) MIDIEndpointRef destinationMIDIEndpoint;
/// The beats that are repeated.
@property (nonatomic) AVBeatRange loopRange;
/// Whether they are.
@property (getter=isLoopingEnabled, nonatomic) BOOL loopingEnabled;
/// How often; negative is without end, and 0 isn't allowed.
@property (nonatomic) NSInteger numberOfLoops;
/// How many beats the track starts later.
@property (nonatomic) AVMusicTimeStamp offsetTime;
/// Whether it is silent.
@property (getter=isMuted, nonatomic) BOOL muted;
/// Whether only it and others like it are heard.
@property (getter=isSoloed, nonatomic) BOOL soloed;
/// How long it is, at least to the end of its last event.
@property (nonatomic) AVMusicTimeStamp lengthInBeats;
/// The same in seconds.
@property (nonatomic) NSTimeInterval lengthInSeconds;
/// The steps in a beat. Only the tempo track knows it.
@property (readonly, nonatomic) NSUInteger timeResolution;
@end

@class AVMusicEvent;
/// Gets an event and its beat, and can move the event or have it removed.
typedef void (^AVMusicEventEnumerationBlock)(AVMusicEvent * _Nonnull __strong, AVMusicTimeStamp * _Nonnull, BOOL * _Nonnull);

/// What changes the events.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMusicTrack(AVMusicTrackEditor)
/// Whether changes of parameters go from one to the next in a line. It is kept, and changes nothing here.
@property (readwrite) BOOL usesAutomatedParameters;
/// Adds an event. The tempo track takes tempos only, and no other does.
- (void)addEvent:(nonnull AVMusicEvent *)event atBeat:(AVMusicTimeStamp)beat;
/// Moves some events by a number of beats.
- (void)moveEventsInRange:(AVBeatRange)range byAmount:(AVMusicTimeStamp)beatAmount;
/// Removes some events.
- (void)clearEventsInRange:(AVBeatRange)range;
/// Removes some events and moves up what is behind them.
- (void)cutEventsInRange:(AVBeatRange)range;
/// Copies events to a beat, and makes room for them.
- (void)copyEventsInRange:(AVBeatRange)range fromTrack:(nonnull AVMusicTrack *)sourceTrack insertAtBeat:(AVMusicTimeStamp)insertStartBeat;
/// Copies events to a beat, among those that are there.
- (void)copyAndMergeEventsInRange:(AVBeatRange)range fromTrack:(nonnull AVMusicTrack *)sourceTrack mergeAtBeat:(AVMusicTimeStamp)mergeStartBeat;
/// Calls a block with each event, in order.
- (void)enumerateEventsInRange:(AVBeatRange)range usingBlock:(nonnull AVMusicEventEnumerationBlock)block;
@end

#ifdef __cplusplus
}
#endif
