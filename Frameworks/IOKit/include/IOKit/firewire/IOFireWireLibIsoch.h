#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOCFPlugIn.h>
#include <IOKit/firewire/IOFireWireFamilyCommon.h>
#include <IOKit/firewire/IOFireWireLib.h>

typedef void (*IOFireWireIsochChannelForceStopHandler)(IOFireWireLibIsochChannelRef, UInt32);
typedef IOReturn (*IOFireWireLibIsochPortCallback)(IOFireWireLibIsochPortRef);
typedef IOReturn (*IOFireWireLibIsochPortAllocateCallback)(IOFireWireLibIsochPortRef, IOFWSpeed, UInt32);
typedef IOReturn (*IOFireWireLibIsochPortGetSupportedCallback)(IOFireWireLibIsochPortRef, IOFWSpeed *, UInt64 *);
typedef IOReturn (*IOFireWireLibIsochPortFinalizeCallback)(void *);

#ifdef __cplusplus
extern "C" {
#endif

struct IOFireWireIsochPortInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 revision;
    UInt32 version;
    IOReturn (*GetSupported)(IOFireWireLibIsochPortRef, IOFWSpeed *, UInt64 *);
    IOReturn (*AllocatePort)(IOFireWireLibIsochPortRef, IOFWSpeed, UInt32);
    IOReturn (*ReleasePort)(IOFireWireLibIsochPortRef);
    IOReturn (*Start)(IOFireWireLibIsochPortRef);
    IOReturn (*Stop)(IOFireWireLibIsochPortRef);
    void (*SetRefCon)(IOFireWireLibIsochPortRef, void *);
    void *(*GetRefCon)(IOFireWireLibIsochPortRef);
};
typedef struct IOFireWireIsochPortInterface_t IOFireWireIsochPortInterface;

struct IOFireWireRemoteIsochPortInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 revision;
    UInt32 version;
    IOReturn (*GetSupported)(IOFireWireLibIsochPortRef, IOFWSpeed *, UInt64 *);
    IOReturn (*AllocatePort)(IOFireWireLibIsochPortRef, IOFWSpeed, UInt32);
    IOReturn (*ReleasePort)(IOFireWireLibIsochPortRef);
    IOReturn (*Start)(IOFireWireLibIsochPortRef);
    IOReturn (*Stop)(IOFireWireLibIsochPortRef);
    void (*SetRefCon)(IOFireWireLibIsochPortRef, void *);
    void *(*GetRefCon)(IOFireWireLibIsochPortRef);
    IOFireWireLibIsochPortGetSupportedCallback (*SetGetSupportedHandler)(IOFireWireLibRemoteIsochPortRef, IOFireWireLibIsochPortGetSupportedCallback);
    IOFireWireLibIsochPortAllocateCallback (*SetAllocatePortHandler)(IOFireWireLibRemoteIsochPortRef, IOFireWireLibIsochPortAllocateCallback);
    IOFireWireLibIsochPortCallback (*SetReleasePortHandler)(IOFireWireLibRemoteIsochPortRef, IOFireWireLibIsochPortCallback);
    IOFireWireLibIsochPortCallback (*SetStartHandler)(IOFireWireLibRemoteIsochPortRef, IOFireWireLibIsochPortCallback);
    IOFireWireLibIsochPortCallback (*SetStopHandler)(IOFireWireLibRemoteIsochPortRef, IOFireWireLibIsochPortCallback);
};
typedef struct IOFireWireRemoteIsochPortInterface_t IOFireWireRemoteIsochPortInterface;

struct IOFireWireLocalIsochPortInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 revision;
    UInt32 version;
    IOReturn (*GetSupported)(IOFireWireLibIsochPortRef, IOFWSpeed *, UInt64 *);
    IOReturn (*AllocatePort)(IOFireWireLibIsochPortRef, IOFWSpeed, UInt32);
    IOReturn (*ReleasePort)(IOFireWireLibIsochPortRef);
    IOReturn (*Start)(IOFireWireLibIsochPortRef);
    IOReturn (*Stop)(IOFireWireLibIsochPortRef);
    void (*SetRefCon)(IOFireWireLibIsochPortRef, void *);
    void *(*GetRefCon)(IOFireWireLibIsochPortRef);
    IOReturn (*ModifyJumpDCL)(IOFireWireLibLocalIsochPortRef, DCLJump *, DCLLabel *);
    void (*PrintDCLProgram)(IOFireWireLibLocalIsochPortRef, const DCLCommand *, UInt32);
    IOReturn (*ModifyTransferPacketDCLSize)(IOFireWireLibLocalIsochPortRef, DCLTransferPacket *, IOByteCount);
    IOReturn (*ModifyTransferPacketDCLBuffer)(IOFireWireLibLocalIsochPortRef, DCLTransferPacket *, void *);
    IOReturn (*ModifyTransferPacketDCL)(IOFireWireLibLocalIsochPortRef, DCLTransferPacket *, void *, IOByteCount);
    IOReturn (*SetFinalizeCallback)(IOFireWireLibLocalIsochPortRef, IOFireWireLibIsochPortFinalizeCallback);
    IOReturn (*SetResourceUsageFlags)(IOFireWireLibLocalIsochPortRef, IOFWIsochResourceFlags);
    IOReturn (*Notify)(IOFireWireLibLocalIsochPortRef, IOFWDCLNotificationType, void **, UInt32);
};
typedef struct IOFireWireLocalIsochPortInterface_t IOFireWireLocalIsochPortInterface;

struct IOFireWireIsochChannelInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 revision;
    UInt32 version;
    IOReturn (*SetTalker)(IOFireWireLibIsochChannelRef, IOFireWireLibIsochPortRef);
    IOReturn (*AddListener)(IOFireWireLibIsochChannelRef, IOFireWireLibIsochPortRef);
    IOReturn (*AllocateChannel)(IOFireWireLibIsochChannelRef);
    IOReturn (*ReleaseChannel)(IOFireWireLibIsochChannelRef);
    IOReturn (*Start)(IOFireWireLibIsochChannelRef);
    IOReturn (*Stop)(IOFireWireLibIsochChannelRef);
    IOFireWireIsochChannelForceStopHandler (*SetChannelForceStopHandler)(IOFireWireLibIsochChannelRef, IOFireWireIsochChannelForceStopHandler);
    void (*SetRefCon)(IOFireWireLibIsochChannelRef, void *);
    void *(*GetRefCon)(IOFireWireLibIsochChannelRef);
    Boolean (*NotificationIsOn)(IOFireWireLibIsochChannelRef);
    Boolean (*TurnOnNotification)(IOFireWireLibIsochChannelRef);
    void (*TurnOffNotification)(IOFireWireLibIsochChannelRef);
    void (*ClientCommandIsComplete)(IOFireWireLibIsochChannelRef, FWClientCommandID, IOReturn);
};
typedef struct IOFireWireIsochChannelInterface_t IOFireWireIsochChannelInterface;

struct IOFireWireDCLCommandPoolInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 revision;
    UInt32 version;
    DCLCommand *(*Allocate)(IOFireWireLibDCLCommandPoolRef, IOByteCount);
    IOReturn (*AllocateWithOpcode)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, DCLCommand **, UInt32, ...);
    DCLCommand *(*AllocateTransferPacketDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, UInt32, void *, IOByteCount);
    DCLCommand *(*AllocateTransferBufferDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, UInt32, void *, IOByteCount, IOByteCount, UInt32);
    DCLCommand *(*AllocateSendPacketStartDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, void *, IOByteCount);
    DCLCommand *(*AllocateSendPacketWithHeaderStartDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, void *, IOByteCount);
    DCLCommand *(*AllocateSendBufferDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, void *, IOByteCount, IOByteCount, UInt32);
    DCLCommand *(*AllocateSendPacketDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, void *, IOByteCount);
    DCLCommand *(*AllocateReceivePacketStartDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, void *, IOByteCount);
    DCLCommand *(*AllocateReceivePacketDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, void *, IOByteCount);
    DCLCommand *(*AllocateReceiveBufferDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, void *, IOByteCount, IOByteCount, UInt32);
    DCLCommand *(*AllocateCallProcDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, DCLCallCommandProc *, DCLCallProcDataType);
    DCLCommand *(*AllocateLabelDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *);
    DCLCommand *(*AllocateJumpDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, DCLLabel *);
    DCLCommand *(*AllocateSetTagSyncBitsDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, UInt16, UInt16);
    DCLCommand *(*AllocateUpdateDCLListDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, DCLCommand **, UInt32);
    DCLCommand *(*AllocatePtrTimeStampDCL)(IOFireWireLibDCLCommandPoolRef, DCLCommand *, UInt32 *);
    void (*Free)(IOFireWireLibDCLCommandPoolRef, DCLCommand *);
    IOByteCount (*GetSize)(IOFireWireLibDCLCommandPoolRef);
    Boolean (*SetSize)(IOFireWireLibDCLCommandPoolRef, IOByteCount);
    IOByteCount (*GetBytesRemaining)(IOFireWireLibDCLCommandPoolRef);
};
typedef struct IOFireWireDCLCommandPoolInterface_t IOFireWireDCLCommandPoolInterface;

struct IOFireWireNuDCLPoolInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 revision;
    UInt32 version;
    DCLCommand *(*GetProgram)(IOFireWireLibNuDCLPoolRef);
    CFArrayRef (*GetDCLs)(IOFireWireLibNuDCLPoolRef);
    void (*PrintProgram)(IOFireWireLibNuDCLPoolRef);
    void (*PrintDCL)(NuDCLRef);
    void (*SetCurrentTagAndSync)(IOFireWireLibNuDCLPoolRef, UInt8, UInt8);
    NuDCLSendPacketRef (*AllocateSendPacket)(IOFireWireLibNuDCLPoolRef, CFMutableSetRef, UInt32, IOVirtualRange *);
    NuDCLSendPacketRef (*AllocateSendPacket_v)(IOFireWireLibNuDCLPoolRef, CFMutableSetRef, IOVirtualRange *, ...);
    NuDCLSkipCycleRef (*AllocateSkipCycle)(IOFireWireLibNuDCLPoolRef);
    NuDCLReceivePacketRef (*AllocateReceivePacket)(IOFireWireLibNuDCLPoolRef, CFMutableSetRef, UInt8, UInt32, IOVirtualRange *);
    NuDCLReceivePacketRef (*AllocateReceivePacket_v)(IOFireWireLibNuDCLPoolRef, CFMutableSetRef, UInt8, IOVirtualRange *, ...);
    NuDCLRef (*FindDCLNextDCL)(IOFireWireLibNuDCLPoolRef, NuDCLRef);
    IOReturn (*SetDCLBranch)(NuDCLRef, NuDCLRef);
    NuDCLRef (*GetDCLBranch)(NuDCLRef);
    IOReturn (*SetDCLTimeStampPtr)(NuDCLRef, UInt32 *);
    UInt32 *(*GetDCLTimeStampPtr)(NuDCLRef);
    IOReturn (*SetDCLStatusPtr)(NuDCLRef, UInt32 *);
    UInt32 *(*GetDCLStatusPtr)(NuDCLRef);
    IOReturn (*AppendDCLRanges)(NuDCLRef, UInt32, IOVirtualRange *);
    IOReturn (*SetDCLRanges)(NuDCLRef, UInt32, IOVirtualRange *);
    IOReturn (*SetDCLRanges_v)(NuDCLRef, IOVirtualRange *, ...);
    UInt32 (*GetDCLRanges)(NuDCLRef, UInt32, IOVirtualRange *);
    UInt32 (*CountDCLRanges)(NuDCLRef);
    IOReturn (*GetDCLSpan)(NuDCLRef, IOVirtualRange *);
    IOByteCount (*GetDCLSize)(NuDCLRef);
    IOReturn (*SetDCLCallback)(NuDCLRef, NuDCLCallback);
    NuDCLCallback (*GetDCLCallback)(NuDCLRef);
    IOReturn (*SetDCLUserHeaderPtr)(NuDCLRef, UInt32 *, UInt32 *);
    UInt32 *(*GetDCLUserHeaderPtr)(NuDCLRef);
    UInt32 *(*GetUserHeaderMaskPtr)(NuDCLRef);
    void (*SetDCLRefcon)(NuDCLRef, void *);
    void *(*GetDCLRefcon)(NuDCLRef);
    IOReturn (*AppendDCLUpdateList)(NuDCLRef, NuDCLRef);
    IOReturn (*SetDCLUpdateList)(NuDCLRef, CFSetRef);
    CFSetRef (*CopyDCLUpdateList)(NuDCLRef);
    IOReturn (*RemoveDCLUpdateList)(NuDCLRef);
    IOReturn (*SetDCLWaitControl)(NuDCLRef, Boolean);
    void (*SetDCLFlags)(NuDCLRef, UInt32);
    UInt32 (*GetDCLFlags)(NuDCLRef);
    IOReturn (*SetDCLSkipBranch)(NuDCLRef, NuDCLRef);
    NuDCLRef (*GetDCLSkipBranch)(NuDCLRef);
    IOReturn (*SetDCLSkipCallback)(NuDCLRef, NuDCLCallback);
    NuDCLCallback (*GetDCLSkipCallback)(NuDCLRef);
    IOReturn (*SetDCLSkipRefcon)(NuDCLRef, void *);
    void *(*GetDCLSkipRefcon)(NuDCLRef);
    IOReturn (*SetDCLSyncBits)(NuDCLRef, UInt8);
    UInt8 (*GetDCLSyncBits)(NuDCLRef);
    IOReturn (*SetDCLTagBits)(NuDCLRef, UInt8);
    UInt8 (*GetDCLTagBits)(NuDCLRef);
};
typedef struct IOFireWireNuDCLPoolInterface_t IOFireWireNuDCLPoolInterface;

struct IOFWAsyncStreamListenerInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    const IOFWAsyncStreamListenerHandler (*SetListenerHandler)(IOFWAsyncStreamListenerInterfaceRef, IOFWAsyncStreamListenerHandler);
    const IOFWAsyncStreamListenerSkippedPacketHandler (*SetSkippedPacketHandler)(IOFWAsyncStreamListenerInterfaceRef, IOFWAsyncStreamListenerSkippedPacketHandler);
    Boolean (*NotificationIsOn)(IOFWAsyncStreamListenerInterfaceRef);
    Boolean (*TurnOnNotification)(IOFWAsyncStreamListenerInterfaceRef);
    void (*TurnOffNotification)(IOFWAsyncStreamListenerInterfaceRef);
    void (*ClientCommandIsComplete)(IOFWAsyncStreamListenerInterfaceRef, FWClientCommandID, IOReturn);
    void *(*GetRefCon)(IOFWAsyncStreamListenerInterfaceRef);
    void (*SetFlags)(IOFWAsyncStreamListenerInterfaceRef, UInt32);
    UInt32 (*GetFlags)(IOFWAsyncStreamListenerInterfaceRef);
    UInt32 (*GetOverrunCounter)(IOFWAsyncStreamListenerInterfaceRef);
};
typedef struct IOFWAsyncStreamListenerInterface_t IOFWAsyncStreamListenerInterface;

#ifdef __cplusplus
}
#endif
