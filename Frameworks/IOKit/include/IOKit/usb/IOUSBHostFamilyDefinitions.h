#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <IOKit/IOTypes.h>
#include <libkern/OSByteOrder.h>

#ifdef __cplusplus
extern "C" {
#endif

enum tIOUSBHostConnectionSpeed {
    kIOUSBHostConnectionSpeedNone = 0,
    kIOUSBHostConnectionSpeedFull = 1,
    kIOUSBHostConnectionSpeedLow = 2,
    kIOUSBHostConnectionSpeedHigh = 3,
    kIOUSBHostConnectionSpeedSuper = 4,
    kIOUSBHostConnectionSpeedSuperPlus = 5,
    kIOUSBHostConnectionSpeedSuperPlusBy2 = 6,
    kIOUSBHostConnectionSpeedOther = 7,
    kIOUSBHostConnectionSpeedCount = 8
};

enum tIOUSBHostPortType {
    kIOUSBHostPortTypeStandard = 0,
    kIOUSBHostPortTypeCaptive,
    kIOUSBHostPortTypeInternal,
    kIOUSBHostPortTypeAccessory,
    kIOUSBHostPortTypeExpressCard,
    kIOUSBHostPortTypeC,
    kIOUSBHostPortTypeUnknown
};

enum tIOUSBHostPortStatus {
    kIOUSBHostPortStatusPortTypeMask = (~(((uint32_t)(1) << 0) - 1) & (((uint32_t)(1) << 3) | (((uint32_t)(1) << 3) - 1))),
    kIOUSBHostPortStatusPortTypePhase = (0),
    kIOUSBHostPortStatusPortTypeStandard = (kIOUSBHostPortTypeStandard << (0)),
    kIOUSBHostPortStatusPortTypeCaptive = (kIOUSBHostPortTypeCaptive << (0)),
    kIOUSBHostPortStatusPortTypeInternal = (kIOUSBHostPortTypeInternal << (0)),
    kIOUSBHostPortStatusPortTypeAccessory = (kIOUSBHostPortTypeAccessory << (0)),
    kIOUSBHostPortStatusPortTypeReserved = (~(((uint32_t)(1) << 4) - 1) & (((uint32_t)(1) << 7) | (((uint32_t)(1) << 7) - 1))),
    kIOUSBHostPortStatusConnectedSpeedMask = (~(((uint32_t)(1) << 8) - 1) & (((uint32_t)(1) << 10) | (((uint32_t)(1) << 10) - 1))),
    kIOUSBHostPortStatusConnectedSpeedPhase = (8),
    kIOUSBHostPortStatusConnectedSpeedNone = (kIOUSBHostConnectionSpeedNone << (8)),
    kIOUSBHostPortStatusConnectedSpeedFull = (kIOUSBHostConnectionSpeedFull << (8)),
    kIOUSBHostPortStatusConnectedSpeedLow = (kIOUSBHostConnectionSpeedLow << (8)),
    kIOUSBHostPortStatusConnectedSpeedHigh = (kIOUSBHostConnectionSpeedHigh << (8)),
    kIOUSBHostPortStatusConnectedSpeedSuper = (kIOUSBHostConnectionSpeedSuper << (8)),
    kIOUSBHostPortStatusConnectedSpeedSuperPlus = (kIOUSBHostConnectionSpeedSuperPlus << (8)),
    kIOUSBHostPortStatusConnectedSpeedSuperPlusBy2 = (kIOUSBHostConnectionSpeedSuperPlusBy2 << (8)),
    kIOUSBHostPortStatusConnectedSpeedOther = (kIOUSBHostConnectionSpeedOther << (8)),
    kIOUSBHostPortStatusResetting = ((uint32_t)(1) << 11),
    kIOUSBHostPortStatusEnabled = ((uint32_t)(1) << 12),
    kIOUSBHostPortStatusSuspended = ((uint32_t)(1) << 13),
    kIOUSBHostPortStatusOvercurrent = ((uint32_t)(1) << 14),
    kIOUSBHostPortStatusTestMode = ((uint32_t)(1) << 15)
};

#define kIOUSBTransportDextEntitlement "com.apple.developer.driverkit.transport.usb"
#define kIOUSBHostVMEntitlement "com.apple.vm.device-access"
#define kIOUSBHostControllerInterfaceEntitlement "com.apple.developer.usb.host-controller-interface"
#define kIOUSBBillboardEntitlement "com.apple.developer.usb.billboard"
#define kIOUSBHostDeviceClassName "IOUSBHostDevice"
#define kIOUSBHostInterfaceClassName "IOUSBHostInterface"
#define kUSBHostMatchingPropertyVendorID "idVendor"
#define kUSBHostMatchingPropertyProductID "idProduct"
#define kUSBHostMatchingPropertyProductIDMask "idProductMask"
#define kUSBHostMatchingPropertyProductIDArray "idProductArray"
#define kUSBHostMatchingPropertyDeviceClass "bDeviceClass"
#define kUSBHostMatchingPropertyDeviceSubClass "bDeviceSubClass"
#define kUSBHostMatchingPropertyDeviceProtocol "bDeviceProtocol"
#define kUSBHostMatchingPropertyDeviceReleaseNumber "bcdDevice"
#define kUSBHostMatchingPropertyDeviceReleaseNumberRange "bcdDeviceRange"
#define kUSBHostMatchingPropertyConfigurationValue "bConfigurationValue"
#define kUSBHostMatchingPropertyInterfaceClass "bInterfaceClass"
#define kUSBHostMatchingPropertyInterfaceSubClass "bInterfaceSubClass"
#define kUSBHostMatchingPropertyInterfaceProtocol "bInterfaceProtocol"
#define kUSBHostMatchingPropertyInterfaceNumber "bInterfaceNumber"
#define kUSBHostMatchingPropertySpeed "USBSpeed"
#define kUSBHostMatchingPropertyPortType "USBPortType"
#define kUSBHostPropertyLocationID "locationID"
#define kUSBHostPropertyDebugOptions "kUSBDebugOptions"
#define kUSBHostPropertyWakePowerSupply "kUSBWakePowerSupply"
#define kUSBHostPropertySleepPowerSupply "kUSBSleepPowerSupply"
#define kUSBHostPropertyWakePortCurrentLimit "kUSBWakePortCurrentLimit"
#define kUSBHostPropertySleepPortCurrentLimit "kUSBSleepPortCurrentLimit"
#define kUSBHostPropertyFailedRemoteWake "kUSBFailedRemoteWake"
#define kUSBHostPropertyBusCurrentPoolID "UsbBusCurrentPoolID"
#define kUSBHostPropertySmcBusCurrentPoolID "UsbSmcBusCurrentPoolID"
#define kUSBHostPropertyForcePower "UsbForcePower"
#define kUSBHostPropertyLinkSpeed "UsbLinkSpeed"
#define kUSBHostPropertyForceHardwareException "UsbHardwareException"
#define kUSBHostPropertyAllowSoftRetry "UsbAllowSoftRetry"
#define kUSBHostPropertyExclusiveOwner "UsbExclusiveOwner"
#define kUSBHostUserClientPropertyEntitlementRequired "UsbUserClientEntitlementRequired"
#define kUSBHostUserClientPropertyEntitlement "UsbUserClientEntitlement"
#define kUSBHostUserClientPropertyEntitlementExceptionAllowUnlocked "UsbUserClientEntitlementExceptionAllowUnlocked"
#define kUSBHostUserClientPropertyEnableReset "UsbUserClientEnableReset"
#define kUSBHostUserClientPropertyEnableDataToggleReset "UsbUserClientEnableDataToggleReset"
#define kUSBHostUserClientPropertyBufferStatistics "UsbUserClientBufferStatistics"
#define kUSBHostUserClientPropertyBufferAllocations "UsbUserClientBufferAllocations"
#define kUSBHostDevicePropertyVendorString "kUSBVendorString"
#define kUSBHostDevicePropertySerialNumberString "kUSBSerialNumberString"
#define kUSBHostDevicePropertyContainerID "kUSBContainerID"
#define kUSBHostDevicePropertyFailedRequestedPower "kUSBFailedRequestedPower"
#define kUSBHostDevicePropertyUSB3Preferred "Usb3LinkPreferred"
#define kUSBHostDevicePropertyUSB3Required "Usb3LinkRequired"
#define kUSBHostDevicePropertyResumeRecoveryTime "kUSBResumeRecoveryTime"
#define kUSBHostDevicePropertyPreferredConfiguration "kUSBPreferredConfiguration"
#define kUSBHostDevicePropertyPreferredRecoveryConfiguration "kUSBPreferredRecoveryConfiguration"
#define kUSBHostDevicePropertyCurrentConfiguration "kUSBCurrentConfiguration"
#define kUSBHostDevicePropertyRemoteWakeOverride "kUSBRemoteWakeOverride"
#define kUSBHostDevicePropertyConfigurationDescriptorOverride "kUSBConfigurationDescriptorOverride"
#define kUSBHostDevicePropertyDeviceDescriptorOverride "kUSBDeviceDescriptorOverride"
#define kUSBHostDevicePropertyConfigurationCurrentOverride "kUSBConfigurationCurrentOverride"
#define kUSBHostDevicePropertyResetDurationOverride "kUSBResetDurationOverride"
#define kUSBHostDevicePropertyDesiredChargingCurrent "kUSBDesiredChargingCurrent"
#define kUSBHostDevicePropertyDescriptorOverride "kUSBDescriptorOverride"
#define kUSBHostDescriptorOverrideVendorStringIndex "UsbDescriptorOverrideVendorStringIndex"
#define kUSBHostDescriptorOverrideProductStringIndex "UsbDescriptorOverrideProductStringIndex"
#define kUSBHostDescriptorOverrideSerialNumberStringIndex "UsbDescriptorOverrideSerialNumberStringIndex"
#define kUSBHostDevicePropertyDeviceECID "UsbAppleDeviceECID"
#define kUSBHostDevicePropertyDeviceUDID "UsbAppleDeviceUDID"
#define kUSBHostDevicePropertyEnableLPM "UsbLinkPowerManagement"
#define kUSBHostDevicePropertyDisablePortLPM "kUSBHostDeviceDisablePortLPM"
#define kUSBHostDevicePropertyStreamsSupported "UsbStreamsSupported"
#define kUSBHostDevicePropertyEnumerationState "UsbEnumerationState"
#define kUSBHostDevicePropertySignature "UsbDeviceSignature"
#define kUSBHostDevicePropertyFunction "UsbDeviceFunction"
#define kUSBHostDevicePropertyTunnel "UsbTunnel"
#define kUSBHostDevicePropertyPowerSinkCapability "UsbPowerSinkCapability"
#define kUSBHostDevicePropertyPowerSinkAllocation "UsbPowerSinkAllocation"
#define kUSBHostDevicePropertyIdlePolicy "UsbIdlePolicy"
#define kUSBHostBillboardDevicePropertyVersion "UsbBillboardVersion"
#define kUSBHostBillboardDevicePropertySupportedModes "UsbBillboardSupportedModes"
#define kUSBHostBillboardDevicePropertyPreferredMode "UsbBillboardPreferredMode"
#define kUSBHostBillboardDevicePropertyCurrentMode "UsbBillboardCurrentMode"
#define kUSBHostBillboardDevicePropertyModeValueUSB4 "USB4"
#define kUSBHostBillboardDevicePropertyModeValueThunderbolt "Thunderbolt"
#define kUSBHostBillboardDevicePropertyModeValueDisplayPort "DisplayPort"
#define kUSBHostBillboardDevicePropertyAltModeFailed "UsbBillboardAltModeFailed"
#define kUSBHostBillboardDevicePropertyAltModePowerFailed "UsbBillboardAltModePowerFailed"
#define kUSBHostInterfacePropertyAlternateSetting "bAlternateSetting"
#define kUSBHostPortPropertyStatus "port-status"
#define kUSBHostPortPropertyOvercurrent "UsbHostPortOvercurrent"
#define kUSBHostPortPropertyPortNumber "port"
#define kUSBHostPortPropertyRemovable "removable"
#define kUSBHostPortPropertyTestMode "kUSBTestMode"
#define kUSBHostPortPropertyUsb3ComplianceMode "kUSBHostPortPropertyUsb3ComplianceMode"
#define kUSBHostPortPropertySimulateInterrupt "kUSBSimulateInterrupt"
#define kUSBHostPortPropertyBusCurrentAllocation "kUSBBusCurrentAllocation"
#define kUSBHostPortPropertyBusCurrentSleepAllocation "kUSBBusCurrentSleepAllocation"
#define kUSBHostPortPropertyConnectable "UsbConnectable"
#define kUSBHostPortPropertyConnectorType "UsbConnector"
#define kUSBHostPortPropertyCompanionIndex "kUSBCompanionIndex"
#define kUSBHostPortPropertyDisconnectInterval "kUSBDisconnectInterval"
#define kUSBHostPortPropertyCompanionPortNumber "UsbCompanionPortNumber"
#define kUSBHostPortPropertyPowerSource "UsbPowerSource"
#define kUSBHostPortPropertyUSB3Mode "Usb3Mode"
#define kUSBHostPortPropertyExternalDeviceResetController "kUSBHostPortExternalDeviceResetController"
#define kUSBHostPortPropertyExternalDevicePowerController "kUSBHostPortExternalDevicePowerController"
#define kUSBHostPortPropertyCardReader "kUSBHostPortPropertyCardReader"
#define kUSBHostPortPropertyCardReaderValidateDescriptors "kUSBHostPortPropertyCardReaderValidateDescriptors"
#define kUSBHostPortPropertyLinkSpeedLimit "UsbHostPortLinkSpeedLimit"
#define kUSBHostPortPropertyIOPortServicePath "UsbIOPort"
#define kUSBHostPortPropertyProtocolCompanionRevision1 "UsbProtocolCompanion (1.x)"
#define kUSBHostPortPropertyProtocolCompanionRevision2 "UsbProtocolCompanion (2.0)"
#define kUSBHostPortPropertyProtocolCompanionRevision3 "UsbProtocolCompanion (3.x)"
#define kUSBHostPortPropertyProtocolRevision1 "UsbProtocol (1.x)"
#define kUSBHostPortPropertyProtocolRevision2 "UsbProtocol (2.0)"
#define kUSBHostPortPropertyProtocolRevision3 "UsbProtocol (3.x)"
#define kUSBHostPortPropertyProtocolRevision4 "UsbProtocol (4.0)"
#define kUSBHostPortPropertyUSB2Repeater "Usb2Repeater"
#define kUSBHostPortPropertyUSB2ExternalRemoteWake "Usb2ExternalRemoteWake"
#define kUSBHostPortPropertyTransportState "UsbTransportState"
#define kUSBHostHubPropertyPowerSupply "kUSBHubPowerSupply"
#define kUSBHostHubPropertyIdlePolicy "kUSBHubIdlePolicy"
#define kUSBHostHubPropertyStartupDelay "kUSBHubStartupDelay"
#define kUSBHostHubPropertyPortSequenceDelay "kUSBHubPortSequenceDelay"
#define kUSBHostHubPropertyHubPowerSupplyType "kUSBHubPowerSupplyType"
#define kUSBHostControllerPropertyIsochronousRequiresContiguous "kUSBIsochronousRequiresContiguous"
#define kUSBHostControllerPropertySleepSupported "kUSBSleepSupported"
#define kUSBHostControllerPropertyRTD3Supported "UsbRTD3Supported"
#define kUSBHostControllerPropertyCompanion "kUSBCompanion"
#define kUSBHostControllerPropertyLowSpeedCompanion "kUSBLowSpeedCompanion"
#define kUSBHostControllerPropertyFullSpeedCompanion "kUSBFullSpeedCompanion"
#define kUSBHostControllerPropertyHighSpeedCompanion "kUSBHighSpeedCompanion"
#define kUSBHostControllerPropertySuperSpeedCompanion "kUSBSuperSpeedCompanion"
#define kUSBHostControllerPropertyProtocolRevision "UsbHostControllerProtocolRevision"
#define kUSBHostControllerPropertyCompanionControllerName "UsbCompanionControllerName"
#define kUSBHostControllerPropertyPersistFullSpeedIsochronous "UsbHostControllerPersistFullSpeedIsochronous"
#define kUSBHostControllerPropertyDeferRegisterService "UsbHostControllerDeferRegisterService"
#define kUSBHostControllerPropertyControlRequestPolicy "UsbHostControllerControlRequestPolicy"
#define kUSBHostControllerPropertyPortWakeSourcesPolicy "UsbHostControllerPortWakeSourcesPolicy"
#define kUSBHostControllerPropertySoftRetryPolicy "UsbHostControllerSoftRetryPolicy"
#define kUSBHostControllerPropertyStreamPolicy "UsbHostControllerStreamPolicy"
#define kUSBHostControllerPropertyUSB2LPMPolicy "UsbHostControllerUSB2LPMPolicy"
#define kUSBHostControllerPropertyUSB3LPMPolicy "UsbHostControllerUSB3LPMPolicy"
#define kUSBHostControllerPropertyUSB4LPMPolicy "UsbHostControllerUSB4LPMPolicy"
#define kUSBHostControllerPropertyTierLimit "UsbHostControllerTierLimit"
#define kUSBHostControllerPropertyInterruptRMBS "UsbHostControllerInterruptRMBS"
#define kUSBHostControllerPropertyIsochronousRMBS "UsbHostControllerIsochronousRMBS"
#define kUSBHostDevicePropertyAddress "kUSBAddress"
#define kUSBHostDevicePropertyManufacturerStringIndex "iManufacturer"
#define kUSBHostDevicePropertySerialNumberStringIndex "iSerialNumber"
#define kUSBHostDevicePropertyProductStringIndex "iProduct"
#define kUSBHostDevicePropertyProductString "kUSBProductString"
#define kUSBHostDevicePropertyNumConfigs "bNumConfigurations"
#define kUSBHostDevicePropertyMaxPacketSize "bMaxPacketSize0"
#define kUSBHostDevicePropertyStandardVersion "bcdUSB"
#define kUSBHostInterfacePropertyStringIndex "iInterface"
#define kUSBHostInterfacePropertyString "kUSBString"
#define kUSBHostInterfacePropertyNumEndpoints "bNumEndpoints"
#define kAppleMaxPortCurrent "AAPL,current-available"
#define kAppleCurrentExtra "AAPL,current-extra"
#define kAppleMaxPortCurrentInSleep "AAPL,max-port-current-in-sleep"
#define kAppleCurrentExtraInSleep "AAPL,current-extra-in-sleep"
#define kAppleExternalConnectorBitmap "AAPL,ExternalConnectorBitmap"

#ifdef __cplusplus
}
#endif
