#import "Internal.h"

@implementation AVCompositionTrackSegment {
    NSURL *_location;
    CMPersistentTrackID _number;
}
+ (instancetype)compositionTrackSegmentWithURL:(NSURL *)URL trackID:(CMPersistentTrackID)trackID sourceTimeRange:(CMTimeRange)sourceTimeRange targetTimeRange:(CMTimeRange)targetTimeRange {
    return [[self alloc] initWithURL:URL trackID:trackID sourceTimeRange:sourceTimeRange targetTimeRange:targetTimeRange];
}
+ (instancetype)compositionTrackSegmentWithTimeRange:(CMTimeRange)timeRange { return [[self alloc] initWithTimeRange:timeRange]; }
- (instancetype)initWithURL:(NSURL *)URL trackID:(CMPersistentTrackID)trackID sourceTimeRange:(CMTimeRange)sourceTimeRange targetTimeRange:(CMTimeRange)targetTimeRange {
    if ((self = [super initWithMapping:(CMTimeMapping){sourceTimeRange, targetTimeRange}])) _location = [URL copy], _number = trackID;
    return self;
}
- (instancetype)initWithTimeRange:(CMTimeRange)timeRange { return [super initWithMapping:(CMTimeMapping){kCMTimeRangeInvalid, timeRange}]; }
- (BOOL)isEmpty { return !_location; }
- (NSURL *)sourceURL { return _location; }
- (CMPersistentTrackID)sourceTrackID { return _number; }
- (BOOL)isEqual:(AVCompositionTrackSegment *)other {
    if (![super isEqual:other] || ![other isKindOfClass:AVCompositionTrackSegment.class]) return NO;
    return other.sourceTrackID == _number && (other.sourceURL == _location || [other.sourceURL isEqual:_location]);
}
- (NSUInteger)hash { return super.hash ^ _location.hash; }
- (NSString *)description {
    CMTimeMapping mapping = self.timeMapping;
    NSString *(^words)(CMTimeRange) = ^(CMTimeRange range) {
        return [NSString stringWithFormat:@"[%.3f,+%.3f]", CMTimeGetSeconds(range.start), CMTimeGetSeconds(range.duration)];
    };
    if (self.empty) return [NSString stringWithFormat:@"<%@: %p timeRange %@ is empty>", self.class, self, words(mapping.target)];
    return [NSString stringWithFormat:@"<%@: %p timeRange %@ from trackID %d of asset %@ sourceTimeRange %@>", self.class, self, words(mapping.target), _number,
            _location.absoluteString, words(mapping.source)];
}
@end

#pragma mark Tracks

