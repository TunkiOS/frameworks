/// The Notification Manager: notifications that ask for the user's attention.
#ifndef __NOTIFICATION__
#define __NOTIFICATION__

#include <HIToolbox/HIToolboxDependencies.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The opaque struct behind a NM rec reference.
struct NMRec;

/// The NM rec record.
typedef struct NMRec NMRec;

/// A pointer to a NM rec.
typedef NMRec *NMRecPtr;

/// The callback signature for NM.
typedef void (*NMProcPtr)(NMRecPtr nmReqPtr);

/// A universal procedure pointer to an  callback.
typedef NMProcPtr NMUPP;

/// The layout of a NM rec.
struct NMRec {
    /// Q link.
    QElemPtr qLink;
    /// Q type.
    short qType;
    /// Nm flags.
    short nmFlags;
    /// Nm private.
    SRefCon nmPrivate;
    /// Nm reserved.
    short nmReserved;
    /// Nm mark.
    short nmMark;
    /// Nm icon.
    Handle nmIcon;
    /// Nm sound.
    Handle nmSound;
    /// Nm str.
    StringPtr nmStr;
    /// Nm resp.
    NMUPP nmResp;
    /// Nm ref con.
    SRefCon nmRefCon;
};

/// Wraps a procedure as a NM UPP.
extern NMUPP NewNMUPP(NMProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a NM UPP.
extern void DisposeNMUPP(NMUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a NM UPP wraps.
extern void InvokeNMUPP(NMRecPtr nmReqPtr, NMUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the NM UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline NMUPP NewNMUPP(NMProcPtr userRoutine) { return userRoutine; }
    inline void DisposeNMUPP(NMUPP) { }
    inline void InvokeNMUPP(NMRecPtr nmReqPtr, NMUPP userUPP) { (*userUPP)(nmReqPtr); }
#else
    #define NewNMUPP(userRoutine) ((NMUPP)userRoutine)
    #define DisposeNMUPP(userUPP)
    #define InvokeNMUPP(nmReqPtr, userUPP) (*userUPP)(nmReqPtr)
#endif

#if !__LP64__

/// Installs a notification request; its response is called from the event loop.
extern OSErr NMInstall(NMRecPtr nmReqPtr);

/// Takes a notification request out of the queue.
extern OSErr NMRemove(NMRecPtr nmReqPtr);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __NOTIFICATION__ */
