// The public interface of AudioToolbox, called through its headers. Most checks hold for the system's library too, which is where the expected
// values were seen (macOS 27.0); what only holds here is behind `isOurs`. Whatever would be heard is only played with this library, over the
// platform library in MockPlatform.c, so nothing sounds, is recorded or is changed on the machine the test runs on.
#import <AudioToolbox/AudioToolbox.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <math.h>
#include <mach/mach_time.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static _Atomic int passed, failed;
static BOOL isOurs;
#define CHECK(condition) do { if (condition) passed++; else { failed++; printf("line %d: %s\n", __LINE__, #condition); } } while (0)
#define STATUS(expression, expected) do { OSStatus given = (expression), wanted = (expected); if (given == wanted) passed++; \
    else { failed++; printf("line %d: %s gave %d, not %d\n", __LINE__, #expression, (int)given, (int)wanted); } } while (0)

static AudioStreamBasicDescription pcm(double rate, UInt32 channels, UInt32 bits, AudioFormatFlags flags) {
    UInt32 frame = (flags & kAudioFormatFlagIsNonInterleaved) ? bits / 8 : bits / 8 * channels;
    return (AudioStreamBasicDescription){rate, kAudioFormatLinearPCM, flags, frame, 1, frame, channels, bits, 0};
}
enum { packed16 = kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked, float32 = kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked,
       planar32 = float32 | kAudioFormatFlagIsNonInterleaved, unknown = 'zzzz' };
static AudioStreamBasicDescription coded(double rate, UInt32 channels, UInt32 format) {
    AudioStreamBasicDescription description = {rate, format, 0, 0, 0, 0, channels, 0, 0};
    UInt32 size = sizeof description;
    STATUS(AudioFormatGetProperty(kAudioFormatProperty_FormatInfo, 0, NULL, &size, &description), 0);
    return description;
}
static void tone(SInt16 *samples, int frames, int channels, double step) {
    for (int i = 0; i < frames * channels; i++) samples[i] = (SInt16)(8000 * sin(i / channels * step));
}

// MARK: - Formats

static UInt32 about(AudioFormatPropertyID property, UInt32 specifierSize, const void *specifier) {
    UInt32 value = 0xEEEE, size = 4;
    STATUS(AudioFormatGetProperty(property, specifierSize, specifier, &size, &value), 0);
    return value;
}
static NSString *named(AudioFormatPropertyID property, UInt32 specifierSize, const void *specifier) {
    CFStringRef name = NULL;
    UInt32 size = sizeof name;
    STATUS(AudioFormatGetProperty(property, specifierSize, specifier, &size, &name), 0);
    return CFBridgingRelease(name);
}
static void testFormats(void) {
    AudioStreamBasicDescription ima = coded(44100, 2, kAudioFormatAppleIMA4), aac = coded(44100, 2, kAudioFormatMPEG4AAC);
    CHECK(ima.mBytesPerPacket == 68 && ima.mFramesPerPacket == 64 && ima.mBytesPerFrame == 0);
    CHECK(aac.mBytesPerPacket == 0 && aac.mFramesPerPacket == 1024);
    CHECK(coded(44100, 2, kAudioFormatAppleLossless).mFramesPerPacket == 4096 && coded(8000, 2, kAudioFormatULaw).mBytesPerFrame == 2);
    CHECK(about(kAudioFormatProperty_FormatIsVBR, sizeof aac, &aac) == 1 && about(kAudioFormatProperty_FormatIsVBR, sizeof ima, &ima) == 0);
    CHECK(about(kAudioFormatProperty_FormatIsExternallyFramed, sizeof aac, &aac) == 1);
    CHECK([named(kAudioFormatProperty_FormatName, sizeof aac, &aac) isEqual:@"MPEG-4 AAC, 2 channels, 44100 Hz"]);
    AudioStreamBasicDescription wave = pcm(48000, 1, 32, float32);
    CHECK([named(kAudioFormatProperty_FormatName, sizeof wave, &wave) isEqual:@"Linear PCM, 32 bit little-endian floating point, 1 channels, 48000 Hz"]);

    AudioStreamBasicDescription odd = {44100, unknown, 0, 0, 0, 0, 2, 0, 0};
    UInt32 size = sizeof odd, value = 0;
    STATUS(AudioFormatGetProperty(kAudioFormatProperty_FormatInfo, 0, NULL, &size, &odd), kAudioFormatUnsupportedDataFormatError);
    size = 4;
    STATUS(AudioFormatGetProperty(kAudioFormatProperty_FormatIsVBR, sizeof odd, &odd, &size, &value), kAudioFormatUnsupportedDataFormatError);
    STATUS(AudioFormatGetPropertyInfo(unknown, 0, NULL, &size), kAudioFormatUnsupportedPropertyError);
    STATUS(AudioFormatGetPropertyInfo(kAudioFormatProperty_FormatInfo, 0, NULL, &size), 0);
    CHECK(size == sizeof(AudioStreamBasicDescription));
    STATUS(AudioFormatGetPropertyInfo(kAudioFormatProperty_ChannelLayoutForTag, 0, NULL, &size), kAudioFormatBadSpecifierSizeError);
}
static void testFormatLists(void) {
    for (int decode = 0; decode < 2; decode++) {
        AudioFormatPropertyID property = decode ? kAudioFormatProperty_DecodeFormatIDs : kAudioFormatProperty_EncodeFormatIDs;
        UInt32 size = 0, formats[200] = {0}, tooLarge = sizeof formats;
        STATUS(AudioFormatGetPropertyInfo(property, 0, NULL, &size), 0);
        CHECK(size > 0 && size % 4 == 0);
        STATUS(AudioFormatGetProperty(property, 0, NULL, &tooLarge, formats), kAudioFormatBadPropertySizeError);
        STATUS(AudioFormatGetProperty(property, 0, NULL, &size, formats), 0);
        BOOL hasPCM = NO, isSorted = YES;
        for (UInt32 i = 0; i < size / 4; i++) {
            hasPCM |= formats[i] == kAudioFormatLinearPCM;
            isSorted &= i == 0 || formats[i - 1] < formats[i];
        }
        CHECK(hasPCM && isSorted);
    }
    UInt32 format = kAudioFormatMPEG4AAC, size = 0;
    AudioValueRange rates[40];
#if TARGET_OS_OSX
    STATUS(AudioFormatGetPropertyInfo(kAudioFormatProperty_AvailableEncodeBitRates, 4, &format, &size), 0);
    CHECK(size == 31 * sizeof *rates);
    STATUS(AudioFormatGetProperty(kAudioFormatProperty_AvailableEncodeBitRates, 4, &format, &size, rates), 0);
    CHECK(rates[0].mMinimum == 8000 && rates[30].mMaximum == 1280000);
    size = sizeof rates;
    STATUS(AudioFormatGetProperty(kAudioFormatProperty_AvailableEncodeSampleRates, 4, &format, &size, rates), 0);
    CHECK(size == 9 * sizeof *rates && rates[8].mMinimum == 48000);
#endif
}
static void testChannelLayouts(void) {
    AudioChannelLayoutTag tag = kAudioChannelLayoutTag_MPEG_5_1_A;
    UInt32 size = 0;
    STATUS(AudioFormatGetPropertyInfo(kAudioFormatProperty_ChannelLayoutForTag, 4, &tag, &size), 0);
    CHECK(size == 12 + 6 * 20);
    char memory[400] = {0};
    AudioChannelLayout *layout = (AudioChannelLayout *)memory, plain = {.mChannelLayoutTag = tag};
    STATUS(AudioFormatGetProperty(kAudioFormatProperty_ChannelLayoutForTag, 4, &tag, &size, layout), 0);
    CHECK(layout->mChannelLayoutTag == tag && layout->mNumberChannelDescriptions == 6 && layout->mChannelDescriptions[3].mChannelLabel == kAudioChannelLabel_LFEScreen);
    CHECK([named(kAudioFormatProperty_ChannelLayoutName, sizeof plain, &plain) isEqual:@"5.1 (L R C LFE Ls Rs)"]);
    CHECK([named(kAudioFormatProperty_ChannelLayoutSimpleName, sizeof plain, &plain) isEqual:@"5.1"]);
    CHECK(about(kAudioFormatProperty_NumberOfChannelsForLayout, sizeof plain, &plain) == 6);
    CHECK(about(kAudioFormatProperty_BitmapForLayoutTag, 4, &tag) == 0x3f);
    AudioChannelLayoutTag other = kAudioChannelLayoutTag_MPEG_5_1_B;
    UInt32 bitmap = 7, value = 0;
    size = 4;
    STATUS(AudioFormatGetProperty(kAudioFormatProperty_BitmapForLayoutTag, 4, &other, &size, &value), kAudioFormatUnsupportedDataFormatError);
    STATUS(AudioFormatGetPropertyInfo(kAudioFormatProperty_ChannelLayoutForBitmap, 4, &bitmap, &size), 0);
    CHECK(size == 12 + 3 * 20);
    STATUS(AudioFormatGetProperty(kAudioFormatProperty_ChannelLayoutForBitmap, 4, &bitmap, &size, layout), 0);
    CHECK(layout->mChannelLayoutTag == kAudioChannelLayoutTag_UseChannelDescriptions && layout->mChannelDescriptions[2].mChannelLabel == kAudioChannelLabel_Center);
    CHECK(about(kAudioFormatProperty_TagForChannelLayout, size, layout) == kAudioChannelLayoutTag_MPEG_3_0_A);
    UInt32 label = kAudioChannelLabel_LeftSurround;
    CHECK([named(kAudioFormatProperty_ChannelName, 4, &label) isEqual:@"Left Surround"] && [named(kAudioFormatProperty_ChannelShortName, 4, &label) isEqual:@"Ls"]);
}

// MARK: - Converters

struct Feed {
    const char *bytes;
    UInt32 left, unit, calls, asked[32];
    AudioStreamPacketDescription *packets;
    AudioStreamPacketDescription given[64];
    OSStatus failure;
};
/// Gives what there is, and then nothing.
static OSStatus feed(AudioConverterRef converter, UInt32 *count, AudioBufferList *list, AudioStreamPacketDescription **descriptions, void *context) {
    struct Feed *feed = context;
    if (feed->calls < 32) feed->asked[feed->calls] = *count;
    feed->calls++;
    if (feed->left == 0 && feed->failure) {
        *count = 0;
        return feed->failure;
    }
    *count = MIN(*count, feed->left);
    UInt32 bytes = *count * feed->unit;
    if (feed->packets) {
        *count = MIN(*count, 64);
        bytes = 0;
        for (UInt32 i = 0; i < *count; i++) {
            feed->given[i] = (AudioStreamPacketDescription){bytes, 0, feed->packets[i].mDataByteSize};
            bytes += feed->packets[i].mDataByteSize;
        }
        feed->packets += *count;
        if (descriptions) *descriptions = feed->given;
    }
    list->mBuffers[0].mData = (void *)feed->bytes;
    list->mBuffers[0].mDataByteSize = bytes;
    feed->bytes += bytes;
    feed->left -= *count;
    return 0;
}
static AudioConverterRef converter(AudioStreamBasicDescription from, AudioStreamBasicDescription to) {
    AudioConverterRef made = NULL;
    STATUS(AudioConverterNew(&from, &to, &made), 0);
    return made;
}
static UInt32 setting(AudioConverterRef converter, AudioConverterPropertyID property) {
    UInt32 value = 0xEEEE, size = 4;
    STATUS(AudioConverterGetProperty(converter, property, &size, &value), 0);
    return value;
}
static void testConversion(void) {
    SInt16 samples[] = {0, 1, -1, 16384, 32767, -32768};
    float left[8] = {0}, right[8] = {0};
    char memory[sizeof(AudioBufferList) + sizeof(AudioBuffer)];
    AudioBufferList *list = (AudioBufferList *)memory;
    list->mNumberBuffers = 2;
    list->mBuffers[0] = (AudioBuffer){1, sizeof left, left};
    list->mBuffers[1] = (AudioBuffer){1, sizeof right, right};
    AudioConverterRef mono = converter(pcm(44100, 1, 16, packed16), pcm(44100, 2, 32, planar32));
    struct Feed source = {.bytes = (char *)samples, .left = 6, .unit = 2};
    UInt32 count = 8, size;
    STATUS(AudioConverterFillComplexBuffer(mono, feed, &source, &count, list, NULL), 0);
    CHECK(count == 6 && list->mBuffers[0].mDataByteSize == 24 && list->mBuffers[1].mDataByteSize == 24);
    CHECK(left[1] == 1 / 32768.f && left[3] == 0.5f && left[5] == -1 && right[3] == 0.5f);
    CHECK(source.calls == 2 && source.asked[0] == 8 && source.asked[1] == 2);
    // More after the end.
    source = (struct Feed){.bytes = (char *)samples, .left = 3, .unit = 2, .failure = 77};
    list->mBuffers[0].mDataByteSize = list->mBuffers[1].mDataByteSize = sizeof left;
    count = 8;
    STATUS(AudioConverterFillComplexBuffer(mono, feed, &source, &count, list, NULL), 77);
    CHECK(count == 3);
    size = 64;
    float mixed[16];
    STATUS(AudioConverterConvertBuffer(mono, 12, samples, &size, mixed), kAudio_ParamError);
    SInt32 map[2] = {9, 9};
    size = sizeof map;
    STATUS(AudioConverterGetProperty(mono, kAudioConverterChannelMap, &size, map), 0);
    CHECK(size == 8 && map[0] == 0 && map[1] == 0);
    map[1] = -1;
    STATUS(AudioConverterSetProperty(mono, kAudioConverterChannelMap, sizeof map, map), 0);
    list->mBuffers[0].mDataByteSize = list->mBuffers[1].mDataByteSize = sizeof left;
    AudioBufferList whole = {1, {{1, sizeof samples, samples}}};
    STATUS(AudioConverterConvertComplexBuffer(mono, 6, &whole, list), 0);
    CHECK(left[3] == 0.5f && right[3] == 0);
    STATUS(AudioConverterDispose(mono), 0);

    AudioConverterRef stereo = converter(pcm(44100, 2, 16, packed16), pcm(44100, 1, 32, float32));
    size = 64;
    STATUS(AudioConverterConvertBuffer(stereo, 12, samples, &size, mixed), 0);
    CHECK(size == 12 && mixed[0] == 0 && mixed[1] == -1 / 32768.f && mixed[2] == 32767 / 32768.f);
    size = 4;
    STATUS(AudioConverterConvertBuffer(stereo, 12, samples, &size, mixed), kAudioConverterErr_InvalidInputSize);
    size = 64;
    STATUS(AudioConverterConvertBuffer(stereo, 7, samples, &size, mixed), 0);
    CHECK(size == 4);
    AudioConverterDispose(stereo);

    AudioConverterRef whole16 = converter(pcm(44100, 1, 32, float32), pcm(44100, 1, 16, packed16));
    float numbers[] = {0.5, 1, -1, 1.5, 0.00001526, 0.0000457764, NAN, -0.00001526};
    SInt16 rounded[8], expected[] = {16384, 32767, -32768, 32767, 1, 2, 0, -1};
    size = sizeof rounded;
    STATUS(AudioConverterConvertBuffer(whole16, sizeof numbers, numbers, &size, rounded), 0);
    CHECK(size == 16 && memcmp(rounded, expected, 16) == 0);
    AudioConverterDispose(whole16);
}
static void testRates(void) {
    AudioConverterRef faster = converter(pcm(44100, 1, 16, packed16), pcm(48000, 1, 16, packed16));
    SInt16 samples[882], made[2000];
    tone(samples, 882, 1, 0.1);
    UInt32 size = sizeof made, count = 2000;
    STATUS(AudioConverterConvertBuffer(faster, sizeof samples, samples, &size, made), kAudio_ParamError);
    struct Feed source = {.bytes = (char *)samples, .left = 882, .unit = 2};
    AudioBufferList list = {1, {{1, sizeof made, made}}};
    STATUS(AudioConverterFillComplexBuffer(faster, feed, &source, &count, &list, NULL), 0);
    CHECK(count == 960 && list.mBuffers[0].mDataByteSize == 1920);
    int worst = 0;
    for (int i = 100; i < 860; i++) worst = MAX(worst, abs(made[i] - (int)(8000 * sin(i * 0.1 * 44100 / 48000))));
    CHECK(worst < 40);
    CHECK(setting(faster, kAudioConverterSampleRateConverterQuality) == 64 && setting(faster, kAudioConverterPrimeMethod) == kConverterPrimeMethod_Normal);
    CHECK(setting(faster, kAudioConverterSampleRateConverterComplexity) == kAudioConverterSampleRateConverterComplexity_Normal);
    UInt32 best = kAudioConverterQuality_Max;
    STATUS(AudioConverterSetProperty(faster, kAudioConverterSampleRateConverterQuality, 4, &best), 0);
    CHECK(setting(faster, kAudioConverterSampleRateConverterQuality) == best);
    STATUS(AudioConverterReset(faster), 0);
    AudioConverterDispose(faster);
}
static void testConverterProperties(void) {
    AudioStreamBasicDescription from = pcm(44100, 1, 16, packed16), odd = from, found;
    odd.mFormatID = unknown;
    AudioConverterRef made = NULL;
    STATUS(AudioConverterNew(&from, &odd, &made), kAudioConverterErr_FormatNotSupported);
    AudioConverterRef plain = converter(from, pcm(44100, 2, 32, planar32));
    UInt32 size = 99, value = 0;
    Boolean isWritable = 9;
    STATUS(AudioConverterGetPropertyInfo(plain, kAudioConverterChannelMap, &size, &isWritable), 0);
    CHECK(size == 8 && isWritable);
    STATUS(AudioConverterGetPropertyInfo(plain, unknown, &size, &isWritable), kAudioConverterErr_PropertyNotSupported);
    STATUS(AudioConverterGetPropertyInfo(plain, kAudioConverterSampleRateConverterQuality, &size, &isWritable), kAudioConverterErr_PropertyNotSupported);
    CHECK(setting(plain, kAudioConverterPropertyMaximumOutputPacketSize) == 4 && setting(plain, kAudioConverterPropertyMinimumInputBufferSize) == 2);
    size = sizeof found;
    STATUS(AudioConverterGetProperty(plain, kAudioConverterCurrentInputStreamDescription, &size, &found), 0);
    CHECK(size == sizeof found && memcmp(&found, &from, sizeof found) == 0);
    AudioConverterDispose(plain);
}
static void testCodedAudio(AudioFormatID format, int tolerance) {
    enum { frames = 20000 };
    static SInt16 samples[frames * 2], back[(frames + 9000) * 2];
    static char packets[200000];
    tone(samples, frames, 2, 0.05);
    AudioStreamBasicDescription wave = pcm(44100, 2, 16, packed16), to = coded(44100, 2, format);
    if (format == kAudioFormatAppleLossless) to.mFormatFlags = kAppleLosslessFormatFlag_16BitSourceData;
    AudioConverterRef encoder = converter(wave, to);
    if (!encoder) return;
    UInt32 largest = setting(encoder, kAudioConverterPropertyMaximumOutputPacketSize), size = 0, count = 400, total = 0;
    AudioStreamPacketDescription descriptions[400] = {0};
    AudioBufferList list = {1, {{2, sizeof packets, packets}}};
    struct Feed source = {.bytes = (char *)samples, .left = frames, .unit = 4};
    STATUS(AudioConverterFillComplexBuffer(encoder, feed, &source, &count, &list, descriptions), 0);
    CHECK(count >= frames / to.mFramesPerPacket && count < 400);
    // Packets that all have one size aren't described.
    if (to.mBytesPerPacket) total = count * to.mBytesPerPacket;
    for (UInt32 i = 0; i < count; i++) {
        if (to.mBytesPerPacket) descriptions[i] = (AudioStreamPacketDescription){i * to.mBytesPerPacket, 0, to.mBytesPerPacket};
        else CHECK(descriptions[i].mStartOffset == total && descriptions[i].mDataByteSize > 0 && descriptions[i].mDataByteSize <= largest);
        if (!to.mBytesPerPacket) total += descriptions[i].mDataByteSize;
    }
    CHECK(total == list.mBuffers[0].mDataByteSize);
    AudioConverterRef decoder = converter(to, wave);
    AudioConverterPrimeInfo prime = {0};
    if (to.mBytesPerPacket == 0) {
        char cookie[1000];
        STATUS(AudioConverterGetPropertyInfo(encoder, kAudioConverterCompressionMagicCookie, &size, NULL), 0);
        CHECK(size > 0 && size <= sizeof cookie);
        STATUS(AudioConverterGetProperty(encoder, kAudioConverterCompressionMagicCookie, &size, cookie), 0);
        STATUS(AudioConverterSetProperty(decoder, kAudioConverterDecompressionMagicCookie, size, cookie), 0);
        size = sizeof prime;
        STATUS(AudioConverterGetProperty(encoder, kAudioConverterPrimeInfo, &size, &prime), 0);
    }
    struct Feed coming = {.bytes = packets, .left = count, .unit = to.mBytesPerPacket, .packets = descriptions};
    list.mBuffers[0] = (AudioBuffer){2, sizeof back, back};
    count = frames + 9000;
    STATUS(AudioConverterFillComplexBuffer(decoder, feed, &coming, &count, &list, NULL), 0);
    CHECK(count >= frames);
    int worst = 0;
    for (int i = 3000; i < 17000; i++) worst = MAX(worst, abs(back[2 * (i + prime.leadingFrames) + 1] - samples[2 * i + 1]));
    if (worst > tolerance) printf("the format %u is off by %d\n", (unsigned)format, worst);
    CHECK(worst <= tolerance);
    AudioConverterDispose(encoder);
    AudioConverterDispose(decoder);
}

// MARK: - Files

static NSURL *place(NSString *name) {
    static NSString *folder;
    if (!folder) {
        folder = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString];
        [NSFileManager.defaultManager createDirectoryAtPath:folder withIntermediateDirectories:YES attributes:nil error:NULL];
    }
    return [NSURL fileURLWithPath:name ? [folder stringByAppendingPathComponent:name] : folder];
}
#define URL(name) ((__bridge CFURLRef)place(name))
static UInt32 word(AudioFileID file, AudioFilePropertyID property) {
    UInt32 value = 0xEEEE, size = 4;
    STATUS(AudioFileGetProperty(file, property, &size, &value), 0);
    return value;
}
static SInt64 longWord(AudioFileID file, AudioFilePropertyID property) {
    SInt64 value = -1;
    UInt32 size = 8;
    STATUS(AudioFileGetProperty(file, property, &size, &value), 0);
    return value;
}
static BOOL same(AudioStreamBasicDescription a, AudioStreamBasicDescription b) { return memcmp(&a, &b, sizeof a) == 0; }

static void testFileOfSamples(UInt32 type, AudioStreamBasicDescription format, NSString *name) {
    AudioFileID file = NULL;
    enum { count = 3000 };
    static UInt8 audio[count * 8], back[count * 8];
    UInt32 unit = format.mBytesPerPacket, packets = count - 1000, size = sizeof back;
    for (UInt32 i = 0; i < count * unit; i++) audio[i] = (UInt8)(i * 7 + i / 250);
    STATUS(AudioFileCreateWithURL(URL(name), type, &format, kAudioFileFlags_EraseFile, &file), 0);
    STATUS(AudioFileWritePackets(file, false, packets * unit, NULL, 0, &packets, audio), 0);
    UInt32 more = 1000 * unit;
    STATUS(AudioFileWriteBytes(file, false, 2000 * unit, &more, audio + 2000 * unit), 0);
    CHECK(packets == 2000 && more == 1000 * unit);
    packets = 1;
    STATUS(AudioFileWritePackets(file, false, unit, NULL, count + 1, &packets, audio), kAudioFileInvalidPacketOffsetError);
    CHECK(longWord(file, kAudioFilePropertyAudioDataPacketCount) == count);
    STATUS(AudioFileClose(file), 0);
    STATUS(AudioFileCreateWithURL(URL(name), type, &format, 0, &file), -48);

    STATUS(AudioFileOpenURL(URL(name), kAudioFileReadPermission, 0, &file), 0);
    CHECK(word(file, kAudioFilePropertyFileFormat) == type && word(file, kAudioFilePropertyIsOptimized) == 1);
    CHECK(word(file, kAudioFilePropertyMaximumPacketSize) == unit && word(file, kAudioFilePropertyPacketSizeUpperBound) == unit);
    CHECK(longWord(file, kAudioFilePropertyAudioDataByteCount) == count * unit && longWord(file, kAudioFilePropertyAudioDataPacketCount) == count);
    AudioStreamBasicDescription found;
    UInt32 length = sizeof found;
    STATUS(AudioFileGetProperty(file, kAudioFilePropertyDataFormat, &length, &found), 0);
    CHECK(same(found, format));
    double duration = 0;
    length = 8;
    STATUS(AudioFileGetProperty(file, kAudioFilePropertyEstimatedDuration, &length, &duration), 0);
    CHECK(fabs(duration - count / format.mSampleRate) < 1e-6);
    CHECK(word(file, kAudioFilePropertyBitRate) == (UInt32)(unit * 8 * format.mSampleRate));

    packets = count;
    STATUS(AudioFileReadPacketData(file, false, &size, NULL, 0, &packets, back), 0);
    CHECK(packets == count && size == count * unit && memcmp(back, audio, size) == 0);
    // Only as many packets as there is room for, and none after the last.
    size = 10 * unit + 1;
    packets = 50;
    STATUS(AudioFileReadPacketData(file, false, &size, NULL, 5, &packets, back), 0);
    CHECK(packets == 10 && size == 10 * unit && memcmp(back, audio + 5 * unit, size) == 0);
    size = sizeof back;
    packets = 50;
    STATUS(AudioFileReadPacketData(file, false, &size, NULL, count, &packets, back), 0);
    CHECK(packets == 0 && size == 0);
    size = 10;
    STATUS(AudioFileReadBytes(file, false, count * unit, &size, back), kAudioFileEndOfFileError);
    size = 10;
    STATUS(AudioFileReadBytes(file, false, 3, &size, back), 0);
    CHECK(size == 10 && memcmp(back, audio + 3, 10) == 0);
    AudioFramePacketTranslation frame = {.mFrame = 77};
    length = sizeof frame;
    STATUS(AudioFileGetProperty(file, kAudioFilePropertyFrameToPacket, &length, &frame), 0);
    CHECK(frame.mPacket == 77 && frame.mFrameOffsetInPacket == 0);
    AudioBytePacketTranslation byte = {.mPacket = 9};
    length = sizeof byte;
    STATUS(AudioFileGetProperty(file, kAudioFilePropertyPacketToByte, &length, &byte), 0);
    CHECK(byte.mByte == 9 * unit);
    UInt32 writable = 9, value = 0;
    STATUS(AudioFileGetPropertyInfo(file, unknown, &length, &writable), kAudioFileUnsupportedPropertyError);
    length = 2;
    STATUS(AudioFileGetProperty(file, kAudioFilePropertyFileFormat, &length, &value), kAudioFileBadPropertySizeError);
    STATUS(AudioFileClose(file), 0);
}
static void testFilesThatAreNone(void) {
    AudioFileID file = NULL;
    [@"Nothing but a text, which is long enough." writeToURL:place(@"text.wav") atomically:NO encoding:NSUTF8StringEncoding error:NULL];
    [NSData.data writeToURL:place(@"empty.wav") atomically:NO];
    STATUS(AudioFileOpenURL(URL(@"text.wav"), kAudioFileReadPermission, 0, &file), kAudioFileUnsupportedFileTypeError);
    STATUS(AudioFileOpenURL(URL(@"empty.wav"), kAudioFileReadPermission, 0, &file), kAudioFileUnspecifiedError);
    STATUS(AudioFileOpenURL(URL(@"missing.wav"), kAudioFileReadPermission, 0, &file), kAudioFileUnspecifiedError);
    AudioStreamBasicDescription little = pcm(44100, 2, 16, packed16), wave = pcm(44100, 2, 16, packed16 | kAudioFormatFlagIsBigEndian);
    STATUS(AudioFileCreateWithURL(URL(@"new"), kAudioFileAIFFType, &little, kAudioFileFlags_EraseFile, &file), kAudioFileUnsupportedDataFormatError);
    STATUS(AudioFileCreateWithURL(URL(@"new"), kAudioFileWAVEType, &wave, kAudioFileFlags_EraseFile, &file), kAudioFileUnsupportedDataFormatError);
    STATUS(AudioFileCreateWithURL(URL(@"new"), unknown, &little, kAudioFileFlags_EraseFile, &file), kAudioFileUnsupportedFileTypeError);
}

/// A file in memory, behind functions.
static OSStatus readMemory(void *data, SInt64 position, UInt32 count, void *buffer, UInt32 *actual) {
    NSMutableData *bytes = (__bridge id)data;
    *actual = position >= (SInt64)bytes.length ? 0 : (UInt32)MIN(count, bytes.length - position);
    memcpy(buffer, (char *)bytes.bytes + position, *actual);
    return 0;
}
static OSStatus writeMemory(void *data, SInt64 position, UInt32 count, const void *buffer, UInt32 *actual) {
    NSMutableData *bytes = (__bridge id)data;
    if (position + count > bytes.length) bytes.length = position + count;
    memcpy((char *)bytes.mutableBytes + position, buffer, count);
    *actual = count;
    return 0;
}
static SInt64 memorySize(void *data) { return ((__bridge NSData *)data).length; }
static OSStatus setMemorySize(void *data, SInt64 size) {
    ((__bridge NSMutableData *)data).length = size;
    return 0;
}
static void testFilesBehindFunctions(void) {
    NSMutableData *memory = [NSMutableData data];
    void *context = (__bridge void *)memory;
    AudioFileID file = NULL;
    AudioStreamBasicDescription format = pcm(8000, 1, 16, packed16);
    SInt16 samples[5] = {1, 2, 3, 4, 5}, back[5] = {0};
    UInt32 count = 5, size = 10, users = 9, total = 0;
    STATUS(AudioFileInitializeWithCallbacks(context, readMemory, writeMemory, memorySize, setMemorySize, kAudioFileCAFType, &format, 0, &file), 0);
    STATUS(AudioFileWritePackets(file, false, 10, NULL, 0, &count, samples), 0);
    STATUS(AudioFileSetUserData(file, 'mine', 0, 4, "abcd"), 0);
    STATUS(AudioFileCountUserData(file, 'mine', &total), 0);
    CHECK(total == 1);
    STATUS(AudioFileClose(file), 0);
    CHECK(memory.length > 4096 && memcmp(memory.bytes, "caff", 4) == 0);

    STATUS(AudioFileOpenWithCallbacks(context, readMemory, writeMemory, memorySize, setMemorySize, 0, &file), 0);
    STATUS(AudioFileReadPacketData(file, false, &size, NULL, 0, &count, back), 0);
    CHECK(count == 5 && memcmp(samples, back, 10) == 0);
    char text[10] = {0};
    STATUS(AudioFileGetUserDataSize(file, 'mine', 0, &users), 0);
    CHECK(users == 4);
    users = sizeof text;
    STATUS(AudioFileGetUserData(file, 'mine', 0, &users, text), 0);
    CHECK(users == 4 && strcmp(text, "abcd") == 0);
    users = sizeof text;
    STATUS(AudioFileGetUserDataAtOffset(file, 'mine', 0, 1, &users, text), 0);
    CHECK(users == 3 && memcmp(text, "bcd", 3) == 0);
    STATUS(AudioFileRemoveUserData(file, 'mine', 0), 0);
    STATUS(AudioFileCountUserData(file, 'mine', &total), 0);
    CHECK(total == 0);
    STATUS(AudioFileClose(file), 0);
}

static id globalObject(AudioFilePropertyID property, UInt32 type) {
    CFTypeRef value = NULL;
    UInt32 size = sizeof value;
    STATUS(AudioFileGetGlobalInfo(property, type ? 4 : 0, type ? &type : NULL, &size, &value), 0);
    return CFBridgingRelease(value);
}
static BOOL lists(AudioFilePropertyID property, UInt32 specifierSize, void *specifier, UInt32 wanted) {
    UInt32 size = 0, values[200] = {0};
    STATUS(AudioFileGetGlobalInfoSize(property, specifierSize, specifier, &size), 0);
    STATUS(AudioFileGetGlobalInfo(property, specifierSize, specifier, &size, values), 0);
    for (UInt32 i = 0; i < size / 4; i++) if (values[i] == wanted) return YES;
    return NO;
}
static void testKindsOfFile(void) {
    CHECK(lists(kAudioFileGlobalInfo_ReadableTypes, 0, NULL, kAudioFileCAFType) && lists(kAudioFileGlobalInfo_WritableTypes, 0, NULL, kAudioFileM4AType));
    CHECK([globalObject(kAudioFileGlobalInfo_FileTypeName, kAudioFileM4AType) isEqual:@"Apple MPEG-4 Audio"]);
    CHECK([globalObject(kAudioFileGlobalInfo_ExtensionsForType, kAudioFileCAFType) isEqual:(@[@"caf", @"caff"])]);
    CHECK([globalObject(kAudioFileGlobalInfo_UTIsForType, kAudioFileWAVEType) containsObject:@"com.microsoft.waveform-audio"]);
    CHECK([globalObject(kAudioFileGlobalInfo_MIMETypesForType, kAudioFileMPEG4Type) isEqual:@[@"audio/mp4"]]);
    CHECK([globalObject(kAudioFileGlobalInfo_AllExtensions, 0) containsObject:@"aiff"]);
    UInt32 type = kAudioFileAIFCType;
    CHECK(lists(kAudioFileGlobalInfo_AvailableFormatIDs, 4, &type, kAudioFormatAppleIMA4) && !lists(kAudioFileGlobalInfo_AvailableFormatIDs, 4, &type, kAudioFormatMPEG4AAC));
    CFStringRef extension = CFSTR("wav");
    CHECK(lists(kAudioFileGlobalInfo_TypesForExtension, sizeof extension, &extension, kAudioFileWAVEType));
    AudioFileTypeAndFormatID pair = {kAudioFileAIFFType, kAudioFormatLinearPCM};
    AudioStreamBasicDescription kinds[20];
    UInt32 size = sizeof kinds;
    STATUS(AudioFileGetGlobalInfo(kAudioFileGlobalInfo_AvailableStreamDescriptionsForFormat, sizeof pair, &pair, &size, kinds), 0);
    CHECK(size >= 4 * sizeof *kinds && (kinds[0].mFormatFlags & kAudioFormatFlagIsBigEndian));
}

// MARK: - Files with a converter

static void testConvertedFile(UInt32 type, UInt32 id, NSString *name, int tolerance) {
    enum { count = 20000 };
    // The system also writes after the frames that it says it read.
    static SInt16 sound[count * 2], back[count * 2 + 4000];
    tone(sound, count, 2, 0.05);
    AudioStreamBasicDescription client = pcm(44100, 2, 16, packed16), format = id == kAudioFormatLinearPCM ? client : coded(44100, 2, id);
    ExtAudioFileRef file = NULL;
    STATUS(ExtAudioFileCreateWithURL(URL(name), type, &format, NULL, kAudioFileFlags_EraseFile, &file), 0);
    STATUS(ExtAudioFileSetProperty(file, kExtAudioFileProperty_ClientDataFormat, sizeof client, &client), 0);
    for (int start = 0; start < count; start += 1000) {
        AudioBufferList list = {1, {{2, 4000, sound + 2 * start}}};
        STATUS(ExtAudioFileWrite(file, 1000, &list), 0);
    }
    STATUS(ExtAudioFileSeek(file, 0), kExtAudioFileError_InvalidSeek);
    STATUS(ExtAudioFileDispose(file), 0);

    STATUS(ExtAudioFileOpenURL(URL(name), &file), 0);
    SInt64 frames = 0;
    UInt32 size = sizeof frames, wanted = 0;
    STATUS(ExtAudioFileGetProperty(file, kExtAudioFileProperty_FileLengthFrames, &size, &frames), 0);
    CHECK(frames == count);
    AudioStreamBasicDescription found;
    size = sizeof found;
    STATUS(ExtAudioFileGetProperty(file, kExtAudioFileProperty_FileDataFormat, &size, &found), 0);
    CHECK(found.mFormatID == id);
    STATUS(ExtAudioFileSetProperty(file, kExtAudioFileProperty_ClientDataFormat, sizeof client, &client), 0);
    int total = 0;
    do {
        AudioBufferList list = {1, {{2, 3000, back + 2 * total}}};
        wanted = 5000;      // more than there is room for
        STATUS(ExtAudioFileRead(file, &wanted, &list), 0);
        CHECK(list.mBuffers[0].mDataByteSize == wanted * 4 && wanted <= 750);
        total += wanted;
    } while (wanted && total < count);
    CHECK(total == count);
    int worst = 0;
    for (int i = 2000; i < 2 * count - 2000; i++) worst = MAX(worst, abs(back[i] - sound[i]));
    if (worst > tolerance) printf("the file %s is off by %d\n", name.UTF8String, worst);
    CHECK(worst <= tolerance);

    SInt64 position = 0;
    STATUS(ExtAudioFileTell(file, &position), 0);
    CHECK(position == count);
    STATUS(ExtAudioFileSeek(file, 5000), 0);
    AudioBufferList list = {1, {{2, 400, back}}};
    wanted = 100;
    STATUS(ExtAudioFileRead(file, &wanted, &list), 0);
    STATUS(ExtAudioFileTell(file, &position), 0);
    CHECK(wanted == 100 && position == 5100 && abs(back[0] - sound[10000]) <= tolerance);
    STATUS(ExtAudioFileSeek(file, -1), kExtAudioFileError_InvalidSeek);
    AudioStreamBasicDescription aac = {44100, kAudioFormatMPEG4AAC, 0, 0, 1024, 0, 2, 0, 0};
    STATUS(ExtAudioFileSetProperty(file, kExtAudioFileProperty_ClientDataFormat, sizeof aac, &aac), kExtAudioFileError_NonPCMClientFormat);
    STATUS(ExtAudioFileGetPropertyInfo(file, unknown, &size, NULL), kExtAudioFileError_InvalidProperty);
    list.mBuffers[0].mDataByteSize = 400;
    STATUS(ExtAudioFileWrite(file, 100, &list), kExtAudioFileError_InvalidOperationOrder);
    AudioFileID inside = NULL;
    size = sizeof inside;
    STATUS(ExtAudioFileGetProperty(file, kExtAudioFileProperty_AudioFile, &size, &inside), 0);
    CHECK(inside && word(inside, kAudioFilePropertyFileFormat) == type);
    STATUS(ExtAudioFileDispose(file), 0);
}

// MARK: - Streams

struct Heard { UInt32 packets, bytes, properties, described; BOOL isReady; UInt32 order[20]; };
static void hearProperty(void *context, AudioFileStreamID stream, AudioFileStreamPropertyID property, AudioFileStreamPropertyFlags *flags) {
    struct Heard *heard = context;
    if (heard->properties < 20) heard->order[heard->properties++] = property;
    if (property == kAudioFileStreamProperty_ReadyToProducePackets) heard->isReady = heard->packets == 0;
}
static void hearPackets(void *context, UInt32 bytes, UInt32 count, const void *data, AudioStreamPacketDescription *descriptions) {
    struct Heard *heard = context;
    heard->packets += count;
    heard->bytes += bytes;
    if (descriptions) heard->described += count;
}
static void testStream(NSString *name, UInt32 type, BOOL isDescribed) {
    NSData *data = [NSData dataWithContentsOfURL:place(name)];
    AudioFileID file = NULL;
    STATUS(AudioFileOpenURL(URL(name), kAudioFileReadPermission, 0, &file), 0);
    SInt64 count = longWord(file, kAudioFilePropertyAudioDataPacketCount), bytes = longWord(file, kAudioFilePropertyAudioDataByteCount), offset = longWord(file, kAudioFilePropertyDataOffset);
    AudioFileClose(file);
    for (NSUInteger step = 1500; step <= data.length + 1500; step += data.length) {
        struct Heard heard = {0};
        AudioFileStreamID stream = NULL;
        UInt32 value = 9, size = 4;
        STATUS(AudioFileStreamOpen(&heard, hearProperty, hearPackets, 0, &stream), 0);
        STATUS(AudioFileStreamGetProperty(stream, kAudioFileStreamProperty_ReadyToProducePackets, &size, &value), 0);
        CHECK(value == 0);
        STATUS(AudioFileStreamGetProperty(stream, kAudioFileStreamProperty_FileFormat, &size, &value), kAudioFileStreamError_DataUnavailable);
        for (NSUInteger at = 0; at < data.length; at += step) STATUS(AudioFileStreamParseBytes(stream, (UInt32)MIN(step, data.length - at), (char *)data.bytes + at, 0), 0);
        CHECK(heard.isReady && heard.packets == count && heard.bytes == bytes && heard.described == (isDescribed ? count : 0));
        CHECK(heard.order[0] == kAudioFileStreamProperty_FileFormat && heard.order[heard.properties - 1] == kAudioFileStreamProperty_ReadyToProducePackets);
        STATUS(AudioFileStreamGetProperty(stream, kAudioFileStreamProperty_FileFormat, &size, &value), 0);
        CHECK(value == type);
        SInt64 start = 0, place = 0;
        size = 8;
        STATUS(AudioFileStreamGetProperty(stream, kAudioFileStreamProperty_DataOffset, &size, &start), 0);
        CHECK(start == offset);
        AudioFileStreamSeekFlags flags = 9;
        STATUS(AudioFileStreamSeek(stream, 3, &place, &flags), 0);
        CHECK(flags == 0 && place > 0);
        heard.packets = 0;
        STATUS(AudioFileStreamParseBytes(stream, (UInt32)(data.length - offset - place), (char *)data.bytes + offset + place, 0), 0);
        CHECK(heard.packets == count - 3);
        STATUS(AudioFileStreamGetPropertyInfo(stream, unknown, &size, NULL), kAudioFileStreamError_UnsupportedProperty);
        STATUS(AudioFileStreamClose(stream), 0);
    }
}

// MARK: - Components and units

static AudioComponentDescription kindOf(OSType type, OSType subtype) { return (AudioComponentDescription){type, subtype, kAudioUnitManufacturer_Apple, 0, 0}; }
static AudioUnit unitOf(OSType type, OSType subtype) {
    AudioComponentDescription description = kindOf(type, subtype);
    AudioUnit unit = NULL;
    STATUS(AudioComponentInstanceNew(AudioComponentFindNext(NULL, &description), &unit), 0);
    return unit;
}
enum { mixerType = 'aumx', converterType = 'aufc', input = kAudioUnitScope_Input, output = kAudioUnitScope_Output, global = kAudioUnitScope_Global };

/// What a source of sound does, and what it was asked for.
struct Source { int calls; UInt32 frames; double time, position; float value; OSStatus status; BOOL isSilent, isRamp; };
static OSStatus give(void *context, AudioUnitRenderActionFlags *flags, const AudioTimeStamp *time, UInt32 bus, UInt32 frames, AudioBufferList *list) {
    struct Source *source = context;
    source->calls++;
    source->frames = frames;
    source->time = time->mSampleTime;
    if (source->status) return source->status;
    for (UInt32 b = 0; b < list->mNumberBuffers; b++)
        for (UInt32 i = 0; i < frames; i++) ((float *)list->mBuffers[b].mData)[i] = source->isRamp ? source->position + i : b ? source->value / 2 : source->value;
    source->position += frames;
    if (source->isSilent) *flags |= kAudioUnitRenderAction_OutputIsSilence;
    return 0;
}
static OSStatus attach(AudioUnit unit, UInt32 bus, struct Source *source) {
    AURenderCallbackStruct callback = {source ? give : NULL, source};
    return AudioUnitSetProperty(unit, kAudioUnitProperty_SetRenderCallback, input, bus, &callback, sizeof callback);
}
static float left[8192], right[8192];
static double now = 100;
static AudioUnitRenderActionFlags lastFlags;
static OSStatus render(AudioUnit unit, UInt32 frames) {
    struct { UInt32 count; AudioBuffer buffers[2]; } list = {2, {{1, frames * 4, left}, {1, frames * 4, right}}};
    AudioTimeStamp time = {.mSampleTime = now, .mFlags = kAudioTimeStampSampleTimeValid};
    now += frames;
    lastFlags = 0;
    return AudioUnitRender(unit, &lastFlags, &time, 0, frames, (AudioBufferList *)&list);
}
/// The end of the sound after a change has settled.
#define HEARS(unit, l, r) do { for (int i = 0; i < 6; i++) STATUS(render(unit, 512), 0); \
    if (fabs(left[511] - (l)) < 2e-3 && fabs(right[511] - (r)) < 2e-3) passed++; else { failed++; printf("line %d: %g %g, not %g %g\n", __LINE__, left[511], right[511], (double)(l), (double)(r)); } } while (0)
