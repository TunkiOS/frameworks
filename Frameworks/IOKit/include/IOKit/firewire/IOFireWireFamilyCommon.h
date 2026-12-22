#pragma once
#include <os/availability.h>
#include <IOKit/IOKitLib.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kFWResponseComplete = 0,
    kFWResponseConflictError = 4,
    kFWResponseDataError = 5,
    kFWResponseTypeError = 6,
    kFWResponseAddressError = 7,
    kFWResponseBusResetError = 16,
    kFWResponsePending = 17
};

enum {
    kFWAckTimeout = -1,
    kFWAckComplete = 1,
    kFWAckPending = 2,
    kFWAckBusyX = 4,
    kFWAckBusyA = 5,
    kFWAckBusyB = 6,
    kFWAckDataError = 13,
    kFWAckTypeError = 14
};

typedef enum {
    kFWSpeed100MBit = 0,
    kFWSpeed200MBit = 1,
    kFWSpeed400MBit = 2,
    kFWSpeed800MBit = 3,
    kFWSpeedReserved = 3,
    kFWSpeedReserved1 = 7,
    kFWSpeedUnknownMask = 128,
    kFWSpeedMaximum = 2147483647,
    kFWSpeedInvalid = 2147483648U
} IOFWSpeed;

struct FWAddressStruct {
    UInt16 nodeID;
    UInt16 addressHi;
    UInt32 addressLo;
};
typedef struct FWAddressStruct FWAddress;
typedef struct FWAddressStruct *FWAddressPtr;

typedef enum {
    kConfigImmediateKeyType = 0,
    kConfigOffsetKeyType = 1,
    kConfigLeafKeyType = 2,
    kConfigDirectoryKeyType = 3,
    kInvalidConfigROMEntryType = 255
} IOConfigKeyType;

enum {
    kConfigTextualDescriptorKey = 1,
    kConfigBusDependentInfoKey = 2,
    kConfigModuleVendorIdKey = 3,
    kConfigModuleHwVersionKey = 4,
    kConfigModuleSpecIdKey = 5,
    kConfigModuleSwVersionKey = 6,
    kConfigModuleDependentInfoKey = 7,
    kConfigNodeVendorIdKey = 8,
    kConfigNodeHwVersionKey = 9,
    kConfigNodeSpecIdKey = 10,
    kConfigNodeSwVersionKey = 11,
    kConfigNodeCapabilitiesKey = 12,
    kConfigNodeUniqueIdKey = 13,
    kConfigNodeUnitsExtentKey = 14,
    kConfigNodeMemoryExtentKey = 15,
    kConfigNodeDependentInfoKey = 16,
    kConfigUnitDirectoryKey = 17,
    kConfigUnitSpecIdKey = 18,
    kConfigUnitSwVersionKey = 19,
    kConfigUnitDependentInfoKey = 20,
    kConfigUnitLocationKey = 21,
    kConfigUnitPollMaskKey = 22,
    kConfigModelIdKey = 23,
    kConfigGenerationKey = 56,
    kConfigRootDirectoryKey = 65535
};

enum {
    kConfigSBP2LUN = 20,
    kConfigSBP2Revision = 33,
    kConfigSBP2MAO = 84
};

enum {
    kCSRStateUnitDepend = (((((UInt32)4294967295U) << (0)) >> ((0) + (31 - (15)))) << (31 - (15))),
    kCSRStateUnitDependPhase = (31 - 15),
    kCSRStateBusDepend = (((((UInt32)4294967295U) << (16)) >> ((16) + (31 - (23)))) << (31 - (23))),
    kCSRStateBusDependPhase = (31 - 23),
    kCSRStateLost = (1 << (31 - (24))),
    kCSRStateDReq = (1 << (31 - (25))),
    kCSRStateELog = (1 << (31 - (27))),
    kCSRStateAtn = (1 << (31 - (28))),
    kCSRStateOff = (1 << (31 - (29))),
    kCSRStateState = (((((UInt32)4294967295U) << (30)) >> ((30) + (31 - (31)))) << (31 - (31))),
    kCSRStateStatePhase = (31 - 31),
    kCSRStateStateRunning = 0,
    kCSRStateStateInitializing = 1,
    kCSRStateStateTesting = 2,
    kCSRStateStateDead = 3
};

