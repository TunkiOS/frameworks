#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSMedia)
@property (copy, nullable) NSArray<NSString *> *editors;
@property (copy, nullable) NSArray<NSString *> *participants;
@property (copy, nullable) NSArray<NSString *> *projects;
@property (copy, nullable) NSArray<NSString *> *contentSources;
@property (copy, nullable) NSString *comment;
@property (copy, nullable) NSString *copyright;
@property (strong, nullable) NSDate *lastUsedDate;
@property (strong, nullable) NSDate *contentCreationDate;
@property (strong, nullable) NSDate *contentModificationDate;
@property (strong, nullable) NSDate *addedDate;
@property (strong, nullable) NSDate *downloadedDate;
@property (strong, nullable) NSNumber *duration;
@property (copy, nullable) NSArray<NSString *> *contactKeywords;
@property (copy, nullable) NSArray<NSString *> *codecs;
@property (copy, nullable) NSArray<NSString *> *mediaTypes;
@property (getter=isStreamable, strong, nullable) NSNumber *streamable;
@property (strong, nullable) NSNumber *totalBitRate;
@property (strong, nullable) NSNumber *videoBitRate;
@property (strong, nullable) NSNumber *audioBitRate;
@property (strong, nullable) NSNumber *deliveryType;
@property (copy, nullable) NSArray<NSString *> *organizations;
@property (copy, nullable) NSString *role;
@property (copy, nullable) NSArray<NSString *> *languages;
@property (copy, nullable) NSString *rights;
@property (copy, nullable) NSArray<NSString *> *publishers;
@property (copy, nullable) NSArray<NSString *> *contributors;
@property (copy, nullable) NSArray<NSString *> *coverage;
@property (strong, nullable) NSNumber *rating;
@property (copy, nullable) NSString *ratingDescription;
@property (strong, nullable) NSNumber *playCount;
@property (copy, nullable) NSString *information;
@property (copy, nullable) NSString *director;
@property (copy, nullable) NSString *producer;
@property (copy, nullable) NSString *genre;
@property (copy, nullable) NSArray<NSString *> *performers;
@property (copy, nullable) NSString *originalFormat;
@property (copy, nullable) NSString *originalSource;
@property (getter=isLocal, strong, nullable) NSNumber *local;
@property (strong, nullable) NSNumber *contentRating;
@property (strong, nullable) NSURL *URL;
@end

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSMusic)
@property (strong, nullable) NSNumber *audioSampleRate;
@property (strong, nullable) NSNumber *audioChannelCount;
@property (strong, nullable) NSNumber *tempo;
@property (copy, nullable) NSString *keySignature;
@property (copy, nullable) NSString *timeSignature;
@property (copy, nullable) NSString *audioEncodingApplication;
@property (copy, nullable) NSString *composer;
@property (copy, nullable) NSString *lyricist;
@property (copy, nullable) NSString *album;
@property (copy, nullable) NSString *artist;
@property (strong, nullable) NSNumber *audioTrackNumber;
@property (strong, nullable) NSDate *recordingDate;
@property (copy, nullable) NSString *musicalGenre;
@property (getter=isGeneralMIDISequence, strong, nullable) NSNumber *generalMIDISequence;
@property (copy, nullable) NSString *musicalInstrumentCategory;
@property (copy, nullable) NSString *musicalInstrumentName;
@end

#ifdef __cplusplus
}
#endif
