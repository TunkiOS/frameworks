#import "Internal.h"

// There are no cameras and no microphones here, so a session can be put together, started and stopped, and nothing ever comes out of it. Nothing can be connected either.

@interface AVCaptureOutput ()
- (instancetype)initEmpty;
@property (weak) AVCaptureSession *session;
@end
@interface AVCaptureInput ()
- (instancetype)initEmpty;
@property (weak) AVCaptureSession *session;
@end

@implementation AVCaptureSession {
    NSMutableArray<AVCaptureInput *> *_inputs;
    NSMutableArray<AVCaptureOutput *> *_outputs;
    NSString *_preset;
    BOOL _isRunning, _defersItself;
    __weak id<AVCaptureSessionControlsDelegate> _controller;
    __weak id<AVCaptureSessionDeferredStartDelegate> _deferrer;
    dispatch_queue_t _controlQueue, _deferQueue;
    NSInteger _changes;
}
- (instancetype)init {
    if ((self = [super init])) _inputs = [NSMutableArray array], _outputs = [NSMutableArray array], _preset = AVCaptureSessionPresetHigh, _defersItself = YES;
    return self;
}
static NSArray<NSString *> *Presets(void) {
    return @[AVCaptureSessionPresetPhoto, AVCaptureSessionPresetHigh, AVCaptureSessionPresetMedium, AVCaptureSessionPresetLow, AVCaptureSessionPreset320x240, AVCaptureSessionPreset352x288,
             AVCaptureSessionPreset640x480, AVCaptureSessionPreset960x540, AVCaptureSessionPreset1280x720, AVCaptureSessionPreset1920x1080, AVCaptureSessionPreset3840x2160,
             AVCaptureSessionPresetiFrame960x540, AVCaptureSessionPresetiFrame1280x720];
}
- (BOOL)canSetSessionPreset:(AVCaptureSessionPreset)preset { return [Presets() containsObject:preset]; }
- (AVCaptureSessionPreset)sessionPreset { return _preset; }
- (void)setSessionPreset:(AVCaptureSessionPreset)value {
    if (![self canSetSessionPreset:value]) REFUSE("%@ is not a supported preset.", value);
    _preset = [value copy];
}

- (NSArray<__kindof AVCaptureInput *> *)inputs { return [_inputs copy]; }
- (BOOL)canAddInput:(AVCaptureInput *)input { return input && !input.session; }
- (void)addInput:(AVCaptureInput *)input { [self addInputWithNoConnections:input]; }
- (void)addInputWithNoConnections:(AVCaptureInput *)input {
    if (!input) REFUSE("*** Can't add a nil AVCaptureInput");
    if (input.session) REFUSE("*** An AVCaptureInput instance may not be added to more than one session");
    input.session = self;
    [_inputs addObject:input];
}
- (void)removeInput:(AVCaptureInput *)input {
    if ([_inputs indexOfObjectIdenticalTo:input] == NSNotFound) return;
    [_inputs removeObjectIdenticalTo:input];
    input.session = nil;
}
- (NSArray<__kindof AVCaptureOutput *> *)outputs { return [_outputs copy]; }
- (BOOL)canAddOutput:(AVCaptureOutput *)output { return output && !output.session; }
- (void)addOutput:(AVCaptureOutput *)output { [self addOutputWithNoConnections:output]; }
- (void)addOutputWithNoConnections:(AVCaptureOutput *)output {
    if (!output) REFUSE("*** Can't add a nil AVCaptureOutput");
    if (output.session) REFUSE("*** An AVCaptureOutput instance may not be added to more than one session");
    output.session = self;
    [_outputs addObject:output];
}
- (void)removeOutput:(AVCaptureOutput *)output {
    if ([_outputs indexOfObjectIdenticalTo:output] == NSNotFound) return;
    [_outputs removeObjectIdenticalTo:output];
    output.session = nil;
}
- (NSArray<AVCaptureConnection *> *)connections { return @[]; }
- (BOOL)canAddConnection:(AVCaptureConnection *)connection { return NO; }
- (void)addConnection:(AVCaptureConnection *)connection { REFUSE("%@ can't be added", connection); }
- (void)removeConnection:(AVCaptureConnection *)connection {}