@implementation AVCompositionTrack {
    @package
    __weak AVAsset *_composition;
    CMPersistentTrackID _number;
    NSString *_type;
    AVFXEdits *_edits;
    BOOL _isEnabled;
    CMTimeScale _timescale;
    NSString *_language, *_tag;
    CGAffineTransform _transform;
    float _volume;
    /// The numbers of associated tracks, by the type of the association.
    NSMutableDictionary<NSString *, NSMutableOrderedSet<NSNumber *> *> *_associations;
    NSMutableArray<AVCompositionTrackFormatDescriptionReplacement *> *_replacements;
}
- (instancetype)initWithAsset:(AVAsset *)asset trackID:(CMPersistentTrackID)trackID type:(AVMediaType)type edits:(AVFXEdits *)edits {
    if (!(self = [super initWithAsset:asset core:nil])) return nil;
    _composition = asset, _number = trackID, _type = [type copy], _edits = edits;
    _isEnabled = YES, _transform = CGAffineTransformIdentity, _volume = 1;
    _associations = [NSMutableDictionary dictionary], _replacements = [NSMutableArray array];
    return self;
}
/// The same track in another composition.
- (AVCompositionTrack *)as:(Class)class of:(AVAsset *)asset {
    AVCompositionTrack *copy = [[class alloc] initWithAsset:asset trackID:_number type:_type edits:[_edits copy]];
    copy->_isEnabled = _isEnabled, copy->_timescale = _timescale, copy->_language = _language, copy->_tag = _tag, copy->_transform = _transform, copy->_volume = _volume;
    [_associations enumerateKeysAndObjectsUsingBlock:^(NSString *type, NSMutableOrderedSet *numbers, BOOL *stop) { copy->_associations[type] = [numbers mutableCopy]; }];
    [copy->_replacements setArray:_replacements];
    return copy;
}
- (AVFXEdits *)edits { return _edits; }
- (AVAsset *)asset { return _composition; }
- (CMPersistentTrackID)trackID { return _number; }
- (AVMediaType)mediaType { return _type; }
- (BOOL)isEnabled { return _isEnabled; }
- (CMTimeRange)timeRange {
    if (!_edits.count) return kCMTimeRangeInvalid;
    return CMTimeRangeMake(CMTimeMake(0, 1), _edits.duration);
}
- (CMTimeScale)naturalTimeScale { return _timescale ?: _edits.sources.firstObject.timescale ?: 600; }
- (NSString *)languageCode { return _language ?: @"und"; }
- (NSString *)extendedLanguageTag { return _tag; }
- (CGAffineTransform)preferredTransform { return _transform; }
- (float)preferredVolume { return _volume; }
- (CGSize)naturalSize {
    AVFXTrack *source = _edits.sources.firstObject;
    return source ? source.size : CGSizeZero;
}
- (long long)totalSampleDataLength { return 0; }
- (float)nominalFrameRate { return [_edits meanOfRates:YES]; }
- (float)estimatedDataRate { return [_edits meanOfRates:NO]; }
- (CMTime)minFrameDuration {
    AVFXTrack *source = _edits.sources.firstObject;
    return source ? source.pictureDuration : kCMTimeInvalid;
}
- (BOOL)requiresFrameReordering {
    for (AVFXTrack *source in _edits.sources) if (source.reorders) return YES;
    return NO;
}
- (NSArray *)formatDescriptions {
    NSMutableArray *formats = [NSMutableArray array];
    for (AVFXTrack *source in _edits.sources) {
        id format = CFBridgingRelease(AVFXCopyDescription(source.format));
        for (AVCompositionTrackFormatDescriptionReplacement *replacement in _replacements) {
            if (CFEqual(replacement.originalFormatDescription, (__bridge CFTypeRef)format)) format = (__bridge id)replacement.replacementFormatDescription;
        }
        if (format && ![formats containsObject:format]) [formats addObject:format];
    }
    return formats;
}
- (AVCompositionTrackSegment *)segmentAt:(NSInteger)index {
    int32_t number = 0;
    CMTimeMapping mapping;
    NSURL *location = [_edits segment:index track:&number mapping:&mapping];
    if (!location) return [[AVCompositionTrackSegment alloc] initWithTimeRange:mapping.target];
    return [[AVCompositionTrackSegment alloc] initWithURL:location trackID:number sourceTimeRange:mapping.source targetTimeRange:mapping.target];
}
- (NSArray<AVCompositionTrackSegment *> *)segments {
    NSMutableArray *segments = [NSMutableArray array];
    for (NSInteger index = 0; index < _edits.count; index++) [segments addObject:[self segmentAt:index]];
    return segments;
}
- (AVCompositionTrackSegment *)segmentForTrackTime:(CMTime)trackTime {
    NSInteger index = [_edits indexAt:trackTime];
    return index < 0 ? nil : [self segmentAt:index];
}
- (CMTime)samplePresentationTimeForTrackTime:(CMTime)trackTime { return [_edits sampleTimeAt:trackTime]; }
- (BOOL)hasMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic { return [super hasMediaCharacteristic:mediaCharacteristic]; }
- (NSArray<AVMetadataItem *> *)metadata { return @[]; }
- (NSArray<AVMetadataItem *> *)metadataForFormat:(AVMetadataFormat)format { return @[]; }
- (NSArray<AVTrackAssociationType> *)availableTrackAssociationTypes { return _associations.allKeys; }
- (NSArray<AVAssetTrack *> *)associatedTracksOfType:(AVTrackAssociationType)trackAssociationType {
    NSMutableArray *tracks = [NSMutableArray array];
    for (NSNumber *number in _associations[trackAssociationType]) {
        AVAssetTrack *track = [_composition trackWithTrackID:number.intValue];
        if (track) [tracks addObject:track];
    }
    return tracks;
}
- (NSArray<AVCompositionTrackFormatDescriptionReplacement *> *)formatDescriptionReplacements { return [_replacements copy]; }
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p trackID = %d, mediaType = %@, editCount = %ld>", self.class, self, _number, _type, (long)_edits.count];
}
@end

