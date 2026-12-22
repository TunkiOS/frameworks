#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

struct SPCModeParameterHeader6 {
    UInt8 MODE_DATA_LENGTH;
    UInt8 MEDIUM_TYPE;
    UInt8 DEVICE_SPECIFIC_PARAMETER;
    UInt8 BLOCK_DESCRIPTOR_LENGTH;
};
typedef struct SPCModeParameterHeader6 SPCModeParameterHeader6;

#pragma pack(push, 1)
struct SPCModeParameterHeader10 {
    UInt16 MODE_DATA_LENGTH;
    UInt8 MEDIUM_TYPE;
    UInt8 DEVICE_SPECIFIC_PARAMETER;
    UInt8 LONGLBA;
    UInt8 RESERVED;
    UInt16 BLOCK_DESCRIPTOR_LENGTH;
};
#pragma pack(pop)
typedef struct SPCModeParameterHeader10 SPCModeParameterHeader10;

enum {
    kModeSenseParameterHeader10_LongLBABit = 0,
    kModeSenseParameterHeader10_LongLBAMask = (1 << kModeSenseParameterHeader10_LongLBABit)
};

enum {
    kModeSenseSBCDeviceSpecific_DPOFUABit = 4,
    kModeSenseSBCDeviceSpecific_WriteProtectBit = 7,
    kModeSenseSBCDeviceSpecific_DPOFUAMask = (1 << kModeSenseSBCDeviceSpecific_DPOFUABit),
    kModeSenseSBCDeviceSpecific_WriteProtectMask = (1 << kModeSenseSBCDeviceSpecific_WriteProtectBit)
};

struct ModeParameterBlockDescriptor {
    UInt8 DENSITY_CODE;
    UInt8 NUMBER_OF_BLOCKS[3];
    UInt8 RESERVED;
    UInt8 BLOCK_LENGTH[3];
};
typedef struct ModeParameterBlockDescriptor ModeParameterBlockDescriptor;

#pragma pack(push, 1)
struct DASDModeParameterBlockDescriptor {
    UInt32 NUMBER_OF_BLOCKS;
    UInt8 DENSITY_CODE;
    UInt8 BLOCK_LENGTH[3];
};
#pragma pack(pop)
typedef struct DASDModeParameterBlockDescriptor DASDModeParameterBlockDescriptor;

#pragma pack(push, 1)
struct LongLBAModeParameterBlockDescriptor {
    UInt64 NUMBER_OF_BLOCKS;
    UInt8 DENSITY_CODE;
    UInt8 RESERVED[3];
    UInt32 BLOCK_LENGTH;
};
#pragma pack(pop)
typedef struct LongLBAModeParameterBlockDescriptor LongLBAModeParameterBlockDescriptor;

struct ModePageFormatHeader {
    UInt8 PS_PAGE_CODE;
    UInt8 PAGE_LENGTH;
};
typedef struct ModePageFormatHeader ModePageFormatHeader;

enum {
    kModePageFormat_PS_Bit = 7,
    kModePageFormat_PAGE_CODE_Mask = 63,
    kModePageFormat_PS_Mask = (1 << kModePageFormat_PS_Bit)
};

enum {
    kSPCModePagePowerConditionCode = 26,
    kSPCModePageAllPagesCode = 63
};

#pragma pack(push, 1)
struct SPCModePagePowerCondition {
    ModePageFormatHeader header;
    UInt8 RESERVED;
    UInt8 IDLE_STANDBY;
    UInt32 IDLE_CONDITION_TIMER;
    UInt32 STANDBY_CONDITION_TIMER;
};
#pragma pack(pop)
typedef struct SPCModePagePowerCondition SPCModePagePowerCondition;

enum {
    kSBCModePageFormatDeviceCode = 3,
    kSBCModePageRigidDiskGeometryCode = 4,
    kSBCModePageFlexibleDiskCode = 5,
    kSBCModePageCachingCode = 8
};