- (void)beginConfiguration { _changes++; }
- (void)commitConfiguration { if (_changes) _changes--; }
- (BOOL)isRunning { return _isRunning; }
- (void)become:(BOOL)isRunning note:(NSString *)name {
    if (isRunning == _isRunning) return;
    [self willChangeValueForKey:@"running"];
    _isRunning = isRunning;
    [self didChangeValueForKey:@"running"];
    dispatch_async(dispatch_get_main_queue(), ^{ [NSNotificationCenter.defaultCenter postNotificationName:name object:self]; });
}
- (void)startRunning { [self become:YES note:AVCaptureSessionDidStartRunningNotification]; }
- (void)stopRunning { [self become:NO note:AVCaptureSessionDidStopRunningNotification]; }
// The clock is that of a device.
- (CMClockRef)synchronizationClock { return NULL; }
- (CMClockRef)masterClock { return NULL; }

- (BOOL)supportsControls { return NO; }
- (NSInteger)maxControlsCount { return 0; }
- (void)setControlsDelegate:(id<AVCaptureSessionControlsDelegate>)controlsDelegate queue:(dispatch_queue_t)controlsDelegateCallbackQueue {
    if (controlsDelegate && !controlsDelegateCallbackQueue) REFUSE("a delegate needs a queue");
    _controller = controlsDelegate, _controlQueue = controlsDelegateCallbackQueue;
}
- (id<AVCaptureSessionControlsDelegate>)controlsDelegate { return _controller; }
- (dispatch_queue_t)controlsDelegateCallbackQueue { return _controlQueue; }
- (NSArray<__kindof AVCaptureControl *> *)controls { return @[]; }
- (BOOL)canAddControl:(AVCaptureControl *)control { return NO; }
- (void)addControl:(AVCaptureControl *)control { REFUSE("controls aren't supported"); }
- (void)removeControl:(AVCaptureControl *)control {}
- (BOOL)isManualDeferredStartSupported { return NO; }
- (BOOL)automaticallyRunsDeferredStart { return _defersItself; }
- (void)setAutomaticallyRunsDeferredStart:(BOOL)value { _defersItself = value; }
- (void)runDeferredStartWhenNeeded {}
- (id<AVCaptureSessionDeferredStartDelegate>)deferredStartDelegate { return _deferrer; }
- (dispatch_queue_t)deferredStartDelegateCallbackQueue { return _deferQueue; }
- (void)setDeferredStartDelegate:(id<AVCaptureSessionDeferredStartDelegate>)deferredStartDelegate deferredStartDelegateCallbackQueue:(dispatch_queue_t)deferredStartDelegateCallbackQueue {
    _deferrer = deferredStartDelegate, _deferQueue = deferredStartDelegateCallbackQueue;
}
@end

#pragma mark Inputs

@implementation AVCaptureInput {
    __weak AVCaptureSession *_owner;
}
@synthesize session = _owner;
- (instancetype)initEmpty { return [super init]; }
- (NSArray<AVCaptureInputPort *> *)ports { return @[]; }
@end

@implementation AVCaptureScreenInput
+ (instancetype)new { return [[self alloc] init]; }
- (instancetype)init {
    if ((self = [super initEmpty])) _minFrameDuration = kCMTimeInvalid, _scaleFactor = 1, _capturesCursor = YES, _removesDuplicateFrames = YES;
    return self;
}
// What is on a screen can't be recorded.
- (instancetype)initWithDisplayID:(CGDirectDisplayID)displayID { return nil; }
@end

#pragma mark Outputs

