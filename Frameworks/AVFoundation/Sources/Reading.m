#import "Internal.h"

@interface AVAssetReader ()
/// Says that an output came to its end, or why it couldn't.
- (void)output:(AVAssetReaderOutput *)output ended:(BOOL)hasFailed;
@end
@interface AVAssetReaderOutput ()
- (instancetype)initOutput;
@property (weak) AVAssetReader *reader;
@property (readonly) BOOL isEnded;
/// What gives the samples of a range.
- (AVFXReading *)readingOf:(CMTimeRange)range;
- (BOOL)belongsTo:(AVAsset *)asset;
- (void)begin:(CMTimeRange)range;
- (void)stop;
@end

NSArray<AVFXRamps *> *AVFXRampsOf(AVAudioMix *mix, NSArray<AVAssetTrack *> *tracks) {
    NSMutableArray *found = [NSMutableArray array];
    for (AVAssetTrack *track in tracks) {
        AVFXRamps *ramps = nil;
        for (AVAudioMixInputParameters *parameters in mix.inputParameters) if (parameters.trackID == track.trackID) ramps = parameters.ramps;
        [found addObject:ramps ?: [AVFXRamps new]];
    }
    return found;
}

@implementation AVAssetReader {
    AVAsset *_asset;
    NSMutableArray<AVAssetReaderOutput *> *_outputs;
    CMTimeRange _range;
    AVAssetReaderStatus _status;
    NSError *_error;
}
+ (instancetype)assetReaderWithAsset:(AVAsset *)asset error:(NSError **)outError { return [[self alloc] initWithAsset:asset error:outError]; }
- (instancetype)initWithAsset:(AVAsset *)asset error:(NSError **)outError {
    if (!asset) REFUSE("invalid parameter not satisfying: asset != nil");
    if (asset.fault) {
        if (outError) *outError = asset.fault;
        return nil;
    }
    if ((self = [super init])) _asset = asset, _outputs = [NSMutableArray array], _range = CMTimeRangeMake(CMTimeMake(0, 1), kCMTimePositiveInfinity);
    return self;
}
- (void)dealloc { for (AVAssetReaderOutput *output in _outputs) [output stop]; }
- (AVAsset *)asset { return _asset; }
- (AVAssetReaderStatus)status { @synchronized (self) { return _status; } }
- (NSError *)error { @synchronized (self) { return _error; } }
- (CMTimeRange)timeRange { return _range; }
- (void)setTimeRange:(CMTimeRange)value {
    if (self.status != AVAssetReaderStatusUnknown) THROW(NSInternalInconsistencyException, "cannot be called after reading has started");
    _range = value;
}
- (NSArray<AVAssetReaderOutput *> *)outputs { return [_outputs copy]; }
- (BOOL)canAddOutput:(AVAssetReaderOutput *)output { return output && !output.reader && self.status == AVAssetReaderStatusUnknown && [output belongsTo:_asset]; }
- (void)addOutput:(AVAssetReaderOutput *)output {
    if (self.status != AVAssetReaderStatusUnknown) THROW(NSInternalInconsistencyException, "cannot add an output after reading has started");
    if (output.reader) THROW(NSInternalInconsistencyException, "cannot add an output that has already been added to the receiver");
    if (![self canAddOutput:output]) REFUSE("The asset's tracks must be those of the output");
    output.reader = self;
    [_outputs addObject:output];
}
- (BOOL)startReading {
    if (self.status != AVAssetReaderStatusUnknown) THROW(NSInternalInconsistencyException, "cannot be called again after reading has already started");
    @synchronized (self) { _status = _outputs.count ? AVAssetReaderStatusReading : AVAssetReaderStatusCompleted; }
    for (AVAssetReaderOutput *output in _outputs) [output begin:_range];
    return self.status != AVAssetReaderStatusFailed;
}
- (void)cancelReading {
    @synchronized (self) { if (_status == AVAssetReaderStatusReading) _status = AVAssetReaderStatusCancelled; }
    for (AVAssetReaderOutput *output in _outputs) [output stop];
}
- (void)output:(AVAssetReaderOutput *)output ended:(BOOL)hasFailed {
    @synchronized (self) {
        if (_status != AVAssetReaderStatusReading) return;
        if (hasFailed) {
            _status = AVAssetReaderStatusFailed, _error = AVFXError(AVErrorDecodeFailed, -12911, nil);
            return;
        }
        for (AVAssetReaderOutput *other in _outputs) if (!other.isEnded) return;
        _status = AVAssetReaderStatusCompleted;
    }
}
@end

