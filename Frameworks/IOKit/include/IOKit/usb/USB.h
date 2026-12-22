#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>
#include <libkern/OSByteOrder.h>
#include <IOKit/usb/USBSpec.h>
#include <IOKit/usb/IOUSBHostFamilyDefinitions.h>
#include <IOKit/usb/AppleUSBDefinitions.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kUSBDeviceIDShift = 7,
    kUSBMaxDevices = 128,
    kUSBMaxDevice = kUSBMaxDevices - 1,
    kUSBDeviceIDMask = 127,
    kUSBTooManyDevicesAddress = 65534,
    kUSBPipeIDMask = 15,
    kUSBMaxPipes = 32,
    kUSBInterfaceIDShift = 8,
    kUSBMaxInterfaces = 1 << kUSBInterfaceIDShift,
    kUSBInterfaceIDMask = kUSBMaxInterfaces - 1,
    kUSBEndPtShift = 7,
    kUSBDeviceMask = ((1 << kUSBEndPtShift) - 1),
    kUSBNoPipeIdx = -1,
    kUSBUCRequestWithoutUSBNotificationMask = (1 << 30),
    kUSBEndpointTransferTypeUCMask = (1 << 7),
    kUSBStream0 = 0,
    kUSBMaxStream = 65533,
    kUSBPRimeStream = 65534,
    kUSBNoStream = 65535,
    kUSBAllStreams = 4294967295U,
    kUSBStreamIDMask = 65535,
    kUSBStreamIDAllStreamsMask = (1 << 31)
};

enum {
    kUSBRqDirnShift = kIOUSBDeviceRequestDirectionPhase,
    kUSBRqDirnMask = 1,
    kUSBRqTypeShift = kIOUSBDeviceRequestTypePhase,
    kUSBRqTypeMask = 3,
    kUSBRqRecipientMask = kIOUSBDeviceRequestRecipientMask
};

enum {
    kUSBMaxFSIsocEndpointReqCount = 1023,
    kUSBMaxHSIsocEndpointReqCount = 3072,
    kUSBMaxHSIsocFrameCount = 7168
};

enum {
    kClearDeviceFeature = (((UInt16)kUSBRqClearFeature << 8) + ((UInt16)kUSBDevice + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBOut << kUSBRqDirnShift))),
    kClearInterfaceFeature = (((UInt16)kUSBRqClearFeature << 8) + ((UInt16)kUSBInterface + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBOut << kUSBRqDirnShift))),
    kClearEndpointFeature = (((UInt16)kUSBRqClearFeature << 8) + ((UInt16)kUSBEndpoint + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBOut << kUSBRqDirnShift))),
    kGetConfiguration = (((UInt16)kUSBRqGetConfig << 8) + ((UInt16)kUSBDevice + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBIn << kUSBRqDirnShift))),
    kGetDescriptor = (((UInt16)kUSBRqGetDescriptor << 8) + ((UInt16)kUSBDevice + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBIn << kUSBRqDirnShift))),
    kGetInterface = (((UInt16)kUSBRqGetInterface << 8) + ((UInt16)kUSBInterface + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBIn << kUSBRqDirnShift))),
    kGetDeviceStatus = (((UInt16)kUSBRqGetStatus << 8) + ((UInt16)kUSBDevice + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBIn << kUSBRqDirnShift))),
    kGetInterfaceStatus = (((UInt16)kUSBRqGetStatus << 8) + ((UInt16)kUSBInterface + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBIn << kUSBRqDirnShift))),
    kGetEndpointStatus = (((UInt16)kUSBRqGetStatus << 8) + ((UInt16)kUSBEndpoint + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBIn << kUSBRqDirnShift))),
    kSetAddress = (((UInt16)kUSBRqSetAddress << 8) + ((UInt16)kUSBDevice + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBOut << kUSBRqDirnShift))),
    kSetConfiguration = (((UInt16)kUSBRqSetConfig << 8) + ((UInt16)kUSBDevice + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBOut << kUSBRqDirnShift))),
    kSetDescriptor = (((UInt16)kUSBRqSetDescriptor << 8) + ((UInt16)kUSBDevice + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBOut << kUSBRqDirnShift))),
    kSetDeviceFeature = (((UInt16)kUSBRqSetFeature << 8) + ((UInt16)kUSBDevice + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBOut << kUSBRqDirnShift))),
    kSetInterfaceFeature = (((UInt16)kUSBRqSetFeature << 8) + ((UInt16)kUSBInterface + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBOut << kUSBRqDirnShift))),
    kSetEndpointFeature = (((UInt16)kUSBRqSetFeature << 8) + ((UInt16)kUSBEndpoint + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBOut << kUSBRqDirnShift))),
    kSetInterface = (((UInt16)kUSBRqSetInterface << 8) + ((UInt16)kUSBInterface + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBOut << kUSBRqDirnShift))),
    kSyncFrame = (((UInt16)kUSBRqSyncFrame << 8) + ((UInt16)kUSBEndpoint + ((UInt16)kUSBStandard << kUSBRqTypeShift) + ((UInt16)kUSBIn << kUSBRqDirnShift)))
};

