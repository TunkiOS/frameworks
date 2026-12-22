#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <IOKit/IOTypes.h>
#include <libkern/OSByteOrder.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOUSBLinkSpeedLow = (1500 * 1000ULL),
    kIOUSBLinkSpeedFull = (12 * 1000 * 1000ULL),
    kIOUSBLinkSpeedHigh = (480 * 1000 * 1000ULL),
    kIOUSBLinkSpeed5Gbps = (5 * 1000 * 1000 * 1000ULL),
    kIOUSBLinkSpeed10Gbps = (10 * 1000 * 1000 * 1000ULL),
    kIOUSBLinkSpeed20Gbps = (20 * 1000 * 1000 * 1000ULL),
    kIOUSBLinkSpeed40Gbps = (40 * 1000 * 1000 * 1000ULL),
    kIOUSBLinkSpeed80Gbps = (80 * 1000 * 1000 * 1000ULL)
};

#define kIOUSB20BitrateLow kIOUSBLinkSpeedLow
#define kIOUSB20BitrateFull kIOUSBLinkSpeedFull
#define kIOUSB20BitrateHigh kIOUSBLinkSpeedHigh
#define kIOUSB30Bitrate5Gbps kIOUSBLinkSpeed5Gbps
#define kIOUSB30Bitrate10Gbps kIOUSBLinkSpeed10Gbps
#define kIOUSB32Bitrate20Gbps kIOUSBLinkSpeed20Gbps

enum {
    kIOUSBAppleVendorID = 1452
};

enum tIOUSBDescriptorType {
    kIOUSBDescriptorTypeDevice = 1,
    kIOUSBDescriptorTypeConfiguration = 2,
    kIOUSBDescriptorTypeString = 3,
    kIOUSBDescriptorTypeInterface = 4,
    kIOUSBDescriptorTypeEndpoint = 5,
    kIOUSBDescriptorTypeDeviceQualifier = 6,
    kIOUSBDescriptorTypeOtherSpeedConfiguration = 7,
    kIOUSBDescriptorTypeInterfacePower = 8,
    kIOUSBDescriptorTypeOTG = 9,
    kIOUSBDescriptorTypeDebug = 10,
    kIOUSBDescriptorTypeInterfaceAssociation = 11,
    kIOUSBDescriptorTypeBOS = 15,
    kIOUSBDescriptorTypeDeviceCapability = 16,
    kIOUSBDecriptorTypeHID = 33,
    kIOUSBDecriptorTypeReport = 34,
    kIOUSBDescriptorTypePhysical = 35,
    kIOUSBDescriptorTypeHub = 41,
    kIOUSBDescriptorTypeSuperSpeedHub = 42,
    kIOUSBDescriptorTypeSuperSpeedUSBEndpointCompanion = 48,
    kIOUSBDescriptorTypeSuperSpeedPlusIsochronousEndpointCompanion = 49
};
typedef enum tIOUSBDescriptorType tIOUSBDescriptorType;

enum tIOUSBDescriptorSize {
    kIOUSBDescriptorHeaderSize = 2,
    kIOUSBDescriptorSizeDevice = 18,
    kIOUSBDescriptorSizeConfiguration = 9,
    kIOUSBDescriptorSizeInterface = 9,
    kIOUSBDescriptorSizeEndpoint = 7,
    kIOUSBDescriptorSizeStringMinimum = kIOUSBDescriptorHeaderSize,
    kIOUSBDescriptorSizeStringMaximum = 255,
    kIOUSBDescriptorSizeDeviceQualifier = 10,
    kIOUSBDescriptorSizeInterfaceAssociation = 8,
    kIOUSBDescriptorSizeBOS = 5,
    kIOUSBDescriptorSizeDeviceCapability = 3,
    kIOUSBDescriptorSizeUSB20ExtensionCapability = 7,
    kIOUSBDescriptorSizeSuperSpeedUSBDeviceCapability = 10,
    kIOUSBDescriptorSizeContainerIDCapability = 20,
    kIOUSBDescriptorSizeHubMinimum = 9,
    kIOUSBDescriptorSizeHubMaximum = 21,
    kIOUSBDescriptorSizeSuperSpeedHub = 12,
    kIOUSBDescriptorSizeSuperSpeedUSBEndpointCompanion = 6,
    kIOUSBDescriptorSizeSuperSpeedPlusIsochronousEndpointCompanion = 8,
    kIOUSBDescriptorSizeBillboardDeviceMinimum = 44,
    kIOUSBDescriptorSizeBillboardDeviceMaximum = 256,
    kIOUSBDescriptorSizePlatformECIDCapability = 28,
    kIOUSBDescriptorSizePlatformCapability = 20
};
typedef enum tIOUSBDescriptorSize tIOUSBDescriptorSize;

struct __attribute__((packed)) IOUSBDescriptorHeader {
    uint8_t bLength;
    uint8_t bDescriptorType;
};
typedef struct IOUSBDescriptorHeader IOUSBDescriptorHeader;
typedef IOUSBDescriptorHeader IOUSBDescriptor;

struct __attribute__((packed)) IOUSBDeviceDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint16_t bcdUSB;
    uint8_t bDeviceClass;
    uint8_t bDeviceSubClass;
    uint8_t bDeviceProtocol;
    uint8_t bMaxPacketSize0;
    uint16_t idVendor;
    uint16_t idProduct;
    uint16_t bcdDevice;
    uint8_t iManufacturer;
    uint8_t iProduct;
    uint8_t iSerialNumber;
    uint8_t bNumConfigurations;
};
typedef struct IOUSBDeviceDescriptor IOUSBDeviceDescriptor;

