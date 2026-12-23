// What the Objective-C classes and the Swift behind them share. None of it is exported.
#import <AVFoundation/AVFoundation.h>
#import <QuartzCore/QuartzCore.h>

#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#define HIDDEN __attribute__((visibility("hidden")))

@class AVFXMovie, AVFXTrack, AVFXFormat, AVFXSample, AVFXPicture, AVFXRamps, AVFXLoader;

#pragma mark Errors

/// Throws an exception that says which method refused what.
#define THROW(exception, text, ...) [NSException raise:exception format:@"*** -[%@ %@] " text, self.class, NSStringFromSelector(_cmd), ##__VA_ARGS__]
#define REFUSE(text, ...) THROW(NSInvalidArgumentException, text, ##__VA_ARGS__)
/// An error with the words that belong to its code. The status of a lower layer is zero where there is none.
HIDDEN extern NSError *AVFXError(AVError code, OSStatus status, NSDictionary *more);
/// Sets an error, for a method that fails. Always NO.
HIDDEN extern BOOL AVFXFail(NSError **error, AVError code, OSStatus status);
/// Runs something on a thread of its own, as the callbacks of slow work come.
HIDDEN extern void AVFXAsync(dispatch_block_t body);

#pragma mark Media

/// What samples are: pictures, sound or something else, and of what kind.
HIDDEN @interface AVFXFormat : NSObject
+ (AVFXFormat *)pictures:(uint32_t)codec width:(int32_t)width height:(int32_t)height settings:(NSData *)settings;
+ (AVFXFormat *)sound:(const AudioStreamBasicDescription *)description cookie:(NSData *)cookie;
@property (readonly) uint32_t type, codec;
@property (readonly) int32_t width, height, horizontalSpacing, verticalSpacing;
/// What the decoder needs to know, and the name of the atom a movie has it in.
@property (readonly) NSData *settings;
@property (readonly) NSString *settingsName;
/// Names of the colors as movies number them. Two means unknown.
@property (readonly) NSInteger primaries, transfer, matrix;
@property (readonly) uint32_t channelLayout;
- (void)getDescription:(AudioStreamBasicDescription *)description;
@end
/// A format as Core Media has it. The caller owns it. NULL for one that can't be told.
HIDDEN extern CMFormatDescriptionRef AVFXCopyDescription(AVFXFormat *format) CF_RETURNS_RETAINED;
HIDDEN extern AVFXFormat *AVFXFormatOf(CMFormatDescriptionRef description);

/// A picture in memory.
HIDDEN @interface AVFXPicture : NSObject
/// Pixels are copied. Nil for a kind that isn't known.
+ (AVFXPicture *)width:(NSInteger)width height:(NSInteger)height kind:(uint32_t)kind planes:(const void *const *)planes rows:(const size_t *)rows;
@property (readonly) NSInteger width, height;
/// Kinds that are asked for by a number a pixel buffer has.
+ (BOOL)knows:(uint32_t)kind;
@property (readonly) uint32_t kind;
@property (readonly) NSInteger planeCount;
- (void)copyPlane:(NSInteger)plane to:(void *)bytes row:(size_t)row rows:(size_t)count;
/// The picture in other pixels and another size, zero for its own. Turned as a matrix of a movie says.
- (AVFXPicture *)as:(uint32_t)kind width:(NSInteger)width height:(NSInteger)height;
@end
HIDDEN extern CVPixelBufferRef AVFXCopyPixels(AVFXPicture *picture, NSDictionary *attributes) CF_RETURNS_RETAINED;
HIDDEN extern AVFXPicture *AVFXPictureOf(CVPixelBufferRef pixels);
HIDDEN extern CGImageRef AVFXCopyImage(AVFXPicture *picture) CF_RETURNS_RETAINED;

/// One or more samples: coded bytes, or a picture.
HIDDEN @interface AVFXSample : NSObject
+ (AVFXSample *)data:(NSData *)data format:(AVFXFormat *)format count:(NSInteger)count sizes:(const size_t *)sizes sizeCount:(NSInteger)sizeCount
                  at:(CMTime)time decodedAt:(CMTime)decodeTime lasting:(CMTime)duration isSync:(BOOL)isSync;
