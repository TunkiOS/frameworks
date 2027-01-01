/// The Drag Manager: drag references, drag items and drag tracking.
#ifndef __DRAG__
#define __DRAG__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/HIGeometry.h>
#include <HIToolbox/CarbonEventsCore.h>
#include <HIToolbox/HIObject.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The opaque struct behind a drag ref reference.
struct OpaqueDragRef;

/// An opaque reference to a drag.
typedef struct OpaqueDragRef *DragRef;

/// The drag item ref type.
typedef URefCon DragItemRef;

/// The flavor type type.
typedef OSType FlavorType;

/// The drag attributes type.
typedef OptionBits DragAttributes;

/// Drag values.
enum {
    /// Drag: has left sender window.
    kDragHasLeftSenderWindow = (1 << 0),
    /// Drag: inside sender application.
    kDragInsideSenderApplication = (1 << 1),
    /// Drag: inside sender window.
    kDragInsideSenderWindow = (1 << 2)
};

/// The drag behaviors type.
typedef OptionBits DragBehaviors;

/// Drag behavior values.
enum {
    /// Drag behavior: none.
    kDragBehaviorNone = 0,
    /// Drag behavior: zoom back animation.
    kDragBehaviorZoomBackAnimation = (1 << 0)
};

/// The drag image flags type.
typedef OptionBits DragImageFlags;

/// Drag values.
enum {
    /// Drag: region and image.
    kDragRegionAndImage = 1 << 4,
    /// Drag: do not scale image.
    kDragDoNotScaleImage = 1 << 5
};

/// Drag values.
enum {
    /// Drag: standard translucency.
    kDragStandardTranslucency = 0,
    /// Drag: dark translucency.
    kDragDarkTranslucency = 1,
    /// Drag: darker translucency.
    kDragDarkerTranslucency = 2,
    /// Drag: opaque translucency.
    kDragOpaqueTranslucency = 3
};

/// The flavor flags type.
typedef UInt32 FlavorFlags;

/// Flavor values.
enum {
    /// Flavor: sender only.
    flavorSenderOnly = (1 << 0),
    /// Flavor: sender translated.
    flavorSenderTranslated = (1 << 1),
    /// Flavor: not saved.
    flavorNotSaved = (1 << 2),
    /// Flavor: system translated.
    flavorSystemTranslated = (1 << 8),
    /// Flavor: data promised.
    flavorDataPromised = (1 << 9)
};

/// Flavor type values.
enum {
    /// Flavor type: clipping name.
    kFlavorTypeClippingName = 'clnm',
    /// Flavor type: clipping filename.
    kFlavorTypeClippingFilename = 'clfn',
    /// Flavor type: unicode clipping name.
    kFlavorTypeUnicodeClippingName = 'ucln',
    /// Flavor type: unicode clipping filename.
    kFlavorTypeUnicodeClippingFilename = 'uclf',
    /// Flavor type: drag to trash only.
    kFlavorTypeDragToTrashOnly = 'fdtt',
    /// Flavor type: finder no tracking behavior.
    kFlavorTypeFinderNoTrackingBehavior = 'fntb'
};

/// The drag actions type.
typedef OptionBits DragActions;

/// Drag action values.
enum {
    /// Drag action: nothing.
    kDragActionNothing = 0,
    /// Drag action: copy.
    kDragActionCopy = 1,
    /// Drag action: alias.
    kDragActionAlias = (1 << 1),
    /// Drag action: generic.
    kDragActionGeneric = (1 << 2),
    /// Drag action: private.
    kDragActionPrivate = (1 << 3),
    /// Drag action: move.
    kDragActionMove = (1 << 4),
    /// Drag action: delete.
    kDragActionDelete = (1 << 5),
    /// Drag action: all.
    kDragActionAll = -1
};

/// The callback signature for drag input.
typedef OSErr (*DragInputProcPtr)(Point *mouse, SInt16 *modifiers, void *dragInputRefCon, DragRef theDrag);

