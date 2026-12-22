#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <stdint.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kSenseDefaultSize = 18
};

struct SCSI_Sense_Data {
    UInt8 VALID_RESPONSE_CODE;
    UInt8 SEGMENT_NUMBER;
    UInt8 SENSE_KEY;
    UInt8 INFORMATION_1;
    UInt8 INFORMATION_2;
    UInt8 INFORMATION_3;
    UInt8 INFORMATION_4;
    UInt8 ADDITIONAL_SENSE_LENGTH;
    UInt8 COMMAND_SPECIFIC_INFORMATION_1;
    UInt8 COMMAND_SPECIFIC_INFORMATION_2;
    UInt8 COMMAND_SPECIFIC_INFORMATION_3;
    UInt8 COMMAND_SPECIFIC_INFORMATION_4;
    UInt8 ADDITIONAL_SENSE_CODE;
    UInt8 ADDITIONAL_SENSE_CODE_QUALIFIER;
    UInt8 FIELD_REPLACEABLE_UNIT_CODE;
    UInt8 SKSV_SENSE_KEY_SPECIFIC_MSB;
    UInt8 SENSE_KEY_SPECIFIC_MID;
    UInt8 SENSE_KEY_SPECIFIC_LSB;
};
typedef struct SCSI_Sense_Data SCSI_Sense_Data;

enum {
    kSENSE_DATA_VALID = 128,
    kSENSE_NOT_DATA_VALID = 0,
    kSENSE_DATA_VALID_Mask = 128
};

enum {
    kSENSE_RESPONSE_CODE_Current_Errors = 112,
    kSENSE_RESPONSE_CODE_Deferred_Errors = 113,
    kSENSE_RESPONSE_CODE_Mask = 127
};

enum {
    kSENSE_FILEMARK_Set = 128,
    kSENSE_FILEMARK_Not_Set = 0,
    kSENSE_FILEMARK_Mask = 128
};

enum {
    kSENSE_EOM_Set = 64,
    kSENSE_EOM_Not_Set = 0,
    kSENSE_EOM_Mask = 64
};

enum {
    kSENSE_ILI_Set = 32,
    kSENSE_ILI_Not_Set = 0,
    kSENSE_ILI_Mask = 32
};

enum {
    kSENSE_KEY_NO_SENSE = 0,
    kSENSE_KEY_RECOVERED_ERROR = 1,
    kSENSE_KEY_NOT_READY = 2,
    kSENSE_KEY_MEDIUM_ERROR = 3,
    kSENSE_KEY_HARDWARE_ERROR = 4,
    kSENSE_KEY_ILLEGAL_REQUEST = 5,
    kSENSE_KEY_UNIT_ATTENTION = 6,
    kSENSE_KEY_DATA_PROTECT = 7,
    kSENSE_KEY_BLANK_CHECK = 8,
    kSENSE_KEY_VENDOR_SPECIFIC = 9,
    kSENSE_KEY_COPY_ABORTED = 10,
    kSENSE_KEY_ABORTED_COMMAND = 11,
    kSENSE_KEY_VOLUME_OVERFLOW = 13,
    kSENSE_KEY_MISCOMPARE = 14,
    kSENSE_KEY_Mask = 15
};

#ifdef __cplusplus
}
#endif