@property (readonly) AVFXFormat *format;
@property (readonly) NSData *data;
@property (readonly) AVFXPicture *picture;
@property (readonly) CMTime time, decodeTime, duration;
@property (readonly) NSInteger count;
@property (readonly) NSArray<NSNumber *> *sizes;
@property (readonly) BOOL isSync, isHidden;
@end
HIDDEN extern CMSampleBufferRef AVFXCopySampleBuffer(AVFXSample *sample, CMFormatDescriptionRef description) CF_RETURNS_RETAINED;
HIDDEN extern AVFXSample *AVFXSampleOf(CMSampleBufferRef buffer);

/// A track of an opened movie.
HIDDEN @interface AVFXTrack : NSObject
@property (readonly) int32_t trackID, timescale;
@property (readonly) uint32_t type;
@property (readonly) AVFXFormat *format;
@property (readonly) CMTime duration, pictureDuration;
@property (readonly) BOOL isEnabled, reorders;
@property (readonly) int64_t byteCount;
@property (readonly) double bitRate, rate, volume;
@property (readonly) NSString *language;
@property (readonly) CGSize size;
@property (readonly) CGAffineTransform transform;
@property (readonly) int32_t chapterTrack;
@property (readonly) NSArray<AVMetadataItem *> *metadata;
- (CMTime)sampleTimeAt:(CMTime)time;
@end
/// An opened movie.
HIDDEN @interface AVFXMovie : NSObject
/// Nil where it can't be used. The fault is one for what isn't there and two for what isn't a movie.
+ (AVFXMovie *)open:(NSString *)location loader:(AVFXLoader *)loader fault:(NSInteger *)fault;
@property (readonly) NSArray<AVFXTrack *> *tracks;
@property (readonly) CMTime duration;
@property (readonly) NSArray<AVMetadataItem *> *metadata;
@property (readonly) NSInteger chapterCount;
- (NSString *)chapter:(NSInteger)index range:(CMTimeRange *)range;
@end

#pragma mark Metadata

/// The names of metadata: in `space/key` form, by parts, and the common name.
HIDDEN extern NSString *AVFXIdentifier(id key, NSString *space) NS_RETURNS_RETAINED;
HIDDEN extern NSString *AVFXIdentifierSpace(NSString *identifier) NS_RETURNS_RETAINED;
HIDDEN extern id AVFXIdentifierKey(NSString *identifier) NS_RETURNS_RETAINED;
HIDDEN extern NSString *AVFXCommonKey(NSString *identifier) NS_RETURNS_RETAINED;
HIDDEN extern BOOL AVFXIsForSharing(NSString *identifier);
/// The places of tags in the order of the languages that are preferred. NSNull stands for no tag.
HIDDEN extern NSArray<NSNumber *> *AVFXSortLanguages(NSArray *tags, NSArray<NSString *> *languages) NS_RETURNS_RETAINED;
HIDDEN extern NSString *AVFXLanguageTag(NSString *code) NS_RETURNS_RETAINED;
HIDDEN extern NSString *AVFXLanguageCode(NSString *tag) NS_RETURNS_RETAINED;

/// What an item of metadata is made of.
HIDDEN @interface AVFXItem : NSObject <NSCopying>
@property (copy) NSString *space, *tag, *dataType;
@property (copy) id key;
@property (copy) id value;
@property (copy) NSLocale *locale;
@property CMTime time, duration;
@property (copy) NSDictionary *extra;
@property (copy) NSDate *start;
/// Gives the value when it is asked for, and what came of that.
@property (copy) void (^handler)(AVMetadataItemValueRequest *);
@property AVKeyValueStatus status;
@property (strong) NSError *error;
@end
@interface AVMetadataItem ()
- (instancetype)initWithState:(AVFXItem *)state;
@property (readonly) AVFXItem *state;
@end
/// An item of a file.
HIDDEN extern AVMetadataItem *AVFXMakeItem(NSString *space, id key, id value, NSString *tag, NSString *dataType, NSDictionary *extra);

#pragma mark Assets