#define SET(unit, id, scope, element, value) STATUS(AudioUnitSetParameter(unit, id, scope, element, value, 0), 0)

static void testComponents(void) {
    AudioComponentDescription mixers = {mixerType, 0, 'appl', 0, 0}, found, none = kindOf(mixerType, 'none');
    AudioComponent component = AudioComponentFindNext(NULL, &mixers);
    STATUS(AudioComponentGetDescription(component, &found), 0);
    CHECK(found.componentSubType == kAudioUnitSubType_SpatialMixer && found.componentFlags == 2 && found.componentFlagsMask == 0);
    AudioComponentGetDescription(AudioComponentFindNext(component, &mixers), &found);
    CHECK(found.componentSubType == '3dmx');
    CHECK(AudioComponentCount(&mixers) >= 5 && AudioComponentCount(&none) == 0 && AudioComponentFindNext(NULL, &none) == NULL);
    AudioComponentDescription one = kindOf(mixerType, kAudioUnitSubType_MultiChannelMixer);
    component = AudioComponentFindNext(NULL, &one);
    CFStringRef name = NULL;
    STATUS(AudioComponentCopyName(component, &name), 0);
    CHECK([CFBridgingRelease(name) isEqual:@"Apple: AUMultiChannelMixer"]);
    UInt32 version = 0;
    STATUS(AudioComponentGetVersion(component, &version), 0);
    CHECK(version == 0x10600);
    AudioUnit unit = unitOf(mixerType, kAudioUnitSubType_MultiChannelMixer);
    CHECK(AudioComponentInstanceGetComponent(unit) == component);
    CHECK(AudioComponentInstanceCanDo(unit, kAudioUnitRenderSelect) && !AudioComponentInstanceCanDo(unit, kMusicDeviceMIDIEventSelect) && !AudioComponentInstanceCanDo(unit, 513));
    STATUS(MusicDeviceMIDIEvent(unit, 0x90, 60, 100, 0), kAudio_UnimplementedError);
    STATUS(AudioOutputUnitStart(unit), kAudio_UnimplementedError);
    STATUS(AudioComponentInstanceDispose(unit), 0);
    STATUS(AudioComponentInstanceNew(NULL, &unit), -3000);
    STATUS(AudioComponentInstanceDispose(NULL), -50);
    STATUS(AudioUnitInitialize(NULL), -50);
    AudioComponentValidationResult result = 99;
    STATUS(AudioComponentValidate(component, NULL, &result), 0);
    CHECK(result == kAudioComponentValidationResult_Passed);
    dispatch_semaphore_t done = dispatch_semaphore_create(0);
    __block BOOL isMade = NO;
    AudioComponentInstantiate(component, 0, ^(AudioComponentInstance made, OSStatus status) {
        isMade = made && status == 0;
        AudioComponentInstanceDispose(made);
        dispatch_semaphore_signal(done);
    });
    CHECK(dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)) == 0 && isMade);
}

