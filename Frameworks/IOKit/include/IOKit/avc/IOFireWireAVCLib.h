#pragma once
#include <os/availability.h>
#include <IOKit/IOCFPlugIn.h>
#include <IOKit/firewire/IOFireWireFamilyCommon.h>
#include <IOKit/avc/IOFireWireAVCConsts.h>

typedef void (*IOFWAVCMessageCallback)(void *, UInt32, void *);
typedef IOReturn (*IOFWAVCRequestCallback)(void *, UInt32, UInt16, const UInt8 *, UInt32, UInt8 *, UInt32 *);
typedef void (*IOFWAVCPCRCallback)(void *, UInt32, UInt16, UInt32, UInt32, UInt32);
typedef IOReturn (*IOFWAVCCommandHandlerCallback)(void *, UInt32, UInt16, IOFWSpeed, const UInt8 *, UInt32);
typedef IOReturn (*IOFWAVCSubunitPlugHandlerCallback)(void *, UInt32, IOFWAVCPlugTypes, UInt32, IOFWAVCSubunitPlugMessages, UInt32);

#ifdef __cplusplus
extern "C" {
#endif

struct _IOFireWireAVCLibProtocolInterface;
typedef struct _IOFireWireAVCLibProtocolInterface IOFireWireAVCLibProtocolInterface;

struct _IOFireWireAVCLibAsynchronousCommand {
    IOFWAVCAsyncCommandState cmdState;
    void *pRefCon;
    UInt8 *pCommandBuf;
    UInt32 cmdLen;
    UInt8 *pInterimResponseBuf;
    UInt32 interimResponseLen;
    UInt8 *pFinalResponseBuf;
    UInt32 finalResponseLen;
};
typedef struct _IOFireWireAVCLibAsynchronousCommand IOFireWireAVCLibAsynchronousCommand;
typedef void (*IOFireWireAVCLibAsynchronousCommandCallback)(void *, IOFireWireAVCLibAsynchronousCommand *);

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
    void (*setMessageCallback)(void *, void *, IOFWAVCMessageCallback);
    IOReturn (*AVCCommand)(void *, const UInt8 *, UInt32, UInt8 *, UInt32 *);
    IOReturn (*AVCCommandInGeneration)(void *, UInt32, const UInt8 *, UInt32, UInt8 *, UInt32 *);
    void *(*getAncestorInterface)(void *, char *, REFIID, REFIID);
    void *(*getProtocolInterface)(void *, REFIID, REFIID);
    IOReturn (*getAsyncConnectionPlugCounts)(void *, UInt8 *, UInt8 *);
    IUnknownVTbl **(*createConsumerPlug)(void *, UInt8, REFIID);
    IOReturn (*updateAVCCommandTimeout)(void *);
    IOReturn (*makeP2PInputConnection)(void *, UInt32, UInt32);
    IOReturn (*breakP2PInputConnection)(void *, UInt32);
    IOReturn (*makeP2POutputConnection)(void *, UInt32, UInt32, IOFWSpeed);
    IOReturn (*breakP2POutputConnection)(void *, UInt32);
    IOReturn (*createAVCAsynchronousCommand)(void *, const UInt8 *, UInt32, IOFireWireAVCLibAsynchronousCommandCallback, void *, IOFireWireAVCLibAsynchronousCommand **);
    IOReturn (*AVCAsynchronousCommandSubmit)(void *, IOFireWireAVCLibAsynchronousCommand *);
    IOReturn (*AVCAsynchronousCommandReinit)(void *, IOFireWireAVCLibAsynchronousCommand *);
    IOReturn (*AVCAsynchronousCommandCancel)(void *, IOFireWireAVCLibAsynchronousCommand *);
    IOReturn (*AVCAsynchronousCommandRelease)(void *, IOFireWireAVCLibAsynchronousCommand *);
    IOReturn (*AVCAsynchronousCommandReinitWithCommandBytes)(void *, IOFireWireAVCLibAsynchronousCommand *, const UInt8 *, UInt32);
} IOFireWireAVCLibUnitInterface;

struct _IOFireWireAVCLibProtocolInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    IOReturn (*addCallbackDispatcherToRunLoop)(void *, CFRunLoopRef);
    void (*removeCallbackDispatcherFromRunLoop)(void *);
    void (*setMessageCallback)(void *, void *, IOFWAVCMessageCallback);
    IOReturn (*setAVCRequestCallback)(void *, UInt32, UInt32, void *, IOFWAVCRequestCallback);
    IOReturn (*allocateInputPlug)(void *, void *, IOFWAVCPCRCallback, UInt32 *);
    void (*freeInputPlug)(void *, UInt32);
    UInt32 (*readInputPlug)(void *, UInt32);
    IOReturn (*updateInputPlug)(void *, UInt32, UInt32, UInt32);
    IOReturn (*allocateOutputPlug)(void *, void *, IOFWAVCPCRCallback, UInt32 *);
    void (*freeOutputPlug)(void *, UInt32);
    UInt32 (*readOutputPlug)(void *, UInt32);
    IOReturn (*updateOutputPlug)(void *, UInt32, UInt32, UInt32);
    UInt32 (*readOutputMasterPlug)(void *);
    IOReturn (*updateOutputMasterPlug)(void *, UInt32, UInt32);
    UInt32 (*readInputMasterPlug)(void *);
    IOReturn (*updateInputMasterPlug)(void *, UInt32, UInt32);
    IOReturn (*publishAVCUnitDirectory)(void *);
    IOReturn (*installAVCCommandHandler)(void *, UInt32, UInt32, void *, IOFWAVCCommandHandlerCallback);
    IOReturn (*sendAVCResponse)(void *, UInt32, UInt16, const char *, UInt32);
    IOReturn (*addSubunit)(void *, UInt32, UInt32, UInt32, void *, IOFWAVCSubunitPlugHandlerCallback, UInt32 *);
    IOReturn (*setSubunitPlugSignalFormat)(void *, UInt32, IOFWAVCPlugTypes, UInt32, UInt32);
    IOReturn (*getSubunitPlugSignalFormat)(void *, UInt32, IOFWAVCPlugTypes, UInt32, UInt32 *);
    IOReturn (*connectTargetPlugs)(void *, UInt32, IOFWAVCPlugTypes, UInt32 *, UInt32, IOFWAVCPlugTypes, UInt32 *, bool, bool);
    IOReturn (*disconnectTargetPlugs)(void *, UInt32, IOFWAVCPlugTypes, UInt32, UInt32, IOFWAVCPlugTypes, UInt32);
    IOReturn (*getTargetPlugConnection)(void *, UInt32, IOFWAVCPlugTypes, UInt32, UInt32 *, IOFWAVCPlugTypes *, UInt32 *, bool *, bool *);
};
typedef struct _IOFireWireAVCLibProtocolInterface IOFireWireAVCLibProtocolInterface;
typedef void (*IOFireWireAVCPortStateHandler)(void *, UInt32);
typedef void (*IOFireWireAVCFrameStatusHandler)(void *, UInt32, UInt32);

typedef struct {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    void (*setSubunit)(void *, UInt8);
    void (*setRemotePlug)(void *, UInt8);
    IOReturn (*connectToRemotePlug)(void *);
    IOReturn (*disconnectFromRemotePlug)(void *);
    void (*setFrameStatusHandler)(void *, void *, IOFireWireAVCFrameStatusHandler);
    void (*frameProcessed)(void *, UInt32);
    void (*setMaxPayloadSize)(void *, UInt32);
    IOReturn (*setSegmentSize)(void *, UInt32);
    UInt32 (*getSegmentSize)(void *);
    char *(*getSegmentBuffer)(void *);
    void (*setPortStateHandler)(void *, void *, IOFireWireAVCPortStateHandler);
    void (*setPortFlags)(void *, UInt32);
    void (*clearPortFlags)(void *, UInt32);
    UInt32 (*getPortFlags)(void *);
} IOFireWireAVCLibConsumerInterface;

#ifdef __cplusplus
}
#endif
