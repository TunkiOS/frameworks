#pragma once
#include <os/availability.h>
#include <IOKit/usb/AppleUSBDefinitions.h>
#include <IOKit/usb/IOUSBHostFamilyDefinitions.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kUSBControl = kIOUSBEndpointTypeControl,
    kUSBIsoc = kIOUSBEndpointTypeIsochronous,
    kUSBBulk = kIOUSBEndpointTypeBulk,
    kUSBInterrupt = kIOUSBEndpointTypeInterrupt,
    kUSBAnyType = 255
};

enum {
    kUSBOut = kIOUSBEndpointDirectionOut,
    kUSBIn = kIOUSBEndpointDirectionIn,
    kUSBNone = kIOUSBEndpointDirectionUnknown,
    kUSBAnyDirn = 3
};

enum {
    kUSBStandard = kIOUSBDeviceRequestTypeValueStandard,
    kUSBClass = kIOUSBDeviceRequestTypeValueClass,
    kUSBVendor = kIOUSBDeviceRequestTypeValueVendor
};

enum {
    kUSBDevice = kIOUSBDeviceRequestRecipientValueDevice,
    kUSBInterface = kIOUSBDeviceRequestRecipientValueInterface,
    kUSBEndpoint = kIOUSBDeviceRequestRecipientValueEndpoint,
    kUSBOther = kIOUSBDeviceRequestRecipientValueOther
};

enum {
    kUSBRqGetStatus = kIOUSBDeviceRequestGetStatus,
    kUSBRqClearFeature = kIOUSBDeviceRequestClearFeature,
    kUSBRqGetState = kIOUSBDeviceRequestGetState,
    kUSBRqSetFeature = kIOUSBDeviceRequestSetFeature,
    kUSBRqReserved2 = 4,
    kUSBRqSetAddress = kIOUSBDeviceRequestSetAddress,
    kUSBRqGetDescriptor = kIOUSBDeviceRequestGetDescriptor,
    kUSBRqSetDescriptor = kIOUSBDeviceRequestSetDescriptor,
    kUSBRqGetConfig = kIOUSBDeviceRequestGetConfiguration,
    kUSBRqSetConfig = kIOUSBDeviceRequestSetConfiguration,
    kUSBRqGetInterface = kIOUSBDeviceRequestGetInterface,
    kUSBRqSetInterface = kIOUSBDeviceRequestSetInterface,
    kUSBRqSyncFrame = kIOUSBDeviceRequestSynchFrame,
    kUSBSetSel = kIOUSBDeviceRequestSetSel,
    kUSBSetIsochDelay = kIOUSBDeviceRequestSetIsochronousDelay
};

enum {
    kUSBAnyDesc = 0,
    kUSBDeviceDesc = kIOUSBDescriptorTypeDevice,
    kUSBConfDesc = kIOUSBDescriptorTypeConfiguration,
    kUSBStringDesc = kIOUSBDescriptorTypeString,
    kUSBInterfaceDesc = kIOUSBDescriptorTypeInterface,
    kUSBEndpointDesc = kIOUSBDescriptorTypeEndpoint,
    kUSBDeviceQualifierDesc = kIOUSBDescriptorTypeDeviceQualifier,
    kUSBOtherSpeedConfDesc = kIOUSBDescriptorTypeOtherSpeedConfiguration,
    kUSBInterfacePowerDesc = kIOUSBDescriptorTypeInterfacePower,
    kUSBOnTheGoDesc = kIOUSBDescriptorTypeOTG,
    kUSDebugDesc = kIOUSBDescriptorTypeDebug,
    kUSBInterfaceAssociationDesc = kIOUSBDescriptorTypeInterfaceAssociation,
    kUSBBOSDescriptor = kIOUSBDescriptorTypeBOS,
    kUSBDeviceCapability = kIOUSBDescriptorTypeDeviceCapability,
    kUSBSuperSpeedEndpointCompanion = kIOUSBDescriptorTypeSuperSpeedUSBEndpointCompanion,
    kUSB3HUBDesc = kIOUSBDescriptorTypeSuperSpeedHub,
    kUSBHIDDesc = kIOUSBDecriptorTypeHID,
    kUSBReportDesc = kIOUSBDecriptorTypeReport,
    kUSBPhysicalDesc = 35,
    kUSBHUBDesc = kIOUSBDescriptorTypeHub
};