@implementation AVCaptureOutput {
    __weak AVCaptureSession *_owner;
    BOOL _isDeferred;
}
@synthesize session = _owner;
- (instancetype)initEmpty { return [super init]; }
- (NSArray<AVCaptureConnection *> *)connections { return @[]; }
- (AVCaptureConnection *)connectionWithMediaType:(AVMediaType)mediaType { return nil; }
- (AVMetadataObject *)transformedMetadataObjectForMetadataObject:(AVMetadataObject *)metadataObject connection:(AVCaptureConnection *)connection { return nil; }
- (CGRect)metadataOutputRectOfInterestForRect:(CGRect)rectInOutputCoordinates { return CGRectZero; }
- (CGRect)rectForMetadataOutputRectOfInterest:(CGRect)rectInMetadataOutputCoordinates { return CGRectZero; }
- (BOOL)isDeferredStartSupported { return NO; }
- (BOOL)isDeferredStartEnabled { return _isDeferred; }
- (void)setDeferredStartEnabled:(BOOL)value {
    if (value) REFUSE("a deferred start isn't supported");
    _isDeferred = value;
}
@end

@implementation AVCaptureVideoDataOutput {
    __weak id<AVCaptureVideoDataOutputSampleBufferDelegate> _delegate;
    dispatch_queue_t _queue;
    NSDictionary *_settings;
    BOOL _keepsLate, _keepsHDR;
}
+ (instancetype)new { return [[self alloc] init]; }
- (instancetype)init { return [super initEmpty]; }
- (void)setSampleBufferDelegate:(id<AVCaptureVideoDataOutputSampleBufferDelegate>)sampleBufferDelegate queue:(dispatch_queue_t)sampleBufferCallbackQueue {
    if (sampleBufferDelegate && !sampleBufferCallbackQueue) REFUSE("NULL sampleBufferCallbackQueue passed");
    _delegate = sampleBufferDelegate, _queue = sampleBufferCallbackQueue;
}
- (id<AVCaptureVideoDataOutputSampleBufferDelegate>)sampleBufferDelegate { return _delegate; }
- (dispatch_queue_t)sampleBufferCallbackQueue { return _queue; }
- (NSDictionary<NSString *, id> *)videoSettings { return _settings; }
- (void)setVideoSettings:(NSDictionary<NSString *, id> *)value { _settings = [value copy]; }
- (NSDictionary<NSString *, id> *)recommendedVideoSettingsForAssetWriterWithOutputFileType:(AVFileType)outputFileType { return nil; }
- (NSArray<AVVideoCodecType> *)availableVideoCodecTypesForAssetWriterWithOutputFileType:(AVFileType)outputFileType { return @[]; }
- (NSDictionary<NSString *, id> *)recommendedVideoSettingsForVideoCodecType:(AVVideoCodecType)videoCodecType assetWriterOutputFileType:(AVFileType)outputFileType { return nil; }
- (NSDictionary<NSString *, id> *)recommendedVideoSettingsForVideoCodecType:(AVVideoCodecType)videoCodecType assetWriterOutputFileType:(AVFileType)outputFileType
                                                              outputFileURL:(NSURL *)outputFileURL { return nil; }
- (NSArray<AVMetadataItem *> *)recommendedMovieMetadataForVideoCodecType:(AVVideoCodecType)videoCodecType assetWriterOutputFileType:(AVFileType)outputFileType { return nil; }
- (CMTimeScale)recommendedMediaTimeScaleForAssetWriter { return 600; }
- (NSArray<NSNumber *> *)availableVideoCVPixelFormatTypes {
    return @[@(kCVPixelFormatType_422YpCbCr8), @(kCVPixelFormatType_422YpCbCr8_yuvs), @(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange), @(kCVPixelFormatType_420YpCbCr8BiPlanarFullRange),
             @(kCVPixelFormatType_32ARGB), @(kCVPixelFormatType_32BGRA)];
}
- (NSArray<AVVideoCodecType> *)availableVideoCodecTypes { return @[AVVideoCodecTypeH264, AVVideoCodecTypeJPEG]; }
- (BOOL)alwaysDiscardsLateVideoFrames { return !_keepsLate; }
- (void)setAlwaysDiscardsLateVideoFrames:(BOOL)value { _keepsLate = !value; }
- (BOOL)preservesDynamicHDRMetadata { return _keepsHDR; }
- (void)setPreservesDynamicHDRMetadata:(BOOL)value { _keepsHDR = value; }
@end

