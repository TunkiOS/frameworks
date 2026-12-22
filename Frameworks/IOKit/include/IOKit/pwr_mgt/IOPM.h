#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>
#include <IOKit/IOMessage.h>
#include <IOKit/IOReturn.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOPMMaxPowerStates = 10,
    IOPMMaxPowerStates = kIOPMMaxPowerStates
};
typedef unsigned long IOPMPowerFlags;

enum {
    kIOPMPowerOn = 2,
    kIOPMDeviceUsable = 32768,
    kIOPMLowPower = 65536,
    kIOPMPreventIdleSleep = 64,
    kIOPMSleepCapability = 4,
    kIOPMRestartCapability = 128,
    kIOPMSleep = 1,
    kIOPMRestart = 128,
    kIOPMInitialDeviceState = 256,
    kIOPMRootDomainState = 512
};

enum {
    kIOPMClockNormal = 4,
    kIOPMClockRunning = 8,
    kIOPMPreventSystemSleep = 16,
    kIOPMDoze = 1024,
    kIOPMChildClamp = 128,
    kIOPMChildClamp2 = 512,
    kIOPMNotPowerManaged = 2048
};

enum {
    kIOPMMaxPerformance = 16384,
    kIOPMPassThrough = 256,
    kIOPMAuxPowerOn = 32,
    kIOPMNotAttainable = 1,
    kIOPMContextRetained = 8192,
    kIOPMConfigRetained = 4096,
    kIOPMStaticPowerValid = 2048,
    kIOPMSoftSleep = 1024,
    kIOPMCapabilitiesMask = kIOPMPowerOn | kIOPMDeviceUsable | kIOPMMaxPerformance | kIOPMContextRetained | kIOPMConfigRetained | kIOPMSleepCapability | kIOPMRestartCapability
};

enum {
    IOPMNotAttainable = kIOPMNotAttainable,
    IOPMPowerOn = kIOPMPowerOn,
    IOPMClockNormal = kIOPMClockNormal,
    IOPMClockRunning = kIOPMClockRunning,
    IOPMAuxPowerOn = kIOPMAuxPowerOn,
    IOPMDeviceUsable = kIOPMDeviceUsable,
    IOPMMaxPerformance = kIOPMMaxPerformance,
    IOPMContextRetained = kIOPMContextRetained,
    IOPMConfigRetained = kIOPMConfigRetained,
    IOPMNotPowerManaged = kIOPMNotPowerManaged,
    IOPMSoftSleep = kIOPMSoftSleep
};

enum {
    kIOPMNextHigherState = 1,
    kIOPMHighestState = 2,
    kIOPMNextLowerState = 3,
    kIOPMLowestState = 4
};

enum {
    IOPMNextHigherState = kIOPMNextHigherState,
    IOPMHighestState = kIOPMHighestState,
    IOPMNextLowerState = kIOPMNextLowerState,
    IOPMLowestState = kIOPMLowestState
};

enum {
    kIOPMBroadcastAggressiveness = 1,
    kIOPMUnidleDevice
};

enum {
    kIOPMUnknown = 65535
};

#define kAppleClamshellStateKey "AppleClamshellState"
#define kAppleClamshellCausesSleepKey "AppleClamshellCausesSleep"
#define kIOPMSleepWakeUUIDKey "SleepWakeUUID"
#define kIOPMBootSessionUUIDKey "BootSessionUUID"
#define kIOPMDeepSleepEnabledKey "Standby Enabled"
#define kIOPMDeepSleepDelayKey "Standby Delay"
#define kIOPMDeepSleepDelayHighKey "High Standby Delay"
#define kIOPMStandbyBatteryThresholdKey "Standby Battery Threshold"
#define kIOPMDestroyFVKeyOnStandbyKey "DestroyFVKeyOnStandby"
#define kIOPMResetPowerStateOnWakeKey "IOPMResetPowerStateOnWake"

enum {
    kIOPMDriverAssertionCPUBit = 1,
    kIOPMDriverAssertionPreventSystemIdleSleepBit = 2,
    kIOPMDriverAssertionUSBExternalDeviceBit = 4,
    kIOPMDriverAssertionBluetoothHIDDevicePairedBit = 8,
    kIOPMDriverAssertionExternalMediaMountedBit = 16,
    kIOPMDriverAssertionReservedBit5 = 32,
    kIOPMDriverAssertionPreventDisplaySleepBit = 64,
    kIOPMDriverAssertionReservedBit7 = 128,
    kIOPMDriverAssertionMagicPacketWakeEnabledBit = 256,
    kIOPMDriverAssertionNetworkKeepAliveActiveBit = 512,
    kIOPMDriverAssertionForceWakeupBit = 1024,
    kIOPMDriverAssertionForceFullWakeupBit = 2048
};