/// A unit of the program's own.
struct Own { AudioComponentPlugInInterface interface; int opened, closed; AudioComponentInstance instance; };
static struct Own *lastOwn;
static OSStatus ownOpen(void *own, AudioComponentInstance instance) { ((struct Own *)own)->opened++; ((struct Own *)own)->instance = instance; return 0; }
static OSStatus ownClose(void *own) { ((struct Own *)own)->closed++; return 0; }
static OSStatus ownInitialize(void *own) { return 7; }
static OSStatus ownNote(void *own, UInt32 status, UInt32 first, UInt32 second, UInt32 offset) { return status == 0x91 && first == 60 && second == 9 && offset == 3 ? 11 : 12; }
static OSStatus ownPrepare(void *own, MusicDeviceInstrumentID instrument) { return (OSStatus)instrument; }
static OSStatus ownCodecReset(void *own) { return ((struct Own *)own)->opened; }
static OSStatus ownIsKind(void *own, CFStringRef extension, UInt32 *result) { *result = CFEqual(extension, CFSTR("own")); return 0; }
static OSStatus ownParameter(void *own, AudioUnitParameterID id, AudioUnitScope scope, AudioUnitElement element, AudioUnitParameterValue *value) { *value = id + scope * 10 + element * 100; return 0; }
static AudioComponentMethod ownLookup(SInt16 selector) {
    switch (selector) {
        case kAudioUnitInitializeSelect: return (AudioComponentMethod)ownInitialize;
        case kAudioUnitGetParameterSelect: return (AudioComponentMethod)ownParameter;
        case kMusicDeviceMIDIEventSelect: return (AudioComponentMethod)ownNote;
        case 259: return (AudioComponentMethod)ownPrepare;
        default: return NULL;
    }
}
static AudioComponentMethod codecLookup(SInt16 selector) { return selector == kAudioCodecResetSelect ? (AudioComponentMethod)ownCodecReset : NULL; }
static AudioComponentMethod fileLookup(SInt16 selector) { return selector == kAudioFileExtensionIsThisFormatSelect ? (AudioComponentMethod)ownIsKind : NULL; }
static AudioComponentPlugInInterface *makeOwn(const AudioComponentDescription *description) {
    lastOwn = calloc(1, sizeof *lastOwn);
    AudioComponentMethod (*lookup)(SInt16) = description->componentType == kAudioEncoderComponentType ? codecLookup : description->componentType == 'afil' ? fileLookup : ownLookup;
    lastOwn->interface = (AudioComponentPlugInInterface){ownOpen, ownClose, lookup, NULL};
    return &lastOwn->interface;
}
static AudioComponentInstance registered(OSType type) {
    AudioComponentDescription description = {type, 'mine', 'test', 0, 0};
    AudioComponent component = AudioComponentRegister(&description, CFSTR("Test: Mine"), 5, makeOwn);
    CHECK(component && AudioComponentFindNext(NULL, &description) == component);
    AudioComponentInstance instance = NULL;
    STATUS(AudioComponentInstanceNew(component, &instance), 0);
    CHECK(lastOwn->opened == 1 && lastOwn->instance == instance);
    return instance;
}
static void testRegisteredComponents(void) {
    AudioUnit unit = registered(kAudioUnitType_MusicDevice);
    STATUS(AudioUnitInitialize(unit), 7);
    STATUS(AudioUnitUninitialize(unit), kAudio_UnimplementedError);
    AudioUnitParameterValue value = 0;
    STATUS(AudioUnitGetParameter(unit, 3, 1, 2, &value), 0);
    CHECK(value == 213);
    STATUS(MusicDeviceMIDIEvent(unit, 0x91, 60, 9, 3), 11);
    STATUS(MusicDeviceSysEx(unit, (const UInt8 *)"", 0), kAudio_UnimplementedError);
#if TARGET_OS_OSX
    STATUS(MusicDevicePrepareInstrument(unit, 33), 33);
#endif
    CHECK(AudioComponentInstanceCanDo(unit, 1) && !AudioComponentInstanceCanDo(unit, 2));
    STATUS(AudioComponentInstanceDispose(unit), 0);
    CHECK(lastOwn->closed == 1);

    AudioComponentDescription description = {kAudioUnitType_MusicDevice, 'mine', 'test', 0, 0};
    AudioComponent newer = AudioComponentRegister(&description, CFSTR("Test: Newer"), 9, makeOwn);
    CHECK(AudioComponentFindNext(NULL, &description) == newer && AudioComponentCount(&description) == 2);

    AudioCodec codec = registered(kAudioEncoderComponentType);
    STATUS(AudioCodecReset(codec), 1);
    STATUS(AudioCodecUninitialize(codec), kAudio_UnimplementedError);
    AudioComponentInstanceDispose(codec);
#if TARGET_OS_OSX
    AudioFileComponent file = registered('afil');
    UInt32 result = 9;
    STATUS(AudioFileComponentExtensionIsThisFormat(file, CFSTR("own"), &result), 0);
    CHECK(result == 1);
    STATUS(AudioFileComponentCloseFile(file), kAudio_UnimplementedError);
    AudioComponentInstanceDispose(file);
#endif
}

struct Note { int before, after; AudioUnitRenderActionFlags flags; };
static OSStatus noteRender(void *context, AudioUnitRenderActionFlags *flags, const AudioTimeStamp *time, UInt32 bus, UInt32 frames, AudioBufferList *list) {
    struct Note *note = context;
    if (*flags & kAudioUnitRenderAction_PreRender) note->before++;
    if (*flags & kAudioUnitRenderAction_PostRender) { note->after++; note->flags = *flags; }
    return 0;
}
static char changes[64];
static void changed(void *context, AudioUnit unit, AudioUnitPropertyID property, AudioUnitScope scope, AudioUnitElement element) {
    snprintf(changes + strlen(changes), sizeof changes - strlen(changes), "%s%u.%u.%u ", (char *)context, (unsigned)property, (unsigned)scope, (unsigned)element);
}
static UInt32 number(AudioUnit unit, AudioUnitPropertyID property, AudioUnitScope scope, AudioUnitElement element) {
    UInt32 value = 0xEEEE, size = 4;
    STATUS(AudioUnitGetProperty(unit, property, scope, element, &value, &size), 0);
    return value;
}
static AudioStreamBasicDescription formatOf(AudioUnit unit, AudioUnitScope scope, AudioUnitElement element) {
    AudioStreamBasicDescription format = {0};
    UInt32 size = sizeof format;
    STATUS(AudioUnitGetProperty(unit, kAudioUnitProperty_StreamFormat, scope, element, &format, &size), 0);
    return format;
}
static OSStatus setFormat(AudioUnit unit, AudioUnitScope scope, AudioUnitElement element, AudioStreamBasicDescription format) {
    return AudioUnitSetProperty(unit, kAudioUnitProperty_StreamFormat, scope, element, &format, sizeof format);
}
static void testUnits(void) {
    AudioUnit unit = unitOf(converterType, kAudioUnitSubType_AUConverter);
    struct Source source = {.value = 1};
    CHECK(formatOf(unit, input, 0).mFormatFlags == planar32 && formatOf(unit, output, 0).mSampleRate == 44100 && formatOf(unit, output, 0).mChannelsPerFrame == 2);
    UInt32 size = 0, value = 0;
    Boolean writable = 9;
    STATUS(AudioUnitGetPropertyInfo(unit, kAudioUnitProperty_StreamFormat, input, 0, &size, &writable), 0);
    CHECK(size == 40 && writable == 1);
    STATUS(AudioUnitGetPropertyInfo(unit, kAudioUnitProperty_Latency, global, 0, &size, &writable), 0);
    CHECK(size == 8 && writable == 0);
    STATUS(AudioUnitGetPropertyInfo(unit, 9999, global, 0, &size, &writable), kAudioUnitErr_InvalidProperty);
    STATUS(AudioUnitGetPropertyInfo(unit, kAudioUnitProperty_StreamFormat, 9, 0, &size, &writable), kAudioUnitErr_InvalidScope);
    STATUS(AudioUnitGetPropertyInfo(unit, kAudioUnitProperty_StreamFormat, input, 5, &size, &writable), kAudioUnitErr_InvalidElement);
    size = 0;
    STATUS(AudioUnitGetProperty(unit, kAudioUnitProperty_MaximumFramesPerSlice, global, 0, &value, &size), -50);
    CHECK(number(unit, kAudioUnitProperty_MaximumFramesPerSlice, global, 0) == 1156 && number(unit, kAudioUnitProperty_ElementCount, input, 0) == 1);
    size = sizeof source;
    AURenderCallbackStruct none = {0};
    STATUS(AudioUnitGetProperty(unit, kAudioUnitProperty_SetRenderCallback, input, 0, &none, &size), kAudioUnitErr_InvalidProperty);
    STATUS(AudioUnitSetProperty(unit, kAudioUnitProperty_SetRenderCallback, input, 0, &none, 3), kAudioUnitErr_InvalidPropertyValue);
    STATUS(attach(unit, 99, &source), kAudioUnitErr_InvalidElement);

    STATUS(render(unit, 512), kAudioUnitErr_Uninitialized);
    STATUS(AudioUnitInitialize(unit), 0);
    STATUS(AudioUnitInitialize(unit), 0);
    STATUS(render(unit, 512), kAudioUnitErr_NoConnection);
    // The first thing that went wrong is remembered until somebody asks.
    CHECK((OSStatus)number(unit, kAudioUnitProperty_LastRenderError, global, 0) == kAudioUnitErr_Uninitialized && number(unit, kAudioUnitProperty_LastRenderError, global, 0) == 0);
    STATUS(attach(unit, 0, &source), 0);
    struct Note note = {0};
    STATUS(AudioUnitAddRenderNotify(unit, noteRender, &note), 0);
    STATUS(render(unit, 512), 0);
    CHECK(source.calls == 1 && source.frames == 512 && left[0] == 1 && right[511] == 0.5 && lastFlags == 0);
    CHECK(note.before == 1 && note.after == 1 && note.flags == kAudioUnitRenderAction_PostRender);
    // A converter asks again for a moment that it had before.
    now -= 512;
    memset(left, 0, sizeof left);
    STATUS(render(unit, 512), 0);
    CHECK(source.calls == 2 && left[0] == 1);
    STATUS(render(unit, 8000), kAudioUnitErr_TooManyFramesToProcess);
    CHECK(note.before == 2 && note.after == 3 && note.flags == (kAudioUnitRenderAction_PostRender | kAudioUnitRenderAction_PostRenderError));
    STATUS(AudioUnitRemoveRenderNotify(unit, noteRender, &note), 0);
    source.status = -77;
    STATUS(render(unit, 512), -77);
    CHECK(note.after == 3);
    source.status = 0;

    struct { UInt32 count; AudioBuffer buffers[2]; } list = {2, {{1, 0, NULL}, {1, 0, NULL}}};
    AudioTimeStamp time = {.mSampleTime = now += 512, .mFlags = kAudioTimeStampSampleTimeValid};
    STATUS(AudioUnitRender(unit, NULL, &time, 0, 256, (AudioBufferList *)&list), 0);
    CHECK(list.buffers[0].mData && list.buffers[1].mData && ((float *)list.buffers[1].mData)[255] == 0.5);
    list.count = 1;
    time.mSampleTime = now += 512;
    STATUS(AudioUnitRender(unit, NULL, &time, 0, 256, (AudioBufferList *)&list), -50);
    STATUS(AudioUnitRender(unit, NULL, &time, 1, 256, (AudioBufferList *)&list), kAudioUnitErr_InvalidElement);
    STATUS(AudioUnitGetParameter(unit, 77, global, 0, &(float){0}), kAudioUnitErr_InvalidParameter);
    STATUS(AudioUnitReset(unit, global, 0), 0);
    STATUS(AudioUnitUninitialize(unit), 0);

    // Listeners hear of what became another, in the order they came.
    AudioUnitAddPropertyListener(unit, kAudioUnitProperty_StreamFormat, changed, "a");
    AudioUnitAddPropertyListener(unit, kAudioUnitProperty_MaximumFramesPerSlice, changed, "b");
    AudioUnitAddPropertyListener(unit, kAudioUnitProperty_StreamFormat, changed, "c");
    AudioStreamBasicDescription slow = pcm(22050, 1, 16, packed16);
    STATUS(setFormat(unit, input, 0, slow), 0);
    STATUS(setFormat(unit, input, 0, slow), 0);
    CHECK(strcmp(changes, "a8.1.0 c8.1.0 ") == 0);
    changes[0] = 0;
    STATUS(AudioUnitRemovePropertyListenerWithUserData(unit, kAudioUnitProperty_StreamFormat, changed, "a"), 0);
    STATUS(AudioUnitRemovePropertyListenerWithUserData(unit, kAudioUnitProperty_StreamFormat, changed, "a"), 0);
    UInt32 frames = 2000;
    STATUS(AudioUnitSetProperty(unit, kAudioUnitProperty_MaximumFramesPerSlice, global, 0, &frames, 4), 0);
    CHECK(strcmp(changes, "b14.0.0 ") == 0);
    changes[0] = 0;

    // A connection brings its source's format along.
    AudioUnit mixer = unitOf(mixerType, kAudioUnitSubType_MultiChannelMixer);
    AudioUnitConnection connection = {mixer, 0, 0};
    STATUS(AudioUnitSetProperty(unit, kAudioUnitProperty_MakeConnection, input, 0, &connection, sizeof connection), 0);
    CHECK(formatOf(unit, input, 0).mChannelsPerFrame == 2 && strcmp(changes, "c8.1.0 ") == 0);
    connection.sourceOutputNumber = 5;
    STATUS(AudioUnitSetProperty(unit, kAudioUnitProperty_MakeConnection, input, 0, &connection, sizeof connection), kAudioUnitErr_InvalidElement);
    connection = (AudioUnitConnection){mixer, 0, 9};
    STATUS(AudioUnitSetProperty(unit, kAudioUnitProperty_MakeConnection, input, 0, &connection, sizeof connection), kAudioUnitErr_InvalidElement);
    SET(mixer, kMultiChannelMixerParam_Volume, input, 0, 0.5);
    SET(mixer, kMultiChannelMixerParam_Volume, output, 0, 1);
    source.value = 1;
    STATUS(attach(mixer, 0, &source), 0);
    STATUS(AudioUnitInitialize(mixer), 0);
    STATUS(AudioUnitInitialize(unit), 0);
    HEARS(unit, 0.5, 0.25);
    connection = (AudioUnitConnection){NULL, 0, 0};
    STATUS(AudioUnitSetProperty(unit, kAudioUnitProperty_MakeConnection, input, 0, &connection, sizeof connection), 0);
    STATUS(render(unit, 512), kAudioUnitErr_NoConnection);
    AudioComponentInstanceDispose(unit);
    AudioComponentInstanceDispose(mixer);
}

