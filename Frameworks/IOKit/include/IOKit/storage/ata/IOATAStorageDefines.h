#pragma once
#include <os/availability.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kATAIdentifyConfiguration = 0,
    kATAIdentifyLogicalCylinderCount = 1,
    kATAIdentifyLogicalHeadCount = 3,
    kATAIdentifySectorsPerTrack = 6,
    kATAIdentifySerialNumber = 10,
    kATAIdentifyFirmwareRevision = 23,
    kATAIdentifyModelNumber = 27,
    kATAIdentifyMultipleSectorCount = 47,
    kATAIdentifyDriveCapabilities = 49,
    kATAIdentifyDriveCapabilitiesExtended = 50,
    kATAIdentifyPIOTiming = 51,
    kATAIdentifyExtendedInfoSupport = 53,
    kATAIdentifyCurrentCylinders = 54,
    kATAIdentifyCurrentHeads = 55,
    kATAIdentifyCurrentSectors = 56,
    kATAIdentifyCurrentCapacity = 57,
    kATAIdentifyCurrentMultipleSectors = 59,
    kATAIdentifyLBACapacity = 60,
    kATAIdentifySingleWordDMA = 62,
    kATAIdentifyMultiWordDMA = 63,
    kATAIdentifyAdvancedPIOModes = 64,
    kATAIdentifyMinMultiWordDMATime = 65,
    kATAIdentifyRecommendedMultiWordDMATime = 66,
    kATAIdentifyMinPIOTime = 67,
    kATAIdentifyMinPIOTimeWithIORDY = 68,
    kATAIdentifyQueueDepth = 75,
    kATAIdentifyMajorVersion = 80,
    kATAIdentifyMinorVersion = 81,
    kATAIdentifyCommandSetSupported = 82,
    kATAIdentifyCommandSetSupported2 = 83,
    kATAIdentifyCommandExtension1 = 84,
    kATAIdentifyCommandExtension2 = 85,
    kATAIdentifyCommandsEnabled = 86,
    kATAIdentifyCommandsDefault = 87,
    kATAIdentifyUltraDMASupported = 88,
    kATAIdentifyPhysicalLogicalSectorSize = 106,
    kATAIdentifyWordsPerLogicalSector1 = 117,
    kATAIdentifyWordsPerLogicalSector2 = 118,
    kATAIdentifyLogicalSectorAlignment = 209,
    kATAIdentifyIntegrity = 255
};

enum {
    kFixedDeviceBit = 6,
    kRemoveableMediaBit = 7,
    kNonMagneticDriveBit = 15,
    kFixedDeviceMask = (1 << kFixedDeviceBit),
    kRemoveableMediaMask = (1 << kRemoveableMediaBit),
    kNonMagneticDriveMask = (1 << kNonMagneticDriveBit),
    kDMABit = 8,
    kLBABit = 9,
    kIORDYDisableBit = 10,
    kIORDYBit = 11,
    kStandbyTimerBit = 13,
    kDMASupportedMask = (1 << kDMABit),
    kLBASupportedMask = (1 << kLBABit),
    kDMADisableMask = (1 << kIORDYDisableBit),
    kIORDYSupportedMask = (1 << kIORDYBit),
    kStandbySupportedMask = (1 << kStandbyTimerBit),
    kCurFieldsValidBit = 0,
    kExtFieldsValidBit = 1,
    kCurFieldsValidMask = (1 << kCurFieldsValidBit),
    kExtFieldsValidMask = (1 << kExtFieldsValidBit),
    kMode3Bit = 0,
    kMode3Mask = (1 << kMode3Bit),
    kChecksumValidCookie = 165
};

enum {
    kSizeOfATAModelString = 40,
    kSizeOfATARevisionString = 8
};

enum {
    kATATimeout10Seconds = 10000,
    kATATimeout30Seconds = 30000,
    kATATimeout45Seconds = 45000,
    kATATimeout1Minute = 60000,
    kATADefaultTimeout = kATATimeout30Seconds
};

enum {
    kATAZeroRetries = 0,
    kATADefaultRetries = 4
};

enum {
    kIOATASectorCount8Bit = 8,
    kIOATASectorCount16Bit = 16
};