enum {
    kUSBDeviceCapabilityWirelessUSB = kIOUSBDeviceCapabilityTypeWireless,
    kUSBDeviceCapabilityUSB20Extension = kIOUSBDeviceCapabilityTypeUSB20Extension,
    kUSBDeviceCapabilitySuperSpeedUSB = kIOUSBDeviceCapabilityTypeSuperSpeed,
    kUSBDeviceCapabilityContainerID = kIOUSBDeviceCapabilityTypeContainerID,
    kUSBDeviceCapabilityBillboard = kIOUSBDeviceCapabilityTypeBillboard,
    kUSBDeviceCapabilityBillboardAltMode = kIOUSBDeviceCapabilityTypeBillboardAltMode
};

enum {
    kUSBFeatureEndpointStall = IOUSBEndpointFeatureSelectorStall,
    kUSBFeatureDeviceRemoteWakeup = kIOUSBDeviceFeatureSelectorRemoteWakeup,
    kUSBFeatureTestMode = kIOUSBDeviceFeatureSelectorTestMode,
    kUSBFeatureFunctionSuspend = kIOUSBInterfaceFeatureSelectorSuspend,
    kUSBFeatureU1Enable = kIOUSBDeviceFeatureSelectorU1Enable,
    kUSBFeatureU2Enable = kIOUSBDeviceFeatureSelectorU2Enable,
    kUSBFeatureLTMEnable = kIOUSBDeviceFeatureSelectorLTMEnable
};

enum {
    kUSBFunctionRemoteWakeCapableBit = ((uint32_t)(1) << 0),
    kUSBFunctionRemoteWakeupBit = ((uint32_t)(1) << 1),
    kUSBLowPowerSuspendStateBit = ((uint32_t)(1) << 0),
    kUSBFunctionRemoteWakeEnableBit = ((uint32_t)(1) << 1)
};

enum {
    kUSB100mAAvailable = 50,
    kUSB500mAAvailable = 250,
    kUSB100mA = 50,
    kUSBAtrBusPowered = 128,
    kUSBAtrSelfPowered = 64,
    kUSBAtrRemoteWakeup = 32,
    kUSB2MaxPowerPerPort = kIOUSB20BusCurrentDefault,
    kUSB150mAAvailable = 75,
    kUSB900mAAvailable = 450,
    kUSB150mA = 75,
    kUSB3MaxPowerPerPort = kIOUSB30BusCurrentDefault
};

enum {
    kUSBRel10 = 256,
    kUSBRel11 = 272,
    kUSBRel20 = 512,
    kUSBRel30 = 768
};

enum {
    kHIDRqGetReport = 1,
    kHIDRqGetIdle = 2,
    kHIDRqGetProtocol = 3,
    kHIDRqSetReport = 9,
    kHIDRqSetIdle = 10,
    kHIDRqSetProtocol = 11
};

enum {
    kHIDRtInputReport = 1,
    kHIDRtOutputReport = 2,
    kHIDRtFeatureReport = 3
};

enum {
    kHIDBootProtocolValue = 0,
    kHIDReportProtocolValue = 1
};

enum {
    kUSBCapsLockKey = 57,
    kUSBNumLockKey = 83,
    kUSBScrollLockKey = 71
};

enum {
    kUSBCompositeClass = 0,
    kUSBCommClass = 2,
    kUSBCommunicationClass = 2,
    kUSBHubClass = 9,
    kUSBDataClass = 10,
    kUSBPersonalHealthcareClass = 15,
    kUSBBillBoardClass = 17,
    kUSBDiagnosticClass = 220,
    kUSBWirelessControllerClass = 224,
    kUSBMiscellaneousClass = 239,
    kUSBApplicationSpecificClass = 254,
    kUSBVendorSpecificClass = 255
};

enum {
    kUSBAudioClass = 1,
    kUSBAudioInterfaceClass = 1,
    kUSBCommunicationControlInterfaceClass = 2,
    kUSBCommunicationDataInterfaceClass = 10,
    kUSBHIDClass = 3,
    kUSBHIDInterfaceClass = 3,
    kUSBPhysicalInterfaceClass = 5,
    kUSBImageInterfaceClass = 6,
    kUSBPrintingClass = 7,
    kUSBPrintingInterfaceClass = 7,
    kUSBMassStorageClass = 8,
    kUSBMassStorageInterfaceClass = 8,
    kUSBChipSmartCardInterfaceClass = 11,
    kUSBContentSecurityInterfaceClass = 13,
    kUSBVideoInterfaceClass = 14,
    kUSBPersonalHealthcareInterfaceClass = 15,
    kUSBDiagnosticDeviceInterfaceClass = 220,
    kUSBWirelessControllerInterfaceClass = 224,
    kUSBApplicationSpecificInterfaceClass = 254,
    kUSBVendorSpecificInterfaceClass = 255
};

