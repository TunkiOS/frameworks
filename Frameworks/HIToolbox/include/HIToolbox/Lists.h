/// The List Manager: cells in a scrolling list.
#ifndef __LISTS__
#define __LISTS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Controls.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The cell type.
typedef Point Cell;

/// The list bounds type.
typedef Rect ListBounds;

/// The data array type.
typedef char DataArray[32001];

/// A pointer to a data.
typedef char *DataPtr;

/// The data handle type.
typedef DataPtr *DataHandle;

/// The callback signature for list search.
typedef short (*ListSearchProcPtr)(Ptr aPtr, Ptr bPtr, short aLen, short bLen);

/// The callback signature for list click loop.
typedef Boolean (*ListClickLoopProcPtr)(void);

/// A universal procedure pointer to a list search callback.
typedef ListSearchProcPtr ListSearchUPP;

/// A universal procedure pointer to a list click loop callback.
typedef ListClickLoopProcPtr ListClickLoopUPP;

/// The layout of a list rec.
struct ListRec {
    /// R view.
    Rect rView;
    /// Port.
    GrafPtr port;
    /// Indent.
    Point indent;
    /// Cell size.
    Point cellSize;
    /// Visible.
    ListBounds visible;
    /// V scroll.
    ControlRef vScroll;
    /// H scroll.
    ControlRef hScroll;
    /// Sel flags.
    SInt8 selFlags;
    /// L active.
    Boolean lActive;
    /// L reserved.
    SInt8 lReserved;
    /// List flags.
    SInt8 listFlags;
    /// Clik time.
    long clikTime;
    /// Clik loc.
    Point clikLoc;
    /// Mouse loc.
    Point mouseLoc;
    /// L click loop.
    ListClickLoopUPP lClickLoop;
    /// Last click.
    Cell lastClick;
    /// Ref con.
    long refCon;
    /// List def proc.
    Handle listDefProc;
    /// User handle.
    Handle userHandle;
    /// Data bounds.
    ListBounds dataBounds;
    /// Cells.
    DataHandle cells;
    /// Max index.
    short maxIndex;
    /// Cell array.
    short cellArray[1];
};

/// The list rec record.
typedef struct ListRec ListRec;

/// A pointer to a list.
typedef ListRec *ListPtr;

/// The list handle type.
typedef ListPtr *ListHandle;

/// The list ref type.
typedef ListHandle ListRef;

/// L values.
enum {
    /// L: drawing mode off bit.
    lDrawingModeOffBit = 3,
    /// L: do v autoscroll bit.
    lDoVAutoscrollBit = 1,
    /// L: do h autoscroll bit.
    lDoHAutoscrollBit = 0
};

/// L values.
enum {
    /// L: drawing mode off.
    lDrawingModeOff = 8,
    /// L: do v autoscroll.
    lDoVAutoscroll = 2,
    /// L: do h autoscroll.
    lDoHAutoscroll = 1
};

/// L values.
enum {
    /// L: only one bit.
    lOnlyOneBit = 7,
    /// L: extend drag bit.
    lExtendDragBit = 6,
    /// L: no disjoint bit.
    lNoDisjointBit = 5,
    /// L: no extend bit.
    lNoExtendBit = 4,
    /// L: no rect bit.
    lNoRectBit = 3,
    /// L: use sense bit.
    lUseSenseBit = 2,
    /// L: no nil hilite bit.
    lNoNilHiliteBit = 1
};

/// L values.
enum {
    /// L: only one.
    lOnlyOne = -128,
    /// L: extend drag.
    lExtendDrag = 64,
    /// L: no disjoint.
    lNoDisjoint = 32,
    /// L: no extend.
    lNoExtend = 16,
    /// L: no rect.
    lNoRect = 8,
    /// L: use sense.
    lUseSense = 4,
    /// L: no nil hilite.
    lNoNilHilite = 2
};

/// L values.
enum {
    /// L: init msg.
    lInitMsg = 0,
    /// L: draw msg.
    lDrawMsg = 1,
    /// L: hilite msg.
    lHiliteMsg = 2,
    /// L: close msg.
    lCloseMsg = 3
};

/// The layout of a standard icon list cell data rec.
struct StandardIconListCellDataRec {
    /// Icon handle.
    Handle iconHandle;
    /// Font.
    short font;
    /// Face.
    short face;
    /// Size.
    short size;
    /// Name.
    Str255 name;
};

/// The standard icon list cell data rec record.
typedef struct StandardIconListCellDataRec StandardIconListCellDataRec;

