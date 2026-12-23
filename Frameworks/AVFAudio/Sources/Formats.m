#import "Internal.h"
#import <mach/mach_time.h>

static NSString *const Domain = @"com.apple.coreaudio.avfaudio";

void AVFXThrow(NSString *reason) { @throw [NSException exceptionWithName:Domain reason:reason userInfo:nil]; }

BOOL AVFXFail(NSError **error, OSStatus status, NSString *call) {
    if (error) *error = [NSError errorWithDomain:Domain code:status userInfo:call ? @{@"failed call": call} : @{}];
    return NO;
}
BOOL AVFXTry(NSError **error, void (NS_NOESCAPE ^body)(void)) {
    @try {
        body();
        return YES;
    } @catch (NSException *exception) {
        if (![exception.name isEqualToString:Domain] && ![exception.name isEqualToString:NSRangeException]) @throw;
        return AVFXFail(error, kAudio_ParamError, exception.reason);
    }
}

#pragma mark Channel layouts

@implementation AVAudioChannelLayout {
    NSData *_bytes;
}
static size_t LayoutSize(UInt32 descriptions) { return offsetof(AudioChannelLayout, mChannelDescriptions) + descriptions * sizeof(AudioChannelDescription); }

- (instancetype)initWithLayout:(const AudioChannelLayout *)layout {
    if (!(self = [super init])) return nil;
    // There is room for one description even if there is none, as a program may copy the whole struct.
    NSMutableData *bytes = [NSMutableData dataWithLength:MAX(LayoutSize(layout->mNumberChannelDescriptions), sizeof(AudioChannelLayout))];
    memcpy(bytes.mutableBytes, layout, LayoutSize(layout->mNumberChannelDescriptions));
    _bytes = bytes;
    _layout = bytes.mutableBytes;
    _layoutTag = layout->mChannelLayoutTag;
    return self;
}
- (instancetype)initWithLayoutTag:(AudioChannelLayoutTag)tag {
    if (!AVFXLayoutChannels(tag, 0, 0)) return nil;
    AudioChannelLayout layout = {.mChannelLayoutTag = tag};
    return [self initWithLayout:&layout];
}
+ (instancetype)layoutWithLayoutTag:(AudioChannelLayoutTag)tag { return [[self alloc] initWithLayoutTag:tag]; }
+ (instancetype)layoutWithLayout:(const AudioChannelLayout *)layout { return [[self alloc] initWithLayout:layout]; }

- (AudioChannelLayoutTag)layoutTag { return _layoutTag; }
- (const AudioChannelLayout *)layout { return _layout; }
- (AVAudioChannelCount)channelCount { return AVFXLayoutChannels(_layoutTag, _layout->mChannelBitmap, _layout->mNumberChannelDescriptions); }

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[AVAudioChannelLayout class]]) return NO;
    const AudioChannelLayout *other = ((AVAudioChannelLayout *)object).layout;
    UInt32 tag = AVFXCanonicalLayout(_layoutTag, _layout->mChannelBitmap);
    if (tag != AVFXCanonicalLayout(other->mChannelLayoutTag, other->mChannelBitmap)) return NO;
    if (tag == kAudioChannelLayoutTag_UseChannelBitmap) return _layout->mChannelBitmap == other->mChannelBitmap;
    if (tag != kAudioChannelLayoutTag_UseChannelDescriptions) return YES;
    UInt32 count = _layout->mNumberChannelDescriptions;
    return count == other->mNumberChannelDescriptions && memcmp(_layout->mChannelDescriptions, other->mChannelDescriptions, count * sizeof(AudioChannelDescription)) == 0;
}
- (NSUInteger)hash { return AVFXCanonicalLayout(_layoutTag, _layout->mChannelBitmap); }