#define kIOPMAssertionsDriverKey "DriverPMAssertions"
#define kIOPMAssertionsDriverDetailedKey "DriverPMAssertionsDetailed"
#define kIOPMDriverAssertionIDKey "ID"
#define kIOPMDriverAssertionCreatedTimeKey "CreatedTime"
#define kIOPMDriverAssertionModifiedTimeKey "ModifiedTime"
#define kIOPMDriverAssertionOwnerStringKey "Owner"
#define kIOPMDriverAssertionOwnerServiceKey "ServicePtr"
#define kIOPMDriverAssertionRegistryEntryIDKey "RegistryEntryID"
#define kIOPMDriverAssertionLevelKey "Level"
#define kIOPMDriverAssertionAssertedKey "Assertions"

enum {
    kClamshellStateBit = (1 << 0),
    kClamshellSleepBit = (1 << 1)
};

enum {
    kInflowForciblyEnabledBit = (1 << 0)
};

enum {
    kIOPMSleepNow = (1 << 0),
    kIOPMAllowSleep = (1 << 1),
    kIOPMPreventSleep = (1 << 2),
    kIOPMPowerButton = (1 << 3),
    kIOPMClamshellClosed = (1 << 4),
    kIOPMPowerEmergency = (1 << 5),
    kIOPMDisableClamshell = (1 << 6),
    kIOPMEnableClamshell = (1 << 7),
    kIOPMProcessorSpeedChange = (1 << 8),
    kIOPMOverTemp = (1 << 9),
    kIOPMClamshellOpened = (1 << 10),
    kIOPMDWOverTemp = (1 << 11),
    kIOPMPowerButtonUp = (1 << 12),
    kIOPMProModeEngaged = (1 << 13),
    kIOPMProModeDisengaged = (1 << 14)
};

enum {
    kIOPMNoErr = 0,
    kIOPMAckImplied = 0,
    kIOPMWillAckLater = 1,
    kIOPMBadSpecification = 4,
    kIOPMNoSuchState = 5,
    kIOPMCannotRaisePower = 6,
    kIOPMParameterError = 7,
    kIOPMNotYetInitialized = 8,
    IOPMNoErr = kIOPMNoErr,
    IOPMAckImplied = kIOPMAckImplied,
    IOPMWillAckLater = kIOPMWillAckLater,
    IOPMBadSpecification = kIOPMBadSpecification,
    IOPMNoSuchState = kIOPMNoSuchState,
    IOPMCannotRaisePower = kIOPMCannotRaisePower,
    IOPMParameterError = kIOPMParameterError,
    IOPMNotYetInitialized = kIOPMNotYetInitialized
};

#define kIOPMPSExternalConnectedKey "ExternalConnected"
#define kIOPMPSExternalChargeCapableKey "ExternalChargeCapable"
#define kIOPMPSBatteryInstalledKey "BatteryInstalled"
#define kIOPMPSIsChargingKey "IsCharging"
#define kIOPMFullyChargedKey "FullyCharged"
#define kIOPMPSAtWarnLevelKey "AtWarnLevel"
#define kIOPMPSAtCriticalLevelKey "AtCriticalLevel"
#define kIOPMPSCurrentCapacityKey "CurrentCapacity"
#define kIOPMPSMaxCapacityKey "MaxCapacity"
#define kIOPMPSDesignCapacityKey "DesignCapacity"
#define kIOPMPSTimeRemainingKey "TimeRemaining"
#define kIOPMPSAmperageKey "Amperage"
#define kIOPMPSVoltageKey "Voltage"
#define kIOPMPSCycleCountKey "CycleCount"
#define kIOPMPSMaxErrKey "MaxErr"
#define kIOPMPSAdapterInfoKey "AdapterInfo"
#define kIOPMPSLocationKey "Location"
#define kIOPMPSErrorConditionKey "ErrorCondition"
#define kIOPMPSManufacturerKey "Manufacturer"
#define kIOPMPSManufactureDateKey "ManufactureDate"
#define kIOPMPSModelKey "Model"
#define kIOPMPSSerialKey "Serial"
#define kIOPMDeviceNameKey "DeviceName"
#define kIOPMPSLegacyBatteryInfoKey "LegacyBatteryInfo"
#define kIOPMPSBatteryHealthKey "BatteryHealth"
#define kIOPMPSHealthConfidenceKey "HealthConfidence"
#define kIOPMPSCapacityEstimatedKey "CapacityEstimated"
#define kIOPMPSBatteryChargeStatusKey "ChargeStatus"
#define kIOPMPSBatteryTemperatureKey "Temperature"
#define kIOPMPSAdapterDetailsKey "AdapterDetails"
#define kIOPMPSChargerConfigurationKey "ChargerConfiguration"
#define kIOPMBatteryChargeStatusTooHot "HighTemperature"
#define kIOPMBatteryChargeStatusTooCold "LowTemperature"
#define kIOPMBatteryChargeStatusTooHotOrCold "HighOrLowTemperature"
#define kIOPMBatteryChargeStatusGradient "BatteryTemperatureGradient"

