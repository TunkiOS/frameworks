#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class AVAudioTime;
/// Called when the music came to its end.
typedef void (^AVMIDIPlayerCompletionHandler)(void);

#ifdef __cplusplus
extern "C" {
#endif

/// Plays a MIDI file.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIPlayer : NSObject {
@protected
    void *_impl;
}
/// Reads a MIDI file. The sound bank isn't used here: a plain instrument plays.
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)inURL soundBankURL:(NSURL * _Nullable)bankURL error:(NSError * _Nullable * _Nullable)outError;
/// Reads what a MIDI file holds. The sound bank isn't used here: a plain instrument plays.
- (nullable instancetype)initWithData:(nonnull NSData *)data soundBankURL:(NSURL * _Nullable)bankURL error:(NSError * _Nullable * _Nullable)outError;
/// Gets ready, so that playing starts sooner.
- (void)prepareToPlay;
/// Plays, and calls a block at the end.
- (void)play:(AVMIDIPlayerCompletionHandler _Nullable)completionHandler;
/// Stops.
- (void)stop;
/// How long the music is, in seconds.
@property (readonly, nonatomic) NSTimeInterval duration;
/// Whether it plays.
@property (readonly, getter=isPlaying, nonatomic) BOOL playing;
/// How fast it plays; 1 is as usual.
@property (nonatomic) float rate;
/// Where it is, in seconds.
@property (nonatomic) NSTimeInterval currentPosition;
@end

#ifdef __cplusplus
}
#endif