@implementation AVAssetReaderOutput {
    @package
    BOOL _shares, _isRandom, _isBegun, _isAtEnd, _isFinal;
    AVFXReading *_reading;
    NSMutableArray<NSValue *> *_ranges;
}
- (instancetype)initOutput { return [super init]; }
- (AVMediaType)mediaType { return nil; }
- (BOOL)alwaysCopiesSampleData { return !_shares; }
- (void)setAlwaysCopiesSampleData:(BOOL)value {
    if (_isBegun) THROW(NSInternalInconsistencyException, "cannot be called after reading has started");
    _shares = !value;
}
- (BOOL)supportsRandomAccess { return _isRandom; }
- (void)setSupportsRandomAccess:(BOOL)value {
    if (_isBegun) THROW(NSInternalInconsistencyException, "cannot be called after reading has started");
    _isRandom = value;
}
- (BOOL)isEnded { return _isAtEnd && (!_isRandom || _isFinal); }
- (AVFXReading *)readingOf:(CMTimeRange)range { return nil; }
- (BOOL)belongsTo:(AVAsset *)asset { return NO; }
- (void)begin:(CMTimeRange)range {
    @synchronized (self) {
        _isBegun = YES, _ranges = [NSMutableArray arrayWithObject:[NSValue valueWithCMTimeRange:range]];
        [self beginNext];
    }
}
/// Goes on with the next range. NO after the last one.
- (BOOL)beginNext {
    if (!_ranges.count) return NO;
    CMTimeRange range = _ranges.firstObject.CMTimeRangeValue;
    [_ranges removeObjectAtIndex:0];
    _reading = [self readingOf:range], _isAtEnd = NO;
    if (!_reading) {
        _isAtEnd = YES;
        [self.reader output:self ended:YES];
    }
    return _reading != nil;
}
- (void)stop { @synchronized (self) { _reading = nil, _ranges = nil, _isAtEnd = YES; } }
- (CMSampleBufferRef)copyNextSampleBuffer {
    @synchronized (self) {
        if (!_isBegun) {
            THROW(NSInternalInconsistencyException, "cannot copy next sample buffer before adding this output to an instance of AVAssetReader (using -addOutput:) and calling "
                  "-startReading on that asset reader");
        }
        while (_reading) {
            AVFXSample *sample = [_reading next];
            CMSampleBufferRef buffer = AVFXCopySampleBuffer(sample, NULL);
            if (buffer) return buffer;
            if (sample) continue;
            BOOL hasFailed = _reading.failed;
            _reading = nil;
            if (!hasFailed && [self beginNext]) continue;
            _isAtEnd = YES;
            [self.reader output:self ended:hasFailed];
        }
        return NULL;
    }
}
- (void)resetForReadingTimeRanges:(NSArray<NSValue *> *)timeRanges {
    @synchronized (self) {
        if (!_isRandom) THROW(NSInternalInconsistencyException, "cannot be called when supportsRandomAccess is NO");
        if (_isFinal) THROW(NSInternalInconsistencyException, "cannot be called after markConfigurationAsFinal");
        if (!_isAtEnd) THROW(NSInternalInconsistencyException, "cannot be called until all samples have been read (i.e. copyNextSampleBuffer returns NULL)");
        _ranges = [timeRanges mutableCopy];
        [self beginNext];
    }
}
- (void)markConfigurationAsFinal {
    @synchronized (self) { _isFinal = YES; }
    if (_isAtEnd) [self.reader output:self ended:NO];
}
@end

