/// Text Services Manager support for TextEdit.
#ifndef __TSMTE__
#define __TSMTE__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/TextEdit.h>
#include <HIToolbox/Dialogs.h>
#include <HIToolbox/TextServices.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// TSMTE values.
enum {
    /// TSMTE: signature.
    kTSMTESignature = 'tmTE',
    /// TSMTE: interface type.
    kTSMTEInterfaceType = 1953322053
};

/// Constants.
enum {
    /// TSMTE auto scroll.
    kTSMTEAutoScroll = 1
};

/// The callback signature for TSMTE pre update.
typedef void (*TSMTEPreUpdateProcPtr)(TEHandle textH, long refCon);

/// The callback signature for TSMTE post update.
typedef void (*TSMTEPostUpdateProcPtr)(TEHandle textH, long fixLen, long inputAreaStart, long inputAreaEnd, long pinStart, long pinEnd, long refCon);

/// A universal procedure pointer to a TSMTE pre update callback.
typedef TSMTEPreUpdateProcPtr TSMTEPreUpdateUPP;

/// A universal procedure pointer to a TSMTE post update callback.
typedef TSMTEPostUpdateProcPtr TSMTEPostUpdateUPP;

/// The layout of a TSMTE rec.
struct TSMTERec {
    /// Text h.
    TEHandle textH;
    /// Pre update proc.
    TSMTEPreUpdateUPP preUpdateProc;
    /// Post update proc.
    TSMTEPostUpdateUPP postUpdateProc;
    /// Update flag.
    long updateFlag;
    /// Ref con.
    long refCon;
};

/// The TSMTE rec record.
typedef struct TSMTERec TSMTERec;

/// A pointer to a TSMTE rec.
typedef TSMTERec *TSMTERecPtr;

/// The TSMTE rec handle type.
typedef TSMTERecPtr *TSMTERecHandle;

/// Wraps a procedure as a TSMTE pre update UPP.
extern TSMTEPreUpdateUPP NewTSMTEPreUpdateUPP(TSMTEPreUpdateProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Wraps a procedure as a TSMTE post update UPP.
extern TSMTEPostUpdateUPP NewTSMTEPostUpdateUPP(TSMTEPostUpdateProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a TSMTE pre update UPP.
extern void DisposeTSMTEPreUpdateUPP(TSMTEPreUpdateUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Releases a TSMTE post update UPP.
extern void DisposeTSMTEPostUpdateUPP(TSMTEPostUpdateUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a TSMTE pre update UPP wraps.
extern void InvokeTSMTEPreUpdateUPP(TEHandle textH, long refCon, TSMTEPreUpdateUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Calls the procedure that a TSMTE post update UPP wraps.
extern void InvokeTSMTEPostUpdateUPP(TEHandle textH, long fixLen, long inputAreaStart, long inputAreaEnd, long pinStart, long pinEnd, long refCon, TSMTEPostUpdateUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_4;

/// Inline and macro forms of the TSMTE pre update UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline TSMTEPreUpdateUPP NewTSMTEPreUpdateUPP(TSMTEPreUpdateProcPtr userRoutine) { return userRoutine; }
    inline void DisposeTSMTEPreUpdateUPP(TSMTEPreUpdateUPP) { }
    inline void InvokeTSMTEPreUpdateUPP(TEHandle textH, long refCon, TSMTEPreUpdateUPP userUPP) { (*userUPP)(textH, refCon); }
#else
    #define NewTSMTEPreUpdateUPP(userRoutine) ((TSMTEPreUpdateUPP)userRoutine)
    #define DisposeTSMTEPreUpdateUPP(userUPP)
    #define InvokeTSMTEPreUpdateUPP(textH, refCon, userUPP) (*userUPP)(textH, refCon)
#endif

/// Inline and macro forms of the TSMTE post update UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline TSMTEPostUpdateUPP NewTSMTEPostUpdateUPP(TSMTEPostUpdateProcPtr userRoutine) { return userRoutine; }
    inline void DisposeTSMTEPostUpdateUPP(TSMTEPostUpdateUPP) { }
    inline void InvokeTSMTEPostUpdateUPP(TEHandle textH, long fixLen, long inputAreaStart, long inputAreaEnd, long pinStart, long pinEnd, long refCon, TSMTEPostUpdateUPP userUPP) { (*userUPP)(textH, fixLen, inputAreaStart, inputAreaEnd, pinStart, pinEnd, refCon); }
#else
    #define NewTSMTEPostUpdateUPP(userRoutine) ((TSMTEPostUpdateUPP)userRoutine)
    #define DisposeTSMTEPostUpdateUPP(userUPP)
    #define InvokeTSMTEPostUpdateUPP(textH, fixLen, inputAreaStart, inputAreaEnd, pinStart, pinEnd, refCon, userUPP) (*userUPP)(textH, fixLen, inputAreaStart, inputAreaEnd, pinStart, pinEnd, refCon)
#endif

#if !__LP64__

/// Whether a dialog is marked for text services: its reference constant is kTSMTESignature.
extern Boolean IsTSMTEDialog(DialogRef dialog);

/// The Text Services Manager document given to a dialog, or NULL.
extern TSMDocumentID GetTSMTEDialogDocumentID(DialogRef dialog);

/// The text services record given to a dialog, or NULL.
extern TSMTERecHandle GetTSMTEDialogTSMTERecHandle(DialogRef dialog);

/// Gives a dialog a Text Services Manager document to keep.
extern void SetTSMTEDialogDocumentID(DialogRef dialog, TSMDocumentID documentID);

/// Gives a dialog a text services record to keep.
extern void SetTSMTEDialogTSMTERecHandle(DialogRef dialog, TSMTERecHandle tsmteRecHandle);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __TSMTE__ */
