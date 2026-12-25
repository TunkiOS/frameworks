// The universal procedure pointer calls for 32-bit programs. A UPP here
// is the procedure's own address, so making one gives the procedure back,
// disposing of one does nothing, and invoking one calls the procedure. The
// casts are for the kinds whose UPP type the headers leave untyped.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <HIToolbox/HIToolbox.h>

AEFilterUPP (NewAEFilterUPP)(AEFilterProcPtr userRoutine) { return (AEFilterUPP)userRoutine; }
void (DisposeAEFilterUPP)(AEFilterUPP userUPP) { (void)userUPP; }
Boolean (InvokeAEFilterUPP)(EventRecord *theEvent, SInt32 returnID, AETransactionID transactionID, const AEAddressDesc *sender, AEFilterUPP userUPP) { return (*(AEFilterProcPtr)userUPP)(theEvent, returnID, transactionID, sender); }

AEIdleUPP (NewAEIdleUPP)(AEIdleProcPtr userRoutine) { return (AEIdleUPP)userRoutine; }
void (DisposeAEIdleUPP)(AEIdleUPP userUPP) { (void)userUPP; }
Boolean (InvokeAEIdleUPP)(EventRecord *theEvent, SInt32 *sleepTime, RgnHandle *mouseRgn, AEIdleUPP userUPP) { return (*(AEIdleProcPtr)userUPP)(theEvent, sleepTime, mouseRgn); }

CaretHookUPP (NewCaretHookUPP)(CaretHookProcPtr userRoutine) { return (CaretHookUPP)userRoutine; }
void (DisposeCaretHookUPP)(CaretHookUPP userUPP) { (void)userUPP; }
void (InvokeCaretHookUPP)(const Rect *r, TEPtr pTE, CaretHookUPP userUPP) { (*(CaretHookProcPtr)userUPP)(r, pTE); }

ControlActionUPP (NewControlActionUPP)(ControlActionProcPtr userRoutine) { return (ControlActionUPP)userRoutine; }
void (DisposeControlActionUPP)(ControlActionUPP userUPP) { (void)userUPP; }
void (InvokeControlActionUPP)(ControlRef theControl, ControlPartCode partCode, ControlActionUPP userUPP) { (*(ControlActionProcPtr)userUPP)(theControl, partCode); }

ControlCNTLToCollectionUPP (NewControlCNTLToCollectionUPP)(ControlCNTLToCollectionProcPtr userRoutine) { return (ControlCNTLToCollectionUPP)userRoutine; }
void (DisposeControlCNTLToCollectionUPP)(ControlCNTLToCollectionUPP userUPP) { (void)userUPP; }
OSStatus (InvokeControlCNTLToCollectionUPP)(const Rect *bounds, SInt16 value, Boolean visible, SInt16 max, SInt16 min, SInt16 procID, SRefCon refCon, ConstStr255Param title, Collection collection, ControlCNTLToCollectionUPP userUPP) { return (*(ControlCNTLToCollectionProcPtr)userUPP)(bounds, value, visible, max, min, procID, refCon, title, collection); }

ControlColorUPP (NewControlColorUPP)(ControlColorProcPtr userRoutine) { return (ControlColorUPP)userRoutine; }
void (DisposeControlColorUPP)(ControlColorUPP userUPP) { (void)userUPP; }
OSStatus (InvokeControlColorUPP)(ControlRef inControl, SInt16 inMessage, SInt16 inDrawDepth, Boolean inDrawInColor, ControlColorUPP userUPP) { return (*(ControlColorProcPtr)userUPP)(inControl, inMessage, inDrawDepth, inDrawInColor); }

ControlDefUPP (NewControlDefUPP)(ControlDefProcPtr userRoutine) { return (ControlDefUPP)userRoutine; }
void (DisposeControlDefUPP)(ControlDefUPP userUPP) { (void)userUPP; }
SInt32 (InvokeControlDefUPP)(SInt16 varCode, ControlRef theControl, ControlDefProcMessage message, SInt32 param, ControlDefUPP userUPP) { return (*(ControlDefProcPtr)userUPP)(varCode, theControl, message, param); }

ControlEditTextValidationUPP (NewControlEditTextValidationUPP)(ControlEditTextValidationProcPtr userRoutine) { return (ControlEditTextValidationUPP)userRoutine; }
void (DisposeControlEditTextValidationUPP)(ControlEditTextValidationUPP userUPP) { (void)userUPP; }
void (InvokeControlEditTextValidationUPP)(ControlRef control, ControlEditTextValidationUPP userUPP) { (*(ControlEditTextValidationProcPtr)userUPP)(control); }

ControlKeyFilterUPP (NewControlKeyFilterUPP)(ControlKeyFilterProcPtr userRoutine) { return (ControlKeyFilterUPP)userRoutine; }
void (DisposeControlKeyFilterUPP)(ControlKeyFilterUPP userUPP) { (void)userUPP; }
ControlKeyFilterResult (InvokeControlKeyFilterUPP)(ControlRef theControl, SInt16 *keyCode, SInt16 *charCode, EventModifiers *modifiers, ControlKeyFilterUPP userUPP) { return (*(ControlKeyFilterProcPtr)userUPP)(theControl, keyCode, charCode, modifiers); }

ControlUserPaneActivateUPP (NewControlUserPaneActivateUPP)(ControlUserPaneActivateProcPtr userRoutine) { return (ControlUserPaneActivateUPP)userRoutine; }
void (DisposeControlUserPaneActivateUPP)(ControlUserPaneActivateUPP userUPP) { (void)userUPP; }
void (InvokeControlUserPaneActivateUPP)(ControlRef control, Boolean activating, ControlUserPaneActivateUPP userUPP) { (*(ControlUserPaneActivateProcPtr)userUPP)(control, activating); }

ControlUserPaneBackgroundUPP (NewControlUserPaneBackgroundUPP)(ControlUserPaneBackgroundProcPtr userRoutine) { return (ControlUserPaneBackgroundUPP)userRoutine; }
void (DisposeControlUserPaneBackgroundUPP)(ControlUserPaneBackgroundUPP userUPP) { (void)userUPP; }
void (InvokeControlUserPaneBackgroundUPP)(ControlRef control, ControlBackgroundPtr info, ControlUserPaneBackgroundUPP userUPP) { (*(ControlUserPaneBackgroundProcPtr)userUPP)(control, info); }