struct __attribute__((packed)) IOUSBDeviceQualifierDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint16_t bcdUSB;
    uint8_t bDeviceClass;
    uint8_t bDeviceSubClass;
    uint8_t bDeviceProtocol;
    uint8_t bMaxPacketSize0;
    uint8_t bNumConfigurations;
    uint8_t bReserved;
};
typedef struct IOUSBDeviceQualifierDescriptor IOUSBDeviceQualifierDescriptor;

struct __attribute__((packed)) IOUSBConfigurationDescHeader {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint16_t wTotalLength;
};
typedef struct IOUSBConfigurationDescHeader IOUSBConfigurationDescHeader;

struct __attribute__((packed)) IOUSBConfigurationDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint16_t wTotalLength;
    uint8_t bNumInterfaces;
    uint8_t bConfigurationValue;
    uint8_t iConfiguration;
    uint8_t bmAttributes;
    uint8_t MaxPower;
};
typedef struct IOUSBConfigurationDescriptor IOUSBConfigurationDescriptor;

enum {
    kIOUSBConfigurationDescriptorAttributeRemoteWakeCapable = ((uint32_t)(1) << 5),
    kIOUSBConfigurationDescriptorAttributeSelfPowered = ((uint32_t)(1) << 6)
};

struct __attribute__((packed)) IOUSBInterfaceDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bInterfaceNumber;
    uint8_t bAlternateSetting;
    uint8_t bNumEndpoints;
    uint8_t bInterfaceClass;
    uint8_t bInterfaceSubClass;
    uint8_t bInterfaceProtocol;
    uint8_t iInterface;
};
typedef struct IOUSBInterfaceDescriptor IOUSBInterfaceDescriptor;

struct __attribute__((packed)) IOUSBEndpointDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bEndpointAddress;
    uint8_t bmAttributes;
    uint16_t wMaxPacketSize;
    uint8_t bInterval;
};
typedef struct IOUSBEndpointDescriptor IOUSBEndpointDescriptor;

enum {
    kIOUSBEndpointDescriptorNumber = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 3) | (((uint32_t)(1) << 3) - 1))),
    kIOUSBEndpointDescriptorNumberPhase = (0),
    kIOUSBEndpointDescriptorEndpointAddressReserved = (~(((uint32_t)(1) << 4) - 1) & (((uint32_t)(1) << 6) | (((uint32_t)(1) << 6) - 1))),
    kIOUSBEndpointDescriptorDirection = ((uint32_t)(1) << 7),
    kIOUSBEndpointDescriptorDirectionPhase = (7),
    kIOUSBEndpointDescriptorDirectionOut = 0,
    kIOUSBEndpointDescriptorDirectionIn = ((uint32_t)(1) << 7),
    kIOUSBEndpointDescriptorTransferType = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 1) | (((uint32_t)(1) << 1) - 1))),
    kIOUSBEndpointDescriptorTransferTypePhase = (0),
    kIOUSBEndpointDescriptorTransferTypeControl = (0 << (0)),
    kIOUSBEndpointDescriptorTransferTypeIsochronous = (1 << (0)),
    kIOUSBEndpointDescriptorTransferTypeBulk = (2 << (0)),
    kIOUSBEndpointDescriptorTransferTypeInterrupt = (3 << (0)),
    kIOUSBEndpointDescriptorSynchronizationType = (~(((uint32_t)(1) << 2) - 1) & (((uint32_t)(1) << 3) | (((uint32_t)(1) << 3) - 1))),
    kIOUSBEndpointDescriptorSynchronizationTypePhase = (2),
    kIOUSBEndpointDescriptorSynchronizationTypeNone = (0 << (2)),
    kIOUSBEndpointDescriptorSynchronizationTypeAsynchronous = (1 << (2)),
    kIOUSBEndpointDescriptorSynchronizationTypeAdaptive = (2 << (2)),
    kIOUSBEndpointDescriptorSynchronizationTypeSynchronous = (3 << (2)),
    kIOUSBEndpointDescriptorUsageType = (~(((uint32_t)(1) << 4) - 1) & (((uint32_t)(1) << 5) | (((uint32_t)(1) << 5) - 1))),
    kIOUSBEndpointDescriptorUsageTypePhase = (4),
    kIOUSBEndpointDescriptorUsageTypeInterruptPeriodic = (0 << (4)),
    kIOUSBEndpointDescriptorUsageTypeInterruptNotification = (1 << (4)),
    kIOUSBEndpointDescriptorUsageTypeInterruptReserved1 = (2 << (4)),
    kIOUSBEndpointDescriptorUsageTypeInterruptReserved2 = (3 << (4)),
    kIOUSBEndpointDescriptorUsageTypeIsocData = (0 << (4)),
    kIOUSBEndpointDescriptorUsageTypeIsocFeedback = (1 << (4)),
    kIOUSBEndpointDescriptorUsageTypeIsocImplicit = (2 << (4)),
    kIOUSBEndpointDescriptorUsageTypeIsocReserved = (3 << (4)),
    kIOUSBEndpointDescriptorPacketSize = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 10) | (((uint32_t)(1) << 10) - 1))),
    kIOUSBEndpointDescriptorPacketSizePhase = (0),
    kIOUSBEndpointDescriptorPacketSizeMult = (~(((uint32_t)(1) << 11) - 1) & (((uint32_t)(1) << 12) | (((uint32_t)(1) << 12) - 1))),
    kIOUSBEndpointDescriptorPacketSizeMultPhase = (11),
    kIOUSBEndpointDescriptorReserved = (~(((uint32_t)(1) << 13) - 1) & (((uint32_t)(1) << 15) | (((uint32_t)(1) << 15) - 1))),
    kIOUSBEndpointDescriptorReservedPhase = (13)
};