#define kCallInterfaceOpenWithGate "kCallInterfaceOpenWithGate"

typedef UInt16 USBDeviceAddress;
typedef uint32_t USBPhysicalAddress32;

struct IOUSBIsocFrame {
    IOReturn frStatus;
    UInt16 frReqCount;
    UInt16 frActCount;
};
typedef struct IOUSBIsocFrame IOUSBIsocFrame;

struct IOUSBLowLatencyIsocFrame {
    IOReturn frStatus;
    UInt16 frReqCount;
    UInt16 frActCount;
    AbsoluteTime frTimeStamp;
};
typedef struct IOUSBLowLatencyIsocFrame IOUSBLowLatencyIsocFrame;
typedef void (*IOUSBCompletionAction)(void *, void *, IOReturn, UInt32);
typedef void (*IOUSBCompletionActionWithTimeStamp)(void *, void *, IOReturn, UInt32, AbsoluteTime);
typedef void (*IOUSBIsocCompletionAction)(void *, void *, IOReturn, IOUSBIsocFrame *);
typedef void (*IOUSBLowLatencyIsocCompletionAction)(void *, void *, IOReturn, IOUSBLowLatencyIsocFrame *);

struct IOUSBCompletion {
    void *target;
    IOUSBCompletionAction action;
    void *parameter;
};
typedef struct IOUSBCompletion IOUSBCompletion;

struct IOUSBCompletionWithTimeStamp {
    void *target;
    IOUSBCompletionActionWithTimeStamp action;
    void *parameter;
};
typedef struct IOUSBCompletionWithTimeStamp IOUSBCompletionWithTimeStamp;

struct IOUSBIsocCompletion {
    void *target;
    IOUSBIsocCompletionAction action;
    void *parameter;
};
typedef struct IOUSBIsocCompletion IOUSBIsocCompletion;

struct IOUSBLowLatencyIsocCompletion {
    void *target;
    IOUSBLowLatencyIsocCompletionAction action;
    void *parameter;
};
typedef struct IOUSBLowLatencyIsocCompletion IOUSBLowLatencyIsocCompletion;

struct IOUSBMouseData {
    UInt16 buttons;
    SInt16 XDelta;
    SInt16 YDelta;
};
typedef struct IOUSBMouseData IOUSBMouseData;
typedef IOUSBMouseData *IOUSBMouseDataPtr;

struct IOUSBKeyboardData {
    UInt16 keycount;
    UInt16 usbkeycode[32];
};
typedef struct IOUSBKeyboardData IOUSBKeyboardData;
typedef IOUSBKeyboardData *IOUSBKeyboardDataPtr;

