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
    kAudioDevicePropertyScopeInput = kAudioObjectPropertyScopeInput,
    kAudioDevicePropertyScopeOutput = kAudioObjectPropertyScopeOutput,
    kAudioDevicePropertyScopePlayThrough = kAudioObjectPropertyScopePlayThrough
};
#else

enum {
    kAudioDevicePropertyScopeInput = kAudioObjectPropertyScopeInput,
    kAudioDevicePropertyScopeOutput = kAudioObjectPropertyScopeOutput,
    kAudioDevicePropertyScopePlayThrough = kAudioObjectPropertyScopePlayThrough
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioPropertyWildcardPropertyID = kAudioObjectPropertySelectorWildcard
};
#else

enum {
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
    kAudioPropertyWildcardChannel = kAudioObjectPropertyElementWildcard
};
#else

enum {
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
typedef AudioObjectPropertySelector AudioHardwarePropertyID;
typedef OSStatus (*AudioHardwarePropertyListenerProc)(AudioHardwarePropertyID, void * _Nullable);

#define kAudioHardwareRunLoopMode "com.apple.audio.CoreAudio"
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioHardwarePropertyRunLoop = 'rnlp',
    kAudioHardwarePropertyDeviceForUID = 'duid',
    kAudioHardwarePropertyPlugInForBundleID = 'pibi',
    kAudioHardwarePropertyProcessIsMaster API_DEPRECATED("No longer supported.", macos(10.0, 12.0), ios(2.0, 15.0), watchos(1.0, 8.0), tvos(9.0, 15.0)) = 'mast'
};
#else