enum tIOUSBEndpointDirection {
    kIOUSBEndpointDirectionOut = (kIOUSBEndpointDescriptorDirectionOut >> kIOUSBEndpointDescriptorDirectionPhase),
    kIOUSBEndpointDirectionIn = (kIOUSBEndpointDescriptorDirectionIn >> kIOUSBEndpointDescriptorDirectionPhase),
    kIOUSBEndpointDirectionUnknown = 2
};
typedef enum tIOUSBEndpointDirection tIOUSBEndpointDirection;

enum tIOUSBEndpointType {
    kIOUSBEndpointTypeControl = (kIOUSBEndpointDescriptorTransferTypeControl >> kIOUSBEndpointDescriptorTransferTypePhase),
    kIOUSBEndpointTypeIsochronous = (kIOUSBEndpointDescriptorTransferTypeIsochronous >> kIOUSBEndpointDescriptorTransferTypePhase),
    kIOUSBEndpointTypeBulk = (kIOUSBEndpointDescriptorTransferTypeBulk >> kIOUSBEndpointDescriptorTransferTypePhase),
    kIOUSBEndpointTypeInterrupt = (kIOUSBEndpointDescriptorTransferTypeInterrupt >> kIOUSBEndpointDescriptorTransferTypePhase)
};
typedef enum tIOUSBEndpointType tIOUSBEndpointType;

enum tIOUSBEndpointSynchronizationType {
    kIOUSBEndpointSynchronizationTypeNone = (kIOUSBEndpointDescriptorSynchronizationTypeNone >> kIOUSBEndpointDescriptorSynchronizationTypePhase),
    kIOUSBEndpointSynchronizationTypeAsynchronous = (kIOUSBEndpointDescriptorSynchronizationTypeAsynchronous >> kIOUSBEndpointDescriptorSynchronizationTypePhase),
    kIOUSBEndpointSynchronizationTypeAdaptive = (kIOUSBEndpointDescriptorSynchronizationTypeAdaptive >> kIOUSBEndpointDescriptorSynchronizationTypePhase),
    kIOUSBEndpointSynchronizationTypeSynchronous = (kIOUSBEndpointDescriptorSynchronizationTypeSynchronous >> kIOUSBEndpointDescriptorSynchronizationTypePhase)
};
typedef enum tIOUSBEndpointSynchronizationType tIOUSBEndpointSynchronizationType;

enum tIOUSBEndpointUsageType {
    kIOUSBEndpointUsageTypeIsocData = (kIOUSBEndpointDescriptorUsageTypeIsocData >> kIOUSBEndpointDescriptorUsageTypePhase),
    kIOUSBEndpointUsageTypeIsocFeedback = (kIOUSBEndpointDescriptorUsageTypeIsocFeedback >> kIOUSBEndpointDescriptorUsageTypePhase),
    kIOUSBEndpointUsageTypeIsocImplicit = (kIOUSBEndpointDescriptorUsageTypeIsocImplicit >> kIOUSBEndpointDescriptorUsageTypePhase)
};
typedef enum tIOUSBEndpointUsageType tIOUSBEndpointUsageType;

enum tIOUSBLanguageID {
    kIOUSBLanguageIDEnglishUS = 1033
};
typedef enum tIOUSBLanguageID tIOUSBLanguageID;

struct __attribute__((packed)) IOUSBStringDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bString[1];
};
typedef struct IOUSBStringDescriptor IOUSBStringDescriptor;

enum tIOUSBDeviceCapabilityType {
    kIOUSBDeviceCapabilityTypeWireless = 1,
    kIOUSBDeviceCapabilityTypeUSB20Extension = 2,
    kIOUSBDeviceCapabilityTypeSuperSpeed = 3,
    kIOUSBDeviceCapabilityTypeContainerID = 4,
    kIOUSBDeviceCapabilityTypePlatform = 5,
    kIOUSBDeviceCapabilityTypePowerDelivery = 6,
    kIOUSBDeviceCapabilityTypeBatteryInfo = 7,
    kIOUSBDeviceCapabilityTypePdConsumerPort = 8,
    kIOUSBDeviceCapabilityTypePdProviderPort = 9,
    kIOUSBDeviceCapabilityTypeSuperSpeedPlus = 10,
    kIOUSBDeviceCapabilityTypePrecisionMeasurement = 11,
    kIOUSBDeviceCapabilityTypeWirelessExt = 12,
    kIOUSBDeviceCapabilityTypeBillboard = 13,
    kIOUSBDeviceCapabilityTypeBillboardAltMode = 15
};
typedef enum tIOUSBDeviceCapabilityType tIOUSBDeviceCapabilityType;

struct __attribute__((packed)) IOUSBBOSDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint16_t wTotalLength;
    uint8_t bNumDeviceCaps;
};
typedef struct IOUSBBOSDescriptor IOUSBBOSDescriptor;

struct __attribute__((packed)) IOUSBDeviceCapabilityDescriptorHeader {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bDevCapabilityType;
};
typedef struct IOUSBDeviceCapabilityDescriptorHeader IOUSBDeviceCapabilityDescriptorHeader;

struct __attribute__((packed)) IOUSBDeviceCapabilityUSB2Extension {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bDevCapabilityType;
    uint32_t bmAttributes;
};
typedef struct IOUSBDeviceCapabilityUSB2Extension IOUSBDeviceCapabilityUSB2Extension;