enum {
    kUSBDisplayClass = 4
};

enum {
    kUSBCompositeSubClass = 0,
    kUSBHubSubClass = 0,
    kUSBAudioControlSubClass = 1,
    kUSBAudioStreamingSubClass = 2,
    kUSBMIDIStreamingSubClass = 3,
    kUSBDFUSubClass = 1,
    kUSBIrDABridgeSubClass = 2,
    kUSBTestMeasurementSubClass = 3,
    kUSBMassStorageRBCSubClass = 1,
    kUSBMassStorageATAPISubClass = 2,
    kUSBMassStorageQIC157SubClass = 3,
    kUSBMassStorageUFISubClass = 4,
    kUSBMassStorageSFF8070iSubClass = 5,
    kUSBMassStorageSCSISubClass = 6,
    kUSBHIDBootInterfaceSubClass = 1,
    kUSBCommDirectLineSubClass = 1,
    kUSBCommAbstractSubClass = 2,
    kUSBCommTelephoneSubClass = 3,
    kUSBCommMultiChannelSubClass = 4,
    kUSBCommCAPISubClass = 5,
    kUSBCommEthernetNetworkingSubClass = 6,
    kUSBATMNetworkingSubClass = 7,
    kUSBReprogrammableDiagnosticSubClass = 1,
    kUSBRFControllerSubClass = 1,
    kUSBCommonClassSubClass = 2,
    kUSBVideoControlSubClass = 1,
    kUSBVideoStreamingSubClass = 2,
    kUSBVideoInterfaceCollectionSubClass = 3
};

enum USBClassSpecificDesc {
    kUSBClassSpecificDescriptor = 36
};

enum {
    kHubSuperSpeedProtocol = 3,
    kHIDNoInterfaceProtocol = 0,
    kHIDKeyboardInterfaceProtocol = 1,
    kHIDMouseInterfaceProtocol = 2,
    kUSBVendorSpecificProtocol = 255,
    kUSB2ComplianceDeviceProtocol = 1,
    kUSBBluetoothProgrammingInterfaceProtocol = 1,
    KUSBInterfaceAssociationDescriptorProtocol = 1,
    kMSCProtocolControlBulkInterrupt = 0,
    kMSCProtocolControlBulk = 1,
    kMSCProtocolBulkOnly = 80,
    kMSCProtocolUSBAttachedSCSI = 98
};

enum {
    kUSBDFUAttributesMask = 7,
    kUSBDFUCanDownloadBit = 0,
    kUSBDFUCanUploadBit = 1,
    kUSBDFUManifestationTolerantBit = 2
};

enum {
    kUSPrintingClassGetDeviceID = 0,
    kUSPrintingClassGePortStatus = 1,
    kUSPrintingClassSoftReset = 2
};

enum {
    kUSBbEndpointAddressMask = 15,
    kUSBbEndpointDirectionBit = kIOUSBEndpointDescriptorDirectionPhase,
    kUSBbEndpointDirectionMask = kIOUSBEndpointDescriptorDirection,
    kUSBEndpointDirectionOut = kIOUSBEndpointDescriptorDirectionOut,
    kUSBEndpointDirectionIn = kIOUSBEndpointDescriptorDirectionIn,
    kUSBEndpointbmAttributesTransferTypeMask = kIOUSBEndpointDescriptorTransferType,
    kUSBEndpointbmAttributesSynchronizationTypeMask = kIOUSBEndpointDescriptorSynchronizationType,
    kUSBEndpointbmAttributesSynchronizationTypeShift = 2,
    kUSBEndpointbmAttributesUsageTypeMask = kIOUSBEndpointDescriptorUsageType,
    kUSBEndpointbmAttributesUsageTypeShift = 4,
    kUSBPeriodicInterruptUsageType = 0,
    kUSBNotificationInterruptUsageType = 1,
    kUSBNoSynchronizationIsocSyncType = 0,
    kUSBAsynchronousIsocSyncType = 1,
    kUSBAdaptiveIsocSyncType = 2,
    kUSBSynchronousIsocSyncType = 3,
    kUSBDataIsocUsageType = 0,
    kUSBFeedbackIsocUsageType = 1,
    kUSBImplicitFeedbackDataIsocUsageType = 2
};

