#pragma once
#include <os/availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>

/// Tells audio objects apart.
typedef UInt32 AudioObjectID;
/// The kind of an audio object, as four characters.
typedef UInt32 AudioClassID;
/// Which property, as four characters.
typedef UInt32 AudioObjectPropertySelector;
/// Which side of an object, as four characters.
typedef UInt32 AudioObjectPropertyScope;
/// Which channel of an object, from 1. Zero is the object as a whole.
typedef UInt32 AudioObjectPropertyElement;

#ifdef __cplusplus
extern "C" {
#endif

/// A property of a side and a channel of an object.
struct AudioObjectPropertyAddress {
    AudioObjectPropertySelector mSelector;
    AudioObjectPropertyScope mScope;
    AudioObjectPropertyElement mElement;
};
typedef struct AudioObjectPropertyAddress AudioObjectPropertyAddress;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    /// All went well.
    kAudioHardwareNoError = 0,
    /// The device has to run for that.
    kAudioHardwareNotRunningError = 'stop',
    /// Something went wrong, and there is no better name for it.
    kAudioHardwareUnspecifiedError = 'what',
    /// The object doesn't have that property.
    kAudioHardwareUnknownPropertyError = 0x77686f3f,
    /// The value of the property has another size.
    kAudioHardwareBadPropertySizeError = '!siz',
    /// That can't be done, or not now.
    kAudioHardwareIllegalOperationError = 'nope',
    /// There is no such object.
    kAudioHardwareBadObjectError = '!obj',
    /// There is no such device.
    kAudioHardwareBadDeviceError = '!dev',
    /// There is no such stream.
    kAudioHardwareBadStreamError = '!str',
    /// The hardware can't do that.
    kAudioHardwareUnsupportedOperationError = 'unop',
    /// The hardware can't do that yet.
    kAudioHardwareNotReadyError = 'nrdy',
    /// The device doesn't take that format.
    kAudioDeviceUnsupportedFormatError = '!dat',
    /// Another process has the device to itself.
    kAudioDevicePermissionsError = '!hog'
};
#else