enum {
    kIOUSBUSB20ExtensionCapabilityLPM = ((uint32_t)(1) << 1),
    kIOUSBUSB20ExtensionCapabilityBESLSupport = ((uint32_t)(1) << 2),
    kIOUSBUSB20ExtensionCapabilityBESLValid = ((uint32_t)(1) << 3),
    kIOUSBUSB20ExtensionCapabilityBESLDValid = ((uint32_t)(1) << 4),
    kIOUSBUSB20ExtensionCapabilityBESL = (~(((uint32_t)(1) << 8) - 1) & (((uint32_t)(1) << 11) | (((uint32_t)(1) << 11) - 1))),
    kIOUSBUSB20ExtensionCapabilityBESLPhase = (8),
    kIOUSBUSB20ExtensionCapabilityBESLD = (~(((uint32_t)(1) << 12) - 1) & (((uint32_t)(1) << 15) | (((uint32_t)(1) << 15) - 1))),
    kIOUSBUSB20ExtensionCapabilityBESLDPhase = (12)
};

struct __attribute__((packed)) IOUSBDeviceCapabilitySuperSpeedUSB {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bDevCapabilityType;
    uint8_t bmAttributes;
    uint16_t wSpeedsSupported;
    uint8_t bFunctionalitySupport;
    uint8_t bU1DevExitLat;
    uint16_t wU2DevExitLat;
};
typedef struct IOUSBDeviceCapabilitySuperSpeedUSB IOUSBDeviceCapabilitySuperSpeedUSB;

enum {
    kIOUSBSuperSpeedDeviceCapabilityLTM = ((uint32_t)(1) << 1),
    kIOUSBSuperSpeedDeviceCapabilityLowSpeed = ((uint32_t)(1) << 0),
    kIOUSBSuperSpeedDeviceCapabilityFullSpeed = ((uint32_t)(1) << 1),
    kIOUSBSuperSpeedDeviceCapabilityHighSpeed = ((uint32_t)(1) << 2),
    kIOUSBSuperSpeedDeviceCapability5Gb = ((uint32_t)(1) << 3),
    kIOUSBSuperSpeedDeviceCapabilitySupportLowSpeed = 0,
    kIOUSBSuperSpeedDeviceCapabilitySupportFullSpeed = 1,
    kIOUSBSuperSpeedDeviceCapabilitySupportHighSpeed = 2,
    kIOUSBSuperSpeedDeviceCapabilitySupport5Gb = 3,
    kIOUSBSuperSpeedDeviceCapabilityU1DevExitLatMax = 10,
    kIOUSBSuperSpeedDeviceCapabilityU2DevExitLatMax = 2047
};

struct __attribute__((packed)) IOUSBDeviceCapabilitySuperSpeedPlusUSB {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bDevCapabilityType;
    uint8_t bReserved;
    uint32_t bmAttributes;
    uint16_t wFunctionalitySupport;
    uint16_t wReserved;
    uint32_t bmSublinkSpeedAttr[];
};
typedef struct IOUSBDeviceCapabilitySuperSpeedPlusUSB IOUSBDeviceCapabilitySuperSpeedPlusUSB;

enum {
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSpeedAttrCount = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 4) | (((uint32_t)(1) << 4) - 1))),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSpeedAttrCountPhase = (0),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSpeedIdCount = (~(((uint32_t)(1) << 5) - 1) & (((uint32_t)(1) << 8) | (((uint32_t)(1) << 8) - 1))),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSpeedIdCountPhase = (5),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkMinSpeedId = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 3) | (((uint32_t)(1) << 3) - 1))),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkMinSpeedIdPhase = (0),
    kIOUSBSuperSpeedPlusDeviceCapabilityReserved = (~(((uint32_t)(1) << 4) - 1) & (((uint32_t)(1) << 7) | (((uint32_t)(1) << 7) - 1))),
    kIOUSBSuperSpeedPlusDeviceCapabilityReservedPhase = (4),
    kIOUSBSuperSpeedPlusDeviceCapabilityMinRxLaneCount = (~(((uint32_t)(1) << 8) - 1) & (((uint32_t)(1) << 11) | (((uint32_t)(1) << 11) - 1))),
    kIOUSBSuperSpeedPlusDeviceCapabilityMinRxLaneCountPhase = (8),
    kIOUSBSuperSpeedPlusDeviceCapabilityMinTxLaneCount = (~(((uint32_t)(1) << 12) - 1) & (((uint32_t)(1) << 15) | (((uint32_t)(1) << 15) - 1))),
    kIOUSBSuperSpeedPlusDeviceCapabilityMinTxLaneCountPhase = (12),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSpeedId = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 3) | (((uint32_t)(1) << 3) - 1))),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSpeedIdPhase = (0),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkLSE = (~(((uint32_t)(1) << 4) - 1) & (((uint32_t)(1) << 5) | (((uint32_t)(1) << 5) - 1))),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkLSEPhase = (4),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkLSEBits = (0 << kIOUSBSuperSpeedPlusDeviceCapabilitySublinkLSEPhase),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkLSEKbits = (1 << kIOUSBSuperSpeedPlusDeviceCapabilitySublinkLSEPhase),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkLSEMbits = (2 << kIOUSBSuperSpeedPlusDeviceCapabilitySublinkLSEPhase),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkLSEGbits = (3 << kIOUSBSuperSpeedPlusDeviceCapabilitySublinkLSEPhase),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkType = (~(((uint32_t)(1) << 6) - 1) & (((uint32_t)(1) << 7) | (((uint32_t)(1) << 7) - 1))),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkTypePhase = (6),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSymmetry = ((uint32_t)(1) << 6),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSymmetryPhase = (6),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSymmetric = (0 << kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSymmetryPhase),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkAsymmetric = (1 << kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSymmetryPhase),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkDirection = ((uint32_t)(1) << 7),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkDirectionPhase = (7),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkDirectionRx = (0 << kIOUSBSuperSpeedPlusDeviceCapabilitySublinkDirectionPhase),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkDirectionTx = (1 << kIOUSBSuperSpeedPlusDeviceCapabilitySublinkDirectionPhase),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkReserved = (~(((uint32_t)(1) << 8) - 1) & (((uint32_t)(1) << 13) | (((uint32_t)(1) << 13) - 1))),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkReservedPhase = (8),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkProtocol = (~(((uint32_t)(1) << 14) - 1) & (((uint32_t)(1) << 15) | (((uint32_t)(1) << 15) - 1))),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkProtocolPhase = (14),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSpeedMantissa = (~(((uint32_t)(1) << 16) - 1) & (((uint32_t)(1) << 31) | (((uint32_t)(1) << 31) - 1))),
    kIOUSBSuperSpeedPlusDeviceCapabilitySublinkSpeedMantissaPhase = (16)
};

