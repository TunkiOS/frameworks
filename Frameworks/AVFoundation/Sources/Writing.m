#import "Internal.h"

@interface AVAssetWriter ()
- (AVFXMaker *)maker;
/// Whether samples may be given. Throws where that is the program's mistake.
- (BOOL)mayAppendFrom:(id)sender with:(SEL)selector what:(NSString *)what;
- (void)fail:(NSError *)error;
/// Asks the inputs that wait for it whether they may have more now.
- (void)wake;
@end
@interface AVAssetWriterInput ()
@property (weak) AVAssetWriter *writer;
@property NSInteger place;
@property (weak) id adaptor;
- (BOOL)give:(BOOL (^)(AVFXMaker *maker, NSInteger track))body;
- (void)pull;
- (BOOL)isDone;
@end

/// The error of a file that is there already.
static NSError *Exists(OSStatus status) {
    return [NSError errorWithDomain:AVFoundationErrorDomain code:AVErrorFileAlreadyExists userInfo:@{
        NSLocalizedDescriptionKey: @"Cannot Save", NSLocalizedRecoverySuggestionErrorKey: @"Try a different file name, or remove the file.",
        NSUnderlyingErrorKey: [NSError errorWithDomain:NSOSStatusErrorDomain code:status userInfo:nil],
    }];
}

@implementation AVAssetWriter {
    NSURL *_location, *_temporary;
    NSString *_type, *_profile;
    AVAssetWriterStatus _status;
    NSError *_error;
    NSArray *_metadata;
    NSMutableArray<AVAssetWriterInput *> *_inputs;
    NSMutableArray<AVAssetWriterInputGroup *> *_groups;
    AVFXMaker *_maker;
    BOOL _hasSession, _isEnding, _isForNetwork, _isCombinable, _usesStorage;
    CMTime _fragment, _firstFragment, _hint, _segment, _segmentStart;
    NSInteger _sequence;
    CMTimeScale _scale;
    __weak id<AVAssetWriterDelegate> _delegate;
}
+ (instancetype)assetWriterWithURL:(NSURL *)outputURL fileType:(AVFileType)outputFileType error:(NSError **)outError {
    return [[self alloc] initWithURL:outputURL fileType:outputFileType error:outError];
}
- (instancetype)initWithURL:(NSURL *)outputURL fileType:(AVFileType)outputFileType error:(NSError **)outError {
    if (!outputURL) REFUSE("invalid parameter not satisfying: outputURL != nil");
    if (!outputURL.isFileURL) REFUSE("outputURL must be a file URL");
    if (!outputFileType || ![AVFXMaker canWrite:outputFileType]) REFUSE("Invalid file type UTI.  Available file types are: %@", [AVFXMaker.types componentsJoinedByString:@", "]);
    if ((self = [self initWithType:outputFileType])) _location = [outputURL copy];
    return self;
}
- (instancetype)initWithContentType:(UTType *)outputContentType {
    if (![AVFXMaker canWrite:outputContentType.identifier]) REFUSE("Invalid content type");
    return [self initWithType:outputContentType.identifier];
}
- (instancetype)initWithType:(NSString *)type {
    if (!(self = [super init])) return nil;
    _type = [type copy], _inputs = [NSMutableArray array], _groups = [NSMutableArray array], _metadata = @[];
    _fragment = _firstFragment = _hint = _segment = _segmentStart = kCMTimeInvalid;
    return self;
}
- (AVFXMaker *)maker { return _maker; }
- (NSURL *)outputURL { return _location; }
- (AVFileType)outputFileType { return _type; }
- (NSArray<AVMediaType> *)availableMediaTypes {
    if ([AVFXMaker isSound:_type]) return @[AVMediaTypeAudio];
    return @[AVMediaTypeVideo, AVMediaTypeAudio, AVMediaTypeText, AVMediaTypeSubtitle, AVMediaTypeClosedCaption, AVMediaTypeTimecode, AVMediaTypeMetadata, AVMediaTypeAuxiliaryPicture,
             AVMediaTypeHaptic, @"scen"];
}
- (AVAssetWriterStatus)status { @synchronized (self) { return _status; } }
- (void)setStatus:(AVAssetWriterStatus)status {
    [self willChangeValueForKey:@"status"];
    @synchronized (self) { _status = status; }
    [self didChangeValueForKey:@"status"];
}
- (NSError *)error { @synchronized (self) { return _error; } }
- (void)fail:(NSError *)error {
    @synchronized (self) { _error = error; }
    self.status = AVAssetWriterStatusFailed;
}

/// Throws when the file is begun, for what is settled then.
#define BEFORE_WRITING if (self.status != AVAssetWriterStatusUnknown) THROW(NSInternalInconsistencyException, "Cannot call method when status is %ld", (long)self.status)
#define WHILE_WRITING if (self.status != AVAssetWriterStatusWriting) THROW(NSInternalInconsistencyException, "Cannot call method when status is %ld", (long)self.status)