@implementation AVMutableCompositionTrack
@dynamic segments;
- (void)setEnabled:(BOOL)value { _isEnabled = value; }
- (void)setNaturalTimeScale:(CMTimeScale)value { _timescale = value; }
- (void)setLanguageCode:(NSString *)value { _language = [value copy]; }
- (void)setExtendedLanguageTag:(NSString *)value { _tag = [value copy]; }
- (void)setPreferredTransform:(CGAffineTransform)value { _transform = value; }
- (void)setPreferredVolume:(float)value { _volume = value; }
- (BOOL)isEnabled { return super.enabled; }
- (CMTimeScale)naturalTimeScale { return super.naturalTimeScale; }
- (NSString *)languageCode { return super.languageCode; }
- (NSString *)extendedLanguageTag { return super.extendedLanguageTag; }
- (CGAffineTransform)preferredTransform { return super.preferredTransform; }
- (float)preferredVolume { return super.preferredVolume; }

static AVFXEdits *EditsOf(NSArray<AVCompositionTrackSegment *> *segments) {
    AVFXEdits *edits = [AVFXEdits new];
    for (AVCompositionTrackSegment *segment in segments) [edits append:segment.sourceURL track:segment.sourceTrackID mapping:segment.timeMapping];
    return edits;
}
// QUIRK: Segments that aren't valid are left out of account, and the track stays as it was. Observed on macOS 27.0; pinned by
// Tests/main.swift, "invalid segments change nothing".
- (void)setSegments:(NSArray<AVCompositionTrackSegment *> *)segments {
    AVFXEdits *edits = EditsOf(segments);
    if (!edits.fault) _edits = edits;
}
- (BOOL)validateTrackSegments:(NSArray<AVCompositionTrackSegment *> *)trackSegments error:(NSError **)outError {
    NSInteger fault = EditsOf(trackSegments).fault;
    if (!fault) return YES;
    AVError codes[] = {AVErrorCompositionTrackSegmentsNotContiguous, AVErrorInvalidCompositionTrackSegmentDuration, AVErrorInvalidCompositionTrackSegmentSourceStartTime,
                       AVErrorInvalidCompositionTrackSegmentSourceDuration};
    if (outError) *outError = [NSError errorWithDomain:AVFoundationErrorDomain code:codes[fault - 1] userInfo:nil];
    return NO;
}

- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofTrack:(AVAssetTrack *)track atTime:(CMTime)startTime error:(NSError **)outError {
    if (!track) REFUSE("invalid parameter not satisfying: track != nil");
    BOOL isComposed = [track isKindOfClass:AVCompositionTrack.class];
    if (!CMTIMERANGE_IS_VALID(timeRange) || !CMTIME_IS_NUMERIC(timeRange.duration) || (!isComposed && !track.location)) {
        return AVFXFail(outError, AVErrorUnknown, -12780);
    }
    if (isComposed) [_edits insert:timeRange edits:((AVCompositionTrack *)track).edits at:startTime];
    else [_edits insert:timeRange track:track.core location:track.location at:startTime];
    return YES;
}
- (BOOL)insertTimeRanges:(NSArray<NSValue *> *)timeRanges ofTracks:(NSArray<AVAssetTrack *> *)tracks atTime:(CMTime)startTime error:(NSError **)outError {
    if (timeRanges.count != tracks.count) REFUSE("the count of timeRanges must match the count of tracks");
    AVFXEdits *before = [_edits copy];
    CMTime time = CMTIME_IS_NUMERIC(startTime) ? startTime : _edits.duration;
    for (NSUInteger index = 0; index < tracks.count; index++) {
        CMTimeRange range = timeRanges[index].CMTimeRangeValue;
        // NSNull leaves a range empty.
        if ((id)tracks[index] == NSNull.null) {
            AVFXEdits *gap = [AVFXEdits new];
            CMTimeRange whole = CMTimeRangeMake(kCMTimeZero, range.duration);
            [gap append:nil track:0 mapping:(CMTimeMapping){kCMTimeRangeInvalid, whole}];
            [_edits insert:whole edits:gap at:time];
        } else if (![self insertTimeRange:range ofTrack:tracks[index] atTime:time error:outError]) {
            _edits = before;
            return NO;
        }
        time = CMTimeAdd(time, range.duration);
    }
    return YES;
}
- (void)insertEmptyTimeRange:(CMTimeRange)timeRange { [_edits insertEmpty:timeRange]; }
- (void)removeTimeRange:(CMTimeRange)timeRange { [_edits remove:timeRange]; }
- (void)scaleTimeRange:(CMTimeRange)timeRange toDuration:(CMTime)duration { [_edits scale:timeRange to:duration]; }