ControlUserPaneDrawUPP (NewControlUserPaneDrawUPP)(ControlUserPaneDrawProcPtr userRoutine) { return (ControlUserPaneDrawUPP)userRoutine; }
void (DisposeControlUserPaneDrawUPP)(ControlUserPaneDrawUPP userUPP) { (void)userUPP; }
void (InvokeControlUserPaneDrawUPP)(ControlRef control, ControlPartCode part, ControlUserPaneDrawUPP userUPP) { (*(ControlUserPaneDrawProcPtr)userUPP)(control, part); }

ControlUserPaneFocusUPP (NewControlUserPaneFocusUPP)(ControlUserPaneFocusProcPtr userRoutine) { return (ControlUserPaneFocusUPP)userRoutine; }
void (DisposeControlUserPaneFocusUPP)(ControlUserPaneFocusUPP userUPP) { (void)userUPP; }
ControlPartCode (InvokeControlUserPaneFocusUPP)(ControlRef control, ControlFocusPart action, ControlUserPaneFocusUPP userUPP) { return (*(ControlUserPaneFocusProcPtr)userUPP)(control, action); }

ControlUserPaneHitTestUPP (NewControlUserPaneHitTestUPP)(ControlUserPaneHitTestProcPtr userRoutine) { return (ControlUserPaneHitTestUPP)userRoutine; }
void (DisposeControlUserPaneHitTestUPP)(ControlUserPaneHitTestUPP userUPP) { (void)userUPP; }
ControlPartCode (InvokeControlUserPaneHitTestUPP)(ControlRef control, Point where, ControlUserPaneHitTestUPP userUPP) { return (*(ControlUserPaneHitTestProcPtr)userUPP)(control, where); }

ControlUserPaneIdleUPP (NewControlUserPaneIdleUPP)(ControlUserPaneIdleProcPtr userRoutine) { return (ControlUserPaneIdleUPP)userRoutine; }
void (DisposeControlUserPaneIdleUPP)(ControlUserPaneIdleUPP userUPP) { (void)userUPP; }
void (InvokeControlUserPaneIdleUPP)(ControlRef control, ControlUserPaneIdleUPP userUPP) { (*(ControlUserPaneIdleProcPtr)userUPP)(control); }

ControlUserPaneKeyDownUPP (NewControlUserPaneKeyDownUPP)(ControlUserPaneKeyDownProcPtr userRoutine) { return (ControlUserPaneKeyDownUPP)userRoutine; }
void (DisposeControlUserPaneKeyDownUPP)(ControlUserPaneKeyDownUPP userUPP) { (void)userUPP; }
ControlPartCode (InvokeControlUserPaneKeyDownUPP)(ControlRef control, SInt16 keyCode, SInt16 charCode, SInt16 modifiers, ControlUserPaneKeyDownUPP userUPP) { return (*(ControlUserPaneKeyDownProcPtr)userUPP)(control, keyCode, charCode, modifiers); }

ControlUserPaneTrackingUPP (NewControlUserPaneTrackingUPP)(ControlUserPaneTrackingProcPtr userRoutine) { return (ControlUserPaneTrackingUPP)userRoutine; }
void (DisposeControlUserPaneTrackingUPP)(ControlUserPaneTrackingUPP userUPP) { (void)userUPP; }
ControlPartCode (InvokeControlUserPaneTrackingUPP)(ControlRef control, Point startPt, ControlActionUPP actionProc, ControlUserPaneTrackingUPP userUPP) { return (*(ControlUserPaneTrackingProcPtr)userUPP)(control, startPt, actionProc); }

DataBrowserAcceptDragUPP (NewDataBrowserAcceptDragUPP)(DataBrowserAcceptDragProcPtr userRoutine) { return (DataBrowserAcceptDragUPP)userRoutine; }
void (DisposeDataBrowserAcceptDragUPP)(DataBrowserAcceptDragUPP userUPP) { (void)userUPP; }
Boolean (InvokeDataBrowserAcceptDragUPP)(ControlRef browser, DragReference theDrag, DataBrowserItemID item, DataBrowserAcceptDragUPP userUPP) { return (*(DataBrowserAcceptDragProcPtr)userUPP)(browser, theDrag, item); }

DataBrowserAddDragItemUPP (NewDataBrowserAddDragItemUPP)(DataBrowserAddDragItemProcPtr userRoutine) { return (DataBrowserAddDragItemUPP)userRoutine; }
void (DisposeDataBrowserAddDragItemUPP)(DataBrowserAddDragItemUPP userUPP) { (void)userUPP; }
Boolean (InvokeDataBrowserAddDragItemUPP)(ControlRef browser, DragReference theDrag, DataBrowserItemID item, ItemReference *itemRef, DataBrowserAddDragItemUPP userUPP) { return (*(DataBrowserAddDragItemProcPtr)userUPP)(browser, theDrag, item, itemRef); }

DataBrowserDrawItemUPP (NewDataBrowserDrawItemUPP)(DataBrowserDrawItemProcPtr userRoutine) { return (DataBrowserDrawItemUPP)userRoutine; }
void (DisposeDataBrowserDrawItemUPP)(DataBrowserDrawItemUPP userUPP) { (void)userUPP; }
void (InvokeDataBrowserDrawItemUPP)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserItemState itemState, const Rect *theRect, SInt16 gdDepth, Boolean colorDevice, DataBrowserDrawItemUPP userUPP) { (*(DataBrowserDrawItemProcPtr)userUPP)(browser, item, property, itemState, theRect, gdDepth, colorDevice); }

DataBrowserEditItemUPP (NewDataBrowserEditItemUPP)(DataBrowserEditItemProcPtr userRoutine) { return (DataBrowserEditItemUPP)userRoutine; }
void (DisposeDataBrowserEditItemUPP)(DataBrowserEditItemUPP userUPP) { (void)userUPP; }
Boolean (InvokeDataBrowserEditItemUPP)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, CFStringRef theString, Rect *maxEditTextRect, Boolean *shrinkToFit, DataBrowserEditItemUPP userUPP) { return (*(DataBrowserEditItemProcPtr)userUPP)(browser, item, property, theString, maxEditTextRect, shrinkToFit); }

