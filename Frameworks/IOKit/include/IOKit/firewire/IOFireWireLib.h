#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOCFPlugIn.h>
#include <IOKit/firewire/IOFireWireFamilyCommon.h>

#ifdef __cplusplus
extern "C" {
#endif

struct IOFireWireDeviceInterface_t;
typedef struct IOFireWireDeviceInterface_t **IOFireWireLibDeviceRef;
typedef IOFireWireLibDeviceRef IOFireWireLibUnitRef;
typedef IOFireWireLibDeviceRef IOFireWireLibNubRef;
struct IOFireWirePseudoAddressSpaceInterface_t;
typedef struct IOFireWirePseudoAddressSpaceInterface_t **IOFireWireLibPseudoAddressSpaceRef;
struct IOFireWirePhysicalAddressSpaceInterface_t;
typedef struct IOFireWirePhysicalAddressSpaceInterface_t **IOFireWireLibPhysicalAddressSpaceRef;
struct IOFireWireLocalUnitDirectoryInterface_t;
typedef struct IOFireWireLocalUnitDirectoryInterface_t **IOFireWireLibLocalUnitDirectoryRef;
struct IOFireWireConfigDirectoryInterface_t;
typedef struct IOFireWireConfigDirectoryInterface_t **IOFireWireLibConfigDirectoryRef;
struct IOFireWireCommandInterface_t;
typedef struct IOFireWireCommandInterface_t **IOFireWireLibCommandRef;
struct IOFireWireReadCommandInterface_t;
typedef struct IOFireWireReadCommandInterface_t **IOFireWireLibReadCommandRef;
struct IOFireWireReadQuadletCommandInterface_t;
typedef struct IOFireWireReadQuadletCommandInterface_t **IOFireWireLibReadQuadletCommandRef;
struct IOFireWireWriteCommandInterface_t;
typedef struct IOFireWireWriteCommandInterface_t **IOFireWireLibWriteCommandRef;
struct IOFireWireWriteQuadletCommandInterface_t;
typedef struct IOFireWireWriteQuadletCommandInterface_t **IOFireWireLibWriteQuadletCommandRef;
struct IOFireWireCompareSwapCommandInterface_t;
typedef struct IOFireWireCompareSwapCommandInterface_t **IOFireWireLibCompareSwapCommandRef;
struct IOFireWireLibVectorCommandInterface_t;
typedef struct IOFireWireLibVectorCommandInterface_t **IOFireWireLibVectorCommandRef;
struct IOFireWirePHYCommandInterface_t;
typedef struct IOFireWirePHYCommandInterface_t **IOFireWireLibPHYCommandRef;
struct IOFireWireAsyncStreamCommandInterface_t;
typedef struct IOFireWireAsyncStreamCommandInterface_t **IOFireWireLibAsyncStreamCommandRef;
struct IOFireWireCompareSwapCommandInterface_v3_t;
typedef struct IOFireWireCompareSwapCommandInterface_v3_t **IOFireWireLibCompareSwapCommandV3Ref;
struct IOFireWireLibIRMAllocationInterface_t;
typedef struct IOFireWireLibIRMAllocationInterface_t **IOFireWireLibIRMAllocationRef;
struct IOFireWireIsochChannelInterface_t;
typedef struct IOFireWireIsochChannelInterface_t **IOFireWireLibIsochChannelRef;
struct IOFireWireIsochPortInterface_t;
typedef struct IOFireWireIsochPortInterface_t **IOFireWireLibIsochPortRef;
struct IOFireWireRemoteIsochPortInterface_t;
typedef struct IOFireWireRemoteIsochPortInterface_t **IOFireWireLibRemoteIsochPortRef;
struct IOFireWireLocalIsochPortInterface_t;
typedef struct IOFireWireLocalIsochPortInterface_t **IOFireWireLibLocalIsochPortRef;
struct IOFireWireDCLCommandPoolInterface_t;
typedef struct IOFireWireDCLCommandPoolInterface_t **IOFireWireLibDCLCommandPoolRef;
struct IOFireWireNuDCLPoolInterface_t;
typedef struct IOFireWireNuDCLPoolInterface_t **IOFireWireLibNuDCLPoolRef;
struct IOFWAsyncStreamListenerInterface_t;
typedef struct IOFWAsyncStreamListenerInterface_t **IOFWAsyncStreamListenerInterfaceRef;
struct IOFireWireLibPHYPacketListenerInterface_t;
typedef struct IOFireWireLibPHYPacketListenerInterface_t **IOFireWireLibPHYPacketListenerRef;
typedef UInt32 (*IOFireWirePseudoAddressSpaceReadHandler)(IOFireWireLibPseudoAddressSpaceRef, FWClientCommandID, UInt32, UInt32, UInt16, UInt32, UInt32, void *);
typedef void (*IOFireWirePseudoAddressSpaceSkippedPacketHandler)(IOFireWireLibPseudoAddressSpaceRef, FWClientCommandID, UInt32);
typedef UInt32 (*IOFireWirePseudoAddressSpaceWriteHandler)(IOFireWireLibPseudoAddressSpaceRef, FWClientCommandID, UInt32, void *, UInt16, UInt32, UInt32, void *);
typedef void (*IOFireWireBusResetHandler)(IOFireWireLibDeviceRef, FWClientCommandID);
typedef void (*IOFireWireBusResetDoneHandler)(IOFireWireLibDeviceRef, FWClientCommandID);
typedef void (*IOFireWireLibCommandCallback)(void *, IOReturn);
typedef void (*IOFireWireLibPHYPacketCallback)(IOFireWireLibPHYPacketListenerRef, FWClientCommandID, UInt32, UInt32, void *);
typedef void (*IOFireWireLibPHYPacketSkippedCallback)(IOFireWireLibPHYPacketListenerRef, FWClientCommandID, UInt32, void *);
typedef void (*IOFireWireLibIRMAllocationLostNotificationProc)(IOFireWireLibIRMAllocationRef, void *);
typedef UInt32 (*IOFWAsyncStreamListenerHandler)(IOFWAsyncStreamListenerInterfaceRef, FWClientCommandID, UInt32, void *, void *);
typedef void (*IOFWAsyncStreamListenerSkippedPacketHandler)(IOFWAsyncStreamListenerInterfaceRef, FWClientCommandID, UInt32);

struct IOFireWireDeviceInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    Boolean (*InterfaceIsInited)(IOFireWireLibDeviceRef);
    io_object_t (*GetDevice)(IOFireWireLibDeviceRef);
    IOReturn (*Open)(IOFireWireLibDeviceRef);
    IOReturn (*OpenWithSessionRef)(IOFireWireLibDeviceRef, IOFireWireSessionRef);
    void (*Close)(IOFireWireLibDeviceRef);
    const Boolean (*NotificationIsOn)(IOFireWireLibDeviceRef);
    const IOReturn (*AddCallbackDispatcherToRunLoop)(IOFireWireLibDeviceRef, CFRunLoopRef);
    const void (*RemoveCallbackDispatcherFromRunLoop)(IOFireWireLibDeviceRef);
    const Boolean (*TurnOnNotification)(IOFireWireLibDeviceRef);
    void (*TurnOffNotification)(IOFireWireLibDeviceRef);
    const IOFireWireBusResetHandler (*SetBusResetHandler)(IOFireWireLibDeviceRef, IOFireWireBusResetHandler);
    const IOFireWireBusResetDoneHandler (*SetBusResetDoneHandler)(IOFireWireLibDeviceRef, IOFireWireBusResetDoneHandler);
    void (*ClientCommandIsComplete)(IOFireWireLibDeviceRef, FWClientCommandID, IOReturn);
    IOReturn (*Read)(IOFireWireLibDeviceRef, io_object_t, const FWAddress *, void *, UInt32 *, Boolean, UInt32);
    IOReturn (*ReadQuadlet)(IOFireWireLibDeviceRef, io_object_t, const FWAddress *, UInt32 *, Boolean, UInt32);
    IOReturn (*Write)(IOFireWireLibDeviceRef, io_object_t, const FWAddress *, const void *, UInt32 *, Boolean, UInt32);
    IOReturn (*WriteQuadlet)(IOFireWireLibDeviceRef, io_object_t, const FWAddress *, const UInt32, Boolean, UInt32);
    IOReturn (*CompareSwap)(IOFireWireLibDeviceRef, io_object_t, const FWAddress *, UInt32, UInt32, Boolean, UInt32);
    IOFireWireLibCommandRef (*CreateReadCommand)(IOFireWireLibDeviceRef, io_object_t, const FWAddress *, void *, UInt32, IOFireWireLibCommandCallback, Boolean, UInt32, void *, REFIID);
    IOFireWireLibCommandRef (*CreateReadQuadletCommand)(IOFireWireLibDeviceRef, io_object_t, const FWAddress *, UInt32 *, UInt32, IOFireWireLibCommandCallback, Boolean, UInt32, void *, REFIID);
    IOFireWireLibCommandRef (*CreateWriteCommand)(IOFireWireLibDeviceRef, io_object_t, const FWAddress *, void *, UInt32, IOFireWireLibCommandCallback, Boolean, UInt32, void *, REFIID);
    IOFireWireLibCommandRef (*CreateWriteQuadletCommand)(IOFireWireLibDeviceRef, io_object_t, const FWAddress *, UInt32 *, UInt32, IOFireWireLibCommandCallback, Boolean, UInt32, void *, REFIID);
    IOFireWireLibCommandRef (*CreateCompareSwapCommand)(IOFireWireLibDeviceRef, io_object_t, const FWAddress *, UInt32, UInt32, IOFireWireLibCommandCallback, Boolean, UInt32, void *, REFIID);
    IOReturn (*BusReset)(IOFireWireLibDeviceRef);
    IOReturn (*GetCycleTime)(IOFireWireLibDeviceRef, UInt32 *);
    IOReturn (*GetGenerationAndNodeID)(IOFireWireLibDeviceRef, UInt32 *, UInt16 *);
    IOReturn (*GetLocalNodeID)(IOFireWireLibDeviceRef, UInt16 *);
    IOReturn (*GetResetTime)(IOFireWireLibDeviceRef, AbsoluteTime *);
    IOFireWireLibLocalUnitDirectoryRef (*CreateLocalUnitDirectory)(IOFireWireLibDeviceRef, REFIID);
    IOFireWireLibConfigDirectoryRef (*GetConfigDirectory)(IOFireWireLibDeviceRef, REFIID);
    IOFireWireLibConfigDirectoryRef (*CreateConfigDirectoryWithIOObject)(IOFireWireLibDeviceRef, io_object_t, REFIID);
    IOFireWireLibPseudoAddressSpaceRef (*CreatePseudoAddressSpace)(IOFireWireLibDeviceRef, UInt32, void *, UInt32, void *, UInt32, REFIID);
    IOFireWireLibPhysicalAddressSpaceRef (*CreatePhysicalAddressSpace)(IOFireWireLibDeviceRef, UInt32, void *, UInt32, REFIID);
    IOReturn (*FireBugMsg)(IOFireWireLibDeviceRef, const char *);
    IOReturn (*AddIsochCallbackDispatcherToRunLoop)(IOFireWireLibDeviceRef, CFRunLoopRef);
    IOFireWireLibRemoteIsochPortRef (*CreateRemoteIsochPort)(IOFireWireLibDeviceRef, Boolean, REFIID);
    IOFireWireLibLocalIsochPortRef (*CreateLocalIsochPort)(IOFireWireLibDeviceRef, Boolean, DCLCommand *, UInt32, UInt32, UInt32, IOVirtualRange *, UInt32, IOVirtualRange *, UInt32, REFIID);
    IOFireWireLibIsochChannelRef (*CreateIsochChannel)(IOFireWireLibDeviceRef, Boolean, UInt32, IOFWSpeed, REFIID);
    IOFireWireLibDCLCommandPoolRef (*CreateDCLCommandPool)(IOFireWireLibDeviceRef, IOByteCount, REFIID);
    void *(*GetRefCon)(IOFireWireLibDeviceRef);
    void (*SetRefCon)(IOFireWireLibDeviceRef, const void *);
    CFTypeRef (*GetDebugProperty)(IOFireWireLibDeviceRef, void *, CFStringRef, CFTypeID *);
    void (*PrintDCLProgram)(IOFireWireLibDeviceRef, const DCLCommand *, UInt32);
    IOFireWireLibPseudoAddressSpaceRef (*CreateInitialUnitsPseudoAddressSpace)(IOFireWireLibDeviceRef, UInt32, UInt32, void *, UInt32, void *, UInt32, REFIID);
    IOReturn (*AddCallbackDispatcherToRunLoopForMode)(IOFireWireLibDeviceRef, CFRunLoopRef, CFStringRef);
    IOReturn (*AddIsochCallbackDispatcherToRunLoopForMode)(IOFireWireLibDeviceRef, CFRunLoopRef, CFStringRef);
    void (*RemoveIsochCallbackDispatcherFromRunLoop)(IOFireWireLibDeviceRef);
    IOReturn (*Seize)(IOFireWireLibDeviceRef, IOOptionBits, ...);
    IOReturn (*FireLog)(IOFireWireLibDeviceRef, const char *, ...);
    IOReturn (*GetBusCycleTime)(IOFireWireLibDeviceRef, UInt32 *, UInt32 *);
    IOFireWireLibCommandRef (*CreateCompareSwapCommand64)(IOFireWireLibDeviceRef, io_object_t, const FWAddress *, UInt64, UInt64, IOFireWireLibCommandCallback, Boolean, UInt32, void *, REFIID);
    IOReturn (*CompareSwap64)(IOFireWireLibDeviceRef, io_object_t, const FWAddress *, UInt32 *, UInt32 *, UInt32 *, IOByteCount, Boolean, UInt32);
    IOReturn (*GetBusGeneration)(IOFireWireLibDeviceRef, UInt32 *);
    IOReturn (*GetLocalNodeIDWithGeneration)(IOFireWireLibDeviceRef, UInt32, UInt16 *);
    IOReturn (*GetRemoteNodeID)(IOFireWireLibDeviceRef, UInt32, UInt16 *);
    IOReturn (*GetSpeedToNode)(IOFireWireLibDeviceRef, UInt32, IOFWSpeed *);
    IOReturn (*GetSpeedBetweenNodes)(IOFireWireLibDeviceRef, UInt32, UInt16, UInt16, IOFWSpeed *);
    IOReturn (*GetIRMNodeID)(IOFireWireLibDeviceRef, UInt32, UInt16 *);
    IOReturn (*ClipMaxRec2K)(IOFireWireLibDeviceRef, Boolean);
    IOFireWireLibNuDCLPoolRef (*CreateNuDCLPool)(IOFireWireLibDeviceRef, UInt32, REFIID);
    IOFireWireSessionRef (*GetSessionRef)(IOFireWireLibDeviceRef);
    IOFireWireLibLocalIsochPortRef (*CreateLocalIsochPortWithOptions)(IOFireWireLibDeviceRef, Boolean, DCLCommand *, UInt32, UInt32, UInt32, IOVirtualRange *, UInt32, IOVirtualRange *, UInt32, IOFWIsochPortOptions, REFIID);
    IOFireWireLibVectorCommandRef (*CreateVectorCommand)(IOFireWireLibDeviceRef, IOFireWireLibCommandCallback, void *, REFIID);
    IOReturn (*AllocateIRMBandwidthInGeneration)(IOFireWireLibDeviceRef, UInt32, UInt32);
    IOReturn (*ReleaseIRMBandwidthInGeneration)(IOFireWireLibDeviceRef, UInt32, UInt32);
    IOReturn (*AllocateIRMChannelInGeneration)(IOFireWireLibDeviceRef, UInt8, UInt32);
    IOReturn (*ReleaseIRMChannelInGeneration)(IOFireWireLibDeviceRef, UInt8, UInt32);
    IOFireWireLibIRMAllocationRef (*CreateIRMAllocation)(IOFireWireLibDeviceRef, Boolean, IOFireWireLibIRMAllocationLostNotificationProc, void *, REFIID);
    IOFWAsyncStreamListenerInterfaceRef (*CreateAsyncStreamListener)(IOFireWireLibDeviceRef, UInt32, IOFWAsyncStreamListenerHandler, void *, UInt32, REFIID);
    mach_port_t (*GetIsochAsyncPort)(IOFireWireLibDeviceRef);
    IOFireWireLibCommandRef (*CreatePHYCommand)(IOFireWireLibDeviceRef, UInt32, UInt32, IOFireWireLibCommandCallback, Boolean, UInt32, void *, REFIID);
    IOFireWireLibPHYPacketListenerRef (*CreatePHYPacketListener)(IOFireWireLibDeviceRef, UInt32, REFIID);
    IOFireWireLibCommandRef (*CreateAsyncStreamCommand)(IOFireWireLibDeviceRef, UInt32, UInt32, UInt32, void *, UInt32, IOFireWireLibCommandCallback, Boolean, UInt32, void *, REFIID);
    IOReturn (*GetCycleTimeAndUpTime)(IOFireWireLibDeviceRef, UInt32 *, UInt64 *);
};
typedef struct IOFireWireDeviceInterface_t IOFireWireDeviceInterface;
typedef struct IOFireWireDeviceInterface_t IOFireWireUnitInterface;
typedef struct IOFireWireDeviceInterface_t IOFireWireNubInterface;

