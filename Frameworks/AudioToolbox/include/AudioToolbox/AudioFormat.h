#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>

typedef UInt32 AudioFormatPropertyID;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AudioPanningMode : UInt32;
typedef enum AudioPanningMode AudioPanningMode;

enum AudioPanningMode : UInt32 {
    kPanningMode_SoundField = 3,
    kPanningMode_VectorBasedPanning = 4
};
#else
typedef UInt32 AudioPanningMode;

enum {
    kPanningMode_SoundField = 3,
    kPanningMode_VectorBasedPanning = 4
};
#endif

/// Where between some channels a sound should be.
struct AudioPanningInfo {
    AudioPanningMode mPanningMode;
    UInt32 mCoordinateFlags;
    Float32 mCoordinates[3];
    Float32 mGainScale;
    const AudioChannelLayout * _Nonnull mOutputChannelMap;
};
typedef struct AudioPanningInfo AudioPanningInfo;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AudioBalanceFadeType : UInt32;
typedef enum AudioBalanceFadeType AudioBalanceFadeType;

enum AudioBalanceFadeType : UInt32 {
    kAudioBalanceFadeType_MaxUnityGain = 0,
    kAudioBalanceFadeType_EqualPower = 1
};
#else
typedef UInt32 AudioBalanceFadeType;

enum {
    kAudioBalanceFadeType_MaxUnityGain = 0,
    kAudioBalanceFadeType_EqualPower = 1
};
#endif

/// Where between left and right, front and back a sound should be.
struct AudioBalanceFade {
    Float32 mLeftRightBalance;
    Float32 mBackFrontFade;
    AudioBalanceFadeType mType;
    const AudioChannelLayout * _Nonnull mChannelLayout;
};
typedef struct AudioBalanceFade AudioBalanceFade;

/// A format and what its decoder needs to know.
struct AudioFormatInfo {
    AudioStreamBasicDescription mASBD;
    const void * _Nonnull mMagicCookie;
    UInt32 mMagicCookieSize;
};
typedef struct AudioFormatInfo AudioFormatInfo;