@implementation AVCaptureAudioDataOutput {
    __weak id<AVCaptureAudioDataOutputSampleBufferDelegate> _delegate;
    dispatch_queue_t _queue;
    NSDictionary *_settings;
    AudioChannelLayoutTag _layout;
}
+ (instancetype)new { return [[self alloc] init]; }
- (instancetype)init {
    if ((self = [super initEmpty])) _settings = @{AVFormatIDKey: @(kAudioFormatLinearPCM)}, _layout = kAudioChannelLayoutTag_Unknown;
    return self;
}
- (void)setSampleBufferDelegate:(id<AVCaptureAudioDataOutputSampleBufferDelegate>)sampleBufferDelegate queue:(dispatch_queue_t)sampleBufferCallbackQueue {
    if (sampleBufferDelegate && !sampleBufferCallbackQueue) REFUSE("NULL sampleBufferCallbackQueue passed");
    _delegate = sampleBufferDelegate, _queue = sampleBufferCallbackQueue;
}
- (id<AVCaptureAudioDataOutputSampleBufferDelegate>)sampleBufferDelegate { return _delegate; }
- (dispatch_queue_t)sampleBufferCallbackQueue { return _queue; }
- (NSDictionary<NSString *, id> *)audioSettings { return _settings; }
- (void)setAudioSettings:(NSDictionary<NSString *, id> *)value { _settings = [value copy]; }
- (AudioChannelLayoutTag)spatialAudioChannelLayoutTag { return _layout; }
- (void)setSpatialAudioChannelLayoutTag:(AudioChannelLayoutTag)value { _layout = value; }
- (NSDictionary<NSString *, id> *)recommendedAudioSettingsForAssetWriterWithOutputFileType:(AVFileType)outputFileType { return nil; }
@end

@implementation AVCaptureFileOutput
- (instancetype)initEmpty {
    if ((self = [super initEmpty])) _maxRecordedDuration = kCMTimeInvalid;
    return self;
}
- (NSURL *)outputFileURL { return nil; }
- (void)startRecordingToOutputFileURL:(NSURL *)outputFileURL recordingDelegate:(id<AVCaptureFileOutputRecordingDelegate>)delegate { REFUSE("No active/enabled connections"); }
- (void)stopRecording {}
- (BOOL)isRecording { return NO; }
- (BOOL)isRecordingPaused { return NO; }
- (void)pauseRecording {}
- (void)resumeRecording {}
- (CMTime)recordedDuration { return kCMTimeInvalid; }
- (int64_t)recordedFileSize { return 0; }
@end

@implementation AVCaptureMovieFileOutput {
    AVCapturePrimaryConstituentDeviceSwitchingBehavior _switching;
    AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions _conditions;
}
+ (instancetype)new { return [[self alloc] init]; }
- (instancetype)init {
    if ((self = [super initEmpty])) _movieFragmentInterval = CMTimeMake(10, 1);
    return self;
}
- (NSDictionary<NSString *, id> *)outputSettingsForConnection:(AVCaptureConnection *)connection { return @{}; }
- (void)setOutputSettings:(NSDictionary<NSString *, id> *)outputSettings forConnection:(AVCaptureConnection *)connection { REFUSE("the connection isn't one of the receiver"); }
- (void)setPrimaryConstituentDeviceSwitchingBehaviorForRecording:(AVCapturePrimaryConstituentDeviceSwitchingBehavior)switchingBehavior
                            restrictedSwitchingBehaviorConditions:(AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)restrictedSwitchingBehaviorConditions {
    _switching = switchingBehavior, _conditions = restrictedSwitchingBehaviorConditions;
}
- (AVCapturePrimaryConstituentDeviceSwitchingBehavior)primaryConstituentDeviceSwitchingBehaviorForRecording { return _switching; }
- (AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)primaryConstituentDeviceRestrictedSwitchingBehaviorConditionsForRecording { return _conditions; }
- (BOOL)isSpatialVideoCaptureSupported { return NO; }
- (BOOL)isCinematicVideoMetadataCaptureSupported { return NO; }
- (BOOL)isProVideoStorageSupported { return NO; }
@end