- (NSArray<AVMetadataItem *> *)metadata { return _metadata; }
- (void)setMetadata:(NSArray<AVMetadataItem *> *)value { BEFORE_WRITING; _metadata = [value copy] ?: @[]; }
- (BOOL)shouldOptimizeForNetworkUse { return _isForNetwork; }
- (void)setShouldOptimizeForNetworkUse:(BOOL)value { BEFORE_WRITING; _isForNetwork = value; }
- (NSURL *)directoryForTemporaryFiles { return _temporary; }
- (void)setDirectoryForTemporaryFiles:(NSURL *)value { BEFORE_WRITING; _temporary = [value copy]; }
- (CMTime)movieFragmentInterval { return _fragment; }
- (void)setMovieFragmentInterval:(CMTime)value { BEFORE_WRITING; _fragment = value; }
- (CMTime)initialMovieFragmentInterval { return _firstFragment; }
- (void)setInitialMovieFragmentInterval:(CMTime)value { BEFORE_WRITING; _firstFragment = value; }
- (NSInteger)initialMovieFragmentSequenceNumber { return _sequence; }
- (void)setInitialMovieFragmentSequenceNumber:(NSInteger)value { BEFORE_WRITING; _sequence = value; }
- (BOOL)producesCombinableFragments { return _isCombinable; }
- (void)setProducesCombinableFragments:(BOOL)value { BEFORE_WRITING; _isCombinable = value; }
- (CMTime)overallDurationHint { return _hint; }
- (void)setOverallDurationHint:(CMTime)value { BEFORE_WRITING; _hint = value; }
- (CMTimeScale)movieTimeScale { return _scale; }
- (void)setMovieTimeScale:(CMTimeScale)value { BEFORE_WRITING; _scale = value; }
- (CMTime)preferredOutputSegmentInterval { return _segment; }
- (void)setPreferredOutputSegmentInterval:(CMTime)value { BEFORE_WRITING; _segment = value; }
- (CMTime)initialSegmentStartTime { return _segmentStart; }
- (void)setInitialSegmentStartTime:(CMTime)value { BEFORE_WRITING; _segmentStart = value; }
- (AVFileTypeProfile)outputFileTypeProfile { return _profile; }
- (void)setOutputFileTypeProfile:(AVFileTypeProfile)value { BEFORE_WRITING; _profile = [value copy]; }
- (id<AVAssetWriterDelegate>)delegate { return _delegate; }
- (void)setDelegate:(id<AVAssetWriterDelegate>)value { _delegate = value; }
- (void)flushSegment {}
- (BOOL)isProVideoStorageSupported { return NO; }
- (BOOL)usesProVideoStorage { return _usesStorage; }
- (void)setUsesProVideoStorage:(BOOL)value { _usesStorage = value; }

- (NSArray<AVAssetWriterInput *> *)inputs { return [_inputs copy]; }
- (BOOL)canApplyOutputSettings:(NSDictionary<NSString *, id> *)outputSettings forMediaType:(AVMediaType)mediaType {
    if (![self.availableMediaTypes containsObject:mediaType]) return NO;
    // A movie file can hold anything as it is, but the other kinds need to know what comes.
    return outputSettings || [_type isEqual:AVFileTypeQuickTimeMovie] || [AVFXMaker isSound:_type];
}
- (BOOL)canAddInput:(AVAssetWriterInput *)input {
    if (!input || self.status != AVAssetWriterStatusUnknown || (input.writer && input.writer != self)) return NO;
    return [self canApplyOutputSettings:input.outputSettings forMediaType:input.mediaType] || (input.sourceFormatHint && [self.availableMediaTypes containsObject:input.mediaType]);
}
- (void)addInput:(AVAssetWriterInput *)input {
    BEFORE_WRITING;
    if (![self canAddInput:input]) REFUSE("In order to perform passthrough to file type %@, please provide a format hint in the AVAssetWriterInput initializer", _type);
    if ([_inputs indexOfObjectIdenticalTo:input] != NSNotFound) return;
    input.writer = self, input.place = _inputs.count;
    [_inputs addObject:input];
}
- (NSArray<AVAssetWriterInputGroup *> *)inputGroups { return [_groups copy]; }
- (BOOL)canAddInputGroup:(AVAssetWriterInputGroup *)inputGroup {
    for (AVAssetWriterInput *input in inputGroup.inputs) if (input.writer != self) return NO;
    return inputGroup && self.status == AVAssetWriterStatusUnknown;
}
- (void)addInputGroup:(AVAssetWriterInputGroup *)inputGroup {
    BEFORE_WRITING;
    if (![self canAddInputGroup:inputGroup]) REFUSE("The inputs of the group must have been added to the receiver");
    [_groups addObject:inputGroup];
}