- (void)encodeWithCoder:(NSCoder *)coder {
    UInt32 size = (UInt32)LayoutSize(_layout->mNumberChannelDescriptions);
    [coder encodeBytes:&size length:sizeof size];
    [coder encodeBytes:_layout length:size];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSUInteger length = 0;
    const void *size = [coder decodeBytesWithReturnedLength:&length];
    if (!size || length != sizeof(UInt32)) return nil;
    const AudioChannelLayout *layout = [coder decodeBytesWithReturnedLength:&length];
    if (!layout || length < LayoutSize(0) || layout->mNumberChannelDescriptions > 0xffff || length < LayoutSize(layout->mNumberChannelDescriptions)) return nil;
    return [self initWithLayout:layout];
}
+ (BOOL)supportsSecureCoding { return YES; }
- (NSString *)description { return [NSString stringWithFormat:@"<AVAudioChannelLayout: %p>", self]; }
@end

#pragma mark Formats

@implementation AVAudioFormat {
    NSData *_cookie;
    CMAudioFormatDescriptionRef _formatDescription;
}
- (void)dealloc { if (_formatDescription) CFRelease(_formatDescription); }

/// Every other way to make a format ends here. Without a layout there can be no more than two channels.
- (instancetype)initWithDescription:(const AudioStreamBasicDescription *)asbd layout:(AVAudioChannelLayout *)layout common:(AVAudioCommonFormat)common {
    if (asbd->mChannelsPerFrame > 2 && (!layout || layout.channelCount != asbd->mChannelsPerFrame)) return nil;
    if (!(self = [super init])) return nil;
    _asbd = *asbd;
    _layout = layout;
    _commonFormat = common;
    return self;
}
- (instancetype)initWithStreamDescription:(const AudioStreamBasicDescription *)asbd { return [self initWithStreamDescription:asbd channelLayout:nil]; }
- (instancetype)initWithStreamDescription:(const AudioStreamBasicDescription *)asbd channelLayout:(AVAudioChannelLayout *)layout {
    return [self initWithDescription:asbd layout:layout common:asbd->mChannelsPerFrame ? AVFXCommonFormatOf(asbd) : AVAudioOtherFormat];
}
- (instancetype)initStandardFormatWithSampleRate:(double)rate channels:(AVAudioChannelCount)channels {
    return [self initWithCommonFormat:AVAudioPCMFormatFloat32 sampleRate:rate channels:channels interleaved:NO];
}
- (instancetype)initStandardFormatWithSampleRate:(double)rate channelLayout:(AVAudioChannelLayout *)layout {
    return [self initWithCommonFormat:AVAudioPCMFormatFloat32 sampleRate:rate interleaved:NO channelLayout:layout];
}
- (instancetype)initWithCommonFormat:(AVAudioCommonFormat)format sampleRate:(double)rate channels:(AVAudioChannelCount)channels interleaved:(BOOL)interleaved {
    AudioStreamBasicDescription asbd;
    AVFXCommonFormat(format, rate, channels, interleaved, &asbd);
    return [self initWithDescription:&asbd layout:nil common:format];
}
- (instancetype)initWithCommonFormat:(AVAudioCommonFormat)format sampleRate:(double)rate interleaved:(BOOL)interleaved channelLayout:(AVAudioChannelLayout *)layout {
    AudioStreamBasicDescription asbd;
    AVFXCommonFormat(format, rate, layout.channelCount, interleaved, &asbd);
    return [self initWithDescription:&asbd layout:layout common:format];
}
- (instancetype)initWithSettings:(NSDictionary<NSString *, id> *)settings {
    AudioStreamBasicDescription asbd;
    AVFXSettingsFormat(settings, &asbd);
    NSData *bytes = settings[AVChannelLayoutKey];
    AVAudioChannelLayout *layout = nil;
    if ([bytes isKindOfClass:[NSData class]] && bytes.length >= LayoutSize(0)) {
        const AudioChannelLayout *given = bytes.bytes;
        if (bytes.length >= LayoutSize(given->mNumberChannelDescriptions)) layout = [[AVAudioChannelLayout alloc] initWithLayout:given];
    }
    return [self initWithStreamDescription:&asbd channelLayout:layout];
}
- (instancetype)initWithFormatDescription:(CMAudioFormatDescriptionRef)description {
    const AudioStreamBasicDescription *asbd = CMAudioFormatDescriptionGetStreamBasicDescription(description);
    if (!asbd) return nil;
    size_t size = 0;
    const AudioChannelLayout *layout = CMAudioFormatDescriptionGetChannelLayout(description, &size);
    self = [self initWithStreamDescription:asbd channelLayout:layout && size >= LayoutSize(0) ? [[AVAudioChannelLayout alloc] initWithLayout:layout] : nil];
    const void *cookie = CMAudioFormatDescriptionGetMagicCookie(description, &size);
    if (cookie && size) self.magicCookie = [NSData dataWithBytes:cookie length:size];
    return self;
}
- (instancetype)initWithCMAudioFormatDescription:(CMAudioFormatDescriptionRef)description { return [self initWithFormatDescription:description]; }