DataBrowserGetContextualMenuUPP (NewDataBrowserGetContextualMenuUPP)(DataBrowserGetContextualMenuProcPtr userRoutine) { return (DataBrowserGetContextualMenuUPP)userRoutine; }
void (DisposeDataBrowserGetContextualMenuUPP)(DataBrowserGetContextualMenuUPP userUPP) { (void)userUPP; }
void (InvokeDataBrowserGetContextualMenuUPP)(ControlRef browser, MenuRef *menu, UInt32 *helpType, CFStringRef *helpItemString, AEDesc *selection, DataBrowserGetContextualMenuUPP userUPP) { (*(DataBrowserGetContextualMenuProcPtr)userUPP)(browser, menu, helpType, helpItemString, selection); }

DataBrowserHitTestUPP (NewDataBrowserHitTestUPP)(DataBrowserHitTestProcPtr userRoutine) { return (DataBrowserHitTestUPP)userRoutine; }
void (DisposeDataBrowserHitTestUPP)(DataBrowserHitTestUPP userUPP) { (void)userUPP; }
Boolean (InvokeDataBrowserHitTestUPP)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, const Rect *mouseRect, DataBrowserHitTestUPP userUPP) { return (*(DataBrowserHitTestProcPtr)userUPP)(browser, itemID, property, theRect, mouseRect); }

DataBrowserItemAcceptDragUPP (NewDataBrowserItemAcceptDragUPP)(DataBrowserItemAcceptDragProcPtr userRoutine) { return (DataBrowserItemAcceptDragUPP)userRoutine; }
void (DisposeDataBrowserItemAcceptDragUPP)(DataBrowserItemAcceptDragUPP userUPP) { (void)userUPP; }
DataBrowserDragFlags (InvokeDataBrowserItemAcceptDragUPP)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, DragReference theDrag, DataBrowserItemAcceptDragUPP userUPP) { return (*(DataBrowserItemAcceptDragProcPtr)userUPP)(browser, itemID, property, theRect, theDrag); }

DataBrowserItemCompareUPP (NewDataBrowserItemCompareUPP)(DataBrowserItemCompareProcPtr userRoutine) { return (DataBrowserItemCompareUPP)userRoutine; }
void (DisposeDataBrowserItemCompareUPP)(DataBrowserItemCompareUPP userUPP) { (void)userUPP; }
Boolean (InvokeDataBrowserItemCompareUPP)(ControlRef browser, DataBrowserItemID itemOne, DataBrowserItemID itemTwo, DataBrowserPropertyID sortProperty, DataBrowserItemCompareUPP userUPP) { return (*(DataBrowserItemCompareProcPtr)userUPP)(browser, itemOne, itemTwo, sortProperty); }

DataBrowserItemDataUPP (NewDataBrowserItemDataUPP)(DataBrowserItemDataProcPtr userRoutine) { return (DataBrowserItemDataUPP)userRoutine; }
void (DisposeDataBrowserItemDataUPP)(DataBrowserItemDataUPP userUPP) { (void)userUPP; }
OSStatus (InvokeDataBrowserItemDataUPP)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserItemDataRef itemData, Boolean setValue, DataBrowserItemDataUPP userUPP) { return (*(DataBrowserItemDataProcPtr)userUPP)(browser, item, property, itemData, setValue); }

DataBrowserItemDragRgnUPP (NewDataBrowserItemDragRgnUPP)(DataBrowserItemDragRgnProcPtr userRoutine) { return (DataBrowserItemDragRgnUPP)userRoutine; }
void (DisposeDataBrowserItemDragRgnUPP)(DataBrowserItemDragRgnUPP userUPP) { (void)userUPP; }
void (InvokeDataBrowserItemDragRgnUPP)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, RgnHandle dragRgn, DataBrowserItemDragRgnUPP userUPP) { (*(DataBrowserItemDragRgnProcPtr)userUPP)(browser, itemID, property, theRect, dragRgn); }

DataBrowserItemHelpContentUPP (NewDataBrowserItemHelpContentUPP)(DataBrowserItemHelpContentProcPtr userRoutine) { return (DataBrowserItemHelpContentUPP)userRoutine; }
void (DisposeDataBrowserItemHelpContentUPP)(DataBrowserItemHelpContentUPP userUPP) { (void)userUPP; }
void (InvokeDataBrowserItemHelpContentUPP)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, DataBrowserItemHelpContentUPP userUPP) { (*(DataBrowserItemHelpContentProcPtr)userUPP)(browser, item, property, inRequest, outContentProvided, ioHelpContent); }

DataBrowserItemNotificationUPP (NewDataBrowserItemNotificationUPP)(DataBrowserItemNotificationProcPtr userRoutine) { return (DataBrowserItemNotificationUPP)userRoutine; }
void (DisposeDataBrowserItemNotificationUPP)(DataBrowserItemNotificationUPP userUPP) { (void)userUPP; }
void (InvokeDataBrowserItemNotificationUPP)(ControlRef browser, DataBrowserItemID item, DataBrowserItemNotification message, DataBrowserItemNotificationUPP userUPP) { (*(DataBrowserItemNotificationProcPtr)userUPP)(browser, item, message); }

DataBrowserItemNotificationWithItemUPP (NewDataBrowserItemNotificationWithItemUPP)(DataBrowserItemNotificationWithItemProcPtr userRoutine) { return (DataBrowserItemNotificationWithItemUPP)userRoutine; }
void (DisposeDataBrowserItemNotificationWithItemUPP)(DataBrowserItemNotificationWithItemUPP userUPP) { (void)userUPP; }
void (InvokeDataBrowserItemNotificationWithItemUPP)(ControlRef browser, DataBrowserItemID item, DataBrowserItemNotification message, DataBrowserItemDataRef itemData, DataBrowserItemNotificationWithItemUPP userUPP) { (*(DataBrowserItemNotificationWithItemProcPtr)userUPP)(browser, item, message, itemData); }