- (BOOL)startWriting {
    BEFORE_WRITING;
    if (!_location) {
        [self fail:AVFXError(AVErrorOperationNotSupportedForAsset, 0, nil)];
        return NO;
    }
    if ([NSFileManager.defaultManager fileExistsAtPath:_location.path]) {
        [self fail:Exists(-12412)];
        return NO;
    }
    _maker = [AVFXMaker open:_location.path type:_type metadata:_metadata inputs:_inputs];
    if (!_maker) {
        [self fail:AVFXError(AVErrorUnknown, -17913, nil)];
        return NO;
    }
    self.status = AVAssetWriterStatusWriting;
    [self wake];
    return YES;
}
- (void)startSessionAtSourceTime:(CMTime)startTime {
    WHILE_WRITING;
    if (!CMTIME_IS_NUMERIC(startTime)) REFUSE("invalid parameter not satisfying: CMTIME_IS_NUMERIC(startTime)");
    _hasSession = YES;
    [_maker beginAt:startTime];
}
- (void)endSessionAtSourceTime:(CMTime)endTime {
    WHILE_WRITING;
    if (!CMTIME_IS_NUMERIC(endTime)) REFUSE("invalid parameter not satisfying: CMTIME_IS_NUMERIC(endTime)");
    [_maker endAt:endTime];
}
- (BOOL)mayAppendFrom:(id)sender with:(SEL)selector what:(NSString *)what {
    AVAssetWriterStatus status = self.status;
    if (status == AVAssetWriterStatusUnknown) {
        [NSException raise:NSInternalInconsistencyException format:@"*** -[%@ %@] Cannot call method when status is 0", [sender class], NSStringFromSelector(selector)];
    }
    if (status == AVAssetWriterStatusWriting && !_hasSession) {
        [NSException raise:NSInternalInconsistencyException format:@"*** -[%@ %@] Must start a session (using -[AVAssetWriter startSessionAtSourceTime:) before appending %@", [sender class],
         NSStringFromSelector(selector), what];
    }
    return status == AVAssetWriterStatusWriting && !_isEnding;
}
- (void)wake { for (AVAssetWriterInput *input in _inputs) [input pull]; }

- (void)cancelWriting {
    if (self.status == AVAssetWriterStatusUnknown || self.status == AVAssetWriterStatusWriting) self.status = AVAssetWriterStatusCancelled;
    AVFXMaker *maker = _maker;
    _maker = nil;
    if (maker) [NSFileManager.defaultManager removeItemAtURL:_location error:NULL];
}
- (void)complete {
    AVFXMaker *maker = _maker;
    for (AVAssetWriterInput *input in _inputs) [input markAsFinished];
    BOOL isDone = [maker finish];
    if (self.status != AVAssetWriterStatusWriting) return;
    _maker = nil;
    if (isDone) self.status = AVAssetWriterStatusCompleted;
    else [self fail:AVFXError(AVErrorUnknown, -12785, nil)];
}
- (BOOL)finishWriting {
    WHILE_WRITING;
    _isEnding = YES;
    [self complete];
    return self.status == AVAssetWriterStatusCompleted;
}
- (void)finishWritingWithCompletionHandler:(void (^)(void))handler {
    // One that failed or was cancelled still answers.
    if (self.status != AVAssetWriterStatusFailed && self.status != AVAssetWriterStatusCancelled) {
        WHILE_WRITING;
        _isEnding = YES;
    }
    AVFXAsync(^{
        if (self.status == AVAssetWriterStatusWriting) [self complete];
        if (handler) handler();
    });
}
@end