union IOUSBHIDData {
    IOUSBKeyboardData kbd;
    IOUSBMouseData mouse;
};
typedef union IOUSBHIDData IOUSBHIDData;
typedef IOUSBHIDData *IOUSBHIDDataPtr;
typedef IOUSBDeviceDescriptor *IOUSBDeviceDescriptorPtr;
typedef IOUSBDescriptorHeader *IOUSBDescriptorHeaderPtr;
typedef IOUSBBOSDescriptor *IOUSBBOSDescriptorPtr;
typedef IOUSBDeviceCapabilityDescriptorHeader *IOUSBDeviceCapabilityDescriptorHeaderPtr;
typedef IOUSBDeviceCapabilityUSB2Extension *IOUSBDeviceCapabilityUSB2ExtensionPtr;
typedef IOUSBDeviceCapabilitySuperSpeedUSB *IOUSBDeviceCapabilitySuperSpeedUSBPtr;
typedef IOUSBDeviceCapabilitySuperSpeedPlusUSB *IOUSBDeviceCapabilitySuperSpeedPlusUSBPtr;
typedef IOUSBDeviceCapabilityContainerID *IOUSBDeviceCapabilityContainerIDPtr;
typedef IOUSBPlatformCapabilityDescriptor *IOUSBPlatformCapabilityDescriptorPtr;
typedef IOUSBDeviceCapabilityBillboardAltConfig *IOUSBDeviceCapabilityBillboardAltConfigPtr;
typedef IOUSBDeviceCapabilityBillboard *IOUSBDeviceCapabilityBillboardPtr;
typedef IOUSBDeviceCapabilityBillboardAltMode *IOUSBDeviceCapabilityBillboardAltModePtr;
typedef IOUSBConfigurationDescriptor *IOUSBConfigurationDescriptorPtr;
typedef IOUSBConfigurationDescHeader *IOUSBConfigurationDescHeaderPtr;
typedef IOUSBInterfaceDescriptor *IOUSBInterfaceDescriptorPtr;
typedef IOUSBEndpointDescriptor *IOUSBEndpointDescriptorPtr;
typedef IOUSBStringDescriptor *IOUSBStringDescriptorPtr;
typedef IOUSBSuperSpeedEndpointCompanionDescriptor *IOUSBSuperSpeedEndpointCompanionDescriptorPtr;
typedef IOUSBSuperSpeedPlusIsochronousEndpointCompanionDescriptor *IOUSBSuperSpeedPlusIsochronousEndpointCompanionDescriptorPtr;
typedef UASPipeDescriptor *UASPipeDescriptorPtr;
typedef IOUSBHIDDescriptor *IOUSBHIDDescriptorPtr;
typedef IOUSBHIDReportDesc *IOUSBHIDReportDescPtr;
typedef IOUSBDeviceQualifierDescriptor *IOUSBDeviceQualifierDescriptorPtr;
typedef IOUSBDFUDescriptor *IOUSBDFUDescriptorPtr;
typedef IOUSBInterfaceAssociationDescriptor *IOUSBInterfaceAssociationDescriptorPtr;

enum {
    kIOUSBDeviceCapabilityDescriptorType = 16,
    kIOUSBDeviceCapabilityDescriptorLengthMin = 3
};

enum {
    kUSB_EPDesc_bmAttributes_TranType_Mask = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 1) | (((uint32_t)(1) << 1) - 1))),
    kUSB_EPDesc_bmAttributes_TranType_Shift = (0),
    kUSB_EPDesc_bmAttributes_SyncType_Mask = (~(((uint32_t)(1) << 2) - 1) & (((uint32_t)(1) << 3) | (((uint32_t)(1) << 3) - 1))),
    kUSB_EPDesc_bmAttributes_SyncType_Shift = (2),
    kUSB_EPDesc_bmAttributes_UsageType_Mask = (~(((uint32_t)(1) << 4) - 1) & (((uint32_t)(1) << 5) | (((uint32_t)(1) << 5) - 1))),
    kUSB_EPDesc_bmAttributes_UsageType_Shift = (4),
    kUSB_EPDesc_wMaxPacketSize_MPS_Mask = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 10) | (((uint32_t)(1) << 10) - 1))),
    kUSB_EPDesc_wMaxPacketSize_MPS_Shift = (0),
    kUSB_EPDesc_MaxMPS = 1024,
    kUSB_HSFSEPDesc_wMaxPacketSize_Mult_Mask = (~(((uint32_t)(1) << 11) - 1) & (((uint32_t)(1) << 12) | (((uint32_t)(1) << 12) - 1))),
    kUSB_HSFSEPDesc_wMaxPacketSize_Mult_Shift = (11)
};

enum {
    kUSB_SSCompDesc_Bulk_MaxStreams_Mask = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 4) | (((uint32_t)(1) << 4) - 1))),
    kUSB_SSCompDesc_Bulk_MaxStreams_Shift = (0),
    kUSB_SSCompDesc_Isoc_Mult_Mask = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 1) | (((uint32_t)(1) << 1) - 1))),
    kUSB_SSCompDesc_Isoc_Mult_Shift = (0)
};

enum {
    addPacketShift = 11
};