- (const AudioStreamBasicDescription *)streamDescription { return &_asbd; }
- (AVAudioChannelLayout *)channelLayout { return _layout; }
- (AVAudioCommonFormat)commonFormat { return _commonFormat; }
- (AVAudioChannelCount)channelCount { return _asbd.mChannelsPerFrame; }
- (double)sampleRate { return _asbd.mSampleRate; }
- (BOOL)isInterleaved { return _asbd.mFormatID != kAudioFormatLinearPCM || !(_asbd.mFormatFlags & kAudioFormatFlagIsNonInterleaved); }
- (BOOL)isStandard { return _commonFormat == AVAudioPCMFormatFloat32 && !self.interleaved; }
- (NSData *)magicCookie { return _cookie; }
- (void)setMagicCookie:(NSData *)cookie {
    _cookie = cookie;
    if (_formatDescription) CFRelease(_formatDescription);
    _formatDescription = NULL;
}
- (CMAudioFormatDescriptionRef)formatDescription {
    @synchronized (self) {
        if (!_formatDescription) {
            const AudioChannelLayout *layout = _layout.layout;
            CMAudioFormatDescriptionCreate(NULL, &_asbd, layout ? LayoutSize(layout->mNumberChannelDescriptions) : 0, layout, _cookie.length, _cookie.bytes, NULL, &_formatDescription);
        }
        return _formatDescription;
    }
}

- (NSDictionary<NSString *, id> *)settings {
    NSMutableDictionary *settings = [@{AVFormatIDKey: @(_asbd.mFormatID), AVSampleRateKey: @(_asbd.mSampleRate), AVNumberOfChannelsKey: @(_asbd.mChannelsPerFrame)} mutableCopy];
    if (_asbd.mFormatID == kAudioFormatLinearPCM) {
        settings[AVLinearPCMBitDepthKey] = @(_asbd.mBitsPerChannel);
        settings[AVLinearPCMIsBigEndianKey] = @((_asbd.mFormatFlags & kAudioFormatFlagIsBigEndian) != 0);
        settings[AVLinearPCMIsFloatKey] = @((_asbd.mFormatFlags & kAudioFormatFlagIsFloat) != 0);
        settings[AVLinearPCMIsNonInterleaved] = @((_asbd.mFormatFlags & kAudioFormatFlagIsNonInterleaved) != 0);
    }
    const AudioChannelLayout *layout = _layout.layout;
    if (layout) settings[AVChannelLayoutKey] = [NSData dataWithBytes:layout length:LayoutSize(layout->mNumberChannelDescriptions)];
    return settings;
}