@implementation AVCaptureAudioFileOutput
+ (instancetype)new { return [[self alloc] init]; }
- (instancetype)init {
    if ((self = [super initEmpty])) _metadata = @[];
    return self;
}
+ (NSArray<AVFileType> *)availableOutputFileTypes {
    return @[AVFileTypeAIFF, AVFileTypeAppleM4A, AVFileType3GPP2, AVFileTypeCoreAudioFormat, AVFileTypeMPEG4, AVFileTypeAIFC, AVFileType3GPP, AVFileTypeWAVE];
}
- (void)startRecordingToOutputFileURL:(NSURL *)outputFileURL outputFileType:(AVFileType)fileType recordingDelegate:(id<AVCaptureFileOutputRecordingDelegate>)delegate {
    REFUSE("No active/enabled connections");
}
@end

@implementation AVCaptureAudioPreviewOutput {
    NSString *_device;
    float _level;
}
+ (instancetype)new { return [[self alloc] init]; }
- (instancetype)init { return [super initEmpty]; }
- (NSString *)outputDeviceUniqueID { return _device; }
- (void)setOutputDeviceUniqueID:(NSString *)value { _device = [value copy]; }
- (float)volume { return _level; }
- (void)setVolume:(float)value { _level = value; }
@end

@implementation AVCaptureStillImageOutput {
    NSDictionary *_settings;
    BOOL _isFine;
}
+ (instancetype)new { return [[self alloc] init]; }
- (instancetype)init {
    if ((self = [super initEmpty])) _settings = @{AVVideoCodecKey: AVVideoCodecTypeJPEG};
    return self;
}
- (NSDictionary<NSString *, id> *)outputSettings { return _settings; }
- (void)setOutputSettings:(NSDictionary<NSString *, id> *)value { _settings = [value copy]; }
- (NSArray<NSNumber *> *)availableImageDataCVPixelFormatTypes {
    return @[@(kCVPixelFormatType_422YpCbCr8), @(kCVPixelFormatType_422YpCbCr8_yuvs), @(kCVPixelFormatType_32ARGB), @(kCVPixelFormatType_32BGRA)];
}
- (NSArray<AVVideoCodecType> *)availableImageDataCodecTypes { return @[AVVideoCodecTypeJPEG]; }
- (BOOL)isHighResolutionStillImageOutputEnabled { return _isFine; }
- (void)setHighResolutionStillImageOutputEnabled:(BOOL)value { _isFine = value; }
- (BOOL)isCapturingStillImage { return NO; }
- (void)captureStillImageAsynchronouslyFromConnection:(AVCaptureConnection *)connection completionHandler:(void (^)(CMSampleBufferRef, NSError *))handler {
    REFUSE("Inactive/invalid connection passed");
}
+ (NSData *)jpegStillImageNSDataRepresentation:(CMSampleBufferRef)jpegSampleBuffer {
    // The bytes are a file already.
    CMFormatDescriptionRef format = jpegSampleBuffer ? CMSampleBufferGetFormatDescription(jpegSampleBuffer) : NULL;
    CMBlockBufferRef block = jpegSampleBuffer ? CMSampleBufferGetDataBuffer(jpegSampleBuffer) : NULL;
    if (!format || !block || CMFormatDescriptionGetMediaSubType(format) != kCMVideoCodecType_JPEG) REFUSE("Not a jpeg sample buffer.");
    NSMutableData *data = [NSMutableData dataWithLength:CMBlockBufferGetDataLength(block)];
    return CMBlockBufferCopyDataBytes(block, 0, data.length, data.mutableBytes) == noErr ? data : nil;
}
@end