struct __attribute__((packed)) IOUSBDeviceCapabilityContainerID {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bDevCapabilityType;
    uint8_t bReservedID;
    uint8_t containerID[16];
};
typedef struct IOUSBDeviceCapabilityContainerID IOUSBDeviceCapabilityContainerID;

struct __attribute__((packed)) IOUSBPlatformCapabilityDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bDevCapabilityType;
    uint8_t bReserved;
    uuid_t PlatformCapabilityUUID;
};
typedef struct IOUSBPlatformCapabilityDescriptor IOUSBPlatformCapabilityDescriptor;

struct __attribute__((packed)) IOUSBDeviceCapabilityBillboardAltConfigCompatibility {
    uint16_t wSVID;
    uint32_t dwAlternateMode;
    uint8_t iAlternateModeString;
};
typedef struct IOUSBDeviceCapabilityBillboardAltConfigCompatibility IOUSBDeviceCapabilityBillboardAltConfigCompatibility;

struct __attribute__((packed)) IOUSBDeviceCapabilityBillboardAltConfig {
    uint16_t wSVID;
    uint8_t bAltenateMode;
    uint8_t iAlternateModeString;
};
typedef struct IOUSBDeviceCapabilityBillboardAltConfig IOUSBDeviceCapabilityBillboardAltConfig;

struct __attribute__((packed)) IOUSBDeviceCapabilityBillboard {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bDevCapabilityType;
    uint8_t iAdditionalInfoURL;
    uint8_t bNumberOfAlternateModes;
    uint8_t bPreferredAlternateMode;
    uint16_t vCONNPower;
    uint8_t bmConfigured[32];
    uint16_t bcdVersion;
    uint8_t bAdditionalFailureInfo;
    uint8_t bReserved;
    IOUSBDeviceCapabilityBillboardAltConfig pAltConfigurations[];
};
typedef struct IOUSBDeviceCapabilityBillboard IOUSBDeviceCapabilityBillboard;

struct __attribute__((packed)) IOUSBDeviceCapabilityBillboardAltMode {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bDevCapabilityType;
    uint8_t bIndex;
    uint32_t dwAlternateModeVdo;
};
typedef struct IOUSBDeviceCapabilityBillboardAltMode IOUSBDeviceCapabilityBillboardAltMode;

struct __attribute__((packed)) IOUSBInterfaceAssociationDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bFirstInterface;
    uint8_t bInterfaceCount;
    uint8_t bFunctionClass;
    uint8_t bFunctionSubClass;
    uint8_t bFunctionProtocol;
    uint8_t iFunction;
};
typedef struct IOUSBInterfaceAssociationDescriptor IOUSBInterfaceAssociationDescriptor;

struct __attribute__((packed)) IOUSBSuperSpeedEndpointCompanionDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bMaxBurst;
    uint8_t bmAttributes;
    uint16_t wBytesPerInterval;
};
typedef struct IOUSBSuperSpeedEndpointCompanionDescriptor IOUSBSuperSpeedEndpointCompanionDescriptor;

enum {
    kIOUSBSuperSpeedEndpointCompanionDescriptorMaxBurst = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 7) | (((uint32_t)(1) << 7) - 1))),
    kIOUSBSuperSpeedEndpointCompanionDescriptorMaxBurstPhase = (0),
    kIOUSBSuperSpeedEndpointCompanionDescriptorBulkMaxStreams = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 4) | (((uint32_t)(1) << 4) - 1))),
    kIOUSBSuperSpeedEndpointCompanionDescriptorBulkMaxStreamsPhase = (0),
    kIOUSBSuperSpeedEndpointCompanionDescriptorBulkReserved = (~(((uint32_t)(1) << 5) - 1) & (((uint32_t)(1) << 7) | (((uint32_t)(1) << 7) - 1))),
    kIOUSBSuperSpeedEndpointCompanionDescriptorBulkReservedPhase = (5),
    kIOUSBSuperSpeedEndpointCompanionDescriptorIsocMult = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 1) | (((uint32_t)(1) << 1) - 1))),
    kIOUSBSuperSpeedEndpointCompanionDescriptorIsocMultPhase = (0),
    kIOUSBSuperSpeedEndpointCompanionDescriptorIsocReserved = (~(((uint32_t)(1) << 2) - 1) & (((uint32_t)(1) << 6) | (((uint32_t)(1) << 6) - 1))),
    kIOUSBSuperSpeedEndpointCompanionDescriptorIsocReservedPhase = (2),
    kIOUSBSuperSpeedEndpointCompanionDescriptorSSPIsocCompanion = ((uint32_t)(1) << 7)
};