enum {
    kConfigBusInfoBlockLength = (((((UInt32)4294967295U) << (0)) >> ((0) + (31 - (7)))) << (31 - (7))),
    kConfigBusInfoBlockLengthPhase = (31 - 7),
    kConfigROMCRCLength = (((((UInt32)4294967295U) << (8)) >> ((8) + (31 - (15)))) << (31 - (15))),
    kConfigROMCRCLengthPhase = (31 - 15),
    kConfigROMCRCValue = (((((UInt32)4294967295U) << (16)) >> ((16) + (31 - (31)))) << (31 - (31))),
    kConfigROMCRCValuePhase = (31 - 31),
    kConfigEntryKeyType = (((((UInt32)4294967295U) << (0)) >> ((0) + (31 - (1)))) << (31 - (1))),
    kConfigEntryKeyTypePhase = (31 - 1),
    kConfigEntryKeyValue = (((((UInt32)4294967295U) << (2)) >> ((2) + (31 - (7)))) << (31 - (7))),
    kConfigEntryKeyValuePhase = (31 - 7),
    kConfigEntryValue = (((((UInt32)4294967295U) << (8)) >> ((8) + (31 - (31)))) << (31 - (31))),
    kConfigEntryValuePhase = (31 - 31),
    kConfigLeafDirLength = (((((UInt32)4294967295U) << (0)) >> ((0) + (31 - (15)))) << (31 - (15))),
    kConfigLeafDirLengthPhase = (31 - 15),
    kConfigLeafDirCRC = (((((UInt32)4294967295U) << (16)) >> ((16) + (31 - (31)))) << (31 - (31))),
    kConfigLeafDirCRCPhase = (31 - 31)
};

typedef enum {
    kCSRImmediateKeyType = 0,
    kCSROffsetKeyType = 1,
    kCSRLeafKeyType = 2,
    kCSRDirectoryKeyType = 3,
    kInvalidCSRROMEntryType = 255
} IOCSRKeyType;