@implementation AVCaptureMetadataOutput {
    __weak id<AVCaptureMetadataOutputObjectsDelegate> _delegate;
    dispatch_queue_t _queue;
    CGRect _rectangle;
}
+ (instancetype)new { return [[self alloc] init]; }
- (instancetype)init {
    if ((self = [super initEmpty])) _rectangle = CGRectMake(0, 0, 1, 1);
    return self;
}
- (void)setMetadataObjectsDelegate:(id<AVCaptureMetadataOutputObjectsDelegate>)objectsDelegate queue:(dispatch_queue_t)objectsCallbackQueue {
    if (objectsDelegate && !objectsCallbackQueue) REFUSE("NULL objectsCallbackQueue passed");
    _delegate = objectsDelegate, _queue = objectsCallbackQueue;
}
- (id<AVCaptureMetadataOutputObjectsDelegate>)metadataObjectsDelegate { return _delegate; }
- (dispatch_queue_t)metadataObjectsCallbackQueue { return _queue; }
- (NSArray<AVMetadataObjectType> *)availableMetadataObjectTypes { return @[]; }
- (NSArray<AVMetadataObjectType> *)metadataObjectTypes { return @[]; }
- (void)setMetadataObjectTypes:(NSArray<AVMetadataObjectType> *)value { if (value.count) REFUSE("Unsupported type found - use -availableMetadataObjectTypes"); }
- (CGRect)rectOfInterest { return _rectangle; }
- (void)setRectOfInterest:(CGRect)value { _rectangle = value; }
- (NSArray<AVMetadataObjectType> *)requiredMetadataObjectTypesForCinematicVideoCapture { return @[]; }
@end

#pragma mark Connections

static NSString *const NoVideo = @"the connection doesn't support this";

@implementation AVCaptureConnection {
    NSArray<AVCaptureInputPort *> *_ports;
    __weak AVCaptureOutput *_target;
    __weak AVCaptureVideoPreviewLayer *_preview;
    BOOL _isOff;
}
+ (instancetype)connectionWithInputPorts:(NSArray<AVCaptureInputPort *> *)ports output:(AVCaptureOutput *)output { return [[self alloc] initWithInputPorts:ports output:output]; }
+ (instancetype)connectionWithInputPort:(AVCaptureInputPort *)port videoPreviewLayer:(AVCaptureVideoPreviewLayer *)layer { return [[self alloc] initWithInputPort:port videoPreviewLayer:layer]; }
- (instancetype)initWithInputPorts:(NSArray<AVCaptureInputPort *> *)ports output:(AVCaptureOutput *)output {
    if ((self = [super init])) _ports = [ports copy], _target = output;
    return self;
}
- (instancetype)initWithInputPort:(AVCaptureInputPort *)port videoPreviewLayer:(AVCaptureVideoPreviewLayer *)layer {
    if ((self = [super init])) _ports = port ? @[port] : @[], _preview = layer;
    return self;
}
- (NSArray<AVCaptureInputPort *> *)inputPorts { return _ports; }
- (AVCaptureOutput *)output { return _target; }
- (AVCaptureVideoPreviewLayer *)videoPreviewLayer { return _preview; }
- (BOOL)isEnabled { return !_isOff; }
- (void)setEnabled:(BOOL)value { _isOff = !value; }
- (BOOL)isActive { return !_isOff; }
- (NSArray<AVCaptureAudioChannel *> *)audioChannels { return @[]; }