enum {
    kAudioHardwarePropertyRunLoop = 'rnlp',
    kAudioHardwarePropertyDeviceForUID = 'duid',
    kAudioHardwarePropertyPlugInForBundleID = 'pibi',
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
extern OSStatus AudioHardwareAddRunLoopSource(CFRunLoopSourceRef _Nonnull inRunLoopSource) API_DEPRECATED("No longer supported.", macos(10.3, 10.7));
extern OSStatus AudioHardwareRemoveRunLoopSource(CFRunLoopSourceRef _Nonnull inRunLoopSource) API_DEPRECATED("No longer supported.", macos(10.3, 10.7));
extern OSStatus AudioHardwareGetPropertyInfo(AudioHardwarePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus AudioHardwareGetProperty(AudioHardwarePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus AudioHardwareSetProperty(AudioHardwarePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus AudioHardwareAddPropertyListener(AudioHardwarePropertyID inPropertyID, AudioHardwarePropertyListenerProc _Nonnull inProc, void * _Nullable inClientData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus AudioHardwareRemovePropertyListener(AudioHardwarePropertyID inPropertyID, AudioHardwarePropertyListenerProc _Nonnull inProc) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef AudioObjectID AudioDeviceID;
typedef AudioObjectPropertySelector AudioDevicePropertyID;
typedef OSStatus (*AudioDevicePropertyListenerProc)(AudioDeviceID, UInt32, Boolean, AudioDevicePropertyID, void * _Nullable);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectID {
    kAudioDeviceUnknown = kAudioObjectUnknown
};
#else

enum {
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
    kAudioDevicePropertyDeviceName = 'name',
    kAudioDevicePropertyDeviceNameCFString = kAudioObjectPropertyName,
    kAudioDevicePropertyDeviceManufacturer = 'makr',
    kAudioDevicePropertyDeviceManufacturerCFString = kAudioObjectPropertyManufacturer,
    kAudioDevicePropertyRegisterBufferList = 'rbuf',
    kAudioDevicePropertyBufferSize = 'bsiz',
    kAudioDevicePropertyBufferSizeRange = 'bsz#',
    kAudioDevicePropertyChannelName = 'chnm',
    kAudioDevicePropertyChannelNameCFString = kAudioObjectPropertyElementName,
    kAudioDevicePropertyChannelCategoryName = 'ccnm',
    kAudioDevicePropertyChannelCategoryNameCFString = kAudioObjectPropertyElementCategoryName,
    kAudioDevicePropertyChannelNumberName = 'cnnm',
    kAudioDevicePropertyChannelNumberNameCFString = kAudioObjectPropertyElementNumberName,
    kAudioDevicePropertySupportsMixing = 0x6d69783f,
    kAudioDevicePropertyStreamFormat = 'sfmt',
    kAudioDevicePropertyStreamFormats = 'sfm#',
    kAudioDevicePropertyStreamFormatSupported = 0x73666d3f,
    kAudioDevicePropertyStreamFormatMatch = 'sfmm',
    kAudioDevicePropertyDataSourceNameForID = 'sscn',
    kAudioDevicePropertyClockSourceNameForID = 'cscn',
    kAudioDevicePropertyPlayThruDestinationNameForID = 'mddn',
    kAudioDevicePropertyChannelNominalLineLevelNameForID = 'cnlv',
    kAudioDevicePropertyHighPassFilterSettingNameForID = 'chip'
};
#else

enum {
    kAudioDevicePropertyDeviceName = 'name',
    kAudioDevicePropertyDeviceNameCFString = kAudioObjectPropertyName,
    kAudioDevicePropertyDeviceManufacturer = 'makr',
    kAudioDevicePropertyDeviceManufacturerCFString = kAudioObjectPropertyManufacturer,
    kAudioDevicePropertyRegisterBufferList = 'rbuf',
    kAudioDevicePropertyBufferSize = 'bsiz',
    kAudioDevicePropertyBufferSizeRange = 'bsz#',
    kAudioDevicePropertyChannelName = 'chnm',
    kAudioDevicePropertyChannelNameCFString = kAudioObjectPropertyElementName,
    kAudioDevicePropertyChannelCategoryName = 'ccnm',
    kAudioDevicePropertyChannelCategoryNameCFString = kAudioObjectPropertyElementCategoryName,
    kAudioDevicePropertyChannelNumberName = 'cnnm',
    kAudioDevicePropertyChannelNumberNameCFString = kAudioObjectPropertyElementNumberName,
    kAudioDevicePropertySupportsMixing = 0x6d69783f,
    kAudioDevicePropertyStreamFormat = 'sfmt',
    kAudioDevicePropertyStreamFormats = 'sfm#',
    kAudioDevicePropertyStreamFormatSupported = 0x73666d3f,
    kAudioDevicePropertyStreamFormatMatch = 'sfmm',
    kAudioDevicePropertyDataSourceNameForID = 'sscn',
    kAudioDevicePropertyClockSourceNameForID = 'cscn',
    kAudioDevicePropertyPlayThruDestinationNameForID = 'mddn',
    kAudioDevicePropertyChannelNominalLineLevelNameForID = 'cnlv',
    kAudioDevicePropertyHighPassFilterSettingNameForID = 'chip'
};
#endif
extern OSStatus AudioDeviceAddIOProc(AudioDeviceID inDevice, AudioDeviceIOProc _Nonnull inProc, void * _Nullable inClientData) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
extern OSStatus AudioDeviceRemoveIOProc(AudioDeviceID inDevice, AudioDeviceIOProc _Nonnull inProc) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
extern OSStatus AudioDeviceRead(AudioDeviceID inDevice, const AudioTimeStamp * _Nonnull inStartTime, AudioBufferList * _Nonnull outData) API_DEPRECATED("No longer supported.", macos(10.1, 10.5));
extern OSStatus AudioDeviceGetPropertyInfo(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus AudioDeviceGetProperty(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus AudioDeviceSetProperty(AudioDeviceID inDevice, const AudioTimeStamp * _Nullable inWhen, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus AudioDeviceAddPropertyListener(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, AudioDevicePropertyListenerProc _Nonnull inProc, void * _Nullable inClientData) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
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
typedef AudioObjectID AudioStreamID;
typedef OSStatus (*AudioStreamPropertyListenerProc)(AudioStreamID, UInt32, AudioDevicePropertyID, void * _Nullable);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectID {
    kAudioStreamUnknown = kAudioObjectUnknown
};
#else

enum {
    kAudioStreamUnknown = kAudioObjectUnknown
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioStreamPropertyOwningDevice = kAudioObjectPropertyOwner,
    kAudioStreamPropertyPhysicalFormats = 'pft#',
    kAudioStreamPropertyPhysicalFormatSupported = 0x7066743f,
    kAudioStreamPropertyPhysicalFormatMatch = 'pftm'
};
#else

enum {
    kAudioStreamPropertyOwningDevice = kAudioObjectPropertyOwner,
    kAudioStreamPropertyPhysicalFormats = 'pft#',
    kAudioStreamPropertyPhysicalFormatSupported = 0x7066743f,
    kAudioStreamPropertyPhysicalFormatMatch = 'pftm'
};
#endif
extern OSStatus AudioStreamGetPropertyInfo(AudioStreamID inStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_DEPRECATED("No longer supported.", macos(10.1, 10.6));
extern OSStatus AudioStreamGetProperty(AudioStreamID inStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_DEPRECATED("No longer supported.", macos(10.1, 10.6));
extern OSStatus AudioStreamSetProperty(AudioStreamID inStream, const AudioTimeStamp * _Nullable inWhen, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_DEPRECATED("No longer supported.", macos(10.1, 10.6));
extern OSStatus AudioStreamAddPropertyListener(AudioStreamID inStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, AudioStreamPropertyListenerProc _Nonnull inProc, void * _Nullable inClientData) API_DEPRECATED("No longer supported.", macos(10.1, 10.6));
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