struct __attribute__((packed)) IOUSBSuperSpeedPlusIsochronousEndpointCompanionDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint16_t wReserved;
    uint32_t dwBytesPerInterval;
};
typedef struct IOUSBSuperSpeedPlusIsochronousEndpointCompanionDescriptor IOUSBSuperSpeedPlusIsochronousEndpointCompanionDescriptor;

struct __attribute__((packed)) IOUSB20HubDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bNumberPorts;
    uint16_t wHubCharacteristics;
    uint8_t bPowerOnToPowerGood;
    uint8_t bHubControllerCurrent;
    uint8_t deviceRemovable[2];
    uint8_t reserved[2];
};
typedef struct IOUSB20HubDescriptor IOUSB20HubDescriptor;

struct __attribute__((packed)) IOUSBSuperSpeedHubDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bNumberPorts;
    uint16_t wHubCharacteristics;
    uint8_t bPowerOnToPowerGood;
    uint8_t bHubControllerCurrent;
    uint8_t bHubDecodeLatency;
    uint16_t wHubDelay;
    uint16_t deviceRemovable;
};
typedef struct IOUSBSuperSpeedHubDescriptor IOUSBSuperSpeedHubDescriptor;

enum {
    kIOUSBSuperSpeedHubCharacteristicsPowerSwitchingMask = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 1) | (((uint32_t)(1) << 1) - 1))),
    kIOUSBSuperSpeedHubCharacteristicsPowerSwitchingGanged = (0 << (0)),
    kIOUSBSuperSpeedHubCharacteristicsPowerSwitchingIndividual = (1 << (0)),
    kIOUSBSuperSpeedHubCharacteristicsCompoundDevice = ((uint32_t)(1) << 2),
    kIOUSBSuperSpeedHubCharacteristicsOverCurrentMask = (~(((uint32_t)(1) << 3) - 1) & (((uint32_t)(1) << 4) | (((uint32_t)(1) << 4) - 1))),
    kIOUSBSuperSpeedHubCharacteristicsOverCurrentGlobal = (0 << (3)),
    kIOUSBSuperSpeedHubCharacteristicsOverCurrentIndividual = (1 << (3)),
    kIOUSBSuperSpeedHubCharacteristicsReserved = (~(((uint32_t)(1) << 5) - 1) & (((uint32_t)(1) << 15) | (((uint32_t)(1) << 15) - 1))),
    kIOUSBSuperSpeedHubDecodeLatencyMax = 10,
    kIOUSBSuperSpeedHubDelayMax = 400
};

struct __attribute__((packed)) UASPipeDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bPipeID;
    uint8_t bReserved;
};
typedef struct UASPipeDescriptor UASPipeDescriptor;

struct __attribute__((packed)) IOUSBHIDDescriptor {
    uint8_t descLen;
    uint8_t descType;
    uint16_t descVersNum;
    uint8_t hidCountryCode;
    uint8_t hidNumDescriptors;
    uint8_t hidDescriptorType;
    uint8_t hidDescriptorLengthLo;
    uint8_t hidDescriptorLengthHi;
};
typedef struct IOUSBHIDDescriptor IOUSBHIDDescriptor;

struct __attribute__((packed)) IOUSBHIDReportDesc {
    uint8_t hidDescriptorType;
    uint8_t hidDescriptorLengthLo;
    uint8_t hidDescriptorLengthHi;
};
typedef struct IOUSBHIDReportDesc IOUSBHIDReportDesc;

struct __attribute__((packed)) IOUSBDFUDescriptor {
    uint8_t bLength;
    uint8_t bDescriptorType;
    uint8_t bmAttributes;
    uint16_t wDetachTimeout;
    uint16_t wTransferSize;
};
typedef struct IOUSBDFUDescriptor IOUSBDFUDescriptor;

struct __attribute__((packed)) IOUSBDeviceRequest {
    uint8_t bmRequestType;
    uint8_t bRequest;
    uint16_t wValue;
    uint16_t wIndex;
    uint16_t wLength;
};
typedef struct IOUSBDeviceRequest IOUSBDeviceRequest;

struct __attribute__((packed)) IOUSBDeviceRequestSetSELData {
    uint8_t u1Sel;
    uint8_t u1Pel;
    uint16_t u2Sel;
    uint16_t u2Pel;
};
typedef struct IOUSBDeviceRequestSetSELData IOUSBDeviceRequestSetSELData;

enum tIOUSBDeviceRequestDirectionValue {
    kIOUSBDeviceRequestDirectionValueOut = 0,
    kIOUSBDeviceRequestDirectionValueIn = 1
};
typedef enum tIOUSBDeviceRequestDirectionValue tIOUSBDeviceRequestDirectionValue;

enum tIOUSBDeviceRequestTypeValue {
    kIOUSBDeviceRequestTypeValueStandard = 0,
    kIOUSBDeviceRequestTypeValueClass = 1,
    kIOUSBDeviceRequestTypeValueVendor = 2
};
typedef enum tIOUSBDeviceRequestTypeValue tIOUSBDeviceRequestTypeValue;

enum tIOUSBDeviceRequestRecipientValue {
    kIOUSBDeviceRequestRecipientValueDevice = 0,
    kIOUSBDeviceRequestRecipientValueInterface = 1,
    kIOUSBDeviceRequestRecipientValueEndpoint = 2,
    kIOUSBDeviceRequestRecipientValueOther = 3
};
typedef enum tIOUSBDeviceRequestRecipientValue tIOUSBDeviceRequestRecipientValue;

