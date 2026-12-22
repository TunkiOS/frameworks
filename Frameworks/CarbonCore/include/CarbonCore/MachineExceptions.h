#pragma once
#include <os/availability.h>
#ifdef __x86_64__
#include <emmintrin.h>
#endif
#include <Availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueAreaID;
typedef struct OpaqueAreaID *AreaID;

struct MachineInformationPowerPC {
    UnsignedWide CTR;
    UnsignedWide LR;
    UnsignedWide PC;
    unsigned long CRRegister;
    unsigned long XER;
    unsigned long MSR;
    unsigned long MQ;
    unsigned long ExceptKind;
    unsigned long DSISR;
    UnsignedWide DAR;
    UnsignedWide Reserved;
};
typedef struct MachineInformationPowerPC MachineInformationPowerPC;

struct RegisterInformationPowerPC {
    UnsignedWide R0;
    UnsignedWide R1;
    UnsignedWide R2;
    UnsignedWide R3;
    UnsignedWide R4;
    UnsignedWide R5;
    UnsignedWide R6;
    UnsignedWide R7;
    UnsignedWide R8;
    UnsignedWide R9;
    UnsignedWide R10;
    UnsignedWide R11;
    UnsignedWide R12;
    UnsignedWide R13;
    UnsignedWide R14;
    UnsignedWide R15;
    UnsignedWide R16;
    UnsignedWide R17;
    UnsignedWide R18;
    UnsignedWide R19;
    UnsignedWide R20;
    UnsignedWide R21;
    UnsignedWide R22;
    UnsignedWide R23;
    UnsignedWide R24;
    UnsignedWide R25;
    UnsignedWide R26;
    UnsignedWide R27;
    UnsignedWide R28;
    UnsignedWide R29;
    UnsignedWide R30;
    UnsignedWide R31;
};
typedef struct RegisterInformationPowerPC RegisterInformationPowerPC;

struct FPUInformationPowerPC {
    UnsignedWide Registers[32];
    unsigned long FPSCR;
    unsigned long Reserved;
};
typedef struct FPUInformationPowerPC FPUInformationPowerPC;

union Vector128 {
    unsigned long l[4];
    unsigned short s[8];
    unsigned char c[16];
};
typedef union Vector128 Vector128;

struct VectorInformationPowerPC {
    Vector128 Registers[32];
    Vector128 VSCR;
    UInt32 VRsave;
};
typedef struct VectorInformationPowerPC VectorInformationPowerPC;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kWriteReference = 0,
    kReadReference = 1,
    kFetchReference = 2,
    writeReference = kWriteReference,
    readReference = kReadReference,
    fetchReference = kFetchReference
};
typedef unsigned long MemoryReferenceKind;

struct MemoryExceptionInformation {
    AreaID theArea;
    LogicalAddress theAddress;
    OSStatus theError;
    MemoryReferenceKind theReference;
};
typedef struct MemoryExceptionInformation MemoryExceptionInformation;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kUnknownException = 0,
    kIllegalInstructionException = 1,
    kTrapException = 2,
    kAccessException = 3,
    kUnmappedMemoryException = 4,
    kExcludedMemoryException = 5,
    kReadOnlyMemoryException = 6,
    kUnresolvablePageFaultException = 7,
    kPrivilegeViolationException = 8,
    kTraceException = 9,
    kInstructionBreakpointException = 10,
    kDataBreakpointException = 11,
    kIntegerException = 12,
    kFloatingPointException = 13,
    kStackOverflowException = 14,
    kTaskTerminationException = 15,
    kTaskCreationException = 16,
    kDataAlignmentException = 17
};
typedef unsigned long ExceptionKind;

union ExceptionInfo {
    MemoryExceptionInformation *memoryInfo;
};
typedef union ExceptionInfo ExceptionInfo;