// Without a camera on the other end, a picture can't be turned, mirrored or slowed down.
- (BOOL)isVideoMirroringSupported { return NO; }
- (BOOL)isVideoMirrored { return NO; }
- (void)setVideoMirrored:(BOOL)value { REFUSE("%@", NoVideo); }
- (BOOL)automaticallyAdjustsVideoMirroring { return NO; }
- (void)setAutomaticallyAdjustsVideoMirroring:(BOOL)value { if (value) REFUSE("%@", NoVideo); }
- (BOOL)isVideoRotationAngleSupported:(CGFloat)videoRotationAngle { return NO; }
- (CGFloat)videoRotationAngle { return 0; }
- (void)setVideoRotationAngle:(CGFloat)value { REFUSE("%@", NoVideo); }
- (BOOL)isVideoOrientationSupported { return NO; }
- (AVCaptureVideoOrientation)videoOrientation { return AVCaptureVideoOrientationPortrait; }
- (void)setVideoOrientation:(AVCaptureVideoOrientation)value { REFUSE("%@", NoVideo); }
- (BOOL)isVideoFieldModeSupported { return NO; }
- (AVVideoFieldMode)videoFieldMode { return AVVideoFieldModeBoth; }
- (void)setVideoFieldMode:(AVVideoFieldMode)value { REFUSE("%@", NoVideo); }
- (BOOL)isVideoMinFrameDurationSupported { return NO; }
- (CMTime)videoMinFrameDuration { return kCMTimeInvalid; }
- (void)setVideoMinFrameDuration:(CMTime)value { REFUSE("%@", NoVideo); }
- (BOOL)isVideoMaxFrameDurationSupported { return NO; }
- (CMTime)videoMaxFrameDuration { return kCMTimeInvalid; }
- (void)setVideoMaxFrameDuration:(CMTime)value { REFUSE("%@", NoVideo); }
- (BOOL)isLowLightVideoNoiseReductionSupported { return NO; }
- (BOOL)automaticallyEnablesLowLightVideoNoiseReduction { return NO; }
- (void)setAutomaticallyEnablesLowLightVideoNoiseReduction:(BOOL)value { if (value) REFUSE("%@", NoVideo); }
- (BOOL)isLowLightVideoNoiseReductionEnabled { return NO; }
- (void)setLowLightVideoNoiseReductionEnabled:(BOOL)value { if (value) REFUSE("%@", NoVideo); }
@end

#pragma mark Photos

@implementation AVCapturePhotoOutput
+ (instancetype)new { return [[self alloc] init]; }
- (instancetype)init {
    if ((self = [super initEmpty])) _maxPhotoQualityPrioritization = AVCapturePhotoQualityPrioritizationBalanced;
    return self;
}
- (void)capturePhotoWithSettings:(AVCapturePhotoSettings *)settings delegate:(id<AVCapturePhotoCaptureDelegate>)delegate {
    THROW(NSGenericException, "No active and enabled video connection");
}
- (NSArray<NSNumber *> *)availablePhotoPixelFormatTypes { return @[]; }
- (NSArray<AVVideoCodecType> *)availablePhotoCodecTypes { return @[]; }
- (NSArray<AVFileType> *)availablePhotoFileTypes { return @[]; }
- (NSArray<NSNumber *> *)supportedPhotoPixelFormatTypesForFileType:(AVFileType)fileType { return @[]; }
- (NSArray<AVVideoCodecType> *)supportedPhotoCodecTypesForFileType:(AVFileType)fileType { return @[]; }
- (NSArray<NSNumber *> *)supportedFlashModes { return @[]; }
- (BOOL)isZeroShutterLagSupported { return NO; }
- (BOOL)isResponsiveCaptureSupported { return NO; }
- (AVCapturePhotoOutputCaptureReadiness)captureReadiness { return AVCapturePhotoOutputCaptureReadinessSessionNotRunning; }
- (BOOL)isConstantColorSupported { return NO; }
- (BOOL)isShutterSoundSuppressionSupported { return NO; }
@end

