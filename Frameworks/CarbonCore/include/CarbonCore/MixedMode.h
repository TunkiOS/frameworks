#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <os/availability.h>

/// The type of a routine descriptor's pointer, which is the function's own: other frameworks' headers declare theirs with these.
#define STACK_UPP_TYPE(name) name
#define REGISTER_UPP_TYPE(name) name
#define TVECTOR_UPP_TYPE(name) name

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kRoutineDescriptorVersion = 7
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    _MixedModeMagic = 43774
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kCurrentMixedModeStateRecord = 1
};
typedef unsigned short CallingConventionType;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kPascalStackBased = 0,
    kCStackBased = 1,
    kRegisterBased = 2,
    kD0DispatchedPascalStackBased = 8,
    kD1DispatchedPascalStackBased = 12,
    kD0DispatchedCStackBased = 9,
    kStackDispatchedPascalStackBased = 14,
    kThinkCStackBased = 5
};
typedef SInt8 ISAType;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kM68kISA = 0,
    kPowerPCISA = 1
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kX86ISA = 2
};
typedef SInt8 RTAType;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kOld68kRTA = 0 << 4,
    kPowerPCRTA = 0 << 4,
    kCFM68kRTA = 1 << 4
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kX86RTA = 2 << 4
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kRegisterD0 = 0,
    kRegisterD1 = 1,
    kRegisterD2 = 2,
    kRegisterD3 = 3,
    kRegisterD4 = 8,
    kRegisterD5 = 9,
    kRegisterD6 = 10,
    kRegisterD7 = 11,
    kRegisterA0 = 4,
    kRegisterA1 = 5,
    kRegisterA2 = 6,
    kRegisterA3 = 7,
    kRegisterA4 = 12,
    kRegisterA5 = 13,
    kRegisterA6 = 14,
    kCCRegisterCBit = 16,
    kCCRegisterVBit = 17,
    kCCRegisterZBit = 18,
    kCCRegisterNBit = 19,
    kCCRegisterXBit = 20
};
typedef unsigned short registerSelectorType;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kNoByteCode = 0,
    kOneByteCode = 1,
    kTwoByteCode = 2,
    kFourByteCode = 3
};
typedef unsigned long ProcInfoType;
typedef unsigned short RoutineFlagsType;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kProcDescriptorIsAbsolute = 0,
    kProcDescriptorIsRelative = 1
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kFragmentIsPrepared = 0,
    kFragmentNeedsPreparing = 2
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kUseCurrentISA = 0,
    kUseNativeISA = 4
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kPassSelector = 0,
    kDontPassSelector = 8
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kRoutineIsNotDispatchedDefaultRoutine = 0,
    kRoutineIsDispatchedDefaultRoutine = 16
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kProcDescriptorIsProcPtr = 0,
    kProcDescriptorIsIndex = 32
};

#pragma pack(push, 2)
struct RoutineRecord {
    ProcInfoType procInfo;
    SInt8 reserved1;
    ISAType ISA;
    RoutineFlagsType routineFlags;
    ProcPtr procDescriptor;
    UInt32 reserved2;
    UInt32 selector;
};
#pragma pack(pop)
typedef struct RoutineRecord RoutineRecord;
typedef RoutineRecord *RoutineRecordPtr;
typedef RoutineRecordPtr *RoutineRecordHandle;
typedef UInt8 RDFlagsType;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kSelectorsAreNotIndexable = 0,
    kSelectorsAreIndexable = 1
};

#pragma pack(push, 2)
struct RoutineDescriptor {
    UInt16 goMixedModeTrap;
    SInt8 version;
    RDFlagsType routineDescriptorFlags;
    UInt32 reserved1;
    UInt8 reserved2;
    UInt8 selectorInfo;
    UInt16 routineCount;
    RoutineRecord routineRecords[1];
};
#pragma pack(pop)
typedef struct RoutineDescriptor RoutineDescriptor;
typedef RoutineDescriptor *RoutineDescriptorPtr;
typedef RoutineDescriptorPtr *RoutineDescriptorHandle;

#pragma pack(push, 2)
struct MixedModeStateRecord {
    UInt32 state1;
    UInt32 state2;
    UInt32 state3;
    UInt32 state4;
};
#pragma pack(pop)
typedef struct MixedModeStateRecord MixedModeStateRecord;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kCallingConventionWidth = 4,
    kCallingConventionPhase = 0,
    kCallingConventionMask = 15,
    kResultSizeWidth = 2,
    kResultSizePhase = kCallingConventionWidth,
    kResultSizeMask = 48,
    kStackParameterWidth = 2,
    kStackParameterPhase = (kCallingConventionWidth + kResultSizeWidth),
    kStackParameterMask = (int)4294967232U,
    kRegisterResultLocationWidth = 5,
    kRegisterResultLocationPhase = (kCallingConventionWidth + kResultSizeWidth),
    kRegisterParameterWidth = 5,
    kRegisterParameterPhase = (kCallingConventionWidth + kResultSizeWidth + kRegisterResultLocationWidth),
    kRegisterParameterMask = 2147481600,
    kRegisterParameterSizePhase = 0,
    kRegisterParameterSizeWidth = 2,
    kRegisterParameterWhichPhase = kRegisterParameterSizeWidth,
    kRegisterParameterWhichWidth = 3,
    kDispatchedSelectorSizeWidth = 2,
    kDispatchedSelectorSizePhase = (kCallingConventionWidth + kResultSizeWidth),
    kDispatchedParameterPhase = (kCallingConventionWidth + kResultSizeWidth + kDispatchedSelectorSizeWidth),
    kSpecialCaseSelectorWidth = 6,
    kSpecialCaseSelectorPhase = kCallingConventionWidth,
    kSpecialCaseSelectorMask = 1008
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kSpecialCase = 15
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kSpecialCaseHighHook = 0,
    kSpecialCaseCaretHook = 0,
    kSpecialCaseEOLHook = 1,
    kSpecialCaseWidthHook = 2,
    kSpecialCaseTextWidthHook = 2,
    kSpecialCaseNWidthHook = 3,
    kSpecialCaseDrawHook = 4,
    kSpecialCaseHitTestHook = 5,
    kSpecialCaseTEFindWord = 6,
    kSpecialCaseProtocolHandler = 7,
    kSpecialCaseSocketListener = 8,
    kSpecialCaseTERecalc = 9,
    kSpecialCaseTEDoText = 10,
    kSpecialCaseGNEFilterProc = 11,
    kSpecialCaseMBarHook = 12
};

#ifdef __cplusplus
}
#endif