static void testMixers(void) {
    AudioUnit unit = unitOf(mixerType, kAudioUnitSubType_MultiChannelMixer);
    struct Source source = {.value = 1}, second = {.value = 1};
    float value = 9;
    CHECK(number(unit, kAudioUnitProperty_ElementCount, input, 0) == 8 && number(unit, kAudioUnitProperty_ElementCount, output, 0) == 1);
    UInt32 count = 2;
    STATUS(AudioUnitSetProperty(unit, kAudioUnitProperty_ElementCount, output, 0, &count, 4), kAudioUnitErr_PropertyNotWritable);
    STATUS(AudioUnitSetProperty(unit, kAudioUnitProperty_ElementCount, input, 0, &count, 4), 0);
    CHECK(number(unit, kAudioUnitProperty_ElementCount, input, 0) == 8);
    count = 9;
    STATUS(AudioUnitSetProperty(unit, kAudioUnitProperty_ElementCount, input, 0, &count, 4), 0);
    CHECK(number(unit, kAudioUnitProperty_ElementCount, input, 0) == 9);
    STATUS(attach(unit, 9, &source), kAudioUnitErr_InvalidElement);
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
    STATUS(AudioUnitGetParameter(unit, kMultiChannelMixerParam_Volume, input, 0, &value), 0);
    CHECK(value == 0);
#endif
    STATUS(AudioUnitGetParameter(unit, kMultiChannelMixerParam_Enable, input, 0, &value), 0);
    CHECK(value == 1);
    AudioUnitParameterID ids[16];
    UInt32 size = sizeof ids;
    STATUS(AudioUnitGetProperty(unit, kAudioUnitProperty_ParameterList, output, 0, ids, &size), 0);
    CHECK(size >= 8 && ids[0] == kMultiChannelMixerParam_Volume && ids[1] == kMultiChannelMixerParam_Pan);
    AudioUnitParameterInfo info;
    size = sizeof info;
    STATUS(AudioUnitGetProperty(unit, kAudioUnitProperty_ParameterInfo, input, kMultiChannelMixerParam_Volume, &info, &size), 0);
    CHECK(info.unit == kAudioUnitParameterUnit_LinearGain && info.minValue == 0 && info.maxValue == 1 && info.flags == 0xca000000 && strcmp(info.name, "Gain") == 0);

    STATUS(attach(unit, 0, &source), 0);
    STATUS(AudioUnitInitialize(unit), 0);
    SET(unit, kMultiChannelMixerParam_Volume, output, 0, 1);
    SET(unit, kMultiChannelMixerParam_Volume, input, 0, 0);
    HEARS(unit, 0, 0);
    CHECK(lastFlags & kAudioUnitRenderAction_OutputIsSilence);
    SET(unit, kMultiChannelMixerParam_Volume, input, 0, 1);
    HEARS(unit, 1, 0.5);
    CHECK(lastFlags == 0);
    // The same moment again doesn't ask the source again, so that several units can share a mixer.
    source.calls = 0;
    now -= 512;
    STATUS(render(unit, 512), 0);
    CHECK(source.calls == 0);
    for (int i = 0; i <= 8; i++) {
        float pan = i / 4.0 - 1;
        SET(unit, kMultiChannelMixerParam_Pan, input, 0, pan);
        HEARS(unit, pan > 0 ? 1 - pan : 1, pan < 0 ? (1 + pan) / 2 : 0.5);
    }
    SET(unit, kMultiChannelMixerParam_Pan, input, 0, 0);
    SET(unit, kMultiChannelMixerParam_Pan, output, 0, 1);
    HEARS(unit, 0, 0.5);
    SET(unit, kMultiChannelMixerParam_Pan, output, 0, 0);
    SET(unit, kMultiChannelMixerParam_Volume, output, 0, 0.25);
    HEARS(unit, 0.25, 0.125);
    SET(unit, kMultiChannelMixerParam_Volume, output, 0, 1);
    SET(unit, kMultiChannelMixerParam_Volume, input, 1, 0.5);
    STATUS(attach(unit, 1, &second), 0);
    HEARS(unit, 1.5, 0.75);
    second.status = -77;
    HEARS(unit, 1, 0.5);
    STATUS(attach(unit, 1, NULL), 0);
    source.calls = 0;
    SET(unit, kMultiChannelMixerParam_Enable, input, 0, 0);
    HEARS(unit, 0, 0);
    CHECK(source.calls == 6);
    SET(unit, kMultiChannelMixerParam_Enable, input, 0, 1);
    source.isSilent = YES;
    HEARS(unit, 0, 0);
    source.isSilent = NO;
    STATUS(setFormat(unit, output, 0, pcm(48000, 2, 32, planar32)), kAudioUnitErr_PropertyNotWritable);

    // Another speed and one channel, which is heard on both sides.
    STATUS(setFormat(unit, input, 0, pcm(22050, 1, 32, planar32)), 0);
    AudioUnitReset(unit, global, 0);
    HEARS(unit, 1, 1);
    CHECK(source.frames >= 250 && source.frames <= 262);
    STATUS(AudioUnitUninitialize(unit), 0);
    STATUS(setFormat(unit, output, 0, coded(44100, 2, kAudioFormatMPEG4AAC)), kAudioUnitErr_FormatNotSupported);
    AudioComponentInstanceDispose(unit);

    unit = unitOf(mixerType, 'smxr');
    STATUS(attach(unit, 0, &source), 0);
    STATUS(AudioUnitInitialize(unit), 0);
    HEARS(unit, 1, 0.5);
    for (int i = 0; i < 4; i++) {
        SET(unit, 0, input, 0, i / 4.0);
        HEARS(unit, pow(i / 4.0, 3), pow(i / 4.0, 3) / 2);
    }
    SET(unit, 0, input, 0, 1);
    float pans[][3] = {{0, 1.5, 0}, {0.125, 1.43301, 0.25}, {0.25, 1.35356, 0.35355}, {0.5, 1, 0.5}, {0.625, 0.86603, 1}, {0.75, 0.70711, 1.2071}, {1, 0, 1.5}};
    for (int i = 0; i < 7; i++) {
        SET(unit, 1, input, 0, pans[i][0]);
        HEARS(unit, pans[i][1], pans[i][2]);
    }
    STATUS(setFormat(unit, input, 0, pcm(44100, 1, 32, planar32)), 0);
    SET(unit, 1, input, 0, 0.25);
    HEARS(unit, 0.86603, 0.5);
    AudioComponentInstanceDispose(unit);

    unit = unitOf(mixerType, kAudioUnitSubType_MatrixMixer);
    STATUS(attach(unit, 0, &source), 0);
    STATUS(AudioUnitInitialize(unit), 0);
    SET(unit, kMatrixMixerParam_Volume, global, 0xffffffff, 1);
    for (UInt32 i = 0; i < 2; i++) {
        SET(unit, kMatrixMixerParam_Volume, input, i, 1);
        SET(unit, kMatrixMixerParam_Volume, output, i, 1);
    }
    HEARS(unit, 0, 0);
    SET(unit, kMatrixMixerParam_Volume, global, 0 << 16 | 1, 0.5);
    SET(unit, kMatrixMixerParam_Volume, global, 1 << 16 | 0, 1);
    HEARS(unit, 0.5, 0.5);
    AudioComponentInstanceDispose(unit);

    unit = unitOf(mixerType, kAudioUnitSubType_SpatialMixer);
    CHECK(formatOf(unit, input, 0).mChannelsPerFrame == 1 && number(unit, kAudioUnitProperty_MaximumFramesPerSlice, global, 0) == 4096);
    STATUS(attach(unit, 0, &source), 0);
    STATUS(AudioUnitInitialize(unit), 0);
    HEARS(unit, 0.70711, 0.70711);
    SET(unit, k3DMixerParam_Distance, input, 0, 1);
    float azimuths[][3] = {{-135, 1, 0}, {-45, 1, 0}, {0, 0.70711, 0.70711}, {30, 0.25882, 0.96593}, {45, 0, 1}, {90, 0, 1}, {180, 0.70711, 0.70711}};
    for (int i = 0; i < 7; i++) {
        SET(unit, k3DMixerParam_Azimuth, input, 0, azimuths[i][0]);
        HEARS(unit, azimuths[i][1], azimuths[i][2]);
    }
    SET(unit, k3DMixerParam_Distance, input, 0, 4.5);
    HEARS(unit, 0.15713, 0.15713);
    SET(unit, k3DMixerParam_Distance, input, 0, 0);
    SET(unit, k3DMixerParam_Gain, input, 0, -6);
    HEARS(unit, 0.35439, 0.35439);
    SET(unit, kSpatialMixerParam_Enable, input, 0, 0);
    HEARS(unit, 0, 0);
    STATUS(AudioUnitSetParameter(unit, 77, input, 0, 1, 0), kAudioUnitErr_InvalidParameter);
    AudioComponentInstanceDispose(unit);

    unit = unitOf(converterType, kAudioUnitSubType_Varispeed);
    source.isRamp = YES;
    source.position = 0;
    STATUS(attach(unit, 0, &source), 0);
    STATUS(AudioUnitInitialize(unit), 0);
    SET(unit, kVarispeedParam_PlaybackRate, global, 0, 2);
    STATUS(AudioUnitGetParameter(unit, kVarispeedParam_PlaybackCents, global, 0, &value), 0);
    CHECK(fabsf(value - 1200) < 0.01);
    for (int i = 0; i < 3; i++) STATUS(render(unit, 512), 0);
    CHECK(source.frames == 1024 && fabsf(left[300] - left[299] - 2) < 0.05);
    SET(unit, kVarispeedParam_PlaybackCents, global, 0, -1200);
    STATUS(AudioUnitGetParameter(unit, kVarispeedParam_PlaybackRate, global, 0, &value), 0);
    CHECK(fabsf(value - 0.5) < 1e-4);
    STATUS(setFormat(unit, input, 0, pcm(22050, 2, 32, planar32)), kAudioUnitErr_PropertyNotWritable);
    AudioComponentInstanceDispose(unit);
}

static dispatch_queue_t eventQueue;
static NSMutableString *events;
static NSString *toldEvents(void) {
    usleep(150000);
    __block NSString *copy;
    dispatch_sync(eventQueue, ^{ copy = events.copy; [events setString:@""]; });
    return copy;
}
static void heardParameter(void *context, void *object, const AudioUnitParameter *parameter, AudioUnitParameterValue value) {
    [events appendFormat:@"%p %u %.1f;", object, (unsigned)parameter->mElement, value];
}
static void testListeners(void) {
    eventQueue = dispatch_queue_create("events", NULL);
    events = NSMutableString.string;
    AudioUnit unit = unitOf(mixerType, kAudioUnitSubType_MultiChannelMixer);
    AUEventListenerRef listener = NULL;
    STATUS(AUEventListenerCreateWithDispatchQueue(&listener, 0.03, 0.01, eventQueue, ^(void *object, const AudioUnitEvent *event, UInt64 time, AudioUnitParameterValue value) {
        [events appendFormat:@"%p %u.%u.%u.%u %.1f%s;", object, (unsigned)event->mEventType, (unsigned)event->mArgument.mParameter.mParameterID,
            (unsigned)event->mArgument.mParameter.mScope, (unsigned)event->mArgument.mParameter.mElement, value, time ? "" : " never"];
    }), 0);
    void *me = (void *)7, *other = (void *)8;
    AudioUnitEvent event = {.mEventType = kAudioUnitEvent_ParameterValueChange, .mArgument.mParameter = {unit, kMultiChannelMixerParam_Volume, input, 0}};
    AudioUnitParameter *volume = &event.mArgument.mParameter;
    STATUS(AUEventListenerAddEventType(listener, me, &event), 0);
    STATUS(AUEventListenerAddEventType(listener, me, &event), -50);
    SET(unit, kMultiChannelMixerParam_Volume, input, 0, 0.3);
    CHECK([toldEvents() isEqual:@""]);
    for (int i = 0; i < 5; i++) STATUS(AUParameterSet(NULL, NULL, volume, i / 10.0, 0), 0);
    CHECK([toldEvents() isEqual:@"0x7 0.0.1.0 0.4;"]);
    STATUS(AUParameterSet(listener, me, volume, 0.9, 0), 0);
    CHECK([toldEvents() isEqual:@""]);
    STATUS(AUParameterSet(listener, other, volume, 0.8, 0), 0);
    CHECK([toldEvents() isEqual:@"0x7 0.0.1.0 0.8;"]);
    AudioUnitParameter any = {unit, kAUParameterListener_AnyParameter, 0, 0};
    STATUS(AUParameterListenerNotify(NULL, NULL, &any), 0);
    CHECK([toldEvents() isEqual:@"0x7 0.0.1.0 0.8;"]);
    AudioUnitEvent format = {.mEventType = kAudioUnitEvent_PropertyChange, .mArgument.mProperty = {unit, kAudioUnitProperty_StreamFormat, input, 0}};
    STATUS(AUEventListenerAddEventType(listener, other, &format), 0);
    STATUS(setFormat(unit, input, 0, pcm(11025, 1, 32, planar32)), 0);
    CHECK([toldEvents() isEqual:@"0x8 3.8.1.0 0.0;"]);
    STATUS(AUEventListenerRemoveEventType(listener, me, &event), 0);
    STATUS(AUEventListenerRemoveEventType(listener, me, &event), -50);
    STATUS(AUParameterSet(NULL, NULL, volume, 0.5, 0), 0);
    CHECK([toldEvents() isEqual:@""]);
    STATUS(AUListenerDispose(listener), 0);

    // On a run loop.
    STATUS(AUListenerCreate(heardParameter, &event, NULL, NULL, 0.02, &listener), 0);
    STATUS(AUListenerAddParameter(listener, me, volume), 0);
    STATUS(AUParameterSet(NULL, NULL, volume, 0.7, 0), 0);
    CHECK(events.length == 0);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.2, false);
    CHECK([toldEvents() isEqual:@"0x7 0 0.7;"]);
    STATUS(AUListenerDispose(listener), 0);

    AudioUnit speed = unitOf(converterType, kAudioUnitSubType_Varispeed);
    AudioUnitParameter rate = {speed, kVarispeedParam_PlaybackRate, global, 0}, cents = {speed, kVarispeedParam_PlaybackCents, global, 0};
    CHECK(fabsf(AUParameterValueFromLinear(0.5, &rate) - 1) < 1e-5 && fabsf(AUParameterValueFromLinear(0.25, &rate) - 0.5) < 1e-5 && fabsf(AUParameterValueToLinear(0.5, &rate) - 0.25) < 1e-5);
    CHECK(AUParameterValueFromLinear(0.25, &cents) == -1200 && AUParameterValueToLinear(-1200, &cents) == 0.25);
    char text[64];
    const char *short1[] = {"0", "0.1", "0.12", "0.123", "0.1235"}, *long1[] = {"123", "123.5", "123.46", "123.456", "123.4560"};
    for (int digits = 1; digits <= 5; digits++) {
        CHECK(strcmp(AUParameterFormatValue(0.123456, volume, text, digits), short1[digits - 1]) == 0);
        CHECK(strcmp(AUParameterFormatValue(123.456, volume, text, digits), long1[digits - 1]) == 0);
    }
    CHECK(strcmp(AUParameterFormatValue(-1200, &cents, text, 3), "-1200") == 0);

    AudioUnitParameterEvent scheduled = {input, 0, kMultiChannelMixerParam_Volume, kParameterEvent_Immediate};
    scheduled.eventValues.immediate.value = 0.25;
    struct Source source = {.value = 1};
    STATUS(attach(unit, 0, &source), 0);
    STATUS(AudioUnitInitialize(unit), 0);
    STATUS(AudioUnitScheduleParameters(unit, &scheduled, 1), 0);
    STATUS(render(unit, 512), 0);
    float value = 0;
    STATUS(AudioUnitGetParameter(unit, kMultiChannelMixerParam_Volume, input, 0, &value), 0);
    CHECK(value == 0.25);
    AudioComponentInstanceDispose(speed);
    AudioComponentInstanceDispose(unit);
}