#pragma pack(push, 1)
struct SBCModePageFormatDevice {
    ModePageFormatHeader header;
    UInt16 TRACKS_PER_ZONE;
    UInt16 ALTERNATE_SECTORS_PER_ZONE;
    UInt16 ALTERNATE_TRACKS_PER_ZONE;
    UInt16 ALTERNATE_TRACKS_PER_LOGICAL_UNIT;
    UInt16 SECTORS_PER_TRACK;
    UInt16 DATA_BYTES_PER_PHYSICAL_SECTOR;
    UInt16 INTERLEAVE;
    UInt16 TRACK_SKEW_FACTOR;
    UInt16 CYLINDER_SKEW_FACTOR;
    UInt8 SSEC_HSEC_RMB_SURF;
    UInt8 RESERVED[3];
};
#pragma pack(pop)
typedef struct SBCModePageFormatDevice SBCModePageFormatDevice;

#pragma pack(push, 1)
struct SBCModePageRigidDiskGeometry {
    ModePageFormatHeader header;
    UInt8 NUMBER_OF_CYLINDERS[3];
    UInt8 NUMBER_OF_HEADS;
    UInt8 STARTING_CYLINDER_WRITE_PRECOMPENSATION[3];
    UInt8 STARTING_CYLINDER_REDUCED_WRITE_CURRENT[3];
    UInt16 DEVICE_STEP_RATE;
    UInt8 LANDING_ZONE_CYLINDER[3];
    UInt8 RPL;
    UInt8 ROTATIONAL_OFFSET;
    UInt8 RESERVED;
    UInt16 MEDIUM_ROTATION_RATE;
    UInt8 RESERVED1[2];
};
#pragma pack(pop)
typedef struct SBCModePageRigidDiskGeometry SBCModePageRigidDiskGeometry;

enum {
    kSBCModePageRigidDiskGeometry_RPL_Mask = 3
};

#pragma pack(push, 1)
struct SBCModePageFlexibleDisk {
    ModePageFormatHeader header;
    UInt16 TRANSFER_RATE;
    UInt8 NUMBER_OF_HEADS;
    UInt8 SECTORS_PER_TRACK;
    UInt16 DATA_BYTES_PER_SECTOR;
    UInt16 NUMBER_OF_CYLINDERS;
    UInt16 STARTING_CYLINDER_WRITE_PRECOMPENSATION;
    UInt16 STARTING_CYLINDER_REDUCED_WRITE_CURRENT;
    UInt16 DEVICE_STEP_RATE;
    UInt8 DEVICE_STEP_PULSE_WIDTH;
    UInt16 HEAD_SETTLE_DELAY;
    UInt8 MOTOR_ON_DELAY;
    UInt8 MOTOR_OFF_DELAY;
    UInt8 TRDY_SSN_MO;
    UInt8 SPC;
    UInt8 WRITE_COMPENSATION;
    UInt8 HEAD_LOAD_DELAY;
    UInt8 HEAD_UNLOAD_DELAY;
    UInt8 PIN_34_PIN_2;
    UInt8 PIN_4_PIN_1;
    UInt16 MEDIUM_ROTATION_RATE;
    UInt8 RESERVED[2];
};
#pragma pack(pop)
typedef struct SBCModePageFlexibleDisk SBCModePageFlexibleDisk;

enum {
    kSBCModePageFlexibleDisk_MO_Bit = 5,
    kSBCModePageFlexibleDisk_SSN_Bit = 6,
    kSBCModePageFlexibleDisk_TRDY_Bit = 7,
    kSBCModePageFlexibleDisk_MO_Mask = (1 << kSBCModePageFlexibleDisk_MO_Bit),
    kSBCModePageFlexibleDisk_SSN_Mask = (1 << kSBCModePageFlexibleDisk_SSN_Bit),
    kSBCModePageFlexibleDisk_TRDY_Mask = (1 << kSBCModePageFlexibleDisk_TRDY_Bit)
};

