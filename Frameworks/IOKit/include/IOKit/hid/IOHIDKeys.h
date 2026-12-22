#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <IOKit/hidsystem/IOHIDParameter.h>
#include <IOKit/IOReturn.h>
#include <IOKit/IOMessage.h>
#include <IOKit/hid/IOHIDProperties.h>
#include <IOKit/hid/IOHIDDeviceTypes.h>
#include <IOKit/hid/IOHIDDeviceKeys.h>

#define kIOHIDDeviceKey "IOHIDDevice"
#define kIOHIDVendorIDSourceKey "VendorIDSource"
#define kIOHIDStandardTypeKey "StandardType"
#define kIOHIDSampleIntervalKey "SampleInterval"
#define kIOHIDResetKey "Reset"
#define kIOHIDKeyboardLanguageKey "KeyboardLanguage"
#define kIOHIDAltHandlerIdKey "alt_handler_id"
#define kIOHIDDisplayIntegratedKey "DisplayIntegrated"
#define kIOHIDProductIDMaskKey "ProductIDMask"
#define kIOHIDProductIDArrayKey "ProductIDArray"
#define kIOHIDPowerOnDelayNSKey "HIDPowerOnDelayNS"
#define kIOHIDCategoryKey "Category"
#define kIOHIDMaxResponseLatencyKey "MaxResponseLatency"
#define kIOHIDUniqueIDKey "UniqueID"
#define kIOHIDModelNumberKey "ModelNumber"
#define kIOHIDTransportUSBValue "USB"
#define kIOHIDTransportBluetoothValue "Bluetooth"
#define kIOHIDTransportBluetoothLowEnergyValue "BluetoothLowEnergy"
#define kIOHIDTransportAIDBValue "AID"
#define kIOHIDTransportI2CValue "I2C"
#define kIOHIDTransportSPIValue "SPI"
#define kIOHIDTransportSerialValue "Serial"
#define kIOHIDTransportIAPValue "iAP"
#define kIOHIDTransportAirPlayValue "AirPlay"
#define kIOHIDTransportSPUValue "SPU"
#define kIOHIDTransportBTAACPValue "BT-AACP"
#define kIOHIDTransportFIFOValue "FIFO"
#define kIOHIDTransportVirtualValue "Virtual"
#define kIOHIDTransportInductiveInBandValue "Inductive In-Band"
#define kIOHIDCategoryAutomotiveValue "Automotive"
#define kIOHIDElementKey "Elements"
#define kIOHIDElementCookieKey "ElementCookie"
#define kIOHIDElementTypeKey "Type"
#define kIOHIDElementCollectionTypeKey "CollectionType"
#define kIOHIDElementUsageKey "Usage"
#define kIOHIDElementUsagePageKey "UsagePage"
#define kIOHIDElementMinKey "Min"
#define kIOHIDElementMaxKey "Max"
#define kIOHIDElementScaledMinKey "ScaledMin"
#define kIOHIDElementScaledMaxKey "ScaledMax"
#define kIOHIDElementSizeKey "Size"
#define kIOHIDElementReportSizeKey "ReportSize"
#define kIOHIDElementReportCountKey "ReportCount"
#define kIOHIDElementReportIDKey "ReportID"
#define kIOHIDElementIsArrayKey "IsArray"
#define kIOHIDElementIsRelativeKey "IsRelative"
#define kIOHIDElementIsWrappingKey "IsWrapping"
#define kIOHIDElementIsNonLinearKey "IsNonLinear"
#define kIOHIDElementHasPreferredStateKey "HasPreferredState"
#define kIOHIDElementHasNullStateKey "HasNullState"
#define kIOHIDElementFlagsKey "Flags"
#define kIOHIDElementUnitKey "Unit"
#define kIOHIDElementUnitExponentKey "UnitExponent"
#define kIOHIDElementNameKey "Name"
#define kIOHIDElementValueLocationKey "ValueLocation"
#define kIOHIDElementDuplicateIndexKey "DuplicateIndex"
#define kIOHIDElementParentCollectionKey "ParentCollection"
#define kIOHIDElementVariableSizeKey "VariableSize"
#define kIOHIDElementVendorSpecificKey "VendorSpecific"
#define kIOHIDElementCookieMinKey "ElementCookieMin"
#define kIOHIDElementCookieMaxKey "ElementCookieMax"
#define kIOHIDElementUsageMinKey "UsageMin"
#define kIOHIDElementUsageMaxKey "UsageMax"
#define kIOHIDElementCalibrationMinKey "CalibrationMin"
#define kIOHIDElementCalibrationMaxKey "CalibrationMax"
#define kIOHIDElementCalibrationSaturationMinKey "CalibrationSaturationMin"
#define kIOHIDElementCalibrationSaturationMaxKey "CalibrationSaturationMax"
#define kIOHIDElementCalibrationDeadZoneMinKey "CalibrationDeadZoneMin"
#define kIOHIDElementCalibrationDeadZoneMaxKey "CalibrationDeadZoneMax"
#define kIOHIDElementCalibrationGranularityKey "CalibrationGranularity"
#define kIOHIDKeyboardSupportsEscKey "HIDKeyboardSupportsEscKey"
#define kIOHIDKeyboardSupportsDoNotDisturbKey "HIDKeyboardSupportsDoNotDisturbKey"

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOHIDOptionsTypeNone = 0,
    kIOHIDOptionsTypeSeizeDevice = 1,
    kIOHIDOptionsTypeMaskPrivate = 16711680
};
typedef uint32_t IOHIDOptionsType;