@interface AVAsset ()
/// The movie behind the asset, opened when it is first needed. Nil for a composition, and where it can't be used, which the error tells.
@property (readonly) AVFXMovie *movie;
@property (readonly) NSError *fault;
@property (readonly) BOOL isUsable;
/// Opens the movie on another thread, and then gives a handler a value, or the error.
- (void)load:(void (^)(id value, NSError *error))handler value:(id (^)(void))value;
/// Says that a property's value is there.
- (void)note:(NSString *)key;
@end
@interface AVAssetTrack ()
- (instancetype)initWithAsset:(AVAsset *)asset core:(AVFXTrack *)core;
@property (readonly) AVFXTrack *core;
/// Where the movie is, which is known for as long as the track is there.
@property (readonly) NSURL *location;
@end
@interface AVURLAsset ()
@property (readonly) Class trackClass;
@end
@interface AVAssetCache ()
+ (AVAssetCache *)made;
@end
@interface AVAssetTrackGroup ()
- (instancetype)initWithNumbers:(NSArray<NSNumber *> *)numbers;
@end
@interface AVAssetTrackSegment ()
- (instancetype)initWithMapping:(CMTimeMapping)mapping;
@end
@interface AVMediaSelectionGroup ()
- (instancetype)initWithAsset:(AVAsset *)asset options:(NSArray<AVMediaSelectionOption *> *)options characteristic:(NSString *)characteristic number:(NSInteger)number;
@property (readonly) NSString *characteristic;
@property (readonly) NSInteger number;
@end
@interface AVMediaSelectionOption ()
- (instancetype)initWithTrack:(AVAssetTrack *)track group:(NSInteger)group isDefault:(BOOL)isDefault;
@property (readonly) AVAssetTrack *track;
@property (readonly) BOOL isDefault;
@end
@interface AVMediaSelection ()
- (instancetype)initWithAsset:(AVAsset *)asset;
/// The options that were chosen, by the characteristics of their groups. NSNull stands for none.
@property (readonly) NSDictionary<NSString *, id> *choices;
/// Chooses, for a player. Nil chooses nothing.
- (void)choose:(AVMediaSelectionOption *)option in:(AVMediaSelectionGroup *)group;
- (void)chooseAutomaticallyIn:(AVMediaSelectionGroup *)group;
@end
/// The kinds of files that can be opened, by their type identifiers or as servers name them.
HIDDEN extern NSArray<NSString *> *AVFXReadableTypes(BOOL isMIME) NS_RETURNS_RETAINED;
HIDDEN extern BOOL AVFXCanPlay(NSString *extendedMIMEType);

/// Gives the bytes of a movie as they are asked for. The function returns how many it gave, zero at the end and less where it failed.
HIDDEN @interface AVFXLoader : NSObject
+ (AVFXLoader *)size:(int64_t)size read:(NSInteger (^)(void *bytes, NSInteger count, int64_t offset))read;
@end
@interface AVAssetResourceLoader ()
+ (AVAssetResourceLoader *)made;
/// Asks the program for what is at an address. It may name another one instead. Nil where it did neither.
- (AVFXLoader *)load:(NSURL **)location error:(NSError **)error;
- (void)cancel;
@end
@interface AVAssetResourceLoadingContentInformationRequest ()
+ (AVAssetResourceLoadingContentInformationRequest *)made;
@end
@interface AVAssetResourceLoadingRequestor ()
+ (AVAssetResourceLoadingRequestor *)made;
@end

#pragma mark Compositions