/// A format, what its decoder needs to know, and which decoder.
struct ExtendedAudioFormatInfo {
    AudioStreamBasicDescription mASBD;
    const void * _Nullable mMagicCookie;
    UInt32 mMagicCookieSize;
    AudioClassDescription mClassDescription;
};
typedef struct ExtendedAudioFormatInfo ExtendedAudioFormatInfo;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioFormatPropertyID {
    /// Fills in what a format's name settles about it.
    kAudioFormatProperty_FormatInfo = 'fmti',
    /// A format in words.
    kAudioFormatProperty_FormatName = 'fnam',
    /// The formats that can be encoded.
    kAudioFormatProperty_EncodeFormatIDs = 'acof',
    /// The formats that can be decoded.
    kAudioFormatProperty_DecodeFormatIDs = 'acif',
    /// The formats that the same sound can be played as.
    kAudioFormatProperty_FormatList = 'flst',
    /// The format that an MPEG-4 descriptor tells of.
    kAudioFormatProperty_ASBDFromESDS = 'essd',
    /// The channels that an MPEG-4 descriptor tells of.
    kAudioFormatProperty_ChannelLayoutFromESDS = 'escl',
    kAudioFormatProperty_OutputFormatList = 'ofls',
    /// The first of some formats that can be decoded here.
    kAudioFormatProperty_FirstPlayableFormatFromList = 'fpfl',
    /// Whether packets have different sizes.
    kAudioFormatProperty_FormatIsVBR = 'fvbr',
    /// Whether the size of each packet has to be told.
    kAudioFormatProperty_FormatIsExternallyFramed = 'fexf',
    /// Whether some packets need others.
    kAudioFormatProperty_FormatEmploysDependentPackets = 'fdep',
    /// Whether the sound is locked.
    kAudioFormatProperty_FormatIsEncrypted = 'cryp',
    /// The encoders for a format.
    kAudioFormatProperty_Encoders = 'aven',
    /// The decoders for a format.
    kAudioFormatProperty_Decoders = 'avde',
    /// The bit rates that a format can be encoded with.
    kAudioFormatProperty_AvailableEncodeBitRates = 'aebr',
    /// The sample rates that a format can be encoded with.
    kAudioFormatProperty_AvailableEncodeSampleRates = 'aesr',
    kAudioFormatProperty_AvailableEncodeChannelLayoutTags = 'aecl',
    kAudioFormatProperty_AvailableEncodeNumberChannels = 'avnc',
    kAudioFormatProperty_AvailableDecodeNumberChannels = 'adnc',
    kAudioFormatProperty_ASBDFromMPEGPacket = 'admp',
    /// The channels of a layout as single bits.
    kAudioFormatProperty_BitmapForLayoutTag = 'bmtg',
    kAudioFormatProperty_MatrixMixMap = 'mmap',
    /// Which channel of one layout belongs to each of another.
    kAudioFormatProperty_ChannelMap = 'chmp',
    /// How many channels a layout has.
    kAudioFormatProperty_NumberOfChannelsForLayout = 'nchm',
    /// Whether two layouts have the same channels in the same order.
    kAudioFormatProperty_AreChannelLayoutsEquivalent = 'cheq',
    kAudioFormatProperty_ChannelLayoutHash = 'chha',
    /// Whether a layout makes sense.
    kAudioFormatProperty_ValidateChannelLayout = 'vacl',
    /// The channels of a layout one by one, from its tag.
    kAudioFormatProperty_ChannelLayoutForTag = 'cmpl',
    /// The tag of a layout that lists its channels.
    kAudioFormatProperty_TagForChannelLayout = 'cmpt',
    /// What a layout is called, with its channels.
    kAudioFormatProperty_ChannelLayoutName = 'lonm',
    /// What a layout is called.
    kAudioFormatProperty_ChannelLayoutSimpleName = 'lsnm',
    /// The layout with the channels of some bits.
    kAudioFormatProperty_ChannelLayoutForBitmap = 'cmpb',
    /// What a channel is called.
    kAudioFormatProperty_ChannelName = 'cnam',
    /// A letter or a few for a channel.
    kAudioFormatProperty_ChannelShortName = 'csnm',
    /// The layouts that have so many channels.
    kAudioFormatProperty_TagsForNumberOfChannels = 'tagc',
    kAudioFormatProperty_PanningMatrix = 'panm',
    kAudioFormatProperty_BalanceFade = 'balf',
    /// How long the ID3 tag at the start of some bytes is.
    kAudioFormatProperty_ID3TagSize = 'id3s',
    kAudioFormatProperty_ID3TagToDictionary = 'id3d'
};
#else