enum {
    kCSRNodeID = (((((UInt32)4294967295U) << (0)) >> ((0) + (31 - (15)))) << (31 - (15))),
    kCSRNodeIDPhase = (31 - 15),
    kCSRInitialMemorySpaceBaseAddressHi = 0,
    kCSRInitialMemorySpaceBaseAddressLo = 0,
    kCSRPrivateSpaceBaseAddressHi = 65535,
    kCSRPrivateSpaceBaseAddressLo = 3758096384U,
    kCSRRegisterSpaceBaseAddressHi = 65535,
    kCSRRegisterSpaceBaseAddressLo = 4026531840U,
    kCSRCoreRegistersBaseAddress = kCSRRegisterSpaceBaseAddressLo,
    kCSRStateClearAddress = kCSRCoreRegistersBaseAddress + 0,
    kCSRStateSetAddress = kCSRCoreRegistersBaseAddress + 4,
    kCSRNodeIDsAddress = kCSRCoreRegistersBaseAddress + 8,
    kCSRResetStartAddress = kCSRCoreRegistersBaseAddress + 12,
    kCSRIndirectAddressAddress = kCSRCoreRegistersBaseAddress + 16,
    kCSRIndirectDataAddress = kCSRCoreRegistersBaseAddress + 20,
    kCSRSplitTimeoutHiAddress = kCSRCoreRegistersBaseAddress + 24,
    kCSRSplitTimeoutLoAddress = kCSRCoreRegistersBaseAddress + 28,
    kCSRArgumentHiAddress = kCSRCoreRegistersBaseAddress + 32,
    kCSRArgumentLoAddress = kCSRCoreRegistersBaseAddress + 36,
    kCSRTestStartAddress = kCSRCoreRegistersBaseAddress + 40,
    kCSRTestStatusAddress = kCSRCoreRegistersBaseAddress + 44,
    kCSRUnitsBaseHiAddress = kCSRCoreRegistersBaseAddress + 48,
    kCSRUnitsBaseLoAddress = kCSRCoreRegistersBaseAddress + 52,
    kCSRUnitsBoundHiAddress = kCSRCoreRegistersBaseAddress + 56,
    kCSRUnitsBoundLoAddress = kCSRCoreRegistersBaseAddress + 60,
    kCSRMemoryBaseHiAddress = kCSRCoreRegistersBaseAddress + 64,
    kCSRMemoryBaseLoAddress = kCSRCoreRegistersBaseAddress + 68,
    kCSRMemoryBoundHiAddress = kCSRCoreRegistersBaseAddress + 72,
    kCSRMemoryBoundLoAddress = kCSRCoreRegistersBaseAddress + 76,
    kCSRInterruptTargetAddress = kCSRCoreRegistersBaseAddress + 80,
    kCSRInterruptMaskAddress = kCSRCoreRegistersBaseAddress + 84,
    kCSRClockValueHiAddress = kCSRCoreRegistersBaseAddress + 88,
    kCSRClockValueMidAddress = kCSRCoreRegistersBaseAddress + 92,
    kCSRClockTickPeriodMidAddress = kCSRCoreRegistersBaseAddress + 96,
    kCSRClockTickPeriodLoAddress = kCSRCoreRegistersBaseAddress + 100,
    kCSRClockStrobeArrivedHiAddress = kCSRCoreRegistersBaseAddress + 104,
    kCSRClockStrobeArrivedMidAddress = kCSRCoreRegistersBaseAddress + 108,
    kCSRClockInfo0Address = kCSRCoreRegistersBaseAddress + 112,
    kCSRClockInfo1Address = kCSRCoreRegistersBaseAddress + 116,
    kCSRClockInfo2Address = kCSRCoreRegistersBaseAddress + 120,
    kCSRClockInfo3Address = kCSRCoreRegistersBaseAddress + 124,
    kCSRMessageRequestAddress = kCSRCoreRegistersBaseAddress + 128,
    kCSRMessageResponseAddress = kCSRCoreRegistersBaseAddress + 192,
    kCSRErrorLogBufferAddress = kCSRCoreRegistersBaseAddress + 384,
    kCSRBusDependentRegistersBaseAddress = kCSRRegisterSpaceBaseAddressLo + 512,
    kCSRBusyTimeout = kCSRRegisterSpaceBaseAddressLo + 528,
    kCSRBusManagerID = kCSRRegisterSpaceBaseAddressLo + 540,
    kCSRBandwidthAvailable = kCSRRegisterSpaceBaseAddressLo + 544,
    kCSRChannelsAvailable31_0 = kCSRRegisterSpaceBaseAddressLo + 548,
    kCSRChannelsAvailable63_32 = kCSRRegisterSpaceBaseAddressLo + 552,
    kCSRBroadcastChannel = kCSRRegisterSpaceBaseAddressLo + 564,
    kConfigROMBaseAddress = kCSRRegisterSpaceBaseAddressLo + 1024,
    kConfigBIBHeaderAddress = kConfigROMBaseAddress,
    kConfigBIBBusNameAddress = kConfigROMBaseAddress + 4,
    kPCRBaseAddress = kCSRRegisterSpaceBaseAddressLo + 2304,
    kFCPCommandAddress = kCSRRegisterSpaceBaseAddressLo + 2816,
    kFCPResponseAddress = kCSRRegisterSpaceBaseAddressLo + 3328
};

#define kBroadcastChannelInitialValues 0x8000001f
#define kBroadcastChannelValidMask 0x40000000

typedef UInt64 CSRNodeUniqueID;

enum {
    kFWCSRStateGone = (1 << (31 - (16))),
    kFWCSRStateLinkOff = (1 << (31 - (22))),
    kFWCSRStateCMstr = (1 << (31 - (23)))
};

enum {
    kFWAddressBusID = (((((UInt32)4294967295U) << (16)) >> ((16) + (31 - (25)))) << (31 - (25))) << kCSRNodeIDPhase,
    kFWAddressBusIDPhase = (31 - (25)) + kCSRNodeIDPhase,
    kFWAddressNodeID = (((((UInt32)4294967295U) << (26)) >> ((26) + (31 - (31)))) << (31 - (31))) << kCSRNodeIDPhase,
    kFWAddressNodeIDPhase = (31 - (31)) + kCSRNodeIDPhase,
    kFWLocalBusID = 1023,
    kFWBroadcastNodeID = 63,
    kFWBadNodeID = 65535,
    kFWLocalBusAddress = kFWLocalBusID << kFWAddressBusIDPhase,
    kFWBroadcastAddress = kFWBroadcastNodeID << kFWAddressNodeIDPhase
};