/// The number a program gives in settings, or zero.
static NSInteger Number(NSDictionary *settings, CFStringRef key) {
    id value = settings[(__bridge NSString *)key];
    // Several kinds of pixels may be allowed, the first one that is known being as good as another.
    if ([value isKindOfClass:NSArray.class]) {
        for (NSNumber *kind in value) if ([AVFXPicture knows:kind.unsignedIntValue]) return kind.unsignedIntValue;
        value = [value firstObject];
    }
    return [value longLongValue];
}

@implementation AVAssetReaderTrackOutput {
    AVAssetTrack *_track;
    NSDictionary *_settings;
    NSString *_algorithm;
}
+ (instancetype)assetReaderTrackOutputWithTrack:(AVAssetTrack *)track outputSettings:(NSDictionary<NSString *, id> *)outputSettings {
    return [[self alloc] initWithTrack:track outputSettings:outputSettings];
}
- (instancetype)initWithTrack:(AVAssetTrack *)track outputSettings:(NSDictionary<NSString *, id> *)outputSettings {
    if (!track) REFUSE("invalid parameter not satisfying: track != nil");
    if (outputSettings && !outputSettings.count) REFUSE("Output settings dictionary is empty and valid");
    NSNumber *format = outputSettings[AVFormatIDKey];
    if (outputSettings[AVVideoCodecKey] || (format && format.unsignedIntValue != kAudioFormatLinearPCM)) REFUSE("AVAssetReaderOutput does not currently support compressed output");
    if ([track.mediaType isEqual:AVMediaTypeVideo] && outputSettings) {
        NSInteger kind = Number(outputSettings, kCVPixelBufferPixelFormatTypeKey);
        if (kind && ![AVFXPicture knows:(uint32_t)kind]) REFUSE("Output settings contain an unsupported pixel format");
    }
    if ((self = [super initOutput])) _track = track, _settings = [outputSettings copy], _algorithm = AVAudioTimePitchAlgorithmSpectral;
    return self;
}
- (AVAssetTrack *)track { return _track; }
- (NSDictionary<NSString *, id> *)outputSettings { return _settings; }
- (AVMediaType)mediaType { return _track.mediaType; }
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { return _algorithm; }
- (void)setAudioTimePitchAlgorithm:(AVAudioTimePitchAlgorithm)value { _algorithm = [value copy]; }
- (BOOL)belongsTo:(AVAsset *)asset { return [asset.tracks indexOfObjectIdenticalTo:_track] != NSNotFound; }
- (AVFXReading *)readingOf:(CMTimeRange)range {
    AVFXFilm *film = [AVFXFilm filmOf:@[_track]];
    if (!film) return nil;
    if (!_settings) return [AVFXReading samplesOf:film track:_track.trackID range:range];
    if ([_track.mediaType isEqual:AVMediaTypeAudio]) return [AVFXReading soundOf:film tracks:@[@(_track.trackID)] ramps:@[[AVFXRamps new]] range:range settings:_settings];
    uint32_t kind = (uint32_t)Number(_settings, kCVPixelBufferPixelFormatTypeKey) ?: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange;
    return [AVFXReading picturesOf:film track:_track.trackID range:range kind:kind width:Number(_settings, kCVPixelBufferWidthKey) height:Number(_settings, kCVPixelBufferHeightKey)];
}
@end