typedef enum {
    kFWAddressSpaceNoFlags = 0,
    kFWAddressSpaceNoWriteAccess = (1 << 0),
    kFWAddressSpaceNoReadAccess = (1 << 1),
    kFWAddressSpaceAutoWriteReply = (1 << 2),
    kFWAddressSpaceAutoReadReply = (1 << 3),
    kFWAddressSpaceAutoCopyOnWrite = (1 << 4),
    kFWAddressSpaceShareIfExists = (1 << 5),
    kFWAddressSpaceExclusive = (1 << 6)
} FWAddressSpaceFlags;

struct IOFireWirePseudoAddressSpaceInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    const IOFireWirePseudoAddressSpaceWriteHandler (*SetWriteHandler)(IOFireWireLibPseudoAddressSpaceRef, IOFireWirePseudoAddressSpaceWriteHandler);
    const IOFireWirePseudoAddressSpaceReadHandler (*SetReadHandler)(IOFireWireLibPseudoAddressSpaceRef, IOFireWirePseudoAddressSpaceReadHandler);
    const IOFireWirePseudoAddressSpaceSkippedPacketHandler (*SetSkippedPacketHandler)(IOFireWireLibPseudoAddressSpaceRef, IOFireWirePseudoAddressSpaceSkippedPacketHandler);
    Boolean (*NotificationIsOn)(IOFireWireLibPseudoAddressSpaceRef);
    Boolean (*TurnOnNotification)(IOFireWireLibPseudoAddressSpaceRef);
    void (*TurnOffNotification)(IOFireWireLibPseudoAddressSpaceRef);
    void (*ClientCommandIsComplete)(IOFireWireLibPseudoAddressSpaceRef, FWClientCommandID, IOReturn);
    void (*GetFWAddress)(IOFireWireLibPseudoAddressSpaceRef, FWAddress *);
    void *(*GetBuffer)(IOFireWireLibPseudoAddressSpaceRef);
    const UInt32 (*GetBufferSize)(IOFireWireLibPseudoAddressSpaceRef);
    void *(*GetRefCon)(IOFireWireLibPseudoAddressSpaceRef);
};
typedef struct IOFireWirePseudoAddressSpaceInterface_t IOFireWirePseudoAddressSpaceInterface;

struct IOFireWireLibIRMAllocationInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    const void (*setReleaseIRMResourcesOnFree)(IOFireWireLibIRMAllocationRef, Boolean);
    IOReturn (*allocateIsochResources)(IOFireWireLibIRMAllocationRef, UInt8, UInt32);
    IOReturn (*deallocateIsochResources)(IOFireWireLibIRMAllocationRef);
    Boolean (*areIsochResourcesAllocated)(IOFireWireLibIRMAllocationRef, UInt8 *, UInt32 *);
    Boolean (*NotificationIsOn)(IOFireWireLibIRMAllocationRef);
    Boolean (*TurnOnNotification)(IOFireWireLibIRMAllocationRef);
    void (*TurnOffNotification)(IOFireWireLibIRMAllocationRef);
    void (*SetRefCon)(IOFireWireLibIRMAllocationRef, void *);
    void *(*GetRefCon)(IOFireWireLibIRMAllocationRef);
};
typedef struct IOFireWireLibIRMAllocationInterface_t IOFireWireLibIRMAllocationInterface;

struct IOFireWireLocalUnitDirectoryInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    IOReturn (*AddEntry_Ptr)(IOFireWireLibLocalUnitDirectoryRef, int, void *, size_t, CFStringRef);
    IOReturn (*AddEntry_UInt32)(IOFireWireLibLocalUnitDirectoryRef, int, UInt32, CFStringRef);
    IOReturn (*AddEntry_FWAddress)(IOFireWireLibLocalUnitDirectoryRef, int, const FWAddress *, CFStringRef);
    IOReturn (*Publish)(IOFireWireLibLocalUnitDirectoryRef);
    IOReturn (*Unpublish)(IOFireWireLibLocalUnitDirectoryRef);
};
typedef struct IOFireWireLocalUnitDirectoryInterface_t IOFireWireLocalUnitDirectoryInterface;

struct IOFireWirePhysicalAddressSpaceInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    void (*GetPhysicalSegments)(IOFireWireLibPhysicalAddressSpaceRef, UInt32 *, IOByteCount *, IOPhysicalAddress *);
    IOPhysicalAddress (*GetPhysicalSegment)(IOFireWireLibPhysicalAddressSpaceRef, IOByteCount, IOByteCount *);
    IOPhysicalAddress (*GetPhysicalAddress)(IOFireWireLibPhysicalAddressSpaceRef);
    void (*GetFWAddress)(IOFireWireLibPhysicalAddressSpaceRef, FWAddress *);
    void *(*GetBuffer)(IOFireWireLibPhysicalAddressSpaceRef);
    const UInt32 (*GetBufferSize)(IOFireWireLibPhysicalAddressSpaceRef);
};
typedef struct IOFireWirePhysicalAddressSpaceInterface_t IOFireWirePhysicalAddressSpaceInterface;

#define kFireWireCommandUserFlagsMask (0x0000FFFF)
#define kFWUserCommandSubmitWithCopyMaxBufferBytes 32

enum {
    kFWCommandNoFlags = 0,
    kFWCommandInterfaceForceNoCopy = (1 << 0),
    kFWCommandInterfaceForceCopyAlways = (1 << 1),
    kFWCommandInterfaceSyncExecute = (1 << 2),
    kFWCommandInterfaceAbsolute = (1 << 3),
    kFWVectorCommandInterfaceOrdered = (1 << 4),
    kFWCommandInterfaceForceBlockRequest = (1 << 5)
};

