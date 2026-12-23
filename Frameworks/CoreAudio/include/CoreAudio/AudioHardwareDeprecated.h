#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertyScope {
    /// The side of a device that records.
    kAudioDevicePropertyScopeInput = kAudioObjectPropertyScopeInput,
    /// The side of a device that plays.
    kAudioDevicePropertyScopeOutput = kAudioObjectPropertyScopeOutput,
    /// The way from what a device records to what it plays.
    kAudioDevicePropertyScopePlayThrough = kAudioObjectPropertyScopePlayThrough
};
#else

enum {
    /// The side of a device that records.
    kAudioDevicePropertyScopeInput = kAudioObjectPropertyScopeInput,
    /// The side of a device that plays.
    kAudioDevicePropertyScopeOutput = kAudioObjectPropertyScopeOutput,
    /// The way from what a device records to what it plays.
    kAudioDevicePropertyScopePlayThrough = kAudioObjectPropertyScopePlayThrough
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    /// Any property, for listeners.
    kAudioPropertyWildcardPropertyID = kAudioObjectPropertySelectorWildcard
};
#else

enum {
    /// Any property, for listeners.
    kAudioPropertyWildcardPropertyID = kAudioObjectPropertySelectorWildcard
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : unsigned char {
    kAudioPropertyWildcardSection = 255
};
#else

enum {
    kAudioPropertyWildcardSection = 255
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertyElement {
    /// Any channel, for listeners.
    kAudioPropertyWildcardChannel = kAudioObjectPropertyElementWildcard
};
#else

enum {
    /// Any channel, for listeners.
    kAudioPropertyWildcardChannel = kAudioObjectPropertyElementWildcard
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioISubOwnerControlClassID = 'atch'
};
#else

enum {
    kAudioISubOwnerControlClassID = 'atch'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioLevelControlPropertyDecibelsToScalarTransferFunction = 'lctf'
};
#else

enum {
    kAudioLevelControlPropertyDecibelsToScalarTransferFunction = 'lctf'
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AudioLevelControlTransferFunction : UInt32;
typedef enum AudioLevelControlTransferFunction AudioLevelControlTransferFunction;

enum AudioLevelControlTransferFunction : UInt32 {
    kAudioLevelControlTranferFunctionLinear = 0,
    kAudioLevelControlTranferFunction1Over3 = 1,
    kAudioLevelControlTranferFunction1Over2 = 2,
    kAudioLevelControlTranferFunction3Over4 = 3,
    kAudioLevelControlTranferFunction3Over2 = 4,
    kAudioLevelControlTranferFunction2Over1 = 5,
    kAudioLevelControlTranferFunction3Over1 = 6,
    kAudioLevelControlTranferFunction4Over1 = 7,
    kAudioLevelControlTranferFunction5Over1 = 8,
    kAudioLevelControlTranferFunction6Over1 = 9,
    kAudioLevelControlTranferFunction7Over1 = 10,
    kAudioLevelControlTranferFunction8Over1 = 11,
    kAudioLevelControlTranferFunction9Over1 = 12,
    kAudioLevelControlTranferFunction10Over1 = 13,
    kAudioLevelControlTranferFunction11Over1 = 14,
    kAudioLevelControlTranferFunction12Over1 = 15
};
#else
typedef UInt32 AudioLevelControlTransferFunction;

enum {
    kAudioLevelControlTranferFunctionLinear = 0,
    kAudioLevelControlTranferFunction1Over3 = 1,
    kAudioLevelControlTranferFunction1Over2 = 2,
    kAudioLevelControlTranferFunction3Over4 = 3,
    kAudioLevelControlTranferFunction3Over2 = 4,
    kAudioLevelControlTranferFunction2Over1 = 5,
    kAudioLevelControlTranferFunction3Over1 = 6,
    kAudioLevelControlTranferFunction4Over1 = 7,
    kAudioLevelControlTranferFunction5Over1 = 8,
    kAudioLevelControlTranferFunction6Over1 = 9,
    kAudioLevelControlTranferFunction7Over1 = 10,
    kAudioLevelControlTranferFunction8Over1 = 11,
    kAudioLevelControlTranferFunction9Over1 = 12,
    kAudioLevelControlTranferFunction10Over1 = 13,
    kAudioLevelControlTranferFunction11Over1 = 14,
    kAudioLevelControlTranferFunction12Over1 = 15
};
#endif
/// Which property of the hardware, as four characters.
typedef AudioObjectPropertySelector AudioHardwarePropertyID;
/// Called after a property of the hardware changed.
typedef OSStatus (*AudioHardwarePropertyListenerProc)(AudioHardwarePropertyID, void * _Nullable);

#define kAudioHardwareRunLoopMode "com.apple.audio.CoreAudio"
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    /// A run loop for listeners. Kept, and not used: they have a queue of their own.
    kAudioHardwarePropertyRunLoop = 'rnlp',
    /// Finds a device by a UID, with a translation that has it and room for the device.
    kAudioHardwarePropertyDeviceForUID = 'duid',
    /// Finds a plug-in by a bundle identifier, with a translation.
    kAudioHardwarePropertyPlugInForBundleID = 'pibi',
    /// The older name for whether this process is the first of those that share its audio.
    kAudioHardwarePropertyProcessIsMaster API_DEPRECATED("No longer supported.", macos(10.0, 12.0), ios(2.0, 15.0), watchos(1.0, 8.0), tvos(9.0, 15.0)) = 'mast'
};
#else

enum {
    /// A run loop for listeners. Kept, and not used: they have a queue of their own.
    kAudioHardwarePropertyRunLoop = 'rnlp',
    /// Finds a device by a UID, with a translation that has it and room for the device.
    kAudioHardwarePropertyDeviceForUID = 'duid',
    /// Finds a plug-in by a bundle identifier, with a translation.
    kAudioHardwarePropertyPlugInForBundleID = 'pibi',
    /// The older name for whether this process is the first of those that share its audio.
    kAudioHardwarePropertyProcessIsMaster API_DEPRECATED("No longer supported.", macos(10.0, 12.0), ios(2.0, 15.0), watchos(1.0, 8.0), tvos(9.0, 15.0)) = 'mast'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioHardwarePropertyBootChimeVolumeScalar = 'bbvs',
    kAudioHardwarePropertyBootChimeVolumeDecibels = 'bbvd',
    kAudioHardwarePropertyBootChimeVolumeRangeDecibels = 'bbd#',
    kAudioHardwarePropertyBootChimeVolumeScalarToDecibels = 'bv2d',
    kAudioHardwarePropertyBootChimeVolumeDecibelsToScalar = 'bd2v',
    kAudioHardwarePropertyBootChimeVolumeDecibelsToScalarTransferFunction = 'bvtf'
};
#else

enum {
    kAudioHardwarePropertyBootChimeVolumeScalar = 'bbvs',
    kAudioHardwarePropertyBootChimeVolumeDecibels = 'bbvd',
    kAudioHardwarePropertyBootChimeVolumeRangeDecibels = 'bbd#',
    kAudioHardwarePropertyBootChimeVolumeScalarToDecibels = 'bv2d',
    kAudioHardwarePropertyBootChimeVolumeDecibelsToScalar = 'bd2v',
    kAudioHardwarePropertyBootChimeVolumeDecibelsToScalarTransferFunction = 'bvtf'
};
#endif
/// Adds a source to the run loop of the hardware. There is none, so that nothing happens.
extern OSStatus AudioHardwareAddRunLoopSource(CFRunLoopSourceRef _Nonnull inRunLoopSource) API_DEPRECATED("No longer supported.", macos(10.3, 10.7));
/// Removes a source from the run loop of the hardware.
extern OSStatus AudioHardwareRemoveRunLoopSource(CFRunLoopSourceRef _Nonnull inRunLoopSource) API_DEPRECATED("No longer supported.", macos(10.3, 10.7));
/// The size of a property of the hardware, and whether it can be set.
extern OSStatus AudioHardwareGetPropertyInfo(AudioHardwarePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Copies the value of a property of the hardware.
extern OSStatus AudioHardwareGetProperty(AudioHardwarePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Sets a property of the hardware.
extern OSStatus AudioHardwareSetProperty(AudioHardwarePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Has a function called whenever a property of the hardware changes.
extern OSStatus AudioHardwareAddPropertyListener(AudioHardwarePropertyID inPropertyID, AudioHardwarePropertyListenerProc _Nonnull inProc, void * _Nullable inClientData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Takes back a function that was added for a property of the hardware.
extern OSStatus AudioHardwareRemovePropertyListener(AudioHardwarePropertyID inPropertyID, AudioHardwarePropertyListenerProc _Nonnull inProc) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Tells devices apart.
typedef AudioObjectID AudioDeviceID;
/// Which property of a device or stream, as four characters.
typedef AudioObjectPropertySelector AudioDevicePropertyID;
/// Called after a property of a device changed.
typedef OSStatus (*AudioDevicePropertyListenerProc)(AudioDeviceID, UInt32, Boolean, AudioDevicePropertyID, void * _Nullable);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectID {
    /// No device.
    kAudioDeviceUnknown = kAudioObjectUnknown
};
#else

enum {
    /// No device.
    kAudioDeviceUnknown = kAudioObjectUnknown
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioDeviceTransportTypeAutoAggregate = 'fgrp',
    kAudioDeviceTransportTypeContinuityCapture API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0)) = 'ccap'
};
#else

enum {
    kAudioDeviceTransportTypeAutoAggregate = 'fgrp',
    kAudioDeviceTransportTypeContinuityCapture API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0)) = 'ccap'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioDevicePropertyVolumeDecibelsToScalarTransferFunction = 'vctf',
    kAudioDevicePropertyPlayThruVolumeDecibelsToScalarTransferFunction = 'mvtf',
    kAudioDevicePropertyDriverShouldOwniSub = 'isub',
    kAudioDevicePropertySubVolumeDecibelsToScalarTransferFunction = 'svtf'
};
#else

enum {
    kAudioDevicePropertyVolumeDecibelsToScalarTransferFunction = 'vctf',
    kAudioDevicePropertyPlayThruVolumeDecibelsToScalarTransferFunction = 'mvtf',
    kAudioDevicePropertyDriverShouldOwniSub = 'isub',
    kAudioDevicePropertySubVolumeDecibelsToScalarTransferFunction = 'svtf'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    /// The name of the device, as characters.
    kAudioDevicePropertyDeviceName = 'name',
    /// The name of the device, as a string to release.
    kAudioDevicePropertyDeviceNameCFString = kAudioObjectPropertyName,
    /// Who made the device, as characters.
    kAudioDevicePropertyDeviceManufacturer = 'makr',
    /// Who made the device, as a string to release.
    kAudioDevicePropertyDeviceManufacturerCFString = kAudioObjectPropertyManufacturer,
    kAudioDevicePropertyRegisterBufferList = 'rbuf',
    /// How many bytes there are to a cycle.
    kAudioDevicePropertyBufferSize = 'bsiz',
    /// The least and the most bytes a cycle can have.
    kAudioDevicePropertyBufferSizeRange = 'bsz#',
    kAudioDevicePropertyChannelName = 'chnm',
    kAudioDevicePropertyChannelNameCFString = kAudioObjectPropertyElementName,
    kAudioDevicePropertyChannelCategoryName = 'ccnm',
    /// What kind of channel it is, as a string to release.
    kAudioDevicePropertyChannelCategoryNameCFString = kAudioObjectPropertyElementCategoryName,
    kAudioDevicePropertyChannelNumberName = 'cnnm',
    /// The number of the channel, as a string to release.
    kAudioDevicePropertyChannelNumberNameCFString = kAudioObjectPropertyElementNumberName,
    /// Whether several processes can use the device at once.
    kAudioDevicePropertySupportsMixing = 0x6d69783f,
    /// The format of the device's stream.
    kAudioDevicePropertyStreamFormat = 'sfmt',
    /// The formats the device's stream can have.
    kAudioDevicePropertyStreamFormats = 'sfm#',
    /// Asks whether the stream can have the format in the value.
    kAudioDevicePropertyStreamFormatSupported = 0x73666d3f,
    /// Turns the format in the value into the nearest one the stream can have.
    kAudioDevicePropertyStreamFormatMatch = 'sfmm',
    kAudioDevicePropertyDataSourceNameForID = 'sscn',
    kAudioDevicePropertyClockSourceNameForID = 'cscn',
    kAudioDevicePropertyPlayThruDestinationNameForID = 'mddn',
    kAudioDevicePropertyChannelNominalLineLevelNameForID = 'cnlv',
    kAudioDevicePropertyHighPassFilterSettingNameForID = 'chip'
};
#else

enum {
    /// The name of the device, as characters.
    kAudioDevicePropertyDeviceName = 'name',
    /// The name of the device, as a string to release.
    kAudioDevicePropertyDeviceNameCFString = kAudioObjectPropertyName,
    /// Who made the device, as characters.
    kAudioDevicePropertyDeviceManufacturer = 'makr',
    /// Who made the device, as a string to release.
    kAudioDevicePropertyDeviceManufacturerCFString = kAudioObjectPropertyManufacturer,
    kAudioDevicePropertyRegisterBufferList = 'rbuf',
    /// How many bytes there are to a cycle.
    kAudioDevicePropertyBufferSize = 'bsiz',
    /// The least and the most bytes a cycle can have.
    kAudioDevicePropertyBufferSizeRange = 'bsz#',
    kAudioDevicePropertyChannelName = 'chnm',
    kAudioDevicePropertyChannelNameCFString = kAudioObjectPropertyElementName,
    kAudioDevicePropertyChannelCategoryName = 'ccnm',
    /// What kind of channel it is, as a string to release.
    kAudioDevicePropertyChannelCategoryNameCFString = kAudioObjectPropertyElementCategoryName,
    kAudioDevicePropertyChannelNumberName = 'cnnm',
    /// The number of the channel, as a string to release.
    kAudioDevicePropertyChannelNumberNameCFString = kAudioObjectPropertyElementNumberName,
    /// Whether several processes can use the device at once.
    kAudioDevicePropertySupportsMixing = 0x6d69783f,
    /// The format of the device's stream.
    kAudioDevicePropertyStreamFormat = 'sfmt',
    /// The formats the device's stream can have.
    kAudioDevicePropertyStreamFormats = 'sfm#',
    /// Asks whether the stream can have the format in the value.
    kAudioDevicePropertyStreamFormatSupported = 0x73666d3f,
    /// Turns the format in the value into the nearest one the stream can have.
    kAudioDevicePropertyStreamFormatMatch = 'sfmm',
    kAudioDevicePropertyDataSourceNameForID = 'sscn',
    kAudioDevicePropertyClockSourceNameForID = 'cscn',
    kAudioDevicePropertyPlayThruDestinationNameForID = 'mddn',
    kAudioDevicePropertyChannelNominalLineLevelNameForID = 'cnlv',
    kAudioDevicePropertyHighPassFilterSettingNameForID = 'chip'
};
#endif
/// Adds a function for the cycles of a device, whose address is its ID.
extern OSStatus AudioDeviceAddIOProc(AudioDeviceID inDevice, AudioDeviceIOProc _Nonnull inProc, void * _Nullable inClientData) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
/// Stops and removes a function that was added with its address as its ID.
extern OSStatus AudioDeviceRemoveIOProc(AudioDeviceID inDevice, AudioDeviceIOProc _Nonnull inProc) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
/// Reads samples without a function for cycles. Always fails: it is unsupported.
extern OSStatus AudioDeviceRead(AudioDeviceID inDevice, const AudioTimeStamp * _Nonnull inStartTime, AudioBufferList * _Nonnull outData) API_DEPRECATED("No longer supported.", macos(10.1, 10.5));
/// The size of a property of a device, and whether it can be set.
extern OSStatus AudioDeviceGetPropertyInfo(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Copies the value of a property of a device.
extern OSStatus AudioDeviceGetProperty(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Sets a property of a device, at once.
extern OSStatus AudioDeviceSetProperty(AudioDeviceID inDevice, const AudioTimeStamp * _Nullable inWhen, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Has a function called whenever a property of a device changes.
extern OSStatus AudioDeviceAddPropertyListener(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, AudioDevicePropertyListenerProc _Nonnull inProc, void * _Nullable inClientData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Takes back a function that was added for a property of a device.
extern OSStatus AudioDeviceRemovePropertyListener(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, AudioDevicePropertyListenerProc _Nonnull inProc) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#define kAudioAggregateDeviceMasterSubDeviceKey "master"
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioAggregateDevicePropertyMasterSubDevice API_DEPRECATED("No longer supported.", macos(10.0, 12.0), ios(2.0, 15.0), watchos(1.0, 8.0), tvos(9.0, 15.0)) = kAudioAggregateDevicePropertyMainSubDevice
};
#else

enum {
    kAudioAggregateDevicePropertyMasterSubDevice API_DEPRECATED("No longer supported.", macos(10.0, 12.0), ios(2.0, 15.0), watchos(1.0, 8.0), tvos(9.0, 15.0)) = kAudioAggregateDevicePropertyMainSubDevice
};
#endif
/// Tells streams apart.
typedef AudioObjectID AudioStreamID;
/// Called after a property of a stream changed.
typedef OSStatus (*AudioStreamPropertyListenerProc)(AudioStreamID, UInt32, AudioDevicePropertyID, void * _Nullable);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectID {
    /// No stream.
    kAudioStreamUnknown = kAudioObjectUnknown
};
#else

enum {
    /// No stream.
    kAudioStreamUnknown = kAudioObjectUnknown
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    /// The device of the stream.
    kAudioStreamPropertyOwningDevice = kAudioObjectPropertyOwner,
    /// The formats the hardware could have.
    kAudioStreamPropertyPhysicalFormats = 'pft#',
    /// Asks whether the hardware can have the format in the value.
    kAudioStreamPropertyPhysicalFormatSupported = 0x7066743f,
    /// Turns the format in the value into the nearest one the hardware can have.
    kAudioStreamPropertyPhysicalFormatMatch = 'pftm'
};
#else

enum {
    /// The device of the stream.
    kAudioStreamPropertyOwningDevice = kAudioObjectPropertyOwner,
    /// The formats the hardware could have.
    kAudioStreamPropertyPhysicalFormats = 'pft#',
    /// Asks whether the hardware can have the format in the value.
    kAudioStreamPropertyPhysicalFormatSupported = 0x7066743f,
    /// Turns the format in the value into the nearest one the hardware can have.
    kAudioStreamPropertyPhysicalFormatMatch = 'pftm'
};
#endif
/// The size of a property of a stream, and whether it can be set.
extern OSStatus AudioStreamGetPropertyInfo(AudioStreamID inStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_DEPRECATED("No longer supported.", macos(10.1, 10.6));
/// Copies the value of a property of a stream.
extern OSStatus AudioStreamGetProperty(AudioStreamID inStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_DEPRECATED("No longer supported.", macos(10.1, 10.6));
/// Sets a property of a stream, at once.
extern OSStatus AudioStreamSetProperty(AudioStreamID inStream, const AudioTimeStamp * _Nullable inWhen, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_DEPRECATED("No longer supported.", macos(10.1, 10.6));
/// Has a function called whenever a property of a stream changes.
extern OSStatus AudioStreamAddPropertyListener(AudioStreamID inStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, AudioStreamPropertyListenerProc _Nonnull inProc, void * _Nullable inClientData) API_DEPRECATED("No longer supported.", macos(10.1, 10.6));
/// Takes back a function that was added for a property of a stream.
extern OSStatus AudioStreamRemovePropertyListener(AudioStreamID inStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, AudioStreamPropertyListenerProc _Nonnull inProc) API_DEPRECATED("No longer supported.", macos(10.1, 10.6));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioBootChimeVolumeControlClassID = 'pram'
};
#else

enum {
    kAudioBootChimeVolumeControlClassID = 'pram'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioControlPropertyVariant = 'cvar'
};
#else

enum {
    kAudioControlPropertyVariant = 'cvar'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioClockSourceControlPropertyItemKind = kAudioSelectorControlPropertyItemKind
};
#else

enum {
    kAudioClockSourceControlPropertyItemKind = kAudioSelectorControlPropertyItemKind
};
#endif

#define kAudioEndPointDeviceMasterEndPointKey "master"

#ifdef __cplusplus
}
#endif