struct ExceptionInformationPowerPC {
    ExceptionKind theKind;
    MachineInformationPowerPC *machineState;
    RegisterInformationPowerPC *registerImage;
    FPUInformationPowerPC *FPUImage;
    ExceptionInfo info;
    VectorInformationPowerPC *vectorImage;
};
typedef struct ExceptionInformationPowerPC ExceptionInformationPowerPC;
#ifdef __x86_64__

union Vector128Intel {
    __m128 s;
    __m128i si;
    __m128d sd;
    unsigned char c[16];
};
typedef union Vector128Intel Vector128Intel;

struct MachineInformationIntel64 {
    unsigned long CS;
    unsigned long FS;
    unsigned long GS;
    unsigned long RFLAGS;
    unsigned long RIP;
    unsigned long ExceptTrap;
    unsigned long ExceptErr;
    unsigned long ExceptAddr;
};
typedef struct MachineInformationIntel64 MachineInformationIntel64;

struct RegisterInformationIntel64 {
    unsigned long RAX;
    unsigned long RBX;
    unsigned long RCX;
    unsigned long RDX;
    unsigned long RDI;
    unsigned long RSI;
    unsigned long RBP;
    unsigned long RSP;
    unsigned long R8;
    unsigned long R9;
    unsigned long R10;
    unsigned long R11;
    unsigned long R12;
    unsigned long R13;
    unsigned long R14;
    unsigned long R15;
};
typedef struct RegisterInformationIntel64 RegisterInformationIntel64;
typedef unsigned char FPRegIntel[10];

struct FPUInformationIntel64 {
    FPRegIntel Registers[8];
    unsigned short Control;
    unsigned short Status;
    unsigned short Tag;
    unsigned short Opcode;
    unsigned int IP;
    unsigned int DP;
    unsigned int DS;
};
typedef struct FPUInformationIntel64 FPUInformationIntel64;

struct VectorInformationIntel64 {
    Vector128Intel Registers[16];
};
typedef struct VectorInformationIntel64 VectorInformationIntel64;
typedef MachineInformationIntel64 MachineInformation;
typedef RegisterInformationIntel64 RegisterInformation;
typedef FPUInformationIntel64 FPUInformation;
typedef VectorInformationIntel64 VectorInformation;

struct ExceptionInformation {
    ExceptionKind theKind;
    MachineInformation *machineState;
    RegisterInformation *registerImage;
    FPUInformation *FPUImage;
    ExceptionInfo info;
    VectorInformation *vectorImage;
};
typedef struct ExceptionInformation ExceptionInformation;
#else

typedef struct {
    const void *__unusedMachineInformationField;
} MachineInformation;

typedef struct {
    const void *__unusedRegisterInformationField;
} RegisterInformation;

typedef struct {
    const void *__unusedFPUInformationField;
} FPUInformation;

typedef struct {
    const void *__unusedVectorInformationField;
} VectorInformation;

struct ExceptionInformation {
    ExceptionKind theKind;
    MachineInformation *machineState;
    RegisterInformation *registerImage;
    FPUInformation *FPUImage;
    ExceptionInfo info;
    VectorInformation *vectorImage;
};
typedef struct ExceptionInformation ExceptionInformation;
#endif
typedef OSStatus (*ExceptionHandlerProcPtr)(ExceptionInformation *);
typedef ExceptionHandlerProcPtr ExceptionHandlerUPP;
extern ExceptionHandlerUPP NewExceptionHandlerUPP(ExceptionHandlerProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios, watchos, tvos);
extern void DisposeExceptionHandlerUPP(ExceptionHandlerUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus InvokeExceptionHandlerUPP(ExceptionInformation *theException, ExceptionHandlerUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios, watchos, tvos);
typedef ExceptionHandlerUPP ExceptionHandlerTPP;
typedef ExceptionHandlerTPP ExceptionHandler;
extern ExceptionHandlerTPP InstallExceptionHandler(ExceptionHandlerTPP theHandler) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