/// A universal procedure pointer to a drag input callback.
typedef DragInputProcPtr DragInputUPP;

/// Wraps a procedure as a drag input UPP.
extern DragInputUPP NewDragInputUPP(DragInputProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a drag input UPP.
extern void DisposeDragInputUPP(DragInputUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a drag input UPP wraps.
extern OSErr InvokeDragInputUPP(Point *mouse, SInt16 *modifiers, void *dragInputRefCon, DragRef theDrag, DragInputUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the drag input UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DragInputUPP NewDragInputUPP(DragInputProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDragInputUPP(DragInputUPP) { }
    inline OSErr InvokeDragInputUPP(Point *mouse, SInt16 *modifiers, void *dragInputRefCon, DragRef theDrag, DragInputUPP userUPP) { return (*userUPP)(mouse, modifiers, dragInputRefCon, theDrag); }
#else
    #define NewDragInputUPP(userRoutine) ((DragInputUPP)userRoutine)
    #define DisposeDragInputUPP(userUPP)
    #define InvokeDragInputUPP(mouse, modifiers, dragInputRefCon, theDrag, userUPP) (*userUPP)(mouse, modifiers, dragInputRefCon, theDrag)
#endif

/// Constants.
enum {
    /// Drag flavor type HFS.
    kDragFlavorTypeHFS = 'hfs ',
    /// Drag flavor type promise HFS.
    kDragFlavorTypePromiseHFS = 'phfs',
    /// Flavor type HFS.
    flavorTypeHFS = kDragFlavorTypeHFS,
    /// Flavor type promise HFS.
    flavorTypePromiseHFS = kDragFlavorTypePromiseHFS
};

/// Drag promised values.
enum {
    /// Drag promised: flavor find file.
    kDragPromisedFlavorFindFile = 'rWm1',
    /// Drag promised: flavor.
    kDragPromisedFlavor = 'fssP'
};

/// Drag pseudo values.
enum {
    /// Drag pseudo: creator volume or directory.
    kDragPseudoCreatorVolumeOrDirectory = 'MACS',
    /// Drag pseudo: file type volume.
    kDragPseudoFileTypeVolume = 'disk',
    /// Drag pseudo: file type directory.
    kDragPseudoFileTypeDirectory = 'fold'
};

/// The layout of a HFS flavor.
struct HFSFlavor {
    /// File type.
    OSType fileType;
    /// File creator.
    OSType fileCreator;
    /// Fd flags.
    UInt16 fdFlags;
    /// File spec.
    FSSpec fileSpec;
};

/// The HFS flavor record.
typedef struct HFSFlavor HFSFlavor;

/// The layout of a promise HFS flavor.
struct PromiseHFSFlavor {
    /// File type.
    OSType fileType;
    /// File creator.
    OSType fileCreator;
    /// Fd flags.
    UInt16 fdFlags;
    /// Promised flavor.
    FlavorType promisedFlavor;
};

/// The promise HFS flavor record.
typedef struct PromiseHFSFlavor PromiseHFSFlavor;

/// The drag tracking message type.
typedef SInt16 DragTrackingMessage;

/// Drag tracking values.
enum {
    /// Drag tracking: enter handler.
    kDragTrackingEnterHandler = 1,
    /// Drag tracking: enter window.
    kDragTrackingEnterWindow = 2,
    /// Drag tracking: in window.
    kDragTrackingInWindow = 3,
    /// Drag tracking: leave window.
    kDragTrackingLeaveWindow = 4,
    /// Drag tracking: leave handler.
    kDragTrackingLeaveHandler = 5
};

/// The drag region message type.
typedef SInt16 DragRegionMessage;

/// Drag region values.
enum {
    /// Drag region: begin.
    kDragRegionBegin = 1,
    /// Drag region: draw.
    kDragRegionDraw = 2,
    /// Drag region: hide.
    kDragRegionHide = 3,
    /// Drag region: idle.
    kDragRegionIdle = 4,
    /// Drag region: end.
    kDragRegionEnd = 5
};

/// The zoom acceleration type.
typedef SInt16 ZoomAcceleration;

/// Zoom values.
enum {
    /// Zoom: no acceleration.
    kZoomNoAcceleration = 0,
    /// Zoom: accelerate.
    kZoomAccelerate = 1,
    /// Zoom: decelerate.
    kZoomDecelerate = 2
};

/// Drag standard drop location values.
enum {
    /// Drag standard drop location: trash.
    kDragStandardDropLocationTrash = 'trsh',
    /// Drag standard drop location: unknown.
    kDragStandardDropLocationUnknown = 'unkn'
};

/// The standard drop location type.
typedef OSType StandardDropLocation;

/// The callback signature for drag send data.
typedef OSErr (*DragSendDataProcPtr)(FlavorType theType, void *dragSendRefCon, DragItemRef theItemRef, DragRef theDrag);

/// The callback signature for drag tracking handler.
typedef OSErr (*DragTrackingHandlerProcPtr)(DragTrackingMessage message, WindowRef theWindow, void *handlerRefCon, DragRef theDrag);

/// The callback signature for drag receive handler.
typedef OSErr (*DragReceiveHandlerProcPtr)(WindowRef theWindow, void *handlerRefCon, DragRef theDrag);

/// The callback signature for drag drawing.
typedef OSErr (*DragDrawingProcPtr)(DragRegionMessage message, RgnHandle showRegion, Point showOrigin, RgnHandle hideRegion, Point hideOrigin, void *dragDrawingRefCon, DragRef theDrag);

/// A universal procedure pointer to a drag send data callback.
typedef DragSendDataProcPtr DragSendDataUPP;

/// A universal procedure pointer to a drag tracking handler callback.
typedef DragTrackingHandlerProcPtr DragTrackingHandlerUPP;

/// A universal procedure pointer to a drag receive handler callback.
typedef DragReceiveHandlerProcPtr DragReceiveHandlerUPP;

/// A universal procedure pointer to a drag drawing callback.
typedef DragDrawingProcPtr DragDrawingUPP;

/// Wraps a procedure as a drag send data UPP.
extern DragSendDataUPP NewDragSendDataUPP(DragSendDataProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Wraps a procedure as a drag tracking handler UPP.
extern DragTrackingHandlerUPP NewDragTrackingHandlerUPP(DragTrackingHandlerProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Wraps a procedure as a drag receive handler UPP.
extern DragReceiveHandlerUPP NewDragReceiveHandlerUPP(DragReceiveHandlerProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Wraps a procedure as a drag drawing UPP.
extern DragDrawingUPP NewDragDrawingUPP(DragDrawingProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a drag send data UPP.
extern void DisposeDragSendDataUPP(DragSendDataUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a drag tracking handler UPP.
extern void DisposeDragTrackingHandlerUPP(DragTrackingHandlerUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a drag receive handler UPP.
extern void DisposeDragReceiveHandlerUPP(DragReceiveHandlerUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Releases a drag drawing UPP.
extern void DisposeDragDrawingUPP(DragDrawingUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a drag send data UPP wraps.
extern OSErr InvokeDragSendDataUPP(FlavorType theType, void *dragSendRefCon, DragItemRef theItemRef, DragRef theDrag, DragSendDataUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a drag tracking handler UPP wraps.
extern OSErr InvokeDragTrackingHandlerUPP(DragTrackingMessage message, WindowRef theWindow, void *handlerRefCon, DragRef theDrag, DragTrackingHandlerUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a drag receive handler UPP wraps.
extern OSErr InvokeDragReceiveHandlerUPP(WindowRef theWindow, void *handlerRefCon, DragRef theDrag, DragReceiveHandlerUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Calls the procedure that a drag drawing UPP wraps.
extern OSErr InvokeDragDrawingUPP(DragRegionMessage message, RgnHandle showRegion, Point showOrigin, RgnHandle hideRegion, Point hideOrigin, void *dragDrawingRefCon, DragRef theDrag, DragDrawingUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_5;

/// Inline and macro forms of the drag send data UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DragSendDataUPP NewDragSendDataUPP(DragSendDataProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDragSendDataUPP(DragSendDataUPP) { }
    inline OSErr InvokeDragSendDataUPP(FlavorType theType, void *dragSendRefCon, DragItemRef theItemRef, DragRef theDrag, DragSendDataUPP userUPP) { return (*userUPP)(theType, dragSendRefCon, theItemRef, theDrag); }
#else
    #define NewDragSendDataUPP(userRoutine) ((DragSendDataUPP)userRoutine)
    #define DisposeDragSendDataUPP(userUPP)
    #define InvokeDragSendDataUPP(theType, dragSendRefCon, theItemRef, theDrag, userUPP) (*userUPP)(theType, dragSendRefCon, theItemRef, theDrag)
#endif

/// Inline and macro forms of the drag tracking handler UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DragTrackingHandlerUPP NewDragTrackingHandlerUPP(DragTrackingHandlerProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDragTrackingHandlerUPP(DragTrackingHandlerUPP) { }
    inline OSErr InvokeDragTrackingHandlerUPP(DragTrackingMessage message, WindowRef theWindow, void *handlerRefCon, DragRef theDrag, DragTrackingHandlerUPP userUPP) { return (*userUPP)(message, theWindow, handlerRefCon, theDrag); }
#else
    #define NewDragTrackingHandlerUPP(userRoutine) ((DragTrackingHandlerUPP)userRoutine)
    #define DisposeDragTrackingHandlerUPP(userUPP)
    #define InvokeDragTrackingHandlerUPP(message, theWindow, handlerRefCon, theDrag, userUPP) (*userUPP)(message, theWindow, handlerRefCon, theDrag)
#endif

/// Inline and macro forms of the drag receive handler UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DragReceiveHandlerUPP NewDragReceiveHandlerUPP(DragReceiveHandlerProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDragReceiveHandlerUPP(DragReceiveHandlerUPP) { }
    inline OSErr InvokeDragReceiveHandlerUPP(WindowRef theWindow, void *handlerRefCon, DragRef theDrag, DragReceiveHandlerUPP userUPP) { return (*userUPP)(theWindow, handlerRefCon, theDrag); }
#else
    #define NewDragReceiveHandlerUPP(userRoutine) ((DragReceiveHandlerUPP)userRoutine)
    #define DisposeDragReceiveHandlerUPP(userUPP)
    #define InvokeDragReceiveHandlerUPP(theWindow, handlerRefCon, theDrag, userUPP) (*userUPP)(theWindow, handlerRefCon, theDrag)
#endif

/// Inline and macro forms of the drag drawing UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DragDrawingUPP NewDragDrawingUPP(DragDrawingProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDragDrawingUPP(DragDrawingUPP) { }
    inline OSErr InvokeDragDrawingUPP(DragRegionMessage message, RgnHandle showRegion, Point showOrigin, RgnHandle hideRegion, Point hideOrigin, void *dragDrawingRefCon, DragRef theDrag, DragDrawingUPP userUPP) { return (*userUPP)(message, showRegion, showOrigin, hideRegion, hideOrigin, dragDrawingRefCon, theDrag); }
#else
    #define NewDragDrawingUPP(userRoutine) ((DragDrawingUPP)userRoutine)
    #define DisposeDragDrawingUPP(userUPP)
    #define InvokeDragDrawingUPP(message, showRegion, showOrigin, hideRegion, hideOrigin, dragDrawingRefCon, theDrag, userUPP) (*userUPP)(message, showRegion, showOrigin, hideRegion, hideOrigin, dragDrawingRefCon, theDrag)
#endif

/// The drag reference type.
typedef DragRef DragReference;

/// The item reference type.
typedef DragItemRef ItemReference;

#if !__LP64__

// The Drag Manager for 32-bit programs.

/// An empty drag.
extern OSErr NewDrag(DragRef *theDrag);

/// The drag and its flavor data are gone.
extern OSErr DisposeDrag(DragRef theDrag);

/// Adds a flavor to an item, making the item if this is its first; a null data pointer promises the data.
extern OSErr AddDragItemFlavor(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, const void *dataPtr, Size dataSize, FlavorFlags theFlags);

/// Puts bytes into a flavors data at an offset.
extern OSErr SetDragItemFlavorData(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, const void *dataPtr, Size dataSize, UInt32 dataOffset);

/// The number of items.
extern OSErr CountDragItems(DragRef theDrag, UInt16 *numItems);

/// The reference number of the item at an index from 1.
extern OSErr GetDragItemReferenceNumber(DragRef theDrag, UInt16 theIndex, DragItemRef *theItemRef);

/// The number of flavors of an item.
extern OSErr CountDragItemFlavors(DragRef theDrag, DragItemRef theItemRef, UInt16 *numFlavors);

/// The type of an items flavor at an index from 1.
extern OSErr GetFlavorType(DragRef theDrag, DragItemRef theItemRef, UInt16 theIndex, FlavorType *theType);

/// The flags of a flavor.
extern OSErr GetFlavorFlags(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, FlavorFlags *theFlags);

/// The size of a flavors data, asking for promised data first.
extern OSErr GetFlavorDataSize(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, Size *dataSize);

/// Copies up to the given number of bytes of a flavors data from an offset, and reports how many were copied.
extern OSErr GetFlavorData(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, void *dataPtr, Size *dataSize, UInt32 dataOffset);

/// Where an item is now, in global coordinates.
extern OSErr GetDragItemBounds(DragRef theDrag, DragItemRef theItemRef, Rect *itemBounds);

/// Where an item is when the drag starts.
extern OSErr SetDragItemBounds(DragRef theDrag, DragItemRef theItemRef, const Rect *itemBounds);

/// Where the drag is relative to where it started.
extern OSErr GetDragAttributes(DragRef theDrag, DragAttributes *flags);

/// The mouse and the pinned mouse, in global coordinates.
extern OSErr GetDragMouse(DragRef theDrag, Point *mouse, Point *globalPinnedMouse);

/// Constrains where the dragged items are.
extern OSErr SetDragMouse(DragRef theDrag, Point globalPinnedMouse);

/// Where the mouse went down.
extern OSErr GetDragOrigin(DragRef theDrag, Point *globalInitialMouse);

/// The modifier keys now, at mouse down and at mouse up.
extern OSErr GetDragModifiers(DragRef theDrag, SInt16 *modifiers, SInt16 *mouseDownModifiers, SInt16 *mouseUpModifiers);

/// What a receiver in this application may do.
extern OSStatus GetDragAllowableActions(DragRef theDrag, DragActions *outActions);

/// What local or remote receivers may do.
extern OSStatus SetDragAllowableActions(DragRef theDrag, DragActions inActions, Boolean isLocal);

/// What the receiver did.
extern OSStatus GetDragDropAction(DragRef theDrag, DragActions *outAction);

/// A receiver says what it did.
extern OSStatus SetDragDropAction(DragRef theDrag, DragActions inAction);

/// Sets some behaviors and clears others.
extern OSErr ChangeDragBehaviors(DragRef theDrag, DragBehaviors inBehaviorsToSet, DragBehaviors inBehaviorsToClear);

/// The procedure that supplies promised data.
extern OSErr SetDragSendProc(DragRef theDrag, DragSendDataUPP sendProc, void *dragSendRefCon);

/// The procedure that can change the mouse and modifiers a drag sees.
extern OSErr SetDragInputProc(DragRef theDrag, DragInputUPP inputProc, void *dragInputRefCon);

/// Kept, and never called, nothing being drawn.
extern OSErr SetDragDrawingProc(DragRef theDrag, DragDrawingUPP drawingProc, void *dragDrawingRefCon);

/// Accepted; no image follows the mouse.
extern OSErr SetDragImage(DragRef inDrag, PixMapHandle inImagePixMap, RgnHandle inImageRgn, Point inImageOffsetPt, DragImageFlags inImageFlags);

/// Accepted; no image follows the mouse.
extern OSStatus SetDragImageWithCGImage(DragRef inDrag, CGImageRef inCGImage, const HIPoint *inImageOffsetPt, DragImageFlags inImageFlags);

/// A handler told as drags move over a window, or over any window for a null one.
extern OSErr InstallTrackingHandler(DragTrackingHandlerUPP trackingHandler, WindowRef theWindow, void *handlerRefCon);

/// A handler that takes drops on a window, or on any window for a null one.
extern OSErr InstallReceiveHandler(DragReceiveHandlerUPP receiveHandler, WindowRef theWindow, void *handlerRefCon);

/// Removes a handler installed for the same window.
extern OSErr RemoveTrackingHandler(DragTrackingHandlerUPP trackingHandler, WindowRef theWindow);

/// Removes a handler installed for the same window.
extern OSErr RemoveReceiveHandler(DragReceiveHandlerUPP receiveHandler, WindowRef theWindow);

/// Follows the mouse until the button comes up, telling the tracking handlers of the window under it, then gives the drop to the receive handlers of that window. A drop no handler takes is dragNotAcceptedErr, and one a handler refuses userCanceledErr.
extern OSErr TrackDrag(DragRef theDrag, const EventRecord *theEvent, RgnHandle theRegion);

/// Whether the mouse leaves a global point before the button comes up.
extern Boolean WaitMouseMoved(Point initialGlobalMouse);

/// Marks the drag as highlighting part of a window.
extern OSErr ShowDragHilite(DragRef theDrag, RgnHandle hiliteFrame, Boolean inside);

/// The drag highlights nothing.
extern OSErr HideDragHilite(DragRef theDrag);

/// The color drag highlighting is drawn in.
extern OSErr GetDragHiliteColor(WindowRef window, RGBColor *color);

/// Before a window scrolls under a highlight; there is nothing drawn to take away.
extern OSErr DragPreScroll(DragRef theDrag, SInt16 dH, SInt16 dV);

/// After a window scrolled under a highlight.
extern OSErr DragPostScroll(DragRef theDrag);

/// After part of a highlighted window was redrawn.
extern OSErr UpdateDragHilite(DragRef theDrag, RgnHandle updateRgn);

struct OpaquePasteboardRef;
/// A reference to a pasteboard of the Pasteboard Manager.
typedef struct OpaquePasteboardRef *PasteboardRef;

/// Makes an empty drag that holds a pasteboard the sender made, and keeps a reference to it until the drag is disposed of.
extern OSStatus NewDragWithPasteboard(PasteboardRef inPasteboard, DragRef *outDrag);

/// Gives the pasteboard a drag holds, which the drag keeps: its sender's, or one of the drag's own.
extern OSStatus GetDragPasteboard(DragRef inDrag, PasteboardRef *outPasteboard);

/// Gives a copy of the descriptor of where a drop landed, a null descriptor until the receiver sets one.
extern OSErr GetDropLocation(DragRef theDrag, AEDesc *dropLocation);

/// Says where a drop landed, as an Apple event descriptor the drag copies.
extern OSErr SetDropLocation(DragRef theDrag, const AEDesc *dropLocation);

/// Says which standard place a drop landed in.
extern OSStatus SetStandardDropLocation(DragRef theDrag, StandardDropLocation dropLocation);

/// Gets the standard place a drop landed in, unknown until it is set.
extern OSStatus GetStandardDropLocation(DragRef theDrag, StandardDropLocation *outDropLocation);

/// Zooms an outline from one rectangle to another; the outline isn't drawn.
extern OSErr ZoomRects(const Rect *fromRect, const Rect *toRect, SInt16 zoomSteps, ZoomAcceleration acceleration);

/// Zooms a region's outline by a distance; the outline isn't drawn.
extern OSErr ZoomRegion(RgnHandle region, Point zoomDistance, SInt16 zoomSteps, ZoomAcceleration acceleration);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __DRAG__ */