@implementation AVAssetWriterInput {
    NSString *_type, *_language, *_tag, *_dataLocation;
    NSDictionary *_settings;
    id _format;
    NSArray *_metadata;
    BOOL _isLive, _isDisabled, _isFinished, _hasPasses;
    CGSize _size;
    CGAffineTransform _transform;
    float _volume;
    CMTimeScale _scale;
    CMTime _chunk;
    NSInteger _alignment;
    NSURL *_base;
    AVFXFeeder *_feeder;
    NSMutableDictionary<NSString *, NSMutableArray *> *_associations;
}
+ (instancetype)assetWriterInputWithMediaType:(AVMediaType)mediaType outputSettings:(NSDictionary<NSString *, id> *)outputSettings {
    return [[self alloc] initWithMediaType:mediaType outputSettings:outputSettings sourceFormatHint:NULL];
}
+ (instancetype)assetWriterInputWithMediaType:(AVMediaType)mediaType outputSettings:(NSDictionary<NSString *, id> *)outputSettings sourceFormatHint:(CMFormatDescriptionRef)sourceFormatHint {
    return [[self alloc] initWithMediaType:mediaType outputSettings:outputSettings sourceFormatHint:sourceFormatHint];
}
- (instancetype)initWithMediaType:(AVMediaType)mediaType outputSettings:(NSDictionary<NSString *, id> *)outputSettings {
    return [self initWithMediaType:mediaType outputSettings:outputSettings sourceFormatHint:NULL];
}
- (instancetype)initWithMediaType:(AVMediaType)mediaType outputSettings:(NSDictionary<NSString *, id> *)outputSettings sourceFormatHint:(CMFormatDescriptionRef)sourceFormatHint {
    if (!mediaType) REFUSE("invalid parameter not satisfying: mediaType != nil");
    if (outputSettings && !outputSettings.count) REFUSE("Output settings dictionary is empty and valid");
    if (outputSettings) {
        NSArray *needed = [mediaType isEqual:AVMediaTypeVideo] ? @[AVVideoCodecKey, AVVideoWidthKey, AVVideoHeightKey] :
            [mediaType isEqual:AVMediaTypeAudio] ? @[AVFormatIDKey, AVSampleRateKey, AVNumberOfChannelsKey] : nil;
        if (!needed) REFUSE("Output settings are not supported for media type %@", mediaType);
        // The size may come from the format of what will be given.
        BOOL hasSize = sourceFormatHint && [mediaType isEqual:AVMediaTypeVideo];
        for (NSString *key in needed) {
            if (hasSize && ![key isEqual:AVVideoCodecKey]) continue;
            if (!outputSettings[key]) {
                [NSException raise:NSInvalidArgumentException format:@"*** -[%@ initWithMediaType:outputSettings:sourceFormatHint:] Missing required key %@", self.class,
                 [key isEqual:AVVideoCodecKey] ? @"AVVideoCodecKey" : [key isEqual:AVVideoWidthKey] ? @"AVVideoWidthKey" : [key isEqual:AVVideoHeightKey] ? @"AVVideoHeightKey" : key];
            }
        }
        if (hasSize && !outputSettings[AVVideoWidthKey]) {
            CMVideoDimensions size = CMVideoFormatDescriptionGetDimensions(sourceFormatHint);
            NSMutableDictionary *whole = [outputSettings mutableCopy];
            whole[AVVideoWidthKey] = @(size.width), whole[AVVideoHeightKey] = @(size.height);
            outputSettings = whole;
        }
    }
    if (!(self = [super init])) return nil;
    _type = [mediaType copy], _settings = [outputSettings copy], _format = (__bridge id)sourceFormatHint, _metadata = @[], _transform = CGAffineTransformIdentity;
    _chunk = kCMTimeInvalid, _associations = [NSMutableDictionary dictionary], _dataLocation = AVAssetWriterInputMediaDataLocationInterleavedWithMainMediaData;
    _volume = [mediaType isEqual:AVMediaTypeAudio] ? 1 : 0;
    __weak AVAssetWriterInput *weak = self;
    _feeder = [[AVFXFeeder alloc] initWithRoom:^{ return weak.readyForMoreMediaData; }];
    return self;
}
- (AVMediaType)mediaType { return _type; }
- (NSDictionary<NSString *, id> *)outputSettings { return _settings; }
- (CMFormatDescriptionRef)sourceFormatHint { return (__bridge CMFormatDescriptionRef)_format; }

/// Throws when the file is begun, for what is settled then.
#define BEFORE_STARTING if (self.writer && self.writer.status != AVAssetWriterStatusUnknown) THROW(NSInternalInconsistencyException, "Cannot call method when status is %ld", (long)self.writer.status)

- (NSArray<AVMetadataItem *> *)metadata { return _metadata; }
- (void)setMetadata:(NSArray<AVMetadataItem *> *)value { BEFORE_STARTING; _metadata = [value copy] ?: @[]; }
- (BOOL)expectsMediaDataInRealTime { return _isLive; }
- (void)setExpectsMediaDataInRealTime:(BOOL)value { BEFORE_STARTING; _isLive = value; }
- (NSString *)languageCode { return _language; }
- (void)setLanguageCode:(NSString *)value { BEFORE_STARTING; _language = [value copy]; }
- (NSString *)extendedLanguageTag { return _tag; }
- (void)setExtendedLanguageTag:(NSString *)value { BEFORE_STARTING; _tag = [value copy]; }
- (CGSize)naturalSize { return _size; }
- (void)setNaturalSize:(CGSize)value { BEFORE_STARTING; _size = value; }
- (CGAffineTransform)transform { return _transform; }
- (void)setTransform:(CGAffineTransform)value { BEFORE_STARTING; _transform = value; }
- (float)preferredVolume { return _volume; }
- (void)setPreferredVolume:(float)value { BEFORE_STARTING; _volume = value; }
- (BOOL)marksOutputTrackAsEnabled { return !_isDisabled; }
- (void)setMarksOutputTrackAsEnabled:(BOOL)value { BEFORE_STARTING; _isDisabled = !value; }
- (CMTimeScale)mediaTimeScale { return _scale; }
- (void)setMediaTimeScale:(CMTimeScale)value {
    BEFORE_STARTING;
    if (value && [_type isEqual:AVMediaTypeAudio]) REFUSE("Cannot set mediaTimeScale on an asset writer input with media type AVMediaTypeAudio");
    _scale = value;
}
- (CMTime)preferredMediaChunkDuration { return _chunk; }
- (void)setPreferredMediaChunkDuration:(CMTime)value { BEFORE_STARTING; _chunk = value; }
- (NSInteger)preferredMediaChunkAlignment { return _alignment; }
- (void)setPreferredMediaChunkAlignment:(NSInteger)value { BEFORE_STARTING; _alignment = value; }
- (NSURL *)sampleReferenceBaseURL { return _base; }
- (void)setSampleReferenceBaseURL:(NSURL *)value { BEFORE_STARTING; _base = [value copy]; }
- (AVAssetWriterInputMediaDataLocation)mediaDataLocation { return _dataLocation; }
- (void)setMediaDataLocation:(AVAssetWriterInputMediaDataLocation)value { BEFORE_STARTING; _dataLocation = [value copy]; }
- (BOOL)canAddTrackAssociationWithTrackOfInput:(AVAssetWriterInput *)input type:(NSString *)trackAssociationType { return input && input != self && trackAssociationType; }
- (void)addTrackAssociationWithTrackOfInput:(AVAssetWriterInput *)input type:(NSString *)trackAssociationType {
    BEFORE_STARTING;
    if (![self canAddTrackAssociationWithTrackOfInput:input type:trackAssociationType]) REFUSE("Cannot associate the tracks of the inputs");
    if (!_associations[trackAssociationType]) _associations[trackAssociationType] = [NSMutableArray array];
    [_associations[trackAssociationType] addObject:input];
}