enum {
    kIOPMPSLocationLeft = 1001,
    kIOPMPSLocationRight = 1002
};

enum {
    kIOPMUndefinedValue = 0,
    kIOPMPoorValue = 1,
    kIOPMFairValue = 2,
    kIOPMGoodValue = 3
};

#define kIOPMPSAdapterDetailsIDKey "AdapterID"
#define kIOPMPSAdapterDetailsWattsKey "Watts"
#define kIOPMPSAdapterDetailsRevisionKey "AdapterRevision"
#define kIOPMPSAdapterDetailsSerialNumberKey "SerialNumber"
#define kIOPMPSAdapterDetailsFamilyKey "FamilyCode"
#define kIOPMPSAdapterDetailsAmperageKey "Current"
#define kIOPMPSAdapterDetailsDescriptionKey "Description"
#define kIOPMPSAdapterDetailsPMUConfigurationKey "PMUConfiguration"
#define kIOPMPSAdapterDetailsVoltage "AdapterVoltage"
#define kIOPMPSAdapterDetailsSourceIDKey "Source"
#define kIOPMPSAdapterDetailsErrorFlagsKey "ErrorFlags"
#define kIOPMPSAdapterDetailsSharedSourceKey "SharedSource"
#define kIOPMPSAdapterDetailsCloakedKey "CloakedSource"

enum {
    kIOPSFamilyCodeDisconnected = 0,
    kIOPSFamilyCodeUnsupported = (((int)((((unsigned int)(56)) & 63) << 26)) | (((0) & 4095) << 14) | 711),
    kIOPSFamilyCodeFirewire = (((int)((((unsigned int)(56)) & 63) << 26)) | (((2) & 4095) << 14) | 0),
    kIOPSFamilyCodeUSBHost = (((int)((((unsigned int)(56)) & 63) << 26)) | (((1) & 4095) << 14) | 0),
    kIOPSFamilyCodeUSBHostSuspended = (((int)((((unsigned int)(56)) & 63) << 26)) | (((1) & 4095) << 14) | 1),
    kIOPSFamilyCodeUSBDevice = (((int)((((unsigned int)(56)) & 63) << 26)) | (((1) & 4095) << 14) | 2),
    kIOPSFamilyCodeUSBAdapter = (((int)((((unsigned int)(56)) & 63) << 26)) | (((1) & 4095) << 14) | 3),
    kIOPSFamilyCodeUSBChargingPortDedicated = (((int)((((unsigned int)(56)) & 63) << 26)) | (((1) & 4095) << 14) | 4),
    kIOPSFamilyCodeUSBChargingPortDownstream = (((int)((((unsigned int)(56)) & 63) << 26)) | (((1) & 4095) << 14) | 5),
    kIOPSFamilyCodeUSBChargingPort = (((int)((((unsigned int)(56)) & 63) << 26)) | (((1) & 4095) << 14) | 6),
    kIOPSFamilyCodeUSBUnknown = (((int)((((unsigned int)(56)) & 63) << 26)) | (((1) & 4095) << 14) | 7),
    kIOPSFamilyCodeUSBCBrick = (((int)((((unsigned int)(56)) & 63) << 26)) | (((1) & 4095) << 14) | 8),
    kIOPSFamilyCodeUSBCTypeC = (((int)((((unsigned int)(56)) & 63) << 26)) | (((1) & 4095) << 14) | 9),
    kIOPSFamilyCodeUSBCPD = (((int)((((unsigned int)(56)) & 63) << 26)) | (((1) & 4095) << 14) | 10),
    kIOPSFamilyCodeAC = (((int)((((unsigned int)(56)) & 63) << 26)) | (((9) & 4095) << 14) | 0),
    kIOPSFamilyCodeExternal = (((int)((((unsigned int)(56)) & 63) << 26)) | (((9) & 4095) << 14) | 1),
    kIOPSFamilyCodeExternal2 = (((int)((((unsigned int)(56)) & 63) << 26)) | (((9) & 4095) << 14) | 2),
    kIOPSFamilyCodeExternal3 = (((int)((((unsigned int)(56)) & 63) << 26)) | (((9) & 4095) << 14) | 3),
    kIOPSFamilyCodeExternal4 = (((int)((((unsigned int)(56)) & 63) << 26)) | (((9) & 4095) << 14) | 4),
    kIOPSFamilyCodeExternal5 = (((int)((((unsigned int)(56)) & 63) << 26)) | (((9) & 4095) << 14) | 5),
    kIOPSFamilyCodeExternal6 = (((int)((((unsigned int)(56)) & 63) << 26)) | (((9) & 4095) << 14) | 6),
    kIOPSFamilyCodeExternal7 = (((int)((((unsigned int)(56)) & 63) << 26)) | (((9) & 4095) << 14) | 7),
    kIOPSFamilyCodeExternal8 = (((int)((((unsigned int)(56)) & 63) << 26)) | (((9) & 4095) << 14) | 8),
    kIOPSFamilyCodeUnsupportedRegion = (((int)((((unsigned int)(56)) & 63) << 26)) | (((9) & 4095) << 14) | 9)
};