DataBrowserItemReceiveDragUPP (NewDataBrowserItemReceiveDragUPP)(DataBrowserItemReceiveDragProcPtr userRoutine) { return (DataBrowserItemReceiveDragUPP)userRoutine; }
void (DisposeDataBrowserItemReceiveDragUPP)(DataBrowserItemReceiveDragUPP userUPP) { (void)userUPP; }
Boolean (InvokeDataBrowserItemReceiveDragUPP)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, DataBrowserDragFlags dragFlags, DragReference theDrag, DataBrowserItemReceiveDragUPP userUPP) { return (*(DataBrowserItemReceiveDragProcPtr)userUPP)(browser, itemID, property, dragFlags, theDrag); }

DataBrowserItemUPP (NewDataBrowserItemUPP)(DataBrowserItemProcPtr userRoutine) { return (DataBrowserItemUPP)userRoutine; }
void (DisposeDataBrowserItemUPP)(DataBrowserItemUPP userUPP) { (void)userUPP; }
void (InvokeDataBrowserItemUPP)(DataBrowserItemID item, DataBrowserItemState state, void *clientData, DataBrowserItemUPP userUPP) { (*(DataBrowserItemProcPtr)userUPP)(item, state, clientData); }

DataBrowserPostProcessDragUPP (NewDataBrowserPostProcessDragUPP)(DataBrowserPostProcessDragProcPtr userRoutine) { return (DataBrowserPostProcessDragUPP)userRoutine; }
void (DisposeDataBrowserPostProcessDragUPP)(DataBrowserPostProcessDragUPP userUPP) { (void)userUPP; }
void (InvokeDataBrowserPostProcessDragUPP)(ControlRef browser, DragReference theDrag, OSStatus trackDragResult, DataBrowserPostProcessDragUPP userUPP) { (*(DataBrowserPostProcessDragProcPtr)userUPP)(browser, theDrag, trackDragResult); }

DataBrowserReceiveDragUPP (NewDataBrowserReceiveDragUPP)(DataBrowserReceiveDragProcPtr userRoutine) { return (DataBrowserReceiveDragUPP)userRoutine; }
void (DisposeDataBrowserReceiveDragUPP)(DataBrowserReceiveDragUPP userUPP) { (void)userUPP; }
Boolean (InvokeDataBrowserReceiveDragUPP)(ControlRef browser, DragReference theDrag, DataBrowserItemID item, DataBrowserReceiveDragUPP userUPP) { return (*(DataBrowserReceiveDragProcPtr)userUPP)(browser, theDrag, item); }

DataBrowserSelectContextualMenuUPP (NewDataBrowserSelectContextualMenuUPP)(DataBrowserSelectContextualMenuProcPtr userRoutine) { return (DataBrowserSelectContextualMenuUPP)userRoutine; }
void (DisposeDataBrowserSelectContextualMenuUPP)(DataBrowserSelectContextualMenuUPP userUPP) { (void)userUPP; }
void (InvokeDataBrowserSelectContextualMenuUPP)(ControlRef browser, MenuRef menu, UInt32 selectionType, SInt16 menuID, MenuItemIndex menuItem, DataBrowserSelectContextualMenuUPP userUPP) { (*(DataBrowserSelectContextualMenuProcPtr)userUPP)(browser, menu, selectionType, menuID, menuItem); }

DataBrowserTrackingUPP (NewDataBrowserTrackingUPP)(DataBrowserTrackingProcPtr userRoutine) { return (DataBrowserTrackingUPP)userRoutine; }
void (DisposeDataBrowserTrackingUPP)(DataBrowserTrackingUPP userUPP) { (void)userUPP; }
DataBrowserTrackingResult (InvokeDataBrowserTrackingUPP)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, Point startPt, EventModifiers modifiers, DataBrowserTrackingUPP userUPP) { return (*(DataBrowserTrackingProcPtr)userUPP)(browser, itemID, property, theRect, startPt, modifiers); }

DragDrawingUPP (NewDragDrawingUPP)(DragDrawingProcPtr userRoutine) { return (DragDrawingUPP)userRoutine; }
void (DisposeDragDrawingUPP)(DragDrawingUPP userUPP) { (void)userUPP; }
OSErr (InvokeDragDrawingUPP)(DragRegionMessage message, RgnHandle showRegion, Point showOrigin, RgnHandle hideRegion, Point hideOrigin, void *dragDrawingRefCon, DragRef theDrag, DragDrawingUPP userUPP) { return (*(DragDrawingProcPtr)userUPP)(message, showRegion, showOrigin, hideRegion, hideOrigin, dragDrawingRefCon, theDrag); }

DragInputUPP (NewDragInputUPP)(DragInputProcPtr userRoutine) { return (DragInputUPP)userRoutine; }
void (DisposeDragInputUPP)(DragInputUPP userUPP) { (void)userUPP; }
OSErr (InvokeDragInputUPP)(Point *mouse, SInt16 *modifiers, void *dragInputRefCon, DragRef theDrag, DragInputUPP userUPP) { return (*(DragInputProcPtr)userUPP)(mouse, modifiers, dragInputRefCon, theDrag); }

DragReceiveHandlerUPP (NewDragReceiveHandlerUPP)(DragReceiveHandlerProcPtr userRoutine) { return (DragReceiveHandlerUPP)userRoutine; }
void (DisposeDragReceiveHandlerUPP)(DragReceiveHandlerUPP userUPP) { (void)userUPP; }
OSErr (InvokeDragReceiveHandlerUPP)(WindowRef theWindow, void *handlerRefCon, DragRef theDrag, DragReceiveHandlerUPP userUPP) { return (*(DragReceiveHandlerProcPtr)userUPP)(theWindow, handlerRefCon, theDrag); }

DragSendDataUPP (NewDragSendDataUPP)(DragSendDataProcPtr userRoutine) { return (DragSendDataUPP)userRoutine; }
void (DisposeDragSendDataUPP)(DragSendDataUPP userUPP) { (void)userUPP; }
OSErr (InvokeDragSendDataUPP)(FlavorType theType, void *dragSendRefCon, DragItemRef theItemRef, DragRef theDrag, DragSendDataUPP userUPP) { return (*(DragSendDataProcPtr)userUPP)(theType, dragSendRefCon, theItemRef, theDrag); }

