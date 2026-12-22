// Placeholder bodies for the 32-bit-only HIToolbox functions not written yet.
// Written by Scripts/hitoolbox-placeholders.py: do not edit.
#if !defined(__APPLE__) && !defined(__LP64__)
#include <HIToolbox/HIToolbox.h>
#include <stdio.h>
#include <stdlib.h>

/// unimpErr: what a routine that is not implemented returns.
static const OSStatus unimplemented = -4;

__attribute__((noreturn)) static void HIToolboxPlaceholder(const char *name) {
    fprintf(stderr, "HIToolbox: %s is not implemented\n", name);
    abort();
}

void (AXNotificationHIObjectNotify)(CFStringRef inNotification, HIObjectRef inHIObject, UInt64 inIdentifier) { HIToolboxPlaceholder(__func__); }
AXUIElementRef (AXUIElementCreateWithDataBrowserAndItemInfo)(ControlRef inDataBrowser, const DataBrowserAccessibilityItemInfo *inInfo) { HIToolboxPlaceholder(__func__); }
AXUIElementRef (AXUIElementCreateWithHIObjectAndIdentifier)(HIObjectRef inHIObject, UInt64 inIdentifier) { HIToolboxPlaceholder(__func__); }
OSStatus (AXUIElementGetDataBrowserItemInfo)(AXUIElementRef inElement, ControlRef inDataBrowser, UInt32 inDesiredInfoVersion, DataBrowserAccessibilityItemInfo *outInfo) { return unimplemented; }
HIObjectRef (AXUIElementGetHIObject)(AXUIElementRef inUIElement) { HIToolboxPlaceholder(__func__); }
void (AXUIElementGetIdentifier)(AXUIElementRef inUIElement, UInt64 *outIdentifier) { HIToolboxPlaceholder(__func__); }
MenuRef (AcquireRootMenu)(void) { HIToolboxPlaceholder(__func__); }
OSErr (ActivateControl)(ControlRef inControl) { return unimplemented; }
OSErr (ActivateTSMDocument)(TSMDocumentID idocID) { return unimplemented; }
ComponentResult (ActivateTextService)(ComponentInstance ts) { HIToolboxPlaceholder(__func__); }
OSStatus (ActivateWindow)(WindowRef inWindow, Boolean inActivate) { return unimplemented; }
WindowRef (ActiveNonFloatingWindow)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (AddDataBrowserItems)(ControlRef browser, DataBrowserItemID container, ItemCount numItems, const DataBrowserItemID *items, DataBrowserPropertyID preSortProperty) { return unimplemented; }
OSStatus (AddDataBrowserListViewColumn)(ControlRef browser, DataBrowserListViewColumnDesc *columnDesc, DataBrowserTableViewColumnIndex position) { return unimplemented; }
OSErr (AddDragItemFlavor)(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, const void *dataPtr, Size dataSize, FlavorFlags theFlags) { return unimplemented; }
OSErr (AdvanceKeyboardFocus)(WindowRef inWindow) { return unimplemented; }
DialogItemIndex (Alert)(SInt16 alertID, ModalFilterUPP modalFilter) { HIToolboxPlaceholder(__func__); }
void (AppendDITL)(DialogRef theDialog, Handle theHandle, DITLMethod method) { HIToolboxPlaceholder(__func__); }
OSErr (AppendDialogItemList)(DialogRef dialog, SInt16 ditlID, DITLMethod method) { return unimplemented; }
void (AppendMenu)(MenuRef menu, ConstStr255Param data) { HIToolboxPlaceholder(__func__); }
OSStatus (AppendMenuItemText)(MenuRef menu, ConstStr255Param inString) { return unimplemented; }
OSStatus (AppendMenuItemTextWithCFString)(MenuRef inMenu, CFStringRef inString, MenuItemAttributes inAttributes, MenuCommand inCommandID, MenuItemIndex *outNewItem) { return unimplemented; }
void (AppendResMenu)(MenuRef theMenu, ResType theType) { HIToolboxPlaceholder(__func__); }
OSStatus (ApplyThemeBackground)(ThemeBackgroundKind inKind, const Rect *bounds, ThemeDrawState inState, SInt16 inDepth, Boolean inColorDev) { return unimplemented; }
Boolean (AreFloatingWindowsVisible)(void) { HIToolboxPlaceholder(__func__); }
OSErr (AutoEmbedControl)(ControlRef inControl, WindowRef inWindow) { return unimplemented; }
OSStatus (AutoSizeDataBrowserListViewColumns)(ControlRef browser) { return unimplemented; }
OSErr (AutoSizeDialog)(DialogRef inDialog) { return unimplemented; }
OSStatus (BeginAppModalStateForWindow)(WindowRef inWindow) { return unimplemented; }
CGContextRef (BeginCGContextForApplicationDockTile)(void) { HIToolboxPlaceholder(__func__); }
CGrafPtr (BeginQDContextForApplicationDockTile)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (BeginThemeDragSound)(ThemeDragSoundKind kind) { return unimplemented; }
void (BeginUpdate)(WindowRef window) { HIToolboxPlaceholder(__func__); }
OSStatus (BeginWindowProxyDrag)(WindowRef window, DragRef *outNewDrag, RgnHandle outDragOutlineRgn) { return unimplemented; }
void (BringToFront)(WindowRef window) { HIToolboxPlaceholder(__func__); }
void (CalcMenuSize)(MenuRef theMenu) { HIToolboxPlaceholder(__func__); }
void (CalcVis)(WindowRef window) { HIToolboxPlaceholder(__func__); }
void (CalcVisBehind)(WindowRef startWindow, RgnHandle clobberedRgn) { HIToolboxPlaceholder(__func__); }
OSStatus (CallInScrapPromises)(void) { return unimplemented; }
OSErr (CanDocBeOpened)(const FSSpec *targetDocument, short appVRefNumHint, OSType appSignature, const FileType *nativeTypes, Boolean onlyNative, DocOpenMethod *howToOpen, FileTranslationSpec *howToTranslate) { return unimplemented; }
OSStatus (CancelMenuTracking)(MenuRef inRootMenu, Boolean inImmediate, UInt32 inDismissalReason) { return unimplemented; }
DialogItemIndex (CautionAlert)(SInt16 alertID, ModalFilterUPP modalFilter) { HIToolboxPlaceholder(__func__); }
OSStatus (ChangeControlPropertyAttributes)(ControlRef control, OSType propertyCreator, OSType propertyTag, OptionBits attributesToSet, OptionBits attributesToClear) { return unimplemented; }
OSErr (ChangeDragBehaviors)(DragRef theDrag, DragBehaviors inBehaviorsToSet, DragBehaviors inBehaviorsToClear) { return unimplemented; }
OSStatus (ChangeMenuAttributes)(MenuRef menu, MenuAttributes setTheseAttributes, MenuAttributes clearTheseAttributes) { return unimplemented; }
OSStatus (ChangeMenuItemAttributes)(MenuRef menu, MenuItemIndex item, MenuItemAttributes setTheseAttributes, MenuItemAttributes clearTheseAttributes) { return unimplemented; }
OSStatus (ChangeMenuItemPropertyAttributes)(MenuRef menu, MenuItemIndex item, OSType propertyCreator, OSType propertyTag, OptionBits attributesToSet, OptionBits attributesToClear) { return unimplemented; }
OSStatus (ChangeMouseTrackingRegion)(MouseTrackingRef inMouseRef, RgnHandle inRegion, RgnHandle inClip) { return unimplemented; }
OSStatus (ChangeWindowAttributes)(WindowRef window, WindowAttributes setTheseAttributes, WindowAttributes clearTheseAttributes) { return unimplemented; }
OSStatus (ChangeWindowGroupAttributes)(WindowGroupRef inGroup, WindowGroupAttributes setTheseAttributes, WindowGroupAttributes clearTheseAttributes) { return unimplemented; }
OSStatus (ChangeWindowPropertyAttributes)(WindowRef window, OSType propertyCreator, OSType propertyTag, OptionBits attributesToSet, OptionBits attributesToClear) { return unimplemented; }
void (CheckMenuItem)(MenuRef theMenu, MenuItemIndex item, Boolean checked) { HIToolboxPlaceholder(__func__); }
Boolean (CheckUpdate)(EventRecord *theEvent) { HIToolboxPlaceholder(__func__); }
OSStatus (ClearCurrentScrap)(void) { return unimplemented; }
OSErr (ClearKeyboardFocus)(WindowRef inWindow) { return unimplemented; }
void (ClearMenuBar)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (ClearScrap)(ScrapRef *inOutScrap) { return unimplemented; }
void (ClipAbove)(WindowRef window) { HIToolboxPlaceholder(__func__); }
OSStatus (ClipMouseTrackingRegion)(MouseTrackingRef inMouseRef, RgnHandle inRegion) { return unimplemented; }
OSStatus (ClipWindowMouseTrackingRegions)(WindowRef inWindow, OSType inSignature, RgnHandle inClip) { return unimplemented; }
OSStatus (CloneWindow)(WindowRef window) { return unimplemented; }
OSStatus (CloseDataBrowserContainer)(ControlRef browser, DataBrowserItemID container) { return unimplemented; }
OSStatus (CloseDrawer)(WindowRef inDrawerWindow, Boolean inAsync) { return unimplemented; }
OSStatus (CloseStandardSheet)(DialogRef inSheet, UInt32 inResultCommand) { return unimplemented; }
OSErr (CloseTextService)(TSMDocumentID idocID, ComponentInstance aComponentInstance) { return unimplemented; }
OSStatus (CollapseAllWindows)(Boolean collapse) { return unimplemented; }
OSStatus (CollapseWindow)(WindowRef window, Boolean collapse) { return unimplemented; }
OSStatus (ConstrainWindowToScreen)(WindowRef inWindowRef, WindowRegionCode inRegionCode, WindowConstrainOptions inOptions, const Rect *inScreenRect, Rect *outStructure) { return unimplemented; }
OSStatus (ContextualMenuSelect)(MenuRef inMenu, Point inGlobalLocation, Boolean inReserved, UInt32 inHelpType, ConstStr255Param inHelpItemString, const AEDesc *inSelection, UInt32 *outUserSelectionType, MenuID *outMenuID, MenuItemIndex *outMenuItem) { return unimplemented; }
Boolean (ConvertEventRefToEventRecord)(EventRef inEvent, EventRecord *outEvent) { HIToolboxPlaceholder(__func__); }
OSStatus (CopyControlTitleAsCFString)(ControlRef inControl, CFStringRef *outString) { return unimplemented; }
OSStatus (CopyDataBrowserEditText)(ControlRef browser, CFStringRef *text) { return unimplemented; }
OSStatus (CopyMenuItemData)(MenuRef inMenu, MenuItemID inItem, Boolean inIsCommandID, MenuItemDataPtr ioData) { return unimplemented; }
OSStatus (CopyMenuItemTextAsCFString)(MenuRef inMenu, MenuItemIndex inItem, CFStringRef *outString) { return unimplemented; }
OSStatus (CopyMenuItems)(MenuRef inSourceMenu, MenuItemIndex inFirstItem, ItemCount inNumItems, MenuRef inDestMenu, MenuItemIndex inInsertAfter) { return unimplemented; }
OSStatus (CopyMenuTitleAsCFString)(MenuRef inMenu, CFStringRef *outString) { return unimplemented; }
OSStatus (CopyServicesMenuCommandKeys)(CFArrayRef *outCommandKeyArray) { return unimplemented; }
ComponentResult (CopyTextServiceInputModeList)(ComponentInstance ts, CFDictionaryRef *outInputModes) { HIToolboxPlaceholder(__func__); }
OSStatus (CopyWindowAlternateTitle)(WindowRef inWindow, CFStringRef *outTitle) { return unimplemented; }
OSStatus (CopyWindowGroupName)(WindowGroupRef inGroup, CFStringRef *outName) { return unimplemented; }
OSStatus (CopyWindowTitleAsCFString)(WindowRef inWindow, CFStringRef *outString) { return unimplemented; }
DialogItemIndex (CountDITL)(DialogRef theDialog) { HIToolboxPlaceholder(__func__); }
OSErr (CountDragItemFlavors)(DragRef theDrag, DragItemRef theItemRef, UInt16 *numFlavors) { return unimplemented; }
OSErr (CountDragItems)(DragRef theDrag, UInt16 *numItems) { return unimplemented; }
UInt16 (CountMenuItems)(MenuRef theMenu) { HIToolboxPlaceholder(__func__); }
ItemCount (CountMenuItemsWithCommandID)(MenuRef inMenu, MenuCommand inCommandID) { HIToolboxPlaceholder(__func__); }
OSErr (CountSubControls)(ControlRef inControl, UInt16 *outNumChildren) { return unimplemented; }
ItemCount (CountWindowGroupContents)(WindowGroupRef inGroup, WindowGroupContentOptions inOptions) { HIToolboxPlaceholder(__func__); }
OSStatus (CreateBevelButtonControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, ControlBevelThickness thickness, ControlBevelButtonBehavior behavior, ControlButtonContentInfoPtr info, MenuID menuID, ControlBevelButtonMenuBehavior menuBehavior, ControlBevelButtonMenuPlacement menuPlacement, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateCGImageFromPixMaps)(PixMapHandle inImage, PixMapHandle inMask, CGImageRef *outImage) { return unimplemented; }
OSStatus (CreateChasingArrowsControl)(WindowRef window, const Rect *boundsRect, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateCheckBoxControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, SInt32 initialValue, Boolean autoToggle, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateCheckGroupBoxControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, SInt32 initialValue, Boolean primary, Boolean autoToggle, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateClockControl)(WindowRef window, const Rect *boundsRect, ControlClockType clockType, ControlClockFlags clockFlags, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateCustomControl)(WindowRef owningWindow, const Rect *contBounds, const ControlDefSpec *def, Collection initData, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateCustomList)(const Rect *rView, const ListBounds *dataBounds, Point cellSize, const ListDefSpec *theSpec, WindowRef theWindow, Boolean drawIt, Boolean hasGrow, Boolean scrollHoriz, Boolean scrollVert, ListHandle *outList) { return unimplemented; }
OSStatus (CreateCustomMenu)(const MenuDefSpec *inDefSpec, MenuID inMenuID, MenuAttributes inMenuAttributes, MenuRef *outMenuRef) { return unimplemented; }
OSStatus (CreateCustomWindow)(const WindowDefSpec *def, WindowClass windowClass, WindowAttributes attributes, const Rect *contentBounds, WindowRef *outWindow) { return unimplemented; }
OSStatus (CreateDataBrowserControl)(WindowRef window, const Rect *boundsRect, DataBrowserViewStyle style, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateDisclosureButtonControl)(WindowRef inWindow, const Rect *inBoundsRect, SInt32 inValue, Boolean inAutoToggles, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateDisclosureTriangleControl)(WindowRef inWindow, const Rect *inBoundsRect, ControlDisclosureTriangleOrientation inOrientation, CFStringRef inTitle, SInt32 inInitialValue, Boolean inDrawTitle, Boolean inAutoToggles, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateEditTextControl)(WindowRef window, const Rect *boundsRect, CFStringRef text, Boolean isPassword, Boolean useInlineInput, const ControlFontStyleRec *style, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateEditUnicodeTextControl)(WindowRef window, const Rect *boundsRect, CFStringRef text, Boolean isPassword, const ControlFontStyleRec *style, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateGroupBoxControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, Boolean primary, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateIconControl)(WindowRef inWindow, const Rect *inBoundsRect, const ControlButtonContentInfo *inIconContent, Boolean inDontTrack, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateImageWellControl)(WindowRef window, const Rect *boundsRect, const ControlButtonContentInfo *info, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateListBoxControl)(WindowRef window, const Rect *boundsRect, Boolean autoSize, SInt16 numRows, SInt16 numColumns, Boolean horizScroll, Boolean vertScroll, SInt16 cellHeight, SInt16 cellWidth, Boolean hasGrowSpace, const ListDefSpec *listDef, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateLittleArrowsControl)(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, SInt32 increment, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateMenuBarFromNib)(IBNibRef inNibRef, CFStringRef inName, Handle *outMenuBar) { return unimplemented; }
OSStatus (CreateMenuFromNib)(IBNibRef inNibRef, CFStringRef inName, MenuRef *outMenuRef) { return unimplemented; }
OSStatus (CreateMouseTrackingRegion)(WindowRef inWindow, RgnHandle inRegion, RgnHandle inClip, MouseTrackingOptions inOptions, MouseTrackingRegionID inID, void *inRefCon, EventTargetRef inTargetToNotify, MouseTrackingRef *outTrackingRef) { return unimplemented; }
OSStatus (CreateNewMenu)(MenuID inMenuID, MenuAttributes inMenuAttributes, MenuRef *outMenuRef) { return unimplemented; }
OSStatus (CreateNewWindow)(WindowClass windowClass, WindowAttributes attributes, const Rect *contentBounds, WindowRef *outWindow) { return unimplemented; }
OSStatus (CreateNibReference)(CFStringRef inNibName, IBNibRef *outNibRef) { return unimplemented; }
OSStatus (CreateNibReferenceWithCFBundle)(CFBundleRef inBundle, CFStringRef inNibName, IBNibRef *outNibRef) { return unimplemented; }
OSStatus (CreatePictureControl)(WindowRef window, const Rect *boundsRect, const ControlButtonContentInfo *content, Boolean dontTrack, ControlRef *outControl) { return unimplemented; }
OSStatus (CreatePlacardControl)(WindowRef window, const Rect *boundsRect, ControlRef *outControl) { return unimplemented; }
OSStatus (CreatePopupArrowControl)(WindowRef window, const Rect *boundsRect, ControlPopupArrowOrientation orientation, ControlPopupArrowSize size, ControlRef *outControl) { return unimplemented; }
OSStatus (CreatePopupButtonControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, MenuID menuID, Boolean variableWidth, SInt16 titleWidth, SInt16 titleJustification, Style titleStyle, ControlRef *outControl) { return unimplemented; }
OSStatus (CreatePopupGroupBoxControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, Boolean primary, MenuID menuID, Boolean variableWidth, SInt16 titleWidth, SInt16 titleJustification, Style titleStyle, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateProgressBarControl)(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, Boolean indeterminate, ControlRef *outControl) { return unimplemented; }
OSStatus (CreatePushButtonControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, ControlRef *outControl) { return unimplemented; }
OSStatus (CreatePushButtonWithIconControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, ControlButtonContentInfo *icon, ControlPushButtonIconAlignment iconAlignment, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateQDContextForCollapsedWindowDockTile)(WindowRef inWindow, CGrafPtr *outContext) { return unimplemented; }
OSStatus (CreateRadioButtonControl)(WindowRef window, const Rect *boundsRect, CFStringRef title, SInt32 initialValue, Boolean autoToggle, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateRadioGroupControl)(WindowRef window, const Rect *boundsRect, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateRelevanceBarControl)(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, ControlRef *outControl) { return unimplemented; }
OSErr (CreateRootControl)(WindowRef inWindow, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateRoundButtonControl)(WindowRef inWindow, const Rect *inBoundsRect, ControlRoundButtonSize inSize, ControlButtonContentInfo *inContent, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateScrollBarControl)(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, SInt32 viewSize, Boolean liveTracking, ControlActionUPP liveTrackingProc, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateScrollingTextBoxControl)(WindowRef window, const Rect *boundsRect, SInt16 contentResID, Boolean autoScroll, UInt32 delayBeforeAutoScroll, UInt32 delayBetweenAutoScroll, UInt16 autoScrollAmount, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateSeparatorControl)(WindowRef window, const Rect *boundsRect, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateSliderControl)(WindowRef window, const Rect *boundsRect, SInt32 value, SInt32 minimum, SInt32 maximum, ControlSliderOrientation orientation, UInt16 numTickMarks, Boolean liveTracking, ControlActionUPP liveTrackingProc, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateStandardAlert)(AlertType alertType, CFStringRef error, CFStringRef explanation, const AlertStdCFStringAlertParamRec *param, DialogRef *outAlert) { return unimplemented; }
OSStatus (CreateStandardFontMenu)(MenuRef menu, MenuItemIndex afterItem, MenuID firstHierMenuID, OptionBits options, ItemCount *outHierMenuCount) { return unimplemented; }
OSStatus (CreateStandardSheet)(AlertType alertType, CFStringRef error, CFStringRef explanation, const AlertStdCFStringAlertParamRec *param, EventTargetRef notifyTarget, DialogRef *outSheet) { return unimplemented; }
OSStatus (CreateStandardWindowMenu)(OptionBits inOptions, MenuRef *outMenu) { return unimplemented; }
OSStatus (CreateStaticTextControl)(WindowRef window, const Rect *boundsRect, CFStringRef text, const ControlFontStyleRec *style, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateTabsControl)(WindowRef window, const Rect *boundsRect, ControlTabSize size, ControlTabDirection direction, UInt16 numTabs, const ControlTabEntry *tabArray, ControlRef *outControl) { return unimplemented; }
CFStringRef (CreateTypeStringWithOSType)(OSType inType) { HIToolboxPlaceholder(__func__); }
OSStatus (CreateUserPaneControl)(WindowRef window, const Rect *boundsRect, UInt32 features, ControlRef *outControl) { return unimplemented; }
OSStatus (CreateWindowFromCollection)(Collection collection, WindowRef *outWindow) { return unimplemented; }
OSStatus (CreateWindowFromNib)(IBNibRef inNibRef, CFStringRef inName, WindowRef *outWindow) { return unimplemented; }
OSStatus (CreateWindowFromResource)(SInt16 resID, WindowRef *outWindow) { return unimplemented; }
OSStatus (CreateWindowGroup)(WindowGroupAttributes inAttributes, WindowGroupRef *outGroup) { return unimplemented; }
OSStatus (CreateWindowHeaderControl)(WindowRef window, const Rect *boundsRect, Boolean isListHeader, ControlRef *outControl) { return unimplemented; }
OSStatus (DataBrowserChangeAttributes)(ControlRef inDataBrowser, OptionBits inAttributesToSet, OptionBits inAttributesToClear) { return unimplemented; }
OSStatus (DataBrowserGetAttributes)(ControlRef inDataBrowser, OptionBits *outAttributes) { return unimplemented; }
OSStatus (DataBrowserGetMetric)(ControlRef inDataBrowser, DataBrowserMetric inMetric, Boolean *outUsingDefaultValue, CGFloat *outValue) { return unimplemented; }
OSStatus (DataBrowserSetMetric)(ControlRef inDataBrowser, DataBrowserMetric inMetric, Boolean inUseDefaultValue, CGFloat inValue) { return unimplemented; }
OSErr (DeactivateControl)(ControlRef inControl) { return unimplemented; }
OSErr (DeactivateTSMDocument)(TSMDocumentID idocID) { return unimplemented; }
ComponentResult (DeactivateTextService)(ComponentInstance ts) { HIToolboxPlaceholder(__func__); }
void (DebugFlashWindowUpdateRgn)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
void (DebugFlashWindowVisRgn)(WindowRef windowRef) { HIToolboxPlaceholder(__func__); }
void (DebugPrintAllWindowGroups)(void) { HIToolboxPlaceholder(__func__); }
void (DebugPrintControl)(ControlRef inControl) { HIToolboxPlaceholder(__func__); }
void (DebugPrintControlHierarchy)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
void (DebugPrintDialogInfo)(DialogRef inDialog) { HIToolboxPlaceholder(__func__); }
void (DebugPrintEventQueue)(EventQueueRef inQueue) { HIToolboxPlaceholder(__func__); }
void (DebugPrintMenu)(MenuRef inMenu) { HIToolboxPlaceholder(__func__); }
void (DebugPrintMenuItem)(MenuRef inMenu, MenuItemIndex inItem) { HIToolboxPlaceholder(__func__); }
void (DebugPrintMenuList)(void) { HIToolboxPlaceholder(__func__); }
void (DebugPrintTracedEvents)(void) { HIToolboxPlaceholder(__func__); }
void (DebugPrintWindow)(WindowRef windowRef) { HIToolboxPlaceholder(__func__); }
void (DebugPrintWindowGroup)(WindowGroupRef inGroup) { HIToolboxPlaceholder(__func__); }
void (DebugPrintWindowList)(void) { HIToolboxPlaceholder(__func__); }
void (DebugSetEventTraceEnabled)(Boolean inEnabled) { HIToolboxPlaceholder(__func__); }
void (DebugTraceEvent)(OSType inEventClass, UInt32 inEventKind, Boolean inTrace) { HIToolboxPlaceholder(__func__); }
void (DebugTraceEventByName)(const char *eventName, Boolean inTrace) { HIToolboxPlaceholder(__func__); }
void (DeleteMCEntries)(MenuID menuID, short menuItem) { HIToolboxPlaceholder(__func__); }
void (DeleteMenu)(MenuID menuID) { HIToolboxPlaceholder(__func__); }
void (DeleteMenuItem)(MenuRef theMenu, MenuItemIndex item) { HIToolboxPlaceholder(__func__); }
OSStatus (DeleteMenuItems)(MenuRef inMenu, MenuItemIndex inFirstItem, ItemCount inNumItems) { return unimplemented; }
OSErr (DeleteTSMDocument)(TSMDocumentID idocID) { return unimplemented; }
OSStatus (DeselectTextService)(Component aComp) { return unimplemented; }
OSStatus (DetachSheetWindow)(WindowRef inSheet) { return unimplemented; }
void (DialogCopy)(DialogRef theDialog) { HIToolboxPlaceholder(__func__); }
void (DialogCut)(DialogRef theDialog) { HIToolboxPlaceholder(__func__); }
void (DialogDelete)(DialogRef theDialog) { HIToolboxPlaceholder(__func__); }
void (DialogPaste)(DialogRef theDialog) { HIToolboxPlaceholder(__func__); }
Boolean (DialogSelect)(const EventRecord *theEvent, DialogRef *theDialog, DialogItemIndex *itemHit) { HIToolboxPlaceholder(__func__); }
void (DisableAllMenuItems)(MenuRef theMenu) { HIToolboxPlaceholder(__func__); }
OSStatus (DisableControl)(ControlRef inControl) { return unimplemented; }
void (DisableMenuCommand)(MenuRef inMenu, MenuCommand inCommandID) { HIToolboxPlaceholder(__func__); }
void (DisableMenuItem)(MenuRef theMenu, MenuItemIndex item) { HIToolboxPlaceholder(__func__); }
void (DisableMenuItemIcon)(MenuRef theMenu, MenuItemIndex item) { HIToolboxPlaceholder(__func__); }
OSStatus (DisableScreenUpdates)(void) { return unimplemented; }
void (DisposeAEFilterUPP)(AEFilterUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeAEIdleUPP)(AEIdleUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeCaretHookUPP)(CaretHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControl)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
void (DisposeControlActionUPP)(ControlActionUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlCNTLToCollectionUPP)(ControlCNTLToCollectionUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlColorUPP)(ControlColorUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlDefUPP)(ControlDefUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlEditTextValidationUPP)(ControlEditTextValidationUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlKeyFilterUPP)(ControlKeyFilterUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlUserPaneActivateUPP)(ControlUserPaneActivateUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlUserPaneBackgroundUPP)(ControlUserPaneBackgroundUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlUserPaneDrawUPP)(ControlUserPaneDrawUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlUserPaneFocusUPP)(ControlUserPaneFocusUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlUserPaneHitTestUPP)(ControlUserPaneHitTestUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlUserPaneIdleUPP)(ControlUserPaneIdleUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlUserPaneKeyDownUPP)(ControlUserPaneKeyDownUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeControlUserPaneTrackingUPP)(ControlUserPaneTrackingUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserAcceptDragUPP)(DataBrowserAcceptDragUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserAddDragItemUPP)(DataBrowserAddDragItemUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserDrawItemUPP)(DataBrowserDrawItemUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserEditItemUPP)(DataBrowserEditItemUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserGetContextualMenuUPP)(DataBrowserGetContextualMenuUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserHitTestUPP)(DataBrowserHitTestUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserItemAcceptDragUPP)(DataBrowserItemAcceptDragUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserItemCompareUPP)(DataBrowserItemCompareUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserItemDataUPP)(DataBrowserItemDataUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserItemDragRgnUPP)(DataBrowserItemDragRgnUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserItemHelpContentUPP)(DataBrowserItemHelpContentUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserItemNotificationUPP)(DataBrowserItemNotificationUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserItemNotificationWithItemUPP)(DataBrowserItemNotificationWithItemUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserItemReceiveDragUPP)(DataBrowserItemReceiveDragUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserItemUPP)(DataBrowserItemUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserPostProcessDragUPP)(DataBrowserPostProcessDragUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserReceiveDragUPP)(DataBrowserReceiveDragUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserSelectContextualMenuUPP)(DataBrowserSelectContextualMenuUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserTrackingUPP)(DataBrowserTrackingUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDialog)(DialogRef theDialog) { HIToolboxPlaceholder(__func__); }
OSErr (DisposeDrag)(DragRef theDrag) { return unimplemented; }
void (DisposeDragDrawingUPP)(DragDrawingUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDragInputUPP)(DragInputUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDragReceiveHandlerUPP)(DragReceiveHandlerUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDragSendDataUPP)(DragSendDataUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDragTrackingHandlerUPP)(DragTrackingHandlerUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeDrawHookUPP)(DrawHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeEOLHookUPP)(EOLHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeEditUnicodePostUpdateUPP)(EditUnicodePostUpdateUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeEventComparatorUPP)(EventComparatorUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeEventHandlerUPP)(EventHandlerUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeEventLoopIdleTimerUPP)(EventLoopIdleTimerUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeEventLoopTimerUPP)(EventLoopTimerUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeGetScrapDataUPP)(GetScrapDataUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeHMControlContentUPP)(HMControlContentUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeHMMenuItemContentUPP)(HMMenuItemContentUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeHMMenuTitleContentUPP)(HMMenuTitleContentUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeHMWindowContentUPP)(HMWindowContentUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeHighHookUPP)(HighHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeHitTestHookUPP)(HitTestHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeIndexToStringUPP)(IndexToStringUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeListClickLoopUPP)(ListClickLoopUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeListDefUPP)(ListDefUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeListSearchUPP)(ListSearchUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeMCInfo)(MCTableHandle menuCTbl) { HIToolboxPlaceholder(__func__); }
void (DisposeMenu)(MenuRef theMenu) { HIToolboxPlaceholder(__func__); }
OSStatus (DisposeMenuBar)(MenuBarHandle inMbar) { return unimplemented; }
void (DisposeMenuDefUPP)(MenuDefUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeMenuItemDrawingUPP)(MenuItemDrawingUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeMenuTitleDrawingUPP)(MenuTitleDrawingUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeModalFilterUPP)(ModalFilterUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeModalFilterYDUPP)(ModalFilterYDUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeNMUPP)(NMUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeNWidthHookUPP)(NWidthHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeNibReference)(IBNibRef inNibRef) { HIToolboxPlaceholder(__func__); }
void (DisposeScrapPromiseKeeperUPP)(ScrapPromiseKeeperUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeTEClickLoopUPP)(TEClickLoopUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeTEDoTextUPP)(TEDoTextUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeTEFindWordUPP)(TEFindWordUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeTERecalcUPP)(TERecalcUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeTSMTEPostUpdateUPP)(TSMTEPostUpdateUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeTSMTEPreUpdateUPP)(TSMTEPreUpdateUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeTXNActionKeyMapperUPP)(TXNActionKeyMapperUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeTXNActionNameMapperUPP)(TXNActionNameMapperUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeTXNContextualMenuSetupUPP)(TXNContextualMenuSetupUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeTXNFindUPP)(TXNFindUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeTXNScrollInfoUPP)(TXNScrollInfoUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeTextWidthHookUPP)(TextWidthHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeThemeButtonDrawUPP)(ThemeButtonDrawUPP userUPP) { HIToolboxPlaceholder(__func__); }
OSStatus (DisposeThemeDrawingState)(ThemeDrawingState inState) { return unimplemented; }
void (DisposeThemeEraseUPP)(ThemeEraseUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeThemeIteratorUPP)(ThemeIteratorUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeThemeTabTitleDrawUPP)(ThemeTabTitleDrawUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeUserItemUPP)(UserItemUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeWidthHookUPP)(WidthHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeWindow)(WindowRef window) { HIToolboxPlaceholder(__func__); }
void (DisposeWindowDefUPP)(WindowDefUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeWindowPaintUPP)(WindowPaintUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DisposeWindowTitleDrawingUPP)(WindowTitleDrawingUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (DragControl)(ControlRef theControl, Point startPoint, const Rect *limitRect, const Rect *slopRect, DragConstraint axis) { HIToolboxPlaceholder(__func__); }
long (DragGrayRgn)(RgnHandle theRgn, Point startPt, const Rect *limitRect, const Rect *slopRect, short axis, DragGrayRgnUPP actionProc) { HIToolboxPlaceholder(__func__); }
OSErr (DragPostScroll)(DragRef theDrag) { return unimplemented; }
OSErr (DragPreScroll)(DragRef theDrag, SInt16 dH, SInt16 dV) { return unimplemented; }
long (DragTheRgn)(RgnHandle theRgn, Point startPt, const Rect *limitRect, const Rect *slopRect, short axis, DragGrayRgnUPP actionProc) { HIToolboxPlaceholder(__func__); }
void (DragWindow)(WindowRef window, Point startPt, const Rect *boundsRect) { HIToolboxPlaceholder(__func__); }
void (Draw1Control)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
void (DrawControlInCurrentPort)(ControlRef inControl) { HIToolboxPlaceholder(__func__); }
void (DrawControls)(WindowRef theWindow) { HIToolboxPlaceholder(__func__); }
void (DrawDialog)(DialogRef theDialog) { HIToolboxPlaceholder(__func__); }
void (DrawGrowIcon)(WindowRef window) { HIToolboxPlaceholder(__func__); }
void (DrawMenuBar)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (DrawThemeButton)(const Rect *inBounds, ThemeButtonKind inKind, const ThemeButtonDrawInfo *inNewInfo, const ThemeButtonDrawInfo *inPrevInfo, ThemeEraseUPP inEraseProc, ThemeButtonDrawUPP inLabelProc, URefCon inUserData) { return unimplemented; }
OSStatus (DrawThemeChasingArrows)(const Rect *bounds, UInt32 theIndex, ThemeDrawState state, ThemeEraseUPP eraseProc, URefCon eraseData) { return unimplemented; }
OSStatus (DrawThemeEditTextFrame)(const Rect *inRect, ThemeDrawState inState) { return unimplemented; }
OSStatus (DrawThemeFocusRect)(const Rect *inRect, Boolean inHasFocus) { return unimplemented; }
OSStatus (DrawThemeFocusRegion)(RgnHandle inRegion, Boolean inHasFocus) { return unimplemented; }
OSStatus (DrawThemeGenericWell)(const Rect *inRect, ThemeDrawState inState, Boolean inFillCenter) { return unimplemented; }
OSStatus (DrawThemeListBoxFrame)(const Rect *inRect, ThemeDrawState inState) { return unimplemented; }
OSStatus (DrawThemeMenuBackground)(const Rect *inMenuRect, ThemeMenuType inMenuType) { return unimplemented; }
OSStatus (DrawThemeMenuBarBackground)(const Rect *inBounds, ThemeMenuBarState inState, UInt32 inAttributes) { return unimplemented; }
OSStatus (DrawThemeMenuItem)(const Rect *inMenuRect, const Rect *inItemRect, SInt16 inVirtualMenuTop, SInt16 inVirtualMenuBottom, ThemeMenuState inState, ThemeMenuItemType inItemType, MenuItemDrawingUPP inDrawProc, URefCon inUserData) { return unimplemented; }
OSStatus (DrawThemeMenuSeparator)(const Rect *inItemRect) { return unimplemented; }
OSStatus (DrawThemeMenuTitle)(const Rect *inMenuBarRect, const Rect *inTitleRect, ThemeMenuState inState, UInt32 inAttributes, MenuTitleDrawingUPP inTitleProc, URefCon inTitleData) { return unimplemented; }
OSStatus (DrawThemeModelessDialogFrame)(const Rect *inRect, ThemeDrawState inState) { return unimplemented; }
OSStatus (DrawThemePlacard)(const Rect *inRect, ThemeDrawState inState) { return unimplemented; }
OSStatus (DrawThemePopupArrow)(const Rect *bounds, ThemeArrowOrientation orientation, ThemePopupArrowSize size, ThemeDrawState state, ThemeEraseUPP eraseProc, URefCon eraseData) { return unimplemented; }
OSStatus (DrawThemePrimaryGroup)(const Rect *inRect, ThemeDrawState inState) { return unimplemented; }
OSStatus (DrawThemeScrollBarArrows)(const Rect *bounds, ThemeTrackEnableState enableState, ThemeTrackPressState pressState, Boolean isHoriz, Rect *trackBounds) { return unimplemented; }
OSStatus (DrawThemeScrollBarDelimiters)(ThemeWindowType flavor, const Rect *inContRect, ThemeDrawState state, ThemeWindowAttributes attributes) { return unimplemented; }
OSStatus (DrawThemeSecondaryGroup)(const Rect *inRect, ThemeDrawState inState) { return unimplemented; }
OSStatus (DrawThemeSeparator)(const Rect *inRect, ThemeDrawState inState) { return unimplemented; }
OSStatus (DrawThemeStandaloneGrowBox)(Point origin, ThemeGrowDirection growDirection, Boolean isSmall, ThemeDrawState state) { return unimplemented; }
OSStatus (DrawThemeStandaloneNoGrowBox)(Point origin, ThemeGrowDirection growDirection, Boolean isSmall, ThemeDrawState state) { return unimplemented; }
OSStatus (DrawThemeTab)(const Rect *inRect, ThemeTabStyle inStyle, ThemeTabDirection inDirection, ThemeTabTitleDrawUPP labelProc, URefCon userData) { return unimplemented; }
OSStatus (DrawThemeTabPane)(const Rect *inRect, ThemeDrawState inState) { return unimplemented; }
OSStatus (DrawThemeTextBox)(CFStringRef inString, ThemeFontID inFontID, ThemeDrawState inState, Boolean inWrapToWidth, const Rect *inBoundingBox, SInt16 inJust, CGContextRef inContext) { return unimplemented; }
OSStatus (DrawThemeTickMark)(const Rect *bounds, ThemeDrawState state) { return unimplemented; }
OSStatus (DrawThemeTitleBarWidget)(ThemeWindowType flavor, const Rect *contRect, ThemeDrawState state, const ThemeWindowMetrics *metrics, ThemeWindowAttributes attributes, ThemeTitleBarWidget widget) { return unimplemented; }
OSStatus (DrawThemeTrack)(const ThemeTrackDrawInfo *drawInfo, RgnHandle rgnGhost, ThemeEraseUPP eraseProc, URefCon eraseData) { return unimplemented; }
OSStatus (DrawThemeTrackTickMarks)(const ThemeTrackDrawInfo *drawInfo, ItemCount numTicks, ThemeEraseUPP eraseProc, URefCon eraseData) { return unimplemented; }
OSStatus (DrawThemeWindowFrame)(ThemeWindowType flavor, const Rect *contRect, ThemeDrawState state, const ThemeWindowMetrics *metrics, ThemeWindowAttributes attributes, WindowTitleDrawingUPP titleProc, URefCon titleData) { return unimplemented; }
OSStatus (DrawThemeWindowHeader)(const Rect *inRect, ThemeDrawState inState) { return unimplemented; }
OSStatus (DrawThemeWindowListViewHeader)(const Rect *inRect, ThemeDrawState inState) { return unimplemented; }
OSErr (DumpControlHierarchy)(WindowRef inWindow, const FSSpec *inDumpFile) { return unimplemented; }
OSStatus (DuplicateMenu)(MenuRef inSourceMenu, MenuRef *outMenu) { return unimplemented; }
OSStatus (DuplicateMenuBar)(MenuBarHandle inMbar, MenuBarHandle *outMbar) { return unimplemented; }
OSErr (EmbedControl)(ControlRef inControl, ControlRef inContainer) { return unimplemented; }
void (EnableAllMenuItems)(MenuRef theMenu) { HIToolboxPlaceholder(__func__); }
OSStatus (EnableControl)(ControlRef inControl) { return unimplemented; }
Boolean (EnableDataBrowserEditCommand)(ControlRef browser, DataBrowserEditCommand command) { HIToolboxPlaceholder(__func__); }
void (EnableMenuCommand)(MenuRef inMenu, MenuCommand inCommandID) { HIToolboxPlaceholder(__func__); }
void (EnableMenuItem)(MenuRef theMenu, MenuItemIndex item) { HIToolboxPlaceholder(__func__); }
void (EnableMenuItemIcon)(MenuRef theMenu, MenuItemIndex item) { HIToolboxPlaceholder(__func__); }
OSStatus (EnableScreenUpdates)(void) { return unimplemented; }
OSStatus (EndAppModalStateForWindow)(WindowRef inWindow) { return unimplemented; }
void (EndCGContextForApplicationDockTile)(CGContextRef inContext) { HIToolboxPlaceholder(__func__); }
void (EndQDContextForApplicationDockTile)(CGrafPtr inContext) { HIToolboxPlaceholder(__func__); }
OSStatus (EndThemeDragSound)(void) { return unimplemented; }
void (EndUpdate)(WindowRef window) { HIToolboxPlaceholder(__func__); }
OSStatus (EndWindowProxyDrag)(WindowRef window, DragRef theDrag) { return unimplemented; }
OSStatus (EraseMenuBackground)(MenuRef inMenu, const Rect *inEraseRect, CGContextRef inContext) { return unimplemented; }
Boolean (EventAvail)(EventMask eventMask, EventRecord *theEvent) { HIToolboxPlaceholder(__func__); }
OSStatus (ExecuteDataBrowserEditCommand)(ControlRef browser, DataBrowserEditCommand command) { return unimplemented; }
OSErr (ExtendFileTypeList)(const FileType *originalTypeList, short numberOriginalTypes, FileType *extendedTypeList, short *numberExtendedTypes) { return unimplemented; }
ControlPartCode (FindControl)(Point testPoint, WindowRef theWindow, ControlRef *theControl) { HIToolboxPlaceholder(__func__); }
ControlRef (FindControlUnderMouse)(Point inWhere, WindowRef inWindow, ControlPartCode *outPart) { HIToolboxPlaceholder(__func__); }
DialogItemIndexZeroBased (FindDialogItem)(DialogRef theDialog, Point thePt) { HIToolboxPlaceholder(__func__); }
WindowPartCode (FindWindow)(Point thePoint, WindowRef *window) { HIToolboxPlaceholder(__func__); }
OSStatus (FindWindowOfClass)(const Point *where, WindowClass inWindowClass, WindowRef *outWindow, WindowPartCode *outWindowPart) { return unimplemented; }
OSErr (FixTSMDocument)(TSMDocumentID idocID) { return unimplemented; }
ComponentResult (FixTextService)(ComponentInstance ts) { HIToolboxPlaceholder(__func__); }
void (FlashMenuBar)(MenuID menuID) { HIToolboxPlaceholder(__func__); }
OSStatus (ForEachDataBrowserItem)(ControlRef browser, DataBrowserItemID container, Boolean recurse, DataBrowserItemState state, DataBrowserItemUPP callback, void *clientData) { return unimplemented; }
WindowRef (FrontNonFloatingWindow)(void) { HIToolboxPlaceholder(__func__); }
WindowRef (FrontWindow)(void) { HIToolboxPlaceholder(__func__); }
SInt16 (GetAlertStage)(void) { HIToolboxPlaceholder(__func__); }
MenuRef (GetApplicationDockTileMenu)(void) { HIToolboxPlaceholder(__func__); }
ScriptCode (GetApplicationScript)(void) { HIToolboxPlaceholder(__func__); }
WindowAttributes (GetAvailableWindowAttributes)(WindowClass inClass) { HIToolboxPlaceholder(__func__); }
OSStatus (GetAvailableWindowPositioningBounds)(GDHandle inDevice, Rect *outAvailableRect) { return unimplemented; }
OSStatus (GetAvailableWindowPositioningRegion)(GDHandle inDevice, RgnHandle ioRgn) { return unimplemented; }
OSErr (GetBestControlRect)(ControlRef inControl, Rect *outRect, SInt16 *outBaseLineOffset) { return unimplemented; }
OSErr (GetBevelButtonContentInfo)(ControlRef inButton, ControlButtonContentInfoPtr outContent) { return unimplemented; }
OSErr (GetBevelButtonMenuHandle)(ControlRef inButton, MenuHandle *outHandle) { return unimplemented; }
OSErr (GetBevelButtonMenuValue)(ControlRef inButton, MenuItemIndex *outValue) { return unimplemented; }
UInt32 (GetCaretTime)(void) { HIToolboxPlaceholder(__func__); }
SInt32 (GetControl32BitMaximum)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
SInt32 (GetControl32BitMinimum)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
SInt32 (GetControl32BitValue)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
ControlActionUPP (GetControlAction)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
Rect *(GetControlBounds)(ControlRef control, Rect *bounds) { HIToolboxPlaceholder(__func__); }
OSStatus (GetControlByID)(WindowRef inWindow, const ControlID *inID, ControlRef *outControl) { return unimplemented; }
OSStatus (GetControlClickActivation)(ControlRef inControl, Point inWhere, EventModifiers inModifiers, ClickActivationResult *outResult) { return unimplemented; }
OSStatus (GetControlCommandID)(ControlRef inControl, UInt32 *outCommandID) { return unimplemented; }
OSErr (GetControlData)(ControlRef inControl, ControlPartCode inPart, ResType inTagName, Size inBufferSize, void *inBuffer, Size *outActualSize) { return unimplemented; }
Handle (GetControlDataHandle)(ControlRef control) { HIToolboxPlaceholder(__func__); }
OSErr (GetControlDataSize)(ControlRef inControl, ControlPartCode inPart, ResType inTagName, Size *outMaxSize) { return unimplemented; }
EventTargetRef (GetControlEventTarget)(ControlRef inControl) { HIToolboxPlaceholder(__func__); }
OSErr (GetControlFeatures)(ControlRef inControl, UInt32 *outFeatures) { return unimplemented; }
UInt16 (GetControlHilite)(ControlRef control) { HIToolboxPlaceholder(__func__); }
OSStatus (GetControlID)(ControlRef inControl, ControlID *outID) { return unimplemented; }
OSStatus (GetControlKind)(ControlRef inControl, ControlKind *outControlKind) { return unimplemented; }
SInt16 (GetControlMaximum)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
SInt16 (GetControlMinimum)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
WindowRef (GetControlOwner)(ControlRef control) { HIToolboxPlaceholder(__func__); }
MenuRef (GetControlPopupMenuHandle)(ControlRef control) { HIToolboxPlaceholder(__func__); }
short (GetControlPopupMenuID)(ControlRef control) { HIToolboxPlaceholder(__func__); }
OSStatus (GetControlProperty)(ControlRef control, OSType propertyCreator, OSType propertyTag, ByteCount bufferSize, ByteCount *actualSize, void *propertyBuffer) { return unimplemented; }
OSStatus (GetControlPropertyAttributes)(ControlRef control, OSType propertyCreator, OSType propertyTag, OptionBits *attributes) { return unimplemented; }
OSStatus (GetControlPropertySize)(ControlRef control, OSType propertyCreator, OSType propertyTag, ByteCount *size) { return unimplemented; }
SRefCon (GetControlReference)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
OSStatus (GetControlRegion)(ControlRef inControl, ControlPartCode inPart, RgnHandle outRegion) { return unimplemented; }
void (GetControlTitle)(ControlRef theControl, Str255 title) { HIToolboxPlaceholder(__func__); }
SInt16 (GetControlValue)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
ControlVariant (GetControlVariant)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
SInt32 (GetControlViewSize)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
OSStatus (GetCurrentScrap)(ScrapRef *scrap) { return unimplemented; }
OSStatus (GetDataBrowserActiveItems)(ControlRef browser, Boolean *active) { return unimplemented; }
OSStatus (GetDataBrowserCallbacks)(ControlRef browser, DataBrowserCallbacks *callbacks) { return unimplemented; }
OSStatus (GetDataBrowserColumnViewDisplayType)(ControlRef browser, DataBrowserPropertyType *propertyType) { return unimplemented; }
OSStatus (GetDataBrowserColumnViewPath)(ControlRef browser, Handle path) { return unimplemented; }
OSStatus (GetDataBrowserColumnViewPathLength)(ControlRef browser, UInt32 *pathLength) { return unimplemented; }
OSStatus (GetDataBrowserCustomCallbacks)(ControlRef browser, DataBrowserCustomCallbacks *callbacks) { return unimplemented; }
OSStatus (GetDataBrowserEditItem)(ControlRef browser, DataBrowserItemID *item, DataBrowserPropertyID *property) { return unimplemented; }
OSStatus (GetDataBrowserEditText)(ControlRef browser, CFMutableStringRef text) { return unimplemented; }
OSStatus (GetDataBrowserHasScrollBars)(ControlRef browser, Boolean *horiz, Boolean *vert) { return unimplemented; }
OSStatus (GetDataBrowserItemCount)(ControlRef browser, DataBrowserItemID container, Boolean recurse, DataBrowserItemState state, ItemCount *numItems) { return unimplemented; }
OSStatus (GetDataBrowserItemDataBooleanValue)(DataBrowserItemDataRef itemData, Boolean *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataButtonValue)(DataBrowserItemDataRef itemData, ThemeButtonValue *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataDateTime)(DataBrowserItemDataRef itemData, SInt32 *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataDrawState)(DataBrowserItemDataRef itemData, ThemeDrawState *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataIcon)(DataBrowserItemDataRef itemData, IconRef *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataIconTransform)(DataBrowserItemDataRef itemData, IconTransformType *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataItemID)(DataBrowserItemDataRef itemData, DataBrowserItemID *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataLongDateTime)(DataBrowserItemDataRef itemData, LongDateTime *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataMaximum)(DataBrowserItemDataRef itemData, SInt32 *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataMenuRef)(DataBrowserItemDataRef itemData, MenuRef *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataMinimum)(DataBrowserItemDataRef itemData, SInt32 *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataProperty)(DataBrowserItemDataRef itemData, DataBrowserPropertyID *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataRGBColor)(DataBrowserItemDataRef itemData, RGBColor *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataText)(DataBrowserItemDataRef itemData, CFStringRef *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemDataValue)(DataBrowserItemDataRef itemData, SInt32 *theData) { return unimplemented; }
OSStatus (GetDataBrowserItemPartBounds)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserPropertyPart part, Rect *bounds) { return unimplemented; }
OSStatus (GetDataBrowserItemState)(ControlRef browser, DataBrowserItemID item, DataBrowserItemState *state) { return unimplemented; }
OSStatus (GetDataBrowserItems)(ControlRef browser, DataBrowserItemID container, Boolean recurse, DataBrowserItemState state, Handle items) { return unimplemented; }
OSStatus (GetDataBrowserListViewDisclosureColumn)(ControlRef browser, DataBrowserTableViewColumnID *column, Boolean *expandableRows) { return unimplemented; }
OSStatus (GetDataBrowserListViewHeaderBtnHeight)(ControlRef browser, UInt16 *height) { return unimplemented; }
OSStatus (GetDataBrowserListViewHeaderDesc)(ControlRef browser, DataBrowserTableViewColumnID column, DataBrowserListViewHeaderDesc *desc) { return unimplemented; }
OSStatus (GetDataBrowserListViewUsePlainBackground)(ControlRef browser, Boolean *usePlainBackground) { return unimplemented; }
OSStatus (GetDataBrowserPropertyFlags)(ControlRef browser, DataBrowserPropertyID property, DataBrowserPropertyFlags *flags) { return unimplemented; }
OSStatus (GetDataBrowserScrollBarInset)(ControlRef browser, Rect *insetRect) { return unimplemented; }
OSStatus (GetDataBrowserScrollPosition)(ControlRef browser, UInt32 *top, UInt32 *left) { return unimplemented; }
OSStatus (GetDataBrowserSelectionAnchor)(ControlRef browser, DataBrowserItemID *first, DataBrowserItemID *last) { return unimplemented; }
OSStatus (GetDataBrowserSelectionFlags)(ControlRef browser, DataBrowserSelectionFlags *selectionFlags) { return unimplemented; }
OSStatus (GetDataBrowserSortOrder)(ControlRef browser, DataBrowserSortOrder *order) { return unimplemented; }
OSStatus (GetDataBrowserSortProperty)(ControlRef browser, DataBrowserPropertyID *property) { return unimplemented; }
OSStatus (GetDataBrowserTableViewColumnCount)(ControlRef browser, UInt32 *numColumns) { return unimplemented; }
OSStatus (GetDataBrowserTableViewColumnPosition)(ControlRef browser, DataBrowserTableViewColumnID column, DataBrowserTableViewColumnIndex *position) { return unimplemented; }
OSStatus (GetDataBrowserTableViewColumnProperty)(ControlRef browser, DataBrowserTableViewColumnIndex column, DataBrowserTableViewColumnID *property) { return unimplemented; }
OSStatus (GetDataBrowserTableViewColumnWidth)(ControlRef browser, UInt16 *width) { return unimplemented; }
OSStatus (GetDataBrowserTableViewGeometry)(ControlRef browser, Boolean *variableWidthColumns, Boolean *variableHeightRows) { return unimplemented; }
OSStatus (GetDataBrowserTableViewHiliteStyle)(ControlRef browser, DataBrowserTableViewHiliteStyle *hiliteStyle) { return unimplemented; }
OSStatus (GetDataBrowserTableViewItemID)(ControlRef browser, DataBrowserTableViewRowIndex row, DataBrowserItemID *item) { return unimplemented; }
OSStatus (GetDataBrowserTableViewItemRow)(ControlRef browser, DataBrowserItemID item, DataBrowserTableViewRowIndex *row) { return unimplemented; }
OSStatus (GetDataBrowserTableViewItemRowHeight)(ControlRef browser, DataBrowserItemID item, UInt16 *height) { return unimplemented; }
OSStatus (GetDataBrowserTableViewNamedColumnWidth)(ControlRef browser, DataBrowserTableViewColumnID column, UInt16 *width) { return unimplemented; }
OSStatus (GetDataBrowserTableViewRowHeight)(ControlRef browser, UInt16 *height) { return unimplemented; }
OSStatus (GetDataBrowserTarget)(ControlRef browser, DataBrowserItemID *target) { return unimplemented; }
OSStatus (GetDataBrowserUserState)(ControlRef browser, CFDictionaryRef *stateInfo) { return unimplemented; }
OSStatus (GetDataBrowserViewStyle)(ControlRef browser, DataBrowserViewStyle *style) { return unimplemented; }
UInt32 (GetDblTime)(void) { HIToolboxPlaceholder(__func__); }
OSErr (GetDefaultInputMethod)(Component *ts, ScriptLanguageRecord *slRecordPtr) { return unimplemented; }
OSStatus (GetDefaultInputMethodOfClass)(Component *aComp, ScriptLanguageRecord *slRecPtr, TextServiceClass tsClass) { return unimplemented; }
SInt16 (GetDialogCancelItem)(DialogRef dialog) { HIToolboxPlaceholder(__func__); }
SInt16 (GetDialogDefaultItem)(DialogRef dialog) { HIToolboxPlaceholder(__func__); }
DialogRef (GetDialogFromWindow)(WindowRef window) { HIToolboxPlaceholder(__func__); }
void (GetDialogItem)(DialogRef theDialog, DialogItemIndex itemNo, DialogItemType *itemType, Handle *item, Rect *box) { HIToolboxPlaceholder(__func__); }
OSErr (GetDialogItemAsControl)(DialogRef inDialog, DialogItemIndex inItemNo, ControlRef *outControl) { return unimplemented; }
void (GetDialogItemText)(Handle item, Str255 text) { HIToolboxPlaceholder(__func__); }
SInt16 (GetDialogKeyboardFocusItem)(DialogRef dialog) { HIToolboxPlaceholder(__func__); }
CGrafPtr (GetDialogPort)(DialogRef dialog) { HIToolboxPlaceholder(__func__); }
TEHandle (GetDialogTextEditHandle)(DialogRef dialog) { HIToolboxPlaceholder(__func__); }
OSStatus (GetDialogTimeout)(DialogRef inDialog, DialogItemIndex *outButtonToPress, UInt32 *outSecondsToWait, UInt32 *outSecondsRemaining) { return unimplemented; }
WindowRef (GetDialogWindow)(DialogRef dialog) { HIToolboxPlaceholder(__func__); }
OSErr (GetDocumentKindString)(short docVRefNum, OSType docType, OSType docCreator, Str63 kindString) { return unimplemented; }
OSStatus (GetDragAllowableActions)(DragRef theDrag, DragActions *outActions) { return unimplemented; }
OSErr (GetDragAttributes)(DragRef theDrag, DragAttributes *flags) { return unimplemented; }
OSStatus (GetDragDropAction)(DragRef theDrag, DragActions *outAction) { return unimplemented; }
OSErr (GetDragHiliteColor)(WindowRef window, RGBColor *color) { return unimplemented; }
OSErr (GetDragItemBounds)(DragRef theDrag, DragItemRef theItemRef, Rect *itemBounds) { return unimplemented; }
OSErr (GetDragItemReferenceNumber)(DragRef theDrag, UInt16 theIndex, DragItemRef *theItemRef) { return unimplemented; }
OSErr (GetDragModifiers)(DragRef theDrag, SInt16 *modifiers, SInt16 *mouseDownModifiers, SInt16 *mouseUpModifiers) { return unimplemented; }
OSErr (GetDragMouse)(DragRef theDrag, Point *mouse, Point *globalPinnedMouse) { return unimplemented; }
OSErr (GetDragOrigin)(DragRef theDrag, Point *globalInitialMouse) { return unimplemented; }
OSStatus (GetDragPasteboard)(DragRef inDrag, PasteboardRef *outPasteboard) { return unimplemented; }
OptionBits (GetDrawerCurrentEdge)(WindowRef inDrawerWindow) { HIToolboxPlaceholder(__func__); }
OSStatus (GetDrawerOffsets)(WindowRef inDrawerWindow, CGFloat *outLeadingOffset, CGFloat *outTrailingOffset) { return unimplemented; }
WindowRef (GetDrawerParent)(WindowRef inDrawerWindow) { HIToolboxPlaceholder(__func__); }
OptionBits (GetDrawerPreferredEdge)(WindowRef inDrawerWindow) { HIToolboxPlaceholder(__func__); }
WindowDrawerState (GetDrawerState)(WindowRef inDrawerWindow) { HIToolboxPlaceholder(__func__); }
OSErr (GetDropLocation)(DragRef theDrag, AEDesc *dropLocation) { return unimplemented; }
short (GetFileTranslationPaths)(const FSSpec *srcDocument, FileType dstDocType, unsigned short maxResultCount, FileTranslationSpecArrayPtr resultBuffer) { HIToolboxPlaceholder(__func__); }
OSErr (GetFileTypesThatAppCanNativelyOpen)(short appVRefNumHint, OSType appSignature, FileType *nativeTypes) { return unimplemented; }
OSErr (GetFlavorData)(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, void *dataPtr, Size *dataSize, UInt32 dataOffset) { return unimplemented; }
OSErr (GetFlavorDataSize)(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, Size *dataSize) { return unimplemented; }
OSErr (GetFlavorFlags)(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, FlavorFlags *theFlags) { return unimplemented; }
OSErr (GetFlavorType)(DragRef theDrag, DragItemRef theItemRef, UInt16 theIndex, FlavorType *theType) { return unimplemented; }
OSStatus (GetFontFamilyFromMenuSelection)(MenuRef menu, MenuItemIndex item, FMFontFamily *outFontFamily, FMFontStyle *outStyle) { return unimplemented; }
WindowRef (GetFrontWindowOfClass)(WindowClass inWindowClass, Boolean mustBeVisible) { HIToolboxPlaceholder(__func__); }
void (GetGlobalMouse)(Point *globalMouse) { HIToolboxPlaceholder(__func__); }
RgnHandle (GetGrayRgn)(void) { HIToolboxPlaceholder(__func__); }
OSErr (GetImageWellContentInfo)(ControlRef inButton, ControlButtonContentInfoPtr outContent) { return unimplemented; }
OSStatus (GetIndMenuItemWithCommandID)(MenuRef inMenu, MenuCommand inCommandID, UInt32 inItemIndex, MenuRef *outMenu, MenuItemIndex *outIndex) { return unimplemented; }
OSErr (GetIndexedSubControl)(ControlRef inControl, UInt16 inIndex, ControlRef *outSubControl) { return unimplemented; }
OSStatus (GetIndexedWindow)(WindowGroupRef inGroup, ItemCount inIndex, WindowGroupContentOptions inOptions, WindowRef *outWindow) { return unimplemented; }
ComponentResult (GetInputModePaletteMenu)(ComponentInstance inInstance, UInt32 inItemID, CFArrayRef *outMenuItemsArray) { HIToolboxPlaceholder(__func__); }
void (GetItemCmd)(MenuRef theMenu, MenuItemIndex item, CharParameter *cmdChar) { HIToolboxPlaceholder(__func__); }
void (GetItemIcon)(MenuRef theMenu, MenuItemIndex item, short *iconIndex) { HIToolboxPlaceholder(__func__); }
void (GetItemMark)(MenuRef theMenu, MenuItemIndex item, CharParameter *markChar) { HIToolboxPlaceholder(__func__); }
void (GetItemStyle)(MenuRef theMenu, MenuItemIndex item, Style *chStyle) { HIToolboxPlaceholder(__func__); }
OSErr (GetKeyboardFocus)(WindowRef inWindow, ControlRef *outControl) { return unimplemented; }
EventTime (GetLastUserEventTime)(void) { HIToolboxPlaceholder(__func__); }
Boolean (GetListActive)(ListHandle list) { HIToolboxPlaceholder(__func__); }
Point *(GetListCellIndent)(ListHandle list, Point *indent) { HIToolboxPlaceholder(__func__); }
Point *(GetListCellSize)(ListHandle list, Point *size) { HIToolboxPlaceholder(__func__); }
Point *(GetListClickLocation)(ListHandle list, Point *click) { HIToolboxPlaceholder(__func__); }
ListClickLoopUPP (GetListClickLoop)(ListHandle list) { HIToolboxPlaceholder(__func__); }
SInt32 (GetListClickTime)(ListHandle list) { HIToolboxPlaceholder(__func__); }
ListBounds *(GetListDataBounds)(ListHandle list, ListBounds *bounds) { HIToolboxPlaceholder(__func__); }
DataHandle (GetListDataHandle)(ListHandle list) { HIToolboxPlaceholder(__func__); }
Handle (GetListDefinition)(ListHandle list) { HIToolboxPlaceholder(__func__); }
OptionBits (GetListFlags)(ListHandle list) { HIToolboxPlaceholder(__func__); }
ControlRef (GetListHorizontalScrollBar)(ListHandle list) { HIToolboxPlaceholder(__func__); }
Point *(GetListMouseLocation)(ListHandle list, Point *mouse) { HIToolboxPlaceholder(__func__); }
CGrafPtr (GetListPort)(ListHandle list) { HIToolboxPlaceholder(__func__); }
SInt32 (GetListRefCon)(ListHandle list) { HIToolboxPlaceholder(__func__); }
OptionBits (GetListSelectionFlags)(ListHandle list) { HIToolboxPlaceholder(__func__); }
Handle (GetListUserHandle)(ListHandle list) { HIToolboxPlaceholder(__func__); }
ControlRef (GetListVerticalScrollBar)(ListHandle list) { HIToolboxPlaceholder(__func__); }
Rect *(GetListViewBounds)(ListHandle list, Rect *view) { HIToolboxPlaceholder(__func__); }
ListBounds *(GetListVisibleCells)(ListHandle list, ListBounds *visible) { HIToolboxPlaceholder(__func__); }
short (GetMBarHeight)(void) { HIToolboxPlaceholder(__func__); }
MCEntryPtr (GetMCEntry)(MenuID menuID, short menuItem) { HIToolboxPlaceholder(__func__); }
MCTableHandle (GetMCInfo)(void) { HIToolboxPlaceholder(__func__); }
MenuRef (GetMenu)(short resourceID) { HIToolboxPlaceholder(__func__); }
OSStatus (GetMenuAttributes)(MenuRef menu, MenuAttributes *outAttributes) { return unimplemented; }
MenuBarHandle (GetMenuBar)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (GetMenuCommandMark)(MenuRef inMenu, MenuCommand inCommandID, UniChar *outMark) { return unimplemented; }
OSStatus (GetMenuCommandProperty)(MenuRef inMenu, MenuCommand inCommandID, OSType inPropertyCreator, OSType inPropertyTag, ByteCount inBufferSize, ByteCount *outActualSize, void *inPropertyBuffer) { return unimplemented; }
OSStatus (GetMenuCommandPropertySize)(MenuRef inMenu, MenuCommand inCommandID, OSType inPropertyCreator, OSType inPropertyTag, ByteCount *outSize) { return unimplemented; }
OSStatus (GetMenuDefinition)(MenuRef menu, MenuDefSpecPtr outDefSpec) { return unimplemented; }
EventTargetRef (GetMenuEventTarget)(MenuRef inMenu) { HIToolboxPlaceholder(__func__); }
Boolean (GetMenuExcludesMarkColumn)(MenuRef menu) { HIToolboxPlaceholder(__func__); }
OSStatus (GetMenuFont)(MenuRef menu, SInt16 *outFontID, UInt16 *outFontSize) { return unimplemented; }
MenuRef (GetMenuHandle)(MenuID menuID) { HIToolboxPlaceholder(__func__); }
SInt16 (GetMenuHeight)(MenuRef menu) { HIToolboxPlaceholder(__func__); }
MenuID (GetMenuID)(MenuRef menu) { HIToolboxPlaceholder(__func__); }
OSStatus (GetMenuItemAttributes)(MenuRef menu, MenuItemIndex item, MenuItemAttributes *outAttributes) { return unimplemented; }
OSErr (GetMenuItemCommandID)(MenuRef inMenu, MenuItemIndex inItem, MenuCommand *outCommandID) { return unimplemented; }
OSStatus (GetMenuItemCommandKey)(MenuRef inMenu, MenuItemIndex inItem, Boolean inGetVirtualKey, UInt16 *outKey) { return unimplemented; }
OSErr (GetMenuItemFontID)(MenuRef inMenu, MenuItemIndex inItem, SInt16 *outFontID) { return unimplemented; }
OSErr (GetMenuItemHierarchicalID)(MenuRef inMenu, MenuItemIndex inItem, MenuID *outHierID) { return unimplemented; }
OSStatus (GetMenuItemHierarchicalMenu)(MenuRef inMenu, MenuItemIndex inItem, MenuRef *outHierMenu) { return unimplemented; }
OSErr (GetMenuItemIconHandle)(MenuRef inMenu, MenuItemIndex inItem, UInt8 *outIconType, Handle *outIconHandle) { return unimplemented; }
OSStatus (GetMenuItemIndent)(MenuRef inMenu, MenuItemIndex inItem, UInt32 *outIndent) { return unimplemented; }
OSErr (GetMenuItemKeyGlyph)(MenuRef inMenu, MenuItemIndex inItem, SInt16 *outGlyph) { return unimplemented; }
OSErr (GetMenuItemModifiers)(MenuRef inMenu, MenuItemIndex inItem, UInt8 *outModifiers) { return unimplemented; }
OSStatus (GetMenuItemProperty)(MenuRef menu, MenuItemIndex item, OSType propertyCreator, OSType propertyTag, ByteCount bufferSize, ByteCount *actualSize, void *propertyBuffer) { return unimplemented; }
OSStatus (GetMenuItemPropertyAttributes)(MenuRef menu, MenuItemIndex item, OSType propertyCreator, OSType propertyTag, OptionBits *attributes) { return unimplemented; }
OSStatus (GetMenuItemPropertySize)(MenuRef menu, MenuItemIndex item, OSType propertyCreator, OSType propertyTag, ByteCount *size) { return unimplemented; }
OSErr (GetMenuItemRefCon)(MenuRef inMenu, MenuItemIndex inItem, URefCon *outRefCon) { return unimplemented; }
void (GetMenuItemText)(MenuRef theMenu, MenuItemIndex item, Str255 itemString) { HIToolboxPlaceholder(__func__); }
OSErr (GetMenuItemTextEncoding)(MenuRef inMenu, MenuItemIndex inItem, TextEncoding *outScriptID) { return unimplemented; }
ItemCount (GetMenuRetainCount)(MenuRef inMenu) { HIToolboxPlaceholder(__func__); }
StringPtr (GetMenuTitle)(MenuRef menu, Str255 title) { HIToolboxPlaceholder(__func__); }
OSStatus (GetMenuTitleIcon)(MenuRef inMenu, UInt32 *outType, void **outIcon) { return unimplemented; }
OSStatus (GetMenuType)(MenuRef theMenu, UInt16 *outType) { return unimplemented; }
SInt16 (GetMenuWidth)(MenuRef menu) { HIToolboxPlaceholder(__func__); }
OSStatus (GetModalDialogEventMask)(DialogRef inDialog, EventMask *outMask) { return unimplemented; }
void (GetMouse)(Point *mouseLoc) { HIToolboxPlaceholder(__func__); }
OSStatus (GetMouseTrackingRegionID)(MouseTrackingRef inMouseRef, MouseTrackingRegionID *outID) { return unimplemented; }
OSStatus (GetMouseTrackingRegionRefCon)(MouseTrackingRef inMouseRef, void **outRefCon) { return unimplemented; }
WindowRef (GetNewCWindow)(short windowID, void *wStorage, WindowRef behind) { HIToolboxPlaceholder(__func__); }
ControlRef (GetNewControl)(SInt16 resourceID, WindowRef owningWindow) { HIToolboxPlaceholder(__func__); }
DialogRef (GetNewDialog)(SInt16 dialogID, void *dStorage, WindowRef behind) { HIToolboxPlaceholder(__func__); }
MenuBarHandle (GetNewMBar)(short menuBarID) { HIToolboxPlaceholder(__func__); }
WindowRef (GetNewWindow)(short windowID, void *wStorage, WindowRef behind) { HIToolboxPlaceholder(__func__); }
Boolean (GetNextEvent)(EventMask eventMask, EventRecord *theEvent) { HIToolboxPlaceholder(__func__); }
WindowRef (GetNextWindow)(WindowRef window) { HIToolboxPlaceholder(__func__); }
WindowRef (GetNextWindowOfClass)(WindowRef inWindow, WindowClass inWindowClass, Boolean mustBeVisible) { HIToolboxPlaceholder(__func__); }
void (GetParamText)(StringPtr param0, StringPtr param1, StringPtr param2, StringPtr param3) { HIToolboxPlaceholder(__func__); }
OSErr (GetPathFromTranslationDialog)(const FSSpec *theDocument, const FSSpec *theApplication, TypesBlockPtr typeList, DocOpenMethod *howToOpen, FileTranslationSpec *howToTranslate) { return unimplemented; }
WindowRef (GetPreviousWindow)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
OSErr (GetRootControl)(WindowRef inWindow, ControlRef *outControl) { return unimplemented; }
OSStatus (GetScrapByName)(CFStringRef name, OptionBits options, ScrapRef *scrap) { return unimplemented; }
OSStatus (GetScrapFlavorCount)(ScrapRef scrap, UInt32 *infoCount) { return unimplemented; }
OSStatus (GetScrapFlavorData)(ScrapRef scrap, ScrapFlavorType flavorType, Size *byteCount, void *destination) { return unimplemented; }
OSStatus (GetScrapFlavorFlags)(ScrapRef scrap, ScrapFlavorType flavorType, ScrapFlavorFlags *flavorFlags) { return unimplemented; }
OSStatus (GetScrapFlavorInfoList)(ScrapRef scrap, UInt32 *infoCount, ScrapFlavorInfo info[]) { return unimplemented; }
OSStatus (GetScrapFlavorSize)(ScrapRef scrap, ScrapFlavorType flavorType, Size *byteCount) { return unimplemented; }
ComponentResult (GetScriptLanguageSupport)(ComponentInstance ts, ScriptLanguageSupportHandle *scriptHdl) { HIToolboxPlaceholder(__func__); }
OSErr (GetServiceList)(SInt16 numOfInterface, const OSType *supportedInterfaceTypes, TextServiceListHandle *serviceInfo, SInt32 *seedValue) { return unimplemented; }
OSStatus (GetSheetWindowParent)(WindowRef inSheet, WindowRef *outParentWindow) { return unimplemented; }
OSStatus (GetStandardAlertDefaultParams)(AlertStdCFStringAlertParamPtr param, UInt32 version) { return unimplemented; }
OSStatus (GetStandardDropLocation)(DragRef theDrag, StandardDropLocation *outDropLocation) { return unimplemented; }
OSErr (GetStdFilterProc)(ModalFilterUPP *theProc) { return unimplemented; }
OSErr (GetSuperControl)(ControlRef inControl, ControlRef *outParent) { return unimplemented; }
TSMDocumentID (GetTSMTEDialogDocumentID)(DialogRef dialog) { HIToolboxPlaceholder(__func__); }
TSMTERecHandle (GetTSMTEDialogTSMTERecHandle)(DialogRef dialog) { HIToolboxPlaceholder(__func__); }
OSErr (GetTabContentRect)(ControlRef inTabControl, Rect *outContentRect) { return unimplemented; }
OSStatus (GetTextAndEncodingFromCFString)(CFStringRef inString, BytePtr outText, ByteCount inTextMaxLength, ByteCount *outTextLength, TextEncoding *outEncoding) { return unimplemented; }
OSErr (GetTextServiceLanguage)(ScriptLanguageRecord *slRecordPtr) { return unimplemented; }
ComponentResult (GetTextServiceMenu)(ComponentInstance ts, MenuRef *serviceMenu) { HIToolboxPlaceholder(__func__); }
ComponentResult (GetTextServiceProperty)(ComponentInstance ts, TextServicePropertyTag inPropertyTag, TextServicePropertyValue *outPropertyValue) { HIToolboxPlaceholder(__func__); }
OSStatus (GetTheme)(Collection ioCollection) { return unimplemented; }
OSStatus (GetThemeAccentColors)(CTabHandle *outColors) { return unimplemented; }
OSStatus (GetThemeBrushAsColor)(ThemeBrush inBrush, SInt16 inDepth, Boolean inColorDev, RGBColor *outColor) { return unimplemented; }
OSStatus (GetThemeButtonBackgroundBounds)(const Rect *inBounds, ThemeButtonKind inKind, const ThemeButtonDrawInfo *inDrawInfo, Rect *outBounds) { return unimplemented; }
OSStatus (GetThemeButtonContentBounds)(const Rect *inBounds, ThemeButtonKind inKind, const ThemeButtonDrawInfo *inDrawInfo, Rect *outBounds) { return unimplemented; }
OSStatus (GetThemeButtonRegion)(const Rect *inBounds, ThemeButtonKind inKind, const ThemeButtonDrawInfo *inNewInfo, RgnHandle outRegion) { return unimplemented; }
OSStatus (GetThemeCheckBoxStyle)(ThemeCheckBoxStyle *outStyle) { return unimplemented; }
OSStatus (GetThemeDrawingState)(ThemeDrawingState *outState) { return unimplemented; }
OSStatus (GetThemeFont)(ThemeFontID inFontID, ScriptCode inScript, Str255 outFontName, SInt16 *outFontSize, Style *outStyle) { return unimplemented; }
OSStatus (GetThemeMenuBackgroundRegion)(const Rect *inMenuRect, ThemeMenuType menuType, RgnHandle region) { return unimplemented; }
OSStatus (GetThemeMenuBarHeight)(SInt16 *outHeight) { return unimplemented; }
OSStatus (GetThemeScrollBarArrowStyle)(ThemeScrollBarArrowStyle *outStyle) { return unimplemented; }
OSStatus (GetThemeScrollBarThumbStyle)(ThemeScrollBarThumbStyle *outStyle) { return unimplemented; }
OSStatus (GetThemeScrollBarTrackRect)(const Rect *bounds, ThemeTrackEnableState enableState, ThemeTrackPressState pressState, Boolean isHoriz, Rect *trackBounds) { return unimplemented; }
OSStatus (GetThemeStandaloneGrowBoxBounds)(Point origin, ThemeGrowDirection growDirection, Boolean isSmall, Rect *bounds) { return unimplemented; }
OSStatus (GetThemeTabRegion)(const Rect *inRect, ThemeTabStyle inStyle, ThemeTabDirection inDirection, RgnHandle ioRgn) { return unimplemented; }
OSStatus (GetThemeTextColor)(ThemeTextColor inColor, SInt16 inDepth, Boolean inColorDev, RGBColor *outColor) { return unimplemented; }
OSStatus (GetThemeTextDimensions)(CFStringRef inString, ThemeFontID inFontID, ThemeDrawState inState, Boolean inWrapToWidth, Point *ioBounds, SInt16 *outBaseline) { return unimplemented; }
OSStatus (GetThemeTextShadowOutset)(ThemeFontID inFontID, ThemeDrawState inState, Rect *outOutset) { return unimplemented; }
OSStatus (GetThemeTrackBounds)(const ThemeTrackDrawInfo *drawInfo, Rect *bounds) { return unimplemented; }
OSStatus (GetThemeTrackDragRect)(const ThemeTrackDrawInfo *drawInfo, Rect *dragRect) { return unimplemented; }
OSStatus (GetThemeTrackLiveValue)(const ThemeTrackDrawInfo *drawInfo, SInt32 relativePosition, SInt32 *value) { return unimplemented; }
OSStatus (GetThemeTrackThumbPositionFromOffset)(const ThemeTrackDrawInfo *drawInfo, Point thumbOffset, SInt32 *relativePosition) { return unimplemented; }
OSStatus (GetThemeTrackThumbPositionFromRegion)(const ThemeTrackDrawInfo *drawInfo, RgnHandle thumbRgn, SInt32 *relativePosition) { return unimplemented; }
OSStatus (GetThemeTrackThumbRgn)(const ThemeTrackDrawInfo *drawInfo, RgnHandle thumbRgn) { return unimplemented; }
OSStatus (GetThemeWindowRegion)(ThemeWindowType flavor, const Rect *contRect, ThemeDrawState state, const ThemeWindowMetrics *metrics, ThemeWindowAttributes attributes, AppearanceRegionCode winRegion, RgnHandle rgn) { return unimplemented; }
Boolean (GetThemeWindowRegionHit)(ThemeWindowType flavor, const Rect *inContRect, ThemeDrawState state, const ThemeWindowMetrics *metrics, ThemeWindowAttributes inAttributes, Point inPoint, AppearanceRegionCode *outRegionHit) { HIToolboxPlaceholder(__func__); }
OSErr (GetTranslationExtensionName)(const FileTranslationSpec *translationMethod, Str31 extensionName) { return unimplemented; }
EventTargetRef (GetUserFocusEventTarget)(void) { HIToolboxPlaceholder(__func__); }
WindowRef (GetUserFocusWindow)(void) { HIToolboxPlaceholder(__func__); }
SRefCon (GetWRefCon)(WindowRef window) { HIToolboxPlaceholder(__func__); }
void (GetWTitle)(WindowRef window, Str255 title) { HIToolboxPlaceholder(__func__); }
short (GetWVariant)(WindowRef window) { HIToolboxPlaceholder(__func__); }
OSStatus (GetWindowActivationScope)(WindowRef inWindow, WindowActivationScope *outScope) { return unimplemented; }
OSStatus (GetWindowAlpha)(WindowRef inWindow, CGFloat *outAlpha) { return unimplemented; }
OSStatus (GetWindowAttributes)(WindowRef window, WindowAttributes *outAttributes) { return unimplemented; }
OSStatus (GetWindowBounds)(WindowRef window, WindowRegionCode regionCode, Rect *globalBounds) { return unimplemented; }
OSStatus (GetWindowCancelButton)(WindowRef inWindow, ControlRef *outControl) { return unimplemented; }
OSStatus (GetWindowClass)(WindowRef window, WindowClass *outClass) { return unimplemented; }
OSStatus (GetWindowContentColor)(WindowRef window, RGBColor *color) { return unimplemented; }
OSStatus (GetWindowContentPattern)(WindowRef window, PixPatHandle outPixPat) { return unimplemented; }
OSStatus (GetWindowDefaultButton)(WindowRef inWindow, ControlRef *outControl) { return unimplemented; }
MenuRef (GetWindowDockTileMenu)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
EventTargetRef (GetWindowEventTarget)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
OSStatus (GetWindowFeatures)(WindowRef window, UInt32 *outFeatures) { return unimplemented; }
WindowRef (GetWindowFromPort)(CGrafPtr port) { HIToolboxPlaceholder(__func__); }
OSStatus (GetWindowGreatestAreaDevice)(WindowRef inWindow, WindowRegionCode inRegion, GDHandle *outGreatestDevice, Rect *outGreatestDeviceRect) { return unimplemented; }
WindowGroupRef (GetWindowGroup)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
OSStatus (GetWindowGroupAttributes)(WindowGroupRef inGroup, WindowGroupAttributes *outAttributes) { return unimplemented; }
OSStatus (GetWindowGroupContents)(WindowGroupRef inGroup, WindowGroupContentOptions inOptions, ItemCount inAllowedItems, ItemCount *outNumItems, void **outItems) { return unimplemented; }
OSStatus (GetWindowGroupLevel)(WindowGroupRef inGroup, SInt32 *outLevel) { return unimplemented; }
OSStatus (GetWindowGroupLevelOfType)(WindowGroupRef inGroup, UInt32 inLevelType, CGWindowLevel *outLevel) { return unimplemented; }
WindowGroupRef (GetWindowGroupOfClass)(WindowClass windowClass) { HIToolboxPlaceholder(__func__); }
WindowRef (GetWindowGroupOwner)(WindowGroupRef inGroup) { HIToolboxPlaceholder(__func__); }
WindowGroupRef (GetWindowGroupParent)(WindowGroupRef inGroup) { HIToolboxPlaceholder(__func__); }
ItemCount (GetWindowGroupRetainCount)(WindowGroupRef inGroup) { HIToolboxPlaceholder(__func__); }
WindowGroupRef (GetWindowGroupSibling)(WindowGroupRef inGroup, Boolean inNextGroup) { HIToolboxPlaceholder(__func__); }
OSStatus (GetWindowIdealUserState)(WindowRef inWindow, Rect *outUserState) { return unimplemented; }
OSStatus (GetWindowIndex)(WindowRef inWindow, WindowGroupRef inStartGroup, WindowGroupContentOptions inOptions, ItemCount *outIndex) { return unimplemented; }
short (GetWindowKind)(WindowRef window) { HIToolboxPlaceholder(__func__); }
WindowRef (GetWindowList)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (GetWindowModality)(WindowRef inWindow, WindowModality *outModalKind, WindowRef *outUnavailableWindow) { return unimplemented; }
OSStatus (GetWindowOwnerCount)(WindowRef window, ItemCount *outCount) { return unimplemented; }
PicHandle (GetWindowPic)(WindowRef window) { HIToolboxPlaceholder(__func__); }
CGrafPtr (GetWindowPort)(WindowRef window) { HIToolboxPlaceholder(__func__); }
Rect *(GetWindowPortBounds)(WindowRef window, Rect *bounds) { HIToolboxPlaceholder(__func__); }
OSStatus (GetWindowProperty)(WindowRef window, PropertyCreator propertyCreator, PropertyTag propertyTag, ByteCount bufferSize, ByteCount *actualSize, void *propertyBuffer) { return unimplemented; }
OSStatus (GetWindowPropertyAttributes)(WindowRef window, OSType propertyCreator, OSType propertyTag, OptionBits *attributes) { return unimplemented; }
OSStatus (GetWindowPropertySize)(WindowRef window, PropertyCreator creator, PropertyTag tag, ByteCount *size) { return unimplemented; }
OSStatus (GetWindowProxyAlias)(WindowRef window, AliasHandle *alias) { return unimplemented; }
OSStatus (GetWindowProxyFSSpec)(WindowRef window, FSSpec *outFile) { return unimplemented; }
OSStatus (GetWindowProxyIcon)(WindowRef window, IconRef *outIcon) { return unimplemented; }
OSStatus (GetWindowRegion)(WindowRef window, WindowRegionCode inRegionCode, RgnHandle ioWinRgn) { return unimplemented; }
OSStatus (GetWindowResizeLimits)(WindowRef inWindow, HISize *outMinLimits, HISize *outMaxLimits) { return unimplemented; }
ItemCount (GetWindowRetainCount)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
Rect *(GetWindowStandardState)(WindowRef window, Rect *rect) { HIToolboxPlaceholder(__func__); }
CGrafPtr (GetWindowStructurePort)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
OSStatus (GetWindowStructureWidths)(WindowRef inWindow, Rect *outRect) { return unimplemented; }
OSStatus (GetWindowToolbar)(WindowRef inWindow, HIToolbarRef *outToolbar) { return unimplemented; }
Rect *(GetWindowUserState)(WindowRef window, Rect *rect) { HIToolboxPlaceholder(__func__); }
OSStatus (GetWindowWidgetHilite)(WindowRef inWindow, WindowDefPartCode *outHilite) { return unimplemented; }
long (GrowWindow)(WindowRef window, Point startPt, const Rect *bBox) { HIToolboxPlaceholder(__func__); }
OSStatus (HIAboutBox)(CFDictionaryRef inOptions) { return unimplemented; }
CGContextRef (HIApplicationCreateDockTileContext)(HISize *outContextSize) { HIToolboxPlaceholder(__func__); }
HIObjectRef (HIApplicationGetCurrent)(void) { HIToolboxPlaceholder(__func__); }
WindowRef (HIApplicationGetFocus)(Boolean inConsideringModalFocus) { HIToolboxPlaceholder(__func__); }
OSStatus (HIArchiveCopyDecodedCFType)(HIArchiveRef inDecoder, CFStringRef inKey, CFTypeRef *outCFType) { return unimplemented; }
OSStatus (HIArchiveCopyEncodedData)(HIArchiveRef inEncoder, CFDataRef *outData) { return unimplemented; }
OSStatus (HIArchiveCreateForDecoding)(CFDataRef inData, OptionBits inOptions, HIArchiveRef *outDecoder) { return unimplemented; }
OSStatus (HIArchiveCreateForEncoding)(HIArchiveRef *outEncoder) { return unimplemented; }
OSStatus (HIArchiveDecodeBoolean)(HIArchiveRef inDecoder, CFStringRef inKey, Boolean *outBoolean) { return unimplemented; }
OSStatus (HIArchiveDecodeNumber)(HIArchiveRef inDecoder, CFStringRef inKey, CFNumberType inNumberType, void *outNumberValue) { return unimplemented; }
OSStatus (HIArchiveEncodeBoolean)(HIArchiveRef inEncoder, CFStringRef inKey, Boolean inBoolean) { return unimplemented; }
OSStatus (HIArchiveEncodeCFType)(HIArchiveRef inEncoder, CFStringRef inKey, CFTypeRef inCFType) { return unimplemented; }
OSStatus (HIArchiveEncodeNumber)(HIArchiveRef inEncoder, CFStringRef inKey, CFNumberType inNumberType, const void *inNumberValue) { return unimplemented; }
CFTypeID (HIArchiveGetTypeID)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (HIComboBoxAppendTextItem)(HIViewRef inComboBox, CFStringRef inText, CFIndex *outIndex) { return unimplemented; }
OSStatus (HIComboBoxChangeAttributes)(HIViewRef inComboBox, OptionBits inAttributesToSet, OptionBits inAttributesToClear) { return unimplemented; }
OSStatus (HIComboBoxCopyTextItemAtIndex)(HIViewRef inComboBox, CFIndex inIndex, CFStringRef *outString) { return unimplemented; }
OSStatus (HIComboBoxCreate)(const HIRect *boundsRect, CFStringRef text, const ControlFontStyleRec *style, CFArrayRef list, OptionBits inAttributes, HIViewRef *outComboBox) { return unimplemented; }
OSStatus (HIComboBoxGetAttributes)(HIViewRef inComboBox, OptionBits *outAttributes) { return unimplemented; }
ItemCount (HIComboBoxGetItemCount)(HIViewRef inComboBox) { HIToolboxPlaceholder(__func__); }
OSStatus (HIComboBoxInsertTextItemAtIndex)(HIViewRef inComboBox, CFIndex inIndex, CFStringRef inText) { return unimplemented; }
Boolean (HIComboBoxIsListVisible)(HIViewRef inComboBox) { HIToolboxPlaceholder(__func__); }
OSStatus (HIComboBoxRemoveItemAtIndex)(HIViewRef inComboBox, CFIndex inIndex) { return unimplemented; }
OSStatus (HIComboBoxSetListVisible)(HIViewRef inComboBox, Boolean inVisible) { return unimplemented; }
CFStringRef (HICopyAccessibilityActionDescription)(CFStringRef inAction) { HIToolboxPlaceholder(__func__); }
CFStringRef (HICopyAccessibilityRoleDescription)(CFStringRef inRole, CFStringRef inSubrole) { HIToolboxPlaceholder(__func__); }
OSStatus (HICreateTransformedCGImage)(CGImageRef inImage, OptionBits inTransform, CGImageRef *outImage) { return unimplemented; }
Boolean (HIDisclosureTriangleGetDisplaysTitle)(HIViewRef inDisclosureTriangle) { HIToolboxPlaceholder(__func__); }
OSStatus (HIDisclosureTriangleSetDisplaysTitle)(HIViewRef inDisclosureTriangle, Boolean inDisplaysTitle) { return unimplemented; }
CGFloat (HIGetScaleFactor)(void) { HIToolboxPlaceholder(__func__); }
Boolean (HIGrowBoxViewIsTransparent)(HIViewRef inGrowBoxView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIGrowBoxViewSetTransparent)(HIViewRef inGrowBoxView, Boolean inTransparent) { return unimplemented; }
CGImageRef (HIImageViewCopyImage)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIImageViewCreate)(CGImageRef inImage, HIViewRef *outView) { return unimplemented; }
CGFloat (HIImageViewGetAlpha)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
HIImageViewAutoTransformOptions (HIImageViewGetAutoTransform)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
Boolean (HIImageViewGetScaleToFit)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
Boolean (HIImageViewIsOpaque)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIImageViewSetAlpha)(HIViewRef inView, CGFloat inAlpha) { return unimplemented; }
OSStatus (HIImageViewSetAutoTransform)(HIViewRef inView, HIImageViewAutoTransformOptions inOptions) { return unimplemented; }
OSStatus (HIImageViewSetImage)(HIViewRef inView, CGImageRef inImage) { return unimplemented; }
OSStatus (HIImageViewSetOpaque)(HIViewRef inView, Boolean inOpaque) { return unimplemented; }
OSStatus (HIImageViewSetScaleToFit)(HIViewRef inView, Boolean inScaleToFit) { return unimplemented; }
OSStatus (HIMenuCopyAttributedItemText)(MenuRef inMenu, MenuItemIndex inItem, CFAttributedStringRef *outText) { return unimplemented; }
OSStatus (HIMenuCopyFont)(MenuRef inMenu, MenuItemIndex inItem, CTFontRef *outFont) { return unimplemented; }
OSStatus (HIMenuCopyItemViewClass)(MenuRef inMenu, MenuItemIndex inItem, CFStringRef *outClassID, EventRef *outInitEvent) { return unimplemented; }
OSStatus (HIMenuCopyParents)(MenuRef inMenu, CFArrayRef *outParents) { return unimplemented; }
OSStatus (HIMenuGetContentView)(MenuRef inMenu, ThemeMenuType inMenuType, HIViewRef *outView) { return unimplemented; }
OSStatus (HIMenuGetItemView)(MenuRef inMenu, MenuItemIndex inItem, ThemeMenuType inMenuType, HIViewRef *outView) { return unimplemented; }
OSStatus (HIMenuItemViewCancelMenuTracking)(HIViewRef inItemView, Boolean inImmediate, UInt32 inDismissalReason) { return unimplemented; }
Boolean (HIMenuItemViewGetEnclosingMenuItem)(HIViewRef inItemView, MenuRef *outMenu, MenuItemIndex *outItem) { HIToolboxPlaceholder(__func__); }
OSStatus (HIMenuSetAttributedItemText)(MenuRef inMenu, MenuItemIndex inItem, CFAttributedStringRef inText) { return unimplemented; }
OSStatus (HIMenuSetFont)(MenuRef inMenu, MenuItemIndex inItem, CTFontRef inFont) { return unimplemented; }
OSStatus (HIMenuSetItemViewClass)(MenuRef inMenu, MenuItemIndex inItem, CFStringRef inClassID, EventRef inInitEvent) { return unimplemented; }
OSStatus (HIMenuSetSelection)(MenuRef inMenu, ThemeMenuType inMenuType, MenuItemIndex inItem) { return unimplemented; }
MenuRef (HIMenuViewGetMenu)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIObjectCopyCustomArchiveData)(HIObjectRef inObject, CFDictionaryRef *outCustomData) { return unimplemented; }
Boolean (HIObjectIsAccessibilityIgnored)(HIObjectRef inObject) { HIToolboxPlaceholder(__func__); }
OSStatus (HIObjectOverrideAccessibilityContainment)(HIObjectRef inHIObject, AXUIElementRef inDesiredParent, AXUIElementRef inDesiredWindow, AXUIElementRef inDesiredTopLevelUIElement) { return unimplemented; }
OSStatus (HIObjectSetAccessibilityIgnored)(HIObjectRef inObject, Boolean inIgnored) { return unimplemented; }
OSStatus (HIObjectSetArchivingIgnored)(HIObjectRef inObject, Boolean inIgnored) { return unimplemented; }
OSStatus (HIObjectSetAuxiliaryAccessibilityAttribute)(HIObjectRef inHIObject, UInt64 inIdentifier, CFStringRef inAttributeName, CFTypeRef inAttributeData) { return unimplemented; }
OSStatus (HIObjectSetCustomArchiveData)(HIObjectRef inObject, CFDictionaryRef inCustomData) { return unimplemented; }
Boolean (HIScrollViewCanNavigate)(HIViewRef inView, HIScrollViewAction inAction) { HIToolboxPlaceholder(__func__); }
OSStatus (HIScrollViewCreate)(OptionBits inOptions, HIViewRef *outView) { return unimplemented; }
Boolean (HIScrollViewGetScrollBarAutoHide)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIScrollViewNavigate)(HIViewRef inView, HIScrollViewAction inAction) { return unimplemented; }
OSStatus (HIScrollViewSetScrollBarAutoHide)(HIViewRef inView, Boolean inAutoHide) { return unimplemented; }
OSStatus (HISearchFieldChangeAttributes)(HIViewRef inSearchField, OptionBits inAttributesToSet, OptionBits inAttributesToClear) { return unimplemented; }
OSStatus (HISearchFieldCopyDescriptiveText)(HIViewRef inSearchField, CFStringRef *outDescription) { return unimplemented; }
OSStatus (HISearchFieldCreate)(const HIRect *inBounds, OptionBits inAttributes, MenuRef inSearchMenu, CFStringRef inDescriptiveText, HIViewRef *outRef) { return unimplemented; }
OSStatus (HISearchFieldGetAttributes)(HIViewRef inSearchField, OptionBits *outAttributes) { return unimplemented; }
OSStatus (HISearchFieldGetSearchMenu)(HIViewRef inSearchField, MenuRef *outSearchMenu) { return unimplemented; }
OSStatus (HISearchFieldSetDescriptiveText)(HIViewRef inSearchField, CFStringRef inDescription) { return unimplemented; }
OSStatus (HISearchFieldSetSearchMenu)(HIViewRef inSearchField, MenuRef inSearchMenu) { return unimplemented; }
OSStatus (HISegmentedViewChangeSegmentAttributes)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, OptionBits inAttributesToSet, OptionBits inAttributesToClear) { return unimplemented; }
OSStatus (HISegmentedViewCopySegmentImage)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, HIViewImageContentInfo *ioImage) { return unimplemented; }
OSStatus (HISegmentedViewCopySegmentLabel)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, CFStringRef *outLabel) { return unimplemented; }
OSStatus (HISegmentedViewCreate)(const HIRect *inBounds, HIViewRef *outRef) { return unimplemented; }
OptionBits (HISegmentedViewGetSegmentAttributes)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased) { HIToolboxPlaceholder(__func__); }
HISegmentBehavior (HISegmentedViewGetSegmentBehavior)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased) { HIToolboxPlaceholder(__func__); }
UInt32 (HISegmentedViewGetSegmentCommand)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased) { HIToolboxPlaceholder(__func__); }
CGFloat (HISegmentedViewGetSegmentContentWidth)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, Boolean *outAutoCalculated) { HIToolboxPlaceholder(__func__); }
UInt32 (HISegmentedViewGetSegmentCount)(HIViewRef inSegmentedView) { HIToolboxPlaceholder(__func__); }
HIViewImageContentType (HISegmentedViewGetSegmentImageContentType)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased) { HIToolboxPlaceholder(__func__); }
SInt32 (HISegmentedViewGetSegmentValue)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased) { HIToolboxPlaceholder(__func__); }
Boolean (HISegmentedViewIsSegmentEnabled)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased) { HIToolboxPlaceholder(__func__); }
OSStatus (HISegmentedViewSetSegmentBehavior)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, HISegmentBehavior inBehavior) { return unimplemented; }
OSStatus (HISegmentedViewSetSegmentCommand)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, UInt32 inCommand) { return unimplemented; }
OSStatus (HISegmentedViewSetSegmentContentWidth)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, Boolean inAutoCalculateWidth, CGFloat inWidth) { return unimplemented; }
OSStatus (HISegmentedViewSetSegmentCount)(HIViewRef inSegmentedView, UInt32 inSegmentCount) { return unimplemented; }
OSStatus (HISegmentedViewSetSegmentEnabled)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, Boolean inEnabled) { return unimplemented; }
OSStatus (HISegmentedViewSetSegmentImage)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, const HIViewImageContentInfo *inImage) { return unimplemented; }
OSStatus (HISegmentedViewSetSegmentLabel)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, CFStringRef inLabel) { return unimplemented; }
OSStatus (HISegmentedViewSetSegmentValue)(HIViewRef inSegmentedView, UInt32 inSegmentIndexOneBased, SInt32 inValue) { return unimplemented; }
ControlSliderOrientation (HISliderGetThumbOrientation)(HIViewRef inSlider) { HIToolboxPlaceholder(__func__); }
ItemCount (HISliderGetTickMarkCount)(HIViewRef inSlider) { HIToolboxPlaceholder(__func__); }
OSStatus (HISliderSetThumbOrientation)(HIViewRef inSlider, ControlSliderOrientation inOrientation) { return unimplemented; }
OSStatus (HISliderSetTickMarkCount)(HIViewRef inSlider, ItemCount inNumTicks) { return unimplemented; }
OSStatus (HITextViewCopyBackgroundColor)(HIViewRef inTextView, CGColorRef *outColor) { return unimplemented; }
OSStatus (HITextViewCreate)(const HIRect *inBoundsRect, OptionBits inOptions, TXNFrameOptions inTXNFrameOptions, HIViewRef *outTextView) { return unimplemented; }
TXNObject (HITextViewGetTXNObject)(HIViewRef inTextView) { HIToolboxPlaceholder(__func__); }
OSStatus (HITextViewSetBackgroundColor)(HIViewRef inTextView, CGColorRef inColor) { return unimplemented; }
OSStatus (HIToolbarAppendItem)(HIToolbarRef inToolbar, HIToolbarItemRef inItem) { return unimplemented; }
OSStatus (HIToolbarChangeAttributes)(HIToolbarRef inToolbar, OptionBits inAttrsToSet, OptionBits inAttrsToClear) { return unimplemented; }
OSStatus (HIToolbarCopyIdentifier)(HIToolbarRef inToolbar, CFStringRef *outIdentifier) { return unimplemented; }
OSStatus (HIToolbarCopyItems)(HIToolbarRef inToolbar, CFArrayRef *outItems) { return unimplemented; }
OSStatus (HIToolbarCreate)(CFStringRef inIdentifier, OptionBits inAttributes, HIToolbarRef *outToolbar) { return unimplemented; }
OSStatus (HIToolbarCreateItemWithIdentifier)(HIToolbarRef inToolbar, CFStringRef inIdentifier, CFTypeRef inConfigData, HIToolbarItemRef *outItem) { return unimplemented; }
OSStatus (HIToolbarGetAttributes)(HIToolbarRef inToolbar, OptionBits *outAttributes) { return unimplemented; }
HIObjectRef (HIToolbarGetDelegate)(HIToolbarRef inToolbar) { HIToolboxPlaceholder(__func__); }
OSStatus (HIToolbarGetDisplayMode)(HIToolbarRef inToolbar, HIToolbarDisplayMode *outDisplayMode) { return unimplemented; }
OSStatus (HIToolbarGetDisplaySize)(HIToolbarRef inToolbar, HIToolbarDisplaySize *outSize) { return unimplemented; }
OSStatus (HIToolbarGetSelectedItemInWindow)(HIToolbarRef inToolbar, WindowRef inWindow, HIToolbarItemRef *outItem) { return unimplemented; }
OSStatus (HIToolbarInsertItemAtIndex)(HIToolbarRef inToolbar, HIToolbarItemRef inItem, CFIndex inIndex) { return unimplemented; }
OSStatus (HIToolbarItemChangeAttributes)(HIToolbarItemRef inItem, OptionBits inAttrsToSet, OptionBits inAttrsToClear) { return unimplemented; }
OSStatus (HIToolbarItemChangeAttributesInWindow)(HIToolbarItemRef inItem, WindowRef inWindow, OptionBits inAttrsToSet, OptionBits inAttrsToClear, OptionBits inAttrsToNoLongerOverride) { return unimplemented; }
OSStatus (HIToolbarItemConfigDataChanged)(HIToolbarItemRef inItem) { return unimplemented; }
OSStatus (HIToolbarItemCopyHelpText)(HIToolbarItemRef inItem, CFStringRef *outShortText, CFStringRef *outLongText) { return unimplemented; }
OSStatus (HIToolbarItemCopyIconRef)(HIToolbarItemRef inItem, IconRef *outIcon) { return unimplemented; }
OSStatus (HIToolbarItemCopyIdentifier)(HIToolbarItemRef inItem, CFStringRef *outIdentifier) { return unimplemented; }
OSStatus (HIToolbarItemCopyImage)(HIToolbarItemRef inItem, CGImageRef *outImage) { return unimplemented; }
OSStatus (HIToolbarItemCopyLabel)(HIToolbarItemRef inItem, CFStringRef *outLabel) { return unimplemented; }
OSStatus (HIToolbarItemCopyMenu)(HIToolbarItemRef inItem, MenuRef *outMenu) { return unimplemented; }
OSStatus (HIToolbarItemCreate)(CFStringRef inIdentifier, OptionBits inOptions, HIToolbarItemRef *outItem) { return unimplemented; }
OSStatus (HIToolbarItemGetAttributes)(HIToolbarItemRef inItem, OptionBits *outAttributes) { return unimplemented; }
OSStatus (HIToolbarItemGetAttributesInWindow)(HIToolbarItemRef inItem, WindowRef inWindow, OptionBits *outOverriddenAttributes, OptionBits *outCombinedAttributes) { return unimplemented; }
OSStatus (HIToolbarItemGetCommandID)(HIToolbarItemRef inItem, MenuCommand *outCommandID) { return unimplemented; }
HIToolbarRef (HIToolbarItemGetToolbar)(HIToolbarItemRef inItem) { HIToolboxPlaceholder(__func__); }
Boolean (HIToolbarItemIsEnabled)(HIToolbarItemRef inItem) { HIToolboxPlaceholder(__func__); }
OSStatus (HIToolbarItemSetCommandID)(HIToolbarItemRef inItem, MenuCommand inCommandID) { return unimplemented; }
OSStatus (HIToolbarItemSetEnabled)(HIToolbarItemRef inItem, Boolean inEnabled) { return unimplemented; }
OSStatus (HIToolbarItemSetHelpText)(HIToolbarItemRef inItem, CFStringRef inShortText, CFStringRef inLongText) { return unimplemented; }
OSStatus (HIToolbarItemSetIconRef)(HIToolbarItemRef inItem, IconRef inIcon) { return unimplemented; }
OSStatus (HIToolbarItemSetImage)(HIToolbarItemRef inItem, CGImageRef inImage) { return unimplemented; }
OSStatus (HIToolbarItemSetLabel)(HIToolbarItemRef inItem, CFStringRef inLabel) { return unimplemented; }
OSStatus (HIToolbarItemSetMenu)(HIToolbarItemRef inItem, MenuRef inMenu) { return unimplemented; }
OSStatus (HIToolbarRemoveItemAtIndex)(HIToolbarRef inToolbar, CFIndex inIndex) { return unimplemented; }
OSStatus (HIToolbarSetDelegate)(HIToolbarRef inToolbar, HIObjectRef inDelegate) { return unimplemented; }
OSStatus (HIToolbarSetDisplayMode)(HIToolbarRef inToolbar, HIToolbarDisplayMode inDisplayMode) { return unimplemented; }
OSStatus (HIToolbarSetDisplaySize)(HIToolbarRef inToolbar, HIToolbarDisplaySize inSize) { return unimplemented; }
OSStatus (HIToolbarSetItemsWithIdentifiers)(HIToolbarRef inToolbar, CFArrayRef inArray) { return unimplemented; }
OSStatus (HIViewAddSubview)(HIViewRef inParent, HIViewRef inNewChild) { return unimplemented; }
OSStatus (HIViewAdvanceFocus)(HIViewRef inRootForFocus, EventModifiers inModifiers) { return unimplemented; }
OSStatus (HIViewAdvanceFocusWithOptions)(HIViewRef inRootForFocus, UInt32 inModifiers, OptionBits inOptions) { return unimplemented; }
OSStatus (HIViewApplyLayout)(HIViewRef inView) { return unimplemented; }
OSStatus (HIViewChangeAttributes)(HIViewRef inView, OptionBits inAttrsToSet, OptionBits inAttrsToClear) { return unimplemented; }
OSStatus (HIViewChangeFeatures)(HIViewRef inView, HIViewFeatures inFeaturesToSet, HIViewFeatures inFeaturesToClear) { return unimplemented; }
OSStatus (HIViewChangeTrackingArea)(HIViewTrackingAreaRef inArea, HIShapeRef inShape) { return unimplemented; }
OSStatus (HIViewClick)(HIViewRef inView, EventRef inEvent) { return unimplemented; }
OSStatus (HIViewConvertPoint)(HIPoint *ioPoint, HIViewRef inSourceView, HIViewRef inDestView) { return unimplemented; }
OSStatus (HIViewConvertRect)(HIRect *ioRect, HIViewRef inSourceView, HIViewRef inDestView) { return unimplemented; }
OSStatus (HIViewConvertRegion)(RgnHandle ioRgn, HIViewRef inSourceView, HIViewRef inDestView) { return unimplemented; }
OSStatus (HIViewCopyImageContentWithSize)(HIViewRef inView, HIViewPartCode inPart, ByteCount inContentSize, HIViewContentInfo *outContent) { return unimplemented; }
OSStatus (HIViewCopyShape)(HIViewRef inView, HIViewPartCode inPart, HIShapeRef *outShape) { return unimplemented; }
CFStringRef (HIViewCopyText)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
CFIndex (HIViewCountSubviews)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewCreateOffscreenImage)(HIViewRef inView, OptionBits inOptions, HIRect *outFrame, CGImageRef *outImage) { return unimplemented; }
OSStatus (HIViewDisposeTrackingArea)(HIViewTrackingAreaRef inArea) { return unimplemented; }
OSStatus (HIViewDrawCGImage)(CGContextRef inContext, const HIRect *inBounds, CGImageRef inImage) { return unimplemented; }
OSStatus (HIViewFindByID)(HIViewRef inStartView, HIViewID inID, HIViewRef *outView) { return unimplemented; }
OSStatus (HIViewFlashDirtyArea)(WindowRef inWindow) { return unimplemented; }
OSStatus (HIViewGetAttributes)(HIViewRef inView, OptionBits *outAttrs) { return unimplemented; }
OSStatus (HIViewGetBounds)(HIViewRef inView, HIRect *outRect) { return unimplemented; }
OSStatus (HIViewGetCommandID)(HIViewRef inView, UInt32 *outCommandID) { return unimplemented; }
EventTargetRef (HIViewGetEventTarget)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewGetFeatures)(HIViewRef inView, HIViewFeatures *outFeatures) { return unimplemented; }
HIViewRef (HIViewGetFirstSubview)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewGetFocus)(WindowRef inWindow, HIViewRef *outView, HIViewPartCode *outPart) { return unimplemented; }
OSStatus (HIViewGetFocusPart)(HIViewRef inView, HIViewPartCode *outFocusPart) { return unimplemented; }
OSStatus (HIViewGetFrame)(HIViewRef inView, HIRect *outRect) { return unimplemented; }
OSStatus (HIViewGetID)(HIViewRef inView, HIViewID *outID) { return unimplemented; }
OSStatus (HIViewGetIndexedSubview)(HIViewRef inView, CFIndex inSubviewIndex, HIViewRef *outSubview) { return unimplemented; }
OSStatus (HIViewGetKind)(HIViewRef inView, HIViewKind *outViewKind) { return unimplemented; }
HIViewRef (HIViewGetLastSubview)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewGetLayoutInfo)(HIViewRef inView, HILayoutInfo *outLayoutInfo) { return unimplemented; }
SInt32 (HIViewGetMaximum)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
SInt32 (HIViewGetMinimum)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
Boolean (HIViewGetNeedsDisplay)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
HIViewRef (HIViewGetNextView)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewGetOptimalBounds)(HIViewRef inView, HIRect *outBounds, CGFloat *outBaseLineOffset) { return unimplemented; }
OSStatus (HIViewGetPartHit)(HIViewRef inView, const HIPoint *inPoint, HIViewPartCode *outPart) { return unimplemented; }
HIViewRef (HIViewGetPreviousView)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
HIViewRef (HIViewGetRoot)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewGetSizeConstraints)(HIViewRef inView, HISize *outMinSize, HISize *outMaxSize) { return unimplemented; }
OSStatus (HIViewGetSubviewHit)(HIViewRef inView, const HIPoint *inPoint, Boolean inDeep, HIViewRef *outView) { return unimplemented; }
HIViewRef (HIViewGetSuperview)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewGetThemeTextInfo)(HIViewRef inView, HIViewPartCode inPart, UInt32 inVersion, HIThemeTextInfo *outTextInfo) { return unimplemented; }
OSStatus (HIViewGetTrackingAreaID)(HIViewTrackingAreaRef inArea, HIViewTrackingAreaID *outID) { return unimplemented; }
SInt32 (HIViewGetValue)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewGetViewForMouseEvent)(HIViewRef inView, EventRef inEvent, HIViewRef *outView) { return unimplemented; }
SInt32 (HIViewGetViewSize)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
WindowRef (HIViewGetWindow)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
Boolean (HIViewIsActive)(HIViewRef inView, Boolean *outIsLatentActive) { HIToolboxPlaceholder(__func__); }
Boolean (HIViewIsCompositingEnabled)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
Boolean (HIViewIsDrawingEnabled)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
Boolean (HIViewIsEnabled)(HIViewRef inView, Boolean *outIsLatentEnabled) { HIToolboxPlaceholder(__func__); }
Boolean (HIViewIsLatentlyVisible)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
Boolean (HIViewIsLayoutActive)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
Boolean (HIViewIsLayoutLatentlyActive)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
Boolean (HIViewIsValid)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
Boolean (HIViewIsVisible)(HIViewRef inView) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewMoveBy)(HIViewRef inView, CGFloat inDX, CGFloat inDY) { return unimplemented; }
OSStatus (HIViewNewTrackingArea)(HIViewRef inView, HIShapeRef inShape, HIViewTrackingAreaID inID, HIViewTrackingAreaRef *outRef) { return unimplemented; }
OSStatus (HIViewPlaceInSuperviewAt)(HIViewRef inView, CGFloat inX, CGFloat inY) { return unimplemented; }
OSStatus (HIViewRegionChanged)(HIViewRef inView, HIViewPartCode inRegionCode) { return unimplemented; }
void (HIViewReleaseImageContent)(HIViewContentInfo *ioContent) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewRemoveFromSuperview)(HIViewRef inView) { return unimplemented; }
OSStatus (HIViewRender)(HIViewRef inView) { return unimplemented; }
OSStatus (HIViewReshapeStructure)(HIViewRef inView) { return unimplemented; }
OSStatus (HIViewResumeLayout)(HIViewRef inView) { return unimplemented; }
void (HIViewRetainImageContent)(const HIViewContentInfo *inContent) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewScrollRect)(HIViewRef inView, const HIRect *inRect, CGFloat inDX, CGFloat inDY) { return unimplemented; }
OSStatus (HIViewSetActivated)(HIViewRef inView, Boolean inSetActivated) { return unimplemented; }
OSStatus (HIViewSetBoundsOrigin)(HIViewRef inView, CGFloat inX, CGFloat inY) { return unimplemented; }
OSStatus (HIViewSetCommandID)(HIViewRef inView, UInt32 inCommandID) { return unimplemented; }
OSStatus (HIViewSetDrawingEnabled)(HIViewRef inView, Boolean inEnabled) { return unimplemented; }
OSStatus (HIViewSetEnabled)(HIViewRef inView, Boolean inSetEnabled) { return unimplemented; }
OSStatus (HIViewSetFirstSubViewFocus)(HIViewRef inParent, HIViewRef inSubView) { return unimplemented; }
OSStatus (HIViewSetFocus)(HIViewRef inView, HIViewPartCode inPart, OptionBits inOptions) { return unimplemented; }
OSStatus (HIViewSetFrame)(HIViewRef inView, const HIRect *inRect) { return unimplemented; }
OSStatus (HIViewSetHilite)(HIViewRef inView, HIViewPartCode inHilitePart) { return unimplemented; }
OSStatus (HIViewSetID)(HIViewRef inView, HIViewID inID) { return unimplemented; }
OSStatus (HIViewSetImageContent)(HIViewRef inView, HIViewPartCode inPart, const HIViewContentInfo *inContent) { return unimplemented; }
OSStatus (HIViewSetLayoutInfo)(HIViewRef inView, const HILayoutInfo *inLayoutInfo) { return unimplemented; }
OSStatus (HIViewSetMaximum)(HIViewRef inView, SInt32 inMaximum) { return unimplemented; }
OSStatus (HIViewSetMinimum)(HIViewRef inView, SInt32 inMinimum) { return unimplemented; }
OSStatus (HIViewSetNeedsDisplay)(HIViewRef inView, Boolean inNeedsDisplay) { return unimplemented; }
OSStatus (HIViewSetNeedsDisplayInRect)(HIViewRef inView, const HIRect *inRect, Boolean inNeedsDisplay) { return unimplemented; }
OSStatus (HIViewSetNeedsDisplayInRegion)(HIViewRef inView, RgnHandle inRgn, Boolean inNeedsDisplay) { return unimplemented; }
OSStatus (HIViewSetNeedsDisplayInShape)(HIViewRef inView, HIShapeRef inArea, Boolean inNeedsDisplay) { return unimplemented; }
OSStatus (HIViewSetNextFocus)(HIViewRef inView, HIViewRef inNextFocus) { return unimplemented; }
OSStatus (HIViewSetSubviewsNeedDisplayInShape)(HIViewRef inView, HIShapeRef inArea, Boolean inNeedsDisplay) { return unimplemented; }
OSStatus (HIViewSetText)(HIViewRef inView, CFStringRef inText) { return unimplemented; }
OSStatus (HIViewSetTextFont)(HIViewRef inView, HIViewPartCode inPart, CTFontRef inFont) { return unimplemented; }
OSStatus (HIViewSetTextHorizontalFlush)(HIViewRef inView, HIViewPartCode inPart, HIThemeTextHorizontalFlush inHFlush) { return unimplemented; }
OSStatus (HIViewSetTextTruncation)(HIViewRef inView, HIViewPartCode inPart, HIThemeTextTruncation inTrunc) { return unimplemented; }
OSStatus (HIViewSetTextVerticalFlush)(HIViewRef inView, HIViewPartCode inPart, HIThemeTextVerticalFlush inVFlush) { return unimplemented; }
OSStatus (HIViewSetUpTextColor)(HIViewRef inView, CGContextRef inContext) { return unimplemented; }
OSStatus (HIViewSetValue)(HIViewRef inView, SInt32 inValue) { return unimplemented; }
OSStatus (HIViewSetViewSize)(HIViewRef inView, SInt32 inViewSize) { return unimplemented; }
OSStatus (HIViewSetVisible)(HIViewRef inView, Boolean inVisible) { return unimplemented; }
OSStatus (HIViewSetZOrder)(HIViewRef inView, HIViewZOrderOp inOp, HIViewRef inOther) { return unimplemented; }
Boolean (HIViewShowsFocus)(HIViewRef inView, HIViewPartCode inPart) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewSimulateClick)(HIViewRef inView, HIViewPartCode inPartToClick, UInt32 inModifiers, HIViewPartCode *outPartClicked) { return unimplemented; }
Boolean (HIViewSubtreeContainsFocus)(HIViewRef inSubtreeStart) { HIToolboxPlaceholder(__func__); }
OSStatus (HIViewSuspendLayout)(HIViewRef inView) { return unimplemented; }
OSStatus (HIViewTrackMouseLocation)(HIViewRef inView, OptionBits inOptions, EventTimeout inTimeout, ItemCount inClientEventCount, EventTypeSpec *inClientEventList, HIPoint *outWhere, UInt32 *outModifiers, EventRef *outEvent, MouseTrackingResult *outResult) { return unimplemented; }
OSStatus (HIViewTrackMouseShape)(HIViewRef inView, HIShapeRef inShape, Boolean *ioWasInShape, OptionBits inOptions, EventTimeout inTimeout, ItemCount inClientEventCount, EventTypeSpec *inClientEventList, UInt32 *outModifiers, EventRef *outEvent, MouseTrackingResult *outResult) { return unimplemented; }
OSStatus (HIWindowChangeAttributes)(WindowRef inWindow, const int *inAttrToSet, const int *inAttrToClear) { return unimplemented; }
OSStatus (HIWindowChangeAvailability)(WindowRef inWindow, HIWindowAvailability inSetAvailability, HIWindowAvailability inClearAvailability) { return unimplemented; }
OSStatus (HIWindowChangeClass)(WindowRef inWindow, WindowClass inWindowClass) { return unimplemented; }
OSStatus (HIWindowChangeFeatures)(WindowRef inWindow, UInt64 inSetThese, UInt64 inClearThese) { return unimplemented; }
OSStatus (HIWindowConstrain)(WindowRef inWindow, WindowRegionCode inRegionCode, WindowConstrainOptions inOptions, HICoordinateSpace inSpace, const HIRect *inScreenBounds, const HISize *inMinimumSize, HIRect *ioBounds) { return unimplemented; }
OSStatus (HIWindowCopyAvailablePositioningShape)(CGDirectDisplayID inDisplay, HICoordinateSpace inSpace, HIShapeRef *outShape) { return unimplemented; }
OSStatus (HIWindowCopyDrawers)(WindowRef inWindow, CFArrayRef *outDrawers) { return unimplemented; }
OSStatus (HIWindowCopyShape)(WindowRef inWindow, WindowRegionCode inRegion, HICoordinateSpace inSpace, HIShapeRef *outShape) { return unimplemented; }
OSStatus (HIWindowCreate)(WindowClass inClass, const int *inAttributes, const WindowDefSpec *inDefSpec, HICoordinateSpace inSpace, const HIRect *inBounds, WindowRef *outWindow) { return unimplemented; }
OSStatus (HIWindowCreateCollapsedDockTileContext)(WindowRef inWindow, CGContextRef *outContext, HISize *outContextSize) { return unimplemented; }
OSStatus (HIWindowFindAtLocation)(const HIPoint *inLocation, HICoordinateSpace inSpace, WindowRef inStartWindow, OptionBits inOptions, WindowRef *outWindow, WindowPartCode *outWindowPart, HIPoint *outWindowLocation) { return unimplemented; }
OSStatus (HIWindowFlush)(WindowRef inWindow) { return unimplemented; }
WindowRef (HIWindowFromCGWindowID)(CGWindowID inWindowID) { HIToolboxPlaceholder(__func__); }
OSStatus (HIWindowGetAvailability)(WindowRef inWindow, HIWindowAvailability *outAvailability) { return unimplemented; }
OSStatus (HIWindowGetAvailablePositioningBounds)(CGDirectDisplayID inDisplay, HICoordinateSpace inSpace, HIRect *outAvailableRect) { return unimplemented; }
HIWindowBackingLocation (HIWindowGetBackingLocation)(WindowRef inWindow, HIWindowBackingLocation *outPreferredLocation) { HIToolboxPlaceholder(__func__); }
OSStatus (HIWindowGetBounds)(WindowRef inWindow, WindowRegionCode inRegion, HICoordinateSpace inSpace, HIRect *outBounds) { return unimplemented; }
CGWindowID (HIWindowGetCGWindowID)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
HIContentBorderMetrics (HIWindowGetContentBorderThickness)(HIWindowRef inWindow) { HIToolboxPlaceholder(__func__); }
OSStatus (HIWindowGetGreatestAreaDisplay)(WindowRef inWindow, WindowRegionCode inRegion, HICoordinateSpace inSpace, CGDirectDisplayID *outGreatestDisplay, HIRect *outGreatestDisplayRect) { return unimplemented; }
OSStatus (HIWindowGetIdealUserState)(WindowRef inWindow, HICoordinateSpace inSpace, HIRect *outUserState) { return unimplemented; }
OSStatus (HIWindowGetProxyFSRef)(WindowRef window, FSRef *outRef) { return unimplemented; }
OSStatus (HIWindowGetScaleMode)(WindowRef inWindow, HIWindowScaleMode *outMode, CGFloat *outScaleFactor) { return unimplemented; }
HIWindowSharingType (HIWindowGetSharingType)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
OSStatus (HIWindowGetThemeBackground)(WindowRef inWindow, ThemeBrush *outThemeBrush) { return unimplemented; }
OSStatus (HIWindowInvalidateShadow)(WindowRef inWindow) { return unimplemented; }
Boolean (HIWindowIsAttributeAvailable)(WindowClass inClass, int inAttr) { HIToolboxPlaceholder(__func__); }
Boolean (HIWindowIsDocumentModalTarget)(WindowRef inWindow, WindowRef *outOwner) { HIToolboxPlaceholder(__func__); }
Boolean (HIWindowIsInStandardState)(WindowRef inWindow, const HISize *inIdealSize, HICoordinateSpace inSpace, HIRect *outIdealStandardState) { HIToolboxPlaceholder(__func__); }
OSStatus (HIWindowReleaseCollapsedDockTileContext)(WindowRef inWindow, CGContextRef inContext) { return unimplemented; }
OSStatus (HIWindowSetBackingLocation)(WindowRef inWindow, HIWindowBackingLocation inLocation) { return unimplemented; }
OSStatus (HIWindowSetBounds)(WindowRef inWindow, WindowRegionCode inRegion, HICoordinateSpace inSpace, const HIRect *inBounds) { return unimplemented; }
OSStatus (HIWindowSetContentBorderThickness)(HIWindowRef inWindow, const HIContentBorderMetrics *inBorderThickness) { return unimplemented; }
OSStatus (HIWindowSetIdealUserState)(WindowRef inWindow, HICoordinateSpace inSpace, const HIRect *inUserState) { return unimplemented; }
OSStatus (HIWindowSetProxyFSRef)(WindowRef window, const FSRef *inRef) { return unimplemented; }
OSStatus (HIWindowSetSharingType)(WindowRef inWindow, HIWindowSharingType inType) { return unimplemented; }
OSStatus (HIWindowSetToolbarView)(WindowRef inWindow, HIViewRef inView) { return unimplemented; }
Boolean (HIWindowShowsFocus)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
Boolean (HIWindowTestAttribute)(WindowRef inWindow, int inAttr) { HIToolboxPlaceholder(__func__); }
OSStatus (HIWindowTrackProxyDrag)(WindowRef inWindow, EventRef inEvent, DragRef inDrag) { return unimplemented; }
Boolean (HMAreHelpTagsDisplayed)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (HMDisplayTag)(const HMHelpContentRec *inContent) { return unimplemented; }
OSStatus (HMGetControlContentCallback)(ControlRef inControl, HMControlContentUPP *outContentUPP) { return unimplemented; }
OSStatus (HMGetControlHelpContent)(ControlRef inControl, HMHelpContentRec *outContent) { return unimplemented; }
OSStatus (HMGetHelpMenu)(MenuRef *outHelpMenu, MenuItemIndex *outFirstCustomItemIndex) { return unimplemented; }
OSStatus (HMGetMenuItemContentCallback)(MenuRef inMenu, HMMenuItemContentUPP *outContentUPP) { return unimplemented; }
OSStatus (HMGetMenuItemHelpContent)(MenuRef inMenu, MenuItemIndex inItem, HMHelpContentRec *outContent) { return unimplemented; }
OSStatus (HMGetMenuTitleContentCallback)(MenuRef inMenu, HMMenuTitleContentUPP *outContentUPP) { return unimplemented; }
OSStatus (HMGetTagDelay)(Duration *outDelay) { return unimplemented; }
OSStatus (HMGetWindowContentCallback)(WindowRef inWindow, HMWindowContentUPP *outContentUPP) { return unimplemented; }
OSStatus (HMGetWindowHelpContent)(WindowRef inWindow, HMHelpContentRec *outContent) { return unimplemented; }
OSStatus (HMHideTag)(void) { return unimplemented; }
OSStatus (HMHideTagWithOptions)(OptionBits inOptions) { return unimplemented; }
OSStatus (HMInstallControlContentCallback)(ControlRef inControl, HMControlContentUPP inContentUPP) { return unimplemented; }
OSStatus (HMInstallMenuItemContentCallback)(MenuRef inMenu, HMMenuItemContentUPP inContentUPP) { return unimplemented; }
OSStatus (HMInstallMenuTitleContentCallback)(MenuRef inMenu, HMMenuTitleContentUPP inContentUPP) { return unimplemented; }
OSStatus (HMInstallWindowContentCallback)(WindowRef inWindow, HMWindowContentUPP inContentUPP) { return unimplemented; }
OSStatus (HMSetControlHelpContent)(ControlRef inControl, const HMHelpContentRec *inContent) { return unimplemented; }
OSStatus (HMSetDialogHelpFromBalloonRsrc)(DialogRef inDialog, SInt16 inHdlgRsrcID, SInt16 inItemStart) { return unimplemented; }
OSStatus (HMSetHelpTagsDisplayed)(Boolean inDisplayTags) { return unimplemented; }
OSStatus (HMSetMenuHelpFromBalloonRsrc)(MenuRef inMenu, SInt16 inHmnuRsrcID) { return unimplemented; }
OSStatus (HMSetMenuItemHelpContent)(MenuRef inMenu, MenuItemIndex inItem, const HMHelpContentRec *inContent) { return unimplemented; }
OSStatus (HMSetTagDelay)(Duration inDelay) { return unimplemented; }
OSStatus (HMSetWindowHelpContent)(WindowRef inWindow, const HMHelpContentRec *inContent) { return unimplemented; }
ControlPartCode (HandleControlClick)(ControlRef inControl, Point inWhere, EventModifiers inModifiers, ControlActionUPP inAction) { HIToolboxPlaceholder(__func__); }
OSStatus (HandleControlContextualMenuClick)(ControlRef inControl, Point inWhere, Boolean *menuDisplayed) { return unimplemented; }
OSStatus (HandleControlDragReceive)(ControlRef inControl, DragReference inDrag) { return unimplemented; }
OSStatus (HandleControlDragTracking)(ControlRef inControl, DragTrackingMessage inMessage, DragReference inDrag, Boolean *outLikesDrag) { return unimplemented; }
ControlPartCode (HandleControlKey)(ControlRef inControl, SInt16 inKeyCode, SInt16 inCharCode, EventModifiers inModifiers) { HIToolboxPlaceholder(__func__); }
OSStatus (HandleControlSetCursor)(ControlRef control, Point localPoint, EventModifiers modifiers, Boolean *cursorWasSet) { return unimplemented; }
void (HideControl)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
void (HideDialogItem)(DialogRef theDialog, DialogItemIndex itemNo) { HIToolboxPlaceholder(__func__); }
OSErr (HideDragHilite)(DragRef theDrag) { return unimplemented; }
OSStatus (HideFloatingWindows)(void) { return unimplemented; }
void (HideMenuBar)(void) { HIToolboxPlaceholder(__func__); }
ComponentResult (HidePaletteWindows)(ComponentInstance ts) { HIToolboxPlaceholder(__func__); }
OSStatus (HideSheetWindow)(WindowRef inSheet) { return unimplemented; }
void (HideWindow)(WindowRef window) { HIToolboxPlaceholder(__func__); }
void (HiliteControl)(ControlRef theControl, ControlPartCode hiliteState) { HIToolboxPlaceholder(__func__); }
void (HiliteMenu)(MenuID menuID) { HIToolboxPlaceholder(__func__); }
void (HiliteWindow)(WindowRef window, Boolean fHilite) { HIToolboxPlaceholder(__func__); }
OSStatus (HiliteWindowFrameForDrag)(WindowRef window, Boolean hilited) { return unimplemented; }
Boolean (HitTestThemeScrollBarArrows)(const Rect *scrollBarBounds, ThemeTrackEnableState enableState, ThemeTrackPressState pressState, Boolean isHoriz, Point ptHit, Rect *trackBounds, AppearancePartCode *partcode) { HIToolboxPlaceholder(__func__); }
Boolean (HitTestThemeTrack)(const ThemeTrackDrawInfo *drawInfo, Point mousePoint, AppearancePartCode *partHit) { HIToolboxPlaceholder(__func__); }
void (IdleControls)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
OSStatus (InitContextualMenus)(void) { return unimplemented; }
OSStatus (InitDataBrowserCallbacks)(DataBrowserCallbacks *callbacks) { return unimplemented; }
OSStatus (InitDataBrowserCustomCallbacks)(DataBrowserCustomCallbacks *callbacks) { return unimplemented; }
ComponentResult (InitiateTextService)(ComponentInstance ts) { HIToolboxPlaceholder(__func__); }
ComponentResult (InputModePaletteItemHit)(ComponentInstance inInstance, UInt32 inItemID, UInt32 inItemState) { HIToolboxPlaceholder(__func__); }
OSStatus (InsertDialogItem)(DialogRef theDialog, DialogItemIndex afterItem, DialogItemType itemType, Handle itemHandle, const Rect *box) { return unimplemented; }
void (InsertFontResMenu)(MenuRef theMenu, MenuItemIndex afterItem, short scriptFilter) { HIToolboxPlaceholder(__func__); }
void (InsertIntlResMenu)(MenuRef theMenu, ResType theType, MenuItemIndex afterItem, short scriptFilter) { HIToolboxPlaceholder(__func__); }
void (InsertMenu)(MenuRef theMenu, MenuID beforeID) { HIToolboxPlaceholder(__func__); }
void (InsertMenuItem)(MenuRef theMenu, ConstStr255Param itemString, MenuItemIndex afterItem) { HIToolboxPlaceholder(__func__); }
OSStatus (InsertMenuItemText)(MenuRef menu, ConstStr255Param inString, MenuItemIndex afterItem) { return unimplemented; }
OSStatus (InsertMenuItemTextWithCFString)(MenuRef inMenu, CFStringRef inString, MenuItemIndex inAfterItem, MenuItemAttributes inAttributes, MenuCommand inCommandID) { return unimplemented; }
void (InsertResMenu)(MenuRef theMenu, ResType theType, MenuItemIndex afterItem) { HIToolboxPlaceholder(__func__); }
OSStatus (InstallEventLoopIdleTimer)(EventLoopRef inEventLoop, EventTimerInterval inDelay, EventTimerInterval inInterval, EventLoopIdleTimerUPP inTimerProc, void *inTimerData, EventLoopTimerRef *outTimer) { return unimplemented; }
OSErr (InstallReceiveHandler)(DragReceiveHandlerUPP receiveHandler, WindowRef theWindow, void *handlerRefCon) { return unimplemented; }
OSStatus (InstallStandardEventHandler)(EventTargetRef inTarget) { return unimplemented; }
OSErr (InstallTrackingHandler)(DragTrackingHandlerUPP trackingHandler, WindowRef theWindow, void *handlerRefCon) { return unimplemented; }
OSStatus (InstallWindowContentPaintProc)(WindowRef window, WindowPaintUPP paintProc, WindowPaintProcOptions options, void *refCon) { return unimplemented; }
void (InvalMenuBar)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (InvalWindowRect)(WindowRef window, const Rect *bounds) { return unimplemented; }
OSStatus (InvalWindowRgn)(WindowRef window, RgnHandle region) { return unimplemented; }
OSStatus (InvalidateMenuEnabling)(MenuRef inMenu) { return unimplemented; }
OSStatus (InvalidateMenuItems)(MenuRef inMenu, MenuItemIndex inFirstItem, ItemCount inNumItems) { return unimplemented; }
OSStatus (InvalidateMenuSize)(MenuRef inMenu) { return unimplemented; }
Boolean (InvokeAEFilterUPP)(EventRecord *theEvent, SInt32 returnID, AETransactionID transactionID, const AEAddressDesc *sender, AEFilterUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeAEIdleUPP)(EventRecord *theEvent, SInt32 *sleepTime, RgnHandle *mouseRgn, AEIdleUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeCaretHookUPP)(const Rect *r, TEPtr pTE, CaretHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeControlActionUPP)(ControlRef theControl, ControlPartCode partCode, ControlActionUPP userUPP) { HIToolboxPlaceholder(__func__); }
OSStatus (InvokeControlCNTLToCollectionUPP)(const Rect *bounds, SInt16 value, Boolean visible, SInt16 max, SInt16 min, SInt16 procID, SRefCon refCon, ConstStr255Param title, Collection collection, ControlCNTLToCollectionUPP userUPP) { return unimplemented; }
OSStatus (InvokeControlColorUPP)(ControlRef inControl, SInt16 inMessage, SInt16 inDrawDepth, Boolean inDrawInColor, ControlColorUPP userUPP) { return unimplemented; }
SInt32 (InvokeControlDefUPP)(SInt16 varCode, ControlRef theControl, ControlDefProcMessage message, SInt32 param, ControlDefUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeControlEditTextValidationUPP)(ControlRef control, ControlEditTextValidationUPP userUPP) { HIToolboxPlaceholder(__func__); }
ControlKeyFilterResult (InvokeControlKeyFilterUPP)(ControlRef theControl, SInt16 *keyCode, SInt16 *charCode, EventModifiers *modifiers, ControlKeyFilterUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeControlUserPaneActivateUPP)(ControlRef control, Boolean activating, ControlUserPaneActivateUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeControlUserPaneBackgroundUPP)(ControlRef control, ControlBackgroundPtr info, ControlUserPaneBackgroundUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeControlUserPaneDrawUPP)(ControlRef control, ControlPartCode part, ControlUserPaneDrawUPP userUPP) { HIToolboxPlaceholder(__func__); }
ControlPartCode (InvokeControlUserPaneFocusUPP)(ControlRef control, ControlFocusPart action, ControlUserPaneFocusUPP userUPP) { HIToolboxPlaceholder(__func__); }
ControlPartCode (InvokeControlUserPaneHitTestUPP)(ControlRef control, Point where, ControlUserPaneHitTestUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeControlUserPaneIdleUPP)(ControlRef control, ControlUserPaneIdleUPP userUPP) { HIToolboxPlaceholder(__func__); }
ControlPartCode (InvokeControlUserPaneKeyDownUPP)(ControlRef control, SInt16 keyCode, SInt16 charCode, SInt16 modifiers, ControlUserPaneKeyDownUPP userUPP) { HIToolboxPlaceholder(__func__); }
ControlPartCode (InvokeControlUserPaneTrackingUPP)(ControlRef control, Point startPt, ControlActionUPP actionProc, ControlUserPaneTrackingUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeDataBrowserAcceptDragUPP)(ControlRef browser, DragReference theDrag, DataBrowserItemID item, DataBrowserAcceptDragUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeDataBrowserAddDragItemUPP)(ControlRef browser, DragReference theDrag, DataBrowserItemID item, ItemReference *itemRef, DataBrowserAddDragItemUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserDrawItemUPP)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserItemState itemState, const Rect *theRect, SInt16 gdDepth, Boolean colorDevice, DataBrowserDrawItemUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeDataBrowserEditItemUPP)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, CFStringRef theString, Rect *maxEditTextRect, Boolean *shrinkToFit, DataBrowserEditItemUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserGetContextualMenuUPP)(ControlRef browser, MenuRef *menu, UInt32 *helpType, CFStringRef *helpItemString, AEDesc *selection, DataBrowserGetContextualMenuUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeDataBrowserHitTestUPP)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, const Rect *mouseRect, DataBrowserHitTestUPP userUPP) { HIToolboxPlaceholder(__func__); }
DataBrowserDragFlags (InvokeDataBrowserItemAcceptDragUPP)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, DragReference theDrag, DataBrowserItemAcceptDragUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeDataBrowserItemCompareUPP)(ControlRef browser, DataBrowserItemID itemOne, DataBrowserItemID itemTwo, DataBrowserPropertyID sortProperty, DataBrowserItemCompareUPP userUPP) { HIToolboxPlaceholder(__func__); }
OSStatus (InvokeDataBrowserItemDataUPP)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserItemDataRef itemData, Boolean setValue, DataBrowserItemDataUPP userUPP) { return unimplemented; }
void (InvokeDataBrowserItemDragRgnUPP)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, RgnHandle dragRgn, DataBrowserItemDragRgnUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserItemHelpContentUPP)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, DataBrowserItemHelpContentUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserItemNotificationUPP)(ControlRef browser, DataBrowserItemID item, DataBrowserItemNotification message, DataBrowserItemNotificationUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserItemNotificationWithItemUPP)(ControlRef browser, DataBrowserItemID item, DataBrowserItemNotification message, DataBrowserItemDataRef itemData, DataBrowserItemNotificationWithItemUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeDataBrowserItemReceiveDragUPP)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, DataBrowserDragFlags dragFlags, DragReference theDrag, DataBrowserItemReceiveDragUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserItemUPP)(DataBrowserItemID item, DataBrowserItemState state, void *clientData, DataBrowserItemUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserPostProcessDragUPP)(ControlRef browser, DragReference theDrag, OSStatus trackDragResult, DataBrowserPostProcessDragUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeDataBrowserReceiveDragUPP)(ControlRef browser, DragReference theDrag, DataBrowserItemID item, DataBrowserReceiveDragUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserSelectContextualMenuUPP)(ControlRef browser, MenuRef menu, UInt32 selectionType, SInt16 menuID, MenuItemIndex menuItem, DataBrowserSelectContextualMenuUPP userUPP) { HIToolboxPlaceholder(__func__); }
DataBrowserTrackingResult (InvokeDataBrowserTrackingUPP)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, Point startPt, EventModifiers modifiers, DataBrowserTrackingUPP userUPP) { HIToolboxPlaceholder(__func__); }
OSErr (InvokeDragDrawingUPP)(DragRegionMessage message, RgnHandle showRegion, Point showOrigin, RgnHandle hideRegion, Point hideOrigin, void *dragDrawingRefCon, DragRef theDrag, DragDrawingUPP userUPP) { return unimplemented; }
OSErr (InvokeDragInputUPP)(Point *mouse, SInt16 *modifiers, void *dragInputRefCon, DragRef theDrag, DragInputUPP userUPP) { return unimplemented; }
OSErr (InvokeDragReceiveHandlerUPP)(WindowRef theWindow, void *handlerRefCon, DragRef theDrag, DragReceiveHandlerUPP userUPP) { return unimplemented; }
OSErr (InvokeDragSendDataUPP)(FlavorType theType, void *dragSendRefCon, DragItemRef theItemRef, DragRef theDrag, DragSendDataUPP userUPP) { return unimplemented; }
OSErr (InvokeDragTrackingHandlerUPP)(DragTrackingMessage message, WindowRef theWindow, void *handlerRefCon, DragRef theDrag, DragTrackingHandlerUPP userUPP) { return unimplemented; }
void (InvokeDrawHookUPP)(unsigned short textOffset, unsigned short drawLen, void *textBufferPtr, TEPtr pTE, TEHandle hTE, DrawHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeEOLHookUPP)(char theChar, TEPtr pTE, TEHandle hTE, EOLHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeEditUnicodePostUpdateUPP)(UniCharArrayHandle uniText, UniCharCount uniTextLength, UniCharArrayOffset iStartOffset, UniCharArrayOffset iEndOffset, void *refcon, EditUnicodePostUpdateUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeEventComparatorUPP)(EventRef inEvent, void *inCompareData, EventComparatorUPP userUPP) { HIToolboxPlaceholder(__func__); }
OSStatus (InvokeEventHandlerUPP)(EventHandlerCallRef inHandlerCallRef, EventRef inEvent, void *inUserData, EventHandlerUPP userUPP) { return unimplemented; }
void (InvokeEventLoopIdleTimerUPP)(EventLoopTimerRef inTimer, EventLoopIdleTimerMessage inState, void *inUserData, EventLoopIdleTimerUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeEventLoopTimerUPP)(EventLoopTimerRef inTimer, void *inUserData, EventLoopTimerUPP userUPP) { HIToolboxPlaceholder(__func__); }
OSErr (InvokeGetScrapDataUPP)(ScrapType requestedFormat, Handle dataH, void *srcDataGetterRefCon, GetScrapDataUPP userUPP) { return unimplemented; }
OSStatus (InvokeHMControlContentUPP)(ControlRef inControl, Point inGlobalMouse, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMControlContentUPP userUPP) { return unimplemented; }
OSStatus (InvokeHMMenuItemContentUPP)(const MenuTrackingData *inTrackingData, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMMenuItemContentUPP userUPP) { return unimplemented; }
OSStatus (InvokeHMMenuTitleContentUPP)(MenuRef inMenu, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMMenuTitleContentUPP userUPP) { return unimplemented; }
OSStatus (InvokeHMWindowContentUPP)(WindowRef inWindow, Point inGlobalMouse, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, HMWindowContentUPP userUPP) { return unimplemented; }
void (InvokeHighHookUPP)(const Rect *r, TEPtr pTE, HighHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeHitTestHookUPP)(unsigned short styleRunLen, unsigned short styleRunOffset, unsigned short slop, void *textBufferPtr, TEPtr pTE, TEHandle hTE, unsigned short *pixelWidth, unsigned short *charOffset, Boolean *pixelInChar, HitTestHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeIndexToStringUPP)(short item, ScriptCode *itemsScript, StringPtr *itemsStringPtr, void *yourDataPtr, IndexToStringUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeListClickLoopUPP)(ListClickLoopUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeListDefUPP)(short lMessage, Boolean lSelect, Rect *lRect, Cell lCell, short lDataOffset, short lDataLen, ListHandle lHandle, ListDefUPP userUPP) { HIToolboxPlaceholder(__func__); }
short (InvokeListSearchUPP)(Ptr aPtr, Ptr bPtr, short aLen, short bLen, ListSearchUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeMenuDefUPP)(short message, MenuRef theMenu, Rect *menuRect, Point hitPt, short *whichItem, MenuDefUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeMenuItemDrawingUPP)(const Rect *inBounds, SInt16 inDepth, Boolean inIsColorDevice, SRefCon inUserData, MenuItemDrawingUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeMenuTitleDrawingUPP)(const Rect *inBounds, SInt16 inDepth, Boolean inIsColorDevice, SRefCon inUserData, MenuTitleDrawingUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeModalFilterUPP)(DialogRef theDialog, EventRecord *theEvent, DialogItemIndex *itemHit, ModalFilterUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeModalFilterYDUPP)(DialogRef theDialog, EventRecord *theEvent, short *itemHit, void *yourDataPtr, ModalFilterYDUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeNMUPP)(NMRecPtr nmReqPtr, NMUPP userUPP) { HIToolboxPlaceholder(__func__); }
unsigned short (InvokeNWidthHookUPP)(unsigned short styleRunLen, unsigned short styleRunOffset, short slop, short direction, void *textBufferPtr, short *lineStart, TEPtr pTE, TEHandle hTE, NWidthHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
OSStatus (InvokeScrapPromiseKeeperUPP)(ScrapRef scrap, ScrapFlavorType flavorType, void *userData, ScrapPromiseKeeperUPP userUPP) { return unimplemented; }
Boolean (InvokeTEClickLoopUPP)(TEPtr pTE, TEClickLoopUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeTEDoTextUPP)(TEPtr pTE, unsigned short firstChar, unsigned short lastChar, short selector, GrafPtr *currentGrafPort, short *charPosition, TEDoTextUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeTEFindWordUPP)(unsigned short currentPos, short caller, TEPtr pTE, TEHandle hTE, unsigned short *wordStart, unsigned short *wordEnd, TEFindWordUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeTERecalcUPP)(TEPtr pTE, unsigned short changeLength, unsigned short *lineStart, unsigned short *firstChar, unsigned short *lastChar, TERecalcUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeTSMTEPostUpdateUPP)(TEHandle textH, long fixLen, long inputAreaStart, long inputAreaEnd, long pinStart, long pinEnd, long refCon, TSMTEPostUpdateUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeTSMTEPreUpdateUPP)(TEHandle textH, long refCon, TSMTEPreUpdateUPP userUPP) { HIToolboxPlaceholder(__func__); }
CFStringRef (InvokeTXNActionKeyMapperUPP)(TXNActionKey actionKey, UInt32 commandID, TXNActionKeyMapperUPP userUPP) { HIToolboxPlaceholder(__func__); }
CFStringRef (InvokeTXNActionNameMapperUPP)(CFStringRef actionName, UInt32 commandID, void *inUserData, TXNActionNameMapperUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeTXNContextualMenuSetupUPP)(MenuRef iContextualMenu, TXNObject object, void *inUserData, TXNContextualMenuSetupUPP userUPP) { HIToolboxPlaceholder(__func__); }
OSStatus (InvokeTXNFindUPP)(const TXNMatchTextRecord *matchData, TXNDataType iDataType, TXNMatchOptions iMatchOptions, const void *iSearchTextPtr, TextEncoding encoding, TXNOffset absStartOffset, ByteCount searchTextLength, TXNOffset *oStartMatch, TXNOffset *oEndMatch, Boolean *ofound, URefCon refCon, TXNFindUPP userUPP) { return unimplemented; }
void (InvokeTXNScrollInfoUPP)(SInt32 iValue, SInt32 iMaximumValue, TXNScrollBarOrientation iScrollBarOrientation, SRefCon iRefCon, TXNScrollInfoUPP userUPP) { HIToolboxPlaceholder(__func__); }
unsigned short (InvokeTextWidthHookUPP)(unsigned short textLen, unsigned short textOffset, void *textBufferPtr, TEPtr pTE, TEHandle hTE, TextWidthHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeThemeButtonDrawUPP)(const Rect *bounds, ThemeButtonKind kind, const ThemeButtonDrawInfo *info, URefCon userData, SInt16 depth, Boolean isColorDev, ThemeButtonDrawUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeThemeEraseUPP)(const Rect *bounds, URefCon eraseData, SInt16 depth, Boolean isColorDev, ThemeEraseUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (InvokeThemeIteratorUPP)(ConstStr255Param inFileName, SInt16 resID, Collection inThemeSettings, PRefCon inUserData, ThemeIteratorUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeThemeTabTitleDrawUPP)(const Rect *bounds, ThemeTabStyle style, ThemeTabDirection direction, SInt16 depth, Boolean isColorDev, URefCon userData, ThemeTabTitleDrawUPP userUPP) { HIToolboxPlaceholder(__func__); }
void (InvokeUserItemUPP)(DialogRef theDialog, DialogItemIndex itemNo, UserItemUPP userUPP) { HIToolboxPlaceholder(__func__); }
unsigned short (InvokeWidthHookUPP)(unsigned short textLen, unsigned short textOffset, void *textBufferPtr, TEPtr pTE, TEHandle hTE, WidthHookUPP userUPP) { HIToolboxPlaceholder(__func__); }
long (InvokeWindowDefUPP)(short varCode, WindowRef window, short message, long param, WindowDefUPP userUPP) { HIToolboxPlaceholder(__func__); }
OSStatus (InvokeWindowPaintUPP)(GDHandle device, GrafPtr qdContext, WindowRef window, RgnHandle inClientPaintRgn, RgnHandle outSystemPaintRgn, void *refCon, WindowPaintUPP userUPP) { return unimplemented; }
void (InvokeWindowTitleDrawingUPP)(const Rect *bounds, SInt16 depth, Boolean colorDevice, URefCon userData, WindowTitleDrawingUPP userUPP) { HIToolboxPlaceholder(__func__); }
Boolean (IsAppearanceClient)(const ProcessSerialNumber *process) { HIToolboxPlaceholder(__func__); }
OSStatus (IsAutomaticControlDragTrackingEnabledForWindow)(WindowRef inWindow, Boolean *outTracks) { return unimplemented; }
Boolean (IsControlActive)(ControlRef inControl) { HIToolboxPlaceholder(__func__); }
OSStatus (IsControlDragTrackingEnabled)(ControlRef inControl, Boolean *outTracks) { return unimplemented; }
Boolean (IsControlEnabled)(ControlRef inControl) { HIToolboxPlaceholder(__func__); }
Boolean (IsControlHilited)(ControlRef control) { HIToolboxPlaceholder(__func__); }
Boolean (IsControlVisible)(ControlRef inControl) { HIToolboxPlaceholder(__func__); }
Boolean (IsDataBrowserItemSelected)(ControlRef browser, DataBrowserItemID item) { HIToolboxPlaceholder(__func__); }
Boolean (IsDialogEvent)(const EventRecord *theEvent) { HIToolboxPlaceholder(__func__); }
Boolean (IsEventInMask)(EventRef inEvent, EventMask inMask) { HIToolboxPlaceholder(__func__); }
Boolean (IsMenuBarInvalid)(MenuRef rootMenu) { HIToolboxPlaceholder(__func__); }
Boolean (IsMenuBarVisible)(void) { HIToolboxPlaceholder(__func__); }
Boolean (IsMenuCommandEnabled)(MenuRef inMenu, MenuCommand inCommandID) { HIToolboxPlaceholder(__func__); }
Boolean (IsMenuItemEnabled)(MenuRef menu, MenuItemIndex item) { HIToolboxPlaceholder(__func__); }
Boolean (IsMenuItemIconEnabled)(MenuRef menu, MenuItemIndex item) { HIToolboxPlaceholder(__func__); }
Boolean (IsMenuItemInvalid)(MenuRef inMenu, MenuItemIndex inItem) { HIToolboxPlaceholder(__func__); }
Boolean (IsMenuKeyEvent)(MenuRef inStartMenu, EventRef inEvent, MenuEventOptions inOptions, MenuRef *outMenu, MenuItemIndex *outMenuItem) { HIToolboxPlaceholder(__func__); }
Boolean (IsMenuSizeInvalid)(MenuRef inMenu) { HIToolboxPlaceholder(__func__); }
Boolean (IsMouseCoalescingEnabled)(void) { HIToolboxPlaceholder(__func__); }
Boolean (IsShowContextualMenuClick)(const EventRecord *inEvent) { HIToolboxPlaceholder(__func__); }
Boolean (IsShowContextualMenuEvent)(EventRef inEvent) { HIToolboxPlaceholder(__func__); }
Boolean (IsTSMTEDialog)(DialogRef dialog) { HIToolboxPlaceholder(__func__); }
Boolean (IsTextServiceSelected)(Component aComp) { HIToolboxPlaceholder(__func__); }
Boolean (IsThemeInColor)(SInt16 inDepth, Boolean inIsColorDevice) { HIToolboxPlaceholder(__func__); }
Boolean (IsValidAppearanceFileType)(OSType fileType) { HIToolboxPlaceholder(__func__); }
Boolean (IsValidControlHandle)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
Boolean (IsValidMenu)(MenuRef inMenu) { HIToolboxPlaceholder(__func__); }
Boolean (IsValidWindowClass)(WindowClass inClass) { HIToolboxPlaceholder(__func__); }
Boolean (IsValidWindowPtr)(WindowRef possibleWindow) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowActive)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowCollapsable)(WindowRef window) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowCollapsed)(WindowRef window) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowContainedInGroup)(WindowRef inWindow, WindowGroupRef inGroup) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowHilited)(WindowRef window) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowInStandardState)(WindowRef inWindow, const Point *inIdealSize, Rect *outIdealStandardState) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowLatentVisible)(WindowRef inWindow, WindowLatentVisibility *outLatentVisible) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowModified)(WindowRef window) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowPathSelectClick)(WindowRef window, const EventRecord *event) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowPathSelectEvent)(WindowRef window, EventRef inEvent) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowToolbarVisible)(WindowRef inWindow) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowUpdatePending)(WindowRef window) { HIToolboxPlaceholder(__func__); }
Boolean (IsWindowVisible)(WindowRef window) { HIToolboxPlaceholder(__func__); }
OSStatus (IterateThemes)(ThemeIteratorUPP inProc, PRefCon inUserData) { return unimplemented; }
OSStatus (KLGetCurrentKeyboardLayout)(KeyboardLayoutRef *oKeyboardLayout) { return unimplemented; }
OSStatus (KLGetKeyboardLayoutAtIndex)(CFIndex iIndex, KeyboardLayoutRef *oKeyboardLayout) { return unimplemented; }
OSStatus (KLGetKeyboardLayoutCount)(CFIndex *oCount) { return unimplemented; }
OSStatus (KLGetKeyboardLayoutProperty)(KeyboardLayoutRef iKeyboardLayout, KeyboardLayoutPropertyTag iPropertyTag, const void **oValue) { return unimplemented; }
OSStatus (KLGetKeyboardLayoutWithIdentifier)(KeyboardLayoutIdentifier iIdentifier, KeyboardLayoutRef *oKeyboardLayout) { return unimplemented; }
OSStatus (KLGetKeyboardLayoutWithName)(CFStringRef iName, KeyboardLayoutRef *oKeyboardLayout) { return unimplemented; }
OSStatus (KLSetCurrentKeyboardLayout)(KeyboardLayoutRef iKeyboardLayout) { return unimplemented; }
void (KeyScript)(short code) { HIToolboxPlaceholder(__func__); }
UInt32 (KeyTranslate)(const void *transData, UInt16 keycode, UInt32 *state) { HIToolboxPlaceholder(__func__); }
void (KillControls)(WindowRef theWindow) { HIToolboxPlaceholder(__func__); }
void (LActivate)(Boolean act, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
short (LAddColumn)(short count, short colNum, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
short (LAddRow)(short count, short rowNum, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LAddToCell)(const void *dataPtr, short dataLen, Cell theCell, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LAutoScroll)(ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LCellSize)(Point cSize, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
Boolean (LClick)(Point pt, EventModifiers modifiers, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LClrCell)(Cell theCell, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LDelColumn)(short count, short colNum, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LDelRow)(short count, short rowNum, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LDispose)(ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LDraw)(Cell theCell, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LGetCell)(void *dataPtr, short *dataLen, Cell theCell, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LGetCellDataLocation)(short *offset, short *len, Cell theCell, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
Boolean (LGetSelect)(Boolean next, Cell *theCell, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
Cell (LLastClick)(ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
MenuID (LMGetTheMenu)(void) { HIToolboxPlaceholder(__func__); }
UInt8 (LMGetWordRedraw)(void) { HIToolboxPlaceholder(__func__); }
void (LMSetKbdLast)(UInt8 value) { HIToolboxPlaceholder(__func__); }
void (LMSetKbdType)(UInt8 value) { HIToolboxPlaceholder(__func__); }
void (LMSetKeyRepThresh)(SInt16 value) { HIToolboxPlaceholder(__func__); }
void (LMSetKeyThresh)(SInt16 value) { HIToolboxPlaceholder(__func__); }
void (LMSetWordRedraw)(UInt8 value) { HIToolboxPlaceholder(__func__); }
ListHandle (LNew)(const Rect *rView, const ListBounds *dataBounds, Point cSize, short theProc, WindowRef theWindow, Boolean drawIt, Boolean hasGrow, Boolean scrollHoriz, Boolean scrollVert) { HIToolboxPlaceholder(__func__); }
Boolean (LNextCell)(Boolean hNext, Boolean vNext, Cell *theCell, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LRect)(Rect *cellRect, Cell theCell, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LScroll)(short dCols, short dRows, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
Boolean (LSearch)(const void *dataPtr, short dataLen, ListSearchUPP searchProc, Cell *theCell, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LSetCell)(const void *dataPtr, short dataLen, Cell theCell, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LSetDrawingMode)(Boolean drawIt, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LSetSelect)(Boolean setIt, Cell theCell, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LSize)(short listWidth, short listHeight, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
void (LUpdate)(RgnHandle theRgn, ListHandle lHandle) { HIToolboxPlaceholder(__func__); }
OSStatus (LoadScrap)(void) { return unimplemented; }
SInt32 (MenuChoice)(void) { HIToolboxPlaceholder(__func__); }
UInt32 (MenuEvent)(const EventRecord *inEvent) { HIToolboxPlaceholder(__func__); }
Boolean (MenuHasEnabledItems)(MenuRef theMenu) { HIToolboxPlaceholder(__func__); }
SInt32 (MenuKey)(CharParameter ch) { HIToolboxPlaceholder(__func__); }
SInt32 (MenuSelect)(Point startPt) { HIToolboxPlaceholder(__func__); }
void (ModalDialog)(ModalFilterUPP modalFilter, DialogItemIndex *itemHit) { HIToolboxPlaceholder(__func__); }
void (MoveControl)(ControlRef theControl, SInt16 h, SInt16 v) { HIToolboxPlaceholder(__func__); }
OSStatus (MoveDataBrowserSelectionAnchor)(ControlRef browser, DataBrowserSelectionAnchorDirection direction, Boolean extendSelection) { return unimplemented; }
OSErr (MoveDialogItem)(DialogRef inDialog, DialogItemIndex inItemNo, SInt16 inHoriz, SInt16 inVert) { return unimplemented; }
OSStatus (MoveMouseTrackingRegion)(MouseTrackingRef inMouseRef, SInt16 deltaH, SInt16 deltaV, RgnHandle inClip) { return unimplemented; }
void (MoveWindow)(WindowRef window, short hGlobal, short vGlobal, Boolean front) { HIToolboxPlaceholder(__func__); }
OSStatus (MoveWindowMouseTrackingRegions)(WindowRef inWindow, OSType inSignature, SInt16 deltaH, SInt16 deltaV, RgnHandle inClip) { return unimplemented; }
OSStatus (MoveWindowStructure)(WindowRef window, short hGlobal, short vGlobal) { return unimplemented; }
OSErr (NMInstall)(NMRecPtr nmReqPtr) { return unimplemented; }
OSErr (NMRemove)(NMRecPtr nmReqPtr) { return unimplemented; }
AEFilterUPP (NewAEFilterUPP)(AEFilterProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
AEIdleUPP (NewAEIdleUPP)(AEIdleProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
WindowRef (NewCWindow)(void *wStorage, const Rect *boundsRect, ConstStr255Param title, Boolean visible, short procID, WindowRef behind, Boolean goAwayFlag, SRefCon refCon) { HIToolboxPlaceholder(__func__); }
CaretHookUPP (NewCaretHookUPP)(CaretHookProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DialogRef (NewColorDialog)(void *dStorage, const Rect *boundsRect, ConstStr255Param title, Boolean visible, SInt16 procID, WindowRef behind, Boolean goAwayFlag, SRefCon refCon, Handle items) { HIToolboxPlaceholder(__func__); }
ControlRef (NewControl)(WindowRef owningWindow, const Rect *boundsRect, ConstStr255Param controlTitle, Boolean initiallyVisible, SInt16 initialValue, SInt16 minimumValue, SInt16 maximumValue, SInt16 procID, SRefCon controlReference) { HIToolboxPlaceholder(__func__); }
ControlActionUPP (NewControlActionUPP)(ControlActionProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlCNTLToCollectionUPP (NewControlCNTLToCollectionUPP)(ControlCNTLToCollectionProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlColorUPP (NewControlColorUPP)(ControlColorProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlDefUPP (NewControlDefUPP)(ControlDefProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlEditTextValidationUPP (NewControlEditTextValidationUPP)(ControlEditTextValidationProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlKeyFilterUPP (NewControlKeyFilterUPP)(ControlKeyFilterProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlUserPaneActivateUPP (NewControlUserPaneActivateUPP)(ControlUserPaneActivateProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlUserPaneBackgroundUPP (NewControlUserPaneBackgroundUPP)(ControlUserPaneBackgroundProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlUserPaneDrawUPP (NewControlUserPaneDrawUPP)(ControlUserPaneDrawProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlUserPaneFocusUPP (NewControlUserPaneFocusUPP)(ControlUserPaneFocusProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlUserPaneHitTestUPP (NewControlUserPaneHitTestUPP)(ControlUserPaneHitTestProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlUserPaneIdleUPP (NewControlUserPaneIdleUPP)(ControlUserPaneIdleProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlUserPaneKeyDownUPP (NewControlUserPaneKeyDownUPP)(ControlUserPaneKeyDownProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ControlUserPaneTrackingUPP (NewControlUserPaneTrackingUPP)(ControlUserPaneTrackingProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserAcceptDragUPP (NewDataBrowserAcceptDragUPP)(DataBrowserAcceptDragProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserAddDragItemUPP (NewDataBrowserAddDragItemUPP)(DataBrowserAddDragItemProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserDrawItemUPP (NewDataBrowserDrawItemUPP)(DataBrowserDrawItemProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserEditItemUPP (NewDataBrowserEditItemUPP)(DataBrowserEditItemProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserGetContextualMenuUPP (NewDataBrowserGetContextualMenuUPP)(DataBrowserGetContextualMenuProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserHitTestUPP (NewDataBrowserHitTestUPP)(DataBrowserHitTestProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserItemAcceptDragUPP (NewDataBrowserItemAcceptDragUPP)(DataBrowserItemAcceptDragProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserItemCompareUPP (NewDataBrowserItemCompareUPP)(DataBrowserItemCompareProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserItemDataUPP (NewDataBrowserItemDataUPP)(DataBrowserItemDataProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserItemDragRgnUPP (NewDataBrowserItemDragRgnUPP)(DataBrowserItemDragRgnProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserItemHelpContentUPP (NewDataBrowserItemHelpContentUPP)(DataBrowserItemHelpContentProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserItemNotificationUPP (NewDataBrowserItemNotificationUPP)(DataBrowserItemNotificationProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserItemNotificationWithItemUPP (NewDataBrowserItemNotificationWithItemUPP)(DataBrowserItemNotificationWithItemProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserItemReceiveDragUPP (NewDataBrowserItemReceiveDragUPP)(DataBrowserItemReceiveDragProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserItemUPP (NewDataBrowserItemUPP)(DataBrowserItemProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserPostProcessDragUPP (NewDataBrowserPostProcessDragUPP)(DataBrowserPostProcessDragProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserReceiveDragUPP (NewDataBrowserReceiveDragUPP)(DataBrowserReceiveDragProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserSelectContextualMenuUPP (NewDataBrowserSelectContextualMenuUPP)(DataBrowserSelectContextualMenuProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DataBrowserTrackingUPP (NewDataBrowserTrackingUPP)(DataBrowserTrackingProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DialogRef (NewDialog)(void *dStorage, const Rect *boundsRect, ConstStr255Param title, Boolean visible, SInt16 procID, WindowRef behind, Boolean goAwayFlag, SRefCon refCon, Handle items) { HIToolboxPlaceholder(__func__); }
OSErr (NewDrag)(DragRef *theDrag) { return unimplemented; }
DragDrawingUPP (NewDragDrawingUPP)(DragDrawingProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DragInputUPP (NewDragInputUPP)(DragInputProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DragReceiveHandlerUPP (NewDragReceiveHandlerUPP)(DragReceiveHandlerProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DragSendDataUPP (NewDragSendDataUPP)(DragSendDataProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DragTrackingHandlerUPP (NewDragTrackingHandlerUPP)(DragTrackingHandlerProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
OSStatus (NewDragWithPasteboard)(PasteboardRef inPasteboard, DragRef *outDrag) { return unimplemented; }
DrawHookUPP (NewDrawHookUPP)(DrawHookProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
EOLHookUPP (NewEOLHookUPP)(EOLHookProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
EditUnicodePostUpdateUPP (NewEditUnicodePostUpdateUPP)(EditUnicodePostUpdateProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
EventComparatorUPP (NewEventComparatorUPP)(EventComparatorProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
EventHandlerUPP (NewEventHandlerUPP)(EventHandlerProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
EventLoopIdleTimerUPP (NewEventLoopIdleTimerUPP)(EventLoopIdleTimerProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
EventLoopTimerUPP (NewEventLoopTimerUPP)(EventLoopTimerProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
DialogRef (NewFeaturesDialog)(void *inStorage, const Rect *inBoundsRect, ConstStr255Param inTitle, Boolean inIsVisible, SInt16 inProcID, WindowRef inBehind, Boolean inGoAwayFlag, SRefCon inRefCon, Handle inItemListHandle, UInt32 inFlags) { HIToolboxPlaceholder(__func__); }
GetScrapDataUPP (NewGetScrapDataUPP)(GetScrapDataProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
HMControlContentUPP (NewHMControlContentUPP)(HMControlContentProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
HMMenuItemContentUPP (NewHMMenuItemContentUPP)(HMMenuItemContentProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
HMMenuTitleContentUPP (NewHMMenuTitleContentUPP)(HMMenuTitleContentProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
HMWindowContentUPP (NewHMWindowContentUPP)(HMWindowContentProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
HighHookUPP (NewHighHookUPP)(HighHookProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
HitTestHookUPP (NewHitTestHookUPP)(HitTestHookProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
IndexToStringUPP (NewIndexToStringUPP)(IndexToStringProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ListClickLoopUPP (NewListClickLoopUPP)(ListClickLoopProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ListDefUPP (NewListDefUPP)(ListDefProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ListSearchUPP (NewListSearchUPP)(ListSearchProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
MenuRef (NewMenu)(MenuID menuID, ConstStr255Param menuTitle) { HIToolboxPlaceholder(__func__); }
MenuDefUPP (NewMenuDefUPP)(MenuDefProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
MenuItemDrawingUPP (NewMenuItemDrawingUPP)(MenuItemDrawingProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
MenuTitleDrawingUPP (NewMenuTitleDrawingUPP)(MenuTitleDrawingProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ModalFilterUPP (NewModalFilterUPP)(ModalFilterProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ModalFilterYDUPP (NewModalFilterYDUPP)(ModalFilterYDProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
NMUPP (NewNMUPP)(NMProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
NWidthHookUPP (NewNWidthHookUPP)(NWidthHookProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ScrapPromiseKeeperUPP (NewScrapPromiseKeeperUPP)(ScrapPromiseKeeperProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
TEClickLoopUPP (NewTEClickLoopUPP)(TEClickLoopProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
TEDoTextUPP (NewTEDoTextUPP)(TEDoTextProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
TEFindWordUPP (NewTEFindWordUPP)(TEFindWordProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
TERecalcUPP (NewTERecalcUPP)(TERecalcProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
OSErr (NewTSMDocument)(SInt16 numOfInterface, InterfaceTypeList supportedInterfaceTypes, TSMDocumentID *idocID, SRefCon refcon) { return unimplemented; }
TSMTEPostUpdateUPP (NewTSMTEPostUpdateUPP)(TSMTEPostUpdateProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
TSMTEPreUpdateUPP (NewTSMTEPreUpdateUPP)(TSMTEPreUpdateProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
TXNActionKeyMapperUPP (NewTXNActionKeyMapperUPP)(TXNActionKeyMapperProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
TXNActionNameMapperUPP (NewTXNActionNameMapperUPP)(TXNActionNameMapperProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
TXNContextualMenuSetupUPP (NewTXNContextualMenuSetupUPP)(TXNContextualMenuSetupProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
TXNFindUPP (NewTXNFindUPP)(TXNFindProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
TXNScrollInfoUPP (NewTXNScrollInfoUPP)(TXNScrollInfoProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
TextWidthHookUPP (NewTextWidthHookUPP)(TextWidthHookProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ThemeButtonDrawUPP (NewThemeButtonDrawUPP)(ThemeButtonDrawProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ThemeEraseUPP (NewThemeEraseUPP)(ThemeEraseProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ThemeIteratorUPP (NewThemeIteratorUPP)(ThemeIteratorProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
ThemeTabTitleDrawUPP (NewThemeTabTitleDrawUPP)(ThemeTabTitleDrawProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
UserItemUPP (NewUserItemUPP)(UserItemProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
WidthHookUPP (NewWidthHookUPP)(WidthHookProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
WindowRef (NewWindow)(void *wStorage, const Rect *boundsRect, ConstStr255Param title, Boolean visible, short theProc, WindowRef behind, Boolean goAwayFlag, SRefCon refCon) { HIToolboxPlaceholder(__func__); }
WindowDefUPP (NewWindowDefUPP)(WindowDefProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
WindowPaintUPP (NewWindowPaintUPP)(WindowPaintProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
WindowTitleDrawingUPP (NewWindowTitleDrawingUPP)(WindowTitleDrawingProcPtr userRoutine) { HIToolboxPlaceholder(__func__); }
OSStatus (NormalizeThemeDrawingState)(void) { return unimplemented; }
DialogItemIndex (NoteAlert)(SInt16 alertID, ModalFilterUPP modalFilter) { HIToolboxPlaceholder(__func__); }
OSStatus (OpenDataBrowserContainer)(ControlRef browser, DataBrowserItemID container) { return unimplemented; }
OSStatus (OpenDrawer)(WindowRef inDrawerWindow, OptionBits inEdge, Boolean inAsync) { return unimplemented; }
OSErr (OpenTextService)(TSMDocumentID idocID, Component aComponent, ComponentInstance *aComponentInstance) { return unimplemented; }
OSStatus (OverlayApplicationDockTileImage)(CGImageRef inImage) { return unimplemented; }
void (PaintBehind)(WindowRef startWindow, RgnHandle clobberedRgn) { HIToolboxPlaceholder(__func__); }
void (PaintOne)(WindowRef window, RgnHandle clobberedRgn) { HIToolboxPlaceholder(__func__); }
void (ParamText)(ConstStr255Param param0, ConstStr255Param param1, ConstStr255Param param2, ConstStr255Param param3) { HIToolboxPlaceholder(__func__); }
long (PinRect)(const Rect *theRect, Point thePt) { HIToolboxPlaceholder(__func__); }
OSStatus (PlayThemeSound)(ThemeSoundKind kind) { return unimplemented; }
SInt32 (PopUpMenuSelect)(MenuRef menu, short top, short left, MenuItemIndex popUpItem) { HIToolboxPlaceholder(__func__); }
OSErr (PostEvent)(EventKind eventNum, UInt32 eventMsg) { return unimplemented; }
Boolean (ProcessIsContextualMenuClient)(ProcessSerialNumber *inPSN) { HIToolboxPlaceholder(__func__); }
OSStatus (PutScrapFlavor)(ScrapRef scrap, ScrapFlavorType flavorType, ScrapFlavorFlags flavorFlags, Size flavorSize, const void *flavorData) { return unimplemented; }
OSStatus (QuitAppModalLoopForWindow)(WindowRef inWindow) { return unimplemented; }
void (QuitApplicationEventLoop)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (RegisterAppearanceClient)(void) { return unimplemented; }
OSStatus (RegisterControlDefinition)(SInt16 inCDEFResID, const ControlDefSpec *inControlDef, ControlCNTLToCollectionUPP inConversionProc) { return unimplemented; }
OSStatus (RegisterListDefinition)(SInt16 inResID, ListDefSpecPtr inDefSpec) { return unimplemented; }
OSStatus (RegisterMenuDefinition)(SInt16 inResID, MenuDefSpecPtr inDefSpec) { return unimplemented; }
OSStatus (RegisterToolboxObjectClass)(CFStringRef inClassID, ToolboxObjectClassRef inBaseClass, ItemCount inNumEvents, const EventTypeSpec *inEventList, EventHandlerUPP inEventHandler, void *inEventHandlerData, ToolboxObjectClassRef *outClassRef) { return unimplemented; }
OSStatus (RegisterWindowDefinition)(SInt16 inResID, const WindowDefSpec *inDefSpec) { return unimplemented; }
OSStatus (ReleaseMenu)(MenuRef inMenu) { return unimplemented; }
OSStatus (ReleaseMouseTrackingRegion)(MouseTrackingRef inMouseRef) { return unimplemented; }
OSStatus (ReleaseQDContextForCollapsedWindowDockTile)(WindowRef inWindow, CGrafPtr inContext) { return unimplemented; }
OSStatus (ReleaseWindow)(WindowRef inWindow) { return unimplemented; }
OSStatus (ReleaseWindowGroup)(WindowGroupRef inGroup) { return unimplemented; }
OSStatus (ReleaseWindowMouseTrackingRegions)(WindowRef inWindow, OSType inSignature) { return unimplemented; }
OSStatus (RemoveControlProperty)(ControlRef control, OSType propertyCreator, OSType propertyTag) { return unimplemented; }
OSStatus (RemoveDataBrowserItems)(ControlRef browser, DataBrowserItemID container, ItemCount numItems, const DataBrowserItemID *items, DataBrowserPropertyID preSortProperty) { return unimplemented; }
OSStatus (RemoveDataBrowserTableViewColumn)(ControlRef browser, DataBrowserTableViewColumnID column) { return unimplemented; }
OSStatus (RemoveDialogItems)(DialogRef theDialog, DialogItemIndex itemNo, DialogItemIndex amountToRemove, Boolean disposeItemData) { return unimplemented; }
OSStatus (RemoveMenuCommandProperty)(MenuRef inMenu, MenuCommand inCommandID, OSType inPropertyCreator, OSType inPropertyTag) { return unimplemented; }
OSStatus (RemoveMenuItemProperty)(MenuRef menu, MenuItemIndex item, OSType propertyCreator, OSType propertyTag) { return unimplemented; }
OSErr (RemoveReceiveHandler)(DragReceiveHandlerUPP receiveHandler, WindowRef theWindow) { return unimplemented; }
OSStatus (RemoveStandardEventHandler)(EventTargetRef inTarget) { return unimplemented; }
OSErr (RemoveTrackingHandler)(DragTrackingHandlerUPP trackingHandler, WindowRef theWindow) { return unimplemented; }
OSStatus (RemoveWindowProperty)(WindowRef window, PropertyCreator propertyCreator, PropertyTag propertyTag) { return unimplemented; }
OSStatus (RemoveWindowProxy)(WindowRef window) { return unimplemented; }
OSStatus (RepositionWindow)(WindowRef window, WindowRef parentWindow, WindowPositionMethod method) { return unimplemented; }
void (ResetAlertStage)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (ReshapeCustomWindow)(WindowRef window) { return unimplemented; }
Boolean (ResizeWindow)(WindowRef inWindow, Point inStartPoint, const Rect *inSizeConstraints, Rect *outNewContentRect) { HIToolboxPlaceholder(__func__); }
OSStatus (RestoreApplicationDockTileImage)(void) { return unimplemented; }
OSStatus (RetainMenu)(MenuRef inMenu) { return unimplemented; }
OSStatus (RetainMouseTrackingRegion)(MouseTrackingRef inMouseRef) { return unimplemented; }
OSStatus (RetainWindow)(WindowRef inWindow) { return unimplemented; }
OSStatus (RetainWindowGroup)(WindowGroupRef inGroup) { return unimplemented; }
OSStatus (RevealDataBrowserItem)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID propertyID, DataBrowserRevealOptions options) { return unimplemented; }
OSErr (ReverseKeyboardFocus)(WindowRef inWindow) { return unimplemented; }
OSStatus (RunAppModalLoopForWindow)(WindowRef inWindow) { return unimplemented; }
void (RunApplicationEventLoop)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (RunStandardAlert)(DialogRef inAlert, ModalFilterUPP filterProc, DialogItemIndex *outItemHit) { return unimplemented; }
OSStatus (ScrollMenuImage)(MenuRef inMenu, const Rect *inScrollRect, int inHScroll, int inVScroll, CGContextRef inContext) { return unimplemented; }
OSStatus (ScrollWindowRect)(WindowRef inWindow, const Rect *inScrollRect, SInt16 inHPixels, SInt16 inVPixels, ScrollWindowOptions inOptions, RgnHandle outExposedRgn) { return unimplemented; }
OSStatus (ScrollWindowRegion)(WindowRef inWindow, RgnHandle inScrollRgn, SInt16 inHPixels, SInt16 inVPixels, ScrollWindowOptions inOptions, RgnHandle outExposedRgn) { return unimplemented; }
void (SelectDialogItemText)(DialogRef theDialog, DialogItemIndex itemNo, SInt16 strtSel, SInt16 endSel) { HIToolboxPlaceholder(__func__); }
OSStatus (SelectTextService)(Component aComp) { return unimplemented; }
void (SelectWindow)(WindowRef window) { HIToolboxPlaceholder(__func__); }
OSErr (SendAEFromTSMComponent)(const AppleEvent *theAppleEvent, AppleEvent *reply, AESendMode sendMode, AESendPriority sendPriority, SInt32 timeOutInTicks, AEIdleUPP idleProc, AEFilterUPP filterProc) { return unimplemented; }
void (SendBehind)(WindowRef window, WindowRef behindWindow) { HIToolboxPlaceholder(__func__); }
SInt32 (SendControlMessage)(ControlRef inControl, SInt16 inMessage, void *inParam) { HIToolboxPlaceholder(__func__); }
OSStatus (SendTextInputEvent)(EventRef inEvent) { return unimplemented; }
OSStatus (SendWindowGroupBehind)(WindowGroupRef inGroup, WindowGroupRef behindGroup) { return unimplemented; }
OSStatus (SetAnimatedThemeCursor)(ThemeCursor inCursor, UInt32 inAnimationStep) { return unimplemented; }
OSStatus (SetApplicationDockTileImage)(CGImageRef inImage) { return unimplemented; }
OSStatus (SetApplicationDockTileMenu)(MenuRef inMenu) { return unimplemented; }
OSStatus (SetAutomaticControlDragTrackingEnabledForWindow)(WindowRef inWindow, Boolean inTracks) { return unimplemented; }
OSErr (SetBevelButtonContentInfo)(ControlRef inButton, ControlButtonContentInfoPtr inContent) { return unimplemented; }
OSErr (SetBevelButtonGraphicAlignment)(ControlRef inButton, ControlButtonGraphicAlignment inAlign, SInt16 inHOffset, SInt16 inVOffset) { return unimplemented; }
OSErr (SetBevelButtonMenuValue)(ControlRef inButton, MenuItemIndex inValue) { return unimplemented; }
OSErr (SetBevelButtonTextAlignment)(ControlRef inButton, ControlButtonTextAlignment inAlign, SInt16 inHOffset) { return unimplemented; }
OSErr (SetBevelButtonTextPlacement)(ControlRef inButton, ControlButtonTextPlacement inWhere) { return unimplemented; }
OSErr (SetBevelButtonTransform)(ControlRef inButton, IconTransformType transform) { return unimplemented; }
void (SetControl32BitMaximum)(ControlRef theControl, SInt32 newMaximum) { HIToolboxPlaceholder(__func__); }
void (SetControl32BitMinimum)(ControlRef theControl, SInt32 newMinimum) { HIToolboxPlaceholder(__func__); }
void (SetControl32BitValue)(ControlRef theControl, SInt32 newValue) { HIToolboxPlaceholder(__func__); }
void (SetControlAction)(ControlRef theControl, ControlActionUPP actionProc) { HIToolboxPlaceholder(__func__); }
void (SetControlBounds)(ControlRef control, const Rect *bounds) { HIToolboxPlaceholder(__func__); }
OSStatus (SetControlColorProc)(ControlRef inControl, ControlColorUPP inProc) { return unimplemented; }
OSStatus (SetControlCommandID)(ControlRef inControl, UInt32 inCommandID) { return unimplemented; }
OSErr (SetControlData)(ControlRef inControl, ControlPartCode inPart, ResType inTagName, Size inSize, const void *inData) { return unimplemented; }
void (SetControlDataHandle)(ControlRef control, Handle dataHandle) { HIToolboxPlaceholder(__func__); }
OSStatus (SetControlDragTrackingEnabled)(ControlRef inControl, Boolean inTracks) { return unimplemented; }
OSErr (SetControlFontStyle)(ControlRef inControl, const ControlFontStyleRec *inStyle) { return unimplemented; }
OSStatus (SetControlID)(ControlRef inControl, const ControlID *inID) { return unimplemented; }
void (SetControlMaximum)(ControlRef theControl, SInt16 newMaximum) { HIToolboxPlaceholder(__func__); }
void (SetControlMinimum)(ControlRef theControl, SInt16 newMinimum) { HIToolboxPlaceholder(__func__); }
void (SetControlPopupMenuHandle)(ControlRef control, MenuRef popupMenu) { HIToolboxPlaceholder(__func__); }
void (SetControlPopupMenuID)(ControlRef control, short menuID) { HIToolboxPlaceholder(__func__); }
OSStatus (SetControlProperty)(ControlRef control, OSType propertyCreator, OSType propertyTag, ByteCount propertySize, const void *propertyData) { return unimplemented; }
void (SetControlReference)(ControlRef theControl, SRefCon data) { HIToolboxPlaceholder(__func__); }
OSErr (SetControlSupervisor)(ControlRef inControl, ControlRef inBoss) { return unimplemented; }
void (SetControlTitle)(ControlRef theControl, ConstStr255Param title) { HIToolboxPlaceholder(__func__); }
OSStatus (SetControlTitleWithCFString)(ControlRef inControl, CFStringRef inString) { return unimplemented; }
void (SetControlValue)(ControlRef theControl, SInt16 newValue) { HIToolboxPlaceholder(__func__); }
void (SetControlViewSize)(ControlRef theControl, SInt32 newViewSize) { HIToolboxPlaceholder(__func__); }
OSErr (SetControlVisibility)(ControlRef inControl, Boolean inIsVisible, Boolean inDoDraw) { return unimplemented; }
OSStatus (SetDataBrowserActiveItems)(ControlRef browser, Boolean active) { return unimplemented; }
OSStatus (SetDataBrowserCallbacks)(ControlRef browser, const DataBrowserCallbacks *callbacks) { return unimplemented; }
OSStatus (SetDataBrowserColumnViewDisplayType)(ControlRef browser, DataBrowserPropertyType propertyType) { return unimplemented; }
OSStatus (SetDataBrowserColumnViewPath)(ControlRef browser, UInt32 length, const DataBrowserItemID *path) { return unimplemented; }
OSStatus (SetDataBrowserCustomCallbacks)(ControlRef browser, const DataBrowserCustomCallbacks *callbacks) { return unimplemented; }
OSStatus (SetDataBrowserEditItem)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property) { return unimplemented; }
OSStatus (SetDataBrowserEditText)(ControlRef browser, CFStringRef text) { return unimplemented; }
OSStatus (SetDataBrowserHasScrollBars)(ControlRef browser, Boolean horiz, Boolean vert) { return unimplemented; }
OSStatus (SetDataBrowserItemDataBooleanValue)(DataBrowserItemDataRef itemData, Boolean theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataButtonValue)(DataBrowserItemDataRef itemData, ThemeButtonValue theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataDateTime)(DataBrowserItemDataRef itemData, SInt32 theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataDrawState)(DataBrowserItemDataRef itemData, ThemeDrawState theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataIcon)(DataBrowserItemDataRef itemData, IconRef theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataIconTransform)(DataBrowserItemDataRef itemData, IconTransformType theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataItemID)(DataBrowserItemDataRef itemData, DataBrowserItemID theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataLongDateTime)(DataBrowserItemDataRef itemData, const LongDateTime *theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataMaximum)(DataBrowserItemDataRef itemData, SInt32 theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataMenuRef)(DataBrowserItemDataRef itemData, MenuRef theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataMinimum)(DataBrowserItemDataRef itemData, SInt32 theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataRGBColor)(DataBrowserItemDataRef itemData, const RGBColor *theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataText)(DataBrowserItemDataRef itemData, CFStringRef theData) { return unimplemented; }
OSStatus (SetDataBrowserItemDataValue)(DataBrowserItemDataRef itemData, SInt32 theData) { return unimplemented; }
OSStatus (SetDataBrowserListViewDisclosureColumn)(ControlRef browser, DataBrowserTableViewColumnID column, Boolean expandableRows) { return unimplemented; }
OSStatus (SetDataBrowserListViewHeaderBtnHeight)(ControlRef browser, UInt16 height) { return unimplemented; }
OSStatus (SetDataBrowserListViewHeaderDesc)(ControlRef browser, DataBrowserTableViewColumnID column, DataBrowserListViewHeaderDesc *desc) { return unimplemented; }
OSStatus (SetDataBrowserListViewUsePlainBackground)(ControlRef browser, Boolean usePlainBackground) { return unimplemented; }
OSStatus (SetDataBrowserPropertyFlags)(ControlRef browser, DataBrowserPropertyID property, DataBrowserPropertyFlags flags) { return unimplemented; }
OSStatus (SetDataBrowserScrollBarInset)(ControlRef browser, Rect *insetRect) { return unimplemented; }
OSStatus (SetDataBrowserScrollPosition)(ControlRef browser, UInt32 top, UInt32 left) { return unimplemented; }
OSStatus (SetDataBrowserSelectedItems)(ControlRef browser, ItemCount numItems, const DataBrowserItemID *items, DataBrowserSetOption operation) { return unimplemented; }
OSStatus (SetDataBrowserSelectionFlags)(ControlRef browser, DataBrowserSelectionFlags selectionFlags) { return unimplemented; }
OSStatus (SetDataBrowserSortOrder)(ControlRef browser, DataBrowserSortOrder order) { return unimplemented; }
OSStatus (SetDataBrowserSortProperty)(ControlRef browser, DataBrowserPropertyID property) { return unimplemented; }
OSStatus (SetDataBrowserTableViewColumnPosition)(ControlRef browser, DataBrowserTableViewColumnID column, DataBrowserTableViewColumnIndex position) { return unimplemented; }
OSStatus (SetDataBrowserTableViewColumnWidth)(ControlRef browser, UInt16 width) { return unimplemented; }
OSStatus (SetDataBrowserTableViewGeometry)(ControlRef browser, Boolean variableWidthColumns, Boolean variableHeightRows) { return unimplemented; }
OSStatus (SetDataBrowserTableViewHiliteStyle)(ControlRef browser, DataBrowserTableViewHiliteStyle hiliteStyle) { return unimplemented; }
OSStatus (SetDataBrowserTableViewItemRow)(ControlRef browser, DataBrowserItemID item, DataBrowserTableViewRowIndex row) { return unimplemented; }
OSStatus (SetDataBrowserTableViewItemRowHeight)(ControlRef browser, DataBrowserItemID item, UInt16 height) { return unimplemented; }
OSStatus (SetDataBrowserTableViewNamedColumnWidth)(ControlRef browser, DataBrowserTableViewColumnID column, UInt16 width) { return unimplemented; }
OSStatus (SetDataBrowserTableViewRowHeight)(ControlRef browser, UInt16 height) { return unimplemented; }
OSStatus (SetDataBrowserTarget)(ControlRef browser, DataBrowserItemID target) { return unimplemented; }
OSStatus (SetDataBrowserUserState)(ControlRef browser, CFDictionaryRef stateInfo) { return unimplemented; }
OSStatus (SetDataBrowserViewStyle)(ControlRef browser, DataBrowserViewStyle style) { return unimplemented; }
OSErr (SetDefaultInputMethod)(Component ts, ScriptLanguageRecord *slRecordPtr) { return unimplemented; }
OSStatus (SetDefaultInputMethodOfClass)(Component aComp, ScriptLanguageRecord *slRecPtr, TextServiceClass tsClass) { return unimplemented; }
OSErr (SetDialogCancelItem)(DialogRef theDialog, DialogItemIndex newItem) { return unimplemented; }
OSErr (SetDialogDefaultItem)(DialogRef theDialog, DialogItemIndex newItem) { return unimplemented; }
void (SetDialogFont)(SInt16 fontNum) { HIToolboxPlaceholder(__func__); }
void (SetDialogItem)(DialogRef theDialog, DialogItemIndex itemNo, DialogItemType itemType, Handle item, const Rect *box) { HIToolboxPlaceholder(__func__); }
void (SetDialogItemText)(Handle item, ConstStr255Param text) { HIToolboxPlaceholder(__func__); }
OSStatus (SetDialogTimeout)(DialogRef inDialog, DialogItemIndex inButtonToPress, UInt32 inSecondsToWait) { return unimplemented; }
OSErr (SetDialogTracksCursor)(DialogRef theDialog, Boolean tracks) { return unimplemented; }
OSErr (SetDisclosureTriangleLastValue)(HIViewRef inDisclosureTriangle, SInt16 inValue) { return unimplemented; }
OSStatus (SetDragAllowableActions)(DragRef theDrag, DragActions inActions, Boolean isLocal) { return unimplemented; }
OSErr (SetDragDrawingProc)(DragRef theDrag, DragDrawingUPP drawingProc, void *dragDrawingRefCon) { return unimplemented; }
OSStatus (SetDragDropAction)(DragRef theDrag, DragActions inAction) { return unimplemented; }
OSErr (SetDragImage)(DragRef inDrag, PixMapHandle inImagePixMap, RgnHandle inImageRgn, Point inImageOffsetPt, DragImageFlags inImageFlags) { return unimplemented; }
OSStatus (SetDragImageWithCGImage)(DragRef inDrag, CGImageRef inCGImage, const HIPoint *inImageOffsetPt, DragImageFlags inImageFlags) { return unimplemented; }
OSErr (SetDragInputProc)(DragRef theDrag, DragInputUPP inputProc, void *dragInputRefCon) { return unimplemented; }
OSErr (SetDragItemBounds)(DragRef theDrag, DragItemRef theItemRef, const Rect *itemBounds) { return unimplemented; }
OSErr (SetDragItemFlavorData)(DragRef theDrag, DragItemRef theItemRef, FlavorType theType, const void *dataPtr, Size dataSize, UInt32 dataOffset) { return unimplemented; }
OSErr (SetDragMouse)(DragRef theDrag, Point globalPinnedMouse) { return unimplemented; }
OSErr (SetDragSendProc)(DragRef theDrag, DragSendDataUPP sendProc, void *dragSendRefCon) { return unimplemented; }
OSStatus (SetDrawerOffsets)(WindowRef inDrawerWindow, CGFloat inLeadingOffset, CGFloat inTrailingOffset) { return unimplemented; }
OSStatus (SetDrawerParent)(WindowRef inDrawerWindow, WindowRef inParent) { return unimplemented; }
OSStatus (SetDrawerPreferredEdge)(WindowRef inDrawerWindow, OptionBits inEdge) { return unimplemented; }
OSErr (SetDropLocation)(DragRef theDrag, const AEDesc *dropLocation) { return unimplemented; }
void (SetEventMask)(EventMask value) { HIToolboxPlaceholder(__func__); }
OSErr (SetImageWellContentInfo)(ControlRef inButton, ControlButtonContentInfoPtr inContent) { return unimplemented; }
OSErr (SetImageWellTransform)(ControlRef inButton, IconTransformType inTransform) { return unimplemented; }
void (SetItemCmd)(MenuRef theMenu, MenuItemIndex item, CharParameter cmdChar) { HIToolboxPlaceholder(__func__); }
void (SetItemIcon)(MenuRef theMenu, MenuItemIndex item, short iconIndex) { HIToolboxPlaceholder(__func__); }
void (SetItemMark)(MenuRef theMenu, MenuItemIndex item, CharParameter markChar) { HIToolboxPlaceholder(__func__); }
void (SetItemStyle)(MenuRef theMenu, MenuItemIndex item, StyleParameter chStyle) { HIToolboxPlaceholder(__func__); }
OSErr (SetKeyboardFocus)(WindowRef inWindow, ControlRef inControl, ControlFocusPart inPart) { return unimplemented; }
void (SetListCellIndent)(ListHandle list, Point *indent) { HIToolboxPlaceholder(__func__); }
void (SetListClickLoop)(ListHandle list, ListClickLoopUPP clickLoop) { HIToolboxPlaceholder(__func__); }
void (SetListClickTime)(ListHandle list, SInt32 time) { HIToolboxPlaceholder(__func__); }
void (SetListFlags)(ListHandle list, OptionBits listFlags) { HIToolboxPlaceholder(__func__); }
void (SetListLastClick)(ListHandle list, Cell *lastClick) { HIToolboxPlaceholder(__func__); }
void (SetListPort)(ListHandle list, CGrafPtr port) { HIToolboxPlaceholder(__func__); }
void (SetListRefCon)(ListHandle list, SInt32 refCon) { HIToolboxPlaceholder(__func__); }
void (SetListSelectionFlags)(ListHandle list, OptionBits selectionFlags) { HIToolboxPlaceholder(__func__); }
void (SetListUserHandle)(ListHandle list, Handle userHandle) { HIToolboxPlaceholder(__func__); }
void (SetListViewBounds)(ListHandle list, const Rect *view) { HIToolboxPlaceholder(__func__); }
void (SetMCEntries)(short numEntries, MCTablePtr menuCEntries) { HIToolboxPlaceholder(__func__); }
void (SetMCInfo)(MCTableHandle menuCTbl) { HIToolboxPlaceholder(__func__); }
void (SetMenuBar)(MenuBarHandle mbar) { HIToolboxPlaceholder(__func__); }
OSStatus (SetMenuBarFromNib)(IBNibRef inNibRef, CFStringRef inName) { return unimplemented; }
OSStatus (SetMenuCommandMark)(MenuRef inMenu, MenuCommand inCommandID, UniChar inMark) { return unimplemented; }
OSStatus (SetMenuCommandProperty)(MenuRef inMenu, MenuCommand inCommandID, OSType inPropertyCreator, OSType inPropertyTag, ByteCount inPropertySize, const void *inPropertyData) { return unimplemented; }
OSStatus (SetMenuDefinition)(MenuRef menu, const MenuDefSpec *defSpec) { return unimplemented; }
OSStatus (SetMenuExcludesMarkColumn)(MenuRef menu, Boolean excludesMark) { return unimplemented; }
void (SetMenuFlashCount)(short count) { HIToolboxPlaceholder(__func__); }
OSStatus (SetMenuFont)(MenuRef menu, SInt16 inFontID, UInt16 inFontSize) { return unimplemented; }
void (SetMenuHeight)(MenuRef menu, SInt16 height) { HIToolboxPlaceholder(__func__); }
void (SetMenuID)(MenuRef menu, MenuID menuID) { HIToolboxPlaceholder(__func__); }
OSErr (SetMenuItemCommandID)(MenuRef inMenu, MenuItemIndex inItem, MenuCommand inCommandID) { return unimplemented; }
OSStatus (SetMenuItemCommandKey)(MenuRef inMenu, MenuItemIndex inItem, Boolean inSetVirtualKey, UInt16 inKey) { return unimplemented; }
OSStatus (SetMenuItemData)(MenuRef inMenu, MenuItemID inItem, Boolean inIsCommandID, const MenuItemDataRec *inData) { return unimplemented; }
OSErr (SetMenuItemFontID)(MenuRef inMenu, MenuItemIndex inItem, SInt16 inFontID) { return unimplemented; }
OSErr (SetMenuItemHierarchicalID)(MenuRef inMenu, MenuItemIndex inItem, MenuID inHierID) { return unimplemented; }
OSStatus (SetMenuItemHierarchicalMenu)(MenuRef inMenu, MenuItemIndex inItem, MenuRef inHierMenu) { return unimplemented; }
OSErr (SetMenuItemIconHandle)(MenuRef inMenu, MenuItemIndex inItem, UInt8 inIconType, Handle inIconHandle) { return unimplemented; }
OSStatus (SetMenuItemIndent)(MenuRef inMenu, MenuItemIndex inItem, UInt32 inIndent) { return unimplemented; }
OSErr (SetMenuItemKeyGlyph)(MenuRef inMenu, MenuItemIndex inItem, SInt16 inGlyph) { return unimplemented; }
OSErr (SetMenuItemModifiers)(MenuRef inMenu, MenuItemIndex inItem, UInt8 inModifiers) { return unimplemented; }
OSStatus (SetMenuItemProperty)(MenuRef menu, MenuItemIndex item, OSType propertyCreator, OSType propertyTag, ByteCount propertySize, const void *propertyData) { return unimplemented; }
OSErr (SetMenuItemRefCon)(MenuRef inMenu, MenuItemIndex inItem, URefCon inRefCon) { return unimplemented; }
void (SetMenuItemText)(MenuRef theMenu, MenuItemIndex item, ConstStr255Param itemString) { HIToolboxPlaceholder(__func__); }
OSErr (SetMenuItemTextEncoding)(MenuRef inMenu, MenuItemIndex inItem, TextEncoding inScriptID) { return unimplemented; }
OSStatus (SetMenuItemTextWithCFString)(MenuRef inMenu, MenuItemIndex inItem, CFStringRef inString) { return unimplemented; }
OSStatus (SetMenuTitle)(MenuRef menu, ConstStr255Param title) { return unimplemented; }
OSStatus (SetMenuTitleIcon)(MenuRef inMenu, UInt32 inType, void *inIcon) { return unimplemented; }
OSStatus (SetMenuTitleWithCFString)(MenuRef inMenu, CFStringRef inString) { return unimplemented; }
void (SetMenuWidth)(MenuRef menu, SInt16 width) { HIToolboxPlaceholder(__func__); }
OSStatus (SetModalDialogEventMask)(DialogRef inDialog, EventMask inMask) { return unimplemented; }
OSStatus (SetMouseCoalescingEnabled)(Boolean inNewState, Boolean *outOldState) { return unimplemented; }
OSStatus (SetMouseTrackingRegionEnabled)(MouseTrackingRef inMouseRef, Boolean inEnabled) { return unimplemented; }
void (SetPortDialogPort)(DialogRef dialog) { HIToolboxPlaceholder(__func__); }
void (SetPortWindowPort)(WindowRef window) { HIToolboxPlaceholder(__func__); }
OSStatus (SetRootMenu)(MenuRef inMenu) { return unimplemented; }
OSStatus (SetScrapPromiseKeeper)(ScrapRef scrap, ScrapPromiseKeeperUPP upp, const void *userData) { return unimplemented; }
OSStatus (SetStandardDropLocation)(DragRef theDrag, StandardDropLocation dropLocation) { return unimplemented; }
void (SetTSMTEDialogDocumentID)(DialogRef dialog, TSMDocumentID documentID) { HIToolboxPlaceholder(__func__); }
void (SetTSMTEDialogTSMTERecHandle)(DialogRef dialog, TSMTERecHandle tsmteRecHandle) { HIToolboxPlaceholder(__func__); }
OSErr (SetTabEnabled)(ControlRef inTabControl, SInt16 inTabToHilite, Boolean inEnabled) { return unimplemented; }
OSErr (SetTextServiceLanguage)(ScriptLanguageRecord *slRecordPtr) { return unimplemented; }
ComponentResult (SetTextServiceProperty)(ComponentInstance ts, TextServicePropertyTag inPropertyTag, TextServicePropertyValue inPropertyValue) { HIToolboxPlaceholder(__func__); }
OSStatus (SetTheme)(Collection ioCollection) { return unimplemented; }
OSStatus (SetThemeBackground)(ThemeBrush inBrush, SInt16 inDepth, Boolean inIsColorDevice) { return unimplemented; }
OSStatus (SetThemeCursor)(ThemeCursor inCursor) { return unimplemented; }
OSStatus (SetThemeDrawingState)(ThemeDrawingState inState, Boolean inDisposeNow) { return unimplemented; }
OSStatus (SetThemePen)(ThemeBrush inBrush, SInt16 inDepth, Boolean inIsColorDevice) { return unimplemented; }
OSStatus (SetThemeTextColor)(ThemeTextColor inColor, SInt16 inDepth, Boolean inIsColorDevice) { return unimplemented; }
OSStatus (SetThemeTextColorForWindow)(WindowRef inWindow, Boolean inActive, SInt16 inDepth, Boolean inColorDev) { return unimplemented; }
OSStatus (SetThemeWindowBackground)(WindowRef inWindow, ThemeBrush inBrush, Boolean inUpdate) { return unimplemented; }
OSErr (SetTranslationAdvertisement)(TranslationRefNum refNum, PicHandle advertisement) { return unimplemented; }
OSErr (SetUpControlBackground)(ControlRef inControl, SInt16 inDepth, Boolean inIsColorDevice) { return unimplemented; }
OSErr (SetUpControlTextColor)(ControlRef inControl, SInt16 inDepth, Boolean inIsColorDevice) { return unimplemented; }
OSStatus (SetUserFocusWindow)(WindowRef inWindow) { return unimplemented; }
void (SetWRefCon)(WindowRef window, SRefCon data) { HIToolboxPlaceholder(__func__); }
void (SetWTitle)(WindowRef window, ConstStr255Param title) { HIToolboxPlaceholder(__func__); }
OSStatus (SetWindowActivationScope)(WindowRef inWindow, WindowActivationScope inScope) { return unimplemented; }
OSStatus (SetWindowAlpha)(WindowRef inWindow, CGFloat inAlpha) { return unimplemented; }
OSStatus (SetWindowAlternateTitle)(WindowRef inWindow, CFStringRef inTitle) { return unimplemented; }
OSStatus (SetWindowBounds)(WindowRef window, WindowRegionCode regionCode, const Rect *globalBounds) { return unimplemented; }
OSStatus (SetWindowCancelButton)(WindowRef inWindow, ControlRef inControl) { return unimplemented; }
OSStatus (SetWindowClass)(WindowRef inWindow, WindowClass inWindowClass) { return unimplemented; }
OSStatus (SetWindowContentColor)(WindowRef window, const RGBColor *color) { return unimplemented; }
OSStatus (SetWindowContentPattern)(WindowRef window, PixPatHandle pixPat) { return unimplemented; }
OSStatus (SetWindowDefaultButton)(WindowRef inWindow, ControlRef inControl) { return unimplemented; }
OSStatus (SetWindowDockTileMenu)(WindowRef inWindow, MenuRef inMenu) { return unimplemented; }
OSStatus (SetWindowGroup)(WindowRef inWindow, WindowGroupRef inNewGroup) { return unimplemented; }
OSStatus (SetWindowGroupLevel)(WindowGroupRef inGroup, SInt32 inLevel) { return unimplemented; }
OSStatus (SetWindowGroupLevelOfType)(WindowGroupRef inGroup, UInt32 inLevelType, CGWindowLevel inLevel) { return unimplemented; }
OSStatus (SetWindowGroupName)(WindowGroupRef inGroup, CFStringRef inName) { return unimplemented; }
OSStatus (SetWindowGroupOwner)(WindowGroupRef inGroup, WindowRef inWindow) { return unimplemented; }
OSStatus (SetWindowGroupParent)(WindowGroupRef inGroup, WindowGroupRef inNewGroup) { return unimplemented; }
OSStatus (SetWindowIdealUserState)(WindowRef inWindow, const Rect *inUserState) { return unimplemented; }
void (SetWindowKind)(WindowRef window, short kind) { HIToolboxPlaceholder(__func__); }
OSStatus (SetWindowModality)(WindowRef inWindow, WindowModality inModalKind, WindowRef inUnavailableWindow) { return unimplemented; }
OSStatus (SetWindowModified)(WindowRef window, Boolean modified) { return unimplemented; }
OSStatus (SetWindowMouseTrackingRegionsEnabled)(WindowRef inWindow, OSType inSignature, Boolean inEnabled) { return unimplemented; }
void (SetWindowPic)(WindowRef window, PicHandle pic) { HIToolboxPlaceholder(__func__); }
OSStatus (SetWindowProperty)(WindowRef window, PropertyCreator propertyCreator, PropertyTag propertyTag, ByteCount propertySize, const void *propertyBuffer) { return unimplemented; }
OSStatus (SetWindowProxyAlias)(WindowRef inWindow, AliasHandle inAlias) { return unimplemented; }
OSStatus (SetWindowProxyCreatorAndType)(WindowRef window, OSType fileCreator, OSType fileType, SInt16 vRefNum) { return unimplemented; }
OSStatus (SetWindowProxyFSSpec)(WindowRef window, const FSSpec *inFile) { return unimplemented; }
OSStatus (SetWindowProxyIcon)(WindowRef window, IconRef icon) { return unimplemented; }
OSStatus (SetWindowResizeLimits)(WindowRef inWindow, const HISize *inMinLimits, const HISize *inMaxLimits) { return unimplemented; }
void (SetWindowStandardState)(WindowRef window, const Rect *rect) { HIToolboxPlaceholder(__func__); }
OSStatus (SetWindowTitleWithCFString)(WindowRef inWindow, CFStringRef inString) { return unimplemented; }
OSStatus (SetWindowToolbar)(WindowRef inWindow, HIToolbarRef inToolbar) { return unimplemented; }
void (SetWindowUserState)(WindowRef window, const Rect *rect) { HIToolboxPlaceholder(__func__); }
void (ShortenDITL)(DialogRef theDialog, DialogItemIndex numberItems) { HIToolboxPlaceholder(__func__); }
void (ShowControl)(ControlRef theControl) { HIToolboxPlaceholder(__func__); }
void (ShowDialogItem)(DialogRef theDialog, DialogItemIndex itemNo) { HIToolboxPlaceholder(__func__); }
OSErr (ShowDragHilite)(DragRef theDrag, RgnHandle hiliteFrame, Boolean inside) { return unimplemented; }
OSStatus (ShowFloatingWindows)(void) { return unimplemented; }
void (ShowHide)(WindowRef window, Boolean showFlag) { HIToolboxPlaceholder(__func__); }
OSStatus (ShowHideWindowToolbar)(WindowRef inWindow, Boolean inShow, Boolean inAnimate) { return unimplemented; }
void (ShowMenuBar)(void) { HIToolboxPlaceholder(__func__); }
OSStatus (ShowSheetWindow)(WindowRef inSheet, WindowRef inParentWindow) { return unimplemented; }
void (ShowWindow)(WindowRef window) { HIToolboxPlaceholder(__func__); }
void (SizeControl)(ControlRef theControl, SInt16 w, SInt16 h) { HIToolboxPlaceholder(__func__); }
OSErr (SizeDialogItem)(DialogRef inDialog, DialogItemIndex inItemNo, SInt16 inWidth, SInt16 inHeight) { return unimplemented; }
void (SizeWindow)(WindowRef window, short w, short h, Boolean fUpdate) { HIToolboxPlaceholder(__func__); }
OSStatus (SortDataBrowserContainer)(ControlRef browser, DataBrowserItemID container, Boolean sortChildren) { return unimplemented; }
OSErr (StandardAlert)(AlertType inAlertType, ConstStr255Param inError, ConstStr255Param inExplanation, const AlertStdAlertParamRec *inAlertParam, SInt16 *outItemHit) { return unimplemented; }
Boolean (StdFilterProc)(DialogRef theDialog, EventRecord *event, DialogItemIndex *itemHit) { HIToolboxPlaceholder(__func__); }
Boolean (StillDown)(void) { HIToolboxPlaceholder(__func__); }
DialogItemIndex (StopAlert)(SInt16 alertID, ModalFilterUPP modalFilter) { HIToolboxPlaceholder(__func__); }
OSStatus (StoreWindowIntoCollection)(WindowRef window, Collection collection) { return unimplemented; }
void (TEActivate)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEAutoView)(Boolean fAuto, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TECalText)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEClick)(Point pt, Boolean fExtend, TEHandle h) { HIToolboxPlaceholder(__func__); }
Boolean (TEContinuousStyle)(short *mode, TextStyle *aStyle, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TECopy)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TECustomHook)(TEIntHook which, UniversalProcPtr *addr, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TECut)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEDeactivate)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEDelete)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEDispose)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
short (TEFeatureFlag)(short feature, short action, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
OSErr (TEFromScrap)(void) { return unimplemented; }
TEDoTextUPP (TEGetDoTextHook)(void) { HIToolboxPlaceholder(__func__); }
TEFindWordUPP (TEGetFindWordHook)(void) { HIToolboxPlaceholder(__func__); }
long (TEGetHeight)(long endLine, long startLine, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
OSErr (TEGetHiliteRgn)(RgnHandle region, TEHandle hTE) { return unimplemented; }
short (TEGetOffset)(Point pt, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
Point (TEGetPoint)(short offset, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
TERecalcUPP (TEGetRecalcHook)(void) { HIToolboxPlaceholder(__func__); }
Handle (TEGetScrapHandle)(void) { HIToolboxPlaceholder(__func__); }
long (TEGetScrapLength)(void) { HIToolboxPlaceholder(__func__); }
void (TEGetStyle)(short offset, TextStyle *theStyle, short *lineHeight, short *fontAscent, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
TEStyleHandle (TEGetStyleHandle)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
StScrpHandle (TEGetStyleScrapHandle)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
CharsHandle (TEGetText)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEIdle)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEInsert)(const void *text, long length, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEKey)(CharParameter key, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
TEHandle (TENew)(const Rect *destRect, const Rect *viewRect) { HIToolboxPlaceholder(__func__); }
long (TENumStyles)(long rangeStart, long rangeEnd, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEPaste)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEPinScroll)(short dh, short dv, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEReplaceStyle)(short mode, const TextStyle *oldStyle, const TextStyle *newStyle, Boolean fRedraw, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
Handle (TEScrapHandle)(void) { HIToolboxPlaceholder(__func__); }
void (TEScroll)(short dh, short dv, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TESelView)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TESetAlignment)(short just, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TESetClickLoop)(TEClickLoopUPP clikProc, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TESetDoTextHook)(TEDoTextUPP value) { HIToolboxPlaceholder(__func__); }
void (TESetFindWordHook)(TEFindWordUPP value) { HIToolboxPlaceholder(__func__); }
void (TESetRecalcHook)(TERecalcUPP value) { HIToolboxPlaceholder(__func__); }
void (TESetScrapHandle)(Handle value) { HIToolboxPlaceholder(__func__); }
void (TESetScrapLength)(long length) { HIToolboxPlaceholder(__func__); }
void (TESetSelect)(long selStart, long selEnd, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TESetStyle)(short mode, const TextStyle *newStyle, Boolean fRedraw, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TESetStyleHandle)(TEStyleHandle theHandle, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TESetText)(const void *text, long length, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEStyleInsert)(const void *text, long length, StScrpHandle hST, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
TEHandle (TEStyleNew)(const Rect *destRect, const Rect *viewRect) { HIToolboxPlaceholder(__func__); }
void (TEStylePaste)(TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TETextBox)(const void *text, long length, const Rect *box, short just) { HIToolboxPlaceholder(__func__); }
OSErr (TEToScrap)(void) { return unimplemented; }
void (TEUpdate)(const Rect *rUpdate, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
void (TEUseStyleScrap)(long rangeStart, long rangeEnd, StScrpHandle newStyles, Boolean fRedraw, TEHandle hTE) { HIToolboxPlaceholder(__func__); }
Boolean (TSMCopyInputMethodEnabledInputModes)(Component inComponent, CFArrayRef *outInputModeArray) { HIToolboxPlaceholder(__func__); }
void (TSMInputModePaletteLoadButtons)(CFArrayRef paletteButtonsArray) { HIToolboxPlaceholder(__func__); }
void (TSMInputModePaletteUpdateButtons)(CFArrayRef paletteButtonsArray) { HIToolboxPlaceholder(__func__); }
OSStatus (TSMSelectInputMode)(Component inComponent, CFStringRef inInputMode) { return unimplemented; }
OSStatus (TSMSetInlineInputRegion)(TSMDocumentID inTSMDocument, WindowRef inWindow, RgnHandle inRegion) { return unimplemented; }
OSStatus (TXNActivate)(TXNObject iTXNObject, TXNFrameID iTXNFrameID, TXNScrollBarState iActiveState) { return unimplemented; }
void (TXNAdjustCursor)(TXNObject iTXNObject, RgnHandle ioCursorRgn) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNAttachObjectToWindow)(TXNObject iTXNObject, GWorldPtr iWindow, Boolean iIsActualWindow) { return unimplemented; }
OSStatus (TXNAttachObjectToWindowRef)(TXNObject iTXNObject, WindowRef iWindowRef) { return unimplemented; }
OSStatus (TXNBeginActionGroup)(TXNObject iTXNObject, CFStringRef iActionGroupName) { return unimplemented; }
Boolean (TXNCanRedo)(TXNObject iTXNObject, TXNActionKey *oTXNActionKey) { HIToolboxPlaceholder(__func__); }
Boolean (TXNCanRedoAction)(TXNObject iTXNObject, CFStringRef *oActionName) { HIToolboxPlaceholder(__func__); }
Boolean (TXNCanUndo)(TXNObject iTXNObject, TXNActionKey *oTXNActionKey) { HIToolboxPlaceholder(__func__); }
Boolean (TXNCanUndoAction)(TXNObject iTXNObject, CFStringRef *oActionName) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNClear)(TXNObject iTXNObject) { return unimplemented; }
OSStatus (TXNClearActionChangeCount)(TXNObject iTXNObject, TXNCountOptions iOptions) { return unimplemented; }
OSStatus (TXNClearCountForActionType)(TXNObject iTXNObject, CFStringRef iActionTypeName) { return unimplemented; }
OSStatus (TXNClearUndo)(TXNObject iTXNObject) { return unimplemented; }
void (TXNClick)(TXNObject iTXNObject, const EventRecord *iEvent) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNConvertFromPublicScrap)(void) { return unimplemented; }
OSStatus (TXNConvertToPublicScrap)(void) { return unimplemented; }
OSStatus (TXNCopy)(TXNObject iTXNObject) { return unimplemented; }
OSStatus (TXNCopyTypeIdentifiersForRange)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, CFArrayRef *oTypeIdentifiersForRange) { return unimplemented; }
OSStatus (TXNCountRunsInRange)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, ItemCount *oRunCount) { return unimplemented; }
OSStatus (TXNCreateObject)(const HIRect *iFrameRect, TXNFrameOptions iFrameOptions, TXNObject *oTXNObject) { return unimplemented; }
OSStatus (TXNCut)(TXNObject iTXNObject) { return unimplemented; }
ByteCount (TXNDataSize)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
void (TXNDeleteObject)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNDisposeFontMenuObject)(TXNFontMenuObject iTXNFontMenuObject) { return unimplemented; }
OSStatus (TXNDoFontMenuSelection)(TXNObject iTXNObject, TXNFontMenuObject iTXNFontMenuObject, SInt16 iMenuID, SInt16 iMenuItem) { return unimplemented; }
OSErr (TXNDragReceiver)(TXNObject iTXNObject, TXNFrameID iTXNFrameID, WindowRef iWindow, DragReference iDragReference, Boolean iDifferentObjectSameWindow) { return unimplemented; }
OSErr (TXNDragTracker)(TXNObject iTXNObject, TXNFrameID iTXNFrameID, DragTrackingMessage iMessage, WindowRef iWindow, DragReference iDragReference, Boolean iDifferentObjectSameWindow) { return unimplemented; }
void (TXNDraw)(TXNObject iTXNObject, GWorldPtr iDrawPort) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNDrawCFStringTextBox)(CFStringRef iText, Rect *ioBox, ATSUStyle iStyle, const TXNTextBoxOptionsData *iOptions) { return unimplemented; }
OSStatus (TXNDrawObject)(TXNObject iTXNObject, const HIRect *iClipRect, TXNDrawItems iDrawItems) { return unimplemented; }
OSStatus (TXNDrawUnicodeTextBox)(const UniChar iText[], UniCharCount iLen, Rect *ioBox, ATSUStyle iStyle, const TXNTextBoxOptionsData *iOptions) { return unimplemented; }
OSStatus (TXNEchoMode)(TXNObject iTXNObject, UniChar iEchoCharacter, TextEncoding iEncoding, Boolean iOn) { return unimplemented; }
OSStatus (TXNEndActionGroup)(TXNObject iTXNObject) { return unimplemented; }
OSStatus (TXNFind)(TXNObject iTXNObject, const TXNMatchTextRecord *iMatchTextDataPtr, TXNDataType iDataType, TXNMatchOptions iMatchOptions, TXNOffset iStartSearchOffset, TXNOffset iEndSearchOffset, TXNFindUPP iFindProc, SRefCon iRefCon, TXNOffset *oStartMatchOffset, TXNOffset *oEndMatchOffset) { return unimplemented; }
OSStatus (TXNFlattenObjectToCFDataRef)(TXNObject iTXNObject, TXNDataType iTXNDataType, CFDataRef *oDataRef) { return unimplemented; }
void (TXNFocus)(TXNObject iTXNObject, Boolean iBecomingFocused) { HIToolboxPlaceholder(__func__); }
void (TXNForceUpdate)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNGetAccessibilityHIObject)(TXNObject iTXNObject, HIObjectRef *oHIObjectRef) { return unimplemented; }
OSStatus (TXNGetActionChangeCount)(TXNObject iTXNObject, TXNCountOptions iOptions, ItemCount *oCount) { return unimplemented; }
ItemCount (TXNGetChangeCount)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNGetCommandEventSupport)(TXNObject iTXNObject, TXNCommandEventSupportOptions *oOptions) { return unimplemented; }
OSStatus (TXNGetContinuousTypeAttributes)(TXNObject iTXNObject, TXNContinuousFlags *oContinuousFlags, ItemCount iCount, TXNTypeAttributes ioTypeAttributes[]) { return unimplemented; }
OSStatus (TXNGetCountForActionType)(TXNObject iTXNObject, CFStringRef iActionTypeName, ItemCount *oCount) { return unimplemented; }
OSStatus (TXNGetData)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, Handle *oDataHandle) { return unimplemented; }
OSStatus (TXNGetDataEncoded)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, Handle *oDataHandle, TXNDataType iEncoding) { return unimplemented; }
OSStatus (TXNGetEventTarget)(TXNObject iTXNObject, HIObjectRef *oEventTarget) { return unimplemented; }
OSStatus (TXNGetFontDefaults)(TXNObject iTXNObject, ItemCount *ioCount, TXNMacOSPreferredFontDescription oFontDefaults[]) { return unimplemented; }
OSStatus (TXNGetFontMenuHandle)(TXNFontMenuObject iTXNFontMenuObject, MenuRef *oFontMenuHandle) { return unimplemented; }
OSStatus (TXNGetHIRect)(TXNObject iTXNObject, TXNRectKey iTXNRectKey, HIRect *oRectangle) { return unimplemented; }
OSStatus (TXNGetIndexedRunInfoFromRange)(TXNObject iTXNObject, ItemCount iIndex, TXNOffset iStartOffset, TXNOffset iEndOffset, TXNOffset *oRunStartOffset, TXNOffset *oRunEndOffset, TXNDataType *oRunDataType, ItemCount iTypeAttributeCount, TXNTypeAttributes *ioTypeAttributes) { return unimplemented; }
OSStatus (TXNGetLineCount)(TXNObject iTXNObject, ItemCount *oLineTotal) { return unimplemented; }
OSStatus (TXNGetLineMetrics)(TXNObject iTXNObject, unsigned long iLineNumber, Fixed *oLineWidth, Fixed *oLineHeight) { return unimplemented; }
OSStatus (TXNGetRectBounds)(TXNObject iTXNObject, Rect *oViewRect, TXNLongRect *oDestinationRect, TXNLongRect *oTextRect) { return unimplemented; }
void (TXNGetSelection)(TXNObject iTXNObject, TXNOffset *oStartOffset, TXNOffset *oEndOffset) { HIToolboxPlaceholder(__func__); }
UInt32 (TXNGetSleepTicks)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
Boolean (TXNGetSpellCheckAsYouType)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNGetTXNObjectControls)(TXNObject iTXNObject, ItemCount iControlCount, const TXNControlTag iControlTags[], TXNControlData oControlData[]) { return unimplemented; }
void (TXNGetViewRect)(TXNObject iTXNObject, Rect *oViewRect) { HIToolboxPlaceholder(__func__); }
WindowRef (TXNGetWindowRef)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
void (TXNGrowWindow)(TXNObject iTXNObject, const EventRecord *iEvent) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNHIPointToOffset)(TXNObject iTXNObject, const HIPoint *iHIPoint, TXNOffset *oOffset) { return unimplemented; }
void (TXNIdle)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNInitTextension)(const TXNMacOSPreferredFontDescription iDefaultFonts[], ItemCount iCountDefaultFonts, TXNInitOptions iUsageFlags) { return unimplemented; }
OSStatus (TXNIsObjectAttachedToSpecificWindow)(TXNObject iTXNObject, WindowRef iWindow, Boolean *oAttached) { return unimplemented; }
Boolean (TXNIsObjectAttachedToWindow)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
Boolean (TXNIsScrapPastable)(void) { HIToolboxPlaceholder(__func__); }
Boolean (TXNIsSelectionEmpty)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
void (TXNKeyDown)(TXNObject iTXNObject, const EventRecord *iEvent) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNNewFontMenuObject)(MenuRef iFontMenuHandle, SInt16 iMenuID, SInt16 iStartHierMenuID, TXNFontMenuObject *oTXNFontMenuObject) { return unimplemented; }
OSStatus (TXNNewObject)(const FSSpec *iFileSpec, WindowRef iWindow, const Rect *iFrame, TXNFrameOptions iFrameOptions, TXNFrameType iFrameType, TXNFileType iFileType, TXNPermanentTextEncodingType iPermanentEncoding, TXNObject *oTXNObject, TXNFrameID *oTXNFrameID, TXNObjectRefcon iRefCon) { return unimplemented; }
OSStatus (TXNOffsetToHIPoint)(TXNObject iTXNObject, TXNOffset iOffset, HIPoint *oHIPoint) { return unimplemented; }
OSStatus (TXNOffsetToPoint)(TXNObject iTXNObject, TXNOffset iOffset, Point *oPoint) { return unimplemented; }
OSStatus (TXNPageSetup)(TXNObject iTXNObject) { return unimplemented; }
OSStatus (TXNPaste)(TXNObject iTXNObject) { return unimplemented; }
OSStatus (TXNPointToOffset)(TXNObject iTXNObject, Point iPoint, TXNOffset *oOffset) { return unimplemented; }
OSStatus (TXNPrepareFontMenu)(TXNObject iTXNObject, TXNFontMenuObject iTXNFontMenuObject) { return unimplemented; }
OSStatus (TXNPrint)(TXNObject iTXNObject) { return unimplemented; }
OSStatus (TXNReadFromCFURL)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, CFDictionaryRef iDataOptions, CFURLRef iFileURL, CFDictionaryRef *oDocumentAttributes) { return unimplemented; }
void (TXNRecalcTextLayout)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
void (TXNRedo)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
void (TXNRegisterScrollInfoProc)(TXNObject iTXNObject, TXNScrollInfoUPP iTXNScrollInfoUPP, SRefCon iRefCon) { HIToolboxPlaceholder(__func__); }
void (TXNResizeFrame)(TXNObject iTXNObject, UInt32 iWidth, UInt32 iHeight, TXNFrameID iTXNFrameID) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNRevert)(TXNObject iTXNObject) { return unimplemented; }
OSStatus (TXNSave)(TXNObject iTXNObject, TXNFileType iType, OSType iResType, TXNPermanentTextEncodingType iPermanentEncoding, const FSSpec *iFileSpecification, SInt16 iDataReference, SInt16 iResourceReference) { return unimplemented; }
OSStatus (TXNScroll)(TXNObject iTXNObject, TXNScrollUnit iVerticalScrollUnit, TXNScrollUnit iHorizontalScrollUnit, long *ioVerticalDelta, long *ioHorizontalDelta) { return unimplemented; }
void (TXNSelectAll)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNSetActionNameMapper)(TXNObject iTXNObject, TXNActionNameMapperUPP iStringForKeyProc, const void *iUserData) { return unimplemented; }
OSStatus (TXNSetBackground)(TXNObject iTXNObject, const TXNBackground *iBackgroundInfo) { return unimplemented; }
OSStatus (TXNSetCommandEventSupport)(TXNObject iTXNObject, TXNCommandEventSupportOptions iOptions) { return unimplemented; }
OSStatus (TXNSetContextualMenuSetup)(TXNObject iTXNObject, TXNContextualMenuSetupUPP iMenuSetupProc, const void *iUserData) { return unimplemented; }
OSStatus (TXNSetData)(TXNObject iTXNObject, TXNDataType iDataType, const void *iDataPtr, ByteCount iDataSize, TXNOffset iStartOffset, TXNOffset iEndOffset) { return unimplemented; }
OSStatus (TXNSetDataFromCFURLRef)(TXNObject iTXNObject, CFURLRef iURL, TXNOffset iStartOffset, TXNOffset iEndOffset) { return unimplemented; }
OSStatus (TXNSetDataFromFile)(TXNObject iTXNObject, SInt16 iFileRefNum, OSType iFileType, ByteCount iFileLength, TXNOffset iStartOffset, TXNOffset iEndOffset) { return unimplemented; }
OSStatus (TXNSetEventTarget)(TXNObject iTXNObject, HIObjectRef iEventTarget) { return unimplemented; }
OSStatus (TXNSetFontDefaults)(TXNObject iTXNObject, ItemCount iCount, const TXNMacOSPreferredFontDescription iFontDefaults[]) { return unimplemented; }
void (TXNSetFrameBounds)(TXNObject iTXNObject, SInt32 iTop, SInt32 iLeft, SInt32 iBottom, SInt32 iRight, TXNFrameID iTXNFrameID) { HIToolboxPlaceholder(__func__); }
void (TXNSetHIRectBounds)(TXNObject iTXNObject, const HIRect *iViewRect, const HIRect *iDestinationRect, Boolean iUpdate) { HIToolboxPlaceholder(__func__); }
void (TXNSetRectBounds)(TXNObject iTXNObject, const Rect *iViewRect, const TXNLongRect *iDestinationRect, Boolean iUpdate) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNSetScrollbarState)(TXNObject iTXNObject, TXNScrollBarState iActiveState) { return unimplemented; }
OSStatus (TXNSetSelection)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset) { return unimplemented; }
OSStatus (TXNSetSpellCheckAsYouType)(TXNObject iTXNObject, Boolean iActivate) { return unimplemented; }
OSStatus (TXNSetTXNObjectControls)(TXNObject iTXNObject, Boolean iClearAll, ItemCount iControlCount, const TXNControlTag iControlTags[], const TXNControlData iControlData[]) { return unimplemented; }
OSStatus (TXNSetTypeAttributes)(TXNObject iTXNObject, ItemCount iAttrCount, const TXNTypeAttributes iAttributes[], TXNOffset iStartOffset, TXNOffset iEndOffset) { return unimplemented; }
void (TXNSetViewRect)(TXNObject iTXNObject, const Rect *iViewRect) { HIToolboxPlaceholder(__func__); }
void (TXNShowOffset)(TXNObject iTXNObject, TXNOffset inOffset) { HIToolboxPlaceholder(__func__); }
void (TXNShowSelection)(TXNObject iTXNObject, Boolean iShowEnd) { HIToolboxPlaceholder(__func__); }
void (TXNTerminateTextension)(void) { HIToolboxPlaceholder(__func__); }
void (TXNUndo)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
void (TXNUpdate)(TXNObject iTXNObject) { HIToolboxPlaceholder(__func__); }
TXNVersionValue (TXNVersionInformation)(TXNFeatureBits *oFeatureFlags) { HIToolboxPlaceholder(__func__); }
OSStatus (TXNWriteRangeToCFURL)(TXNObject iTXNObject, TXNOffset iStartOffset, TXNOffset iEndOffset, CFDictionaryRef iDataOptions, CFDictionaryRef iDocumentAttributes, CFURLRef iFileURL) { return unimplemented; }
void (TXNZoomWindow)(TXNObject iTXNObject, SInt16 iPart) { HIToolboxPlaceholder(__func__); }
ComponentResult (TerminateTextService)(ComponentInstance ts) { HIToolboxPlaceholder(__func__); }
ControlPartCode (TestControl)(ControlRef theControl, Point testPoint) { HIToolboxPlaceholder(__func__); }
ComponentResult (TextServiceEventRef)(ComponentInstance ts, EventRef event) { HIToolboxPlaceholder(__func__); }
OSStatus (ToggleDrawer)(WindowRef inDrawerWindow) { return unimplemented; }
Boolean (TrackBox)(WindowRef window, Point thePt, WindowPartCode partCode) { HIToolboxPlaceholder(__func__); }
ControlPartCode (TrackControl)(ControlRef theControl, Point startPoint, ControlActionUPP actionProc) { HIToolboxPlaceholder(__func__); }
OSErr (TrackDrag)(DragRef theDrag, const EventRecord *theEvent, RgnHandle theRegion) { return unimplemented; }
Boolean (TrackGoAway)(WindowRef window, Point thePt) { HIToolboxPlaceholder(__func__); }
OSStatus (TrackMouseLocation)(GrafPtr inPort, Point *outPt, MouseTrackingResult *outResult) { return unimplemented; }
OSStatus (TrackMouseLocationWithOptions)(GrafPtr inPort, OptionBits inOptions, EventTimeout inTimeout, Point *outPt, UInt32 *outModifiers, MouseTrackingResult *outResult) { return unimplemented; }
OSStatus (TrackMouseRegion)(GrafPtr inPort, RgnHandle inRegion, Boolean *ioWasInRgn, MouseTrackingResult *outResult) { return unimplemented; }
OSStatus (TrackWindowProxyDrag)(WindowRef window, Point startPt) { return unimplemented; }
OSStatus (TrackWindowProxyFromExistingDrag)(WindowRef window, Point startPt, DragRef drag, RgnHandle inDragOutlineRgn) { return unimplemented; }
OSStatus (TransitionWindow)(WindowRef inWindow, WindowTransitionEffect inEffect, WindowTransitionAction inAction, const Rect *inRect) { return unimplemented; }
OSStatus (TransitionWindowAndParent)(WindowRef inWindow, WindowRef inParentWindow, WindowTransitionEffect inEffect, WindowTransitionAction inAction, const Rect *inRect) { return unimplemented; }
OSStatus (TransitionWindowWithOptions)(WindowRef inWindow, WindowTransitionEffect inEffect, WindowTransitionAction inAction, const HIRect *inBounds, Boolean inAsync, const TransitionWindowOptions *inOptions) { return unimplemented; }
OSErr (TranslateFile)(const FSSpec *sourceDocument, const FSSpec *destinationDocument, const FileTranslationSpec *howToTranslate) { return unimplemented; }
OSErr (TranslateScrap)(GetScrapDataUPP sourceDataGetter, void *sourceDataGetterRefCon, ScrapType destinationFormat, Handle destinationData, short progressDialogID) { return unimplemented; }
OSStatus (TruncateThemeText)(CFMutableStringRef inString, ThemeFontID inFontID, ThemeDrawState inState, SInt16 inPixelWidthLimit, TruncCode inTruncWhere, Boolean *outTruncated) { return unimplemented; }
void (TypeSelectClear)(TypeSelectRecord *tsr) { HIToolboxPlaceholder(__func__); }
short (TypeSelectCompare)(const TypeSelectRecord *tsr, ScriptCode testStringScript, StringPtr testStringPtr) { HIToolboxPlaceholder(__func__); }
short (TypeSelectFindItem)(const TypeSelectRecord *tsr, short listSize, TSCode selectMode, IndexToStringUPP getStringProc, void *yourDataPtr) { HIToolboxPlaceholder(__func__); }
Boolean (TypeSelectNewKey)(const EventRecord *theEvent, TypeSelectRecord *tsr) { HIToolboxPlaceholder(__func__); }
OSStatus (UnloadScrap)(void) { return unimplemented; }
OSStatus (UnregisterAppearanceClient)(void) { return unimplemented; }
OSStatus (UnregisterToolboxObjectClass)(ToolboxObjectClassRef inClassRef) { return unimplemented; }
OSStatus (UpdateCollapsedWindowDockTile)(WindowRef inWindow) { return unimplemented; }
void (UpdateControls)(WindowRef inWindow, RgnHandle inUpdateRegion) { HIToolboxPlaceholder(__func__); }
OSStatus (UpdateDataBrowserItems)(ControlRef browser, DataBrowserItemID container, ItemCount numItems, const DataBrowserItemID *items, DataBrowserPropertyID preSortProperty, DataBrowserPropertyID propertyID) { return unimplemented; }
void (UpdateDialog)(DialogRef theDialog, RgnHandle updateRgn) { HIToolboxPlaceholder(__func__); }
OSErr (UpdateDragHilite)(DragRef theDrag, RgnHandle updateRgn) { return unimplemented; }
OSStatus (UpdateInvalidMenuItems)(MenuRef inMenu) { return unimplemented; }
OSStatus (UpdateStandardFontMenu)(MenuRef menu, ItemCount *outHierMenuCount) { return unimplemented; }
OSErr (UpdateTranslationProgress)(TranslationRefNum refNum, short percentDone, Boolean *canceled) { return unimplemented; }
OSErr (UseInputWindow)(TSMDocumentID idocID, Boolean useWindow) { return unimplemented; }
OSStatus (UseThemeFont)(ThemeFontID inFontID, ScriptCode inScript) { return unimplemented; }
OSStatus (ValidWindowRect)(WindowRef window, const Rect *bounds) { return unimplemented; }
OSStatus (ValidWindowRgn)(WindowRef window, RgnHandle region) { return unimplemented; }
Boolean (WaitMouseMoved)(Point initialGlobalMouse) { HIToolboxPlaceholder(__func__); }
Boolean (WaitMouseUp)(void) { HIToolboxPlaceholder(__func__); }
Boolean (WaitNextEvent)(EventMask eventMask, EventRecord *theEvent, UInt32 sleep, RgnHandle mouseRgn) { HIToolboxPlaceholder(__func__); }
OSStatus (WindowPathSelect)(WindowRef window, MenuRef menu, SInt32 *outMenuResult) { return unimplemented; }
OSErr (ZoomRects)(const Rect *fromRect, const Rect *toRect, SInt16 zoomSteps, ZoomAcceleration acceleration) { return unimplemented; }
OSErr (ZoomRegion)(RgnHandle region, Point zoomDistance, SInt16 zoomSteps, ZoomAcceleration acceleration) { return unimplemented; }
void (ZoomWindow)(WindowRef window, WindowPartCode partCode, Boolean front) { HIToolboxPlaceholder(__func__); }
OSStatus (ZoomWindowIdeal)(WindowRef inWindow, WindowPartCode inPartCode, Point *ioIdealSize) { return unimplemented; }

// Exported by the 32-bit library but declared by no header of the current SDK.
void (ActivatePalette)(void) { HIToolboxPlaceholder(__func__); }
void (AnimateEntry)(void) { HIToolboxPlaceholder(__func__); }
void (AnimatePalette)(void) { HIToolboxPlaceholder(__func__); }
void (AutoPositionWindow)(void) { HIToolboxPlaceholder(__func__); }
void (BlockUntilNextEventMatchingListInMode)(void) { HIToolboxPlaceholder(__func__); }
void (CalculateDecayedScrollDelay)(void) { HIToolboxPlaceholder(__func__); }
void (CheckWindowPosition)(void) { HIToolboxPlaceholder(__func__); }
void (ConfirmAppShowHideEvent)(void) { HIToolboxPlaceholder(__func__); }
void (ConvertPlatformEventRecordAndPost)(void) { HIToolboxPlaceholder(__func__); }
void (ConvertRawKeyToEventRecord)(void) { HIToolboxPlaceholder(__func__); }
void (CouldBeMenuKeyEvent)(void) { HIToolboxPlaceholder(__func__); }
void (CreateCGImageFromPixMapList)(void) { HIToolboxPlaceholder(__func__); }
void (CreateControlEvent)(void) { HIToolboxPlaceholder(__func__); }
void (CreateLanguageIdentifierForItl2ResID)(void) { HIToolboxPlaceholder(__func__); }
void (CreateLocaleIdentifierForItl0Itl1ResID)(void) { HIToolboxPlaceholder(__func__); }
void (CreateNibReferenceFromURLInSimulator)(void) { HIToolboxPlaceholder(__func__); }
void (CreatePortForWindow)(void) { HIToolboxPlaceholder(__func__); }
void (CreateShrinkToFitEditControl)(void) { HIToolboxPlaceholder(__func__); }
void (CreateWindowWithCGSWindow)(void) { HIToolboxPlaceholder(__func__); }
void (DisableTextService)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserCompareUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserCustomAcceptDragUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserCustomDragRgnUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserCustomDrawUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserCustomEditUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserCustomHitTestUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserCustomReceiveDragUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserCustomTrackingUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserGetHelpContentUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeDataBrowserGetSetItemDataUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeEventLoopObserverUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeEventParamPromiseUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeMenuItemDrawingWithContextUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeMenuTitleDrawingWithContextUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeNavPreviewMetadataUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposePalette)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeTXNActionNameMapperWithUserDataUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeTXNIncomingDataFilterUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeTXNInvalidationUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeTXNMouseLocationUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeTXNScrollUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DisposeThemeTabTitleDrawWithContextUPP)(void) { HIToolboxPlaceholder(__func__); }
void (Dispose_DataBrowserItemNotificationUPP)(void) { HIToolboxPlaceholder(__func__); }
void (DrawThemeText)(void) { HIToolboxPlaceholder(__func__); }
void (EnableTextService)(void) { HIToolboxPlaceholder(__func__); }
void (EraseWindowRegion)(void) { HIToolboxPlaceholder(__func__); }
void (GetApplicationEventLaunchData)(void) { HIToolboxPlaceholder(__func__); }
void (GetAuxiliaryControlRecord)(void) { HIToolboxPlaceholder(__func__); }
void (GetCarbonAccessibilityCallbacks)(void) { HIToolboxPlaceholder(__func__); }
void (GetControlSystemProperty)(void) { HIToolboxPlaceholder(__func__); }
void (GetDITLItemRectangle)(void) { HIToolboxPlaceholder(__func__); }
void (GetDataBrowserItemDataMenu)(void) { HIToolboxPlaceholder(__func__); }
void (GetDataBrowserItemDataType)(void) { HIToolboxPlaceholder(__func__); }
void (GetDragRegion)(void) { HIToolboxPlaceholder(__func__); }
void (GetEventAttributes)(void) { HIToolboxPlaceholder(__func__); }
void (GetEventHandlerFromCallRef)(void) { HIToolboxPlaceholder(__func__); }
void (GetEventPlatformEventRecord)(void) { HIToolboxPlaceholder(__func__); }
void (GetEventPriority)(void) { HIToolboxPlaceholder(__func__); }
void (GetItlResourceIDsForLocale)(void) { HIToolboxPlaceholder(__func__); }
void (GetKeyScriptState)(void) { HIToolboxPlaceholder(__func__); }
void (GetKeyStringScript)(void) { HIToolboxPlaceholder(__func__); }
void (GetKeyboardEventKeyChar)(void) { HIToolboxPlaceholder(__func__); }
void (GetKeyboardEventKeyCode)(void) { HIToolboxPlaceholder(__func__); }
void (GetKeyboardEventKeyModifiers)(void) { HIToolboxPlaceholder(__func__); }
void (GetKeyboardType)(void) { HIToolboxPlaceholder(__func__); }
void (GetMainMenuNameFromNibRef)(void) { HIToolboxPlaceholder(__func__); }
void (GetMenuBarEventTarget)(void) { HIToolboxPlaceholder(__func__); }
void (GetMenuItemBounds)(void) { HIToolboxPlaceholder(__func__); }
void (GetMenuTitleRect)(void) { HIToolboxPlaceholder(__func__); }
void (GetNativeWindowFromWindowRef)(void) { HIToolboxPlaceholder(__func__); }
void (GetNextMenu)(void) { HIToolboxPlaceholder(__func__); }
void (GetPalette)(void) { HIToolboxPlaceholder(__func__); }
void (GetPixMapList)(void) { HIToolboxPlaceholder(__func__); }
void (GetPixMapListBoundsCG)(void) { HIToolboxPlaceholder(__func__); }
void (GetPixMapListCount)(void) { HIToolboxPlaceholder(__func__); }
void (GetPreviousMenu)(void) { HIToolboxPlaceholder(__func__); }
void (GetScriptKeyString)(void) { HIToolboxPlaceholder(__func__); }
void (GetThemeFontInfo)(void) { HIToolboxPlaceholder(__func__); }
void (GetThemeTabDrawRegion)(void) { HIToolboxPlaceholder(__func__); }
void (GetThemeTabDrawRegionWithDrawInfo)(void) { HIToolboxPlaceholder(__func__); }
void (GetThemeTabPaneContentRegion)(void) { HIToolboxPlaceholder(__func__); }
void (GetThemeTabPaneDrawRegion)(void) { HIToolboxPlaceholder(__func__); }
void (GetThemeWindowTitleBaselineOffset)(void) { HIToolboxPlaceholder(__func__); }
void (GetTopLevelObjectsFromNibRef)(void) { HIToolboxPlaceholder(__func__); }
void (GetWindowGadgetDropThreshold)(void) { HIToolboxPlaceholder(__func__); }
void (GetWindowNamesFromNibRef)(void) { HIToolboxPlaceholder(__func__); }
void (GetWindowRefFromNativeWindow)(void) { HIToolboxPlaceholder(__func__); }
void (GetWindowSystemProperty)(void) { HIToolboxPlaceholder(__func__); }
void (GetWindowTransform)(void) { HIToolboxPlaceholder(__func__); }
void (HICocoaViewCreate)(void) { HIToolboxPlaceholder(__func__); }
void (HICocoaViewGetView)(void) { HIToolboxPlaceholder(__func__); }
void (HICocoaViewSetView)(void) { HIToolboxPlaceholder(__func__); }
void (HIDragGetMouse)(void) { HIToolboxPlaceholder(__func__); }
void (HIDragGetOrigin)(void) { HIToolboxPlaceholder(__func__); }
void (HIDragSetMouse)(void) { HIToolboxPlaceholder(__func__); }
void (HIDragTrack)(void) { HIToolboxPlaceholder(__func__); }
void (HIDragWaitForGesture)(void) { HIToolboxPlaceholder(__func__); }
void (HIEditUnicodeTextSetFormatter)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorGetCriticalValue)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorGetMajorTickMarkCount)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorGetStyle)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorGetTickMarkCount)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorGetTickMarkPosition)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorGetWarningValue)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorHasDarkBackground)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorSetCriticalValue)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorSetHasDarkBackground)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorSetMajorTickMarkCount)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorSetStyle)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorSetTickMarkCount)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorSetTickMarkPosition)(void) { HIToolboxPlaceholder(__func__); }
void (HILevelIndicatorSetWarningValue)(void) { HIToolboxPlaceholder(__func__); }
void (HIPerfTestDrawWindow)(void) { HIToolboxPlaceholder(__func__); }
void (HIPerfTestLiveResize)(void) { HIToolboxPlaceholder(__func__); }
void (HIPerfTestLiveScroll)(void) { HIToolboxPlaceholder(__func__); }
void (HIPerfTestMenuBarScan)(void) { HIToolboxPlaceholder(__func__); }
void (HIScrollViewGetAllowGrow)(void) { HIToolboxPlaceholder(__func__); }
void (HIScrollViewSetAllowGrow)(void) { HIToolboxPlaceholder(__func__); }
void (HITextViewChangeAttributes)(void) { HIToolboxPlaceholder(__func__); }
void (HIThemeSetTextStroke)(void) { HIToolboxPlaceholder(__func__); }
void (HIViewDrawNSImage)(void) { HIToolboxPlaceholder(__func__); }
void (HIViewGetClickThrough)(void) { HIToolboxPlaceholder(__func__); }
void (HIViewRenderInContext)(void) { HIToolboxPlaceholder(__func__); }
void (HIViewSetClickThrough)(void) { HIToolboxPlaceholder(__func__); }
void (HIWindowGetBottomBarHeight)(void) { HIToolboxPlaceholder(__func__); }
void (HIWindowSetBottomBarHeight)(void) { HIToolboxPlaceholder(__func__); }
void (HLTBEventDispatcher)(void) { HIToolboxPlaceholder(__func__); }
void (HMSetMenuItem)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonControlCreateOrderedAuxiliaryDataTypeNames)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonControlGetAuxiliaryDataTypeForTypeCode)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonControlGetAuxiliaryKeys)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonControlGetAuxiliaryValue)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonControlGetDefaultValueForAuxiliaryDataType)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonControlGetFormatForAuxiliaryDataType)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonControlIsValidAuxiliaryValueForType)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonControlPrepareAuxiliaryValuesForIB)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonControlPrepareAuxiliaryValuesForSave)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonControlRemoveAuxiliaryValue)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonControlSetAuxiliaryValue)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonHIViewGetParameterNames)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonHIViewGetParameterValue)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonHIViewPrepareParameterValuesForIB)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonHIViewRemoveParameterValue)(void) { HIToolboxPlaceholder(__func__); }
void (IBCarbonHIViewSetParameterValue)(void) { HIToolboxPlaceholder(__func__); }
void (IBCreateStringFromOSType)(void) { HIToolboxPlaceholder(__func__); }
void (IBOSTypeFromString)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeArray)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeBoolean)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeChar)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeDictionary)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeDouble)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeFloat)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeInt)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeLong)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeOSType)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeObject)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeShort)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeString)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeUnsignedChar)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeUnsignedInt)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeUnsignedLong)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCodeUnsignedShort)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderCreate)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderDelete)(void) { HIToolboxPlaceholder(__func__); }
void (IBXCoderGetCoding)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderContext)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderCreate)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderDecodeBoolean)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderDecodeDouble)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderDecodeFloat)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderDecodeInt)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderDecodeLong)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderDecodeOSType)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderDecodeObject)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderDecodeShort)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderDecodeString)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderDecodeUnsignedInt)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderDecodeUnsignedShort)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderDelete)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderIsRunningInSimulator)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderLoad)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderLoadFromData)(void) { HIToolboxPlaceholder(__func__); }
void (IBXDecoderSetIsRunningInSimulator)(void) { HIToolboxPlaceholder(__func__); }
void (INIT_ScriptHL)(void) { HIToolboxPlaceholder(__func__); }
void (InstallEventLoopTimerInMode)(void) { HIToolboxPlaceholder(__func__); }
void (InstallIdleTimer)(void) { HIToolboxPlaceholder(__func__); }
void (IntlCountResources)(void) { HIToolboxPlaceholder(__func__); }
void (IntlGetIndexedResInfo)(void) { HIToolboxPlaceholder(__func__); }
void (IntlGetScriptCustomResourceID)(void) { HIToolboxPlaceholder(__func__); }
void (IntlGetValue)(void) { HIToolboxPlaceholder(__func__); }
void (IntlIsCustom)(void) { HIToolboxPlaceholder(__func__); }
void (IntlResourceIDToScriptCode)(void) { HIToolboxPlaceholder(__func__); }
void (IntlSetValue)(void) { HIToolboxPlaceholder(__func__); }
void (InvalidateMenuBarFilter)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserCompareUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserCustomAcceptDragUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserCustomDragRgnUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserCustomDrawUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserCustomEditUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserCustomHitTestUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserCustomReceiveDragUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserCustomTrackingUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserGetHelpContentUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeDataBrowserGetSetItemDataUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeEventLoopObserverUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeEventParamPromiseUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeMenuItemDrawingWithContextUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeMenuTitleDrawingWithContextUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeNavPreviewMetadataUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeTXNActionNameMapperWithUserDataUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeTXNIncomingDataFilterUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeTXNInvalidationUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeTXNMouseLocationUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeTXNScrollUPP)(void) { HIToolboxPlaceholder(__func__); }
void (InvokeThemeTabTitleDrawWithContextUPP)(void) { HIToolboxPlaceholder(__func__); }
void (Invoke_DataBrowserItemNotificationUPP)(void) { HIToolboxPlaceholder(__func__); }
void (IsCurrentTSMDocumentUnicode)(void) { HIToolboxPlaceholder(__func__); }
void (IsEventInInstantMouser)(void) { HIToolboxPlaceholder(__func__); }
void (IsPortOnscreen)(void) { HIToolboxPlaceholder(__func__); }
void (IsSystemMenu)(void) { HIToolboxPlaceholder(__func__); }
void (IsTextServiceEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (KLCreateKCAPDataForKbdType)(void) { HIToolboxPlaceholder(__func__); }
void (KLGetCurrentKCHRitlk)(void) { HIToolboxPlaceholder(__func__); }
void (KLSetCurrentKCHRitlk)(void) { HIToolboxPlaceholder(__func__); }
void (KeyEventMatchesMenuItem)(void) { HIToolboxPlaceholder(__func__); }
void (KeyEventMatchesUniCharAndModifiers)(void) { HIToolboxPlaceholder(__func__); }
void (KeyEventSetDerivedData)(void) { HIToolboxPlaceholder(__func__); }
void (KeyTranslateWithKeyboardType)(void) { HIToolboxPlaceholder(__func__); }
void (LMGetCurFMInput)(void) { HIToolboxPlaceholder(__func__); }
void (LMSetCurFMInput)(void) { HIToolboxPlaceholder(__func__); }
void (LNGGetDefaultLanguage)(void) { HIToolboxPlaceholder(__func__); }
void (LNGGetProcessLanguage)(void) { HIToolboxPlaceholder(__func__); }
void (LNGGetProcessRegion)(void) { HIToolboxPlaceholder(__func__); }
void (LNGGetProcessScript)(void) { HIToolboxPlaceholder(__func__); }
void (LNGGetViewsScript)(void) { HIToolboxPlaceholder(__func__); }
void (LNGLanguageToScript)(void) { HIToolboxPlaceholder(__func__); }
void (LNGRegionToLanguage)(void) { HIToolboxPlaceholder(__func__); }
void (LNGRegionToScript)(void) { HIToolboxPlaceholder(__func__); }
void (LaunchAppleCharacterPalette)(void) { HIToolboxPlaceholder(__func__); }
void (NSetPalette)(void) { HIToolboxPlaceholder(__func__); }
void (NavCopyPreviewMetadata)(void) { HIToolboxPlaceholder(__func__); }
void (NavCreatePreviewMDReference)(void) { HIToolboxPlaceholder(__func__); }
void (NavDisposePreviewMDReference)(void) { HIToolboxPlaceholder(__func__); }
void (NewDataBrowserCompareUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewDataBrowserCustomAcceptDragUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewDataBrowserCustomDragRgnUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewDataBrowserCustomDrawUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewDataBrowserCustomEditUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewDataBrowserCustomHitTestUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewDataBrowserCustomReceiveDragUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewDataBrowserCustomTrackingUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewDataBrowserGetHelpContentUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewDataBrowserGetSetItemDataUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewEventLoopObserverUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewEventParamPromiseUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewMenuItemDrawingWithContextUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewMenuTitleDrawingWithContextUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewNavPreviewMetadataUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewTXNActionNameMapperWithUserDataUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewTXNIncomingDataFilterUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewTXNInvalidationUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewTXNMouseLocationUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewTXNScrollUPP)(void) { HIToolboxPlaceholder(__func__); }
void (NewThemeTabTitleDrawWithContextUPP)(void) { HIToolboxPlaceholder(__func__); }
void (New_DataBrowserItemNotificationUPP)(void) { HIToolboxPlaceholder(__func__); }
void (OpenThemeResFile)(void) { HIToolboxPlaceholder(__func__); }
void (OpenThemeResFileMapped)(void) { HIToolboxPlaceholder(__func__); }
void (PostEventToQueueInternal)(void) { HIToolboxPlaceholder(__func__); }
void (PostFakeMenuSelectionEvent)(void) { HIToolboxPlaceholder(__func__); }
void (ProcessInputSourceSwitchEventCandidate)(void) { HIToolboxPlaceholder(__func__); }
void (ProcessInputSourceSwitchKeySequenceCandidate)(void) { HIToolboxPlaceholder(__func__); }
void (RebuildKeybdMenu)(void) { HIToolboxPlaceholder(__func__); }
void (RegisterSystemControlDefinition)(void) { HIToolboxPlaceholder(__func__); }
void (RegisterToolboxListener)(void) { HIToolboxPlaceholder(__func__); }
void (RegisterUndoEventForHIObject)(void) { HIToolboxPlaceholder(__func__); }
void (RejectAppShowHideEvent)(void) { HIToolboxPlaceholder(__func__); }
void (RemoveMenuItemSystemProperty)(void) { HIToolboxPlaceholder(__func__); }
void (SMInitializeGestaltValues)(void) { HIToolboxPlaceholder(__func__); }
void (SetCocoaAccessibilityCallbacks)(void) { HIToolboxPlaceholder(__func__); }
void (SetControlSystemProperty)(void) { HIToolboxPlaceholder(__func__); }
void (SetDataBrowserItemDataMenu)(void) { HIToolboxPlaceholder(__func__); }
void (SetDialogItemRectangle)(void) { HIToolboxPlaceholder(__func__); }
void (SetDragRegion)(void) { HIToolboxPlaceholder(__func__); }
void (SetDragTrashIcon)(void) { HIToolboxPlaceholder(__func__); }
void (SetDragTrashLabel)(void) { HIToolboxPlaceholder(__func__); }
void (SetEventHandlerUserData)(void) { HIToolboxPlaceholder(__func__); }
void (SetHighlightColor)(void) { HIToolboxPlaceholder(__func__); }
void (SetKeyScriptState)(void) { HIToolboxPlaceholder(__func__); }
void (SetKeyboardEventKeyChar)(void) { HIToolboxPlaceholder(__func__); }
void (SetKeyboardEventKeyCode)(void) { HIToolboxPlaceholder(__func__); }
void (SetKeyboardEventKeyModifiers)(void) { HIToolboxPlaceholder(__func__); }
void (SetMenuItemSystemProperty)(void) { HIToolboxPlaceholder(__func__); }
void (SetNextMenu)(void) { HIToolboxPlaceholder(__func__); }
void (SetPalette)(void) { HIToolboxPlaceholder(__func__); }
void (SetSystemAppMenuSectionAllowed)(void) { HIToolboxPlaceholder(__func__); }
void (SetThemeBackgroundForWindow)(void) { HIToolboxPlaceholder(__func__); }
void (SetThemeCursorWithOptions)(void) { HIToolboxPlaceholder(__func__); }
void (SetWindowTransform)(void) { HIToolboxPlaceholder(__func__); }
void (SyncWindowToCGSWindow)(void) { HIToolboxPlaceholder(__func__); }
void (SynchronizeAppTSMContextWithPrefs)(void) { HIToolboxPlaceholder(__func__); }
void (TBStringCreateWithBytes)(void) { HIToolboxPlaceholder(__func__); }
void (TEShowHideCaret)(void) { HIToolboxPlaceholder(__func__); }
void (TISCreateCompressedInfoStringForInputSource)(void) { HIToolboxPlaceholder(__func__); }
void (TISGetAppleKeyLayoutCount)(void) { HIToolboxPlaceholder(__func__); }
void (TISGetAppleKeyLayoutIndexForKeyLayoutName)(void) { HIToolboxPlaceholder(__func__); }
void (TISGetAppleKeyLayoutIndexForNumericID)(void) { HIToolboxPlaceholder(__func__); }
void (TISGetAppleKeyLayoutKLPropertyAtIndex)(void) { HIToolboxPlaceholder(__func__); }
void (TISInputMethodDataFileReaderCreateBasicProperties)(void) { HIToolboxPlaceholder(__func__); }
void (TISInputMethodDataFileReaderCreatePropertyListAndWordList)(void) { HIToolboxPlaceholder(__func__); }
void (TISWriteKeyLayoutCollection)(void) { HIToolboxPlaceholder(__func__); }
void (TSMCanChangeInputSourceEnabledState)(void) { HIToolboxPlaceholder(__func__); }
void (TSMCopyDynamicInputModes)(void) { HIToolboxPlaceholder(__func__); }
void (TSMCopyTextInputGlobalProperty)(void) { HIToolboxPlaceholder(__func__); }
void (TSMCreateInputSourceForKeyboardLayoutRef)(void) { HIToolboxPlaceholder(__func__); }
void (TSMCreateInputSourceRefForIndex)(void) { HIToolboxPlaceholder(__func__); }
void (TSMCurrentAsciiCapableInputSourceRefCreate)(void) { HIToolboxPlaceholder(__func__); }
void (TSMCurrentKeyboardInputSourceRefCreate)(void) { HIToolboxPlaceholder(__func__); }
void (TSMDefaultAsciiCapableKeyboardLayoutCopy)(void) { HIToolboxPlaceholder(__func__); }
void (TSMDeselectInputSource)(void) { HIToolboxPlaceholder(__func__); }
void (TSMDisableInputSource)(void) { HIToolboxPlaceholder(__func__); }
void (TSMEnableInputSource)(void) { HIToolboxPlaceholder(__func__); }
void (TSMGetComponentForBundle)(void) { HIToolboxPlaceholder(__func__); }
void (TSMGetDeadKeyState)(void) { HIToolboxPlaceholder(__func__); }
void (TSMGetDefaultAsciiCapableKeyboardLayout)(void) { HIToolboxPlaceholder(__func__); }
void (TSMGetInputSourceCount)(void) { HIToolboxPlaceholder(__func__); }
void (TSMGetInputSourceCountWithFilteredAdditions)(void) { HIToolboxPlaceholder(__func__); }
void (TSMGetInputSourceProperty)(void) { HIToolboxPlaceholder(__func__); }
void (TSMGetInputSourcePropertyWithSetter)(void) { HIToolboxPlaceholder(__func__); }
void (TSMGetKeyboardLayoutOverride)(void) { HIToolboxPlaceholder(__func__); }
void (TSMInputSourceGetTypeID)(void) { HIToolboxPlaceholder(__func__); }
void (TSMIsEventInsideWindowInlineRegion)(void) { HIToolboxPlaceholder(__func__); }
void (TSMIsInkWithMouseEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (TSMIsInputSourceAccessUnrestricted)(void) { HIToolboxPlaceholder(__func__); }
void (TSMIsInputSourceAsciiCapable)(void) { HIToolboxPlaceholder(__func__); }
void (TSMKeyTranslate)(void) { HIToolboxPlaceholder(__func__); }
void (TSMKeyTranslateWithInputSource)(void) { HIToolboxPlaceholder(__func__); }
void (TSMPreviousKeyboardInputSourceRefCreate)(void) { HIToolboxPlaceholder(__func__); }
void (TSMProcessInkEvent)(void) { HIToolboxPlaceholder(__func__); }
void (TSMProcessMouseEvent)(void) { HIToolboxPlaceholder(__func__); }
void (TSMProcessRawKeyCode)(void) { HIToolboxPlaceholder(__func__); }
void (TSMProcessRawKeyEvent)(void) { HIToolboxPlaceholder(__func__); }
void (TSMProcessTabletEvent)(void) { HIToolboxPlaceholder(__func__); }
void (TSMRegisterDynamicInputModes)(void) { HIToolboxPlaceholder(__func__); }
void (TSMRegisterTextServiceInstall)(void) { HIToolboxPlaceholder(__func__); }
void (TSMResetDeadKeyStateFromEvent)(void) { HIToolboxPlaceholder(__func__); }
void (TSMSelectInputSource)(void) { HIToolboxPlaceholder(__func__); }
void (TSMSetCurrentAsciiCapableInputSource)(void) { HIToolboxPlaceholder(__func__); }
void (TSMSetDeadKeyState)(void) { HIToolboxPlaceholder(__func__); }
void (TSMSetDefaultAsciiCapableKeyboardLayout)(void) { HIToolboxPlaceholder(__func__); }
void (TSMSetInkWithMouseEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (TSMSetKeyboardLayoutOverride)(void) { HIToolboxPlaceholder(__func__); }
void (TSMSetTextInputGlobalProperty)(void) { HIToolboxPlaceholder(__func__); }
void (TSMShouldTextInputMenuBeDisplayed)(void) { HIToolboxPlaceholder(__func__); }
void (TSMUnrestrictInputSourceAccess)(void) { HIToolboxPlaceholder(__func__); }
void (TSMUpgradePrefBundleIDsToLeopard)(void) { HIToolboxPlaceholder(__func__); }
void (TSMUpgradeScriptMgrPrefsToInputSourcePrefs)(void) { HIToolboxPlaceholder(__func__); }
void (TXNBeginPrinting)(void) { HIToolboxPlaceholder(__func__); }
void (TXNBindObjectToWindowRef)(void) { HIToolboxPlaceholder(__func__); }
void (TXNCountLinesToPrint)(void) { HIToolboxPlaceholder(__func__); }
void (TXNDrawInRectangle)(void) { HIToolboxPlaceholder(__func__); }
void (TXNEmptyUndoStack)(void) { HIToolboxPlaceholder(__func__); }
void (TXNEndPrinting)(void) { HIToolboxPlaceholder(__func__); }
void (TXNGetAllLineMetrics)(void) { HIToolboxPlaceholder(__func__); }
void (TXNGetDataFilter)(void) { HIToolboxPlaceholder(__func__); }
void (TXNGetReferencedData)(void) { HIToolboxPlaceholder(__func__); }
void (TXNGetTSMDocumentID)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLActivate)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLClear)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLClick)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLCopy)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLCut)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLDetachTXNObject)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLDraw)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLFocus)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLGetAttachedWindow)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLGetSelection)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLIdle)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLPaste)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLRedo)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLScroll)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLSelectAll)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLSetBackground)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLSetData)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLSetSelection)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLSetTypeAttributes)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLShowSelection)(void) { HIToolboxPlaceholder(__func__); }
void (TXNLLUndo)(void) { HIToolboxPlaceholder(__func__); }
void (TXNPrintPage)(void) { HIToolboxPlaceholder(__func__); }
void (TXNRedraw)(void) { HIToolboxPlaceholder(__func__); }
void (TXNRegisterInvalidationProc)(void) { HIToolboxPlaceholder(__func__); }
void (TXNRegisterMouseLocationProc)(void) { HIToolboxPlaceholder(__func__); }
void (TXNRegisterScrollProc)(void) { HIToolboxPlaceholder(__func__); }
void (TXNSetDataFilter)(void) { HIToolboxPlaceholder(__func__); }
void (TXNSetHITextViewAdminMode)(void) { HIToolboxPlaceholder(__func__); }
void (TXNSetMouseLocation)(void) { HIToolboxPlaceholder(__func__); }
void (TXNTextBox)(void) { HIToolboxPlaceholder(__func__); }
void (TXNUnbindObject)(void) { HIToolboxPlaceholder(__func__); }
void (TestWindowLiveResizePerformance)(void) { HIToolboxPlaceholder(__func__); }
void (TransitionWindowAndParentCallback)(void) { HIToolboxPlaceholder(__func__); }
void (UnregisterToolboxListener)(void) { HIToolboxPlaceholder(__func__); }
void (UpdatePrefsFromJaguar)(void) { HIToolboxPlaceholder(__func__); }
void (WhatPal)(void) { HIToolboxPlaceholder(__func__); }
void (ZoomRectsAsync)(void) { HIToolboxPlaceholder(__func__); }
void (ZoomRegionAsync)(void) { HIToolboxPlaceholder(__func__); }
void (_AcquireNextEvent)(void) { HIToolboxPlaceholder(__func__); }
void (_BeginAppModalState)(void) { HIToolboxPlaceholder(__func__); }
void (_CancelMenuTracking)(void) { HIToolboxPlaceholder(__func__); }
void (_CancelMenuTracking2)(void) { HIToolboxPlaceholder(__func__); }
void (_CancelMouseCapture)(void) { HIToolboxPlaceholder(__func__); }
void (_ChangeEventLoopTimerAttributes)(void) { HIToolboxPlaceholder(__func__); }
void (_CheckForMenuCancelEvent)(void) { HIToolboxPlaceholder(__func__); }
void (_ClassicCDEFAdapterRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_CloseDrawer)(void) { HIToolboxPlaceholder(__func__); }
void (_CloseDrawer2)(void) { HIToolboxPlaceholder(__func__); }
void (_CloseMenu)(void) { HIToolboxPlaceholder(__func__); }
void (_ContextualMenuInsertItems)(void) { HIToolboxPlaceholder(__func__); }
void (_ContextualMenuReleaseItems)(void) { HIToolboxPlaceholder(__func__); }
void (_CopyControlAggregateClipRegion)(void) { HIToolboxPlaceholder(__func__); }
void (_CopyControlClipRegion)(void) { HIToolboxPlaceholder(__func__); }
void (_CreateApplicationFromNib)(void) { HIToolboxPlaceholder(__func__); }
void (_CreateFlattenedInputSource)(void) { HIToolboxPlaceholder(__func__); }
void (_CreateInputModeArrayForInputMethodInUIOrder)(void) { HIToolboxPlaceholder(__func__); }
void (_CreateNibReferenceFromBundle)(void) { HIToolboxPlaceholder(__func__); }
void (_CreatePrivateDialogRefAndBindToWindowRef)(void) { HIToolboxPlaceholder(__func__); }
void (_CreateUnflattenedInputSource)(void) { HIToolboxPlaceholder(__func__); }
void (_CreateViewFromNib)(void) { HIToolboxPlaceholder(__func__); }
void (_DebugFlushThemeTextCache)(void) { HIToolboxPlaceholder(__func__); }
void (_DetachSheetWindow)(void) { HIToolboxPlaceholder(__func__); }
void (_EndAppModalState)(void) { HIToolboxPlaceholder(__func__); }
void (_EventQueueGetEventLimit)(void) { HIToolboxPlaceholder(__func__); }
void (_EventQueueSetEventLimit)(void) { HIToolboxPlaceholder(__func__); }
void (_FindMenuUnderMouse)(void) { HIToolboxPlaceholder(__func__); }
void (_FirstEventTime)(void) { HIToolboxPlaceholder(__func__); }
void (_FlattenMenuItems)(void) { HIToolboxPlaceholder(__func__); }
void (_FlattenMenuItems2)(void) { HIToolboxPlaceholder(__func__); }
void (_GestaltKeyboardTypeSelector)(void) { HIToolboxPlaceholder(__func__); }
void (_GetActiveSystemUIMode)(void) { HIToolboxPlaceholder(__func__); }
void (_GetAllEventsOfClass)(void) { HIToolboxPlaceholder(__func__); }
void (_GetControlClickThrough)(void) { HIToolboxPlaceholder(__func__); }
void (_GetCurrentMenuContext)(void) { HIToolboxPlaceholder(__func__); }
void (_GetDefaultMenuFont)(void) { HIToolboxPlaceholder(__func__); }
void (_GetDefaultMenuWindowLevel)(void) { HIToolboxPlaceholder(__func__); }
void (_GetDrawerCurrentEdge)(void) { HIToolboxPlaceholder(__func__); }
void (_GetDrawerOffsets)(void) { HIToolboxPlaceholder(__func__); }
void (_GetDrawerParent)(void) { HIToolboxPlaceholder(__func__); }
void (_GetDrawerParentWindow)(void) { HIToolboxPlaceholder(__func__); }
void (_GetDrawerPreferredEdge)(void) { HIToolboxPlaceholder(__func__); }
void (_GetEventPlatformEventRecord)(void) { HIToolboxPlaceholder(__func__); }
void (_GetMenuCallout)(void) { HIToolboxPlaceholder(__func__); }
void (_GetMenuItemIconSize)(void) { HIToolboxPlaceholder(__func__); }
void (_GetMenuMinimumWidth)(void) { HIToolboxPlaceholder(__func__); }
void (_GetMenuTitleBounds)(void) { HIToolboxPlaceholder(__func__); }
void (_GetMenuWindowLevel)(void) { HIToolboxPlaceholder(__func__); }
void (_GetMouseCoalescingState)(void) { HIToolboxPlaceholder(__func__); }
void (_GetMouseCoalescingStateWithPenButtons)(void) { HIToolboxPlaceholder(__func__); }
void (_GetOpenMenuDirection)(void) { HIToolboxPlaceholder(__func__); }
void (_GetRunLoopFromEventLoop)(void) { HIToolboxPlaceholder(__func__); }
void (_GetSymbolicHotKeyValue)(void) { HIToolboxPlaceholder(__func__); }
void (_GetSymbolicHotKeyValue2)(void) { HIToolboxPlaceholder(__func__); }
void (_GetThemeTextColorForThemeBrush)(void) { HIToolboxPlaceholder(__func__); }
void (_GetUnflattenedMenuTag)(void) { HIToolboxPlaceholder(__func__); }
void (_GetWindowCGContext)(void) { HIToolboxPlaceholder(__func__); }
void (_GetWindowCGOrderingEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_GetWindowReshapingEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_GetWindowResizeLimits)(void) { HIToolboxPlaceholder(__func__); }
void (_GetWindowShadow)(void) { HIToolboxPlaceholder(__func__); }
void (_GetWindowThemeBrush)(void) { HIToolboxPlaceholder(__func__); }
void (_GetWindowZOrderingEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_HIAccessibleObjectCreateWithHIObjectAndIdentifier)(void) { HIToolboxPlaceholder(__func__); }
void (_HIAccessibleObjectGetHIObject)(void) { HIToolboxPlaceholder(__func__); }
void (_HIAccessibleObjectGetIdentifier)(void) { HIToolboxPlaceholder(__func__); }
void (_HIAccessibleObjectGetTypeID)(void) { HIToolboxPlaceholder(__func__); }
void (_HIApplicationPopFocus)(void) { HIToolboxPlaceholder(__func__); }
void (_HIApplicationPushFocus)(void) { HIToolboxPlaceholder(__func__); }
void (_HIApplicationRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIAskSaveChangesRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIBevelButtonRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIChasingArrowsRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HICheckBoxRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIClockViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HICocoaViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIComboBoxRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIDataBrowserRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIDisclosureButtonRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIDisclosureTriangleRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIGroupBoxRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIIconViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIImageViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIImageWellRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HILevelIndicatorRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HILittleArrowsRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuBarFrameViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuBarViewCreate)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuBarViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuCopyItemViewClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuCopyParents)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuGetItemIndent)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuGetItemView)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuGetMenuBarHeight)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuHasSubmenus)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuItemViewCancelMenuTracking)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuItemViewIsContainedInMenu)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuPerformKeyboardNavigation)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuSetItemIndent)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuSetItemViewClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIMenuViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HINewWindowFromNibRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HINumericTextFilterRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIObjectClearWeakRef)(void) { HIToolboxPlaceholder(__func__); }
void (_HIObjectOverrideAccessibilityContainment)(void) { HIToolboxPlaceholder(__func__); }
void (_HIObjectSetAutomaticAccessibilityAttributes)(void) { HIToolboxPlaceholder(__func__); }
void (_HIObjectStoreWeakRef)(void) { HIToolboxPlaceholder(__func__); }
void (_HIOpenReopenNewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIPictureViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIPlacardViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIPopupArrowRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIPopupButtonRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIProgressBarRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIPushButtonRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIQuitWithReviewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIRadioButtonRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIRadioGroupRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIRawObjectRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIRelevanceBarRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIRepositionWindowRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIRoundButtonRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIScrollBarRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIScrollViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HISearchFieldRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HISegmentViewGetIsInset)(void) { HIToolboxPlaceholder(__func__); }
void (_HISegmentViewGetSegmentEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_HISegmentViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HISegmentViewSetIsInset)(void) { HIToolboxPlaceholder(__func__); }
void (_HISegmentViewSetSegmentEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_HISegmentViewSetSegments)(void) { HIToolboxPlaceholder(__func__); }
void (_HISidebarViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HISliderRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HISplitViewCreate)(void) { HIToolboxPlaceholder(__func__); }
void (_HISplitViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HISplitViewTwoRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIStandardMenuViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIStaticTextViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIStdAppDelegateRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIStdAppHandlerRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIStdEventLoopRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIStdWindowDelegateRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HITabbedViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HITextChangeModifiesWindowRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HITextFieldRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HITextFilterRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HITextLengthFilterRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HITextViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeCreateImage)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeDrawAppleMenuTitle)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeDrawSegment)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeDrawSelectionMarquee)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeDrawTitleBarWidgetInRect)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeDrawWell)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeGetChasingArrowDimensions)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeGetMenuBarLogoRect)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeGetMenuCalloutDimensions)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeGetWindowGrowSides)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeGetWindowTitleBaselineOffset)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeRefreshPreferences)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeSetColor)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeSetDrawingCallback)(void) { HIToolboxPlaceholder(__func__); }
void (_HIThemeSetTextColor)(void) { HIToolboxPlaceholder(__func__); }
void (_HIToolbarItemRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIToolbarSetItemsWithIdentifiers)(void) { HIToolboxPlaceholder(__func__); }
void (_HIToolbarViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIToolbarViewSetUseWindowColor)(void) { HIToolboxPlaceholder(__func__); }
void (_HITypeRegister)(void) { HIToolboxPlaceholder(__func__); }
void (_HITypeUnregister)(void) { HIToolboxPlaceholder(__func__); }
void (_HIUntitledWindowRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIUserPaneRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewAdvanceFocusFollowingView)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewChangeTrackingArea)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewCopyDecodedImageContent)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewCopyEncodedImageContent)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewCopyIconFromContent)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewCopyImageContent)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewCopyImageFromContent)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewCopySubViews)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewCopyVisibleShape)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewCreateOffscreenImage)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewDisposeTrackingArea)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewGetAlertIconBounds)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewGetTrackingAreaID)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewInvalidateRectBehind)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewIsCompositingEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewNewTrackingArea)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewNotifySetFocusPart)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewPlotAlertIcon)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewPlotIcon)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewReleaseImageContent)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewRetainImageContent)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewScrollRectWithOptions)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewSetBoundsSize)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewSetCompositingEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewSetImageContent)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewSetNeedsDisplayInRect)(void) { HIToolboxPlaceholder(__func__); }
void (_HIViewWindowWrapperDefRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIVisualSeparatorRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIWindowAdjustSheetEffect)(void) { HIToolboxPlaceholder(__func__); }
void (_HIWindowAutoReleasesFocus)(void) { HIToolboxPlaceholder(__func__); }
void (_HIWindowFromCommand)(void) { HIToolboxPlaceholder(__func__); }
void (_HIWindowGetContentBorderThickness)(void) { HIToolboxPlaceholder(__func__); }
void (_HIWindowGetNeedsQDPrepWhenDrawingViews)(void) { HIToolboxPlaceholder(__func__); }
void (_HIWindowGetToolbarItemView)(void) { HIToolboxPlaceholder(__func__); }
void (_HIWindowHeaderViewRegisterClass)(void) { HIToolboxPlaceholder(__func__); }
void (_HIWindowPrepareForVisibility)(void) { HIToolboxPlaceholder(__func__); }
void (_HIWindowSetAutoReleaseFocus)(void) { HIToolboxPlaceholder(__func__); }
void (_HIWindowSetContentBorderThickness)(void) { HIToolboxPlaceholder(__func__); }
void (_HIWindowSetFlushTimeout)(void) { HIToolboxPlaceholder(__func__); }
void (_HIWindowSetNeedsQDPrepWhenDrawingViews)(void) { HIToolboxPlaceholder(__func__); }
void (_HLTBAddEventSourceToMode)(void) { HIToolboxPlaceholder(__func__); }
void (_HLTBRemoveEventSourceFromMode)(void) { HIToolboxPlaceholder(__func__); }
void (_HandleHelpSymbolicHotKey)(void) { HIToolboxPlaceholder(__func__); }
void (_HandleMenuSelection)(void) { HIToolboxPlaceholder(__func__); }
void (_HandlePopUpMenuSelection)(void) { HIToolboxPlaceholder(__func__); }
void (_HandlePopUpMenuSelection2)(void) { HIToolboxPlaceholder(__func__); }
void (_HandlePopUpMenuSelection3)(void) { HIToolboxPlaceholder(__func__); }
void (_HandlePopUpMenuSelection4)(void) { HIToolboxPlaceholder(__func__); }
void (_HandlePopUpMenuSelection5)(void) { HIToolboxPlaceholder(__func__); }
void (_HandlePopUpMenuSelection6)(void) { HIToolboxPlaceholder(__func__); }
void (_HandlePopUpMenuSelection7)(void) { HIToolboxPlaceholder(__func__); }
void (_HiliteMenuTitle)(void) { HIToolboxPlaceholder(__func__); }
void (_InitHLTB)(void) { HIToolboxPlaceholder(__func__); }
void (_InstallEventLoopObserver)(void) { HIToolboxPlaceholder(__func__); }
void (_InstallReceiveHandlerUsingRefCon)(void) { HIToolboxPlaceholder(__func__); }
void (_InstallTrackingHandlerUsingRefCon)(void) { HIToolboxPlaceholder(__func__); }
void (_InvalidateAllEnabledInputSourceState)(void) { HIToolboxPlaceholder(__func__); }
void (_IsFullTabbingEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_IsMenuAlreadyPopulated)(void) { HIToolboxPlaceholder(__func__); }
void (_IsSymbolicHotKeyEvent)(void) { HIToolboxPlaceholder(__func__); }
void (_IsValidThemeBrush)(void) { HIToolboxPlaceholder(__func__); }
void (_LoadPerformanceMenu)(void) { HIToolboxPlaceholder(__func__); }
void (_MenuIterCount)(void) { HIToolboxPlaceholder(__func__); }
void (_MenuIterCreate)(void) { HIToolboxPlaceholder(__func__); }
void (_MenuIterCurrent)(void) { HIToolboxPlaceholder(__func__); }
void (_MenuIterFirst)(void) { HIToolboxPlaceholder(__func__); }
void (_MenuIterNext)(void) { HIToolboxPlaceholder(__func__); }
void (_MenuIterRelease)(void) { HIToolboxPlaceholder(__func__); }
void (_NotifyEventLoopObservers)(void) { HIToolboxPlaceholder(__func__); }
void (_OpenAndSelectSubmenu)(void) { HIToolboxPlaceholder(__func__); }
void (_OpenDrawer)(void) { HIToolboxPlaceholder(__func__); }
void (_OpenDrawer2)(void) { HIToolboxPlaceholder(__func__); }
void (_OpenMenu)(void) { HIToolboxPlaceholder(__func__); }
void (_OpenMenuWithOptions)(void) { HIToolboxPlaceholder(__func__); }
void (_OpenSubmenu)(void) { HIToolboxPlaceholder(__func__); }
void (_OpenSubmenuFromItem)(void) { HIToolboxPlaceholder(__func__); }
void (_PushMouseCoalescingState)(void) { HIToolboxPlaceholder(__func__); }
void (_PushMouseCoalescingStateWithPenButtons)(void) { HIToolboxPlaceholder(__func__); }
void (_QuitAppModalLoop)(void) { HIToolboxPlaceholder(__func__); }
void (_RegisterSharedDockClientWithRunLoop)(void) { HIToolboxPlaceholder(__func__); }
void (_RegisterStandardEventClasses)(void) { HIToolboxPlaceholder(__func__); }
void (_ReleaseMouseCapture)(void) { HIToolboxPlaceholder(__func__); }
void (_RemoveEventLoopObserver)(void) { HIToolboxPlaceholder(__func__); }
void (_RemoveMouseCoalescingState)(void) { HIToolboxPlaceholder(__func__); }
void (_RemoveReceiveHandlerUsingRefCon)(void) { HIToolboxPlaceholder(__func__); }
void (_RemoveTrackingHandlerUsingRefCon)(void) { HIToolboxPlaceholder(__func__); }
void (_RunAppModalLoop)(void) { HIToolboxPlaceholder(__func__); }
void (_SetAppleMenuEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_SetAppleMenuInstallerMode)(void) { HIToolboxPlaceholder(__func__); }
void (_SetControlClickThrough)(void) { HIToolboxPlaceholder(__func__); }
void (_SetControlClipRegion)(void) { HIToolboxPlaceholder(__func__); }
void (_SetDefaultMenuFont)(void) { HIToolboxPlaceholder(__func__); }
void (_SetDefaultMenuWindowLevel)(void) { HIToolboxPlaceholder(__func__); }
void (_SetDrawerOffsets)(void) { HIToolboxPlaceholder(__func__); }
void (_SetDrawerParent)(void) { HIToolboxPlaceholder(__func__); }
void (_SetDrawerParentWindow)(void) { HIToolboxPlaceholder(__func__); }
void (_SetDrawerPreferredEdge)(void) { HIToolboxPlaceholder(__func__); }
void (_SetFullTabbingEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_SetJavaThreadHook)(void) { HIToolboxPlaceholder(__func__); }
void (_SetMenuCallout)(void) { HIToolboxPlaceholder(__func__); }
void (_SetMenuItemIconSize)(void) { HIToolboxPlaceholder(__func__); }
void (_SetMenuMinimumWidth)(void) { HIToolboxPlaceholder(__func__); }
void (_SetMenuSelection)(void) { HIToolboxPlaceholder(__func__); }
void (_SetMenuTrackingShouldReraiseNSExceptions)(void) { HIToolboxPlaceholder(__func__); }
void (_SetMenuWindowLevel)(void) { HIToolboxPlaceholder(__func__); }
void (_SetMouseCapture)(void) { HIToolboxPlaceholder(__func__); }
void (_SetThemeTextColorWithContext)(void) { HIToolboxPlaceholder(__func__); }
void (_SetWindowCGOrderingEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_SetWindowReshapingEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_SetWindowResizeLimits)(void) { HIToolboxPlaceholder(__func__); }
void (_SetWindowShadow)(void) { HIToolboxPlaceholder(__func__); }
void (_SetWindowZOrderingEnabled)(void) { HIToolboxPlaceholder(__func__); }
void (_SimulateMenuClosed)(void) { HIToolboxPlaceholder(__func__); }
void (_SimulateMenuOpening)(void) { HIToolboxPlaceholder(__func__); }
void (_SimulateMenuSelection)(void) { HIToolboxPlaceholder(__func__); }
void (_SyncWindowWithCGAfterMove)(void) { HIToolboxPlaceholder(__func__); }
void (_TSMCopySelectableInputSourcesInUIOrder)(void) { HIToolboxPlaceholder(__func__); }
void (_TSMParentInputMethodInputSourceForInputModeCreate)(void) { HIToolboxPlaceholder(__func__); }
void (_ToggleDrawer)(void) { HIToolboxPlaceholder(__func__); }
void (_TrackMouseLocationWithOptions)(void) { HIToolboxPlaceholder(__func__); }
void (_TrackMouseLocationWithOptions2)(void) { HIToolboxPlaceholder(__func__); }
void (_UnflattenMenuItems)(void) { HIToolboxPlaceholder(__func__); }
void (_UnresolveLinkedMenuItem)(void) { HIToolboxPlaceholder(__func__); }
void (_UpdateDataBrowserItemsNoSort)(void) { HIToolboxPlaceholder(__func__); }
void (_UseMainRunLoopForCurrentThread)(void) { HIToolboxPlaceholder(__func__); }
#endif