enum {
    kIOPSAdapterErrorFlagNoErrors = 0,
    kIOPSAdapterErrorFlagInsufficientAvailablePower = (1 << 1),
    kIOPSAdapterErrorFlagForeignObjectDetected = (1 << 2),
    kIOPSAdapterErrorFlagDeviceNeedsToBeRepositioned = (1 << 3)
};

#define kIOPMPSInvalidWakeSecondsKey "BatteryInvalidWakeSeconds"
#define kIOPMPSPostChargeWaitSecondsKey "PostChargeWaitSeconds"
#define kIOPMPSPostDishargeWaitSecondsKey "PostDischargeWaitSeconds"
#define kIOPMGraphicsPowerLimitsKey "Graphics_Power_Limits"
#define kIOPMGraphicsPowerLimitPerformanceKey "Graphics_Power_Performance"
#define kIOPMCPUPowerLimitsKey "CPU_Power_Limits"
#define kIOPMCPUPowerLimitProcessorSpeedKey "CPU_Speed_Limit"
#define kIOPMCPUPowerLimitProcessorCountKey "CPU_Available_CPUs"
#define kIOPMCPUPowerLimitSchedulerTimeKey "CPU_Scheduler_Limit"
#define kIOPMThermalLevelWarningKey "Thermal_Level_Warning"

enum {
    kIOPMThermalLevelNormal = 0,
    kIOPMThermalLevelDanger = 5,
    kIOPMThermalLevelCritical = 10,
    kIOPMThermalLevelWarning = 100,
    kIOPMThermalLevelTrap = 110,
    kIOPMThermalLevelUnknown = 255
};