static int stateOf(AUGraph graph) {
    Boolean isOpen = 9, isInitialized = 9, isRunning = 9;
    STATUS(AUGraphIsOpen(graph, &isOpen), 0);
    STATUS(AUGraphIsInitialized(graph, &isInitialized), 0);
    STATUS(AUGraphIsRunning(graph, &isRunning), 0);
    return isOpen + isInitialized * 10 + isRunning * 100;
}
static void testGraphs(void) {
    AUGraph graph = NULL;
    STATUS(NewAUGraph(NULL), -50);
    STATUS(NewAUGraph(&graph), 0);
    AudioComponentDescription mixing = kindOf(mixerType, kAudioUnitSubType_MultiChannelMixer), speed = kindOf(converterType, kAudioUnitSubType_Varispeed),
        generic = kindOf(kAudioUnitType_Output, kAudioUnitSubType_GenericOutput), none = kindOf(mixerType, 'none'), found;
    AUNode mixer = 0, vari = 0, last = 0, node = 0;
    STATUS(AUGraphAddNode(graph, &mixing, &mixer), 0);
    STATUS(AUGraphAddNode(graph, &speed, &vari), 0);
    STATUS(AUGraphAddNode(graph, &generic, &last), 0);
    CHECK(mixer == 1 && vari == 2 && last == 3);
    STATUS(AUGraphAddNode(graph, &generic, &node), kAUGraphErr_OutputNodeErr);
    AudioUnit unit = (AudioUnit)1;
    STATUS(AUGraphNodeInfo(graph, mixer, &found, &unit), 0);
    CHECK(unit == NULL && found.componentSubType == mixing.componentSubType);
    struct Source source = {.value = 1};
    AURenderCallbackStruct callback = {give, &source};
    STATUS(AUGraphSetNodeInputCallback(graph, vari, 0, &callback), 0);
    STATUS(AUGraphSetNodeInputCallback(graph, vari, 0, &callback), kAUGraphErr_InvalidConnection);
    STATUS(AUGraphConnectNodeInput(graph, vari, 0, mixer, 0), 0);
    STATUS(AUGraphConnectNodeInput(graph, vari, 0, mixer, 0), kAUGraphErr_InvalidConnection);
    STATUS(AUGraphConnectNodeInput(graph, vari, 0, mixer, 1), kAUGraphErr_InvalidConnection);
    STATUS(AUGraphConnectNodeInput(graph, mixer, 0, vari, 0), kAUGraphErr_InvalidConnection);
    if (isOurs) STATUS(AUGraphConnectNodeInput(graph, last, 0, last, 0), kAUGraphErr_InvalidConnection);
    STATUS(AUGraphConnectNodeInput(graph, mixer, 0, last, 0), 0);
    CHECK(stateOf(graph) == 0);
    STATUS(AUGraphInitialize(graph), -50);
    STATUS(AUGraphStart(graph), kAUGraphErr_CannotDoInCurrentContext);
    STATUS(AUGraphOpen(graph), 0);
    STATUS(AUGraphOpen(graph), 0);
    CHECK(stateOf(graph) == 1);
    STATUS(AUGraphStart(graph), kAUGraphErr_CannotDoInCurrentContext);

    UInt32 count = 0;
    STATUS(AUGraphGetNumberOfInteractions(graph, &count), 0);
    CHECK(count == 3);
    AUNodeInteraction interactions[4];
    STATUS(AUGraphGetInteractionInfo(graph, 0, interactions), 0);
    CHECK(interactions[0].nodeInteractionType == kAUNodeInteraction_Connection && interactions[0].nodeInteraction.connection.sourceNode == vari
          && interactions[0].nodeInteraction.connection.destNode == mixer);
    // The callbacks come after the connections.
    STATUS(AUGraphGetInteractionInfo(graph, 2, interactions), 0);
    CHECK(interactions[0].nodeInteractionType == kAUNodeInteraction_InputCallback && interactions[0].nodeInteraction.inputCallback.destNode == vari
          && interactions[0].nodeInteraction.inputCallback.cback.inputProcRefCon == &source);
    STATUS(AUGraphGetInteractionInfo(graph, 9, interactions), -50);
    STATUS(AUGraphCountNodeInteractions(graph, mixer, &count), 0);
    CHECK(count == 2);
    count = 1;
    STATUS(AUGraphGetNodeInteractions(graph, mixer, &count, interactions), 0);
    CHECK(count == 1);

    STATUS(AUGraphInitialize(graph), 0);
    CHECK(stateOf(graph) == 11);
    AudioUnit mixes = NULL, plays = NULL;
    STATUS(AUGraphNodeInfo(graph, mixer, NULL, &mixes), 0);
    STATUS(AUGraphNodeInfo(graph, last, NULL, &plays), 0);
    SET(mixes, kMultiChannelMixerParam_Volume, input, 0, 0.5);
    SET(mixes, kMultiChannelMixerParam_Volume, output, 0, 1);
    HEARS(plays, 0.5, 0.25);
    // It has to be stopped as often as it was started.
    STATUS(AUGraphStart(graph), 0);
    STATUS(AUGraphStart(graph), 0);
    STATUS(AUGraphStop(graph), 0);
    CHECK(stateOf(graph) == 111);
    STATUS(AUGraphStop(graph), 0);
    CHECK(stateOf(graph) == 11);
    STATUS(AUGraphStop(graph), 0);
    float load = 9;
    STATUS(AUGraphGetCPULoad(graph, &load), 0);
    CHECK(load >= 0 && load < 1);
    STATUS(AUGraphGetMaxCPULoad(graph, &load), 0);

    STATUS(AUGraphDisconnectNodeInput(graph, mixer, 7), kAUGraphErr_NodeNotFound);
    STATUS(AUGraphDisconnectNodeInput(graph, mixer, 0), 0);
    Boolean isUpdated = 9;
    STATUS(AUGraphUpdate(graph, &isUpdated), 0);
    CHECK(isUpdated == 1);
    HEARS(plays, 0, 0);
    STATUS(AUGraphGetNodeCount(graph, &count), 0);
    CHECK(count == 3);
    STATUS(AUGraphGetIndNode(graph, 1, &node), 0);
    CHECK(node == vari);
    STATUS(AUGraphGetIndNode(graph, 99, &node), kAUGraphErr_NodeNotFound);
    STATUS(AUGraphRemoveNode(graph, vari), 0);
    STATUS(AUGraphRemoveNode(graph, vari), -50);
#if TARGET_OS_OSX
    AUNode part = 0;
    AUGraph within = NULL;
    Boolean isPart = 9;
    STATUS(AUGraphNewNodeSubGraph(graph, &part), 0);
    STATUS(AUGraphGetNodeInfoSubGraph(graph, part, &within), 0);
    STATUS(AUGraphIsNodeSubGraph(graph, part, &isPart), 0);
    CHECK(within && isPart == 1);
    STATUS(AUGraphGetNodeInfoSubGraph(graph, mixer, &within), -50);
    STATUS(AUGraphNodeInfo(graph, part, &found, &unit), -50);
#endif
    STATUS(AUGraphClearConnections(graph), 0);
    STATUS(AUGraphUninitialize(graph), 0);
    STATUS(AUGraphClose(graph), 0);
    CHECK(stateOf(graph) == 0);
    STATUS(AUGraphNodeInfo(graph, last, NULL, &unit), 0);
    CHECK(unit == NULL);
    STATUS(DisposeAUGraph(graph), 0);

    STATUS(NewAUGraph(&graph), 0);
    STATUS(AUGraphOpen(graph), 0);
    STATUS(AUGraphInitialize(graph), 0);
    STATUS(AUGraphStart(graph), kAUGraphErr_NodeNotFound);
    STATUS(DisposeAUGraph(graph), 0);
    STATUS(NewAUGraph(&graph), 0);
    STATUS(AUGraphAddNode(graph, &none, &node), 0);
    STATUS(AUGraphOpen(graph), -2005);
    STATUS(DisposeAUGraph(graph), 0);
    // A node that there isn't is only missed when the graph is initialized.
    STATUS(NewAUGraph(&graph), 0);
    STATUS(AUGraphAddNode(graph, &mixing, &mixer), 0);
    STATUS(AUGraphConnectNodeInput(graph, 99, 0, mixer, 0), 0);
    STATUS(AUGraphOpen(graph), 0);
    STATUS(AUGraphInitialize(graph), kAUGraphErr_NodeNotFound);
    STATUS(DisposeAUGraph(graph), 0);
}

// A run loop without anything to wait for comes back at once.
static void waitFor(_Atomic int *value, int wanted) {
    for (int i = 0; i < 200 && *value < wanted; i++) if (CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.01, false) == kCFRunLoopRunFinished) usleep(10000);
}
struct Played { _Atomic int count; int isAgain; AudioQueueBufferRef last; UInt32 running; _Atomic int told; };
static void played(void *context, AudioQueueRef queue, AudioQueueBufferRef buffer) {
    struct Played *state = context;
    state->count++;
    state->last = buffer;
    if (state->isAgain) STATUS(AudioQueueEnqueueBuffer(queue, buffer, 0, NULL), 0);
}
static void toldRunning(void *context, AudioQueueRef queue, AudioQueuePropertyID property) {
    struct Played *state = context;
    UInt32 size = 4;
    state->told++;
    STATUS(AudioQueueGetProperty(queue, property, &state->running, &size), 0);
}
static AudioStreamBasicDescription shorts = {44100, kAudioFormatLinearPCM, kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked, 4, 1, 4, 2, 16};
static AudioStreamBasicDescription floats = {44100, kAudioFormatLinearPCM, kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked, 8, 1, 8, 2, 32};
/// A buffer of frames that count up, or that are all the same.
static AudioQueueBufferRef filled(AudioQueueRef queue, int frames, int left, int right, int step) {
    AudioQueueBufferRef buffer = NULL;
    STATUS(AudioQueueAllocateBuffer(queue, frames * 4, &buffer), 0);
    for (int i = 0; i < frames; i++) {
        ((SInt16 *)buffer->mAudioData)[2 * i] = left + i * step;
        ((SInt16 *)buffer->mAudioData)[2 * i + 1] = right + i * step;
    }
    buffer->mAudioDataByteSize = frames * 4;
    return buffer;
}
static double renderedAt;
/// The value of a frame after some were rendered, times 32768. The size says how many there were.
static float *renderQueue(AudioQueueRef queue, AudioQueueBufferRef into, UInt32 frames, UInt32 expected) {
    AudioTimeStamp time = {.mSampleTime = renderedAt, .mFlags = kAudioTimeStampSampleTimeValid};
    STATUS(AudioQueueOfflineRender(queue, &time, into, frames), 0);
    CHECK(into->mAudioDataByteSize == expected * 8);
    renderedAt += frames;
    return into->mAudioData;
}
#define NEAR(value, wanted) do { double seen = (value); CHECK(fabs(seen - (wanted)) < 0.002); if (fabs(seen - (wanted)) >= 0.002) printf("  %g, not %g\n", seen, (double)(wanted)); } while (0)

static void testQueueProperties(void) {
    AudioQueueRef queue = NULL, other = NULL;
    struct Played state = {0};
    STATUS(AudioQueueNewOutput(NULL, played, NULL, NULL, NULL, 0, &queue), -50);
    STATUS(AudioQueueNewOutput(&shorts, played, NULL, NULL, NULL, 0, NULL), -50);
    AudioStreamBasicDescription unknown = {44100, 'zzzz', 0, 0, 0, 0, 2, 0};
    STATUS(AudioQueueNewOutput(&unknown, played, NULL, NULL, NULL, 0, &queue), kAudioFormatUnsupportedDataFormatError);
    STATUS(AudioQueueNewOutput(&shorts, played, &state, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode, 0, &queue), 0);

    UInt32 size = 0, word = 9;
    struct { UInt32 property, size; OSStatus status; } sizes[] = {
        {kAudioQueueProperty_IsRunning, 4}, {kAudioQueueDeviceProperty_SampleRate, 8}, {kAudioQueueDeviceProperty_NumberChannels, 4},
        {kAudioQueueProperty_StreamDescription, 40}, {kAudioQueueProperty_EnableLevelMetering, 4}, {kAudioQueueProperty_CurrentLevelMeter, 16},
        {kAudioQueueProperty_CurrentLevelMeterDB, 16}, {kAudioQueueProperty_DecodeBufferSizeFrames, 4}, {kAudioQueueProperty_ConverterError, 4},
        {kAudioQueueProperty_EnableTimePitch, 4}, {kAudioQueueProperty_TimePitchAlgorithm, 4}, {kAudioQueueProperty_MagicCookie, 0, kAudioQueueErr_InvalidProperty},
        {kAudioQueueProperty_ChannelLayout, 0, kAudioQueueErr_InvalidProperty}, {kAudioQueueProperty_MaximumOutputPacketSize, 0, kAudioQueueErr_InvalidProperty},
        {'zzzz', 0, kAudioQueueErr_InvalidProperty}};
    for (size_t i = 0; i < sizeof sizes / sizeof *sizes; i++) {
        size = 0;
        STATUS(AudioQueueGetPropertySize(queue, sizes[i].property, &size), sizes[i].status);
        CHECK(size == sizes[i].size);
    }
    size = 8;
    STATUS(AudioQueueGetProperty(queue, kAudioQueueProperty_IsRunning, &(Float64){0}, &size), kAudioQueueErr_InvalidPropertySize);
    size = 4;
    STATUS(AudioQueueGetProperty(queue, kAudioQueueProperty_IsRunning, &word, &size), 0);
    CHECK(word == 0);
    AudioStreamBasicDescription found = {0};
    size = 40;
    STATUS(AudioQueueGetProperty(queue, kAudioQueueProperty_StreamDescription, &found, &size), 0);
    CHECK(memcmp(&found, &shorts, 40) == 0);
    AudioQueueLevelMeterState levels[2];
    size = 16;
    STATUS(AudioQueueGetProperty(queue, kAudioQueueProperty_CurrentLevelMeterDB, levels, &size), kAudioQueueErr_InvalidPropertyValue);
    word = 1;
    STATUS(AudioQueueSetProperty(queue, kAudioQueueProperty_EnableLevelMetering, &word, 4), 0);
    size = 16;
    STATUS(AudioQueueGetProperty(queue, kAudioQueueProperty_CurrentLevelMeterDB, levels, &size), 0);
    CHECK(levels[0].mPeakPower == -120 && levels[1].mAveragePower == -120);
    word = 1;
    STATUS(AudioQueueSetProperty(queue, kAudioQueueProperty_IsRunning, &word, 4), 'prop');
    STATUS(AudioQueueSetProperty(queue, kAudioQueueProperty_EnableLevelMetering, &word, 1), kAudioQueueErr_InvalidPropertySize);
    STATUS(AudioQueueSetProperty(queue, 'zzzz', &word, 4), kAudioQueueErr_InvalidProperty);

    Float32 value = 9;
    STATUS(AudioQueueGetParameter(queue, 0, &value), kAudioQueueErr_InvalidParameter);
    STATUS(AudioQueueGetParameter(queue, kAudioQueueParam_Volume, &value), 0);
    CHECK(value == 1);
    STATUS(AudioQueueSetParameter(queue, kAudioQueueParam_Volume, 5), 0);
    STATUS(AudioQueueGetParameter(queue, kAudioQueueParam_Volume, &value), 0);
    CHECK(value == 5);
    // The speed doesn't change before that is enabled.
    STATUS(AudioQueueSetParameter(queue, kAudioQueueParam_PlayRate, 2), 0);
    STATUS(AudioQueueGetParameter(queue, kAudioQueueParam_PlayRate, &value), 0);
    CHECK(value == 1);
    STATUS(AudioQueueSetProperty(queue, kAudioQueueProperty_EnableTimePitch, &word, 4), 0);
    STATUS(AudioQueueSetParameter(queue, kAudioQueueParam_PlayRate, 2), 0);
    STATUS(AudioQueueGetParameter(queue, kAudioQueueParam_PlayRate, &value), 0);
    CHECK(value == 2);
    STATUS(AudioQueueSetProperty(queue, kAudioQueueProperty_TimePitchAlgorithm, &word, 4), -66629);

    AudioQueueBufferRef buffer = NULL, foreign = NULL;
    STATUS(AudioQueueAllocateBuffer(queue, 4096, &buffer), 0);
    CHECK(buffer->mAudioDataBytesCapacity == 4096 && buffer->mAudioDataByteSize == 0 && buffer->mPacketDescriptionCapacity == 0 && !buffer->mPacketDescriptions);
    STATUS(AudioQueueEnqueueBuffer(queue, buffer, 0, NULL), kAudioQueueErr_BufferEmpty);
    buffer->mAudioDataByteSize = 4096;
    STATUS(AudioQueueEnqueueBuffer(queue, buffer, 0, NULL), 0);
    STATUS(AudioQueueEnqueueBuffer(queue, buffer, 0, NULL), 0);
    STATUS(AudioQueueFreeBuffer(queue, buffer), kAudioQueueErr_BufferInQueue);
    STATUS(AudioQueueNewOutput(&shorts, played, NULL, NULL, NULL, 0, &other), 0);
    STATUS(AudioQueueAllocateBuffer(other, 64, &foreign), 0);
    foreign->mAudioDataByteSize = 64;
    STATUS(AudioQueueEnqueueBuffer(queue, foreign, 0, NULL), -50);
    STATUS(AudioQueueDispose(other, true), 0);
    // What is thrown away comes back before the call ends.
    CHECK(state.count == 0);
    STATUS(AudioQueueReset(queue), 0);
    CHECK(state.count == 2 && state.last == buffer);
    STATUS(AudioQueueEnqueueBuffer(queue, buffer, 0, NULL), 0);
    STATUS(AudioQueueStop(queue, true), 0);
    CHECK(state.count == 3);
    STATUS(AudioQueueFreeBuffer(queue, buffer), 0);

    AudioTimeStamp time = {.mFlags = kAudioTimeStampSampleTimeValid}, result;
    STATUS(AudioQueueGetCurrentTime(queue, NULL, &time, NULL), kAudioQueueErr_InvalidRunState);
    STATUS(AudioQueueDeviceGetCurrentTime(queue, &result), 'stop');
    STATUS(AudioQueueDeviceTranslateTime(queue, &time, &result), 'stop');
    STATUS(AudioQueueDeviceGetNearestStartTime(queue, &time, 0), 'stop');
    AudioQueueTimelineRef timeline = NULL;
    STATUS(AudioQueueCreateTimeline(queue, &timeline), 0);
    STATUS(AudioQueueDisposeTimeline(queue, timeline), 0);
    STATUS(AudioQueueAllocateBuffer(queue, 64, &buffer), 0);
    STATUS(AudioQueueOfflineRender(queue, &time, buffer, 0), kAudioQueueErr_InvalidOfflineMode);
    STATUS(AudioQueueFlush(queue), 0);
    STATUS(AudioQueueDispose(queue, true), 0);
    STATUS(AudioQueueDispose(NULL, true), -50);

    AudioStreamBasicDescription aac = {44100, kAudioFormatMPEG4AAC, 2, 0, 1024, 0, 2, 0};
    OSStatus status = AudioQueueNewOutput(&aac, played, NULL, NULL, NULL, 0, &queue);
    // Without a decoder it can't be played.
    if (isOurs && status != 0) return;
    STATUS(status, 0);
    STATUS(AudioQueueAllocateBufferWithPacketDescriptions(queue, 1000, 4, &buffer), 0);
    CHECK(buffer->mPacketDescriptionCapacity == 4 && buffer->mPacketDescriptions);
    buffer->mAudioDataByteSize = 100;
    AudioStreamPacketDescription tooLong = {0, 0, 1000};
    STATUS(AudioQueueEnqueueBuffer(queue, buffer, 1, &tooLong), -50);
    STATUS(AudioQueueDispose(queue, true), 0);
}