enum {
    /// Fills in what a format's name settles about it.
    kAudioFormatProperty_FormatInfo = 'fmti',
    /// A format in words.
    kAudioFormatProperty_FormatName = 'fnam',
    /// The formats that can be encoded.
    kAudioFormatProperty_EncodeFormatIDs = 'acof',
    /// The formats that can be decoded.
    kAudioFormatProperty_DecodeFormatIDs = 'acif',
    /// The formats that the same sound can be played as.
    kAudioFormatProperty_FormatList = 'flst',
    /// The format that an MPEG-4 descriptor tells of.
    kAudioFormatProperty_ASBDFromESDS = 'essd',
    /// The channels that an MPEG-4 descriptor tells of.
    kAudioFormatProperty_ChannelLayoutFromESDS = 'escl',
    kAudioFormatProperty_OutputFormatList = 'ofls',
    /// The first of some formats that can be decoded here.
    kAudioFormatProperty_FirstPlayableFormatFromList = 'fpfl',
    /// Whether packets have different sizes.
    kAudioFormatProperty_FormatIsVBR = 'fvbr',
    /// Whether the size of each packet has to be told.
    kAudioFormatProperty_FormatIsExternallyFramed = 'fexf',
    /// Whether some packets need others.
    kAudioFormatProperty_FormatEmploysDependentPackets = 'fdep',
    /// Whether the sound is locked.
    kAudioFormatProperty_FormatIsEncrypted = 'cryp',
    /// The encoders for a format.
    kAudioFormatProperty_Encoders = 'aven',
    /// The decoders for a format.
    kAudioFormatProperty_Decoders = 'avde',
    /// The bit rates that a format can be encoded with.
    kAudioFormatProperty_AvailableEncodeBitRates = 'aebr',
    /// The sample rates that a format can be encoded with.
    kAudioFormatProperty_AvailableEncodeSampleRates = 'aesr',
    kAudioFormatProperty_AvailableEncodeChannelLayoutTags = 'aecl',
    kAudioFormatProperty_AvailableEncodeNumberChannels = 'avnc',
    kAudioFormatProperty_AvailableDecodeNumberChannels = 'adnc',
    kAudioFormatProperty_ASBDFromMPEGPacket = 'admp',
    /// The channels of a layout as single bits.
    kAudioFormatProperty_BitmapForLayoutTag = 'bmtg',
    kAudioFormatProperty_MatrixMixMap = 'mmap',
    /// Which channel of one layout belongs to each of another.
    kAudioFormatProperty_ChannelMap = 'chmp',
    /// How many channels a layout has.
    kAudioFormatProperty_NumberOfChannelsForLayout = 'nchm',
    /// Whether two layouts have the same channels in the same order.
    kAudioFormatProperty_AreChannelLayoutsEquivalent = 'cheq',
    kAudioFormatProperty_ChannelLayoutHash = 'chha',
    /// Whether a layout makes sense.
    kAudioFormatProperty_ValidateChannelLayout = 'vacl',
    /// The channels of a layout one by one, from its tag.
    kAudioFormatProperty_ChannelLayoutForTag = 'cmpl',
    /// The tag of a layout that lists its channels.
    kAudioFormatProperty_TagForChannelLayout = 'cmpt',
    /// What a layout is called, with its channels.
    kAudioFormatProperty_ChannelLayoutName = 'lonm',
    /// What a layout is called.
    kAudioFormatProperty_ChannelLayoutSimpleName = 'lsnm',
    /// The layout with the channels of some bits.
    kAudioFormatProperty_ChannelLayoutForBitmap = 'cmpb',
    /// What a channel is called.
    kAudioFormatProperty_ChannelName = 'cnam',
    /// A letter or a few for a channel.
    kAudioFormatProperty_ChannelShortName = 'csnm',
    /// The layouts that have so many channels.
    kAudioFormatProperty_TagsForNumberOfChannels = 'tagc',
    kAudioFormatProperty_PanningMatrix = 'panm',
    kAudioFormatProperty_BalanceFade = 'balf',
    /// How long the ID3 tag at the start of some bytes is.
    kAudioFormatProperty_ID3TagSize = 'id3s',
    kAudioFormatProperty_ID3TagToDictionary = 'id3d'
};
#endif
/// How many bytes an answer about formats takes.
extern OSStatus AudioFormatGetPropertyInfo(AudioFormatPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nonnull outPropertyDataSize) API_AVAILABLE(macos(10.3), ios(2.0), watchos(2.0), tvos(9.0));
/// Answers a question about formats.
extern OSStatus AudioFormatGetProperty(AudioFormatPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nullable ioPropertyDataSize, void * _Nullable outPropertyData) API_AVAILABLE(macos(10.3), ios(2.0), watchos(2.0), tvos(9.0));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    /// Something else went wrong.
    kAudioFormatUnspecifiedError = 'what',
    /// There is no such question.
    kAudioFormatUnsupportedPropertyError = 'prop',
    /// The answer takes another number of bytes.
    kAudioFormatBadPropertySizeError = '!siz',
    /// What the question is about has the wrong size.
    kAudioFormatBadSpecifierSizeError = '!spc',
    /// That can't be said of this format.
    kAudioFormatUnsupportedDataFormatError = 0x666d743f,
    /// There is no such format here.
    kAudioFormatUnknownFormatError = '!fmt'
};
#else

enum {
    /// Something else went wrong.
    kAudioFormatUnspecifiedError = 'what',
    /// There is no such question.
    kAudioFormatUnsupportedPropertyError = 'prop',
    /// The answer takes another number of bytes.
    kAudioFormatBadPropertySizeError = '!siz',
    /// What the question is about has the wrong size.
    kAudioFormatBadSpecifierSizeError = '!spc',
    /// That can't be said of this format.
    kAudioFormatUnsupportedDataFormatError = 0x666d743f,
    /// There is no such format here.
    kAudioFormatUnknownFormatError = '!fmt'
};
#endif

#ifdef __cplusplus
}
#endif