DragTrackingHandlerUPP (NewDragTrackingHandlerUPP)(DragTrackingHandlerProcPtr userRoutine) { return (DragTrackingHandlerUPP)userRoutine; }
void (DisposeDragTrackingHandlerUPP)(DragTrackingHandlerUPP userUPP) { (void)userUPP; }
OSErr (InvokeDragTrackingHandlerUPP)(DragTrackingMessage message, WindowRef theWindow, void *handlerRefCon, DragRef theDrag, DragTrackingHandlerUPP userUPP) { return (*(DragTrackingHandlerProcPtr)userUPP)(message, theWindow, handlerRefCon, theDrag); }

DrawHookUPP (NewDrawHookUPP)(DrawHookProcPtr userRoutine) { return (DrawHookUPP)userRoutine; }
void (DisposeDrawHookUPP)(DrawHookUPP userUPP) { (void)userUPP; }
void (InvokeDrawHookUPP)(unsigned short textOffset, unsigned short drawLen, void *textBufferPtr, TEPtr pTE, TEHandle hTE, DrawHookUPP userUPP) { (*(DrawHookProcPtr)userUPP)(textOffset, drawLen, textBufferPtr, pTE, hTE); }

EOLHookUPP (NewEOLHookUPP)(EOLHookProcPtr userRoutine) { return (EOLHookUPP)userRoutine; }
void (DisposeEOLHookUPP)(EOLHookUPP userUPP) { (void)userUPP; }
Boolean (InvokeEOLHookUPP)(char theChar, TEPtr pTE, TEHandle hTE, EOLHookUPP userUPP) { return (*(EOLHookProcPtr)userUPP)(theChar, pTE, hTE); }

EditUnicodePostUpdateUPP (NewEditUnicodePostUpdateUPP)(EditUnicodePostUpdateProcPtr userRoutine) { return (EditUnicodePostUpdateUPP)userRoutine; }
void (DisposeEditUnicodePostUpdateUPP)(EditUnicodePostUpdateUPP userUPP) { (void)userUPP; }
Boolean (InvokeEditUnicodePostUpdateUPP)(UniCharArrayHandle uniText, UniCharCount uniTextLength, UniCharArrayOffset iStartOffset, UniCharArrayOffset iEndOffset, void *refcon, EditUnicodePostUpdateUPP userUPP) { return (*(EditUnicodePostUpdateProcPtr)userUPP)(uniText, uniTextLength, iStartOffset, iEndOffset, refcon); }

EventComparatorUPP (NewEventComparatorUPP)(EventComparatorProcPtr userRoutine) { return (EventComparatorUPP)userRoutine; }
void (DisposeEventComparatorUPP)(EventComparatorUPP userUPP) { (void)userUPP; }
Boolean (InvokeEventComparatorUPP)(EventRef inEvent, void *inCompareData, EventComparatorUPP userUPP) { return (*(EventComparatorProcPtr)userUPP)(inEvent, inCompareData); }

EventHandlerUPP (NewEventHandlerUPP)(EventHandlerProcPtr userRoutine) { return (EventHandlerUPP)userRoutine; }
void (DisposeEventHandlerUPP)(EventHandlerUPP userUPP) { (void)userUPP; }
OSStatus (InvokeEventHandlerUPP)(EventHandlerCallRef inHandlerCallRef, EventRef inEvent, void *inUserData, EventHandlerUPP userUPP) { return (*(EventHandlerProcPtr)userUPP)(inHandlerCallRef, inEvent, inUserData); }

EventLoopIdleTimerUPP (NewEventLoopIdleTimerUPP)(EventLoopIdleTimerProcPtr userRoutine) { return (EventLoopIdleTimerUPP)userRoutine; }
void (DisposeEventLoopIdleTimerUPP)(EventLoopIdleTimerUPP userUPP) { (void)userUPP; }
void (InvokeEventLoopIdleTimerUPP)(EventLoopTimerRef inTimer, EventLoopIdleTimerMessage inState, void *inUserData, EventLoopIdleTimerUPP userUPP) { (*(EventLoopIdleTimerProcPtr)userUPP)(inTimer, inState, inUserData); }

EventLoopTimerUPP (NewEventLoopTimerUPP)(EventLoopTimerProcPtr userRoutine) { return (EventLoopTimerUPP)userRoutine; }
void (DisposeEventLoopTimerUPP)(EventLoopTimerUPP userUPP) { (void)userUPP; }
void (InvokeEventLoopTimerUPP)(EventLoopTimerRef inTimer, void *inUserData, EventLoopTimerUPP userUPP) { (*(EventLoopTimerProcPtr)userUPP)(inTimer, inUserData); }

GetScrapDataUPP (NewGetScrapDataUPP)(GetScrapDataProcPtr userRoutine) { return (GetScrapDataUPP)userRoutine; }
void (DisposeGetScrapDataUPP)(GetScrapDataUPP userUPP) { (void)userUPP; }
OSErr (InvokeGetScrapDataUPP)(ScrapType requestedFormat, Handle dataH, void *srcDataGetterRefCon, GetScrapDataUPP userUPP) { return (*(GetScrapDataProcPtr)userUPP)(requestedFormat, dataH, srcDataGetterRefCon); }

HMControlContentUPP (NewHMControlContentUPP)(HMControlContentProcPtr userRoutine) { return (HMControlContentUPP)userRoutine; }
void (DisposeHMControlContentUPP)(HMControlContentUPP userUPP) { (void)userUPP; }
OSStatus (InvokeHMControlContentUPP)(ControlRef inControl, Point inGlobalMouse, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMControlContentUPP userUPP) { return (*(HMControlContentProcPtr)userUPP)(inControl, inGlobalMouse, inRequest, outContentProvided, ioHelpContent); }

HMMenuItemContentUPP (NewHMMenuItemContentUPP)(HMMenuItemContentProcPtr userRoutine) { return (HMMenuItemContentUPP)userRoutine; }
void (DisposeHMMenuItemContentUPP)(HMMenuItemContentUPP userUPP) { (void)userUPP; }
OSStatus (InvokeHMMenuItemContentUPP)(const MenuTrackingData *inTrackingData, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMMenuItemContentUPP userUPP) { return (*(HMMenuItemContentProcPtr)userUPP)(inTrackingData, inRequest, outContentProvided, ioHelpContent); }