enum {
    kFWDontFailOnReset = 0,
    kFWFailOnReset = 1
};

enum {
    kFireWireCommandUseCopy = (1 << 16),
    kFireWireCommandAbsolute = (1 << 17)
};

struct IOFireWireCommandInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    IOReturn (*GetStatus)(IOFireWireLibCommandRef);
    UInt32 (*GetTransferredBytes)(IOFireWireLibCommandRef);
    void (*GetTargetAddress)(IOFireWireLibCommandRef, FWAddress *);
    void (*SetTarget)(IOFireWireLibCommandRef, const FWAddress *);
    void (*SetGeneration)(IOFireWireLibCommandRef, UInt32);
    void (*SetCallback)(IOFireWireLibCommandRef, IOFireWireLibCommandCallback);
    void (*SetRefCon)(IOFireWireLibCommandRef, void *);
    const Boolean (*IsExecuting)(IOFireWireLibCommandRef);
    IOReturn (*Submit)(IOFireWireLibCommandRef);
    IOReturn (*SubmitWithRefconAndCallback)(IOFireWireLibCommandRef, void *, IOFireWireLibCommandCallback);
    IOReturn (*Cancel)(IOFireWireLibCommandRef, IOReturn);
    void (*SetBuffer)(IOFireWireLibCommandRef, UInt32, void *);
    void (*GetBuffer)(IOFireWireLibCommandRef, UInt32 *, void **);
    IOReturn (*SetMaxPacket)(IOFireWireLibCommandRef, IOByteCount);
    void (*SetFlags)(IOFireWireLibCommandRef, UInt32);
    void (*SetTimeoutDuration)(IOFireWireLibCommandRef, UInt32);
    void (*SetMaxRetryCount)(IOFireWireLibCommandRef, UInt32);
    UInt32 (*GetAckCode)(IOFireWireLibCommandRef);
    UInt32 (*GetResponseCode)(IOFireWireLibCommandRef);
    void (*SetMaxPacketSpeed)(IOFireWireLibCommandRef, IOFWSpeed);
    void *(*GetRefCon)(IOFireWireLibCommandRef);
};
typedef struct IOFireWireCommandInterface_t IOFireWireCommandInterface;

struct IOFireWireReadCommandInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    IOReturn (*GetStatus)(IOFireWireLibCommandRef);
    UInt32 (*GetTransferredBytes)(IOFireWireLibCommandRef);
    void (*GetTargetAddress)(IOFireWireLibCommandRef, FWAddress *);
    void (*SetTarget)(IOFireWireLibCommandRef, const FWAddress *);
    void (*SetGeneration)(IOFireWireLibCommandRef, UInt32);
    void (*SetCallback)(IOFireWireLibCommandRef, IOFireWireLibCommandCallback);
    void (*SetRefCon)(IOFireWireLibCommandRef, void *);
    const Boolean (*IsExecuting)(IOFireWireLibCommandRef);
    IOReturn (*Submit)(IOFireWireLibCommandRef);
    IOReturn (*SubmitWithRefconAndCallback)(IOFireWireLibCommandRef, void *, IOFireWireLibCommandCallback);
    IOReturn (*Cancel)(IOFireWireLibCommandRef, IOReturn);
    void (*SetBuffer)(IOFireWireLibCommandRef, UInt32, void *);
    void (*GetBuffer)(IOFireWireLibCommandRef, UInt32 *, void **);
    IOReturn (*SetMaxPacket)(IOFireWireLibCommandRef, IOByteCount);
    void (*SetFlags)(IOFireWireLibCommandRef, UInt32);
    void (*SetTimeoutDuration)(IOFireWireLibCommandRef, UInt32);
    void (*SetMaxRetryCount)(IOFireWireLibCommandRef, UInt32);
    UInt32 (*GetAckCode)(IOFireWireLibCommandRef);
    UInt32 (*GetResponseCode)(IOFireWireLibCommandRef);
    void (*SetMaxPacketSpeed)(IOFireWireLibCommandRef, IOFWSpeed);
    void *(*GetRefCon)(IOFireWireLibCommandRef);
};
typedef struct IOFireWireReadCommandInterface_t IOFireWireReadCommandInterface;

struct IOFireWireWriteCommandInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    IOReturn (*GetStatus)(IOFireWireLibCommandRef);
    UInt32 (*GetTransferredBytes)(IOFireWireLibCommandRef);
    void (*GetTargetAddress)(IOFireWireLibCommandRef, FWAddress *);
    void (*SetTarget)(IOFireWireLibCommandRef, const FWAddress *);
    void (*SetGeneration)(IOFireWireLibCommandRef, UInt32);
    void (*SetCallback)(IOFireWireLibCommandRef, IOFireWireLibCommandCallback);
    void (*SetRefCon)(IOFireWireLibCommandRef, void *);
    const Boolean (*IsExecuting)(IOFireWireLibCommandRef);
    IOReturn (*Submit)(IOFireWireLibCommandRef);
    IOReturn (*SubmitWithRefconAndCallback)(IOFireWireLibCommandRef, void *, IOFireWireLibCommandCallback);
    IOReturn (*Cancel)(IOFireWireLibCommandRef, IOReturn);
    void (*SetBuffer)(IOFireWireLibCommandRef, UInt32, void *);
    void (*GetBuffer)(IOFireWireLibCommandRef, UInt32 *, void **);
    IOReturn (*SetMaxPacket)(IOFireWireLibCommandRef, IOByteCount);
    void (*SetFlags)(IOFireWireLibCommandRef, UInt32);
    void (*SetTimeoutDuration)(IOFireWireLibCommandRef, UInt32);
    void (*SetMaxRetryCount)(IOFireWireLibCommandRef, UInt32);
    UInt32 (*GetAckCode)(IOFireWireLibCommandRef);
    UInt32 (*GetResponseCode)(IOFireWireLibCommandRef);
    void (*SetMaxPacketSpeed)(IOFireWireLibCommandRef, IOFWSpeed);
    void *(*GetRefCon)(IOFireWireLibCommandRef);
};
typedef struct IOFireWireWriteCommandInterface_t IOFireWireWriteCommandInterface;

struct IOFireWireCompareSwapCommandInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    IOReturn (*GetStatus)(IOFireWireLibCommandRef);
    UInt32 (*GetTransferredBytes)(IOFireWireLibCommandRef);
    void (*GetTargetAddress)(IOFireWireLibCommandRef, FWAddress *);
    void (*SetTarget)(IOFireWireLibCommandRef, const FWAddress *);
    void (*SetGeneration)(IOFireWireLibCommandRef, UInt32);
    void (*SetCallback)(IOFireWireLibCommandRef, IOFireWireLibCommandCallback);
    void (*SetRefCon)(IOFireWireLibCommandRef, void *);
    const Boolean (*IsExecuting)(IOFireWireLibCommandRef);
    IOReturn (*Submit)(IOFireWireLibCommandRef);
    IOReturn (*SubmitWithRefconAndCallback)(IOFireWireLibCommandRef, void *, IOFireWireLibCommandCallback);
    IOReturn (*Cancel)(IOFireWireLibCommandRef, IOReturn);
    void (*SetValues)(IOFireWireLibCompareSwapCommandRef, UInt32, UInt32);
    void (*SetValues64)(IOFireWireLibCompareSwapCommandRef, UInt64, UInt64);
    Boolean (*DidLock)(IOFireWireLibCompareSwapCommandRef);
    IOReturn (*Locked)(IOFireWireLibCompareSwapCommandRef, UInt32 *);
    IOReturn (*Locked64)(IOFireWireLibCompareSwapCommandRef, UInt64 *);
    void (*SetFlags)(IOFireWireLibCompareSwapCommandRef, UInt32);
};
typedef struct IOFireWireCompareSwapCommandInterface_t IOFireWireCompareSwapCommandInterface;

struct IOFireWireCompareSwapCommandInterface_v3_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    IOReturn (*GetStatus)(IOFireWireLibCommandRef);
    UInt32 (*GetTransferredBytes)(IOFireWireLibCommandRef);
    void (*GetTargetAddress)(IOFireWireLibCommandRef, FWAddress *);
    void (*SetTarget)(IOFireWireLibCommandRef, const FWAddress *);
    void (*SetGeneration)(IOFireWireLibCommandRef, UInt32);
    void (*SetCallback)(IOFireWireLibCommandRef, IOFireWireLibCommandCallback);
    void (*SetRefCon)(IOFireWireLibCommandRef, void *);
    const Boolean (*IsExecuting)(IOFireWireLibCommandRef);
    IOReturn (*Submit)(IOFireWireLibCommandRef);
    IOReturn (*SubmitWithRefconAndCallback)(IOFireWireLibCommandRef, void *, IOFireWireLibCommandCallback);
    IOReturn (*Cancel)(IOFireWireLibCommandRef, IOReturn);
    void (*SetBuffer)(IOFireWireLibCommandRef, UInt32, void *);
    void (*GetBuffer)(IOFireWireLibCommandRef, UInt32 *, void **);
    IOReturn (*SetMaxPacket)(IOFireWireLibCommandRef, IOByteCount);
    void (*SetFlags)(IOFireWireLibCommandRef, UInt32);
    void (*SetTimeoutDuration)(IOFireWireLibCommandRef, UInt32);
    void (*SetMaxRetryCount)(IOFireWireLibCommandRef, UInt32);
    UInt32 (*GetAckCode)(IOFireWireLibCommandRef);
    UInt32 (*GetResponseCode)(IOFireWireLibCommandRef);
    void (*SetMaxPacketSpeed)(IOFireWireLibCommandRef, IOFWSpeed);
    void *(*GetRefCon)(IOFireWireLibCommandRef);
    void (*SetValues)(IOFireWireLibCompareSwapCommandV3Ref, UInt32, UInt32);
    void (*SetValues64)(IOFireWireLibCompareSwapCommandV3Ref, UInt64, UInt64);
    Boolean (*DidLock)(IOFireWireLibCompareSwapCommandV3Ref);
    IOReturn (*Locked)(IOFireWireLibCompareSwapCommandV3Ref, UInt32 *);
    IOReturn (*Locked64)(IOFireWireLibCompareSwapCommandV3Ref, UInt64 *);
};
typedef struct IOFireWireCompareSwapCommandInterface_v3_t IOFireWireCompareSwapCommandInterface_v3;

struct IOFireWirePHYCommandInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    IOReturn (*GetStatus)(IOFireWireLibCommandRef);
    UInt32 (*GetTransferredBytes)(IOFireWireLibCommandRef);
    void (*GetTargetAddress)(IOFireWireLibCommandRef, FWAddress *);
    void (*SetTarget)(IOFireWireLibCommandRef, const FWAddress *);
    void (*SetGeneration)(IOFireWireLibCommandRef, UInt32);
    void (*SetCallback)(IOFireWireLibCommandRef, IOFireWireLibCommandCallback);
    void (*SetRefCon)(IOFireWireLibCommandRef, void *);
    const Boolean (*IsExecuting)(IOFireWireLibCommandRef);
    IOReturn (*Submit)(IOFireWireLibCommandRef);
    IOReturn (*SubmitWithRefconAndCallback)(IOFireWireLibCommandRef, void *, IOFireWireLibCommandCallback);
    IOReturn (*Cancel)(IOFireWireLibCommandRef, IOReturn);
    void (*SetBuffer)(IOFireWireLibCommandRef, UInt32, void *);
    void (*GetBuffer)(IOFireWireLibCommandRef, UInt32 *, void **);
    IOReturn (*SetMaxPacket)(IOFireWireLibCommandRef, IOByteCount);
    void (*SetFlags)(IOFireWireLibCommandRef, UInt32);
    void (*SetTimeoutDuration)(IOFireWireLibCommandRef, UInt32);
    void (*SetMaxRetryCount)(IOFireWireLibCommandRef, UInt32);
    UInt32 (*GetAckCode)(IOFireWireLibCommandRef);
    UInt32 (*GetResponseCode)(IOFireWireLibCommandRef);
    void (*SetMaxPacketSpeed)(IOFireWireLibCommandRef, IOFWSpeed);
    void *(*GetRefCon)(IOFireWireLibCommandRef);
    void (*SetDataQuads)(IOFireWireLibPHYCommandRef, UInt32, UInt32);
};
typedef struct IOFireWirePHYCommandInterface_t IOFireWirePHYCommandInterface;

struct IOFireWireAsyncStreamCommandInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    IOReturn (*GetStatus)(IOFireWireLibCommandRef);
    UInt32 (*GetTransferredBytes)(IOFireWireLibCommandRef);
    void (*GetTargetAddress)(IOFireWireLibCommandRef, FWAddress *);
    void (*SetTarget)(IOFireWireLibCommandRef, const FWAddress *);
    void (*SetGeneration)(IOFireWireLibCommandRef, UInt32);
    void (*SetCallback)(IOFireWireLibCommandRef, IOFireWireLibCommandCallback);
    void (*SetRefCon)(IOFireWireLibCommandRef, void *);
    const Boolean (*IsExecuting)(IOFireWireLibCommandRef);
    IOReturn (*Submit)(IOFireWireLibCommandRef);
    IOReturn (*SubmitWithRefconAndCallback)(IOFireWireLibCommandRef, void *, IOFireWireLibCommandCallback);
    IOReturn (*Cancel)(IOFireWireLibCommandRef, IOReturn);
    void (*SetBuffer)(IOFireWireLibCommandRef, UInt32, void *);
    void (*GetBuffer)(IOFireWireLibCommandRef, UInt32 *, void **);
    IOReturn (*SetMaxPacket)(IOFireWireLibCommandRef, IOByteCount);
    void (*SetFlags)(IOFireWireLibCommandRef, UInt32);
    void (*SetTimeoutDuration)(IOFireWireLibCommandRef, UInt32);
    void (*SetMaxRetryCount)(IOFireWireLibCommandRef, UInt32);
    UInt32 (*GetAckCode)(IOFireWireLibCommandRef);
    UInt32 (*GetResponseCode)(IOFireWireLibCommandRef);
    void (*SetMaxPacketSpeed)(IOFireWireLibCommandRef, IOFWSpeed);
    void *(*GetRefCon)(IOFireWireLibCommandRef);
    void (*SetChannel)(IOFireWireLibAsyncStreamCommandRef, UInt32);
    void (*SetSyncBits)(IOFireWireLibAsyncStreamCommandRef, UInt16);
    void (*SetTagBits)(IOFireWireLibAsyncStreamCommandRef, UInt16);
};
typedef struct IOFireWireAsyncStreamCommandInterface_t IOFireWireAsyncStreamCommandInterface;

struct IOFireWireReadQuadletCommandInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    IOReturn (*GetStatus)(IOFireWireLibCommandRef);
    UInt32 (*GetTransferredBytes)(IOFireWireLibCommandRef);
    void (*GetTargetAddress)(IOFireWireLibCommandRef, FWAddress *);
    void (*SetTarget)(IOFireWireLibCommandRef, const FWAddress *);
    void (*SetGeneration)(IOFireWireLibCommandRef, UInt32);
    void (*SetCallback)(IOFireWireLibCommandRef, IOFireWireLibCommandCallback);
    void (*SetRefCon)(IOFireWireLibCommandRef, void *);
    const Boolean (*IsExecuting)(IOFireWireLibCommandRef);
    IOReturn (*Submit)(IOFireWireLibCommandRef);
    IOReturn (*SubmitWithRefconAndCallback)(IOFireWireLibCommandRef, void *, IOFireWireLibCommandCallback);
    IOReturn (*Cancel)(IOFireWireLibCommandRef, IOReturn);
    void (*SetQuads)(IOFireWireLibReadQuadletCommandRef, UInt32 *, UInt32);
};
typedef struct IOFireWireReadQuadletCommandInterface_t IOFireWireReadQuadletCommandInterface;

struct IOFireWireWriteQuadletCommandInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    IOReturn (*GetStatus)(IOFireWireLibCommandRef);
    UInt32 (*GetTransferredBytes)(IOFireWireLibCommandRef);
    void (*GetTargetAddress)(IOFireWireLibCommandRef, FWAddress *);
    void (*SetTarget)(IOFireWireLibCommandRef, const FWAddress *);
    void (*SetGeneration)(IOFireWireLibCommandRef, UInt32);
    void (*SetCallback)(IOFireWireLibCommandRef, IOFireWireLibCommandCallback);
    void (*SetRefCon)(IOFireWireLibCommandRef, void *);
    const Boolean (*IsExecuting)(IOFireWireLibCommandRef);
    IOReturn (*Submit)(IOFireWireLibCommandRef);
    IOReturn (*SubmitWithRefconAndCallback)(IOFireWireLibCommandRef, void *, IOFireWireLibCommandCallback);
    IOReturn (*Cancel)(IOFireWireLibCommandRef, IOReturn);
    void (*SetQuads)(IOFireWireLibWriteQuadletCommandRef, UInt32 *, UInt32);
};
typedef struct IOFireWireWriteQuadletCommandInterface_t IOFireWireWriteQuadletCommandInterface;

struct IOFireWireConfigDirectoryInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    IOReturn (*Update)(IOFireWireLibConfigDirectoryRef, UInt32);
    IOReturn (*GetKeyType)(IOFireWireLibConfigDirectoryRef, int, IOConfigKeyType *);
    IOReturn (*GetKeyValue_UInt32)(IOFireWireLibConfigDirectoryRef, int, UInt32 *, CFStringRef *);
    IOReturn (*GetKeyValue_Data)(IOFireWireLibConfigDirectoryRef, int, CFDataRef *, CFStringRef *);
    IOReturn (*GetKeyValue_ConfigDirectory)(IOFireWireLibConfigDirectoryRef, int, IOFireWireLibConfigDirectoryRef *, REFIID, CFStringRef *);
    IOReturn (*GetKeyOffset_FWAddress)(IOFireWireLibConfigDirectoryRef, int, FWAddress *, CFStringRef *);
    IOReturn (*GetIndexType)(IOFireWireLibConfigDirectoryRef, int, IOConfigKeyType *);
    IOReturn (*GetIndexKey)(IOFireWireLibConfigDirectoryRef, int, int *);
    IOReturn (*GetIndexValue_UInt32)(IOFireWireLibConfigDirectoryRef, int, UInt32 *);
    IOReturn (*GetIndexValue_Data)(IOFireWireLibConfigDirectoryRef, int, CFDataRef *);
    IOReturn (*GetIndexValue_String)(IOFireWireLibConfigDirectoryRef, int, CFStringRef *);
    IOReturn (*GetIndexValue_ConfigDirectory)(IOFireWireLibConfigDirectoryRef, int, IOFireWireLibConfigDirectoryRef *, REFIID);
    IOReturn (*GetIndexOffset_FWAddress)(IOFireWireLibConfigDirectoryRef, int, FWAddress *);
    IOReturn (*GetIndexOffset_UInt32)(IOFireWireLibConfigDirectoryRef, int, UInt32 *);
    IOReturn (*GetIndexEntry)(IOFireWireLibConfigDirectoryRef, int, UInt32 *);
    IOReturn (*GetSubdirectories)(IOFireWireLibConfigDirectoryRef, io_iterator_t *);
    IOReturn (*GetKeySubdirectories)(IOFireWireLibConfigDirectoryRef, int, io_iterator_t *);
    IOReturn (*GetType)(IOFireWireLibConfigDirectoryRef, int *);
    IOReturn (*GetNumEntries)(IOFireWireLibConfigDirectoryRef, int *);
};
typedef struct IOFireWireConfigDirectoryInterface_t IOFireWireConfigDirectoryInterface;

struct IOFireWireLibVectorCommandInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt32 version;
    UInt32 revision;
    IOReturn (*Submit)(IOFireWireLibVectorCommandRef);
    IOReturn (*SubmitWithRefconAndCallback)(IOFireWireLibVectorCommandRef, void *, IOFireWireLibCommandCallback);
    Boolean (*IsExecuting)(IOFireWireLibVectorCommandRef);
    void (*SetCallback)(IOFireWireLibVectorCommandRef, IOFireWireLibCommandCallback);
    void (*SetRefCon)(IOFireWireLibVectorCommandRef, void *);
    void *(*GetRefCon)(IOFireWireLibVectorCommandRef);
    void (*SetFlags)(IOFireWireLibVectorCommandRef, UInt32);
    UInt32 (*GetFlags)(IOFireWireLibVectorCommandRef);
    IOReturn (*EnsureCapacity)(IOFireWireLibVectorCommandRef, UInt32);
    void (*AddCommand)(IOFireWireLibVectorCommandRef, IOFireWireLibCommandRef);
    void (*RemoveCommand)(IOFireWireLibVectorCommandRef, IOFireWireLibCommandRef);
    void (*InsertCommandAtIndex)(IOFireWireLibVectorCommandRef, IOFireWireLibCommandRef, UInt32);
    IOFireWireLibCommandRef (*GetCommandAtIndex)(IOFireWireLibVectorCommandRef, UInt32);
    UInt32 (*GetIndexOfCommand)(IOFireWireLibVectorCommandRef, IOFireWireLibCommandRef);
    void (*RemoveCommandAtIndex)(IOFireWireLibVectorCommandRef, UInt32);
    void (*RemoveAllCommands)(IOFireWireLibVectorCommandRef);
    UInt32 (*GetCommandCount)(IOFireWireLibVectorCommandRef);
};
typedef struct IOFireWireLibVectorCommandInterface_t IOFireWireLibVectorCommandInterface;

struct IOFireWireLibPHYPacketListenerInterface_t {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    void (*SetListenerCallback)(IOFireWireLibPHYPacketListenerRef, IOFireWireLibPHYPacketCallback);
    void (*SetSkippedPacketCallback)(IOFireWireLibPHYPacketListenerRef, IOFireWireLibPHYPacketSkippedCallback);
    Boolean (*NotificationIsOn)(IOFireWireLibPHYPacketListenerRef);
    IOReturn (*TurnOnNotification)(IOFireWireLibPHYPacketListenerRef);
    void (*TurnOffNotification)(IOFireWireLibPHYPacketListenerRef);
    void (*ClientCommandIsComplete)(IOFireWireLibPHYPacketListenerRef, FWClientCommandID);
    void (*SetRefCon)(IOFireWireLibPHYPacketListenerRef, void *);
    void *(*GetRefCon)(IOFireWireLibPHYPacketListenerRef);
    void (*SetFlags)(IOFireWireLibPHYPacketListenerRef, UInt32);
    UInt32 (*GetFlags)(IOFireWireLibPHYPacketListenerRef);
};
typedef struct IOFireWireLibPHYPacketListenerInterface_t IOFireWireLibPHYPacketListenerInterface;

#ifdef __cplusplus
}
#endif