enum {
    kFWBIBHeaderAddress = kConfigBIBHeaderAddress,
    kFWBIBBusNameAddress = kConfigBIBBusNameAddress,
    kFWBIBNodeCapabilitiesAddress = kConfigROMBaseAddress + 8,
    kFWBIBNodeUniqueIDHiAddress = kConfigROMBaseAddress + 12,
    kFWBIBNodeUniqueIDLoAddress = kConfigROMBaseAddress + 16,
    kFWBIBBusName = 825440564,
    kFWBIBIrmc = (1 << (31 - (0))),
    kFWBIBCmc = (1 << (31 - (1))),
    kFWBIBIsc = (1 << (31 - (2))),
    kFWBIBBmc = (1 << (31 - (3))),
    kFWBIBCycClkAcc = (((((UInt32)4294967295U) << (8)) >> ((8) + (31 - (15)))) << (31 - (15))),
    kFWBIBCycClkAccPhase = (31 - (15)),
    kFWBIBMaxRec = (((((UInt32)4294967295U) << (16)) >> ((16) + (31 - (19)))) << (31 - (19))),
    kFWBIBMaxRecPhase = (31 - (19)),
    kFWBIBMaxROM = (((((UInt32)4294967295U) << (20)) >> ((20) + (31 - (21)))) << (31 - (21))),
    kFWBIBMaxROMPhase = (31 - (21)),
    kFWBIBGeneration = (((((UInt32)4294967295U) << (24)) >> ((24) + (31 - (27)))) << (31 - (27))),
    kFWBIBGenerationPhase = (31 - (27)),
    kFWBIBLinkSpeed = (((((UInt32)4294967295U) << (29)) >> ((29) + (31 - (31)))) << (31 - (31))),
    kFWBIBLinkSpeedPhase = (31 - (31))
};

enum {
    kConfigUnitSpecAppleA27 = 2599,
    kConfigUnitSpec1394TA1 = 41005,
    kConfigUnitSWVersMacintosh10 = 10,
    kConfigUnitSWVersIIDC100 = 256,
    kConfigUnitSWVersIIDC101 = 257,
    kConfigUnitSWVersIIDC102 = 258
};

enum {
    kFWIsochDataLength = (((((UInt32)4294967295U) << (0)) >> ((0) + (31 - (15)))) << (31 - (15))),
    kFWIsochDataLengthPhase = (31 - (15)),
    kFWIsochTag = (((((UInt32)4294967295U) << (16)) >> ((16) + (31 - (17)))) << (31 - (17))),
    kFWIsochTagPhase = (31 - (17)),
    kFWIsochChanNum = (((((UInt32)4294967295U) << (18)) >> ((18) + (31 - (23)))) << (31 - (23))),
    kFWIsochChanNumPhase = (31 - (23)),
    kFWIsochTCode = (((((UInt32)4294967295U) << (24)) >> ((24) + (31 - (27)))) << (31 - (27))),
    kFWIsochTCodePhase = (31 - (27)),
    kFWIsochSy = (((((UInt32)4294967295U) << (28)) >> ((28) + (31 - (31)))) << (31 - (31))),
    kFWIsochSyPhase = (31 - (31))
};

typedef enum {
    kFWNeverMultiMode = 0,
    kFWAllowMultiMode,
    kFWSuggestMultiMode,
    kFWAlwaysMultiMode,
    kFWDefaultIsochResourceFlags = kFWNeverMultiMode
} IOFWIsochResourceFlags;

enum {
    kFWIsochChannelDefaultFlags = 0,
    kFWIsochChannelDoNotResumeOnWake = (1 << (1))
};