// Every input is encoded in one pass.
- (BOOL)performsMultiPassEncodingIfSupported { return _hasPasses; }
- (void)setPerformsMultiPassEncodingIfSupported:(BOOL)value { BEFORE_STARTING; _hasPasses = value; }
- (BOOL)canPerformMultiplePasses { return NO; }
- (AVAssetWriterInputPassDescription *)currentPassDescription {
    return self.writer.status == AVAssetWriterStatusWriting && !_isFinished ? [AVAssetWriterInputPassDescription made] : nil;
}
- (void)respondToEachPassDescriptionOnQueue:(dispatch_queue_t)queue usingBlock:(dispatch_block_t)block {
    if (!queue || !block) REFUSE("invalid parameter not satisfying: queue != nil && block != nil");
    dispatch_async(queue, block);
}
- (void)markCurrentPassAsFinished { [self markAsFinished]; }

#pragma mark Giving samples

- (BOOL)isDone { @synchronized (self) { return _isFinished; } }
- (BOOL)isReadyForMoreMediaData {
    AVFXMaker *maker = self.writer.maker;
    return maker && self.writer.status == AVAssetWriterStatusWriting && !self.isDone && (_isLive || [maker isReady:self.place]);
}
- (void)requestMediaDataWhenReadyOnQueue:(dispatch_queue_t)queue usingBlock:(void (^)(void))block {
    if (!queue || !block) REFUSE("invalid parameter not satisfying: queue != nil && block != nil");
    if (![_feeder ask:block on:queue]) THROW(NSInternalInconsistencyException, "cannot be called more than once");
}
- (void)pull { [_feeder wake]; }
- (BOOL)give:(BOOL (^)(AVFXMaker *, NSInteger))body {
    AVAssetWriter *writer = self.writer;
    AVFXMaker *maker = writer.maker;
    if (!maker || self.isDone) return NO;
    BOOL isGiven = body(maker, self.place);
    if (!isGiven) [writer fail:AVFXError(AVErrorUnknown, -12737, nil)];
    else [writer wake];
    return isGiven;
}
- (BOOL)appendSampleBuffer:(CMSampleBufferRef)sampleBuffer {
    if (!sampleBuffer) REFUSE("invalid parameter not satisfying: sampleBuffer != ((void*)0)");
    AVAssetWriter *writer = self.writer;
    if (!writer) THROW(NSInternalInconsistencyException, "Cannot call method when status is 0");
    if (![writer mayAppendFrom:self with:_cmd what:@"sample buffers"] || self.isDone) return NO;
    CVPixelBufferRef pixels = CMSampleBufferGetImageBuffer(sampleBuffer);
    if (pixels) {
        CMTime time = CMSampleBufferGetPresentationTimeStamp(sampleBuffer);
        AVFXPicture *picture = AVFXPictureOf(pixels);
        return [self give:^(AVFXMaker *maker, NSInteger track) { return (BOOL)(picture && [maker picture:picture at:time to:track]); }];
    }
    // An empty buffer only marks a place.
    if (!CMSampleBufferGetNumSamples(sampleBuffer)) return YES;
    AVFXSample *sample = AVFXSampleOf(sampleBuffer);
    return [self give:^(AVFXMaker *maker, NSInteger track) { return (BOOL)(sample && [maker sample:sample to:track]); }];
}
- (void)markAsFinished {
    @synchronized (self) {
        if (_isFinished) return;
        _isFinished = YES;
    }
    [_feeder stop];
    AVAssetWriter *writer = self.writer;
    [writer.maker finish:self.place];
    [writer wake];
}
@end

