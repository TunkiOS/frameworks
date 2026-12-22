/// Apple event processing and user interaction requests for applications.
#ifndef __AEINTERACTION__
#define __AEINTERACTION__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Notification.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/CarbonEvents.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The callback signature for AE idle.
typedef Boolean (*AEIdleProcPtr)(EventRecord *theEvent, SInt32 *sleepTime, RgnHandle *mouseRgn);

/// The callback signature for AE filter.
typedef Boolean (*AEFilterProcPtr)(EventRecord *theEvent, SInt32 returnID, AETransactionID transactionID, const AEAddressDesc *sender);

/// A universal procedure pointer to an AE idle callback.
typedef AEIdleProcPtr AEIdleUPP;

/// A universal procedure pointer to an AE filter callback.
typedef AEFilterProcPtr AEFilterUPP;

/// Sends the AE.
extern OSErr AESend(const AppleEvent *theAppleEvent, AppleEvent *reply, AESendMode sendMode, AESendPriority sendPriority, SInt32 timeOutInTicks, AEIdleUPP idleProc, AEFilterUPP filterProc) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Processes apple event (AE).
extern OSErr AEProcessAppleEvent(const EventRecord *theEventRecord) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Processes event (AE).
extern OSStatus AEProcessEvent(EventRef inEvent) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Resets timer (AE).
extern OSErr AEResetTimer(const AppleEvent *reply) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// The AE interact allowed type.
typedef SInt8 AEInteractAllowed;

/// AE interact with values.
enum {
    /// AE interact with: self.
    kAEInteractWithSelf = 0,
    /// AE interact with: local.
    kAEInteractWithLocal = 1,
    /// AE interact with: all.
    kAEInteractWithAll = 2
};

/// Gets interaction allowed (AE).
extern OSErr AEGetInteractionAllowed(AEInteractAllowed *level) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Sets interaction allowed (AE).
extern OSErr AESetInteractionAllowed(AEInteractAllowed level) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Performs the AE interact with user operation.
extern OSErr AEInteractWithUser(SInt32 timeOutInTicks, NMRecPtr nmReqPtr, AEIdleUPP idleProc) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Performs the AE suspend the current event operation.
extern OSErr AESuspendTheCurrentEvent(const AppleEvent *theAppleEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// AE values.
enum {
    /// AE: do not ignore handler.
    kAEDoNotIgnoreHandler = 0x00000000,
    /// AE: ignore app phac handler.
    kAEIgnoreAppPhacHandler = 0x00000001,
    /// AE: ignore app event handler.
    kAEIgnoreAppEventHandler = 0x00000002,
    /// AE: ignore sys phac handler.
    kAEIgnoreSysPhacHandler = 0x00000004,
    /// AE: ignore sys event handler.
    kAEIgnoreSysEventHandler = 0x00000008,
    /// AE: ingore built in event handler.
    kAEIngoreBuiltInEventHandler = 0x00000010,
    /// AE: dont dispose on resume.
    kAEDontDisposeOnResume = -2147483648
};

/// AE values.
enum {
    /// AE: no dispatch.
    kAENoDispatch = 0,
    /// AE: use standard dispatch.
    kAEUseStandardDispatch = -1L
};

/// Performs the AE resume the current event operation.
extern OSErr AEResumeTheCurrentEvent(const AppleEvent *theAppleEvent, const AppleEvent *reply, AEEventHandlerUPP dispatcher, SRefCon handlerRefcon) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets the current event (AE).
extern OSErr AEGetTheCurrentEvent(AppleEvent *theAppleEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Sets the current event (AE).
extern OSErr AESetTheCurrentEvent(const AppleEvent *theAppleEvent) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as an AE idle UPP.
extern AEIdleUPP NewAEIdleUPP(AEIdleProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as an AE filter UPP.
extern AEFilterUPP NewAEFilterUPP(AEFilterProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases an AE idle UPP.
extern void DisposeAEIdleUPP(AEIdleUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases an AE filter UPP.
extern void DisposeAEFilterUPP(AEFilterUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that an AE idle UPP wraps.
extern Boolean InvokeAEIdleUPP(EventRecord *theEvent, SInt32 *sleepTime, RgnHandle *mouseRgn, AEIdleUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that an AE filter UPP wraps.
extern Boolean InvokeAEFilterUPP(EventRecord *theEvent, SInt32 returnID, AETransactionID transactionID, const AEAddressDesc *sender, AEFilterUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the AE idle UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline AEIdleUPP NewAEIdleUPP(AEIdleProcPtr userRoutine) { return userRoutine; }
    inline void DisposeAEIdleUPP(AEIdleUPP) { }
    inline Boolean InvokeAEIdleUPP(EventRecord *theEvent, SInt32 *sleepTime, RgnHandle *mouseRgn, AEIdleUPP userUPP) { return (*userUPP)(theEvent, sleepTime, mouseRgn); }
#else
    #define NewAEIdleUPP(userRoutine) ((AEIdleUPP)userRoutine)
    #define DisposeAEIdleUPP(userUPP)
    #define InvokeAEIdleUPP(theEvent, sleepTime, mouseRgn, userUPP) (*userUPP)(theEvent, sleepTime, mouseRgn)
#endif

/// Inline and macro forms of the AE filter UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline AEFilterUPP NewAEFilterUPP(AEFilterProcPtr userRoutine) { return userRoutine; }
    inline void DisposeAEFilterUPP(AEFilterUPP) { }
    inline Boolean InvokeAEFilterUPP(EventRecord *theEvent, SInt32 returnID, AETransactionID transactionID, const AEAddressDesc *sender, AEFilterUPP userUPP) { return (*userUPP)(theEvent, returnID, transactionID, sender); }
#else
    #define NewAEFilterUPP(userRoutine) ((AEFilterUPP)userRoutine)
    #define DisposeAEFilterUPP(userUPP)
    #define InvokeAEFilterUPP(theEvent, returnID, transactionID, sender, userUPP) (*userUPP)(theEvent, returnID, transactionID, sender)
#endif

#ifdef __cplusplus
}
#endif

#endif /* __AEINTERACTION__ */