enum {
    kIOHIDQueueOptionsTypeNone = 0,
    kIOHIDQueueOptionsTypeEnqueueAll = 1
};
typedef uint32_t IOHIDQueueOptionsType;

enum {
    kIOHIDStandardTypeANSI = 0,
    kIOHIDStandardTypeISO = 1,
    kIOHIDStandardTypeJIS = 2,
    kIOHIDStandardTypeUnspecified = 4294967295U
};
typedef uint32_t IOHIDStandardType;

enum {
    kIOHIDKeyboardPhysicalLayoutTypeUnknown = 0,
    kIOHIDKeyboardPhysicalLayoutType101 = 1,
    kIOHIDKeyboardPhysicalLayoutType103 = 2,
    kIOHIDKeyboardPhysicalLayoutType102 = 3,
    kIOHIDKeyboardPhysicalLayoutType104 = 4,
    kIOHIDKeyboardPhysicalLayoutType106 = 5,
    kIOHIDKeyboardPhysicalLayoutTypeVendor = 6
};
typedef uint32_t IOHIDKeyboardPhysicalLayoutType;

#define kIOHIDDigitizerGestureCharacterStateKey "DigitizerCharacterGestureState"
#define kIOHIDKeyboardCapsLockDelay "CapsLockDelay"
#define kIOHIDKeyboardEjectDelay "EjectDelay"
#define kFnFunctionUsageMapKey "FnFunctionUsageMap"
#define kFnKeyboardUsageMapKey "FnKeyboardUsageMap"
#define kNumLockKeyboardUsageMapKey "NumLockKeyboardUsageMap"
#define kKeyboardUsageMapKey "KeyboardUsageMap"
#define kIOHIDDeviceOpenedByEventSystemKey "DeviceOpenedByEventSystem"
#define kIOHIDDeviceSuspendKey "IOHIDDeviceSuspend"
#define kIOHIDMaxReportBufferCountKey "MaxReportBufferCount"
#define kIOHIDReportBufferEntrySizeKey "ReportBufferEntrySize"
#define kIOHIDSensorPropertyReportIntervalKey kIOHIDReportIntervalKey
#define kIOHIDSensorPropertySampleIntervalKey kIOHIDSampleIntervalKey
#define kIOHIDSensorPropertyBatchIntervalKey kIOHIDBatchIntervalKey
#define kIOHIDSensorPropertyReportLatencyKey kIOHIDSensorPropertyBatchIntervalKey
#define kIOHIDSensorPropertyMaxFIFOEventsKey "MaxFIFOEvents"
#define kIOHIDDigitizerSurfaceSwitchKey "DigitizerSurfaceSwitch"
#define kIOHIDKeyboardLayoutValueKey "HIDKeyboardLayoutValue"
#define kIOHIDPointerAccelerationAlgorithmKey "HIDPointerAccelerationAlgorithm"
#define kIOHIDScrollAccelerationAlgorithmKey "HIDScrollAccelerationAlgorithm"

enum {
    kIOHIDAccelerationAlgorithmTypeTable,
    kIOHIDAccelerationAlgorithmTypeParametric,
    kIOHIDAccelerationAlgorithmTypeDefault
};
typedef uint8_t IOHIDAccelerationAlgorithmType;

#define kIOHIDPointerAccelerationMinimumKey "HIDPointerAccelerationMinimum"
#define kIOHIDPrimaryTrackpadCanBeDisabledKey "PrimaryTrackpadCanBeDisabled"
#define kIOHIDKeyboardFunctionKeyCountKey "HIDKeyboardFunctionKeyCount"

#ifdef __cplusplus
}
#endif