typedef enum {
    kFWIsochPortDefaultOptions = 0,
    kFWIsochPortUseSeparateKernelThread = (1 << (1)),
    kFWIsochEnableRobustness = (1 << (2)),
    kFWIsochBigEndianUpdates = (1 << (3)),
    kFWIsochRequireLastContext = (1 << (4))
} IOFWIsochPortOptions;

enum {
    kFWDCLImmediateEvent = 0,
    kFWDCLCycleEvent = 1,
    kFWDCLSyBitsEvent = 2
};

typedef enum {
    kFWDCLInvalidNotification = 0,
    kFWDCLUpdateNotification = 1,
    kFWDCLModifyNotification = 2,
    kFWNuDCLModifyNotification = 3,
    kFWNuDCLModifyJumpNotification = 4,
    kFWNuDCLUpdateNotification = 5
} IOFWDCLNotificationType;

enum {
    kFWDCLOpDynamicFlag = (1 << (16)),
    kFWDCLOpVendorDefinedFlag = (1 << (17)),
    kFWDCLOpFlagMask = (((((UInt32)4294967295U) << (31 - (31))) >> ((31 - (31)) + (16))) << (16)),
    kFWDCLOpFlagPhase = (16)
};

enum {
    kDCLInvalidOp = 0,
    kDCLSendPacketStartOp = 1,
    kDCLSendPacketOp = 3,
    kDCLSendBufferOp = 4,
    kDCLReceivePacketStartOp = 5,
    kDCLReceivePacketOp = 6,
    kDCLReceiveBufferOp = 7,
    kDCLCallProcOp = 8,
    kDCLLabelOp = 9,
    kDCLJumpOp = 10,
    kDCLSetTagSyncBitsOp = 11,
    kDCLUpdateDCLListOp = 12,
    kDCLTimeStampOp = 13,
    kDCLPtrTimeStampOp = 14,
    kDCLSkipCycleOp = 15,
    kDCLNuDCLLeaderOp = 20
};
typedef void *DCLCallProcDataType;
typedef UInt32 DCLCompilerDataType;

struct DCLCommandStruct {
    struct DCLCommandStruct *pNextDCLCommand;
    DCLCompilerDataType compilerData;
    UInt32 opcode;
    UInt32 operands[1];
};
typedef struct DCLCommandStruct DCLCommand;
typedef void (DCLCallCommandProc)(DCLCommand *);

struct DCLTransferPacketStruct {
    DCLCommand *pNextDCLCommand;
    DCLCompilerDataType compilerData;
    UInt32 opcode;
    void *buffer;
    UInt32 size;
};
typedef struct DCLTransferPacketStruct DCLTransferPacket;

struct DCLTransferBufferStruct {
    DCLCommand *pNextDCLCommand;
    DCLCompilerDataType compilerData;
    UInt32 opcode;
    void *buffer;
    UInt32 size;
    UInt16 packetSize;
    UInt16 reserved;
    UInt32 bufferOffset;
};
typedef struct DCLTransferBufferStruct DCLTransferBuffer;

struct DCLCallProcStruct {
    DCLCommand *pNextDCLCommand;
    DCLCompilerDataType compilerData;
    UInt32 opcode;
    DCLCallCommandProc *proc;
    DCLCallProcDataType procData;
};
typedef struct DCLCallProcStruct DCLCallProc;

struct DCLLabelStruct {
    DCLCommand *pNextDCLCommand;
    DCLCompilerDataType compilerData;
    UInt32 opcode;
};
typedef struct DCLLabelStruct DCLLabel;

struct DCLJumpStruct {
    DCLCommand *pNextDCLCommand;
    DCLCompilerDataType compilerData;
    UInt32 opcode;
    DCLLabel *pJumpDCLLabel;
};
typedef struct DCLJumpStruct DCLJump;

struct DCLSetTagSyncBitsStruct {
    DCLCommand *pNextDCLCommand;
    DCLCompilerDataType compilerData;
    UInt32 opcode;
    UInt16 tagBits;
    UInt16 syncBits;
};
typedef struct DCLSetTagSyncBitsStruct DCLSetTagSyncBits;

struct DCLUpdateDCLListStruct {
    DCLCommand *pNextDCLCommand;
    DCLCompilerDataType compilerData;
    UInt32 opcode;
    DCLCommand **dclCommandList;
    UInt32 numDCLCommands;
};
typedef struct DCLUpdateDCLListStruct DCLUpdateDCLList;