enum tIOUSBDeviceRequest {
    kIOUSBDeviceRequestSize = 8,
    kIOUSBDeviceRequestDirectionMask = ((uint32_t)(1) << 7),
    kIOUSBDeviceRequestDirectionPhase = (7),
    kIOUSBDeviceRequestDirectionOut = (kIOUSBDeviceRequestDirectionValueOut << kIOUSBDeviceRequestDirectionPhase),
    kIOUSBDeviceRequestDirectionIn = (kIOUSBDeviceRequestDirectionValueIn << kIOUSBDeviceRequestDirectionPhase),
    kIOUSBDeviceRequestTypeMask = (~(((uint32_t)(1) << 5) - 1) & (((uint32_t)(1) << 6) | (((uint32_t)(1) << 6) - 1))),
    kIOUSBDeviceRequestTypePhase = (5),
    kIOUSBDeviceRequestTypeStandard = (kIOUSBDeviceRequestTypeValueStandard << kIOUSBDeviceRequestTypePhase),
    kIOUSBDeviceRequestTypeClass = (kIOUSBDeviceRequestTypeValueClass << kIOUSBDeviceRequestTypePhase),
    kIOUSBDeviceRequestTypeVendor = (kIOUSBDeviceRequestTypeValueVendor << kIOUSBDeviceRequestTypePhase),
    kIOUSBDeviceRequestRecipientMask = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 4) | (((uint32_t)(1) << 4) - 1))),
    kIOUSBDeviceRequestRecipientPhase = (0),
    kIOUSBDeviceRequestRecipientDevice = (kIOUSBDeviceRequestRecipientValueDevice << kIOUSBDeviceRequestRecipientPhase),
    kIOUSBDeviceRequestRecipientInterface = (kIOUSBDeviceRequestRecipientValueInterface << kIOUSBDeviceRequestRecipientPhase),
    kIOUSBDeviceRequestRecipientEndpoint = (kIOUSBDeviceRequestRecipientValueEndpoint << kIOUSBDeviceRequestRecipientPhase),
    kIOUSBDeviceRequestRecipientOther = (kIOUSBDeviceRequestRecipientValueOther << kIOUSBDeviceRequestRecipientPhase)
};

enum {
    kIOUSBDeviceRequestGetStatus = 0,
    kIOUSBDeviceRequestClearFeature = 1,
    kIOUSBDeviceRequestGetState = 2,
    kIOUSBDeviceRequestSetFeature = 3,
    kIOUSBDeviceRequestSetAddress = 5,
    kIOUSBDeviceRequestGetDescriptor = 6,
    kIOUSBDeviceRequestSetDescriptor = 7,
    kIOUSBDeviceRequestGetConfiguration = 8,
    kIOUSBDeviceRequestSetConfiguration = 9,
    kIOUSBDeviceRequestGetInterface = 10,
    kIOUSBDeviceRequestSetInterface = 11,
    kIOUSBDeviceRequestSynchFrame = 12,
    kIOUSBDeviceRequestSetSel = 48,
    kIOUSBDeviceRequestSetIsochronousDelay = 49
};

enum {
    kIOUSBDeviceStatusSelfPowered = ((uint32_t)(1) << 0),
    kIOUSBDeviceStatusRemoteWakeEnable = ((uint32_t)(1) << 1),
    kIOUSBDeviceStatusU1Enable = ((uint32_t)(1) << 2),
    kIOUSBDeviceStatusU2Enable = ((uint32_t)(1) << 3),
    kIOUSBDeviceStatusLTMEnable = ((uint32_t)(1) << 4),
    kIOUSBInterfaceStatusRemoteWakeCapable = ((uint32_t)(1) << 0),
    kIOUSBInterfaceStatusRemoteWakeEnable = ((uint32_t)(1) << 1),
    IOUSBEndpointStatusHalt = ((uint32_t)(1) << 0)
};

enum {
    kIOUSBDeviceFeatureSelectorRemoteWakeup = 1,
    kIOUSBDeviceFeatureSelectorTestMode = 2,
    kIOUSBDeviceFeatureSelectorU1Enable = 48,
    kIOUSBDeviceFeatureSelectorU2Enable = 49,
    kIOUSBDeviceFeatureSelectorLTMEnable = 50,
    kIOUSBInterfaceFeatureSelectorSuspend = 0,
    IOUSBEndpointFeatureSelectorStall = 0
};

enum {
    kIOUSBInterfaceSuspendLowPower = ((uint32_t)(1) << 0),
    kIOUSBInterfaceSuspendRemoteWakeEnable = ((uint32_t)(1) << 1)
};

enum {
    kIOUSBHubPort2PortExitLatencyNs = 1000,
    kIOUSBHubDelayNs = 400
};

enum {
    kIOUSBPingResponseTimeNs = 400
};

enum tIOUSBBusVoltage {
    kIOUSBBusVoltageDefault = 5
};

enum tIOUSB20BusCurrent {
    kIOUSB20BusCurrentMinimum = 100,
    kIOUSB20BusCurrentDefault = 500,
    kIOUSB20BusCurrentMaxPowerUnits = 2
};

enum tIOUSB30BusCurrent {
    kIOUSB30BusCurrentMinimum = 150,
    kIOUSB30BusCurrentDefault = 900,
    kIOUSB30BusCurrentMaxPowerUnits = 8
};

enum tIOUSBTopology {
    kIOUSBTopologyHost = 1,
    kIOUSBTopologyRootPort = 2,
    kIOUSBTopology1Hub = 3,
    kIOUSBTopology2Hub = 4,
    kIOUSBTopology3Hub = 5,
    kIOUSBTopology4Hub = 6,
    kIOUSBTopology5Hub = 7,
    kIOUSBTopologyTierLimit = kIOUSBTopology5Hub
};