struct __attribute__((packed)) IOUSBEndpointProperties {
    UInt8 bVersion;
    UInt8 bAlternateSetting;
    UInt8 bDirection;
    UInt8 bEndpointNumber;
    UInt8 bTransferType;
    UInt8 bUsageType;
    UInt8 bSyncType;
    UInt8 bInterval;
    UInt16 wMaxPacketSize;
    UInt8 bMaxBurst;
    UInt8 bMaxStreams;
    UInt8 bMult;
    UInt16 wBytesPerInterval;
};
typedef struct IOUSBEndpointProperties IOUSBEndpointProperties;
typedef IOUSBEndpointProperties *IOUSBEndpointPropertiesPtr;

enum {
    kUSBEndpointPropertiesVersion3 = 3
};
typedef UInt16 USBStatus;
typedef USBStatus *USBStatusPtr;

enum {
    kIOUSBAnyClass = 65535,
    kIOUSBAnySubClass = 65535,
    kIOUSBAnyProtocol = 65535,
    kIOUSBAnyVendor = 65535,
    kIOUSBAnyProduct = 65535
};

struct IOUSBMatch {
    UInt16 usbClass;
    UInt16 usbSubClass;
    UInt16 usbProtocol;
    UInt16 usbVendor;
    UInt16 usbProduct;
};
typedef struct IOUSBMatch IOUSBMatch;

typedef struct {
    UInt8 type;
    UInt8 direction;
    UInt16 maxPacketSize;
    UInt8 interval;
} IOUSBFindEndpointRequest;

typedef struct {
    UInt8 bmRequestType;
    UInt8 bRequest;
    UInt16 wValue;
    UInt16 wIndex;
    UInt16 wLength;
    void *pData;
    UInt32 wLenDone;
} IOUSBDevRequest;
typedef IOUSBDevRequest *IOUSBDeviceRequestPtr;

typedef struct {
    UInt8 bmRequestType;
    UInt8 bRequest;
    UInt16 wValue;
    UInt16 wIndex;
    UInt16 wLength;
    void *pData;
    UInt32 wLenDone;
    UInt32 noDataTimeout;
    UInt32 completionTimeout;
} IOUSBDevRequestTO;

enum {
    kUSBDefaultControlNoDataTimeoutMS = 5000,
    kUSBDefaultControlCompletionTimeoutMS = 0
};

typedef struct {
    UInt32 pipeRef;
    void *buf;
    UInt32 size;
    UInt32 noDataTimeout;
    UInt32 completionTimeout;
} IOUSBBulkPipeReq;

typedef struct {
    UInt8 bmRequestType;
    UInt8 bRequest;
    UInt16 wValue;
    UInt16 wIndex;
    UInt16 wLength;
    void *pData;
    UInt32 wLenDone;
    UInt8 pipeRef;
} IOUSBDevReqOOL;

typedef struct {
    UInt8 bmRequestType;
    UInt8 bRequest;
    UInt16 wValue;
    UInt16 wIndex;
    UInt16 wLength;
    void *pData;
    UInt32 wLenDone;
    UInt8 pipeRef;
    UInt32 noDataTimeout;
    UInt32 completionTimeout;
} IOUSBDevReqOOLTO;

typedef struct {
    UInt32 fPipe;
    void *fBuffer;
    UInt32 fBufSize;
    UInt64 fStartFrame;
    UInt32 fNumFrames;
    IOUSBIsocFrame *fFrameCounts;
} IOUSBIsocStruct;

struct IOUSBLowLatencyIsocStruct {
    UInt32 fPipe;
    UInt32 fBufSize;
    UInt64 fStartFrame;
    UInt32 fNumFrames;
    UInt32 fUpdateFrequency;
    UInt32 fDataBufferCookie;
    UInt32 fDataBufferOffset;
    UInt32 fFrameListBufferCookie;
    UInt32 fFrameListBufferOffset;
};
typedef struct IOUSBLowLatencyIsocStruct IOUSBLowLatencyIsocStruct;

typedef struct {
    UInt64 frame;
    AbsoluteTime timeStamp;
} IOUSBGetFrameStruct;

typedef struct {
    UInt16 bInterfaceClass;
    UInt16 bInterfaceSubClass;
    UInt16 bInterfaceProtocol;
    UInt16 bAlternateSetting;
} IOUSBFindInterfaceRequest;

enum {
    kIOUSBFindInterfaceDontCare = 65535
};