static void doubled(void *context, AudioQueueProcessingTapRef tap, UInt32 frames, AudioTimeStamp *time, AudioQueueProcessingTapFlags *flags, UInt32 *made, AudioBufferList *data) {
    int *calls = context;
    calls[0]++;
    CHECK(*flags == kAudioQueueProcessingTap_PreEffects && data->mNumberBuffers == 2 && frames <= 512);
    STATUS(AudioQueueProcessingTapGetSourceAudio(tap, frames, time, flags, made, data), 0);
    if (*flags & kAudioQueueProcessingTap_StartOfStream) calls[1]++;
    Float64 at = -1;
    UInt32 count = 0;
    STATUS(AudioQueueProcessingTapGetQueueTime(tap, &at, &count), 0);
    CHECK(count == frames);
    for (UInt32 b = 0; b < 2; b++) for (UInt32 i = 0; i < *made; i++) ((float *)data->mBuffers[b].mData)[i] *= 2;
}
static void testOfflineQueue(void) {
    AudioQueueRef queue = NULL;
    struct Played state = {0};
    STATUS(AudioQueueNewOutput(&shorts, played, &state, CFRunLoopGetCurrent(), NULL, 0, &queue), 0);
    STATUS(AudioQueueAddPropertyListener(queue, kAudioQueueProperty_IsRunning, toldRunning, &state), 0);
    AudioQueueBufferRef first = filled(queue, 1000, 0, 0, 8), second = filled(queue, 1000, 8000, 8000, 8), into = NULL;
    STATUS(AudioQueueAllocateBuffer(queue, 4096 * 8, &into), 0);
    AudioStreamBasicDescription tapped;
    AudioQueueProcessingTapRef tap = NULL, tap2 = NULL;
    UInt32 maximum = 0;
    int calls[2] = {0};
    STATUS(AudioQueueProcessingTapNew(queue, doubled, calls, kAudioQueueProcessingTap_PreEffects, &maximum, &tapped, &tap), 0);
    CHECK(tapped.mFormatFlags == 0x29 && tapped.mChannelsPerFrame == 2 && tapped.mSampleRate == 44100 && maximum == 4096);
    STATUS(AudioQueueProcessingTapNew(queue, doubled, calls, kAudioQueueProcessingTap_PreEffects, &maximum, &tapped, &tap2), kAudioQueueErr_TooManyTaps);
    STATUS(AudioQueueSetOfflineRenderFormat(queue, &floats, NULL), 0);
    STATUS(AudioQueueStart(queue, NULL), 0);
    renderedAt = 0;
    renderQueue(queue, into, 0, 0);
    AudioTimeStamp start = {0}, now;
    STATUS(AudioQueueEnqueueBuffer(queue, first, 0, NULL), 0);
    STATUS(AudioQueueEnqueueBufferWithParameters(queue, second, 0, NULL, 100, 200, 0, NULL, NULL, &start), 0);
    float *out = renderQueue(queue, into, 512, 512);
    NEAR(out[0] * 2048, 0);
    NEAR(out[2 * 511] * 2048, 511);
    STATUS(AudioQueueGetCurrentTime(queue, NULL, &now, NULL), 0);
    CHECK(now.mSampleTime < 512 && now.mFlags == 7);
    // The second goes on without its first hundred frames.
    out = renderQueue(queue, into, 512, 512);
    NEAR(out[2 * 487] * 2048, 999);
    NEAR(out[2 * 488] * 2048, 1100);
    renderQueue(queue, into, 512, 512);
    // At the end there is only what there is.
    out = renderQueue(queue, into, 512, 164);
    NEAR(out[2 * 163] * 2048, 1799);
    CHECK(state.count == 2 && state.last == second && calls[0] == 4 && calls[1] == 1);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.05, false);
    CHECK(state.running == 1);
    STATUS(AudioQueueProcessingTapDispose(tap), 0);
    STATUS(AudioQueueStop(queue, true), 0);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.05, false);
    CHECK(state.running == 0 && state.told >= 2);
    STATUS(AudioQueueDispose(queue, true), 0);

    // Volumes and sides change little by little.
    state = (struct Played){0};
    STATUS(AudioQueueNewOutput(&shorts, played, &state, NULL, NULL, 0, &queue), 0);
    STATUS(AudioQueueAllocateBuffer(queue, 4096 * 8, &into), 0);
    first = filled(queue, 10000, 16384, 8192, 0);
    STATUS(AudioQueueSetOfflineRenderFormat(queue, &floats, NULL), 0);
    UInt32 on = 1, size = 16;
    STATUS(AudioQueueSetProperty(queue, kAudioQueueProperty_EnableLevelMetering, &on, 4), 0);
    STATUS(AudioQueueSetParameter(queue, kAudioQueueParam_Volume, 0.5), 0);
    STATUS(AudioQueueStart(queue, NULL), 0);
    // Before anything was enqueued, it's silent.
    out = renderQueue(queue, into, 100, 100);
    NEAR(out[0], 0);
    STATUS(AudioQueueEnqueueBuffer(queue, first, 0, NULL), 0);
    out = renderQueue(queue, into, 600, 600);
    if (isOurs) NEAR(out[0], 0.25);
    NEAR(out[1198], 0.25);
    NEAR(out[1199], 0.125);
    AudioQueueLevelMeterState levels[2];
    STATUS(AudioQueueGetProperty(queue, kAudioQueueProperty_CurrentLevelMeter, levels, &size), 0);
    NEAR(levels[0].mPeakPower, 0.5);
    NEAR(levels[1].mAveragePower, 0.25);
    STATUS(AudioQueueSetParameter(queue, kAudioQueueParam_Volume, 1), 0);
    out = renderQueue(queue, into, 1200, 1200);
    NEAR(out[0], 0.25);
    NEAR(out[400], 0.25 + 0.5 * 200 * 40 / 44100);
    NEAR(out[2398], 0.5);
    STATUS(AudioQueueSetParameter(queue, kAudioQueueParam_Pan, -0.5), 0);
    out = renderQueue(queue, into, 1200, 1200);
    NEAR(out[401], 0.25 * (1 - 200 * 40 / 44100.));
    NEAR(out[2398], 0.5);
    NEAR(out[2399], 0.125);
    STATUS(AudioQueueDispose(queue, true), 0);
    if (isOurs) CHECK(state.count == 1);

    // A sound can wait for its time, and bring its volume along.
    state = (struct Played){.isAgain = 0};
    STATUS(AudioQueueNewOutput(&shorts, played, &state, NULL, NULL, 0, &queue), 0);
    STATUS(AudioQueueAllocateBuffer(queue, 4096 * 8, &into), 0);
    first = filled(queue, 1000, 16384, 16384, 0);
    second = filled(queue, 2000, 16384, 16384, 0);
    STATUS(AudioQueueSetOfflineRenderFormat(queue, &floats, NULL), 0);
    STATUS(AudioQueueStart(queue, NULL), 0);
    STATUS(AudioQueueEnqueueBuffer(queue, first, 0, NULL), 0);
    AudioQueueParameterEvent volume = {kAudioQueueParam_Volume, 0.25};
    AudioTimeStamp wanted = {.mSampleTime = 1500, .mFlags = kAudioTimeStampSampleTimeValid};
    STATUS(AudioQueueEnqueueBufferWithParameters(queue, second, 0, NULL, 0, 0, 1, &volume, &wanted, &start), 0);
    CHECK(start.mSampleTime == 1500 && start.mFlags == kAudioTimeStampSampleTimeValid);
    renderedAt = 0;
    renderQueue(queue, into, 500, 500);
    out = renderQueue(queue, into, 500, 500);
    NEAR(out[2 * 499], 0.5);
    out = renderQueue(queue, into, 500, 500);
    NEAR(out[0], 0);
    CHECK(state.count == 1 && state.last == first);
    out = renderQueue(queue, into, 1000, 1000);
    NEAR(out[0], 0.5);
    NEAR(out[2 * 200], 0.5 * (1 - 200 * 40 / 44100.));
    NEAR(out[2 * 999], 0.125);
    STATUS(AudioQueueReset(queue), 0);
    if (isOurs) CHECK(state.count == 2);
    out = renderQueue(queue, into, 100, 100);
    NEAR(out[0], 0);
    STATUS(AudioQueueDispose(queue, true), 0);

    // Twice as fast is half as long.
    UInt32 algorithms[] = {kAudioQueueTimePitchAlgorithm_Varispeed, kAudioQueueTimePitchAlgorithm_TimeDomain};
    for (int i = 0; i < 2; i++) {
        STATUS(AudioQueueNewOutput(&shorts, played, &state, NULL, NULL, 0, &queue), 0);
        STATUS(AudioQueueAllocateBuffer(queue, 4096 * 8, &into), 0);
        STATUS(AudioQueueSetProperty(queue, kAudioQueueProperty_EnableTimePitch, &on, 4), 0);
        STATUS(AudioQueueSetProperty(queue, kAudioQueueProperty_TimePitchAlgorithm, &algorithms[i], 4), 0);
        STATUS(AudioQueueSetParameter(queue, kAudioQueueParam_PlayRate, 2), 0);
        STATUS(AudioQueueSetOfflineRenderFormat(queue, &floats, NULL), 0);
        STATUS(AudioQueueStart(queue, NULL), 0);
        first = filled(queue, 10000, 16384, 8192, 0);
        STATUS(AudioQueueEnqueueBuffer(queue, first, 0, NULL), 0);
        AudioTimeStamp time = {.mFlags = kAudioTimeStampSampleTimeValid};
        UInt32 total = 0;
        for (int k = 0; k < 8; k++, time.mSampleTime += 1000) {
            STATUS(AudioQueueOfflineRender(queue, &time, into, 1000), 0);
            total += into->mAudioDataByteSize / 8;
            if (k == 2) NEAR(((float *)into->mAudioData)[500], 0.5);
        }
        CHECK(total > 4800 && total < 5100);
        STATUS(AudioQueueDispose(queue, true), 0);
    }

    // Another rate is asked for only from what is there.
    STATUS(AudioQueueNewOutput(&shorts, played, &state, NULL, NULL, 0, &queue), 0);
    STATUS(AudioQueueAllocateBuffer(queue, 4096 * 8, &into), 0);
    AudioStreamBasicDescription slow = floats;
    slow.mSampleRate = 22050;
    STATUS(AudioQueueSetOfflineRenderFormat(queue, &slow, NULL), 0);
    STATUS(AudioQueueStart(queue, NULL), 0);
    first = filled(queue, 10000, 16384, 8192, 0);
    STATUS(AudioQueueEnqueueBuffer(queue, first, 0, NULL), 0);
    renderedAt = 0;
    out = renderQueue(queue, into, 4000, 4000);
    NEAR(out[2 * 2000], 0.5);
    renderQueue(queue, into, 4000, 1000);
    renderQueue(queue, into, 4000, 0);
    STATUS(AudioQueueDispose(queue, true), 0);
}

/// The counters of the mock platform, if there is one.
static int (*mockHeard)(void), (*mockOpen)(void);
static void findMock(void) {
    const char *path = getenv("TKP_PLATFORM_LIBRARY");
    void *library = path ? dlopen(path, RTLD_NOW) : NULL;
    if (!library) return;
    mockHeard = (int (*)(void))dlsym(library, "mockHeard");
    mockOpen = (int (*)(void))dlsym(library, "mockOpen");
}
/// A queue on a loudspeaker. Only ours, as it may be heard.
static void testPlayedQueue(void) {
    AudioQueueRef queue = NULL;
    struct Played state = {.isAgain = 1};
    STATUS(AudioQueueNewOutput(&shorts, played, &state, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode, 0, &queue), 0);
    STATUS(AudioQueueAddPropertyListener(queue, kAudioQueueProperty_IsRunning, toldRunning, &state), 0);
    for (int i = 0; i < 3; i++) STATUS(AudioQueueEnqueueBuffer(queue, filled(queue, 1000, 8192, 8192, 0), 0, NULL), 0);
    UInt32 prepared = 0;
    STATUS(AudioQueuePrime(queue, 0, &prepared), 0);
    CHECK(prepared == 3000);
    STATUS(AudioQueueStart(queue, NULL), 0);
    waitFor(&state.count, 5);
    CHECK(state.count >= 5 && state.running == 1 && state.told == 1);
    AudioTimeStamp now = {0}, device = {0}, translated = {0};
    STATUS(AudioQueueGetCurrentTime(queue, NULL, &now, NULL), 0);
    CHECK(now.mSampleTime > 3000);
    STATUS(AudioQueueDeviceGetCurrentTime(queue, &device), 0);
    STATUS(AudioQueueDeviceTranslateTime(queue, &device, &translated), 0);
    CHECK(llabs((long long)(translated.mHostTime - device.mHostTime)) < 1000);
    device.mSampleTime -= 9000;
    STATUS(AudioQueueDeviceGetNearestStartTime(queue, &device, 0), 0);
    CHECK(device.mSampleTime > 0);
    STATUS(AudioQueuePause(queue), 0);
    int count = state.count;
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.1, false);
    CHECK(state.count <= count + 3);
    STATUS(AudioQueueStart(queue, NULL), 0);
    waitFor(&state.count, count + 6);
    CHECK(state.count >= count + 6);
    // What is there is played to its end.
    state.isAgain = 0;
    count = state.count;
    STATUS(AudioQueueStop(queue, false), 0);
    waitFor(&state.told, 2);
    CHECK(state.told == 2 && state.running == 0 && state.count == count + 3);
    STATUS(AudioQueueDispose(queue, true), 0);

    // Without a run loop the calls come from a thread of the queue; it can be disposed of while it plays the rest.
    static struct Played rest;
    STATUS(AudioQueueNewOutput(&shorts, played, &rest, NULL, NULL, 0, &queue), 0);
    STATUS(AudioQueueEnqueueBuffer(queue, filled(queue, 1000, 8192, 8192, 0), 0, NULL), 0);
    STATUS(AudioQueueStart(queue, NULL), 0);
    STATUS(AudioQueueDispose(queue, false), 0);
    waitFor(&rest.count, 1);
    CHECK(rest.count == 1);
    static _Atomic int blocks;
    STATUS(AudioQueueNewOutputWithDispatchQueue(&queue, &shorts, 0, dispatch_get_global_queue(0, 0), ^(AudioQueueRef queue, AudioQueueBufferRef buffer) { blocks++; }), 0);
    STATUS(AudioQueueEnqueueBuffer(queue, filled(queue, 1000, 8192, 8192, 0), 0, NULL), 0);
    STATUS(AudioQueueStart(queue, NULL), 0);
    waitFor(&blocks, 1);
    CHECK(blocks == 1);
    STATUS(AudioQueueDispose(queue, true), 0);
    if (mockOpen) {
        CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.1, false);
        CHECK(mockOpen() == 0 && mockHeard() > 5000);
    }
}
static _Atomic int recordedBuffers, recordedFrames;
static void recordedSome(void *context, AudioQueueRef queue, AudioQueueBufferRef buffer, const AudioTimeStamp *start, UInt32 packets, const AudioStreamPacketDescription *descriptions) {
    CHECK(packets == buffer->mAudioDataByteSize / 2);
    if (packets) CHECK(start->mSampleTime == recordedFrames);
    recordedFrames += packets;
    recordedBuffers++;
    for (UInt32 i = 0; i < packets; i += 100) if (recordedBuffers > 1) CHECK(abs(((SInt16 *)buffer->mAudioData)[i] - 8192) < 40);
    UInt32 isRunning = 0, size = 4;
    AudioQueueGetProperty(queue, kAudioQueueProperty_IsRunning, &isRunning, &size);
    if (isRunning) STATUS(AudioQueueEnqueueBuffer(queue, buffer, 0, NULL), 0);
}
static void testRecordingQueue(void) {
    AudioStreamBasicDescription mono = {8000, kAudioFormatLinearPCM, kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked, 2, 1, 2, 1, 16};
    AudioQueueRef queue = NULL;
    STATUS(AudioQueueNewInput(&mono, recordedSome, NULL, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode, 0, &queue), 0);
    AudioQueueBufferRef buffer = NULL;
    for (int i = 0; i < 3; i++) {
        STATUS(AudioQueueAllocateBuffer(queue, 400, &buffer), 0);
        STATUS(AudioQueueEnqueueBuffer(queue, buffer, 0, NULL), 0);
    }
    UInt32 on = 1, size = 8;
    STATUS(AudioQueueSetProperty(queue, kAudioQueueProperty_EnableLevelMetering, &on, 4), 0);
    if (!mockOpen) {
        STATUS(AudioQueueStart(queue, NULL), kAudioQueueErr_InvalidDevice);
        STATUS(AudioQueueDispose(queue, true), 0);
        return;
    }
    STATUS(AudioQueueStart(queue, NULL), 0);
    waitFor(&recordedBuffers, 5);
    CHECK(recordedBuffers >= 5 && recordedFrames >= 800);
    AudioQueueLevelMeterState level;
    STATUS(AudioQueueGetProperty(queue, kAudioQueueProperty_CurrentLevelMeter, &level, &size), 0);
    NEAR(level.mPeakPower, 0.25);
    int count = recordedBuffers;
    STATUS(AudioQueueStop(queue, true), 0);
    waitFor(&recordedBuffers, count + 3);
    CHECK(recordedBuffers >= count + 3);
    STATUS(AudioQueueDispose(queue, true), 0);
}

// MARK: - Music

static MusicTrack trackOf(MusicSequence sequence, int count, float length) {
    MusicTrack track = NULL;
    STATUS(MusicSequenceNewTrack(sequence, &track), 0);
    for (int i = 0; i < count; i++) {
        MIDINoteMessage note = {0, 60 + i, 100, 0, length};
        STATUS(MusicTrackNewMIDINoteEvent(track, i, &note), 0);
    }
    return track;
}
/// The events of a track, each as its beat and its second byte: that is the key of a note.
static NSString *eventsOf(MusicTrack track) {
    NSMutableArray *all = [NSMutableArray new];
    MusicEventIterator iterator = NULL;
    STATUS(NewMusicEventIterator(track, &iterator), 0);
    Boolean isThere = false;
    for (MusicEventIteratorHasCurrentEvent(iterator, &isThere); isThere; MusicEventIteratorNextEvent(iterator), MusicEventIteratorHasCurrentEvent(iterator, &isThere)) {
        MusicTimeStamp beat = 0;
        MusicEventType type = 0;
        const void *data = NULL;
        UInt32 size = 0;
        STATUS(MusicEventIteratorGetEventInfo(iterator, &beat, &type, &data, &size), 0);
        [all addObject:[NSString stringWithFormat:@"%g:%d", beat, ((const UInt8 *)data)[1]]];
    }
    STATUS(DisposeMusicEventIterator(iterator), 0);
    return [all componentsJoinedByString:@" "];
}
static NSString *current(MusicEventIterator iterator) {
    MusicTimeStamp beat = 0;
    MusicEventType type = 0;
    const void *data = NULL;
    UInt32 size = 0;
    OSStatus status = MusicEventIteratorGetEventInfo(iterator, &beat, &type, &data, &size);
    return status ? [NSString stringWithFormat:@"%d", (int)status] : [NSString stringWithFormat:@"%g:%d", beat, ((const UInt8 *)data)[1]];
}
#define CLOSE(value, wanted, most) (fabs((value) - (wanted)) < (most))
#define SAME(object, text) do { NSString *given = (object); if ([given isEqual:text]) passed++; else { failed++; printf("line %d: %s, not %s\n", __LINE__, given.UTF8String, [text UTF8String]); } } while (0)