enum {
    kIOATAMaximumBlockCount8Bit = (1 << kIOATASectorCount8Bit),
    kIOATAMaximumBlockCount16Bit = (1 << kIOATASectorCount16Bit),
    kIOATAMaxBlocksPerXfer = kIOATAMaximumBlockCount8Bit
};

enum {
    kSecondsInAMinute = 60,
    k5Minutes = 5 * kSecondsInAMinute
};

enum {
    kATASupportsSMARTBit = 0,
    kATASupportsPowerManagementBit = 3,
    kATASupportsWriteCacheBit = 5
};

enum {
    kATASupportsSMARTMask = (1 << kATASupportsSMARTBit),
    kATASupportsPowerManagementMask = (1 << kATASupportsPowerManagementBit),
    kATASupportsWriteCacheMask = (1 << kATASupportsWriteCacheBit)
};

enum {
    kATASupportsCompactFlashBit = 2,
    kATASupportsAdvancedPowerManagementBit = 3,
    kATASupports48BitAddressingBit = 10,
    kATASupportsFlushCacheBit = 12,
    kATASupportsFlushCacheExtendedBit = 13
};

enum {
    kATASupportsCompactFlashMask = (1 << kATASupportsCompactFlashBit),
    kATASupportsAdvancedPowerManagementMask = (1 << kATASupportsAdvancedPowerManagementBit),
    kATASupports48BitAddressingMask = (1 << kATASupports48BitAddressingBit),
    kATASupportsFlushCacheMask = (1 << kATASupportsFlushCacheBit),
    kATASupportsFlushCacheExtendedMask = (1 << kATASupportsFlushCacheExtendedBit),
    kIdentifyWordValidationMask = 49152,
    kIdentifyWordValid = 16384
};

enum {
    kATAForceUnitAccessFeatureBit = 6
};

enum {
    kATAForceUnitAccessFeatureMask = (1 << kATAForceUnitAccessFeatureBit)
};

enum {
    kATAWriteCacheEnabledBit = 5
};

enum {
    kATAWriteCacheEnabledMask = (1 << kATAWriteCacheEnabledBit)
};

enum {
    kATAPhysicalLogicalEnabledBit0 = 15,
    kATAPhysicalLogicalEnabledBit1 = 14,
    kATAMultipleLogicalSectorsBit = 13,
    kATAValidLogicalSectorSizeBit = 12
};

enum {
    kATAPhysicalLogicalEnabledMask = (1 << kATAPhysicalLogicalEnabledBit0) | (1 << kATAPhysicalLogicalEnabledBit1),
    kATAPhysicalLogicalEnabledValue = (0 << kATAPhysicalLogicalEnabledBit0) | (1 << kATAPhysicalLogicalEnabledBit1),
    kATAMultipleLogicalSectorsMask = (1 << kATAMultipleLogicalSectorsBit),
    kATAValidLogicalSectorSizeMask = (1 << kATAValidLogicalSectorSizeBit),
    kATAPhysicalSectorSizeMask = 15,
    kATALogicalSectorAlignmentMask = 16383
};

#define kIOATASupportedFeaturesKey "ATA Features"

enum {
    kIOATAFeaturePowerManagement = 1,
    kIOATAFeatureWriteCache = 2,
    kIOATAFeatureAdvancedPowerManagement = 4,
    kIOATAFeatureCompactFlash = 8,
    kIOATAFeature48BitLBA = 16,
    kIOATAFeatureSMART = 32
};

enum {
    kIOATAMaxPerformance = 254,
    kIOATADefaultPerformance = 128,
    kIOATAMaxPowerSavings = 1
};

enum {
    kATAEnableUltraDMAModeMask = 64,
    kATAEnableMultiWordDMAModeMask = 32,
    kATAEnablePIOModeMask = 8
};
typedef uint32_t ATAOperationType;

enum {
    kATAOperationTypeRead = 0,
    kATAOperationTypeWrite = 1,
    kATAOperationTypeFlushCache = 2,
    kATAOperationTypeSMART = 3,
    kATAOperationTypeConfiguration = 4,
    kATAOperationTypePowerManagement = 5,
    kATAOperationTypeSMS = 6
};

#ifdef __cplusplus
}
#endif