enum {
    kIOUSBVendorIDAppleComputer = kIOUSBAppleVendorID,
    kIOUSBVendorIDApple = kIOUSBAppleVendorID
};

enum {
    kUSBDeviceSpeedLow = 0,
    kUSBDeviceSpeedFull = 1,
    kUSBDeviceSpeedHigh = 2,
    kUSBDeviceSpeedSuper = 3,
    kUSBDeviceSpeedSuperPlus = 4,
    kUSBDeviceSpeedSuperPlusBy2 = 5
};

enum {
    kUSBFullSpeedMicrosecondsInFrame = 1000,
    kUSBHighSpeedMicrosecondsInFrame = 125
};

enum {
    kUSBLowLatencyIsochTransferKey = 'llit'
};
struct LowLatencyUserBufferInfo;
typedef struct LowLatencyUserBufferInfo LowLatencyUserBufferInfo;

struct LowLatencyUserBufferInfo {
    UInt32 cookie;
    void *bufferAddress;
    IOByteCount bufferSize;
    UInt32 bufferType;
    Boolean isPrepared;
    LowLatencyUserBufferInfo *nextBuffer;
};
struct LowLatencyUserBufferInfoV2;
typedef struct LowLatencyUserBufferInfoV2 LowLatencyUserBufferInfoV2;

struct LowLatencyUserBufferInfoV2 {
    UInt32 cookie;
    void *bufferAddress;
    IOByteCount bufferSize;
    UInt32 bufferType;
    Boolean isPrepared;
    void *mappedUHCIAddress;
    LowLatencyUserBufferInfoV2 *nextBuffer;
};
struct LowLatencyUserBufferInfoV3;
typedef struct LowLatencyUserBufferInfoV3 LowLatencyUserBufferInfoV3;

struct LowLatencyUserBufferInfoV3 {
    uint64_t cookie;
    mach_vm_address_t bufferAddress;
    mach_vm_size_t bufferSize;
    uint64_t bufferType;
    uint64_t isPrepared;
    mach_vm_address_t mappedUHCIAddress;
    LowLatencyUserBufferInfoV3 *nextBuffer;
};

typedef enum {
    kUSBLowLatencyWriteBuffer = 0,
    kUSBLowLatencyReadBuffer = 1,
    kUSBLowLatencyFrameListBuffer = 2
} USBLowLatencyBufferType;

enum {
    kUSBNoUserNotificationType = 0,
    kUSBNotEnoughPowerNotificationType = 1,
    kUSBIndividualOverCurrentNotificationType = 2,
    kUSBGangOverCurrentNotificationType = 3,
    kUSBiOSDeviceNotEnoughPowerNotificationType = 4,
    kUSBNotEnoughPowerNoACNotificationType = 5,
    kUSBDeviceCountExceededNotificationType = 6,
    kUSBEndpointCountExceededNotificationType = 7,
    kUSBUnsupportedNotificationType = 8,
    kUSBHubCountExceededNotificationType = 9,
    kUSBTDMLowBatteryType = 10,
    kUSBCTBNotEnoughPowerNotificationType = 11,
    kUSBCTBUnsupportedNotificationType = 12,
    kUSBCUnsupportedTBPortNotificationType = 13,
    kUSBCUnsupportedTBCableNotificationType = 14
};