struct DCLTimeStampStruct {
    DCLCommand *pNextDCLCommand;
    DCLCompilerDataType compilerData;
    UInt32 opcode;
    UInt32 timeStamp;
};
typedef struct DCLTimeStampStruct DCLTimeStamp;

struct DCLPtrTimeStampStruct {
    DCLCommand *pNextDCLCommand;
    DCLCompilerDataType compilerData;
    UInt32 opcode;
    UInt32 *timeStampPtr;
};
typedef struct DCLPtrTimeStampStruct DCLPtrTimeStamp;

typedef struct {
    DCLCommand *pNextDCLCommand;
    DCLCompilerDataType compilerData;
    UInt32 opcode;
    void *program;
} DCLNuDCLLeader;
typedef DCLCommand *DCLCommandPtr;
typedef DCLTransferBuffer *DCLTransferBufferPtr;
typedef DCLTransferPacket *DCLTransferPacketPtr;
typedef DCLCallProc *DCLCallProcPtr;
typedef DCLLabel *DCLLabelPtr;
typedef DCLJump *DCLJumpPtr;
typedef DCLSetTagSyncBits *DCLSetTagSyncBitsPtr;
typedef DCLUpdateDCLList *DCLUpdateDCLListPtr;
typedef DCLTimeStamp *DCLTimeStampPtr;
typedef DCLPtrTimeStamp *DCLPtrTimeStampPtr;
typedef DCLCallCommandProc *DCLCallCommandProcPtr;

struct __attribute__((packed)) UserExportDCLCommandStruct {
    mach_vm_address_t pClientDCLStruct;
    mach_vm_address_t pNextDCLCommand;
    uint64_t compilerData;
    UInt32 opcode;
    UInt32 operands[1];
};
typedef struct UserExportDCLCommandStruct UserExportDCLCommand;
typedef void (UserExportDCLCallCommandProc)(UserExportDCLCommand *);

struct __attribute__((packed)) UserExportDCLTransferPacketStruct {
    mach_vm_address_t pClientDCLStruct;
    mach_vm_address_t pNextDCLCommand;
    uint64_t compilerData;
    UInt32 opcode;
    mach_vm_address_t buffer;
    UInt32 size;
};
typedef struct UserExportDCLTransferPacketStruct UserExportDCLTransferPacket;

struct __attribute__((packed)) UserExportDCLTransferBufferStruct {
    mach_vm_address_t pClientDCLStruct;
    mach_vm_address_t pNextDCLCommand;
    uint64_t compilerData;
    UInt32 opcode;
    mach_vm_address_t buffer;
    UInt32 size;
    UInt16 packetSize;
    UInt16 reserved;
    UInt32 bufferOffset;
};
typedef struct UserExportDCLTransferBufferStruct UserExportDCLTransferBuffer;

struct __attribute__((packed)) UserExportDCLCallProcStruct {
    mach_vm_address_t pClientDCLStruct;
    mach_vm_address_t pNextDCLCommand;
    uint64_t compilerData;
    UInt32 opcode;
    mach_vm_address_t proc;
    uint64_t procData;
};
typedef struct UserExportDCLCallProcStruct UserExportDCLCallProc;

struct __attribute__((packed)) UserExportDCLLabelStruct {
    mach_vm_address_t pClientDCLStruct;
    mach_vm_address_t pNextDCLCommand;
    uint64_t compilerData;
    UInt32 opcode;
};
typedef struct UserExportDCLLabelStruct UserExportDCLLabel;

struct __attribute__((packed)) UserExportDCLJumpStruct {
    mach_vm_address_t pClientDCLStruct;
    mach_vm_address_t pNextDCLCommand;
    uint64_t compilerData;
    UInt32 opcode;
    mach_vm_address_t pJumpDCLLabel;
};
typedef struct UserExportDCLJumpStruct UserExportDCLJump;