static void testSequences(void) {
    MusicSequence sequence = NULL, other = NULL;
    MusicTrack tempo = NULL, second = NULL, found = NULL;
    UInt32 count = 9, index = 9, size = 0;
    Float64 value = 0;
    STATUS(NewMusicSequence(&sequence), 0);
    STATUS(MusicSequenceGetTrackCount(sequence, &count), 0);
    CHECK(count == 0);
    MusicTrack track = trackOf(sequence, 5, .5);
    STATUS(MusicSequenceNewTrack(sequence, &second), 0);
    STATUS(MusicSequenceGetTempoTrack(sequence, &tempo), 0);
    STATUS(MusicSequenceGetIndTrack(sequence, 1, &found), 0);
    CHECK(found == second);
    STATUS(MusicSequenceGetIndTrack(sequence, 2, &found), kAudioToolboxErr_TrackIndexError);
    STATUS(MusicSequenceGetTrackIndex(sequence, second, &index), 0);
    CHECK(index == 1);
    STATUS(MusicSequenceGetTrackIndex(sequence, tempo, &index), kAudioToolboxErr_TrackNotFound);
    STATUS(MusicTrackGetSequence(track, &other), 0);
    CHECK(other == sequence);

    // Events go where their beats say, and parts of a track can be moved about.
    MIDINoteMessage late = {0, 99, 100, 0, 1};
    STATUS(MusicTrackNewMIDINoteEvent(track, 2, &late), 0);
    SAME(eventsOf(track), @"0:60 1:61 2:62 2:99 3:63 4:64");
    STATUS(MusicTrackMoveEvents(track, 1, 3, 10), 0);
    SAME(eventsOf(track), @"0:60 3:63 4:64 11:61 12:62 12:99");
    STATUS(MusicTrackCut(track, 3, 4), 0);
    SAME(eventsOf(track), @"0:60 3:64 10:61 11:62 11:99");
    STATUS(MusicTrackCopyInsert(track, 0, 2, second, 1), 0);
    STATUS(MusicTrackCopyInsert(track, 0, 4, second, 1), 0);
    SAME(eventsOf(second), @"1:60 4:64 5:60");
    STATUS(MusicTrackMerge(track, 0, 4, second, 2), 0);
    SAME(eventsOf(second), @"1:60 2:60 4:64 5:64 5:60");
    STATUS(MusicTrackClear(second, 1, 2), 0);
    SAME(eventsOf(second), @"2:60 4:64 5:64 5:60");
    STATUS(MusicTrackClear(second, 3, 1), kAudio_ParamError);
#if TARGET_OS_OSX
    STATUS(NewMusicTrackFrom(track, 3, 11, &found), 0);
    SAME(eventsOf(found), @"3:64 10:61");
#endif
    STATUS(MusicSequenceGetTrackCount(sequence, &count), 0);
    CHECK(count == 2);
    STATUS(MusicSequenceReverse(sequence), 0);
    SAME(eventsOf(second), @"2:60 2:64 3:64 5:60");

    // Properties.
    MusicTrackLoopInfo loop = {0};
    size = sizeof loop;
    STATUS(MusicTrackGetProperty(track, kSequenceTrackProperty_LoopInfo, &loop, &size), 0);
    CHECK(size == sizeof loop && loop.loopDuration == 0 && loop.numberOfLoops == 1);
    loop = (MusicTrackLoopInfo){2, 3};
    STATUS(MusicTrackSetProperty(track, kSequenceTrackProperty_LoopInfo, &loop, sizeof loop), 0);
    size = sizeof value;
    STATUS(MusicTrackGetProperty(second, kSequenceTrackProperty_TrackLength, &value, &size), 0);
    CHECK(value == 5.5 && size == 8);
    value = 16;
    STATUS(MusicTrackSetProperty(second, kSequenceTrackProperty_TrackLength, &value, sizeof value), 0);
    value = 1;
    STATUS(MusicTrackSetProperty(track, kSequenceTrackProperty_OffsetTime, &value, sizeof value), 0);
    Boolean isMuted = true;
    STATUS(MusicTrackSetProperty(track, kSequenceTrackProperty_MuteStatus, &isMuted, 1), 0);
    isMuted = false, size = 1;
    STATUS(MusicTrackGetProperty(track, kSequenceTrackProperty_MuteStatus, &isMuted, &size), 0);
    CHECK(isMuted == 1);
    SInt16 resolution = 0;
    size = 2;
    STATUS(MusicTrackGetProperty(tempo, kSequenceTrackProperty_TimeResolution, &resolution, &size), 0);
    CHECK(resolution == 480);
    STATUS(MusicTrackGetProperty(track, kSequenceTrackProperty_TimeResolution, &resolution, &size), kAudio_ParamError);

    // Tempo and meter.
    STATUS(MusicSequenceGetSecondsForBeats(sequence, 4, &value), 0);
    CHECK(value == 2);
    STATUS(MusicTrackNewExtendedTempoEvent(track, 0, 60), kAudioToolboxErr_IllegalTrackDestination);
    STATUS(MusicTrackNewExtendedTempoEvent(tempo, 0, 90), 0);
    STATUS(MusicTrackNewExtendedTempoEvent(tempo, 3, 60), 0);
    STATUS(MusicSequenceGetSecondsForBeats(sequence, 4, &value), 0);
    CHECK(value == 3);
    STATUS(MusicSequenceGetBeatsForSeconds(sequence, 1, &value), 0);
    CHECK(value == 1.5);
    STATUS(MusicSequenceGetSecondsForBeats(sequence, -2, &value), kAudio_ParamError);
    union { MIDIMetaEvent event; UInt8 bytes[12]; } signature = {.bytes = {0x58, 0, 0, 0, 4, 0, 0, 0, 6, 3, 24, 8}};
    STATUS(MusicTrackNewMetaEvent(track, 0, &signature.event), kAudioToolboxErr_IllegalTrackDestination);
    CABarBeatTime bar = {0};
    STATUS(MusicSequenceBeatsToBarBeatTime(sequence, 9.25, 480, &bar), 0);
    CHECK(bar.bar == 3 && bar.beat == 2 && bar.subbeat == 120 && bar.subbeatDivisor == 480);
    STATUS(MusicSequenceBarBeatTimeToBeats(sequence, &bar, &value), 0);
    CHECK(value == 9.25);
    STATUS(MusicTrackNewMetaEvent(tempo, 0, &signature.event), 0);
    STATUS(MusicSequenceBeatsToBarBeatTime(sequence, 7.25, 480, &bar), 0);
    CHECK(bar.bar == 3 && bar.beat == 3 && bar.subbeat == 120);
    STATUS(MusicSequenceBeatsToBarBeatTime(sequence, -1, 480, &bar), 0);
    CHECK(bar.bar == 0 && bar.beat == 5);
    STATUS(MusicSequenceGetSequenceType(sequence, (MusicSequenceType *)&index), 0);
    CHECK(index == kMusicSequenceType_Beats);
    STATUS(MusicSequenceSetSequenceType(sequence, kMusicSequenceType_Seconds), kAudioToolboxErr_InvalidSequenceType);

    // Files.
    CFDataRef data = NULL;
    STATUS(MusicSequenceFileCreateData(sequence, kMusicSequenceFile_MIDIType, 0, 0, &data), 0);
    CHECK(CFDataGetLength(data) > 100 && memcmp(CFDataGetBytePtr(data), "MThd\0\0\0\6\0\1\0\3\1\xE0MTrk", 18) == 0);
    STATUS(NewMusicSequence(&other), 0);
    STATUS(MusicSequenceFileLoadData(other, data, kMusicSequenceFile_AnyType, 0), 0);
    STATUS(MusicSequenceFileLoadData(other, (__bridge CFDataRef)[@"hello world" dataUsingEncoding:NSASCIIStringEncoding], 0, 0), -10870);
    CFRelease(data);
    STATUS(MusicSequenceGetTrackCount(other, &count), 0);
    CHECK(count == 2);
    STATUS(MusicSequenceGetIndTrack(other, 1, &found), 0);
    SAME(eventsOf(found), eventsOf(second));
    size = sizeof value;
    STATUS(MusicTrackGetProperty(found, kSequenceTrackProperty_TrackLength, &value, &size), 0);
    CHECK(value == 16);
    STATUS(MusicSequenceGetSecondsForBeats(other, 4, &value), 0);
    CHECK(fabs(value - 3) < 1e-5);
    NSDictionary *information = CFBridgingRelease(MusicSequenceGetInfoDictionary(other));
    CHECK([information[@"time signature"] isEqual:@"6/8"] && fabs([information[@"tempo"] doubleValue] - 90) < 1e-3);
    CFURLRef url = (__bridge CFURLRef)place(@"a.mid");
    STATUS(MusicSequenceFileCreate(sequence, url, kMusicSequenceFile_MIDIType, 0, 480), 0);
    STATUS(MusicSequenceFileCreate(sequence, url, kMusicSequenceFile_MIDIType, 0, 480), -54);
    STATUS(MusicSequenceFileCreate(sequence, url, kMusicSequenceFile_MIDIType, kMusicSequenceFileFlags_EraseFile, 480), 0);
    STATUS(MusicSequenceFileLoad(other, url, 0, 0), 0);
    STATUS(MusicSequenceFileLoad(other, (__bridge CFURLRef)place(@"none.mid"), 0, 0), 100002);
    STATUS(MusicSequenceGetTrackCount(other, &count), 0);
    CHECK(count == 4);
    STATUS(DisposeMusicSequence(other), 0);

    // Beats that are seconds can only be in a file that counts the frames of a second.
    STATUS(NewMusicSequence(&other), 0);
    trackOf(other, 2, 1);
    STATUS(MusicSequenceSetSequenceType(other, kMusicSequenceType_Seconds), 0);
    STATUS(MusicSequenceFileCreateData(other, kMusicSequenceFile_MIDIType, 0, 480, &data), kAudioToolboxErr_InvalidSequenceType);
    STATUS(MusicSequenceFileCreateData(other, kMusicSequenceFile_MIDIType, 0, (SInt16)(-25 * 256 + 40), &data), 0);
    CHECK(memcmp(CFDataGetBytePtr(data) + 12, "\xE7\x28", 2) == 0);
    STATUS(DisposeMusicSequence(other), 0);
    STATUS(NewMusicSequence(&other), 0);
    STATUS(MusicSequenceFileLoadData(other, data, 0, 0), 0);
    STATUS(MusicSequenceGetSequenceType(other, (MusicSequenceType *)&index), 0);
    CHECK(index == kMusicSequenceType_Seconds);
    CFRelease(data);
    STATUS(DisposeMusicSequence(other), 0);

    STATUS(MusicSequenceDisposeTrack(sequence, tempo), kAudio_ParamError);
    STATUS(MusicSequenceDisposeTrack(sequence, second), 0);
    STATUS(MusicSequenceGetTrackCount(sequence, &count), 0);
    CHECK(count == 1);
    STATUS(DisposeMusicSequence(sequence), 0);
}
static void testEvents(void) {
    MusicSequence sequence = NULL;
    MusicEventIterator iterator = NULL;
    Boolean isThere = true;
    STATUS(NewMusicSequence(&sequence), 0);
    MusicTrack track = trackOf(sequence, 5, .5);
    STATUS(NewMusicEventIterator(track, &iterator), 0);
    SAME(current(iterator), @"0:60");
    STATUS(MusicEventIteratorHasPreviousEvent(iterator, &isThere), 0);
    CHECK(!isThere);
    STATUS(MusicEventIteratorPreviousEvent(iterator), kAudioToolboxErr_StartOfTrack);
    STATUS(MusicEventIteratorSeek(iterator, 1.5), 0);
    SAME(current(iterator), @"2:62");
    STATUS(MusicEventIteratorSeek(iterator, 99), 0);
    SAME(current(iterator), @"-10857");
    STATUS(MusicEventIteratorNextEvent(iterator), kAudioToolboxErr_EndOfTrack);
    STATUS(MusicEventIteratorPreviousEvent(iterator), 0);
    STATUS(MusicEventIteratorHasNextEvent(iterator, &isThere), 0);
    CHECK(!isThere);
    SAME(current(iterator), @"4:64");
    // An iterator keeps its place, not its event.
    STATUS(MusicEventIteratorSetEventTime(iterator, .5), 0);
    SAME(current(iterator), @"3:63");
    SAME(eventsOf(track), @"0:60 0.5:64 1:61 2:62 3:63");
    STATUS(MusicEventIteratorSeek(iterator, 1), 0);
    MIDINoteMessage note = {0, 99, 100, 0, 1};
    STATUS(MusicEventIteratorSetEventInfo(iterator, kMusicEventType_MIDINoteMessage, &note), 0);
    STATUS(MusicEventIteratorSetEventInfo(iterator, 77, &note), kAudioToolboxErr_InvalidEventType);
    SAME(current(iterator), @"1:99");
    STATUS(MusicEventIteratorDeleteEvent(iterator), 0);
    SAME(current(iterator), @"2:62");
    STATUS(MusicTrackClear(track, 0, 1), 0);
    SAME(current(iterator), @"-10857");
    STATUS(MusicEventIteratorDeleteEvent(iterator), 0);

    // Every kind of event comes back as it was given.
    STATUS(MusicTrackClear(track, 0, 100), 0);
    union { MIDIRawData raw; MusicEventUserData user; UInt8 bytes[8]; } some = {.bytes = {3, 0, 0, 0, 0xf0, 1, 0xf7}};
    ParameterEvent parameter = {1, 2, 3, .5};
    MIDIChannelMessage channel = {0xB1, 7, 100, 0};
    struct { ExtendedNoteOnEvent event; NoteParamsControlValue more[4]; } extended = {{0xFFFFFFFF, 2, 3, {3, 60.5, 99, {{7, .5}}}}};
    NSDictionary *preset = @{@"a": @1};
    AUPresetEvent presetEvent = {0, 0, (__bridge CFPropertyListRef)preset};
    STATUS(MusicTrackNewMIDIRawDataEvent(track, 0, &some.raw), 0);
    STATUS(MusicTrackNewUserEvent(track, 1, &some.user), 0);
    STATUS(MusicTrackNewParameterEvent(track, 2, &parameter), 0);
    STATUS(MusicTrackNewMIDIChannelEvent(track, 3, &channel), 0);
    STATUS(MusicTrackNewExtendedNoteEvent(track, 4, &extended.event), 0);
    STATUS(MusicTrackNewAUPresetEvent(track, 5, &presetEvent), 0);
    static const UInt32 types[] = {8, 4, 9, 7, 1, 10}, sizes[] = {7, 7, 16, 4, 40, 16};
    STATUS(MusicEventIteratorSeek(iterator, 0), 0);
    for (int i = 0; i < 6; i++) {
        MusicTimeStamp beat = 0;
        MusicEventType type = 0;
        const void *data = NULL;
        UInt32 size = 0;
        STATUS(MusicEventIteratorGetEventInfo(iterator, &beat, &type, &data, &size), 0);
        CHECK(beat == i && type == types[i] && size == sizes[i]);
        const void *given[] = {some.bytes, some.bytes, &parameter, &channel, &extended, &presetEvent};
        CHECK(memcmp(data, given[i], i == 4 ? 32 : i == 5 ? 8 : size) == 0);
        if (i == 5) CHECK([(__bridge NSDictionary *)((const AUPresetEvent *)data)->preset isEqual:preset]);
        STATUS(MusicEventIteratorNextEvent(iterator), 0);
    }
#if TARGET_OS_OSX
    if (isOurs) STATUS(MusicTrackNewExtendedControlEvent(track, 6, &(ExtendedControlEvent){1, 2, .25}), 0);
#endif
    STATUS(DisposeMusicEventIterator(iterator), 0);

    // Where a track is played: on the instrument of a graph, or at an endpoint.
    AUGraph graph = NULL, same = NULL;
    AUNode node = 0;
    MIDIEndpointRef endpoint = 0;
    Boolean isOpen = true;
    STATUS(MusicTrackGetDestNode(track, &node), 0);
    CHECK(node == -1);
    STATUS(MusicTrackSetDestNode(track, 99), kAudio_ParamError);
    STATUS(MusicTrackGetDestMIDIEndpoint(track, &endpoint), kAudioToolboxErr_IllegalTrackDestination);
    STATUS(MusicSequenceGetAUGraph(sequence, &graph), 0);
    STATUS(MusicSequenceGetAUGraph(sequence, &same), 0);
    STATUS(AUGraphIsOpen(graph, &isOpen), 0);
    CHECK(graph && graph == same && !isOpen);
    AudioComponentDescription description = {0};
    STATUS(AUGraphGetIndNode(graph, 0, &node), 0);
    STATUS(AUGraphNodeInfo(graph, node, &description, NULL), 0);
    CHECK(description.componentType == kAudioUnitType_MusicDevice);
    STATUS(MusicTrackSetDestNode(track, node), 0);
    STATUS(DisposeMusicSequence(sequence), 0);
}

struct Told { _Atomic int count; double beats[32], starts[32], ends[32]; };
static void toldUser(void *context, MusicSequence sequence, MusicTrack track, MusicTimeStamp beat, const MusicEventUserData *data, MusicTimeStamp start, MusicTimeStamp end) {
    struct Told *told = context;
    if (told->count == 32) return;
    CHECK(data->length == 3 && data->data[2] == 3);
    told->beats[told->count] = beat, told->starts[told->count] = start, told->ends[told->count++] = end;
}
static float loudest(AudioUnit unit, AudioTimeStamp *time, int slices) {
    float peak = 0, samples[2][512];
    for (int i = 0; i < slices; i++) {
        struct { UInt32 count; AudioBuffer buffers[2]; } list = {2, {{1, sizeof samples[0], samples[0]}, {1, sizeof samples[1], samples[1]}}};
        STATUS(AudioUnitRender(unit, &(AudioUnitRenderActionFlags){0}, time, 0, 512, (AudioBufferList *)&list), 0);
        for (int frame = 0; frame < 512; frame++) peak = fmaxf(peak, fabsf(((float *)list.buffers[0].mData)[frame]));
        time->mSampleTime += 512;
    }
    return peak;
}
// The output is one that a program renders itself, so nothing is heard.
static void testPlayers(void) {
    AUGraph graph = NULL;
    AUNode instrument = 0, output = 0;
    AudioUnit unit = NULL;
    STATUS(NewAUGraph(&graph), 0);
    STATUS(AUGraphAddNode(graph, &(AudioComponentDescription){kAudioUnitType_MusicDevice, 'dls ', 'appl'}, &instrument), 0);
    STATUS(AUGraphAddNode(graph, &(AudioComponentDescription){kAudioUnitType_Output, kAudioUnitSubType_GenericOutput, 'appl'}, &output), 0);
    STATUS(AUGraphConnectNodeInput(graph, instrument, 0, output, 0), 0);
    STATUS(AUGraphOpen(graph), 0);
    STATUS(AUGraphNodeInfo(graph, output, NULL, &unit), 0);
    AudioStreamBasicDescription format = pcm(44100, 2, 32, planar32);
    STATUS(AudioUnitSetProperty(unit, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Output, 0, &format, sizeof format), 0);

    MusicSequence sequence = NULL, found = NULL;
    MusicTrack track = NULL;
    static struct Told told;
    STATUS(NewMusicSequence(&sequence), 0);
    STATUS(MusicSequenceNewTrack(sequence, &track), 0);
    STATUS(MusicSequenceSetAUGraph(sequence, graph), 0);
    STATUS(MusicSequenceSetUserCallback(sequence, toldUser, &told), 0);
    union { MusicEventUserData event; UInt8 bytes[8]; } user = {.bytes = {3, 0, 0, 0, 1, 2, 3}};
    for (int i = 0; i < 6; i++) STATUS(MusicTrackNewUserEvent(track, i * .5, &user.event), 0);
    MIDINoteMessage note = {0, 60, 120, 0, 1};
    STATUS(MusicTrackNewMIDINoteEvent(track, .25, &note), 0);

    MusicPlayer player = NULL;
    MusicTimeStamp beats = 9;
    Float64 rate = 0;
    Boolean is = true;
    UInt64 host = 0;
    STATUS(NewMusicPlayer(&player), 0);
    STATUS(MusicPlayerGetSequence(player, &found), kAudioToolboxErr_NoSequence);
    STATUS(MusicPlayerStart(player), kAudioToolboxErr_NoSequence);
    STATUS(MusicPlayerStop(player), kAudioToolboxErr_NoSequence);
    STATUS(MusicPlayerPreroll(player), kAudioToolboxErr_NoSequence);
    STATUS(MusicPlayerSetSequence(player, sequence), 0);
    STATUS(MusicPlayerGetSequence(player, &found), 0);
    CHECK(found == sequence);
    STATUS(DisposeMusicSequence(sequence), kAudioToolboxErr_CannotDoInCurrentContext);
    STATUS(MusicPlayerGetPlayRateScalar(player, &rate), 0);
    CHECK(rate == 1);
    STATUS(MusicPlayerSetPlayRateScalar(player, 0), kAudio_ParamError);
    STATUS(MusicPlayerGetHostTimeForBeats(player, 1, &host), kAudioToolboxErr_InvalidPlayerState);
    STATUS(MusicPlayerPreroll(player), 0);
    STATUS(AUGraphIsInitialized(graph, &is), 0);
    CHECK(is);
    STATUS(MusicPlayerStart(player), 0);
    STATUS(MusicPlayerIsPlaying(player, &is), 0);
    CHECK(is);
    STATUS(AUGraphIsRunning(graph, &is), 0);
    CHECK(is);

    // Time goes by with the sound that is asked for, two beats to a second.
    double slice = 512 / 44100. * 2;
    AudioTimeStamp time = {.mFlags = kAudioTimeStampSampleTimeValid};
    CHECK(loudest(unit, &time, 21) > 1e-3);
    STATUS(MusicPlayerGetTime(player, &beats), 0);
    CHECK(CLOSE(beats, 20 * slice, 1e-9) && told.count == 1);
    STATUS(MusicPlayerGetHostTimeForBeats(player, beats + 2, &host), 0);
    STATUS(MusicPlayerGetBeatsForHostTime(player, host, &beats), 0);
    CHECK(CLOSE(beats, 20 * slice + 2, 1e-6));
    loudest(unit, &time, 101);
    CHECK(told.count == 6);
    for (int i = 0; i < told.count; i++) CHECK(told.beats[i] == i * .5 && told.starts[i] <= told.beats[i] && told.ends[i] > told.beats[i] && CLOSE(told.ends[i] - told.starts[i], slice, 1e-9));

    // What is before the place where it goes on is told again, all at once.
    told.count = 0;
    STATUS(MusicPlayerSetTime(player, 1), 0);
    STATUS(MusicPlayerGetTime(player, &beats), 0);
    CHECK(beats == 1 && told.count == 2 && told.beats[1] == .5 && told.starts[1] == 1 && told.ends[1] == 1);
    STATUS(MusicPlayerSetSequence(player, NULL), kAudioToolboxErr_InvalidPlayerState);
    STATUS(MusicPlayerStop(player), 0);
    STATUS(MusicPlayerStop(player), 0);
    STATUS(AUGraphIsRunning(graph, &is), 0);
    CHECK(!is);
    STATUS(MusicPlayerSetPlayRateScalar(player, 2), 0);
    told.count = 0;
    STATUS(MusicPlayerStart(player), 0);
    CHECK(told.count == 2);
    loudest(unit, &time, 2);
    STATUS(MusicPlayerGetTime(player, &beats), 0);
    CHECK(CLOSE(beats, 1 + 2 * slice, 1e-9) && told.count == 3);
    STATUS(DisposeMusicPlayer(player), 0);
    STATUS(DisposeMusicSequence(sequence), 0);
    STATUS(AUGraphIsOpen(graph, &is), 0);
    CHECK(is);
    STATUS(DisposeAUGraph(graph), 0);
}

// MARK: - Clocks

