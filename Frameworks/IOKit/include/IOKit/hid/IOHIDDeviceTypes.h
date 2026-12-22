#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <IOKit/IOReturn.h>
#include <IOKit/IOTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum IOHIDReportType {
    kIOHIDReportTypeInput = 0,
    kIOHIDReportTypeOutput,
    kIOHIDReportTypeFeature,
    kIOHIDReportTypeCount
};
typedef enum IOHIDReportType IOHIDReportType;

typedef enum {
    kIOHIDElementCommitDirectionIn,
    kIOHIDElementCommitDirectionOut
} IOHIDElementCommitDirection;
typedef uint32_t IOHIDElementCookie;

enum IOHIDElementType {
    kIOHIDElementTypeInput_Misc = 1,
    kIOHIDElementTypeInput_Button = 2,
    kIOHIDElementTypeInput_Axis = 3,
    kIOHIDElementTypeInput_ScanCodes = 4,
    kIOHIDElementTypeInput_NULL = 5,
    kIOHIDElementTypeOutput = 129,
    kIOHIDElementTypeFeature = 257,
    kIOHIDElementTypeCollection = 513
};
typedef enum IOHIDElementType IOHIDElementType;

enum {
    kIOHIDElementFlagsConstantMask = 1,
    kIOHIDElementFlagsVariableMask = 2,
    kIOHIDElementFlagsRelativeMask = 4,
    kIOHIDElementFlagsWrapMask = 8,
    kIOHIDElementFlagsNonLinearMask = 16,
    kIOHIDElementFlagsNoPreferredMask = 32,
    kIOHIDElementFlagsNullStateMask = 64,
    kIOHIDElementFlagsVolativeMask = 128,
    kIOHIDElementFlagsBufferedByteMask = 256
};
typedef uint32_t IOHIDElementFlags;

enum IOHIDElementCollectionType {
    kIOHIDElementCollectionTypePhysical = 0,
    kIOHIDElementCollectionTypeApplication,
    kIOHIDElementCollectionTypeLogical,
    kIOHIDElementCollectionTypeReport,
    kIOHIDElementCollectionTypeNamedArray,
    kIOHIDElementCollectionTypeUsageSwitch,
    kIOHIDElementCollectionTypeUsageModifier
};
typedef enum IOHIDElementCollectionType IOHIDElementCollectionType;

enum {
    kIOHIDValueScaleTypeCalibrated,
    kIOHIDValueScaleTypePhysical,
    kIOHIDValueScaleTypeExponent
};
typedef uint32_t IOHIDValueScaleType;

enum {
    kIOHIDValueOptionsFlagRelativeSimple = (1 << 0),
    kIOHIDValueOptionsFlagPrevious = (1 << 1),
    kIOHIDValueOptionsUpdateElementValues = (1 << 2)
};
typedef uint32_t IOHIDValueOptions;
typedef void (*IOHIDCompletionAction)(void *, void *, IOReturn, uint32_t);

struct IOHIDCompletion {
    void *target;
    IOHIDCompletionAction action;
    void *parameter;
};
typedef struct IOHIDCompletion IOHIDCompletion;

enum {
    kIOHIDReportOptionNotInterrupt = 256,
    kIOHIDReportOptionVariableSize = 512
};

typedef enum {
    kIOHIDReportCommandSetReport,
    kIOHIDReportCommandGetReport
} HIDReportCommandType;

#define kIOHIDDeviceDefaultAsyncRequestTimeout 1000ULL
#define kIOHIDDeviceMinAsyncRequestTimeout 50ULL
#define kIOHIDDeviceMaxAsyncRequestTimeout 1200000ULL

#ifdef __cplusplus
}
#endif
