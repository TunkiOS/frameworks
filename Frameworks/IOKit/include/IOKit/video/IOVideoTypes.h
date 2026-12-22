#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>
#include <mach/message.h>

#ifdef __cplusplus
extern "C" {
#endif

struct IOVideoDeviceNotification {
    UInt32 mObjectID;
    UInt32 mNotificationID;
    UInt32 mNotificationArgument1;
    UInt32 mNotificationArgument2;
    UInt64 mNotificationArgument3;
    UInt64 mNotificationArgument4;
};
typedef struct IOVideoDeviceNotification IOVideoDeviceNotification;

struct IOVideoDeviceNotificationMessage {
    mach_msg_header_t mMessageHeader;
    UInt32 mClientData;
    UInt32 mNumberNotifications;
    IOVideoDeviceNotification mNotifications[1];
};
typedef struct IOVideoDeviceNotificationMessage IOVideoDeviceNotificationMessage;

enum {
    kIOVideoDeviceNotificationID_ControlValueChanged = 'cval',
    kIOVideoDeviceNotificationID_ControlRangeChanged = 'crng'
};

struct IOVideoStreamDescription {
    UInt32 mVideoCodecType;
    UInt32 mVideoCodecFlags;
    UInt32 mWidth;
    UInt32 mHeight;
    UInt32 mReserved1;
    UInt32 mReserved2;
};
typedef struct IOVideoStreamDescription IOVideoStreamDescription;

enum {
    kIOVideoControlScopeGlobal = 'glob',
    kIOVideoControlScopeInput = 'inpt',
    kIOVideoControlScopeOutput = 'outp',
    kIOVideoControlScopePlayThrough = 'ptru',
    kIOVideoControlElementMaster = 0
};

enum {
    kIOVideoControlBaseClassIDBoolean = 'togl',
    kIOVideoControlBaseClassIDSelector = 'slct',
    kIOVideoControlBaseClassIDFeature = 'ftct'
};

enum {
    kIOVideoBooleanControlClassIDJack = 'jack',
    kIOVideoBooleanControlClassIDDirection = 'dire'
};

enum {
    kIOVideoSelectorControlClassIDDataSource = 'dsrc',
    kIOVideoSelectorControlClassIDDataDestination = 'dest'
};

enum {
    kIOVideoFeatureControlClassIDBlackLevel = 'bklv',
    kIOVideoFeatureControlClassIDWhiteLevel = 'whlv',
    kIOVideoFeatureControlClassIDHue = 'hue ',
    kIOVideoFeatureControlClassIDSaturation = 'satu',
    kIOVideoFeatureControlClassIDContrast = 'ctst',
    kIOVideoFeatureControlClassIDSharpness = 'shrp',
    kIOVideoFeatureControlClassIDBrightness = 'brit',
    kIOVideoFeatureControlClassIDGain = 'gain',
    kIOVideoFeatureControlClassIDIris = 'iris',
    kIOVideoFeatureControlClassIDShutter = 'shtr',
    kIOVideoFeatureControlClassIDExposure = 'xpsr',
    kIOVideoFeatureControlClassIDWhiteBalanceU = 'whbu',
    kIOVideoFeatureControlClassIDWhiteBalanceV = 'whbv',
    kIOVideoFeatureControlClassIDGamma = 'gmma',
    kIOVideoFeatureControlClassIDTemperature = 'temp',
    kIOVideoFeatureControlClassIDZoom = 'zoom',
    kIOVideoFeatureControlClassIDFocus = 'fcus',
    kIOVideoFeatureControlClassIDPan = 'pan ',
    kIOVideoFeatureControlClassIDTilt = 'tilt',
    kIOVideoFeatureControlClassIDOpticalFilter = 'opft',
    kIOVideoFeatureControlClassIDBacklightCompensation = 'bklt',
    kIOVideoFeatureControlClassIDPowerLineFrequency = 'pwfq'
};

#define kIOVideoDevice_ClassName "IOVideoDevice"
#define kIOVideoDeviceKey_DeviceName "device name"
#define kIOVideoDeviceKey_DeviceManufacturer "device manufacturer"
#define kIOVideoDeviceKey_DeviceUID "device UID"
#define kIOVideoDeviceKey_IOEngineIsRunning "is running"
#define kIOVideoDeviceKey_InputLatency "input latency"
#define kIOVideoDeviceKey_OutputLatency "output latency"
#define kIOVideoDeviceKey_InputStreamList "input streams"
#define kIOVideoDeviceKey_OutputStreamList "output streams"
#define kIOVideoDeviceKey_ControlList "controls"
#define kIOVideoStreamKey_StreamID "stream ID"
#define kIOVideoStreamKey_StartingDeviceChannelNumber "starting channel"
#define kIOVideoStreamKey_BufferMappingOptions "buffer mapping options"
#define kIOVideoStreamKey_CurrentFormat "current format"
#define kIOVideoStreamKey_AvailableFormats "available formats"
#define kIOVideoControlKey_ControlID "control ID"
#define kIOVideoControlKey_BaseClass "base class"
#define kIOVideoControlKey_Class "class"
#define kIOVideoControlKey_Scope "scope"
#define kIOVideoControlKey_Element "element"
#define kIOVideoControlKey_IsReadOnly "read only"
#define kIOVideoControlKey_Variant "variant"
#define kIOVideoControlKey_Name "name"
#define kIOVideoControlKey_Value "value"
#define kIOVideoSelectorControlKey_SelectorMap "selectors"
#define kIOVideoSelectorControlSelectorMapItemKey_Value "value"
#define kIOVideoSelectorControlSelectorMapItemKey_Name "name"
#define kIOVideoSelectorControlSelectorMapItemKey_Kind "kind"
#define kIOVideoStreamFormatKey_CodecType "codec type"
#define kIOVideoStreamFormatKey_CodecFlags "codec flags"
#define kIOVideoStreamFormatKey_Width "width"
#define kIOVideoStreamFormatKey_Height "height"

#ifdef __cplusplus
}
#endif