#if TARGET_OS_OSX
static struct { int count; UInt32 last[64]; } messages;
static void toldClock(void *context, CAClockMessage message, const void *parameter) { messages.last[messages.count++ % 64] = message; }
static double translated(CAClockRef clock, CAClockTimeFormat from, double value, CAClockTimeFormat to) {
    CAClockTime time = {from}, result = {0};
    time.time.seconds = value;
    STATUS(CAClockTranslateTime(clock, &time, to, &result), 0);
    CHECK(result.format == to);
    return result.time.seconds;
}
static double clockTime(CAClockRef clock, CAClockTimeFormat format) {
    CAClockTime time = {0};
    STATUS(CAClockGetCurrentTime(clock, format, &time), 0);
    return time.time.seconds;
}
static UInt32 clockWord(CAClockRef clock, CAClockPropertyID property) {
    UInt32 value = 0xEEEE, size = 4;
    STATUS(CAClockGetProperty(clock, property, &size, &value), 0);
    return value;
}
static void testClock(void) {
    CAClockRef clock = NULL;
    STATUS(CAClockNew(0, &clock), 0);
    STATUS(CAClockAddListener(clock, toldClock, &messages), 0);
    CHECK(clockWord(clock, kCAClockProperty_InternalTimebase) == kCAClockTimebase_HostTime && clockWord(clock, kCAClockProperty_SyncMode) == kCAClockSyncMode_Internal);
    CHECK(clockWord(clock, kCAClockProperty_SMPTEFormat) == kSMPTETimeType30 && clockWord(clock, kCAClockProperty_SendMIDISPP) == 1);
    UInt32 size = 4, word = 'zzzz';
    double value = 0;
    STATUS(CAClockGetProperty(clock, 'zzzz', &size, &word), kCAClock_UnknownPropertyError);
    STATUS(CAClockGetProperty(clock, kCAClockProperty_SMPTEOffset, &size, &value), kCAClock_InvalidPropertySizeError);
    STATUS(CAClockGetProperty(clock, kCAClockProperty_TimebaseSource, &size, &word), kCAClock_InvalidTimebaseSourceError);
    STATUS(CAClockGetProperty(clock, kCAClockProperty_SyncSource, &size, &word), kCAClock_InvalidSyncModeError);
    STATUS(CAClockSetProperty(clock, kCAClockProperty_SyncMode, 4, &word), kCAClock_InvalidSyncModeError);
    STATUS(CAClockSetProperty(clock, kCAClockProperty_InternalTimebase, 4, &word), kCAClock_InvalidTimebaseError);
    STATUS(CAClockSetProperty(clock, kCAClockProperty_SMPTEFormat, 4, &word), kCAClock_InvalidSMPTEFormatError);

    // It stands until it is started, and goes at the speed it is given.
    CHECK(clockTime(clock, kCAClockTimeFormat_Seconds) == 0 && clockTime(clock, kCAClockTimeFormat_Beats) == 0);
    messages.count = 0;
    CAClockTime time = {kCAClockTimeFormat_Beats};
    time.time.beats = 5;
    STATUS(CAClockSetCurrentTime(clock, &time), 0);
    CHECK(clockTime(clock, kCAClockTimeFormat_Seconds) == 2.5 && messages.count == 1 && messages.last[0] == kCAClockMessage_StartTimeSet);
    STATUS(CAClockGetCurrentTime(clock, kCAClockTimeFormat_SMPTETime, &time), kCAClock_InvalidTimeFormatError);
    STATUS(CAClockSetPlayRate(clock, 0), kCAClock_InvalidPlayRateError);
    STATUS(CAClockSetPlayRate(clock, 2), 0);
    STATUS(CAClockGetPlayRate(clock, &value), 0);
    CHECK(value == 2);
    STATUS(CAClockSetCurrentTempo(clock, 90, NULL), kCAClock_CannotSetTimeError);
    STATUS(CAClockStart(clock), 0);
    usleep(50000);
    double first = clockTime(clock, kCAClockTimeFormat_Seconds);
    CHECK(first >= 2.6 && first < 4);
    time.format = kCAClockTimeFormat_Seconds;
    STATUS(CAClockSetCurrentTime(clock, &time), kCAClock_CannotSetTimeError);
    STATUS(CAClockGetStartTime(clock, kCAClockTimeFormat_Seconds, &time), 0);
    CHECK(time.time.seconds == 2.5);
    STATUS(CAClockStop(clock), 0);
    STATUS(CAClockStop(clock), 0);
    CHECK(clockTime(clock, kCAClockTimeFormat_Seconds) >= first && clockTime(clock, kCAClockTimeFormat_Seconds) == clockTime(clock, kCAClockTimeFormat_Seconds));
    STATUS(CAClockGetStartTime(clock, kCAClockTimeFormat_Seconds, &time), 0);
    CHECK(time.time.seconds == clockTime(clock, kCAClockTimeFormat_Seconds));
    CHECK(messages.count == 3 && messages.last[1] == kCAClockMessage_Started && messages.last[2] == kCAClockMessage_Stopped);
    STATUS(CAClockArm(clock), 0);
    STATUS(CAClockDisarm(clock), 0);
    CHECK(messages.last[3] == kCAClockMessage_Armed && messages.last[4] == kCAClockMessage_Disarmed);

    // A tempo that changes, and a time code that starts later.
    CATempoMapEntry map[] = {{0, 120}, {4, 60}};
    STATUS(CAClockSetProperty(clock, kCAClockProperty_TempoMap, sizeof map, map), 0);
    STATUS(CAClockGetPropertyInfo(clock, kCAClockProperty_TempoMap, &size, NULL), 0);
    CHECK(size == sizeof map);
    CHECK(translated(clock, kCAClockTimeFormat_Seconds, 1, kCAClockTimeFormat_Beats) == 2);
    if (isOurs) CHECK(translated(clock, kCAClockTimeFormat_Seconds, 3, kCAClockTimeFormat_Beats) == 5 && translated(clock, kCAClockTimeFormat_Beats, 5, kCAClockTimeFormat_Seconds) == 3);
    value = 10;
    STATUS(CAClockSetProperty(clock, kCAClockProperty_SMPTEOffset, sizeof value, &value), 0);
    CHECK(translated(clock, kCAClockTimeFormat_Seconds, 1, kCAClockTimeFormat_SMPTESeconds) == 11 && translated(clock, kCAClockTimeFormat_SMPTESeconds, 12, kCAClockTimeFormat_Seconds) == 2);
    value = 0;
    STATUS(CAClockSetProperty(clock, kCAClockProperty_SMPTEOffset, sizeof value, &value), 0);

    // Hours, minutes, seconds, frames and their parts for the same time, in each format.
    static const SInt16 codes[8][5] = {{1, 1, 1, 12, 19}, {1, 1, 1, 12, 60}, {1, 1, 5, 5, 24}, {1, 1, 1, 15, 24}, {1, 1, 1, 15, 24}, {1, 1, 5, 5, 24}, {1, 1, 1, 30, 48}, {1, 1, 1, 30, 48}};
    for (word = 0; word < 8; word++) {
        STATUS(CAClockSetProperty(clock, kCAClockProperty_SMPTEFormat, 4, &word), 0);
        SMPTETime film = {0};
        STATUS(CAClockSecondsToSMPTETime(clock, 3661.51, 80, &film), 0);
        const SInt16 *code = codes[word];
        CHECK(film.mHours == code[0] && film.mMinutes == code[1] && film.mSeconds == code[2] && film.mFrames == code[3] && film.mSubframes == code[4]);
        CHECK(film.mType == word && film.mSubframeDivisor == 80);
        STATUS(CAClockSMPTETimeToSeconds(clock, &film, &value), 0);
        CHECK(CLOSE(value, 3661.51, 1. / 24 / 80));
    }

    CAMeterTrackEntry meter[] = {{0, 4, 4}, {8, 3, 4}};
    STATUS(CAClockSetProperty(clock, kCAClockProperty_MeterTrack, sizeof meter, meter), 0);
    static const double places[][4] = {{0, 1, 1, 0}, {1.5, 1, 2, 240}, {7.75, 2, 4, 360}, {8, 3, 1, 0}, {11.25, 4, 1, 120}, {-1, 0, 4, 0}};
    for (int i = 0; i < 6; i++) {
        CABarBeatTime bar = {0};
        STATUS(CAClockBeatsToBarBeatTime(clock, places[i][0], 480, &bar), 0);
        CHECK(bar.bar == places[i][1] && bar.beat == places[i][2] && bar.subbeat == places[i][3]);
        STATUS(CAClockBarBeatTimeToBeats(clock, &bar, &value), 0);
        CHECK(value == places[i][0]);
    }
    STATUS(CAClockRemoveListener(clock, toldClock, &messages), 0);
    int count = messages.count;
    STATUS(CAClockStart(clock), 0);
    CHECK(messages.count == count);
    STATUS(CAClockSetCurrentTempo(clock, 60, NULL), 0);
    STATUS(CAClockGetCurrentTempo(clock, &value, NULL), 0);
    CHECK(value == 60);
    STATUS(CAClockDispose(clock), 0);
    STATUS(CAClockDispose(NULL), kAudio_ParamError);
}

#endif

// MARK: - Sounds of the system

static CFURLRef shortSound(void) {
    static NSURL *url;
    if (url) return (__bridge CFURLRef)url;
    url = place(@"short.wav");
    AudioStreamBasicDescription format = pcm(24000, 1, 16, packed16);
    AudioFileID file = NULL;
    SInt16 samples[2400];
    for (int i = 0; i < 2400; i++) samples[i] = 8000;
    UInt32 size = sizeof samples;
    STATUS(AudioFileCreateWithURL((__bridge CFURLRef)url, kAudioFileWAVEType, &format, kAudioFileFlags_EraseFile, &file), 0);
    STATUS(AudioFileWriteBytes(file, false, 0, &size, samples), 0);
    STATUS(AudioFileClose(file), 0);
    return (__bridge CFURLRef)url;
}
static void testSystemSounds(void) {
    SystemSoundID sound = 7, other = 7;
    STATUS(AudioServicesCreateSystemSoundID((__bridge CFURLRef)place(@"none.wav"), &sound), kAudioServicesSystemSoundUnspecifiedError);
    CHECK(sound == 7);
    [@"this is no sound at all" writeToURL:place(@"text.wav") atomically:YES encoding:NSASCIIStringEncoding error:NULL];
    STATUS(AudioServicesCreateSystemSoundID((__bridge CFURLRef)place(@"text.wav"), &sound), kAudioFileUnsupportedFileTypeError);
    STATUS(AudioServicesCreateSystemSoundID(shortSound(), &sound), 0);
    STATUS(AudioServicesCreateSystemSoundID(shortSound(), &other), 0);
    CHECK(sound > 4096 && other != sound);

    UInt32 size = 9, value = 9;
    Boolean isWritable = false;
    STATUS(AudioServicesGetPropertyInfo(kAudioServicesPropertyIsUISound, 4, &sound, &size, &isWritable), 0);
    CHECK(size == 4 && isWritable);
    STATUS(AudioServicesGetPropertyInfo(unknown, 4, &sound, &size, &isWritable), kAudioServicesUnsupportedPropertyError);
    CHECK(size == 0 && !isWritable);
    size = 4;
    STATUS(AudioServicesGetProperty(kAudioServicesPropertyIsUISound, 4, &sound, &size, &value), 0);
    CHECK(value == 1);
    STATUS(AudioServicesGetProperty(kAudioServicesPropertyCompletePlaybackIfAppDies, 4, &sound, &size, &value), 0);
    CHECK(value == 0);
    value = 1;
    STATUS(AudioServicesSetProperty(kAudioServicesPropertyCompletePlaybackIfAppDies, 4, &sound, 4, &value), 0);
    value = 0;
    STATUS(AudioServicesGetProperty(kAudioServicesPropertyCompletePlaybackIfAppDies, 4, &sound, &size, &value), 0);
    CHECK(value == 1);
    size = 2;
    STATUS(AudioServicesGetProperty(kAudioServicesPropertyIsUISound, 4, &sound, &size, &value), kAudioServicesBadPropertySizeError);
    size = 4;
    STATUS(AudioServicesGetProperty(unknown, 4, &sound, &size, &value), kAudioServicesSystemSoundUnspecifiedError);
    STATUS(AudioServicesSetProperty(unknown, 4, &sound, 4, &value), kAudioServicesUnsupportedPropertyError);
    STATUS(AudioServicesDisposeSystemSoundID(other), 0);
    STATUS(AudioServicesDisposeSystemSoundID(other), kAudioServicesSystemSoundUnspecifiedError);
    STATUS(AudioServicesGetProperty(kAudioServicesPropertyIsUISound, 4, &other, &size, &value), kAudioServicesSystemSoundUnspecifiedError);
    STATUS(AudioServicesDisposeSystemSoundID(sound), 0);

    CFStringRef name = NULL;
    CFArrayRef instruments = NULL;
    if (isOurs) STATUS(CopyNameFromSoundBank(shortSound(), &name), -43);
    STATUS(CopyInstrumentInfoFromSoundBank((__bridge CFURLRef)place(@"none.dls"), &instruments), -43);
}
static void soundEnded(SystemSoundID sound, void *context) { ++*(_Atomic int *)context; }
static void testPlayedSounds(void) {
    SystemSoundID sound = 0;
    static _Atomic int ended, blocks;
    int before = mockHeard ? mockHeard() : 0;
    STATUS(AudioServicesCreateSystemSoundID(shortSound(), &sound), 0);
    STATUS(AudioServicesAddSystemSoundCompletion(sound, NULL, NULL, soundEnded, &ended), 0);
    AudioServicesPlaySystemSound(sound);
    waitFor(&ended, 1);
    CHECK(ended == 1);
    // A tenth of a second, at the rate of the loudspeaker.
    if (mockHeard) CHECK(abs(mockHeard() - before - 4800) < 200);
    AudioServicesPlayAlertSoundWithCompletion(sound, ^{ blocks++; });
    waitFor(&ended, 2);
    CHECK(ended == 2 && blocks == 1);
    AudioServicesRemoveSystemSoundCompletion(sound);
    AudioServicesPlaySystemSoundWithCompletion(sound, ^{ blocks++; });
    waitFor(&blocks, 2);
    CHECK(ended == 2);
    STATUS(AudioServicesDisposeSystemSoundID(sound), 0);
    // A sound that there isn't has ended at once.
    AudioServicesPlaySystemSoundWithCompletion(sound, ^{ blocks++; });
    waitFor(&blocks, 3);
    CHECK(blocks == 3);
}
/// A sequence without a graph of its own is played by the usual instrument, on the usual output.
static void testPlayedMusic(void) {
    MusicSequence sequence = NULL;
    MusicPlayer player = NULL;
    static struct Told told;
    STATUS(NewMusicSequence(&sequence), 0);
    MusicTrack track = trackOf(sequence, 2, .5);
    union { MusicEventUserData event; UInt8 bytes[8]; } user = {.bytes = {3, 0, 0, 0, 1, 2, 3}};
    STATUS(MusicTrackNewUserEvent(track, .4, &user.event), 0);
    STATUS(MusicSequenceSetUserCallback(sequence, toldUser, &told), 0);
    STATUS(NewMusicPlayer(&player), 0);
    STATUS(MusicPlayerSetSequence(player, sequence), 0);
    int before = mockHeard ? mockHeard() : 0;
    STATUS(MusicPlayerStart(player), 0);
    waitFor(&told.count, 1);
    CHECK(told.count == 1);
    UInt64 host = 0;
    STATUS(MusicPlayerGetHostTimeForBeats(player, .4, &host), 0);
    CHECK(llabs((long long)(mach_absolute_time() - host)) < 24000000);
    STATUS(MusicPlayerStop(player), 0);
    if (mockHeard) CHECK(mockHeard() > before + 4000 && mockOpen() == 0);
    STATUS(DisposeMusicPlayer(player), 0);
    STATUS(DisposeMusicSequence(sequence), 0);
}
#if TARGET_OS_OSX
static void testHardwareServices(void) {
    AudioObjectPropertyAddress address = {kAudioHardwarePropertyDefaultOutputDevice, kAudioObjectPropertyScopeGlobal, 0};
    AudioObjectID device = 0;
    UInt32 size = 0;
    Boolean isSettable = false;
    CHECK(AudioHardwareServiceHasProperty(kAudioObjectSystemObject, &address));
    STATUS(AudioHardwareServiceGetPropertyDataSize(kAudioObjectSystemObject, &address, 0, NULL, &size), 0);
    CHECK(size == 4);
    STATUS(AudioHardwareServiceGetPropertyData(kAudioObjectSystemObject, &address, 0, NULL, &size, &device), 0);
    STATUS(AudioHardwareServiceIsPropertySettable(kAudioObjectSystemObject, &address, &isSettable), 0);
    address.mSelector = unknown;
    CHECK(!AudioHardwareServiceHasProperty(kAudioObjectSystemObject, &address));
    STATUS(AudioHardwareServiceGetPropertyDataSize(kAudioObjectSystemObject, &address, 0, NULL, &size), kAudioHardwareUnknownPropertyError);
}
#else
static void toldSession(void *context, AudioSessionPropertyID property, UInt32 size, const void *value) { *(UInt32 *)context = size == 4 ? *(const UInt32 *)value : 0; }
static void testSessions(void) {
    UInt32 value = 0, size = 4, told = 0;
    STATUS(AudioSessionInitialize(NULL, NULL, NULL, NULL), 0);
    STATUS(AudioSessionInitialize(NULL, NULL, NULL, NULL), kAudioSessionAlreadyInitialized);
    STATUS(AudioSessionGetProperty(kAudioSessionProperty_AudioCategory, &size, &value), 0);
    CHECK(value == kAudioSessionCategory_SoloAmbientSound);
    STATUS(AudioSessionAddPropertyListener(kAudioSessionProperty_AudioCategory, toldSession, &told), 0);
    value = kAudioSessionCategory_MediaPlayback;
    STATUS(AudioSessionSetProperty(kAudioSessionProperty_AudioCategory, 4, &value), 0);
    CHECK(told == kAudioSessionCategory_MediaPlayback);
    STATUS(AudioSessionRemovePropertyListenerWithUserData(kAudioSessionProperty_AudioCategory, toldSession, &told), 0);
    value = kAudioSessionCategory_AmbientSound;
    STATUS(AudioSessionSetProperty(kAudioSessionProperty_AudioCategory, 4, &value), 0);
    CHECK(told == kAudioSessionCategory_MediaPlayback);
    STATUS(AudioSessionSetProperty(kAudioSessionProperty_AudioCategory, 2, &value), kAudioSessionBadPropertySizeError);
    STATUS(AudioSessionSetProperty(kAudioSessionProperty_CurrentHardwareSampleRate, 4, &value), kAudioSessionUnsupportedPropertyError);
    Float64 rate = 0;
    STATUS(AudioSessionGetPropertySize(kAudioSessionProperty_CurrentHardwareSampleRate, &size), 0);
    STATUS(AudioSessionGetProperty(kAudioSessionProperty_CurrentHardwareSampleRate, &size, &rate), 0);
    CHECK(size == 8 && rate > 0);
    CFStringRef route = NULL;
    size = sizeof route;
    STATUS(AudioSessionGetProperty(kAudioSessionProperty_AudioRoute, &size, &route), 0);
    CHECK([CFBridgingRelease(route) isEqual:(__bridge id)kAudioSessionOutputRoute_BuiltInSpeaker]);
    STATUS(AudioSessionSetActive(true), 0);
    STATUS(AudioSessionSetActiveWithFlags(false, kAudioSessionSetActiveFlag_NotifyOthersOnDeactivation), 0);
}
#endif

int main(void) {
    @autoreleasepool {
        Dl_info library;
        isOurs = dladdr((void *)AudioConverterNew, &library) && strncmp(library.dli_fname, "/System", 7) != 0;
        // The engine for AAC and Apple Lossless is there on macOS only.
        testFormats();
        testFormatLists();
        testChannelLayouts();
        testConversion();
        testRates();
        testConverterProperties();
        testCodedAudio(kAudioFormatAppleIMA4, 700);
#if TARGET_OS_OSX
        testCodedAudio(kAudioFormatMPEG4AAC, 400);
        testCodedAudio(kAudioFormatAppleLossless, 0);
#endif
        testFileOfSamples(kAudioFileWAVEType, pcm(44100, 2, 16, packed16), @"a.wav");
        testFileOfSamples(kAudioFileWAVEType, pcm(48000, 1, 32, float32), @"b.wav");
        testFileOfSamples(kAudioFileAIFFType, pcm(44100, 2, 24, packed16 | kAudioFormatFlagIsBigEndian), @"a.aiff");
        testFileOfSamples(kAudioFileAIFCType, pcm(22050, 1, 32, float32 | kAudioFormatFlagIsBigEndian), @"a.aifc");
        testFileOfSamples(kAudioFileCAFType, pcm(44100, 2, 32, float32), @"a.caf");
        testFileOfSamples(kAudioFileNextType, pcm(8000, 1, 16, packed16 | kAudioFormatFlagIsBigEndian), @"a.au");
        testFilesThatAreNone();
        testFilesBehindFunctions();
        testKindsOfFile();
        testConvertedFile(kAudioFileWAVEType, kAudioFormatLinearPCM, @"c.wav", 0);
        testConvertedFile(kAudioFileCAFType, kAudioFormatAppleIMA4, @"c.caf", 700);
#if TARGET_OS_OSX
        testConvertedFile(kAudioFileM4AType, kAudioFormatMPEG4AAC, @"c.m4a", 600);
        testConvertedFile(kAudioFileM4AType, kAudioFormatAppleLossless, @"d.m4a", 0);
#endif
        testStream(@"a.wav", kAudioFileWAVEType, NO);
        testStream(@"a.aifc", kAudioFileAIFCType, NO);
        testStream(@"c.caf", kAudioFileCAFType, NO);
#if TARGET_OS_OSX
        testStream(@"c.m4a", kAudioFileM4AType, YES);
#endif
        testComponents();
        testRegisteredComponents();
        testUnits();
        testMixers();
        testListeners();
        testGraphs();
        testQueueProperties();
        testOfflineQueue();
        testSequences();
        testEvents();
        testPlayers();
        testSystemSounds();
#if TARGET_OS_OSX
        testClock();
        testHardwareServices();
#endif
        if (isOurs) {
            findMock();
            testPlayedQueue();
            testRecordingQueue();
            testPlayedSounds();
            testPlayedMusic();
#if !TARGET_OS_OSX
            testSessions();
#endif
        }
        [NSFileManager.defaultManager removeItemAtURL:place(nil) error:NULL];
    }
    printf("%d passed, %d failed\n", passed, failed);
    return failed != 0;
}