#define kUSBDevicePropertyBusPowerAvailable "Bus Power Available"
#define kUSBDevicePropertyLocationID kUSBHostPropertyLocationID
#define kUSBProductIDMask kUSBHostMatchingPropertyProductIDMask
#define kUSBProductIdsArrayName kUSBHostMatchingPropertyProductIDArray
#define kUSBSuspendPort "kSuspendPort"
#define kUSBExpressCardCantWake "ExpressCardCantWake"
#define kUSBDeviceResumeRecoveryTime kUSBHostDevicePropertyResumeRecoveryTime
#define kUSBOutOfSpecMPSOK "Out of spec MPS OK"
#define kOverrideIfAtLocationID "OverrideIfAtLocationID"
#define kUSBDeviceCurrentConfiguration kUSBHostDevicePropertyCurrentConfiguration
#define kUSBDeviceRemoteWakeOverride kUSBHostDevicePropertyRemoteWakeOverride
#define kUSBDeviceConfigurationCurrentOverride kUSBHostDevicePropertyConfigurationCurrentOverride
#define kUSBDeviceResetDurationOverride kUSBHostDevicePropertyResetDurationOverride
#define kUSBDeviceFailedRequestedPower kUSBHostDevicePropertyFailedRequestedPower
#define kUSBPropertyRemovable kUSBHostPortPropertyRemovable
#define kUSBPropertyTestMode kUSBHostPortPropertyTestMode
#define kUSBPropertyDebugLevel kUSBHostPropertyDebugOptions
#define kUSBHubPropertyPowerSupply kUSBHostHubPropertyPowerSupply
#define kUSBControllerSleepSupported kUSBHostControllerPropertySleepSupported
#define kUSBPortPropertyBusCurrentAllocation kUSBHostPortPropertyBusCurrentAllocation
#define kUSBPreferredInterface "Preferred Interface"
#define kUSBPreferredInterfacePriority "priority"
#define kOverrideAllowLowPower "kOverrideAllowLowPower"
#define kUSBUserClientEntitlementRequired "UsbUserClientEntitlementRequired"
#define kUSBDevicePropertySpeed "Device Speed"
#define kUSBDevicePropertyAddress kUSBHostDevicePropertyAddress
#define kUSBPreferredConfiguration kUSBHostDevicePropertyPreferredConfiguration
#define kUSBControllerNeedsContiguousMemoryForIsoch kUSBHostControllerPropertyIsochronousRequiresContiguous
#define kUSBHubDontAllowLowPower kUSBHostHubPropertyIdlePolicy
#define kConfigurationDescriptorOverride kUSBHostDevicePropertyConfigurationDescriptorOverride

typedef enum {
    kUSBAddExtraResetTimeBit = 31,
    kUSBReEnumerateCaptureDeviceBit = 30,
    kUSBReEnumerateReleaseDeviceBit = 29,
    kUSBAddExtraResetTimeMask = (1 << kUSBAddExtraResetTimeBit),
    kUSBReEnumerateCaptureDeviceMask = (1 << kUSBReEnumerateCaptureDeviceBit),
    kUSBReEnumerateReleaseDeviceMask = (1 << kUSBReEnumerateReleaseDeviceBit)
} USBReEnumerateOptions;

typedef enum {
    kUSBInformationDeviceIsCaptiveBit = 0,
    kUSBInformationDeviceIsAttachedToRootHubBit = 1,
    kUSBInformationDeviceIsInternalBit = 2,
    kUSBInformationDeviceIsConnectedBit = 3,
    kUSBInformationDeviceIsEnabledBit = 4,
    kUSBInformationDeviceIsSuspendedBit = 5,
    kUSBInformationDeviceIsInResetBit = 6,
    kUSBInformationDeviceOvercurrentBit = 7,
    kUSBInformationDevicePortIsInTestModeBit = 8,
    kUSBInformationDeviceIsRootHub = 9,
    kUSBInformationRootHubisBuiltIn = 10,
    kUSBInformationRootHubIsBuiltInBit = 10,
    kUSBInformationDeviceIsRemote = 11,
    kUSBInformationDeviceIsAttachedToEnclosure = 12,
    kUSBInformationDeviceIsOnThunderboltBit = 13,
    kUSBInformationDeviceIsCaptiveMask = (1 << kUSBInformationDeviceIsCaptiveBit),
    kUSBInformationDeviceIsAttachedToRootHubMask = (1 << kUSBInformationDeviceIsAttachedToRootHubBit),
    kUSBInformationDeviceIsInternalMask = (1 << kUSBInformationDeviceIsInternalBit),
    kUSBInformationDeviceIsConnectedMask = (1 << kUSBInformationDeviceIsConnectedBit),
    kUSBInformationDeviceIsEnabledMask = (1 << kUSBInformationDeviceIsEnabledBit),
    kUSBInformationDeviceIsSuspendedMask = (1 << kUSBInformationDeviceIsSuspendedBit),
    kUSBInformationDeviceIsInResetMask = (1 << kUSBInformationDeviceIsInResetBit),
    kUSBInformationDeviceOvercurrentMask = (1 << kUSBInformationDeviceOvercurrentBit),
    kUSBInformationDevicePortIsInTestModeMask = (1 << kUSBInformationDevicePortIsInTestModeBit),
    kUSBInformationDeviceIsRootHubMask = (1 << kUSBInformationDeviceIsRootHub),
    kUSBInformationRootHubisBuiltInMask = (1 << kUSBInformationRootHubisBuiltIn),
    kUSBInformationRootHubIsBuiltInMask = (1 << kUSBInformationRootHubIsBuiltInBit),
    kUSBInformationDeviceIsRemoteMask = (1 << kUSBInformationDeviceIsRemote),
    kUSBInformationDeviceIsAttachedToEnclosureMask = (1 << kUSBInformationDeviceIsAttachedToEnclosure),
    kUSBInformationDeviceIsOnThunderboltMask = (1 << kUSBInformationDeviceIsOnThunderboltBit)
} USBDeviceInformationBits;

