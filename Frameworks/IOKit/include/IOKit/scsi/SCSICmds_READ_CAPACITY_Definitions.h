#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <stdint.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kREPORT_CAPACITY_DataSize = 8,
    kREPORT_CAPACITY_16_DataSize = 32
};

#define kREPORT_CAPACITY_MaximumLBA 0xFFFFFFFFUL
#define kREPORT_CAPACITY_16_MaximumLBA 0xFFFFFFFFFFFFFFFFULL

struct SCSI_Capacity_Data {
    UInt32 RETURNED_LOGICAL_BLOCK_ADDRESS;
    UInt32 BLOCK_LENGTH_IN_BYTES;
};
typedef struct SCSI_Capacity_Data SCSI_Capacity_Data;

struct SCSI_Capacity_Data_Long {
    UInt64 RETURNED_LOGICAL_BLOCK_ADDRESS;
    UInt32 BLOCK_LENGTH_IN_BYTES;
    UInt8 RTO_EN_PROT_EN;
    UInt8 Reserved[19];
};
typedef struct SCSI_Capacity_Data_Long SCSI_Capacity_Data_Long;

enum {
    kREAD_CAPACITY_RTO_Enabled = 2,
    kREAD_CAPACITY_RTO_Disabled = 0,
    kREAD_CAPACITY_RTO_Mask = 2
};

enum {
    kREAD_CAPACITY_PROT_Enabled = 1,
    kREAD_CAPACITY_PROT_Disabled = 0,
    kREAD_CAPACITY_PROT_Mask = 1
};

#ifdef __cplusplus
}
#endif