HMMenuTitleContentUPP (NewHMMenuTitleContentUPP)(HMMenuTitleContentProcPtr userRoutine) { return (HMMenuTitleContentUPP)userRoutine; }
void (DisposeHMMenuTitleContentUPP)(HMMenuTitleContentUPP userUPP) { (void)userUPP; }
OSStatus (InvokeHMMenuTitleContentUPP)(MenuRef inMenu, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMMenuTitleContentUPP userUPP) { return (*(HMMenuTitleContentProcPtr)userUPP)(inMenu, inRequest, outContentProvided, ioHelpContent); }

HMWindowContentUPP (NewHMWindowContentUPP)(HMWindowContentProcPtr userRoutine) { return (HMWindowContentUPP)userRoutine; }
void (DisposeHMWindowContentUPP)(HMWindowContentUPP userUPP) { (void)userUPP; }
OSStatus (InvokeHMWindowContentUPP)(WindowRef inWindow, Point inGlobalMouse, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMWindowContentUPP userUPP) { return (*(HMWindowContentProcPtr)userUPP)(inWindow, inGlobalMouse, inRequest, outContentProvided, ioHelpContent); }

HighHookUPP (NewHighHookUPP)(HighHookProcPtr userRoutine) { return (HighHookUPP)userRoutine; }
void (DisposeHighHookUPP)(HighHookUPP userUPP) { (void)userUPP; }
void (InvokeHighHookUPP)(const Rect *r, TEPtr pTE, HighHookUPP userUPP) { (*(HighHookProcPtr)userUPP)(r, pTE); }

HitTestHookUPP (NewHitTestHookUPP)(HitTestHookProcPtr userRoutine) { return (HitTestHookUPP)userRoutine; }
void (DisposeHitTestHookUPP)(HitTestHookUPP userUPP) { (void)userUPP; }
Boolean (InvokeHitTestHookUPP)(unsigned short styleRunLen, unsigned short styleRunOffset, unsigned short slop, void *textBufferPtr, TEPtr pTE, TEHandle hTE, unsigned short *pixelWidth, unsigned short *charOffset, Boolean *pixelInChar, HitTestHookUPP userUPP) { return (*(HitTestHookProcPtr)userUPP)(styleRunLen, styleRunOffset, slop, textBufferPtr, pTE, hTE, pixelWidth, charOffset, pixelInChar); }

IndexToStringUPP (NewIndexToStringUPP)(IndexToStringProcPtr userRoutine) { return (IndexToStringUPP)userRoutine; }
void (DisposeIndexToStringUPP)(IndexToStringUPP userUPP) { (void)userUPP; }
Boolean (InvokeIndexToStringUPP)(short item, ScriptCode *itemsScript, StringPtr *itemsStringPtr, void *yourDataPtr, IndexToStringUPP userUPP) { return (*(IndexToStringProcPtr)userUPP)(item, itemsScript, itemsStringPtr, yourDataPtr); }

MenuDefUPP (NewMenuDefUPP)(MenuDefProcPtr userRoutine) { return (MenuDefUPP)userRoutine; }
void (DisposeMenuDefUPP)(MenuDefUPP userUPP) { (void)userUPP; }
void (InvokeMenuDefUPP)(short message, MenuRef theMenu, Rect *menuRect, Point hitPt, short *whichItem, MenuDefUPP userUPP) { (*(MenuDefProcPtr)userUPP)(message, theMenu, menuRect, hitPt, whichItem); }

MenuItemDrawingUPP (NewMenuItemDrawingUPP)(MenuItemDrawingProcPtr userRoutine) { return (MenuItemDrawingUPP)userRoutine; }
void (DisposeMenuItemDrawingUPP)(MenuItemDrawingUPP userUPP) { (void)userUPP; }
void (InvokeMenuItemDrawingUPP)(const Rect *inBounds, SInt16 inDepth, Boolean inIsColorDevice, SRefCon inUserData, MenuItemDrawingUPP userUPP) { (*(MenuItemDrawingProcPtr)userUPP)(inBounds, inDepth, inIsColorDevice, inUserData); }

MenuTitleDrawingUPP (NewMenuTitleDrawingUPP)(MenuTitleDrawingProcPtr userRoutine) { return (MenuTitleDrawingUPP)userRoutine; }
void (DisposeMenuTitleDrawingUPP)(MenuTitleDrawingUPP userUPP) { (void)userUPP; }
void (InvokeMenuTitleDrawingUPP)(const Rect *inBounds, SInt16 inDepth, Boolean inIsColorDevice, SRefCon inUserData, MenuTitleDrawingUPP userUPP) { (*(MenuTitleDrawingProcPtr)userUPP)(inBounds, inDepth, inIsColorDevice, inUserData); }

ModalFilterUPP (NewModalFilterUPP)(ModalFilterProcPtr userRoutine) { return (ModalFilterUPP)userRoutine; }
void (DisposeModalFilterUPP)(ModalFilterUPP userUPP) { (void)userUPP; }
Boolean (InvokeModalFilterUPP)(DialogRef theDialog, EventRecord *theEvent, DialogItemIndex *itemHit, ModalFilterUPP userUPP) { return (*(ModalFilterProcPtr)userUPP)(theDialog, theEvent, itemHit); }

ModalFilterYDUPP (NewModalFilterYDUPP)(ModalFilterYDProcPtr userRoutine) { return (ModalFilterYDUPP)userRoutine; }
void (DisposeModalFilterYDUPP)(ModalFilterYDUPP userUPP) { (void)userUPP; }
Boolean (InvokeModalFilterYDUPP)(DialogRef theDialog, EventRecord *theEvent, short *itemHit, void *yourDataPtr, ModalFilterYDUPP userUPP) { return (*(ModalFilterYDProcPtr)userUPP)(theDialog, theEvent, itemHit, yourDataPtr); }

NMUPP (NewNMUPP)(NMProcPtr userRoutine) { return (NMUPP)userRoutine; }
void (DisposeNMUPP)(NMUPP userUPP) { (void)userUPP; }
void (InvokeNMUPP)(NMRecPtr nmReqPtr, NMUPP userUPP) { (*(NMProcPtr)userUPP)(nmReqPtr); }