/// The segments of a composition's track, and the movies they are from.
HIDDEN @interface AVFXEdits : NSObject <NSCopying>
@property (readonly) NSInteger count;
@property (readonly) CMTime duration;
/// What a segment is. Its address is nil where it is empty.
- (NSURL *)segment:(NSInteger)index track:(int32_t *)track mapping:(CMTimeMapping *)mapping;
/// The place of the segment at a time. Less than zero where there is none.
- (NSInteger)indexAt:(CMTime)time;
/// Adds a segment at the end, as it is given.
- (void)append:(NSURL *)location track:(int32_t)track mapping:(CMTimeMapping)mapping;
/// The number of what is wrong with the segments, from one on, or zero.
@property (readonly) NSInteger fault;
/// Puts in a part of a movie's track, or of another composition's.
- (void)insert:(CMTimeRange)range track:(AVFXTrack *)track location:(NSURL *)location at:(CMTime)time;
- (void)insert:(CMTimeRange)range edits:(AVFXEdits *)edits at:(CMTime)time;
- (void)insertEmpty:(CMTimeRange)range;
- (void)remove:(CMTimeRange)range;
- (void)scale:(CMTimeRange)range to:(CMTime)duration;
/// The tracks that the segments are from, each once.
@property (readonly) NSArray<AVFXTrack *> *sources;
/// The mean of a rate of the sources, over the time in which there is something.
- (double)meanOfRates:(BOOL)isPictures;
- (CMTime)sampleTimeAt:(CMTime)time;
@end
@interface AVCompositionTrack ()
- (instancetype)initWithAsset:(AVAsset *)asset trackID:(CMPersistentTrackID)trackID type:(AVMediaType)type edits:(AVFXEdits *)edits;
@property (readonly) AVFXEdits *edits;
- (AVCompositionTrack *)as:(Class)class of:(AVAsset *)asset;
@end
@interface AVCompositionTrackFormatDescriptionReplacement ()
- (instancetype)initWithOriginal:(CMFormatDescriptionRef)original replacement:(CMFormatDescriptionRef)replacement;
@end
@interface AVComposition ()
- (instancetype)initWithOptions:(NSDictionary *)options;
@end

#pragma mark Reading

/// The volume of a track over time.
HIDDEN @interface AVFXRamps : NSObject <NSCopying>
@property (readonly) BOOL isEmpty;
/// NO where there is one at that time already.
- (BOOL)from:(float)start to:(float)end over:(CMTimeRange)range;
- (void)set:(float)volume at:(CMTime)time;
- (BOOL)at:(CMTime)time from:(float *)start to:(float *)end range:(CMTimeRange *)range;
@end
@interface AVAudioMixInputParameters ()
@property (readonly) AVFXRamps *ramps;
@end

/// The tracks of an asset, ready to be played or read.
HIDDEN @interface AVFXFilm : NSObject
/// Tracks may be of a movie or of a composition. Nil where there are none that can be read.
+ (AVFXFilm *)filmOf:(NSArray<AVAssetTrack *> *)tracks;
@property (readonly) CMTime duration;
@end

/// Gives the samples of an asset one after another.
HIDDEN @interface AVFXReading : NSObject
/// Coded, as the file has them.
+ (AVFXReading *)samplesOf:(AVFXFilm *)film track:(int32_t)track range:(CMTimeRange)range;
/// Decoded, in a kind of pixels and a size. Zeros are for the movie's own.
+ (AVFXReading *)picturesOf:(AVFXFilm *)film track:(int32_t)track range:(CMTimeRange)range kind:(uint32_t)kind width:(NSInteger)width height:(NSInteger)height;
/// Decoded and mixed. The settings are those of a program.
+ (AVFXReading *)soundOf:(AVFXFilm *)film tracks:(NSArray<NSNumber *> *)tracks ramps:(NSArray<AVFXRamps *> *)ramps range:(CMTimeRange)range settings:(NSDictionary *)settings;
/// Nil at the end, and where it failed.
- (AVFXSample *)next;
@property (readonly) BOOL failed;
@end
/// The volumes that a mix has for some tracks, in their order.
HIDDEN extern NSArray<AVFXRamps *> *AVFXRampsOf(AVAudioMix *mix, NSArray<AVAssetTrack *> *tracks);

/// Finds pictures at any times.
HIDDEN @interface AVFXPictures : NSObject
+ (AVFXPictures *)picturesOf:(AVFXFilm *)film;
@property (readonly) BOOL isEmpty;
@property (readonly) CMTime duration;
/// The picture at a time, of a kind and size that may be zero, and when it starts. A time that isn't a picture's own may take the last one that is complete by itself.
- (AVFXPicture *)pictureAt:(CMTime)time kind:(uint32_t)kind width:(NSInteger)width height:(NSInteger)height start:(CMTime *)start;
@property (readonly) CMTime end;
- (CMTime)step:(NSInteger)count from:(CMTime)time;
/// When the next picture after a time starts. Invalid after the last.
- (CMTime)timeAfter:(CMTime)time;
@end
@interface AVFXPicture ()
- (AVFXPicture *)turned:(CGAffineTransform)transform;
@end
/// The size of a picture within a limit. A zero side has none.
HIDDEN extern CGSize AVFXLimitedSize(CGSize size, CGSize limit);