enum tIOUSB30ResetTimeout {
    kIOUSB30ResetMinimumTimeout = 80,
    kIOUSB30ResetTypicalTimeout = 100,
    kIOUSB30ResetMaximumTimeout = 120,
    kIOUSB30ResetMaximumWithMarginTimeout = 150
};

enum tIOUSB30LinkStateTimeout {
    kIOUSB30LinkStateSSInactiveQuietTimeout = 12,
    kIOUSB30LinkStateRxDetectQuietTimeout = 12,
    kIOUSB30LinkStatePollingLFPSTimeout = 360,
    kIOUSB30LinkStatePollingActiveTimeout = 12,
    kIOUSB30LinkStatePollingConfigurationTimeout = 12,
    kIOUSB30LinkStatePollingIdleTimeout = 2,
    kIOUSB30LinkStateU0RecoveryTimeout = 1,
    kIOUSB30LinkStateU0LTimeout = 0,
    kIOUSB30LinkStateU1NoLFPSResponseTimeout = 2,
    kIOUSB30LinkStateU1PingTimeout = 300,
    kIOUSB30LinkStateU2NoLFPSResponseTimeout = 2,
    kIOUSB30LinKStateU2RxDetectDelay = 100,
    kIOUSB30LinkStateU3NoLFPSResponseTimeout = 10,
    kIOUSB30LinkStateU3WakeupRetryDelay = 100,
    kIOUSB30LinkStateU3RxDetectDelay = 100,
    kIOUSB30LinkStateRecoveryActiveTimeout = 12,
    kIOUSB30LinkStateRecoveryConfigurationTimeout = 6,
    kIOUSB30LinkStateRecoveryIdleTimeout = 2,
    kIOUSB30LinkStateLoopbackExitTimeout = 2,
    kIOUSB30LinkStateHotResetActiveTimeout = 12,
    kIOUSB30LinkStateHotResetExitTimeout = 2,
    kIOUSB30LinkStatePollingDeadline = (kIOUSB30LinkStatePollingLFPSTimeout + 1 + kIOUSB30LinkStatePollingActiveTimeout + kIOUSB30LinkStatePollingConfigurationTimeout + kIOUSB30LinkStatePollingIdleTimeout),
    kIOUSB30LinkStateSSResumeDeadline = (kIOUSB30LinkStateU3WakeupRetryDelay + kIOUSB30LinkStateU3NoLFPSResponseTimeout + kIOUSB30LinkStateRecoveryActiveTimeout + kIOUSB30LinkStateRecoveryConfigurationTimeout + kIOUSB30LinkStateRecoveryIdleTimeout),
    kIOUSB30LinkStateRecoveryDeadline = (kIOUSB30LinkStateRecoveryActiveTimeout + kIOUSB30LinkStateRecoveryConfigurationTimeout + kIOUSB30LinkStateRecoveryIdleTimeout + 1),
    kIOUSB30LinkStateHotResetDeadline = kIOUSB30LinkStateHotResetActiveTimeout + kIOUSB30LinkStateHotResetExitTimeout + 1
};

enum tIOUSB30DeviceNotificationType {
    kIOUSB30DeviceNotificationTypeFunctionWake = 1,
    kIOUSB30DeviceNotificationTypeLatencyTolerance = 2,
    kIOUSB30DeviceNotificationTypeBusIntervalAdjustment = 3,
    kIOUSB30DeviceNotificationTypeHostRoleRequest = 4,
    kIOUSB30DeviceNotificationTypeSublinkSpeed = 5
};

enum tIOUSB30TimingParameters {
    kIOUSB30TimingParameterBELTDefaultNs = 1 * 1000 * 1000,
    kIOUSB30TimingParameterBELTMinNs = 125 * 1000
};

enum tIOUSB30HubPortStatusCode {
    kIOUSB30HubPortStatusCodeStandard = 0,
    kIOUSB30HubPortStatusCodePD = 1,
    kIOUSB30HubPortStatusCodeExt = 2,
    kIOUSB30HubPortStatusCodeCount = 3
};

enum {
    kIOUSB30RetimerDepthLimit = 4
};

struct __attribute__((packed)) IOUSB30HubPortStatusExt {
    uint16_t wPortStatus;
    uint16_t wPortChange;
    uint32_t dwExtPortStatus;
};

enum tIOUSB30HubExtStatus {
    kIOUSB30HubExtStatusRxSublinkSpeedID = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 3) | (((uint32_t)(1) << 3) - 1))),
    kIOUSB30HubExtStatusRxSublinkSpeedIDPhase = (0),
    kIOUSB30HubExtStatusTxSublinkSpeedID = (~(((uint32_t)(1) << 4) - 1) & (((uint32_t)(1) << 7) | (((uint32_t)(1) << 7) - 1))),
    kIOUSB30HubExtStatusTxSublinkSpeedIDPhase = (4),
    kIOUSB30HubExtStatusRxLaneCount = (~(((uint32_t)(1) << 8) - 1) & (((uint32_t)(1) << 11) | (((uint32_t)(1) << 11) - 1))),
    kIOUSB30HubExtStatusRxLaneCountPhase = (8),
    kIOUSB30HubExtStatusTxLaneCount = (~(((uint32_t)(1) << 12) - 1) & (((uint32_t)(1) << 15) | (((uint32_t)(1) << 15) - 1))),
    kIOUSB30HubExtStatusTxLaneCountPhase = (12)
};

enum tIOUSB40LinkStateTimeout {
    kPortReadyTimeout = 1100,
    kKeepAliveTimeout = 20
};

#ifdef __cplusplus
}
#endif