enum {
    /// All went well.
    kAudioHardwareNoError = 0,
    /// The device has to run for that.
    kAudioHardwareNotRunningError = 'stop',
    /// Something went wrong, and there is no better name for it.
    kAudioHardwareUnspecifiedError = 'what',
    /// The object doesn't have that property.
    kAudioHardwareUnknownPropertyError = 0x77686f3f,
    /// The value of the property has another size.
    kAudioHardwareBadPropertySizeError = '!siz',
    /// That can't be done, or not now.
    kAudioHardwareIllegalOperationError = 'nope',
    /// There is no such object.
    kAudioHardwareBadObjectError = '!obj',
    /// There is no such device.
    kAudioHardwareBadDeviceError = '!dev',
    /// There is no such stream.
    kAudioHardwareBadStreamError = '!str',
    /// The hardware can't do that.
    kAudioHardwareUnsupportedOperationError = 'unop',
    /// The hardware can't do that yet.
    kAudioHardwareNotReadyError = 'nrdy',
    /// The device doesn't take that format.
    kAudioDeviceUnsupportedFormatError = '!dat',
    /// Another process has the device to itself.
    kAudioDevicePermissionsError = '!hog'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectID {
    /// No object.
    kAudioObjectUnknown = 0
};
#else

enum {
    /// No object.
    kAudioObjectUnknown = 0
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertyScope {
    /// The object as a whole.
    kAudioObjectPropertyScopeGlobal = 'glob',
    /// The side that records.
    kAudioObjectPropertyScopeInput = 'inpt',
    /// The side that plays.
    kAudioObjectPropertyScopeOutput = 'outp',
    /// The way from what is recorded to what is played.
    kAudioObjectPropertyScopePlayThrough = 'ptru',
    /// All channels together.
    kAudioObjectPropertyElementMain = 0,
    /// The older name for all channels together.
    kAudioObjectPropertyElementMaster API_DEPRECATED("No longer supported.", macos(10.0, 12.0), ios(2.0, 15.0), watchos(1.0, 8.0), tvos(9.0, 15.0)) = kAudioObjectPropertyElementMain
};
#else

enum {
    /// The object as a whole.
    kAudioObjectPropertyScopeGlobal = 'glob',
    /// The side that records.
    kAudioObjectPropertyScopeInput = 'inpt',
    /// The side that plays.
    kAudioObjectPropertyScopeOutput = 'outp',
    /// The way from what is recorded to what is played.
    kAudioObjectPropertyScopePlayThrough = 'ptru',
    /// All channels together.
    kAudioObjectPropertyElementMain = 0,
    /// The older name for all channels together.
    kAudioObjectPropertyElementMaster API_DEPRECATED("No longer supported.", macos(10.0, 12.0), ios(2.0, 15.0), watchos(1.0, 8.0), tvos(9.0, 15.0)) = kAudioObjectPropertyElementMain
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    /// Any property, for listeners.
    kAudioObjectPropertySelectorWildcard = '****'
};
#else

enum {
    /// Any property, for listeners.
    kAudioObjectPropertySelectorWildcard = '****'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertyScope {
    /// Any side, for listeners.
    kAudioObjectPropertyScopeWildcard = '****'
};
#else

enum {
    /// Any side, for listeners.
    kAudioObjectPropertyScopeWildcard = '****'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertyElement {
    /// Any channel, for listeners.
    kAudioObjectPropertyElementWildcard = 4294967295U
};
#else

enum {
    /// Any channel, for listeners.
    kAudioObjectPropertyElementWildcard = 4294967295U
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    /// Any class.
    kAudioObjectClassIDWildcard = '****'
};
#else

enum {
    /// Any class.
    kAudioObjectClassIDWildcard = '****'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    /// The class that all others come from.
    kAudioObjectClassID = 'aobj'
};
#else

enum {
    /// The class that all others come from.
    kAudioObjectClassID = 'aobj'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    /// The class that the object's class comes from.
    kAudioObjectPropertyBaseClass = 'bcls',
    /// The class of the object.
    kAudioObjectPropertyClass = 'clas',
    /// The object that this one belongs to.
    kAudioObjectPropertyOwner = 'stdv',
    /// A name for people, as a string to release.
    kAudioObjectPropertyName = 'lnam',
    kAudioObjectPropertyModelName = 'lmod',
    /// Who made it, as a string to release.
    kAudioObjectPropertyManufacturer = 'lmak',
    kAudioObjectPropertyElementName = 'lchn',
    /// What kind of channel it is, as a string to release.
    kAudioObjectPropertyElementCategoryName = 'lccn',
    /// The number of the channel, as a string to release.
    kAudioObjectPropertyElementNumberName = 'lcnn',
    /// The objects that belong to this one. The qualifier may name the classes wanted.
    kAudioObjectPropertyOwnedObjects = 'ownd',
    kAudioObjectPropertyIdentify = 'iden',
    kAudioObjectPropertySerialNumber = 'snum',
    kAudioObjectPropertyFirmwareVersion = 'fwvn'
};
#else

enum {
    /// The class that the object's class comes from.
    kAudioObjectPropertyBaseClass = 'bcls',
    /// The class of the object.
    kAudioObjectPropertyClass = 'clas',
    /// The object that this one belongs to.
    kAudioObjectPropertyOwner = 'stdv',
    /// A name for people, as a string to release.
    kAudioObjectPropertyName = 'lnam',
    kAudioObjectPropertyModelName = 'lmod',
    /// Who made it, as a string to release.
    kAudioObjectPropertyManufacturer = 'lmak',
    kAudioObjectPropertyElementName = 'lchn',
    /// What kind of channel it is, as a string to release.
    kAudioObjectPropertyElementCategoryName = 'lccn',
    /// The number of the channel, as a string to release.
    kAudioObjectPropertyElementNumberName = 'lcnn',
    /// The objects that belong to this one. The qualifier may name the classes wanted.
    kAudioObjectPropertyOwnedObjects = 'ownd',
    kAudioObjectPropertyIdentify = 'iden',
    kAudioObjectPropertySerialNumber = 'snum',
    kAudioObjectPropertyFirmwareVersion = 'fwvn'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioPlugInClassID = 'aplg'
};
#else

enum {
    kAudioPlugInClassID = 'aplg'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioPlugInPropertyBundleID = 'piid',
    kAudioPlugInPropertyDeviceList = 'dev#',
    kAudioPlugInPropertyTranslateUIDToDevice = 'uidd',
    kAudioPlugInPropertyBoxList = 'box#',
    kAudioPlugInPropertyTranslateUIDToBox = 'uidb',
    kAudioPlugInPropertyClockDeviceList = 'clk#',
    kAudioPlugInPropertyTranslateUIDToClockDevice = 'uidc'
};
#else

enum {
    kAudioPlugInPropertyBundleID = 'piid',
    kAudioPlugInPropertyDeviceList = 'dev#',
    kAudioPlugInPropertyTranslateUIDToDevice = 'uidd',
    kAudioPlugInPropertyBoxList = 'box#',
    kAudioPlugInPropertyTranslateUIDToBox = 'uidb',
    kAudioPlugInPropertyClockDeviceList = 'clk#',
    kAudioPlugInPropertyTranslateUIDToClockDevice = 'uidc'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioTransportManagerClassID = 'trpm'
};
#else

enum {
    kAudioTransportManagerClassID = 'trpm'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioTransportManagerPropertyEndPointList = 'end#',
    kAudioTransportManagerPropertyTranslateUIDToEndPoint = 'uide',
    kAudioTransportManagerPropertyTransportType = 'tran'
};
#else

enum {
    kAudioTransportManagerPropertyEndPointList = 'end#',
    kAudioTransportManagerPropertyTranslateUIDToEndPoint = 'uide',
    kAudioTransportManagerPropertyTransportType = 'tran'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioBoxClassID = 'abox'
};
#else

enum {
    kAudioBoxClassID = 'abox'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioBoxPropertyBoxUID = 'buid',
    kAudioBoxPropertyTransportType = 'tran',
    kAudioBoxPropertyHasAudio = 'bhau',
    kAudioBoxPropertyHasVideo = 'bhvi',
    kAudioBoxPropertyHasMIDI = 'bhmi',
    kAudioBoxPropertyIsProtected = 'bpro',
    kAudioBoxPropertyAcquired = 'bxon',
    kAudioBoxPropertyAcquisitionFailed = 'bxof',
    kAudioBoxPropertyDeviceList = 'bdv#',
    kAudioBoxPropertyClockDeviceList = 'bcl#'
};
#else

enum {
    kAudioBoxPropertyBoxUID = 'buid',
    kAudioBoxPropertyTransportType = 'tran',
    kAudioBoxPropertyHasAudio = 'bhau',
    kAudioBoxPropertyHasVideo = 'bhvi',
    kAudioBoxPropertyHasMIDI = 'bhmi',
    kAudioBoxPropertyIsProtected = 'bpro',
    kAudioBoxPropertyAcquired = 'bxon',
    kAudioBoxPropertyAcquisitionFailed = 'bxof',
    kAudioBoxPropertyDeviceList = 'bdv#',
    kAudioBoxPropertyClockDeviceList = 'bcl#'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    /// The class of devices.
    kAudioDeviceClassID = 'adev'
};
#else

enum {
    /// The class of devices.
    kAudioDeviceClassID = 'adev'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioDeviceTransportTypeUnknown = 0,
    /// Part of the machine.
    kAudioDeviceTransportTypeBuiltIn = 'bltn',
    kAudioDeviceTransportTypeAggregate = 'grup',
    kAudioDeviceTransportTypeVirtual = 'virt',
    kAudioDeviceTransportTypePCI = 'pci ',
    kAudioDeviceTransportTypeUSB = 'usb ',
    kAudioDeviceTransportTypeFireWire = '1394',
    kAudioDeviceTransportTypeBluetooth = 'blue',
    kAudioDeviceTransportTypeBluetoothLE = 'blea',
    kAudioDeviceTransportTypeHDMI = 'hdmi',
    kAudioDeviceTransportTypeDisplayPort = 'dprt',
    kAudioDeviceTransportTypeAirPlay = 'airp',
    kAudioDeviceTransportTypeAVB = 'eavb',
    kAudioDeviceTransportTypeThunderbolt = 'thun',
    kAudioDeviceTransportTypeContinuityCaptureWired = 'ccwd',
    kAudioDeviceTransportTypeContinuityCaptureWireless = 'ccwl',
    kAudioDeviceTransportTypeRemoteScreen = 'rscr',
    kAudioDeviceTransportTypeRemoteStreaming = 'rstr'
};
#else

enum {
    kAudioDeviceTransportTypeUnknown = 0,
    /// Part of the machine.
    kAudioDeviceTransportTypeBuiltIn = 'bltn',
    kAudioDeviceTransportTypeAggregate = 'grup',
    kAudioDeviceTransportTypeVirtual = 'virt',
    kAudioDeviceTransportTypePCI = 'pci ',
    kAudioDeviceTransportTypeUSB = 'usb ',
    kAudioDeviceTransportTypeFireWire = '1394',
    kAudioDeviceTransportTypeBluetooth = 'blue',
    kAudioDeviceTransportTypeBluetoothLE = 'blea',
    kAudioDeviceTransportTypeHDMI = 'hdmi',
    kAudioDeviceTransportTypeDisplayPort = 'dprt',
    kAudioDeviceTransportTypeAirPlay = 'airp',
    kAudioDeviceTransportTypeAVB = 'eavb',
    kAudioDeviceTransportTypeThunderbolt = 'thun',
    kAudioDeviceTransportTypeContinuityCaptureWired = 'ccwd',
    kAudioDeviceTransportTypeContinuityCaptureWireless = 'ccwl',
    kAudioDeviceTransportTypeRemoteScreen = 'rscr',
    kAudioDeviceTransportTypeRemoteStreaming = 'rstr'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioDevicePropertyConfigurationApplication = 'capp',
    /// A name for the device that stays the same, as a string to release.
    kAudioDevicePropertyDeviceUID = 'uid ',
    /// A name that devices of the same model share, as a string to release.
    kAudioDevicePropertyModelUID = 'muid',
    /// How the device is connected.
    kAudioDevicePropertyTransportType = 'tran',
    /// The devices that are parts of the same hardware, with this one.
    kAudioDevicePropertyRelatedDevices = 'akin',
    /// Devices with the same number here have the same clock, but for zero.
    kAudioDevicePropertyClockDomain = 'clkd',
    /// Whether the device is still there.
    kAudioDevicePropertyDeviceIsAlive = 'livn',
    /// Whether this process uses the device.
    kAudioDevicePropertyDeviceIsRunning = 'goin',
    /// Whether the device can be the one for programs that don't choose.
    kAudioDevicePropertyDeviceCanBeDefaultDevice = 'dflt',
    /// Whether the device can be the one for sounds of the system.
    kAudioDevicePropertyDeviceCanBeDefaultSystemDevice = 'sflt',
    /// The delay of the device, in frames.
    kAudioDevicePropertyLatency = 'ltnc',
    /// The streams of a scope.
    kAudioDevicePropertyStreams = 'stm#',
    /// The controls of the object: none.
    kAudioObjectPropertyControlList = 'ctrl',
    /// How many frames ahead of the hardware one has to stay.
    kAudioDevicePropertySafetyOffset = 'saft',
    /// The rate the device is set to.
    kAudioDevicePropertyNominalSampleRate = 'nsrt',
    /// The rates the device can be set to.
    kAudioDevicePropertyAvailableNominalSampleRates = 'nsr#',
    kAudioDevicePropertyIcon = 'icon',
    /// Whether programs should leave the device out of their lists.
    kAudioDevicePropertyIsHidden = 'hidn',
    /// The two channels to play stereo on, from 1.
    kAudioDevicePropertyPreferredChannelsForStereo = 'dch2',
    /// Which channel is which.
    kAudioDevicePropertyPreferredChannelLayout = 'srnd',
    /// Whether the settings of controls should be kept for the next time.
    kAudioDevicePropertyWantsControlsRestored = 'resc',
    /// Whether the formats should be kept for the next time.
    kAudioDevicePropertyWantsStreamFormatsRestored = 'resf'
};
#else

enum {
    kAudioDevicePropertyConfigurationApplication = 'capp',
    /// A name for the device that stays the same, as a string to release.
    kAudioDevicePropertyDeviceUID = 'uid ',
    /// A name that devices of the same model share, as a string to release.
    kAudioDevicePropertyModelUID = 'muid',
    /// How the device is connected.
    kAudioDevicePropertyTransportType = 'tran',
    /// The devices that are parts of the same hardware, with this one.
    kAudioDevicePropertyRelatedDevices = 'akin',
    /// Devices with the same number here have the same clock, but for zero.
    kAudioDevicePropertyClockDomain = 'clkd',
    /// Whether the device is still there.
    kAudioDevicePropertyDeviceIsAlive = 'livn',
    /// Whether this process uses the device.
    kAudioDevicePropertyDeviceIsRunning = 'goin',
    /// Whether the device can be the one for programs that don't choose.
    kAudioDevicePropertyDeviceCanBeDefaultDevice = 'dflt',
    /// Whether the device can be the one for sounds of the system.
    kAudioDevicePropertyDeviceCanBeDefaultSystemDevice = 'sflt',
    /// The delay of the device, in frames.
    kAudioDevicePropertyLatency = 'ltnc',
    /// The streams of a scope.
    kAudioDevicePropertyStreams = 'stm#',
    /// The controls of the object: none.
    kAudioObjectPropertyControlList = 'ctrl',
    /// How many frames ahead of the hardware one has to stay.
    kAudioDevicePropertySafetyOffset = 'saft',
    /// The rate the device is set to.
    kAudioDevicePropertyNominalSampleRate = 'nsrt',
    /// The rates the device can be set to.
    kAudioDevicePropertyAvailableNominalSampleRates = 'nsr#',
    kAudioDevicePropertyIcon = 'icon',
    /// Whether programs should leave the device out of their lists.
    kAudioDevicePropertyIsHidden = 'hidn',
    /// The two channels to play stereo on, from 1.
    kAudioDevicePropertyPreferredChannelsForStereo = 'dch2',
    /// Which channel is which.
    kAudioDevicePropertyPreferredChannelLayout = 'srnd',
    /// Whether the settings of controls should be kept for the next time.
    kAudioDevicePropertyWantsControlsRestored = 'resc',
    /// Whether the formats should be kept for the next time.
    kAudioDevicePropertyWantsStreamFormatsRestored = 'resf'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioClockDeviceClassID = 'aclk'
};
#else

enum {
    kAudioClockDeviceClassID = 'aclk'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioClockDevicePropertyDeviceUID = 'cuid',
    kAudioClockDevicePropertyTransportType = 'tran',
    kAudioClockDevicePropertyClockDomain = 'clkd',
    kAudioClockDevicePropertyDeviceIsAlive = 'livn',
    kAudioClockDevicePropertyDeviceIsRunning = 'goin',
    kAudioClockDevicePropertyLatency = 'ltnc',
    kAudioClockDevicePropertyControlList = 'ctrl',
    kAudioClockDevicePropertyNominalSampleRate = 'nsrt',
    kAudioClockDevicePropertyAvailableNominalSampleRates = 'nsr#'
};
#else

enum {
    kAudioClockDevicePropertyDeviceUID = 'cuid',
    kAudioClockDevicePropertyTransportType = 'tran',
    kAudioClockDevicePropertyClockDomain = 'clkd',
    kAudioClockDevicePropertyDeviceIsAlive = 'livn',
    kAudioClockDevicePropertyDeviceIsRunning = 'goin',
    kAudioClockDevicePropertyLatency = 'ltnc',
    kAudioClockDevicePropertyControlList = 'ctrl',
    kAudioClockDevicePropertyNominalSampleRate = 'nsrt',
    kAudioClockDevicePropertyAvailableNominalSampleRates = 'nsr#'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioEndPointDeviceClassID = 'edev'
};
#else

enum {
    kAudioEndPointDeviceClassID = 'edev'
};
#endif

#define kAudioEndPointDeviceUIDKey "uid"
#define kAudioEndPointDeviceNameKey "name"
#define kAudioEndPointDeviceEndPointListKey "endpoints"
#define kAudioEndPointDeviceMainEndPointKey "main"
#define kAudioEndPointDeviceIsPrivateKey "private"
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioEndPointDevicePropertyComposition = 'acom',
    kAudioEndPointDevicePropertyEndPointList = 'agrp',
    kAudioEndPointDevicePropertyIsPrivate = 'priv'
};
#else

enum {
    kAudioEndPointDevicePropertyComposition = 'acom',
    kAudioEndPointDevicePropertyEndPointList = 'agrp',
    kAudioEndPointDevicePropertyIsPrivate = 'priv'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioEndPointClassID = 'endp'
};
#else

enum {
    kAudioEndPointClassID = 'endp'
};
#endif

#define kAudioEndPointUIDKey "uid"
#define kAudioEndPointNameKey "name"
#define kAudioEndPointInputChannelsKey "channels-in"
#define kAudioEndPointOutputChannelsKey "channels-out"

/// A format, and the rates it can have.
struct AudioStreamRangedDescription {
    AudioStreamBasicDescription mFormat;
    AudioValueRange mSampleRateRange;
};
typedef struct AudioStreamRangedDescription AudioStreamRangedDescription;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    /// The class of streams.
    kAudioStreamClassID = 'astr'
};
#else

enum {
    /// The class of streams.
    kAudioStreamClassID = 'astr'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioStreamTerminalTypeUnknown = 0,
    kAudioStreamTerminalTypeLine = 'line',
    kAudioStreamTerminalTypeDigitalAudioInterface = 'spdf',
    /// A loudspeaker.
    kAudioStreamTerminalTypeSpeaker = 'spkr',
    kAudioStreamTerminalTypeHeadphones = 'hdph',
    kAudioStreamTerminalTypeLFESpeaker = 'lfes',
    kAudioStreamTerminalTypeReceiverSpeaker = 'rspk',
    /// A microphone.
    kAudioStreamTerminalTypeMicrophone = 'micr',
    kAudioStreamTerminalTypeHeadsetMicrophone = 'hmic',
    kAudioStreamTerminalTypeReceiverMicrophone = 'rmic',
    kAudioStreamTerminalTypeTTY = 'tty_',
    kAudioStreamTerminalTypeHDMI = 'hdmi',
    kAudioStreamTerminalTypeDisplayPort = 'dprt'
};
#else

enum {
    kAudioStreamTerminalTypeUnknown = 0,
    kAudioStreamTerminalTypeLine = 'line',
    kAudioStreamTerminalTypeDigitalAudioInterface = 'spdf',
    /// A loudspeaker.
    kAudioStreamTerminalTypeSpeaker = 'spkr',
    kAudioStreamTerminalTypeHeadphones = 'hdph',
    kAudioStreamTerminalTypeLFESpeaker = 'lfes',
    kAudioStreamTerminalTypeReceiverSpeaker = 'rspk',
    /// A microphone.
    kAudioStreamTerminalTypeMicrophone = 'micr',
    kAudioStreamTerminalTypeHeadsetMicrophone = 'hmic',
    kAudioStreamTerminalTypeReceiverMicrophone = 'rmic',
    kAudioStreamTerminalTypeTTY = 'tty_',
    kAudioStreamTerminalTypeHDMI = 'hdmi',
    kAudioStreamTerminalTypeDisplayPort = 'dprt'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    /// Whether the stream is used in cycles. Kept, and not acted on.
    kAudioStreamPropertyIsActive = 'sact',
    /// 0 for a stream that plays, and 1 for one that records.
    kAudioStreamPropertyDirection = 'sdir',
    /// What is at the other end.
    kAudioStreamPropertyTerminalType = 'term',
    /// The channel of the device that is the first of the stream.
    kAudioStreamPropertyStartingChannel = 'schn',
    /// What the stream adds to the delay of the device, in frames.
    kAudioStreamPropertyLatency = kAudioDevicePropertyLatency,
    /// The format that functions get and give samples in.
    kAudioStreamPropertyVirtualFormat = 'sfmt',
    /// The formats that functions could get and give samples in.
    kAudioStreamPropertyAvailableVirtualFormats = 'sfma',
    /// The format of the hardware.
    kAudioStreamPropertyPhysicalFormat = 'pft ',
    /// The formats the hardware could have.
    kAudioStreamPropertyAvailablePhysicalFormats = 'pfta'
};
#else

enum {
    /// Whether the stream is used in cycles. Kept, and not acted on.
    kAudioStreamPropertyIsActive = 'sact',
    /// 0 for a stream that plays, and 1 for one that records.
    kAudioStreamPropertyDirection = 'sdir',
    /// What is at the other end.
    kAudioStreamPropertyTerminalType = 'term',
    /// The channel of the device that is the first of the stream.
    kAudioStreamPropertyStartingChannel = 'schn',
    /// What the stream adds to the delay of the device, in frames.
    kAudioStreamPropertyLatency = kAudioDevicePropertyLatency,
    /// The format that functions get and give samples in.
    kAudioStreamPropertyVirtualFormat = 'sfmt',
    /// The formats that functions could get and give samples in.
    kAudioStreamPropertyAvailableVirtualFormats = 'sfma',
    /// The format of the hardware.
    kAudioStreamPropertyPhysicalFormat = 'pft ',
    /// The formats the hardware could have.
    kAudioStreamPropertyAvailablePhysicalFormats = 'pfta'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioControlClassID = 'actl'
};
#else

enum {
    kAudioControlClassID = 'actl'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioControlPropertyScope = 'cscp',
    kAudioControlPropertyElement = 'celm'
};
#else

enum {
    kAudioControlPropertyScope = 'cscp',
    kAudioControlPropertyElement = 'celm'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioSliderControlClassID = 'sldr'
};
#else

enum {
    kAudioSliderControlClassID = 'sldr'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioSliderControlPropertyValue = 'sdrv',
    kAudioSliderControlPropertyRange = 'sdrr'
};
#else

enum {
    kAudioSliderControlPropertyValue = 'sdrv',
    kAudioSliderControlPropertyRange = 'sdrr'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioLevelControlClassID = 'levl',
    kAudioVolumeControlClassID = 'vlme',
    kAudioLFEVolumeControlClassID = 'subv'
};
#else

enum {
    kAudioLevelControlClassID = 'levl',
    kAudioVolumeControlClassID = 'vlme',
    kAudioLFEVolumeControlClassID = 'subv'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioLevelControlPropertyScalarValue = 'lcsv',
    kAudioLevelControlPropertyDecibelValue = 'lcdv',
    kAudioLevelControlPropertyDecibelRange = 'lcdr',
    kAudioLevelControlPropertyConvertScalarToDecibels = 'lcsd',
    kAudioLevelControlPropertyConvertDecibelsToScalar = 'lcds'
};
#else

enum {
    kAudioLevelControlPropertyScalarValue = 'lcsv',
    kAudioLevelControlPropertyDecibelValue = 'lcdv',
    kAudioLevelControlPropertyDecibelRange = 'lcdr',
    kAudioLevelControlPropertyConvertScalarToDecibels = 'lcsd',
    kAudioLevelControlPropertyConvertDecibelsToScalar = 'lcds'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioBooleanControlClassID = 'togl',
    kAudioMuteControlClassID = 'mute',
    kAudioSoloControlClassID = 'solo',
    kAudioJackControlClassID = 'jack',
    kAudioLFEMuteControlClassID = 'subm',
    kAudioPhantomPowerControlClassID = 'phan',
    kAudioPhaseInvertControlClassID = 'phsi',
    kAudioClipLightControlClassID = 'clip',
    kAudioTalkbackControlClassID = 'talb',
    kAudioListenbackControlClassID = 'lsnb'
};
#else

enum {
    kAudioBooleanControlClassID = 'togl',
    kAudioMuteControlClassID = 'mute',
    kAudioSoloControlClassID = 'solo',
    kAudioJackControlClassID = 'jack',
    kAudioLFEMuteControlClassID = 'subm',
    kAudioPhantomPowerControlClassID = 'phan',
    kAudioPhaseInvertControlClassID = 'phsi',
    kAudioClipLightControlClassID = 'clip',
    kAudioTalkbackControlClassID = 'talb',
    kAudioListenbackControlClassID = 'lsnb'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioBooleanControlPropertyValue = 'bcvl'
};
#else

enum {
    kAudioBooleanControlPropertyValue = 'bcvl'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioSelectorControlClassID = 'slct',
    kAudioDataSourceControlClassID = 'dsrc',
    kAudioDataDestinationControlClassID = 'dest',
    kAudioClockSourceControlClassID = 'clck',
    kAudioLineLevelControlClassID = 'nlvl',
    kAudioHighPassFilterControlClassID = 'hipf'
};
#else

enum {
    kAudioSelectorControlClassID = 'slct',
    kAudioDataSourceControlClassID = 'dsrc',
    kAudioDataDestinationControlClassID = 'dest',
    kAudioClockSourceControlClassID = 'clck',
    kAudioLineLevelControlClassID = 'nlvl',
    kAudioHighPassFilterControlClassID = 'hipf'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioSelectorControlPropertyCurrentItem = 'scci',
    kAudioSelectorControlPropertyAvailableItems = 'scai',
    kAudioSelectorControlPropertyItemName = 'scin',
    kAudioSelectorControlPropertyItemKind = 'clkk'
};
#else

enum {
    kAudioSelectorControlPropertyCurrentItem = 'scci',
    kAudioSelectorControlPropertyAvailableItems = 'scai',
    kAudioSelectorControlPropertyItemName = 'scin',
    kAudioSelectorControlPropertyItemKind = 'clkk'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioSelectorControlItemKindSpacer = 'spcr'
};
#else

enum {
    kAudioSelectorControlItemKindSpacer = 'spcr'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioClockSourceItemKindInternal = 'int '
};
#else

enum {
    kAudioClockSourceItemKindInternal = 'int '
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioStereoPanControlClassID = 'span'
};
#else

enum {
    kAudioStereoPanControlClassID = 'span'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioStereoPanControlPropertyValue = 'spcv',
    kAudioStereoPanControlPropertyPanningChannels = 'spcc'
};
#else

enum {
    kAudioStereoPanControlPropertyValue = 'spcv',
    kAudioStereoPanControlPropertyPanningChannels = 'spcc'
};
#endif

#ifdef __cplusplus
}
#endif
