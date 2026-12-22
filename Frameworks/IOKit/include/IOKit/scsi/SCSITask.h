#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <stdint.h>
#include <CoreFoundation/CoreFoundation.h>

typedef UInt64 SCSIDeviceIdentifier;
typedef SCSIDeviceIdentifier SCSITargetIdentifier;
typedef SCSIDeviceIdentifier SCSIInitiatorIdentifier;
typedef UInt8 SCSILogicalUnitBytes[8];
typedef UInt64 SCSILogicalUnitNumber;
typedef UInt64 SCSITaggedTaskIdentifier;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kSCSIUntaggedTaskIdentifier = 0
};

enum SCSITaskAttribute {
    kSCSITask_SIMPLE = 0,
    kSCSITask_ORDERED = 1,
    kSCSITask_HEAD_OF_QUEUE = 2,
    kSCSITask_ACA = 3
};
typedef enum SCSITaskAttribute SCSITaskAttribute;

enum SCSITaskState {
    kSCSITaskState_NEW_TASK = 0,
    kSCSITaskState_ENABLED = 1,
    kSCSITaskState_BLOCKED = 2,
    kSCSITaskState_DORMANT = 3,
    kSCSITaskState_ENDED = 4
};
typedef enum SCSITaskState SCSITaskState;

enum SCSIServiceResponse {
    kSCSIServiceResponse_Request_In_Process = 0,
    kSCSIServiceResponse_SERVICE_DELIVERY_OR_TARGET_FAILURE = 1,
    kSCSIServiceResponse_TASK_COMPLETE = 2,
    kSCSIServiceResponse_LINK_COMMAND_COMPLETE = 3,
    kSCSIServiceResponse_FUNCTION_COMPLETE = 4,
    kSCSIServiceResponse_FUNCTION_REJECTED = 5
};
typedef enum SCSIServiceResponse SCSIServiceResponse;

enum SCSITaskStatus {
    kSCSITaskStatus_GOOD = 0,
    kSCSITaskStatus_CHECK_CONDITION = 2,
    kSCSITaskStatus_CONDITION_MET = 4,
    kSCSITaskStatus_BUSY = 8,
    kSCSITaskStatus_INTERMEDIATE = 16,
    kSCSITaskStatus_INTERMEDIATE_CONDITION_MET = 20,
    kSCSITaskStatus_RESERVATION_CONFLICT = 24,
    kSCSITaskStatus_TASK_SET_FULL = 40,
    kSCSITaskStatus_ACA_ACTIVE = 48,
    kSCSITaskStatus_TaskTimeoutOccurred = 1,
    kSCSITaskStatus_ProtocolTimeoutOccurred = 2,
    kSCSITaskStatus_DeviceNotResponding = 3,
    kSCSITaskStatus_DeviceNotPresent = 4,
    kSCSITaskStatus_DeliveryFailure = 5,
    kSCSITaskStatus_No_Status = 255
};
typedef enum SCSITaskStatus SCSITaskStatus;

enum {
    kSCSICDBSize_Maximum = 16,
    kSCSICDBSize_6Byte = 6,
    kSCSICDBSize_10Byte = 10,
    kSCSICDBSize_12Byte = 12,
    kSCSICDBSize_16Byte = 16
};
typedef UInt8 SCSICommandDescriptorBlock[16];

enum {
    kSCSIDataTransfer_NoDataTransfer = 0,
    kSCSIDataTransfer_FromInitiatorToTarget = 1,
    kSCSIDataTransfer_FromTargetToInitiator = 2
};

#ifdef __cplusplus
}
#endif