#define kIOPMThermalWarningLevelNormal kIOPMThermalLevelNormal
#define kIOPMThermalWarningLevelDanger kIOPMThermalLevelWarning
#define kIOPMThermalWarningLevelCrisis kIOPMThermalLevelCritical
#define kIOPMSettingWakeOnRingKey "Wake On Modem Ring"
#define kIOPMSettingRestartOnPowerLossKey "Automatic Restart On Power Loss"
#define kIOPMSettingRestartOnPowerConnectKey "Automatic Restart On Power Connect"
#define kIOPMSettingWakeOnACChangeKey "Wake On AC Change"
#define kIOPMSettingSleepOnPowerButtonKey "Sleep On Power Button"
#define kIOPMSettingWakeOnClamshellKey "Wake On Clamshell Open"
#define kIOPMSettingReduceBrightnessKey "ReduceBrightness"
#define kIOPMSettingDisplaySleepUsesDimKey "Display Sleep Uses Dim"
#define kIOPMSettingTimeZoneOffsetKey "TimeZoneOffsetSeconds"
#define kIOPMSettingMobileMotionModuleKey "MobileMotionModule"
#define kIOPMSettingGraphicsSwitchKey "GPUSwitch"
#define kIOPMSettingProModeControl "ProModeControl"
#define kIOPMSettingProModeDefer "ProModeDefer"
#define kIOPMSettingAutoWakeSecondsKey "wake"
#define kIOPMSettingAutoWakeCalendarKey "WakeByCalendarDate"
#define kIOPMSettingAutoPowerSecondsKey "poweron"
#define kIOPMSettingAutoPowerCalendarKey "PowerByCalendarDate"
#define kIOPMSettingDebugWakeRelativeKey "WakeRelativeToSleep"
#define kIOPMSettingDebugPowerRelativeKey "PowerRelativeToShutdown"
#define kIOPMSettingMaintenanceWakeCalendarKey "MaintenanceWakeCalendarDate"

struct IOPMCalendarStruct {
    UInt32 year;
    UInt8 month;
    UInt8 day;
    UInt8 hour;
    UInt8 minute;
    UInt8 second;
    UInt8 selector;
};
typedef struct IOPMCalendarStruct IOPMCalendarStruct;

enum {
    kPMGeneralAggressiveness = 0,
    kPMMinutesToDim,
    kPMMinutesToSpinDown,
    kPMMinutesToSleep,
    kPMEthernetWakeOnLANSettings,
    kPMSetProcessorSpeed,
    kPMPowerSource,
    kPMMotionSensor,
    kPMLastAggressivenessType
};

#define kMaxType (kPMLastAggressivenessType-1)

enum {
    kIOPMInternalPower = 1,
    kIOPMExternalPower
};

#define kIOREMSleepEnabledKey "REMSleepEnabled"
#define kIOBatteryInfoKey "IOBatteryInfo"
#define kIOBatteryCurrentChargeKey "Current"
#define kIOBatteryCapacityKey "Capacity"
#define kIOBatteryFlagsKey "Flags"
#define kIOBatteryVoltageKey "Voltage"
#define kIOBatteryAmperageKey "Amperage"
#define kIOBatteryCycleCountKey "Cycle Count"

enum {
    kIOBatteryInstalled = (1 << 2),
    kIOBatteryCharge = (1 << 1),
    kIOBatteryChargerConnect = (1 << 0)
};

#define IOPM_POWER_SOURCE_REV 2

enum {
    kIOPMACInstalled = kIOBatteryChargerConnect,
    kIOPMBatteryCharging = kIOBatteryCharge,
    kIOPMBatteryInstalled = kIOBatteryInstalled,
    kIOPMUPSInstalled = (1 << 3),
    kIOPMBatteryAtWarn = (1 << 4),
    kIOPMBatteryDepleted = (1 << 5),
    kIOPMACnoChargeCapability = (1 << 6),
    kIOPMRawLowBattery = (1 << 7),
    kIOPMForceLowSpeed = (1 << 8),
    kIOPMClosedClamshell = (1 << 9),
    kIOPMClamshellStateOnWake = (1 << 10)
};

struct IOPowerStateChangeNotification {
    void *powerRef;
    unsigned long returnValue;
    unsigned long stateNumber;
    IOPMPowerFlags stateFlags;
};
typedef struct IOPowerStateChangeNotification IOPowerStateChangeNotification;
typedef IOPowerStateChangeNotification sleepWakeNote;

struct IOPMSystemCapabilityChangeParameters {
    uint32_t notifyRef;
    uint32_t maxWaitForReply;
    uint32_t changeFlags;
    uint32_t __reserved1;
    uint32_t fromCapabilities;
    uint32_t toCapabilities;
    uint32_t __reserved2[4];
};

enum {
    kIOPMSystemCapabilityWillChange = 1,
    kIOPMSystemCapabilityDidChange = 2
};

enum {
    kIOPMSystemCapabilityCPU = 1,
    kIOPMSystemCapabilityGraphics = 2,
    kIOPMSystemCapabilityAudio = 4,
    kIOPMSystemCapabilityNetwork = 8,
    kIOPMSystemCapabilityAOT = 16
};

#ifdef __cplusplus
}
#endif