@implementation AVAssetWriterInputPassDescription
+ (AVAssetWriterInputPassDescription *)made { return [[self alloc] initMade]; }
- (instancetype)initMade { return [super init]; }
- (NSArray<NSValue *> *)sourceTimeRanges { return @[[NSValue valueWithCMTimeRange:CMTimeRangeMake(kCMTimeZero, kCMTimePositiveInfinity)]]; }
@end

@implementation AVAssetWriterInputGroup {
    NSArray *_inputs;
    AVAssetWriterInput *_default;
}
+ (instancetype)assetWriterInputGroupWithInputs:(NSArray<AVAssetWriterInput *> *)inputs defaultInput:(AVAssetWriterInput *)defaultInput {
    return [[self alloc] initWithInputs:inputs defaultInput:defaultInput];
}
- (instancetype)initWithInputs:(NSArray<AVAssetWriterInput *> *)inputs defaultInput:(AVAssetWriterInput *)defaultInput {
    if (defaultInput && ![inputs containsObject:defaultInput]) REFUSE("defaultInput must be one of inputs");
    if ((self = [super init])) _inputs = [inputs copy], _default = defaultInput;
    return self;
}
- (NSArray<AVAssetWriterInput *> *)inputs { return _inputs; }
- (AVAssetWriterInput *)defaultInput { return _default; }
@end

@implementation AVAssetWriterInputPixelBufferAdaptor {
    AVAssetWriterInput *_input;
    NSDictionary *_attributes;
    CVPixelBufferPoolRef _pool;
}
+ (instancetype)assetWriterInputPixelBufferAdaptorWithAssetWriterInput:(AVAssetWriterInput *)input sourcePixelBufferAttributes:(NSDictionary<NSString *, id> *)sourcePixelBufferAttributes {
    return [[self alloc] initWithAssetWriterInput:input sourcePixelBufferAttributes:sourcePixelBufferAttributes];
}
- (instancetype)initWithAssetWriterInput:(AVAssetWriterInput *)input sourcePixelBufferAttributes:(NSDictionary<NSString *, id> *)sourcePixelBufferAttributes {
    if (!input) REFUSE("invalid parameter not satisfying: input != nil");
    if (input.adaptor) REFUSE("Cannot create a new pixel buffer adaptor with an asset writer input that is already attached to a pixel buffer adaptor");
    if (![input.mediaType isEqual:AVMediaTypeVideo]) REFUSE("Media type of asset writer input must be AVMediaTypeVideo");
    if (input.writer.status > AVAssetWriterStatusUnknown) REFUSE("Cannot create a new pixel buffer adaptor with an asset writer input that has already started writing");
    if ((self = [super init])) _input = input, _attributes = [sourcePixelBufferAttributes copy], input.adaptor = self;
    return self;
}
- (void)dealloc { CVPixelBufferPoolRelease(_pool); }
- (AVAssetWriterInput *)assetWriterInput { return _input; }
- (NSDictionary<NSString *, id> *)sourcePixelBufferAttributes { return _attributes; }
- (CVPixelBufferPoolRef)pixelBufferPool {
    @synchronized (self) {
        if (!_pool && _attributes && _input.writer.status == AVAssetWriterStatusWriting) {
            NSMutableDictionary *whole = [_attributes mutableCopy];
            NSDictionary *settings = _input.outputSettings;
            NSString *width = (__bridge NSString *)kCVPixelBufferWidthKey, *height = (__bridge NSString *)kCVPixelBufferHeightKey, *kind = (__bridge NSString *)kCVPixelBufferPixelFormatTypeKey;
            if (!whole[width] && settings[AVVideoWidthKey]) whole[width] = settings[AVVideoWidthKey];
            if (!whole[height] && settings[AVVideoHeightKey]) whole[height] = settings[AVVideoHeightKey];
            if (!whole[kind]) whole[kind] = @(kCVPixelFormatType_32BGRA);
            CVPixelBufferPoolCreate(NULL, NULL, (__bridge CFDictionaryRef)whole, &_pool);
        }
        return _pool;
    }
}
- (BOOL)appendPixelBuffer:(CVPixelBufferRef)pixelBuffer withPresentationTime:(CMTime)presentationTime {
    if (!pixelBuffer) REFUSE("invalid parameter not satisfying: pixelBuffer != NULL");
    AVAssetWriter *writer = _input.writer;
    if (!writer) THROW(NSInternalInconsistencyException, "Cannot call method when status is 0");
    if (![writer mayAppendFrom:self with:_cmd what:@"pixel buffers"] || _input.isDone) return NO;
    AVFXPicture *picture = AVFXPictureOf(pixelBuffer);
    return [_input give:^(AVFXMaker *maker, NSInteger track) { return (BOOL)(picture && [maker picture:picture at:presentationTime to:track]); }];
}
@end

#pragma mark Export

