#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Sounds, movies and books.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSMedia)
/// Who edited it.
@property (copy, nullable) NSArray<NSString *> *editors;
/// Who can be seen or heard.
@property (copy, nullable) NSArray<NSString *> *participants;
/// The projects that it belongs to.
@property (copy, nullable) NSArray<NSString *> *projects;
/// Where it was downloaded or received from.
@property (copy, nullable) NSArray<NSString *> *contentSources;
/// A note about it.
@property (copy, nullable) NSString *comment;
/// Who has the rights to it.
@property (copy, nullable) NSString *copyright;
/// When it was last opened.
@property (strong, nullable) NSDate *lastUsedDate;
/// When it was made.
@property (strong, nullable) NSDate *contentCreationDate;
/// When it was last changed.
@property (strong, nullable) NSDate *contentModificationDate;
/// When it came to this place.
@property (strong, nullable) NSDate *addedDate;
/// When it was downloaded.
@property (strong, nullable) NSDate *downloadedDate;
/// How many seconds it takes.
@property (strong, nullable) NSNumber *duration;
/// The contacts it has to do with.
@property (copy, nullable) NSArray<NSString *> *contactKeywords;
/// How it is encoded.
@property (copy, nullable) NSArray<NSString *> *codecs;
/// What is in it, such as sound or video.
@property (copy, nullable) NSArray<NSString *> *mediaTypes;
/// Whether it can be played while it is loaded.
@property (getter=isStreamable, strong, nullable) NSNumber *streamable;
/// How many bits a second takes.
@property (strong, nullable) NSNumber *totalBitRate;
/// How many bits a second of the image takes.
@property (strong, nullable) NSNumber *videoBitRate;
/// How many bits a second of the sound takes.
@property (strong, nullable) NSNumber *audioBitRate;
/// How it reaches the user, such as fast start.
@property (strong, nullable) NSNumber *deliveryType;
/// The organizations behind it.
@property (copy, nullable) NSArray<NSString *> *organizations;
/// What part those have in it.
@property (copy, nullable) NSString *role;
/// The languages in it.
@property (copy, nullable) NSArray<NSString *> *languages;
/// What may be done with it.
@property (copy, nullable) NSString *rights;
/// Who published it.
@property (copy, nullable) NSArray<NSString *> *publishers;
/// Who else took part.
@property (copy, nullable) NSArray<NSString *> *contributors;
/// The time or place that it is about.
@property (copy, nullable) NSArray<NSString *> *coverage;
/// The user's rating, from 0 to 5.
@property (strong, nullable) NSNumber *rating;
/// What the rating is about.
@property (copy, nullable) NSString *ratingDescription;
/// How often it was played.
@property (strong, nullable) NSNumber *playCount;
/// More to know about it.
@property (copy, nullable) NSString *information;
/// Who directed it.
@property (copy, nullable) NSString *director;
/// Who produced it.
@property (copy, nullable) NSString *producer;
/// The genre.
@property (copy, nullable) NSString *genre;
/// Who plays in it.
@property (copy, nullable) NSArray<NSString *> *performers;
/// What it was before it was a file.
@property (copy, nullable) NSString *originalFormat;
/// Where it was before it was a file.
@property (copy, nullable) NSString *originalSource;
/// Whether it is on this device.
@property (getter=isLocal, strong, nullable) NSNumber *local;
/// Whether it is only for adults.
@property (strong, nullable) NSNumber *contentRating;
/// Where it can be found on the web.
@property (strong, nullable) NSURL *URL;
@end

/// Music.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSMusic)
/// How many samples a second has.
@property (strong, nullable) NSNumber *audioSampleRate;
/// How many channels it has.
@property (strong, nullable) NSNumber *audioChannelCount;
/// How many beats a minute has.
@property (strong, nullable) NSNumber *tempo;
/// The key, such as C or G#m.
@property (copy, nullable) NSString *keySignature;
/// The time, such as 4/4.
@property (copy, nullable) NSString *timeSignature;
/// The program that encoded it.
@property (copy, nullable) NSString *audioEncodingApplication;
/// Who wrote the music.
@property (copy, nullable) NSString *composer;
/// Who wrote the words.
@property (copy, nullable) NSString *lyricist;
/// The album.
@property (copy, nullable) NSString *album;
/// Who plays it.
@property (copy, nullable) NSString *artist;
/// Its number on the album.
@property (strong, nullable) NSNumber *audioTrackNumber;
/// When it was recorded.
@property (strong, nullable) NSDate *recordingDate;
/// The genre.
@property (copy, nullable) NSString *musicalGenre;
/// Whether it is a General MIDI sequence.
@property (getter=isGeneralMIDISequence, strong, nullable) NSNumber *generalMIDISequence;
/// The kind of instrument.
@property (copy, nullable) NSString *musicalInstrumentCategory;
/// The instrument.
@property (copy, nullable) NSString *musicalInstrumentName;
@end

#ifdef __cplusplus
}
#endif
