#import "Internal.h"

@implementation AVAudioFile {
    NSURL *_url;
    AVAudioFramePosition _position;
    BOOL _isWriter, _isClosed;
}
- (instancetype)init { return [super init]; }
- (instancetype)initForReading:(NSURL *)url error:(NSError **)error { return [self initForReading:url commonFormat:AVAudioPCMFormatFloat32 interleaved:NO error:error]; }
- (instancetype)initForReading:(NSURL *)url commonFormat:(AVAudioCommonFormat)format interleaved:(BOOL)interleaved error:(NSError **)error {
    if (!(self = [super init])) return nil;
    OSStatus status = noErr;
    _core = [AVFXFile reading:url common:format interleaved:interleaved status:&status];
    _url = url;
    if (_core) return self;
    AVFXFail(error, status, @"open for reading");
    return nil;
}
- (instancetype)initForWriting:(NSURL *)url settings:(NSDictionary<NSString *, id> *)settings error:(NSError **)error {
    return [self initForWriting:url settings:settings commonFormat:AVAudioPCMFormatFloat32 interleaved:NO error:error];
}
- (instancetype)initForWriting:(NSURL *)url settings:(NSDictionary<NSString *, id> *)settings commonFormat:(AVAudioCommonFormat)format interleaved:(BOOL)interleaved error:(NSError **)error {
    if (!(self = [super init])) return nil;
    OSStatus status = kAudioFormatUnsupportedDataFormatError;
    AVAudioFormat *wanted = [[AVAudioFormat alloc] initWithSettings:settings];
    if (wanted) _core = [AVFXFile writing:url format:wanted bitRate:[settings[AVEncoderBitRateKey] integerValue] common:format interleaved:interleaved status:&status];
    _url = url;
    _isWriter = YES;
    if (_core) return self;
    AVFXFail(error, status, @"open for writing");
    return nil;
}
- (void)close {
    [_core close];
    _isClosed = YES;
}
- (BOOL)isOpen { return _core && !_isClosed; }
- (NSURL *)url { return _url; }
- (AVAudioFormat *)fileFormat { return _core.fileFormat; }
- (AVAudioFormat *)processingFormat { return _core.processingFormat; }
- (AVAudioFramePosition)length { return _core.length; }
- (AVAudioFramePosition)framePosition { return _isWriter ? _core.length : _position; }
- (void)setFramePosition:(AVAudioFramePosition)position {
    if (position < 0) AVFXThrow([NSString stringWithFormat:@"error %d", kExtAudioFileError_InvalidSeek]);
    _position = position;
}

- (BOOL)readIntoBuffer:(AVAudioPCMBuffer *)buffer error:(NSError **)error { return [self readIntoBuffer:buffer frameCount:buffer.frameCapacity error:error]; }
- (BOOL)readIntoBuffer:(AVAudioPCMBuffer *)buffer frameCount:(AVAudioFrameCount)frames error:(NSError **)error {
    OSStatus status = _isClosed ? kExtAudioFileError_InvalidOperationOrder : [_core readInto:buffer from:_position frames:frames];
    if (status == noErr) {
        _position += buffer.frameLength;
        return YES;
    }
    if (status != eofErr) return AVFXFail(error, status, @"read");
    if (error) *error = [NSError errorWithDomain:NSOSStatusErrorDomain code:eofErr userInfo:nil];
    return NO;
}
- (BOOL)writeFromBuffer:(const AVAudioPCMBuffer *)buffer error:(NSError **)error {
    OSStatus status = _isClosed ? kExtAudioFileError_InvalidOperationOrder : [_core writeFrom:(AVAudioPCMBuffer *)buffer];
    return status == noErr || AVFXFail(error, status, @"write");
}
@end

@implementation AVAudioConverter {
    AVFXConverter *_core;
    AVAudioFormat *_input, *_output;
    NSData *_cookie;
    AVAudioConverterPrimeInfo _prime;
}
@synthesize dither = _dither, sampleRateConverterQuality = _quality, sampleRateConverterAlgorithm = _algorithm, primeMethod = _primeMethod;
@synthesize audioSyncPacketFrequency = _syncFrequency, contentSource = _contentSource, dynamicRangeControlConfiguration = _dynamicRange;