#pragma mark Writing

/// Writes a file.
HIDDEN @interface AVFXMaker : NSObject
/// The kind of file by its type. NO for one that can't be written.
+ (BOOL)canWrite:(NSString *)type;
+ (NSArray<NSString *> *)types;
+ (BOOL)isSound:(NSString *)type;
+ (AVFXMaker *)open:(NSString *)path type:(NSString *)type metadata:(NSArray<AVMetadataItem *> *)metadata inputs:(NSArray<AVAssetWriterInput *> *)inputs;
- (void)beginAt:(CMTime)time;
- (void)endAt:(CMTime)time;
- (BOOL)isReady:(NSInteger)track;
- (BOOL)picture:(AVFXPicture *)picture at:(CMTime)time to:(NSInteger)track;
/// Coded samples are written as they are. Plain sound is encoded if the input asks for that.
- (BOOL)sample:(AVFXSample *)sample to:(NSInteger)track;
- (void)finish:(NSInteger)track;
- (BOOL)finish;
@end

HIDDEN @interface AVFXExport : NSObject
+ (NSArray<NSString *> *)presets;
/// Nil for a name that isn't known.
+ (AVFXExport *)preset:(NSString *)name;
@property (readonly) NSArray<NSString *> *types;
@property (readonly) BOOL hasPictures, needsAlpha;
@property (readonly) double progress;
- (void)cancel;
/// NO where it failed or was cancelled.
- (BOOL)run:(AVFXFilm *)film range:(CMTimeRange)range tracks:(NSArray<NSNumber *> *)tracks ramps:(NSArray<AVFXRamps *> *)ramps metadata:(NSArray<AVMetadataItem *> *)metadata
         to:(NSString *)path type:(NSString *)type;
@end
@interface AVAssetWriterInputPassDescription ()
+ (AVAssetWriterInputPassDescription *)made;
@end

#pragma mark Playing

/// Plays some tracks of an asset.
HIDDEN @interface AVFXPlay : NSObject
/// The handler gets one for another picture, two for the end and three for a failure, on a queue of the core. Not for the main thread, which it may wait for.
+ (AVFXPlay *)play:(AVFXFilm *)film tracks:(NSArray<NSNumber *> *)tracks hasSound:(BOOL)hasSound handler:(void (^)(NSInteger))handler;
@property (readonly) CMTime time, pictureTime;
@property (readonly) AVFXPicture *picture;
- (void)setVolume:(float)volume ramps:(AVFXRamps *)ramps;
- (void)setKeepsPitch:(BOOL)keeps;
/// Where it ends, forward and backward. Invalid for the ends of the asset.
- (void)stopAt:(CMTime)end orAt:(CMTime)start;
/// Zero holds it.
- (void)run:(double)rate;
- (void)seek:(CMTime)time done:(dispatch_block_t)done;
- (void)close;
@end

/// Calls back as time goes by.
HIDDEN @interface AVFXWatch : NSObject
- (instancetype)initEvery:(CMTime)interval queue:(dispatch_queue_t)queue block:(void (^)(CMTime))block;
- (instancetype)initAt:(NSArray<NSValue *> *)times queue:(dispatch_queue_t)queue block:(void (^)(void))block;
@end
/// The watches of something that has a time.
HIDDEN @interface AVFXWatches : NSObject
/// The function says what time it is, on any thread.
- (instancetype)initWithTime:(CMTime (^)(void))time;
- (id)add:(AVFXWatch *)watch;
/// NO for one that isn't there.
- (BOOL)remove:(id)watch;
/// Time runs or stands still. Those that want to know regularly are told when it starts, stops or is set.
- (void)run:(BOOL)isRunning;
- (void)jump;
@end

/// Asks a program for samples for as long as there is room for them.
HIDDEN @interface AVFXFeeder : NSObject
- (instancetype)initWithRoom:(BOOL (^)(void))hasRoom;
/// NO where it asks already.
- (BOOL)ask:(dispatch_block_t)block on:(dispatch_queue_t)queue;
- (void)stop;
/// There may be room now.
- (void)wake;
@end