typedef enum {
    kUSBPowerDuringSleep = 0,
    kUSBPowerDuringWake = 1,
    kUSBPowerRequestWakeRelease = 2,
    kUSBPowerRequestSleepRelease = 3,
    kUSBPowerRequestWakeReallocate = 4,
    kUSBPowerRequestSleepReallocate = 5,
    kUSBPowerDuringWakeRevocable = 6,
    kUSBPowerDuringWakeUSB3 = 7
} USBPowerRequestTypes;

enum {
    kUSBNotificationPreForcedSuspendBit = 0,
    kUSBNotificationPostForcedSuspendBit = 1,
    kUSBNotificationPreForcedResumeBit = 2,
    kUSBNotificationPostForcedResumeBit = 3
};

typedef enum {
    kUSBNotificationPreForcedSuspend = (1 << kUSBNotificationPreForcedSuspendBit),
    kUSBNotificationPostForcedSuspend = (1 << kUSBNotificationPostForcedSuspendBit),
    kUSBNotificationPreForcedResume = (1 << kUSBNotificationPreForcedResumeBit),
    kUSBNotificationPostForcedResume = (1 << kUSBNotificationPostForcedResumeBit)
} USBNotificationTypes;

#define kAppleRevocableExtraCurrent "AAPL,revocable-extra-current"
#define kAppleExternalSuperSpeedPorts "AAPL,ExternalSSPorts"
#define kAppleUnconnectedSuperSpeedPorts "AAPL,UnconnectedSSPorts"
#define kAppleAcpiRootHubDepth "AAPL,root-hub-depth"
#define kAppleStandardPortCurrentInSleep "AAPL,standard-port-current-in-sleep"
#define kAppleInternalUSBDevice "AAPL,device-internal"
#define kAppleExternalConnectorBitmap "AAPL,ExternalConnectorBitmap"
#define kUSBBusID "AAPL,bus-id"
#define kApplePowerSupply "AAPL,power-supply"
#define kAppleCurrentAvailable "AAPL,current-available"
#define kAppleCurrentInSleep "AAPL,current-in-sleep"
#define kApplePortCurrentInSleep "AAPL,port-current-in-sleep"
#define kOverrideAttachedToCPU "kOverrideAttachedToCPU"

typedef enum {
    kUSBPortNotConnectable = 0,
    kUSBPortConnectable = 1
} kUSBConnectable;

typedef enum {
    kUSBTypeAConnector = 0,
    kUSBTypeMiniABConnector = 1,
    kUSBTypeExpressCard = 2,
    kUSB3TypeStdAConnector = 3,
    kUSB3TypeStdBConnector = 4,
    kUSB3TypeMicroBConnector = 5,
    kUSB3TypeMicroABConnector = 6,
    kUSB3TypePowerBConnector = 7,
    kUSBProprietaryConnector = 255
} kUSBHostConnectorType;

enum {
    kUSBSpeed_Mask = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 1) | (((uint32_t)(1) << 1) - 1))),
    kUSBSpeed_Shift = (0),
    kUSBAddress_Mask = (~(((uint32_t)(1) << 8) - 1) & (((uint32_t)(1) << 15) | (((uint32_t)(1) << 15) - 1))),
    kUSBAddress_Shift = (8)
};

enum {
    kXHCISSRootHubAddress = kUSBMaxDevices,
    kXHCIUSB2RootHubAddress = kUSBMaxDevices + 1,
    kSuperSpeedBusBitMask = 16777216
};

#define kEHCIIsochMaxBusStall 25000
#define kXHCIIsochMaxBusStall 25000
#define kOHCIIsochMaxBusStall 25000
#define kUHCIIsochMaxBusStall 10000
#define kMaxBusStall10uS 10000
#define kMaxBusStall25uS 25000

#ifdef __cplusplus
}
#endif