@implementation AVAssetExportSession {
    AVAsset *_asset;
    NSString *_preset, *_type, *_algorithm;
    AVAssetTrackGroupOutputHandling _groupHandling;
    AVFXExport *_export;
    NSURL *_location, *_temporary;
    AVAssetExportSessionStatus _status;
    NSError *_error;
    CMTimeRange _range;
    BOOL _isForNetwork, _isSerial, _isBegun, _isCancelled, _hasPasses;
    long long _limit;
    NSArray *_metadata;
    AVMetadataItemFilter *_filter;
    AVAudioMix *_mix;
    AVVideoComposition *_composition;
}
+ (instancetype)exportSessionWithAsset:(AVAsset *)asset presetName:(NSString *)presetName { return [[self alloc] initWithAsset:asset presetName:presetName]; }
- (instancetype)initWithAsset:(AVAsset *)asset presetName:(NSString *)presetName {
    if (!asset || !presetName) REFUSE("invalid parameter not satisfying: asset != nil && presetName != nil");
    AVFXExport *export = [AVFXExport preset:presetName];
    if (!export || !(self = [super init])) return nil;
    _asset = [asset copy], _preset = [presetName copy], _export = export, _range = CMTimeRangeMake(CMTimeMake(0, 1), kCMTimePositiveInfinity);
    _algorithm = AVAudioTimePitchAlgorithmSpectral;
    return self;
}
- (NSString *)presetName { return _preset; }
- (AVAsset *)asset { return _asset; }

/// Throws once the export was asked for, for what is settled then.
#define BEFORE_EXPORT(name) if (_isBegun) THROW(NSInternalInconsistencyException, "Cannot alter " name " attribute on an AVAssetExportSession after an export has started.")

- (AVFileType)outputFileType { return _type; }
- (void)setOutputFileType:(AVFileType)value {
    BEFORE_EXPORT("output file type");
    if (value && ![_export.types containsObject:value]) REFUSE("Invalid output file type");
    _type = [value copy];
}
- (NSURL *)outputURL { return _location; }
- (void)setOutputURL:(NSURL *)value { BEFORE_EXPORT("output URL"); _location = [value copy]; }
- (BOOL)shouldOptimizeForNetworkUse { return _isForNetwork; }
- (void)setShouldOptimizeForNetworkUse:(BOOL)value { BEFORE_EXPORT("network use"); _isForNetwork = value; }
- (BOOL)allowsParallelizedExport { return !_isSerial; }
- (void)setAllowsParallelizedExport:(BOOL)value { _isSerial = !value; }
- (AVAssetExportSessionStatus)status { @synchronized (self) { return _status; } }
- (NSError *)error { @synchronized (self) { return _error; } }
- (float)progress { return self.status == AVAssetExportSessionStatusCompleted ? 1 : _export.progress; }
- (void)end:(AVAssetExportSessionStatus)status with:(NSError *)error {
    [self willChangeValueForKey:@"status"];
    @synchronized (self) { _status = status, _error = error; }
    [self didChangeValueForKey:@"status"];
}

- (void)exportAsynchronouslyWithCompletionHandler:(void (^)(void))handler {
    if (_isBegun) THROW(NSInternalInconsistencyException, "Cannot call exportAsynchronouslyWithCompletionHandler: more than once.");
    _isBegun = YES;
    if (!_location) THROW(NSInternalInconsistencyException, "outputURL cannot be nil");
    if (!_type) THROW(NSInternalInconsistencyException, "outputFileType cannot be nil");
    [self end:AVAssetExportSessionStatusExporting with:nil];
    AVFXAsync(^{
        [self run];
        if (handler) handler();
    });
}
- (void)run {
    if (_asset.fault) {
        [self end:AVAssetExportSessionStatusFailed with:_asset.fault];
        return;
    }
    if ([NSFileManager.defaultManager fileExistsAtPath:_location.path]) {
        [self end:AVAssetExportSessionStatusFailed with:Exists(-12101)];
        return;
    }
    NSArray *tracks = _asset.tracks, *items = _metadata ?: _asset.metadata;
    if (_filter) items = [AVMetadataItem metadataItemsFromArray:items filteredByMetadataItemFilter:_filter];
    AVFXFilm *film = [AVFXFilm filmOf:tracks];
    BOOL isDone = film && [_export run:film range:_range tracks:[tracks valueForKey:@"trackID"] ramps:AVFXRampsOf(_mix, tracks) metadata:items to:_location.path type:_type];
    if (isDone) {
        [self end:AVAssetExportSessionStatusCompleted with:nil];
        return;
    }
    // Nothing of a file that isn't whole is left.
    [NSFileManager.defaultManager removeItemAtURL:_location error:NULL];
    BOOL isCancelled;
    @synchronized (self) { isCancelled = _isCancelled; }
    if (isCancelled) [self end:AVAssetExportSessionStatusCancelled with:AVFXError(AVErrorOperationCancelled, 0, nil)];
    else [self end:AVAssetExportSessionStatusFailed with:AVFXError(AVErrorOperationNotSupportedForAsset, -16976, nil)];
}
- (void)cancelExport {
    @synchronized (self) { _isCancelled = YES; }
    [_export cancel];
}