/// A pointer to a standard icon list cell data.
typedef StandardIconListCellDataRec *StandardIconListCellDataPtr;

/// The callback signature for list def.
typedef void (*ListDefProcPtr)(short lMessage, Boolean lSelect, Rect *lRect, Cell lCell, short lDataOffset, short lDataLen, ListHandle lHandle);

/// A universal procedure pointer to a list def callback.
typedef ListDefProcPtr ListDefUPP;

/// Wraps a procedure as a list search UPP.
extern ListSearchUPP NewListSearchUPP(ListSearchProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Wraps a procedure as a list click loop UPP.
extern ListClickLoopUPP NewListClickLoopUPP(ListClickLoopProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Wraps a procedure as a list def UPP.
extern ListDefUPP NewListDefUPP(ListDefProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a list search UPP.
extern void DisposeListSearchUPP(ListSearchUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a list click loop UPP.
extern void DisposeListClickLoopUPP(ListClickLoopUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a list def UPP.
extern void DisposeListDefUPP(ListDefUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a list search UPP wraps.
extern short InvokeListSearchUPP(Ptr aPtr, Ptr bPtr, short aLen, short bLen, ListSearchUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a list click loop UPP wraps.
extern Boolean InvokeListClickLoopUPP(ListClickLoopUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a list def UPP wraps.
extern void InvokeListDefUPP(short lMessage, Boolean lSelect, Rect *lRect, Cell lCell, short lDataOffset, short lDataLen, ListHandle lHandle, ListDefUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Inline and macro forms of the list search UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ListSearchUPP NewListSearchUPP(ListSearchProcPtr userRoutine) { return userRoutine; }
    inline void DisposeListSearchUPP(ListSearchUPP) { }
    inline short InvokeListSearchUPP(Ptr aPtr, Ptr bPtr, short aLen, short bLen, ListSearchUPP userUPP) { return (*userUPP)(aPtr, bPtr, aLen, bLen); }
#else
    #define NewListSearchUPP(userRoutine) ((ListSearchUPP)userRoutine)
    #define DisposeListSearchUPP(userUPP)
    #define InvokeListSearchUPP(aPtr, bPtr, aLen, bLen, userUPP) (*userUPP)(aPtr, bPtr, aLen, bLen)
#endif

/// Inline and macro forms of the list click loop UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ListClickLoopUPP NewListClickLoopUPP(ListClickLoopProcPtr userRoutine) { return userRoutine; }
    inline void DisposeListClickLoopUPP(ListClickLoopUPP) { }
    inline Boolean InvokeListClickLoopUPP(ListClickLoopUPP userUPP) { return (*userUPP)(); }
#else
    #define NewListClickLoopUPP(userRoutine) ((ListClickLoopUPP)userRoutine)
    #define DisposeListClickLoopUPP(userUPP)
    #define InvokeListClickLoopUPP(userUPP) (*userUPP)()
#endif

/// Inline and macro forms of the list def UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ListDefUPP NewListDefUPP(ListDefProcPtr userRoutine) { return userRoutine; }
    inline void DisposeListDefUPP(ListDefUPP) { }
    inline void InvokeListDefUPP(short lMessage, Boolean lSelect, Rect *lRect, Cell lCell, short lDataOffset, short lDataLen, ListHandle lHandle, ListDefUPP userUPP) { (*userUPP)(lMessage, lSelect, lRect, lCell, lDataOffset, lDataLen, lHandle); }
#else
    #define NewListDefUPP(userRoutine) ((ListDefUPP)userRoutine)
    #define DisposeListDefUPP(userUPP)
    #define InvokeListDefUPP(lMessage, lSelect, lRect, lCell, lDataOffset, lDataLen, lHandle, userUPP) (*userUPP)(lMessage, lSelect, lRect, lCell, lDataOffset, lDataLen, lHandle)
#endif

/// List def values.
enum {
    /// List def: proc ptr.
    kListDefProcPtr = 0,
    /// List def: user proc type.
    kListDefUserProcType = kListDefProcPtr,
    /// List def: standard text type.
    kListDefStandardTextType = 1,
    /// List def: standard icon type.
    kListDefStandardIconType = 2
};

/// The list def type type.
typedef UInt32 ListDefType;

/// The layout of a list def spec.
struct ListDefSpec {
    /// Def type.
    ListDefType defType;
    union {
        /// User proc.
        ListDefUPP userProc;
    /// U.
    } u;
};

/// The list def spec record.
typedef struct ListDefSpec ListDefSpec;

/// A pointer to a list def spec.
typedef ListDefSpec *ListDefSpecPtr;

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __LISTS__ */