enum {
    kSBCModePageFlexibleDisk_SPC_Mask = 15
};

enum {
    kSBCModePageFlexibleDisk_PIN_2_Mask = 15,
    kSBCModePageFlexibleDisk_PIN_34_Mask = 240
};

enum {
    kSBCModePageFlexibleDisk_PIN_1_Mask = 15,
    kSBCModePageFlexibleDisk_PIN_4_Mask = 240
};

#pragma pack(push, 1)
struct SBCModePageCaching {
    ModePageFormatHeader header;
    UInt8 flags;
    UInt8 DEMAND_READ_WRITE_RETENTION_PRIORITY;
    UInt16 DISABLE_PREFETCH_TRANSFER_LENGTH;
    UInt16 MINIMUM_PREFETCH;
    UInt16 MAXIMUM_PREFETCH;
    UInt16 MAXIMUM_PREFETCH_CEILING;
    UInt8 flags2;
    UInt8 NUMBER_OF_CACHE_SEGMENTS;
    UInt16 CACHE_SEGMENT_SIZE;
    UInt8 RESERVED;
    UInt8 NON_CACHE_SEGMENT_SIZE[3];
};
#pragma pack(pop)
typedef struct SBCModePageCaching SBCModePageCaching;

enum {
    kSBCModePageCaching_RCD_Bit = 0,
    kSBCModePageCaching_MF_Bit = 1,
    kSBCModePageCaching_WCE_Bit = 2,
    kSBCModePageCaching_SIZE_Bit = 3,
    kSBCModePageCaching_DISC_Bit = 4,
    kSBCModePageCaching_CAP_Bit = 5,
    kSBCModePageCaching_ABPF_Bit = 6,
    kSBCModePageCaching_IC_Bit = 7,
    kSBCModePageCaching_RCD_Mask = (1 << kSBCModePageCaching_RCD_Bit),
    kSBCModePageCaching_MF_Mask = (1 << kSBCModePageCaching_MF_Bit),
    kSBCModePageCaching_WCE_Mask = (1 << kSBCModePageCaching_WCE_Bit),
    kSBCModePageCaching_SIZE_Mask = (1 << kSBCModePageCaching_SIZE_Bit),
    kSBCModePageCaching_DISC_Mask = (1 << kSBCModePageCaching_DISC_Bit),
    kSBCModePageCaching_CAP_Mask = (1 << kSBCModePageCaching_CAP_Bit),
    kSBCModePageCaching_ABPF_Mask = (1 << kSBCModePageCaching_ABPF_Bit),
    kSBCModePageCaching_IC_Mask = (1 << kSBCModePageCaching_IC_Bit)
};

enum {
    kSBCModePageCaching_DEMAND_WRITE_Mask = 255,
    kSBCModePageCaching_DEMAND_READ_Mask = 65280
};

enum {
    kSBCModePageCaching_VS1_Bit = 3,
    kSBCModePageCaching_VS2_Bit = 4,
    kSBCModePageCaching_DRA_Bit = 5,
    kSBCModePageCaching_LBCSS_Bit = 6,
    kSBCModePageCaching_FSW_Bit = 7,
    kSBCModePageCaching_VS1_Mask = (1 << kSBCModePageCaching_VS1_Bit),
    kSBCModePageCaching_VS2_Mask = (1 << kSBCModePageCaching_VS2_Bit),
    kSBCModePageCaching_DRA_Mask = (1 << kSBCModePageCaching_DRA_Bit),
    kSBCModePageCaching_LBCSS_Mask = (1 << kSBCModePageCaching_LBCSS_Bit),
    kSBCModePageCaching_FSW_Mask = (1 << kSBCModePageCaching_FSW_Bit)
};

#ifdef __cplusplus
}
#endif