- (void)addTrackAssociationToTrack:(AVCompositionTrack *)compositionTrack type:(AVTrackAssociationType)trackAssociationType {
    if (!_associations[trackAssociationType]) _associations[trackAssociationType] = [NSMutableOrderedSet orderedSet];
    [_associations[trackAssociationType] addObject:@(compositionTrack.trackID)];
}
- (void)removeTrackAssociationToTrack:(AVCompositionTrack *)compositionTrack type:(AVTrackAssociationType)trackAssociationType {
    [_associations[trackAssociationType] removeObject:@(compositionTrack.trackID)];
    if (!_associations[trackAssociationType].count) [_associations removeObjectForKey:trackAssociationType];
}
- (void)replaceFormatDescription:(CMFormatDescriptionRef)originalFormatDescription withFormatDescription:(CMFormatDescriptionRef)replacementFormatDescription {
    for (AVCompositionTrackFormatDescriptionReplacement *replacement in [_replacements copy]) {
        if (CFEqual(replacement.originalFormatDescription, originalFormatDescription)) [_replacements removeObject:replacement];
    }
    if (replacementFormatDescription) {
        [_replacements addObject:[[AVCompositionTrackFormatDescriptionReplacement alloc] initWithOriginal:originalFormatDescription replacement:replacementFormatDescription]];
    }
}
@end

@implementation AVCompositionTrackFormatDescriptionReplacement {
    id _original, _replacement;
}
- (instancetype)initWithOriginal:(CMFormatDescriptionRef)original replacement:(CMFormatDescriptionRef)replacement {
    if ((self = [super init])) _original = (__bridge id)original, _replacement = (__bridge id)replacement;
    return self;
}
- (CMFormatDescriptionRef)originalFormatDescription { return (__bridge CMFormatDescriptionRef)_original; }
- (CMFormatDescriptionRef)replacementFormatDescription { return (__bridge CMFormatDescriptionRef)_replacement; }

/// A format as the description a movie has of it, for an archive.
static NSData *Saved(CMFormatDescriptionRef format) {
    CMBlockBufferRef block = NULL;
    OSStatus status = CMFormatDescriptionGetMediaType(format) == kCMMediaType_Audio
        ? CMAudioFormatDescriptionCopyAsBigEndianSoundDescriptionBlockBuffer(NULL, format, NULL, &block)
        : CMVideoFormatDescriptionCopyAsBigEndianImageDescriptionBlockBuffer(NULL, format, kCFStringEncodingUTF8, NULL, &block);
    if (status || !block) return nil;
    NSMutableData *data = [NSMutableData dataWithLength:CMBlockBufferGetDataLength(block)];
    CMBlockBufferCopyDataBytes(block, 0, data.length, data.mutableBytes);
    CFRelease(block);
    return data;
}
static id Restored(NSData *data, BOOL isSound) {
    CMFormatDescriptionRef format = NULL;
    if (isSound) CMAudioFormatDescriptionCreateFromBigEndianSoundDescriptionData(NULL, data.bytes, data.length, NULL, &format);
    else CMVideoFormatDescriptionCreateFromBigEndianImageDescriptionData(NULL, data.bytes, data.length, kCFStringEncodingUTF8, NULL, &format);
    return CFBridgingRelease(format);
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeBool:CMFormatDescriptionGetMediaType(self.originalFormatDescription) == kCMMediaType_Audio forKey:@"isSound"];
    [coder encodeObject:Saved(self.originalFormatDescription) forKey:@"original"];
    [coder encodeObject:Saved(self.replacementFormatDescription) forKey:@"replacement"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    BOOL isSound = [coder decodeBoolForKey:@"isSound"];
    NSData *original = [coder decodeObjectOfClass:NSData.class forKey:@"original"], *replacement = [coder decodeObjectOfClass:NSData.class forKey:@"replacement"];
    if (!original || !replacement || !(self = [super init])) return nil;
    _original = Restored(original, isSound), _replacement = Restored(replacement, isSound);
    return _original && _replacement ? self : nil;
}
@end

#pragma mark Compositions