NWidthHookUPP (NewNWidthHookUPP)(NWidthHookProcPtr userRoutine) { return (NWidthHookUPP)userRoutine; }
void (DisposeNWidthHookUPP)(NWidthHookUPP userUPP) { (void)userUPP; }
unsigned short (InvokeNWidthHookUPP)(unsigned short styleRunLen, unsigned short styleRunOffset, short slop, short direction, void *textBufferPtr, short *lineStart, TEPtr pTE, TEHandle hTE, NWidthHookUPP userUPP) { return (*(NWidthHookProcPtr)userUPP)(styleRunLen, styleRunOffset, slop, direction, textBufferPtr, lineStart, pTE, hTE); }

TEDoTextUPP (NewTEDoTextUPP)(TEDoTextProcPtr userRoutine) { return (TEDoTextUPP)userRoutine; }
void (DisposeTEDoTextUPP)(TEDoTextUPP userUPP) { (void)userUPP; }
void (InvokeTEDoTextUPP)(TEPtr pTE, unsigned short firstChar, unsigned short lastChar, short selector, GrafPtr *currentGrafPort, short *charPosition, TEDoTextUPP userUPP) { (*(TEDoTextProcPtr)userUPP)(pTE, firstChar, lastChar, selector, currentGrafPort, charPosition); }

TEFindWordUPP (NewTEFindWordUPP)(TEFindWordProcPtr userRoutine) { return (TEFindWordUPP)userRoutine; }
void (DisposeTEFindWordUPP)(TEFindWordUPP userUPP) { (void)userUPP; }
void (InvokeTEFindWordUPP)(unsigned short currentPos, short caller, TEPtr pTE, TEHandle hTE, unsigned short *wordStart, unsigned short *wordEnd, TEFindWordUPP userUPP) { (*(TEFindWordProcPtr)userUPP)(currentPos, caller, pTE, hTE, wordStart, wordEnd); }

TERecalcUPP (NewTERecalcUPP)(TERecalcProcPtr userRoutine) { return (TERecalcUPP)userRoutine; }
void (DisposeTERecalcUPP)(TERecalcUPP userUPP) { (void)userUPP; }
void (InvokeTERecalcUPP)(TEPtr pTE, unsigned short changeLength, unsigned short *lineStart, unsigned short *firstChar, unsigned short *lastChar, TERecalcUPP userUPP) { (*(TERecalcProcPtr)userUPP)(pTE, changeLength, lineStart, firstChar, lastChar); }

TSMTEPostUpdateUPP (NewTSMTEPostUpdateUPP)(TSMTEPostUpdateProcPtr userRoutine) { return (TSMTEPostUpdateUPP)userRoutine; }
void (DisposeTSMTEPostUpdateUPP)(TSMTEPostUpdateUPP userUPP) { (void)userUPP; }
void (InvokeTSMTEPostUpdateUPP)(TEHandle textH, long fixLen, long inputAreaStart, long inputAreaEnd, long pinStart, long pinEnd, long refCon, TSMTEPostUpdateUPP userUPP) { (*(TSMTEPostUpdateProcPtr)userUPP)(textH, fixLen, inputAreaStart, inputAreaEnd, pinStart, pinEnd, refCon); }

TSMTEPreUpdateUPP (NewTSMTEPreUpdateUPP)(TSMTEPreUpdateProcPtr userRoutine) { return (TSMTEPreUpdateUPP)userRoutine; }
void (DisposeTSMTEPreUpdateUPP)(TSMTEPreUpdateUPP userUPP) { (void)userUPP; }
void (InvokeTSMTEPreUpdateUPP)(TEHandle textH, long refCon, TSMTEPreUpdateUPP userUPP) { (*(TSMTEPreUpdateProcPtr)userUPP)(textH, refCon); }

TXNActionKeyMapperUPP (NewTXNActionKeyMapperUPP)(TXNActionKeyMapperProcPtr userRoutine) { return (TXNActionKeyMapperUPP)userRoutine; }
void (DisposeTXNActionKeyMapperUPP)(TXNActionKeyMapperUPP userUPP) { (void)userUPP; }
CFStringRef (InvokeTXNActionKeyMapperUPP)(TXNActionKey actionKey, UInt32 commandID, TXNActionKeyMapperUPP userUPP) { return (*(TXNActionKeyMapperProcPtr)userUPP)(actionKey, commandID); }

TXNActionNameMapperUPP (NewTXNActionNameMapperUPP)(TXNActionNameMapperProcPtr userRoutine) { return (TXNActionNameMapperUPP)userRoutine; }
void (DisposeTXNActionNameMapperUPP)(TXNActionNameMapperUPP userUPP) { (void)userUPP; }
CFStringRef (InvokeTXNActionNameMapperUPP)(CFStringRef actionName, UInt32 commandID, void *inUserData, TXNActionNameMapperUPP userUPP) { return (*(TXNActionNameMapperProcPtr)userUPP)(actionName, commandID, inUserData); }

TXNContextualMenuSetupUPP (NewTXNContextualMenuSetupUPP)(TXNContextualMenuSetupProcPtr userRoutine) { return (TXNContextualMenuSetupUPP)userRoutine; }
void (DisposeTXNContextualMenuSetupUPP)(TXNContextualMenuSetupUPP userUPP) { (void)userUPP; }
void (InvokeTXNContextualMenuSetupUPP)(MenuRef iContextualMenu, TXNObject object, void *inUserData, TXNContextualMenuSetupUPP userUPP) { (*(TXNContextualMenuSetupProcPtr)userUPP)(iContextualMenu, object, inUserData); }

TXNFindUPP (NewTXNFindUPP)(TXNFindProcPtr userRoutine) { return (TXNFindUPP)userRoutine; }
void (DisposeTXNFindUPP)(TXNFindUPP userUPP) { (void)userUPP; }
OSStatus (InvokeTXNFindUPP)(const TXNMatchTextRecord *matchData, TXNDataType iDataType, TXNMatchOptions iMatchOptions, const void *iSearchTextPtr, TextEncoding encoding, TXNOffset absStartOffset, ByteCount searchTextLength, TXNOffset *oStartMatch, TXNOffset *oEndMatch, Boolean *ofound, URefCon refCon, TXNFindUPP userUPP) { return (*(TXNFindProcPtr)userUPP)(matchData, iDataType, iMatchOptions, iSearchTextPtr, encoding, absStartOffset, searchTextLength, oStartMatch, oEndMatch, ofound, refCon); }