@implementation AVCapturePhotoSettings {
    int64_t _number;
    NSDictionary *_format;
}
+ (instancetype)photoSettings { return [self photoSettingsWithFormat:nil]; }
+ (instancetype)photoSettingsWithFormat:(NSDictionary<NSString *, id> *)format {
    if (format && !format.count) {
        [NSException raise:NSInvalidArgumentException format:@"*** +[%@ %@] source passthru (empty dictionary) is not supported", self, NSStringFromSelector(_cmd)];
    }
    AVCapturePhotoSettings *settings = [self new];
    if (format) settings->_format = [format copy];
    return settings;
}
+ (instancetype)photoSettingsFromPhotoSettings:(AVCapturePhotoSettings *)photoSettings {
    AVCapturePhotoSettings *settings = [photoSettings copy];
    settings->_number = [self new]->_number;
    return settings;
}
- (instancetype)init {
    static int64_t last;
    if (!(self = [super init])) return nil;
    // Every one has a number of its own, but for copies.
    @synchronized (AVCapturePhotoSettings.class) { _number = ++last; }
    _format = @{AVVideoCodecKey: AVVideoCodecTypeJPEG}, _photoQualityPrioritization = AVCapturePhotoQualityPrioritizationBalanced;
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    AVCapturePhotoSettings *copy = [self.class photoSettingsWithFormat:_format];
    copy->_number = _number;
    copy.flashMode = _flashMode, copy.photoQualityPrioritization = _photoQualityPrioritization, copy.highResolutionPhotoEnabled = _highResolutionPhotoEnabled;
    copy.maxPhotoDimensions = _maxPhotoDimensions, copy.constantColorEnabled = _constantColorEnabled;
    copy.constantColorFallbackPhotoDeliveryEnabled = _constantColorFallbackPhotoDeliveryEnabled, copy.shutterSoundSuppressionEnabled = _shutterSoundSuppressionEnabled;
    return copy;
}
- (int64_t)uniqueID { return _number; }
- (NSDictionary<NSString *, id> *)format { return _format; }
- (AVFileType)processedFileType {
    NSString *codec = _format[AVVideoCodecKey];
    return [codec isEqual:AVVideoCodecTypeJPEG] ? AVFileTypeJPEG : [codec isEqual:AVVideoCodecTypeHEVC] ? AVFileTypeHEIC : nil;
}
@end

#pragma mark Previews

@implementation AVCaptureVideoPreviewLayer {
    AVCaptureSession *_owner;
    NSString *_gravity;
}
+ (instancetype)layerWithSession:(AVCaptureSession *)session { return [[self alloc] initWithSession:session]; }
+ (instancetype)layerWithSessionWithNoConnection:(AVCaptureSession *)session { return [[self alloc] initWithSessionWithNoConnection:session]; }
- (instancetype)init {
    if ((self = [super init])) _gravity = AVLayerVideoGravityResizeAspect;
    return self;
}
- (instancetype)initWithSession:(AVCaptureSession *)session {
    if ((self = [self init])) _owner = session;
    return self;
}
- (instancetype)initWithSessionWithNoConnection:(AVCaptureSession *)session { return [self initWithSession:session]; }
- (instancetype)initWithLayer:(id)layer {
    if ((self = [super initWithLayer:layer]) && [layer isKindOfClass:AVCaptureVideoPreviewLayer.class]) {
        AVCaptureVideoPreviewLayer *other = layer;
        _owner = other->_owner, _gravity = other->_gravity;
    }
    return self;
}
- (AVCaptureSession *)session { return _owner; }
- (void)setSession:(AVCaptureSession *)value { _owner = value; }
- (void)setSessionWithNoConnection:(AVCaptureSession *)session { _owner = session; }
- (AVCaptureConnection *)connection { return nil; }
- (AVLayerVideoGravity)videoGravity { return _gravity; }
- (void)setVideoGravity:(AVLayerVideoGravity)value { _gravity = [value copy]; }
// Places in a picture are only known when there is one.
- (CGPoint)captureDevicePointOfInterestForPoint:(CGPoint)pointInLayer { return CGPointZero; }
- (CGPoint)pointForCaptureDevicePointOfInterest:(CGPoint)captureDevicePointOfInterest { return CGPointZero; }
- (CGRect)metadataOutputRectOfInterestForRect:(CGRect)rectInLayerCoordinates { return CGRectZero; }
- (CGRect)rectForMetadataOutputRectOfInterest:(CGRect)rectInMetadataOutputCoordinates { return CGRectZero; }
- (AVMetadataObject *)transformedMetadataObjectForMetadataObject:(AVMetadataObject *)metadataObject { return nil; }
- (BOOL)isDeferredStartSupported { return NO; }
- (BOOL)isDeferredStartEnabled { return NO; }
- (void)setDeferredStartEnabled:(BOOL)value { if (value) REFUSE("a deferred start isn't supported"); }
@end