@implementation AVAssetReaderAudioMixOutput {
    NSArray<AVAssetTrack *> *_tracks;
    NSDictionary *_settings;
    AVAudioMix *_mix;
    NSString *_algorithm;
}
+ (instancetype)assetReaderAudioMixOutputWithAudioTracks:(NSArray<AVAssetTrack *> *)audioTracks audioSettings:(NSDictionary<NSString *, id> *)audioSettings {
    return [[self alloc] initWithAudioTracks:audioTracks audioSettings:audioSettings];
}
- (instancetype)initWithAudioTracks:(NSArray<AVAssetTrack *> *)audioTracks audioSettings:(NSDictionary<NSString *, id> *)audioSettings {
    if (!audioTracks.count) REFUSE("invalid parameter not satisfying: [audioTracks count] >= 1");
    for (AVAssetTrack *track in audioTracks) if (![track.mediaType isEqual:AVMediaTypeAudio]) REFUSE("tracks must all have media type AVMediaTypeAudio");
    NSNumber *format = audioSettings[AVFormatIDKey];
    if (format && format.unsignedIntValue != kAudioFormatLinearPCM) REFUSE("AVAssetReaderOutput does not currently support compressed output");
    if ((self = [super initOutput])) _tracks = [audioTracks copy], _settings = [audioSettings copy], _algorithm = AVAudioTimePitchAlgorithmSpectral;
    return self;
}
- (NSArray<AVAssetTrack *> *)audioTracks { return _tracks; }
- (NSDictionary<NSString *, id> *)audioSettings { return _settings; }
- (AVMediaType)mediaType { return AVMediaTypeAudio; }
- (AVAudioMix *)audioMix { return _mix; }
- (void)setAudioMix:(AVAudioMix *)value {
    if (_isBegun) THROW(NSInternalInconsistencyException, "cannot be called after reading has started");
    _mix = [value copy];
}
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { return _algorithm; }
- (void)setAudioTimePitchAlgorithm:(AVAudioTimePitchAlgorithm)value { _algorithm = [value copy]; }
- (BOOL)belongsTo:(AVAsset *)asset {
    for (AVAssetTrack *track in _tracks) if ([asset.tracks indexOfObjectIdenticalTo:track] == NSNotFound) return NO;
    return YES;
}
- (AVFXReading *)readingOf:(CMTimeRange)range {
    AVFXFilm *film = [AVFXFilm filmOf:_tracks];
    return film ? [AVFXReading soundOf:film tracks:[_tracks valueForKey:@"trackID"] ramps:AVFXRampsOf(_mix, _tracks) range:range settings:_settings] : nil;
}
@end

#pragma mark Images

@implementation AVAssetImageGenerator {
    AVAsset *_asset;
    AVFXPictures *_pictures;
    BOOL _isTurned;
    CGSize _limit;
    NSString *_aperture, *_policy;
    CMTime _before, _after;
    AVVideoComposition *_composition;
    dispatch_queue_t _queue;
    /// Goes up when everything asked for before is cancelled.
    NSInteger _turn;
}
+ (instancetype)assetImageGeneratorWithAsset:(AVAsset *)asset { return [[self alloc] initWithAsset:asset]; }
- (instancetype)initWithAsset:(AVAsset *)asset {
    if (!asset) REFUSE("invalid parameter not satisfying: asset != nil");
    if (!(self = [super init])) return nil;
    _asset = asset, _before = kCMTimePositiveInfinity, _after = kCMTimePositiveInfinity, _policy = AVAssetImageGeneratorDynamicRangePolicyForceSDR;
    _queue = dispatch_queue_create("AVAssetImageGenerator", NULL);
    return self;
}
- (AVAsset *)asset { return _asset; }
- (BOOL)appliesPreferredTrackTransform { return _isTurned; }
- (void)setAppliesPreferredTrackTransform:(BOOL)value { _isTurned = value; }
- (CGSize)maximumSize { return _limit; }
- (void)setMaximumSize:(CGSize)value { _limit = value; }
- (AVAssetImageGeneratorApertureMode)apertureMode { return _aperture; }
- (void)setApertureMode:(AVAssetImageGeneratorApertureMode)value { _aperture = [value copy]; }
- (AVAssetImageGeneratorDynamicRangePolicy)dynamicRangePolicy { return _policy; }
- (void)setDynamicRangePolicy:(AVAssetImageGeneratorDynamicRangePolicy)value { _policy = [value copy]; }
- (AVVideoComposition *)videoComposition { return _composition; }
- (void)setVideoComposition:(AVVideoComposition *)value { _composition = value; }
- (id<AVVideoCompositing>)customVideoCompositor { return nil; }
- (CMTime)requestedTimeToleranceBefore { return _before; }
- (void)setRequestedTimeToleranceBefore:(CMTime)value { _before = value; }
- (CMTime)requestedTimeToleranceAfter { return _after; }
- (void)setRequestedTimeToleranceAfter:(CMTime)value { _after = value; }