+ (NSArray<NSString *> *)allExportPresets {
    // The one that keeps the samples as they are fits every asset, and isn't listed.
    return [AVFXExport.presets filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"self != %@", AVAssetExportPresetPassthrough]];
}
+ (NSArray<NSString *> *)exportPresetsCompatibleWithAsset:(AVAsset *)asset {
    BOOL hasSound = [asset tracksWithMediaType:AVMediaTypeAudio].count > 0;
    NSMutableArray *presets = [NSMutableArray array];
    for (NSString *name in self.allExportPresets) {
        AVFXExport *export = [AVFXExport preset:name];
        // What makes sound files needs sound, and what keeps alpha pictures that have it.
        if (!export.needsAlpha && (export.hasPictures || hasSound)) [presets addObject:name];
    }
    return presets;
}
+ (void)determineCompatibilityOfExportPreset:(NSString *)presetName withAsset:(AVAsset *)asset outputFileType:(AVFileType)outputFileType completionHandler:(void (^)(BOOL))handler {
    AVFXAsync(^{
        BOOL isFit = [[self exportPresetsCompatibleWithAsset:asset] containsObject:presetName];
        handler(isFit && (!outputFileType || [[AVFXExport preset:presetName].types containsObject:outputFileType]));
    });
}
- (NSArray<AVFileType> *)supportedFileTypes { return _export.types; }
- (void)determineCompatibleFileTypesWithCompletionHandler:(void (^)(NSArray<AVFileType> *))handler { AVFXAsync(^{ handler(self.supportedFileTypes); }); }
- (CMTimeRange)timeRange { return _range; }
- (void)setTimeRange:(CMTimeRange)value { BEFORE_EXPORT("time range"); _range = value; }
- (CMTime)maxDuration { return kCMTimeInvalid; }
- (long long)estimatedOutputFileLength { return 0; }
- (long long)fileLengthLimit { return _limit; }
- (void)setFileLengthLimit:(long long)value { BEFORE_EXPORT("file length limit"); _limit = value; }
- (void)estimateMaximumDurationWithCompletionHandler:(void (^)(CMTime, NSError *))handler {
    AVFXAsync(^{ handler(self->_asset.fault ? kCMTimeInvalid : self->_asset.duration, self->_asset.fault); });
}
- (void)estimateOutputFileLengthWithCompletionHandler:(void (^)(int64_t, NSError *))handler {
    AVFXAsync(^{
        double rate = 0;
        for (AVAssetTrack *track in self->_asset.tracks) rate += track.estimatedDataRate;
        CMTime length = CMTimeRangeGetIntersection(self->_range, CMTimeRangeMake(kCMTimeZero, self->_asset.duration)).duration;
        handler((int64_t)(rate / 8 * CMTimeGetSeconds(length)), self->_asset.fault);
    });
}
- (NSArray<AVMetadataItem *> *)metadata { return _metadata; }
- (void)setMetadata:(NSArray<AVMetadataItem *> *)value { BEFORE_EXPORT("metadata"); _metadata = [value copy]; }
- (AVMetadataItemFilter *)metadataItemFilter { return _filter; }
- (void)setMetadataItemFilter:(AVMetadataItemFilter *)value { BEFORE_EXPORT("metadata item filter"); _filter = value; }
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { return _algorithm; }
- (void)setAudioTimePitchAlgorithm:(AVAudioTimePitchAlgorithm)value { BEFORE_EXPORT("audio time pitch algorithm"); _algorithm = [value copy]; }
- (AVAudioMix *)audioMix { return _mix; }
- (void)setAudioMix:(AVAudioMix *)value { BEFORE_EXPORT("audio mix"); _mix = [value copy]; }
- (AVVideoComposition *)videoComposition { return _composition; }
- (void)setVideoComposition:(AVVideoComposition *)value { BEFORE_EXPORT("video composition"); _composition = value; }
- (id<AVVideoCompositing>)customVideoCompositor { return nil; }
- (AVAssetTrackGroupOutputHandling)audioTrackGroupHandling { return _groupHandling; }
- (void)setAudioTrackGroupHandling:(AVAssetTrackGroupOutputHandling)value { _groupHandling = value; }
- (BOOL)canPerformMultiplePassesOverSourceMediaData { return _hasPasses; }
- (void)setCanPerformMultiplePassesOverSourceMediaData:(BOOL)value { _hasPasses = value; }
- (NSURL *)directoryForTemporaryFiles { return _temporary; }
- (void)setDirectoryForTemporaryFiles:(NSURL *)value { BEFORE_EXPORT("directory for temporary files"); _temporary = [value copy]; }
- (void)configureForResumableExportWithCompletionHandler:(void (^)(AVAssetExportSessionResumptionState *))handler { if (handler) AVFXAsync(^{ handler(nil); }); }
@end