/// Formats are the same if their numbers are. One and two channels are placed alike with a layout or without.
- (BOOL)isEqual:(id)object {
    if (self == object) return YES;
    if (![object isKindOfClass:[AVAudioFormat class]]) return NO;
    AVAudioFormat *other = object;
    if (memcmp(&_asbd, &other->_asbd, sizeof _asbd) != 0) return NO;
    if (_layout && other->_layout) return [_layout isEqual:other->_layout];
    AVAudioChannelLayout *only = _layout ?: other->_layout;
    if (!only) return YES;
    UInt32 tag = AVFXCanonicalLayout(only.layoutTag, only.layout->mChannelBitmap);
    return tag == kAudioChannelLayoutTag_Mono || tag == kAudioChannelLayoutTag_Stereo;
}
- (NSUInteger)hash { return _asbd.mFormatID ^ (NSUInteger)_asbd.mSampleRate << 8 ^ _asbd.mFormatFlags << 4 ^ _asbd.mChannelsPerFrame; }

- (NSString *)description {
    NSString *kind;
    switch (_commonFormat) {
        case AVAudioPCMFormatFloat32: kind = @"Float32"; break;
        case AVAudioPCMFormatFloat64: kind = @"Float64"; break;
        case AVAudioPCMFormatInt16: kind = @"Int16"; break;
        case AVAudioPCMFormatInt32: kind = @"Int32"; break;
        default: {
            UInt32 code = CFSwapInt32HostToBig(_asbd.mFormatID);
            kind = [NSString stringWithFormat:@"'%.4s'", (const char *)&code];
        }
    }
    return [NSString stringWithFormat:@"<AVAudioFormat %p: %2u ch, %6.0f Hz, %@, %@>", self, _asbd.mChannelsPerFrame, _asbd.mSampleRate, kind, self.interleaved ? @"interleaved" : @"deinterleaved"];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeDouble:_asbd.mSampleRate forKey:@"mSampleRate"];
    [coder encodeInt64:_asbd.mFormatID forKey:@"mFormatID"];
    [coder encodeInt64:_asbd.mFormatFlags forKey:@"mFormatFlags"];
    [coder encodeInt64:_asbd.mBytesPerPacket forKey:@"mBytesPerPacket"];
    [coder encodeInt64:_asbd.mFramesPerPacket forKey:@"mFramesPerPacket"];
    [coder encodeInt64:_asbd.mBytesPerFrame forKey:@"mBytesPerFrame"];
    [coder encodeInt64:_asbd.mChannelsPerFrame forKey:@"mChannelsPerFrame"];
    [coder encodeInt64:_asbd.mBitsPerChannel forKey:@"mBitsPerChannel"];
    [coder encodeObject:_layout forKey:@"channelLayout"];
    [coder encodeObject:_cookie forKey:@"magicCookie"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    AudioStreamBasicDescription asbd = {
        .mSampleRate = [coder decodeDoubleForKey:@"mSampleRate"],
        .mFormatID = (UInt32)[coder decodeInt64ForKey:@"mFormatID"],
        .mFormatFlags = (UInt32)[coder decodeInt64ForKey:@"mFormatFlags"],
        .mBytesPerPacket = (UInt32)[coder decodeInt64ForKey:@"mBytesPerPacket"],
        .mFramesPerPacket = (UInt32)[coder decodeInt64ForKey:@"mFramesPerPacket"],
        .mBytesPerFrame = (UInt32)[coder decodeInt64ForKey:@"mBytesPerFrame"],
        .mChannelsPerFrame = (UInt32)[coder decodeInt64ForKey:@"mChannelsPerFrame"],
        .mBitsPerChannel = (UInt32)[coder decodeInt64ForKey:@"mBitsPerChannel"],
    };
    self = [self initWithStreamDescription:&asbd channelLayout:[coder decodeObjectOfClass:[AVAudioChannelLayout class] forKey:@"channelLayout"]];
    if (self) _cookie = [[coder decodeObjectOfClass:[NSData class] forKey:@"magicCookie"] copy];
    return self;
}
+ (BOOL)supportsSecureCoding { return YES; }
@end

#pragma mark Time

@implementation AVAudioTime
static mach_timebase_info_data_t Timebase(void) {
    static mach_timebase_info_data_t base;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ mach_timebase_info(&base); });
    return base;
}
+ (uint64_t)hostTimeForSeconds:(NSTimeInterval)seconds { return (uint64_t)(seconds * 1e9 * Timebase().denom / Timebase().numer); }
+ (NSTimeInterval)secondsForHostTime:(uint64_t)hostTime { return (double)hostTime * Timebase().numer / Timebase().denom / 1e9; }