- (instancetype)initFromFormat:(AVAudioFormat *)from toFormat:(AVAudioFormat *)to {
    if (!from || !to || !(self = [super init])) return nil;
    _input = from;
    _output = to;
    _cookie = from.magicCookie;
    _core = [[AVFXConverter alloc] initFrom:from to:to cookie:_cookie bitRate:0];
    if (!_core) return nil;
    _prime.leadingFrames = (AVAudioFrameCount)_core.primingFrames;
    _contentSource = AVAudioContentSource_Unspecified;
    if (from.sampleRate != to.sampleRate) {
        _algorithm = AVSampleRateConverterAlgorithm_Normal;
        _quality = AVAudioQualityMedium;
    }
    return self;
}
/// Starts again with other settings, keeping what a program chose for the channels.
- (void)remakeWithBitRate:(NSInteger)bitRate {
    AVFXConverter *made = [[AVFXConverter alloc] initFrom:_input to:_output cookie:_cookie bitRate:bitRate];
    if (!made) return;
    made.channelMap = _core.channelMap;
    made.downmix = _core.downmix;
    _core = made;
}
- (void)reset { [_core reset]; }
- (AVAudioFormat *)inputFormat { return _input; }
- (AVAudioFormat *)outputFormat { return _output; }
- (NSArray<NSNumber *> *)channelMap { return _core.channelMap; }
- (void)setChannelMap:(NSArray<NSNumber *> *)map { if (map.count == _output.channelCount) _core.channelMap = map; }
- (NSData *)magicCookie { return _core.cookie ?: _cookie; }
- (void)setMagicCookie:(NSData *)cookie {
    _cookie = cookie;
    [self remakeWithBitRate:_core.bitRate];
}
- (BOOL)downmix { return _core.downmix; }
- (void)setDownmix:(BOOL)downmix { _core.downmix = downmix; }
- (AVAudioConverterPrimeInfo)primeInfo { return _prime; }
- (void)setPrimeInfo:(AVAudioConverterPrimeInfo)prime { _prime = prime; }

- (BOOL)convertToBuffer:(AVAudioPCMBuffer *)output fromBuffer:(const AVAudioPCMBuffer *)input error:(NSError **)error {
    REQUIRE(output.frameCapacity >= input.frameLength, @"outputBuffer.frameCapacity >= inputBuffer.frameLength");
    BOOL fits = _input.sampleRate == _output.sampleRate && [input.format isEqual:_input] && [output.format isEqual:_output];
    return (fits && [_core convert:(AVAudioPCMBuffer *)input into:output]) || AVFXFail(error, kAudioFormatUnsupportedDataFormatError, @"convert");
}
- (AVAudioConverterOutputStatus)convertToBuffer:(AVAudioBuffer *)output error:(NSError **)error withInputFromBlock:(AVAudioConverterInputBlock)block {
    AVAudioConverterOutputStatus status = [_core convertInto:output input:block];
    if (status == AVAudioConverterOutputStatus_Error) AVFXFail(error, kAudio_ParamError, @"convert");
    return status;
}

#pragma mark Encoding

static NSArray<NSNumber *> *const NoNumbers = nil;
- (BOOL)isAAC { return _output.streamDescription->mFormatID == kAudioFormatMPEG4AAC; }
- (NSInteger)bitRate { return _core.bitRate; }
- (void)setBitRate:(NSInteger)bitRate { if (self.isAAC && bitRate > 0) [self remakeWithBitRate:bitRate]; }
- (NSString *)bitRateStrategy { return self.isAAC ? AVAudioBitRateStrategy_LongTermAverage : nil; }
/// The encoder has one way to spend its bits.
- (void)setBitRateStrategy:(NSString *)strategy {}
- (NSInteger)maximumOutputPacketSize { return _core.maximumPacketSize; }
/// The bit rates of AAC with so many channels: what a packet of each can hold.
- (NSArray<NSNumber *> *)availableEncodeBitRates {
    if (!self.isAAC) return NoNumbers;
    NSMutableArray *rates = [NSMutableArray array];
    for (NSNumber *rate in @[@8, @12, @16, @20, @24, @28, @32, @40, @48, @56, @64, @72, @80, @96, @112, @128, @144, @160, @192, @224, @256, @288, @320, @384, @448, @512, @576, @640, @768, @960, @1280]) {
        [rates addObject:@(rate.integerValue * 1000)];
    }
    return rates;
}
- (NSArray<NSNumber *> *)applicableEncodeBitRates {
    NSInteger channels = _output.channelCount;
    double rate = _output.sampleRate;
    return [self.availableEncodeBitRates filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(NSNumber *bits, NSDictionary *bindings) {
        return bits.doubleValue <= 6 * rate * channels && bits.doubleValue >= 8000 * channels;
    }]];
}
- (NSArray<NSNumber *> *)availableEncodeSampleRates { return self.isAAC ? @[@8000, @11025, @12000, @16000, @22050, @24000, @32000, @44100, @48000] : NoNumbers; }
- (NSArray<NSNumber *> *)applicableEncodeSampleRates { return self.availableEncodeSampleRates; }
- (NSArray<NSNumber *> *)availableEncodeChannelLayoutTags {
    if (!self.isAAC) return NoNumbers;
    return @[@(kAudioChannelLayoutTag_Mono), @(kAudioChannelLayoutTag_Stereo), @(kAudioChannelLayoutTag_AAC_3_0), @(kAudioChannelLayoutTag_AAC_4_0),
             @(kAudioChannelLayoutTag_AAC_5_0), @(kAudioChannelLayoutTag_AAC_5_1)];
}
@end