struct __attribute__((packed)) UserExportDCLSetTagSyncBitsStruct {
    mach_vm_address_t pClientDCLStruct;
    mach_vm_address_t pNextDCLCommand;
    uint64_t compilerData;
    UInt32 opcode;
    UInt16 tagBits;
    UInt16 syncBits;
};
typedef struct UserExportDCLSetTagSyncBitsStruct UserExportDCLSetTagSyncBits;

struct __attribute__((packed)) UserExportDCLUpdateDCLListStruct {
    mach_vm_address_t pClientDCLStruct;
    mach_vm_address_t pNextDCLCommand;
    uint64_t compilerData;
    UInt32 opcode;
    mach_vm_address_t dclCommandList;
    UInt32 numDCLCommands;
};
typedef struct UserExportDCLUpdateDCLListStruct UserExportDCLUpdateDCLList;

struct __attribute__((packed)) UserExportDCLTimeStampStruct {
    mach_vm_address_t pClientDCLStruct;
    mach_vm_address_t pNextDCLCommand;
    uint64_t compilerData;
    UInt32 opcode;
    UInt32 timeStamp;
};
typedef struct UserExportDCLTimeStampStruct UserExportDCLTimeStamp;

struct __attribute__((packed)) UserExportDCLPtrTimeStampStruct {
    mach_vm_address_t pClientDCLStruct;
    mach_vm_address_t pNextDCLCommand;
    uint64_t compilerData;
    UInt32 opcode;
    mach_vm_address_t timeStampPtr;
};
typedef struct UserExportDCLPtrTimeStampStruct UserExportDCLPtrTimeStamp;

typedef struct __attribute__((packed)) {
    mach_vm_address_t pClientDCLStruct;
    mach_vm_address_t pNextDCLCommand;
    uint64_t compilerData;
    UInt32 opcode;
    mach_vm_address_t program;
} UserExportDCLNuDCLLeader;
struct __NuDCL;
typedef struct __NuDCL *NuDCLRef;
typedef NuDCLRef NuDCLSendPacketRef;
typedef NuDCLRef NuDCLSkipCycleRef;
typedef NuDCLRef NuDCLReceivePacketRef;
typedef void (*NuDCLCallback)(void *, NuDCLRef);

typedef enum {
    kNuDCLDynamic = (1 << (1)),
    kNuDCLUpdateBeforeCallback = (1 << (2))
} NuDCLFlags;
typedef void *FWClientCommandID;
struct IOFireWireSessionRefOpaqueStuct;
typedef struct IOFireWireSessionRefOpaqueStuct *IOFireWireSessionRef;

enum {
    kFWBusManagerArbitrationTimeoutDuration = 625
};

enum {
    kFWMaxBusses = 1023,
    kFWMaxNodesPerBus = 63,
    kFWMaxNodeHops = 16
};

enum {
    kIOFWDisablePhysicalAccess = (1 << 0),
    kIOFWDisableAllPhysicalAccess = (1 << 1),
    kIOFWEnableRetryOnAckD = (1 << 2),
    kIOFWLimitAsyncPacketSize = (1 << 3),
    kIOFWDisablePhyOnSleep = (1 << 4),
    kIOFWMustBeRoot = (1 << 5),
    kIOFWMustNotBeRoot = (1 << 6),
    kIOFWMustHaveGap63 = (1 << 7)
};

enum IOFWWriteFlags {
    kIOFWWriteFlagsNone = 0,
    kIOFWWriteFlagsDeferredNotify = 1,
    kIOFWWriteFastRetryOnBusy = 2,
    kIOFWWriteBlockRequest = 4
};

enum IOFWReadFlags {
    kIOFWReadFlagsNone = 0,
    kIOFWReadBlockRequest = 4,
    kIOFWReadPingTime = 8
};

enum IOFWSecurityMode {
    kIOFWSecurityModeNormal = 0,
    kIOFWSecurityModeSecure = 1,
    kIOFWSecurityModeSecurePermanent = 2
};

enum IOFWPhysicalAccessMode {
    kIOFWPhysicalAccessEnabled = 0,
    kIOFWPhysicalAccessDisabled = 1,
    kIOFWPhysicalAccessDisabledForGeneration = 2
};

enum {
    kIOFWSpecID_AAPL = 2599,
    kIOFWSWVers_KPF = 64
};

#ifdef __cplusplus
}
#endif