- (instancetype)initWithAudioTimeStamp:(const AudioTimeStamp *)stamp sampleRate:(double)sampleRate {
    if ((self = [super init])) {
        _ats = *stamp;
        _sampleRate = sampleRate;
    }
    return self;
}
- (instancetype)initWithHostTime:(uint64_t)hostTime {
    AudioTimeStamp stamp = {.mHostTime = hostTime, .mFlags = kAudioTimeStampHostTimeValid};
    return [self initWithAudioTimeStamp:&stamp sampleRate:0];
}
- (instancetype)initWithSampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate {
    AudioTimeStamp stamp = {.mSampleTime = sampleTime, .mFlags = kAudioTimeStampSampleTimeValid};
    return [self initWithAudioTimeStamp:&stamp sampleRate:sampleRate];
}
- (instancetype)initWithHostTime:(uint64_t)hostTime sampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate {
    AudioTimeStamp stamp = {.mSampleTime = sampleTime, .mHostTime = hostTime, .mFlags = kAudioTimeStampSampleHostTimeValid};
    return [self initWithAudioTimeStamp:&stamp sampleRate:sampleRate];
}
+ (instancetype)timeWithAudioTimeStamp:(const AudioTimeStamp *)stamp sampleRate:(double)sampleRate { return [[self alloc] initWithAudioTimeStamp:stamp sampleRate:sampleRate]; }
+ (instancetype)timeWithHostTime:(uint64_t)hostTime { return [[self alloc] initWithHostTime:hostTime]; }
+ (instancetype)timeWithSampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate { return [[self alloc] initWithSampleTime:sampleTime atRate:sampleRate]; }
+ (instancetype)timeWithHostTime:(uint64_t)hostTime sampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate {
    return [[self alloc] initWithHostTime:hostTime sampleTime:sampleTime atRate:sampleRate];
}

- (BOOL)isHostTimeValid { return (_ats.mFlags & kAudioTimeStampHostTimeValid) != 0; }
- (BOOL)isSampleTimeValid { return (_ats.mFlags & kAudioTimeStampSampleTimeValid) != 0; }
- (uint64_t)hostTime { return _ats.mHostTime; }
- (AVAudioFramePosition)sampleTime { return _ats.mSampleTime; }
- (double)sampleRate { return _sampleRate; }
- (AudioTimeStamp)audioTimeStamp { return _ats; }

// QUIRK: only a sample time is extended to a host time, never the other way round, although either could be. Observed on macOS 27.
// Test: "a host time isn't extended".
- (AVAudioTime *)extrapolateTimeFromAnchor:(AVAudioTime *)anchor {
    if (!anchor.hostTimeValid || !anchor.sampleTimeValid || !self.sampleTimeValid || self.hostTimeValid || _sampleRate <= 0 || anchor.sampleRate <= 0) return nil;
    double seconds = self.sampleTime / _sampleRate - anchor.sampleTime / anchor.sampleRate;
    double time = [AVAudioTime secondsForHostTime:anchor.hostTime] + seconds;
    return [AVAudioTime timeWithHostTime:time > 0 ? [AVAudioTime hostTimeForSeconds:time] : 0 sampleTime:self.sampleTime atRate:_sampleRate];
}

- (NSString *)description {
    NSMutableString *text = [NSMutableString stringWithFormat:@"<AVAudioTime %p: ", self];
    if (self.hostTimeValid) [text appendFormat:@"%f s", [AVAudioTime secondsForHostTime:_ats.mHostTime]];
    [text appendString:@" "];
    if (self.sampleTimeValid) [text appendFormat:@"%lld fr (/%.0f Hz)", self.sampleTime, _sampleRate];
    [text appendString:@" >"];
    return text;
}
@end