@interface AVPlayerItem ()
@property (weak) AVPlayer *player;
/// Opens the asset, and tells the player when that is done.
- (void)load;
/// Plays from where it is, or holds for zero.
- (void)run:(float)rate;
/// Time goes on past the end, as nothing stops it.
- (void)overrun:(float)rate;
@property (readonly) BOOL isAtEnd, isAtStart;
@property (readonly) AVFXPicture *shownPicture;
@property (readonly) CMTime shownTime;
@property (readonly) AVFXFilm *film;
/// Other tracks are to be played.
- (void)changeTracks;
- (void)updateVolume;
- (void)updateClock:(float)rate;
@end
@interface AVPlayer ()
- (void)itemIsReady:(AVPlayerItem *)item;
- (void)item:(AVPlayerItem *)item ended:(BOOL)isForward;
- (void)itemJumped:(AVPlayerItem *)item;
- (void)itemHasPicture:(AVPlayerItem *)item;
- (void)itemFailed:(AVPlayerItem *)item;
/// Chooses what to hear and read as the program wishes in general.
- (void)applyCriteriaTo:(AVPlayerItem *)item;
/// The volume, or zero where it is muted.
@property (readonly) float loudness;
/// Makes another item the current one, without a word about the one before.
- (void)take:(AVPlayerItem *)item;
/// Goes on to the next item, for a player that has more than one.
- (void)advance;
- (void)addLayer:(id)layer;
- (void)removeLayer:(id)layer;
@end
@interface AVPlayerItemTrack ()
- (instancetype)initWithItem:(AVPlayerItem *)item track:(AVAssetTrack *)track;
/// Without telling the item.
- (void)enable:(BOOL)isEnabled;
@end
@interface AVPlayerItemOutput ()
@property (weak) AVPlayerItem *item;
/// The item went to another time.
- (void)flush;
- (void)pictureChanged;
@end
@interface AVPlayerLayer ()
- (void)refresh;
@end
@interface AVQueuePlayer ()
/// Called on the main thread with an item that ended and left the queue.
@property (copy) void (^itemLeft)(AVPlayerItem *item);
@end

#pragma mark Rendering

HIDDEN @interface AVFXHeard : NSObject
/// NO for samples that can't be played.
- (BOOL)add:(AVFXSample *)sample;
- (void)flush;
- (void)flushFrom:(CMTime)time;
@property float volume;
/// How many seconds of sound there are after a time.
- (double)lengthAfter:(CMTime)time;
/// Plays by a clock, or no more for nil.
- (void)follow:(CMTime (^)(double *rate))clock;
@end
HIDDEN @interface AVFXSeen : NSObject
- (BOOL)add:(AVFXSample *)sample atOnce:(BOOL)atOnce;
/// A picture without a time is shown at once.
- (void)show:(AVFXPicture *)picture at:(CMTime)time;
- (void)flush;
@property (readonly) NSInteger count, total, late;
/// Another picture than the last one, if it is time for it.
- (AVFXPicture *)pictureAt:(CMTime)time;
@end

@interface AVVideoPerformanceMetrics ()
+ (AVVideoPerformanceMetrics *)total:(NSInteger)total dropped:(NSInteger)dropped;
@end
/// What a renderer has to do with the synchronizer it is added to.
HIDDEN @protocol AVFXRenderer <AVQueuedSampleBufferRendering>
/// The clock it plays by. NULL for its own.
@property CMTimebaseRef followed __attribute__((NSObject));
@property (weak) AVSampleBufferRenderSynchronizer *synchronizer;
@end
@interface AVSampleBufferAudioRenderer () <AVFXRenderer>
@end
@interface AVSampleBufferVideoRenderer () <AVFXRenderer>
/// Called on the main thread with every picture that is to be shown, and nil for none.
@property (copy) void (^show)(AVFXPicture *picture);
@property (readonly) AVFXPicture *shownPicture;
@end
@interface AVSampleBufferDisplayLayer () <AVFXRenderer>
@end

/// Shows a picture in a layer, as its gravity says.
HIDDEN extern void AVFXShow(CALayer *layer, AVFXPicture *picture, NSString *gravity);
/// Where a picture of some size is in a rectangle.
HIDDEN extern CGRect AVFXPlace(CGSize size, CGRect bounds, NSString *gravity);
