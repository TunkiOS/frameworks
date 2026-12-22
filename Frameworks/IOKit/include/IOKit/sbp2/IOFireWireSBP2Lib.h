#pragma once
#include <os/availability.h>
#include <IOKit/firewire/IOFireWireFamilyCommon.h>
#include <IOKit/IOMessage.h>
#include <IOKit/IOCFPlugIn.h>

#ifdef __cplusplus
extern "C" {
#endif

enum IODirection {
    kIODirectionNone = 0,
    kIODirectionIn = 1,
    kIODirectionOut = 2,
    kIODirectionInOut = 3
};

typedef struct {
    void *address;
    UInt32 length;
} FWSBP2VirtualRange;

enum {
    kFWSBP2DontSynchronizeMgmtAgent = (1 << 0),
    kFWSBP2ExclusiveLogin = (1 << 5)
};

enum {
    kFWSBP2CommandCompleteNotify = (1 << 0),
    kFWSBP2CommandTransferDataFromTarget = (1 << 1),
    kFWSBP2CommandImmediate = (1 << 2),
    kFWSBP2CommandNormalORB = (1 << 5),
    kFWSBP2CommandReservedORB = (1 << 6),
    kFWSBP2CommandVendorORB = (1 << 7),
    kFWSBP2CommandDummyORB = (1 << 8),
    kFWSBP2CommandCheckGeneration = (1 << 9),
    kFWSBP2CommandFixedSize = (1 << 10),
    kFWSBP2CommandVirtualORBs = (1 << 11)
};

enum {
    kFWSBP2QueryLogins = 1,
    kFWSBP2AbortTask = 11,
    kFWSBP2AbortTaskSet = 12,
    kFWSBP2LogicalUnitReset = 14,
    kFWSBP2TargetReset = 15
};

enum {
    kFWSBP2NormalCommandStatus = 6,
    kFWSBP2NormalCommandTimeout = 7,
    kFWSBP2UnsolicitedStatus = 8,
    kFWSBP2NormalCommandReset = 9
};

typedef struct {
    UInt16 length;
    UInt16 loginID;
    UInt32 commandBlockAgentAddressHi;
    UInt32 commandBlockAgentAddressLo;
    UInt16 reserved;
    UInt16 reconnectHold;
} FWSBP2LoginResponse;

typedef struct {
    UInt8 details;
    UInt8 sbpStatus;
    UInt16 orbOffsetHi;
    UInt32 orbOffsetLo;
    UInt32 status[6];
} FWSBP2StatusBlock;

typedef struct {
    void *refCon;
    UInt32 generation;
    IOReturn status;
    FWSBP2LoginResponse *loginResponse;
    FWSBP2StatusBlock *statusBlock;
    UInt32 statusBlockLength;
} FWSBP2LoginCompleteParams;

typedef struct {
    void *refCon;
    UInt32 generation;
    IOReturn status;
    FWSBP2StatusBlock *statusBlock;
    UInt32 statusBlockLength;
} FWSBP2LogoutCompleteParams;

typedef struct {
    void *refCon;
    UInt32 generation;
    IOReturn status;
    FWSBP2StatusBlock *reconnectStatusBlock;
    UInt32 reconnectStatusBlockLength;
} FWSBP2ReconnectParams;

typedef struct {
    void *refCon;
    UInt32 notificationEvent;
    const void *message;
    UInt32 length;
    UInt32 generation;
} FWSBP2NotifyParams;
typedef void (*IOFWSBP2MessageCallback)(void *, UInt32, void *);
typedef void (*IOFWSBP2LoginCallback)(void *, FWSBP2LoginCompleteParams *);
typedef void (*IOFWSBP2LogoutCallback)(void *, FWSBP2LogoutCompleteParams *);
typedef void (*IOFWSBP2ORBAppendCallback)(void *, IOReturn, void *);
typedef void (*IOFWSBP2ORBCompleteCallback)(void *, IOReturn, void *);
typedef void (*IOFWSBP2NotifyCallback)(void *, FWSBP2NotifyParams *);
typedef void (*IOFWSBP2StatusCallback)(void *, IOReturn);
typedef void (*IOFWSBP2FetchAgentWriteCallback)(void *, IOReturn, void *);

typedef struct {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    IOReturn (*open)(void *);
    IOReturn (*openWithSessionRef)(void *, IOFireWireSessionRef);
    IOFireWireSessionRef (*getSessionRef)(void *);
    void (*close)(void *);
    IOReturn (*addCallbackDispatcherToRunLoop)(void *, CFRunLoopRef);
    void (*removeCallbackDispatcherFromRunLoop)(void *);
    void (*setMessageCallback)(void *, void *, IOFWSBP2MessageCallback);
    void (*setRefCon)(void *, void *);
    void *(*getRefCon)(void *);
    IUnknownVTbl **(*createLogin)(void *, REFIID);
    IUnknownVTbl **(*createMgmtORB)(void *, REFIID);
} IOFireWireSBP2LibLUNInterface;

typedef struct {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    void (*setRefCon)(void *, void *);
    void *(*getRefCon)(void *);
    void (*setCommandFlags)(void *, UInt32);
    void (*setMaxORBPayloadSize)(void *, UInt32);
    void (*setCommandTimeout)(void *, UInt32);
    void (*setCommandGeneration)(void *, UInt32);
    IOReturn (*setCommandBuffersAsRanges)(void *, FWSBP2VirtualRange *, UInt32, UInt32, UInt32, UInt32);
    IOReturn (*releaseCommandBuffers)(void *);
    IOReturn (*setCommandBlock)(void *, void *, UInt32);
    IOReturn (*LSIWorkaroundSetCommandBuffersAsRanges)(void *, FWSBP2VirtualRange *, UInt32, UInt32, UInt32, UInt32);
    IOReturn (*LSIWorkaroundSyncBuffersForOutput)(void *);
    IOReturn (*LSIWorkaroundSyncBuffersForInput)(void *);
} IOFireWireSBP2LibORBInterface;

typedef struct {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    IOReturn (*submitLogin)(void *);
    IOReturn (*submitLogout)(void *);
    void (*setLoginFlags)(void *, UInt32);
    void (*setLoginCallback)(void *, void *, IOFWSBP2LoginCallback);
    void (*setLogoutCallback)(void *, void *, IOFWSBP2LogoutCallback);
    void (*setRefCon)(void *, void *);
    void *(*getRefCon)(void *);
    UInt32 (*getMaxCommandBlockSize)(void *);
    UInt32 (*getLoginID)(void *);
    void (*setMaxPayloadSize)(void *, UInt32);
    void (*setReconnectTime)(void *, UInt32);
    IUnknownVTbl **(*createORB)(void *, REFIID);
    IOReturn (*submitORB)(void *, IOFireWireSBP2LibORBInterface **);
    void (*setUnsolicitedStatusNotify)(void *, void *, IOFWSBP2NotifyCallback);
    void (*setStatusNotify)(void *, void *, IOFWSBP2NotifyCallback);
    void (*setFetchAgentResetCallback)(void *, void *, IOFWSBP2StatusCallback);
    IOReturn (*submitFetchAgentReset)(void *);
    void (*setFetchAgentWriteCallback)(void *, void *, IOFWSBP2FetchAgentWriteCallback);
    IOReturn (*ringDoorbell)(void *);
    IOReturn (*enableUnsolicitedStatus)(void *);
    IOReturn (*setBusyTimeoutRegisterValue)(void *, UInt32);
    IOReturn (*setPassword)(void *, void *, UInt32);
} IOFireWireSBP2LibLoginInterface;

typedef struct {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    IOReturn (*submitORB)(void *);
    void (*setORBCompleteCallback)(void *, void *, IOFWSBP2ORBCompleteCallback);
    void (*setRefCon)(void *, void *);
    void *(*getRefCon)(void *);
    IOReturn (*setCommandFunction)(void *, UInt32);
    IOReturn (*setManageeORB)(void *, void *);
    IOReturn (*setManageeLogin)(void *, void *);
    IOReturn (*setResponseBuffer)(void *, void *, UInt32);
} IOFireWireSBP2LibMgmtORBInterface;

#ifdef __cplusplus
}
#endif