TXNScrollInfoUPP (NewTXNScrollInfoUPP)(TXNScrollInfoProcPtr userRoutine) { return (TXNScrollInfoUPP)userRoutine; }
void (DisposeTXNScrollInfoUPP)(TXNScrollInfoUPP userUPP) { (void)userUPP; }
void (InvokeTXNScrollInfoUPP)(SInt32 iValue, SInt32 iMaximumValue, TXNScrollBarOrientation iScrollBarOrientation, SRefCon iRefCon, TXNScrollInfoUPP userUPP) { (*(TXNScrollInfoProcPtr)userUPP)(iValue, iMaximumValue, iScrollBarOrientation, iRefCon); }

TextWidthHookUPP (NewTextWidthHookUPP)(TextWidthHookProcPtr userRoutine) { return (TextWidthHookUPP)userRoutine; }
void (DisposeTextWidthHookUPP)(TextWidthHookUPP userUPP) { (void)userUPP; }
unsigned short (InvokeTextWidthHookUPP)(unsigned short textLen, unsigned short textOffset, void *textBufferPtr, TEPtr pTE, TEHandle hTE, TextWidthHookUPP userUPP) { return (*(TextWidthHookProcPtr)userUPP)(textLen, textOffset, textBufferPtr, pTE, hTE); }

ThemeButtonDrawUPP (NewThemeButtonDrawUPP)(ThemeButtonDrawProcPtr userRoutine) { return (ThemeButtonDrawUPP)userRoutine; }
void (DisposeThemeButtonDrawUPP)(ThemeButtonDrawUPP userUPP) { (void)userUPP; }
void (InvokeThemeButtonDrawUPP)(const Rect *bounds, ThemeButtonKind kind, const ThemeButtonDrawInfo *info, URefCon userData, SInt16 depth, Boolean isColorDev, ThemeButtonDrawUPP userUPP) { (*(ThemeButtonDrawProcPtr)userUPP)(bounds, kind, info, userData, depth, isColorDev); }

ThemeEraseUPP (NewThemeEraseUPP)(ThemeEraseProcPtr userRoutine) { return (ThemeEraseUPP)userRoutine; }
void (DisposeThemeEraseUPP)(ThemeEraseUPP userUPP) { (void)userUPP; }
void (InvokeThemeEraseUPP)(const Rect *bounds, URefCon eraseData, SInt16 depth, Boolean isColorDev, ThemeEraseUPP userUPP) { (*(ThemeEraseProcPtr)userUPP)(bounds, eraseData, depth, isColorDev); }

ThemeIteratorUPP (NewThemeIteratorUPP)(ThemeIteratorProcPtr userRoutine) { return (ThemeIteratorUPP)userRoutine; }
void (DisposeThemeIteratorUPP)(ThemeIteratorUPP userUPP) { (void)userUPP; }
Boolean (InvokeThemeIteratorUPP)(ConstStr255Param inFileName, SInt16 resID, Collection inThemeSettings, PRefCon inUserData, ThemeIteratorUPP userUPP) { return (*(ThemeIteratorProcPtr)userUPP)(inFileName, resID, inThemeSettings, inUserData); }

ThemeTabTitleDrawUPP (NewThemeTabTitleDrawUPP)(ThemeTabTitleDrawProcPtr userRoutine) { return (ThemeTabTitleDrawUPP)userRoutine; }
void (DisposeThemeTabTitleDrawUPP)(ThemeTabTitleDrawUPP userUPP) { (void)userUPP; }
void (InvokeThemeTabTitleDrawUPP)(const Rect *bounds, ThemeTabStyle style, ThemeTabDirection direction, SInt16 depth, Boolean isColorDev, URefCon userData, ThemeTabTitleDrawUPP userUPP) { (*(ThemeTabTitleDrawProcPtr)userUPP)(bounds, style, direction, depth, isColorDev, userData); }

UserItemUPP (NewUserItemUPP)(UserItemProcPtr userRoutine) { return (UserItemUPP)userRoutine; }
void (DisposeUserItemUPP)(UserItemUPP userUPP) { (void)userUPP; }
void (InvokeUserItemUPP)(DialogRef theDialog, DialogItemIndex itemNo, UserItemUPP userUPP) { (*(UserItemProcPtr)userUPP)(theDialog, itemNo); }

WidthHookUPP (NewWidthHookUPP)(WidthHookProcPtr userRoutine) { return (WidthHookUPP)userRoutine; }
void (DisposeWidthHookUPP)(WidthHookUPP userUPP) { (void)userUPP; }
unsigned short (InvokeWidthHookUPP)(unsigned short textLen, unsigned short textOffset, void *textBufferPtr, TEPtr pTE, TEHandle hTE, WidthHookUPP userUPP) { return (*(WidthHookProcPtr)userUPP)(textLen, textOffset, textBufferPtr, pTE, hTE); }

WindowPaintUPP (NewWindowPaintUPP)(WindowPaintProcPtr userRoutine) { return (WindowPaintUPP)userRoutine; }
void (DisposeWindowPaintUPP)(WindowPaintUPP userUPP) { (void)userUPP; }
OSStatus (InvokeWindowPaintUPP)(GDHandle device, GrafPtr qdContext, WindowRef window, RgnHandle inClientPaintRgn, RgnHandle outSystemPaintRgn, void *refCon, WindowPaintUPP userUPP) { return (*(WindowPaintProcPtr)userUPP)(device, qdContext, window, inClientPaintRgn, outSystemPaintRgn, refCon); }

WindowTitleDrawingUPP (NewWindowTitleDrawingUPP)(WindowTitleDrawingProcPtr userRoutine) { return (WindowTitleDrawingUPP)userRoutine; }
void (DisposeWindowTitleDrawingUPP)(WindowTitleDrawingUPP userUPP) { (void)userUPP; }
void (InvokeWindowTitleDrawingUPP)(const Rect *bounds, SInt16 depth, Boolean colorDevice, URefCon userData, WindowTitleDrawingUPP userUPP) { (*(WindowTitleDrawingProcPtr)userUPP)(bounds, depth, colorDevice, userData); }

#endif