enum {
    kUSB20ExtensionLPMSupported = 1,
    kUSBSuperSpeedLTMCapable = 1,
    kUSBSuperSpeedSupportsLS = 0,
    kUSBSuperSpeedSupportsFS = 1,
    kUSBSuperSpeedSupportsHS = 2,
    kUSBSuperSpeedSupportsSS = 3
};

enum {
    kUSBBillboardVConn1Watt = 0,
    kUSBBillboardVConn1P5Watt = 1,
    kUSBBillboardVConn2Watt = 2,
    kUSBBillboardVConn3Watt = 3,
    kUSBBillboardVConn4Watt = 4,
    kUSBBillboardVConn5Watt = 5,
    kUSBBillboardVConn6Watt = 6,
    kUSBBillboardVConnReserved = 7
};

#define kUSBBillboardVConnNoPowerReq 15

enum {
    kUSBBillboardUnspecifiedError = 0,
    kUSBBillboardConfigNotAttempted = 1,
    kUSBBillboardConfigUnsuccessful = 2,
    kUSBBillboardAltModeConfigSuccess = 3
};

enum {
    kUSBBillboardAdditinalInfoNoPower = 1,
    kUSBBillboardAdditinalInfoNoUSBPD = 2
};

#define kUSBDeviceClass kUSBHostMatchingPropertyDeviceClass
#define kUSBDeviceSubClass kUSBHostMatchingPropertyDeviceSubClass
#define kUSBDeviceProtocol kUSBHostMatchingPropertyDeviceProtocol
#define kUSBDeviceMaxPacketSize kUSBHostDevicePropertyMaxPacketSize
#define kUSBVendorID kUSBHostMatchingPropertyVendorID
#define kUSBVendorName kUSBVendorID
#define kUSBProductID kUSBHostMatchingPropertyProductID
#define kUSBProductName kUSBProductID
#define kUSBDeviceReleaseNumber kUSBHostMatchingPropertyDeviceReleaseNumber
#define kUSBManufacturerStringIndex kUSBHostDevicePropertyManufacturerStringIndex
#define kUSBProductStringIndex kUSBHostDevicePropertyProductStringIndex
#define kUSBSerialNumberStringIndex kUSBHostDevicePropertySerialNumberStringIndex
#define kUSBDeviceNumConfigs kUSBHostDevicePropertyNumConfigs
#define kUSBInterfaceNumber kUSBHostMatchingPropertyInterfaceNumber
#define kUSBAlternateSetting kUSBHostInterfacePropertyAlternateSetting
#define kUSBNumEndpoints kUSBHostInterfacePropertyNumEndpoints
#define kUSBInterfaceClass kUSBHostMatchingPropertyInterfaceClass
#define kUSBInterfaceSubClass kUSBHostMatchingPropertyInterfaceSubClass
#define kUSBInterfaceProtocol kUSBHostMatchingPropertyInterfaceProtocol
#define kUSBInterfaceStringIndex kUSBHostInterfacePropertyStringIndex
#define kUSBConfigurationValue kUSBHostMatchingPropertyConfigurationValue
#define kUSBInterfaceString kUSBHostInterfacePropertyString
#define kUSB1284DeviceID "1284 Device ID"
#define kUSBCompatibilityMatch "USBCompatibilityMatch"
#define kUSBStandardVersion kUSBHostDevicePropertyStandardVersion
#define kUSBSpecReleaseNumber kUSBStandardVersion
#define kUSBDeviceContainerID kUSBContainerID
#define kUSBContainerID kUSBHostDevicePropertyContainerID
#define kUSBProductString kUSBHostDevicePropertyProductString
#define kUSBVendorString kUSBHostDevicePropertyVendorString
#define kUSBSerialNumberString kUSBHostDevicePropertySerialNumberString

enum {
    kAppleVendorID = kIOUSBAppleVendorID
};

#ifdef __cplusplus
}
#endif