@implementation AVComposition {
    @package
    NSMutableArray<AVCompositionTrack *> *_tracks;
    NSDictionary *_options;
    CGSize _size;
    BOOL _hasSize;
}
- (instancetype)init { return [self initWithOptions:nil]; }
- (instancetype)initWithOptions:(NSDictionary *)options {
    if ((self = [super init])) _tracks = [NSMutableArray array], _options = [options copy] ?: @{};
    return self;
}
- (AVComposition *)as:(Class)class with:(Class)trackClass {
    AVComposition *copy = [(AVComposition *)[class alloc] initWithOptions:_options];
    copy->_size = _size, copy->_hasSize = _hasSize;
    for (AVCompositionTrack *track in _tracks) [copy->_tracks addObject:[track as:trackClass of:copy]];
    return copy;
}
- (id)copyWithZone:(NSZone *)zone { return [self as:AVComposition.class with:AVCompositionTrack.class]; }
- (id)mutableCopyWithZone:(NSZone *)zone { return [self as:AVMutableComposition.class with:AVMutableCompositionTrack.class]; }
- (BOOL)isUsable { return YES; }
- (AVKeyValueStatus)statusOfValueForKey:(NSString *)key error:(NSError **)outError {
    if (outError) *outError = nil;
    return AVKeyValueStatusLoaded;
}
- (NSArray<AVCompositionTrack *> *)tracks { return [_tracks copy]; }
- (NSDictionary<NSString *, id> *)URLAssetInitializationOptions { return _options; }
- (CGSize)naturalSize { return _hasSize ? _size : super.naturalSize; }
- (CMTime)duration {
    CMTime longest = CMTimeMake(0, 1);
    for (AVCompositionTrack *track in _tracks) if (CMTimeCompare(track.edits.duration, longest) > 0) longest = track.edits.duration;
    return longest;
}
- (AVCompositionTrack *)trackWithTrackID:(CMPersistentTrackID)trackID { return (id)[super trackWithTrackID:trackID]; }
- (NSArray<AVCompositionTrack *> *)tracksWithMediaType:(AVMediaType)mediaType { return (id)[super tracksWithMediaType:mediaType]; }
- (NSArray<AVCompositionTrack *> *)tracksWithMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic { return (id)[super tracksWithMediaCharacteristic:mediaCharacteristic]; }
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(void (^)(AVCompositionTrack *, NSError *))completionHandler {
    [super loadTrackWithTrackID:trackID completionHandler:(id)completionHandler];
}
- (void)loadTracksWithMediaType:(AVMediaType)mediaType completionHandler:(void (^)(NSArray<AVCompositionTrack *> *, NSError *))completionHandler {
    [super loadTracksWithMediaType:mediaType completionHandler:(id)completionHandler];
}
- (void)loadTracksWithMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic completionHandler:(void (^)(NSArray<AVCompositionTrack *> *, NSError *))completionHandler {
    [super loadTracksWithMediaCharacteristic:mediaCharacteristic completionHandler:(id)completionHandler];
}
- (NSArray<AVAssetTrackGroup *> *)trackGroups { return @[]; }
- (NSArray<AVMetadataItem *> *)metadata { return @[]; }
- (NSArray<AVMetadataItem *> *)metadataForFormat:(AVMetadataFormat)format { return @[]; }
- (NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsWithTitleLocale:(NSLocale *)locale containingItemsWithCommonKeys:(NSArray<AVMetadataKey> *)commonKeys { return @[]; }
- (NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsBestMatchingPreferredLanguages:(NSArray<NSString *> *)preferredLanguages { return @[]; }
// The tracks of a composition are played together, and none is chosen of them.
- (AVMediaSelectionGroup *)mediaSelectionGroupForMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic { return nil; }
- (CMPersistentTrackID)unusedTrackID { return super.unusedTrackID; }
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p tracks = %@>", self.class, self, _tracks]; }
@end

@implementation AVMutableComposition
+ (instancetype)composition { return [self new]; }
+ (instancetype)compositionWithURLAssetInitializationOptions:(NSDictionary<NSString *, id> *)URLAssetInitializationOptions {
    return [[self alloc] initWithOptions:URLAssetInitializationOptions];
}
- (NSArray<AVMutableCompositionTrack *> *)tracks { return (id)super.tracks; }
- (CGSize)naturalSize { return super.naturalSize; }
- (void)setNaturalSize:(CGSize)size { _size = size, _hasSize = YES; }

- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofAsset:(AVAsset *)asset atTime:(CMTime)startTime error:(NSError **)outError {
    if (!CMTIMERANGE_IS_VALID(timeRange) || !CMTIME_IS_NUMERIC(timeRange.duration)) return AVFXFail(outError, AVErrorUnknown, -12780);
    if (asset.fault) {
        if (outError) *outError = asset.fault;
        return NO;
    }
    NSMutableArray *left = [_tracks mutableCopy];
    CMTime time = CMTIME_IS_NUMERIC(startTime) ? startTime : self.duration;
    for (AVAssetTrack *track in asset.tracks) {
        AVMutableCompositionTrack *place = nil;
        for (AVMutableCompositionTrack *candidate in left) {
            if ([candidate.mediaType isEqual:track.mediaType]) {
                place = candidate;
                break;
            }
        }
        if (place) [left removeObjectIdenticalTo:place];
        else place = [self addMutableTrackWithMediaType:track.mediaType preferredTrackID:kCMPersistentTrackID_Invalid];
        if (![place insertTimeRange:timeRange ofTrack:track atTime:time error:outError]) return NO;
    }
    // What the asset has nothing for keeps in step with the rest.
    for (AVMutableCompositionTrack *track in left) [track insertEmptyTimeRange:CMTimeRangeMake(time, timeRange.duration)];
    return YES;
}
- (void)insertTimeRange:(CMTimeRange)timeRange ofAsset:(AVAsset *)asset atTime:(CMTime)startTime completionHandler:(void (^)(NSError *))completionHandler {
    AVFXAsync(^{
        NSError *error = nil;
        BOOL isDone = [self insertTimeRange:timeRange ofAsset:asset atTime:startTime error:&error];
        completionHandler(isDone ? nil : error);
    });
}
- (void)insertEmptyTimeRange:(CMTimeRange)timeRange { for (AVMutableCompositionTrack *track in self.tracks) [track insertEmptyTimeRange:timeRange]; }
- (void)removeTimeRange:(CMTimeRange)timeRange { for (AVMutableCompositionTrack *track in self.tracks) [track removeTimeRange:timeRange]; }
- (void)scaleTimeRange:(CMTimeRange)timeRange toDuration:(CMTime)duration { for (AVMutableCompositionTrack *track in self.tracks) [track scaleTimeRange:timeRange toDuration:duration]; }

- (AVMutableCompositionTrack *)addMutableTrackWithMediaType:(AVMediaType)mediaType preferredTrackID:(CMPersistentTrackID)preferredTrackID {
    BOOL isFree = preferredTrackID != kCMPersistentTrackID_Invalid && ![self trackWithTrackID:preferredTrackID];
    AVMutableCompositionTrack *track = [[AVMutableCompositionTrack alloc] initWithAsset:self trackID:isFree ? preferredTrackID : self.unusedTrackID type:mediaType edits:[AVFXEdits new]];
    [_tracks addObject:track];
    return track;
}
- (void)removeTrack:(AVCompositionTrack *)track { [_tracks removeObjectIdenticalTo:track]; }
- (AVMutableCompositionTrack *)mutableTrackCompatibleWithTrack:(AVAssetTrack *)track { return [self tracksWithMediaType:track.mediaType].firstObject; }

- (AVMutableCompositionTrack *)trackWithTrackID:(CMPersistentTrackID)trackID { return (id)[super trackWithTrackID:trackID]; }
- (NSArray<AVMutableCompositionTrack *> *)tracksWithMediaType:(AVMediaType)mediaType { return (id)[super tracksWithMediaType:mediaType]; }
- (NSArray<AVMutableCompositionTrack *> *)tracksWithMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic { return (id)[super tracksWithMediaCharacteristic:mediaCharacteristic]; }
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(void (^)(AVMutableCompositionTrack *, NSError *))completionHandler {
    [super loadTrackWithTrackID:trackID completionHandler:(id)completionHandler];
}
- (void)loadTracksWithMediaType:(AVMediaType)mediaType completionHandler:(void (^)(NSArray<AVMutableCompositionTrack *> *, NSError *))completionHandler {
    [super loadTracksWithMediaType:mediaType completionHandler:(id)completionHandler];
}
- (void)loadTracksWithMediaCharacteristic:(AVMediaCharacteristic)mediaCharacteristic completionHandler:(void (^)(NSArray<AVMutableCompositionTrack *> *, NSError *))completionHandler {
    [super loadTracksWithMediaCharacteristic:mediaCharacteristic completionHandler:(id)completionHandler];
}
@end

#pragma mark Mixes

@implementation AVAudioMix {
    @package
    NSArray *_parameters;
}
- (instancetype)init {
    if ((self = [super init])) _parameters = @[];
    return self;
}
- (NSArray<AVAudioMixInputParameters *> *)inputParameters { return _parameters; }
- (id)as:(Class)class {
    AVAudioMix *copy = [class new];
    copy->_parameters = _parameters;
    return copy;
}
- (id)copyWithZone:(NSZone *)zone { return [self as:AVAudioMix.class]; }
- (id)mutableCopyWithZone:(NSZone *)zone { return [self as:AVMutableAudioMix.class]; }
@end
@implementation AVMutableAudioMix
+ (instancetype)audioMix { return [self new]; }
- (NSArray<AVAudioMixInputParameters *> *)inputParameters { return super.inputParameters; }
- (void)setInputParameters:(NSArray<AVAudioMixInputParameters *> *)value { _parameters = [value copy] ?: @[]; }
@end

@implementation AVAudioMixInputParameters {
    @package
    CMPersistentTrackID _number;
    NSString *_algorithm;
    id _tap;
    AVFXRamps *_ramps;
}
- (instancetype)init {
    if ((self = [super init])) _ramps = [AVFXRamps new];
    return self;
}
- (CMPersistentTrackID)trackID { return _number; }
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { return _algorithm; }
- (MTAudioProcessingTapRef)audioTapProcessor { return (__bridge MTAudioProcessingTapRef)_tap; }
- (AVFXRamps *)ramps { return _ramps; }
- (BOOL)getVolumeRampForTime:(CMTime)time startVolume:(float *)startVolume endVolume:(float *)endVolume timeRange:(CMTimeRange *)timeRange {
    return [_ramps at:time from:startVolume to:endVolume range:timeRange];
}
- (id)as:(Class)class {
    AVAudioMixInputParameters *copy = [class new];
    copy->_number = _number, copy->_algorithm = _algorithm, copy->_tap = _tap, copy->_ramps = [_ramps copy];
    return copy;
}
- (id)copyWithZone:(NSZone *)zone { return [self as:AVAudioMixInputParameters.class]; }
- (id)mutableCopyWithZone:(NSZone *)zone { return [self as:AVMutableAudioMixInputParameters.class]; }
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p, track ID = %d, audioTimePitchAlgorithm: %@, audioTapProcessor: %p, volume mix: %@>", self.class, self, _number, _algorithm,
            self.audioTapProcessor, _ramps.isEmpty ? nil : _ramps];
}
@end
@implementation AVMutableAudioMixInputParameters
+ (instancetype)audioMixInputParameters { return [self new]; }
+ (instancetype)audioMixInputParametersWithTrack:(AVAssetTrack *)track {
    AVMutableAudioMixInputParameters *parameters = [self new];
    parameters.trackID = track.trackID;
    return parameters;
}
- (CMPersistentTrackID)trackID { return super.trackID; }
- (void)setTrackID:(CMPersistentTrackID)value { _number = value; }
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { return super.audioTimePitchAlgorithm; }
- (void)setAudioTimePitchAlgorithm:(AVAudioTimePitchAlgorithm)value { _algorithm = [value copy]; }
- (MTAudioProcessingTapRef)audioTapProcessor { return super.audioTapProcessor; }
- (void)setAudioTapProcessor:(MTAudioProcessingTapRef)value { _tap = (__bridge id)value; }
- (void)setVolumeRampFromStartVolume:(float)startVolume toEndVolume:(float)endVolume timeRange:(CMTimeRange)timeRange {
    if (!CMTIME_IS_NUMERIC(timeRange.start) || !CMTIME_IS_NUMERIC(timeRange.duration)) REFUSE("The timeRange of a volume ramp must be numeric.");
    if (![_ramps from:startVolume to:endVolume over:timeRange]) REFUSE("The timeRange of a ramp must not overlap the timeRange of an existing ramp.");
}
- (void)setVolume:(float)volume atTime:(CMTime)time {
    if (!CMTIME_IS_NUMERIC(time)) REFUSE("The time of a volume setting must be numeric.");
    [_ramps set:volume at:time];
}
@end