- (CGImageRef)copyCGImageAtTime:(CMTime)requestedTime actualTime:(CMTime *)actualTime error:(NSError **)outError {
    if (actualTime) *actualTime = kCMTimeInvalid;
    if (_asset.fault) {
        if (outError) *outError = _asset.fault;
        return NULL;
    }
    AVAssetTrack *track = [_asset tracksWithMediaType:AVMediaTypeVideo].firstObject;
    @synchronized (self) {
        if (track && !_pictures) _pictures = [AVFXPictures picturesOf:[AVFXFilm filmOf:@[track]]];
    }
    if (!_pictures || _pictures.isEmpty) {
        AVFXFail(outError, AVErrorNoImageAtTime, 0);
        return NULL;
    }
    CMTime time = CMTimeMaximum(requestedTime, kCMTimeZero), last = _pictures.end;
    if (CMTimeCompare(time, last) > 0) {
        // At the end the last picture is still there. Long after it none is, unless an earlier one will do.
        if (CMTimeCompare(CMTimeSubtract(time, _before), _pictures.duration) > 0) {
            AVFXFail(outError, AVErrorNoImageAtTime, -12431);
            return NULL;
        }
        time = last;
    }
    CGSize size = track.naturalSize;
    CMTime start = kCMTimeInvalid;
    CGSize shown = _isTurned ? CGRectApplyAffineTransform((CGRect){.size = size}, track.preferredTransform).size : size;
    CGSize wanted = AVFXLimitedSize(shown, _limit);
    BOOL isSwapped = _isTurned && fabs(shown.width - size.width) > 0.5;
    AVFXPicture *picture = [_pictures pictureAt:time kind:0 width:isSwapped ? wanted.height : wanted.width height:isSwapped ? wanted.width : wanted.height start:&start];
    if (_isTurned) picture = [picture turned:track.preferredTransform];
    CGImageRef image = AVFXCopyImage(picture);
    if (!image) {
        AVFXFail(outError, AVErrorDecodeFailed, 0);
        return NULL;
    }
    if (actualTime) *actualTime = start;
    return image;
}
- (void)generateCGImagesAsynchronouslyForTimes:(NSArray<NSValue *> *)requestedTimes completionHandler:(AVAssetImageGeneratorCompletionHandler)handler {
    NSInteger turn;
    @synchronized (self) { turn = _turn; }
    for (NSValue *value in requestedTimes) {
        dispatch_async(_queue, ^{
            CMTime time = value.CMTimeValue, actual = kCMTimeInvalid;
            BOOL isCancelled;
            @synchronized (self) { isCancelled = turn != self->_turn; }
            if (isCancelled) {
                handler(time, NULL, kCMTimeInvalid, AVAssetImageGeneratorCancelled, AVFXError(AVErrorOperationCancelled, 0, nil));
                return;
            }
            NSError *error = nil;
            CGImageRef image = [self copyCGImageAtTime:time actualTime:&actual error:&error];
            handler(time, image, actual, image ? AVAssetImageGeneratorSucceeded : AVAssetImageGeneratorFailed, image ? nil : error);
            CGImageRelease(image);
        });
    }
}
- (void)generateCGImageAsynchronouslyForTime:(CMTime)requestedTime completionHandler:(void (^)(CGImageRef, CMTime, NSError *))handler {
    [self generateCGImagesAsynchronouslyForTimes:@[[NSValue valueWithCMTime:requestedTime]]
                               completionHandler:^(CMTime time, CGImageRef image, CMTime actual, AVAssetImageGeneratorResult result, NSError *error) { handler(image, actual, error); }];
}
- (void)cancelAllCGImageGeneration { @synchronized (self) { _turn++; } }
@end
