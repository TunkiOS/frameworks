// Placeholder bodies for the 32-bit-only HIToolbox functions not written yet.
// Written by Scripts/hitoolbox-placeholders.py: do not edit.
// Each placeholder takes no parameters, since it reads none: under C's calling
// convention the caller pushes and pops the arguments, so a call with the
// header's arguments is unaffected. The headers declare the functions.
#if !canImport(Darwin) && _pointerBitWidth(_32)

@c(AXNotificationHIObjectNotify) public func placeholderAXNotificationHIObjectNotify() { notImplemented("AXNotificationHIObjectNotify") }
@c(AXUIElementCreateWithDataBrowserAndItemInfo) public func placeholderAXUIElementCreateWithDataBrowserAndItemInfo() { notImplemented("AXUIElementCreateWithDataBrowserAndItemInfo") }
@c(AXUIElementCreateWithHIObjectAndIdentifier) public func placeholderAXUIElementCreateWithHIObjectAndIdentifier() { notImplemented("AXUIElementCreateWithHIObjectAndIdentifier") }
@c(AXUIElementGetDataBrowserItemInfo) public func placeholderAXUIElementGetDataBrowserItemInfo() -> Int32 { unimplementedStatus }
@c(AXUIElementGetHIObject) public func placeholderAXUIElementGetHIObject() { notImplemented("AXUIElementGetHIObject") }
@c(AXUIElementGetIdentifier) public func placeholderAXUIElementGetIdentifier() { notImplemented("AXUIElementGetIdentifier") }
@c(AcquireRootMenu) public func placeholderAcquireRootMenu() { notImplemented("AcquireRootMenu") }
@c(ActivateControl) public func placeholderActivateControl() -> Int16 { Int16(unimplementedStatus) }
@c(ActivateTSMDocument) public func placeholderActivateTSMDocument() -> Int16 { Int16(unimplementedStatus) }
@c(ActivateTextService) public func placeholderActivateTextService() { notImplemented("ActivateTextService") }
@c(ActivateWindow) public func placeholderActivateWindow() -> Int32 { unimplementedStatus }
@c(ActiveNonFloatingWindow) public func placeholderActiveNonFloatingWindow() { notImplemented("ActiveNonFloatingWindow") }
@c(AddDataBrowserItems) public func placeholderAddDataBrowserItems() -> Int32 { unimplementedStatus }
@c(AddDataBrowserListViewColumn) public func placeholderAddDataBrowserListViewColumn() -> Int32 { unimplementedStatus }
@c(AddDragItemFlavor) public func placeholderAddDragItemFlavor() -> Int16 { Int16(unimplementedStatus) }
@c(AdvanceKeyboardFocus) public func placeholderAdvanceKeyboardFocus() -> Int16 { Int16(unimplementedStatus) }
@c(Alert) public func placeholderAlert() { notImplemented("Alert") }
@c(AppendDITL) public func placeholderAppendDITL() { notImplemented("AppendDITL") }
@c(AppendDialogItemList) public func placeholderAppendDialogItemList() -> Int16 { Int16(unimplementedStatus) }
@c(AppendMenu) public func placeholderAppendMenu() { notImplemented("AppendMenu") }
@c(AppendMenuItemText) public func placeholderAppendMenuItemText() -> Int32 { unimplementedStatus }
@c(AppendMenuItemTextWithCFString) public func placeholderAppendMenuItemTextWithCFString() -> Int32 { unimplementedStatus }
@c(AppendResMenu) public func placeholderAppendResMenu() { notImplemented("AppendResMenu") }
@c(ApplyThemeBackground) public func placeholderApplyThemeBackground() -> Int32 { unimplementedStatus }
@c(AreFloatingWindowsVisible) public func placeholderAreFloatingWindowsVisible() { notImplemented("AreFloatingWindowsVisible") }
@c(AutoEmbedControl) public func placeholderAutoEmbedControl() -> Int16 { Int16(unimplementedStatus) }
@c(AutoSizeDataBrowserListViewColumns) public func placeholderAutoSizeDataBrowserListViewColumns() -> Int32 { unimplementedStatus }
@c(AutoSizeDialog) public func placeholderAutoSizeDialog() -> Int16 { Int16(unimplementedStatus) }
@c(BeginAppModalStateForWindow) public func placeholderBeginAppModalStateForWindow() -> Int32 { unimplementedStatus }
@c(BeginCGContextForApplicationDockTile) public func placeholderBeginCGContextForApplicationDockTile() { notImplemented("BeginCGContextForApplicationDockTile") }
@c(BeginQDContextForApplicationDockTile) public func placeholderBeginQDContextForApplicationDockTile() { notImplemented("BeginQDContextForApplicationDockTile") }
@c(BeginThemeDragSound) public func placeholderBeginThemeDragSound() -> Int32 { unimplementedStatus }
@c(BeginUpdate) public func placeholderBeginUpdate() { notImplemented("BeginUpdate") }
@c(BeginWindowProxyDrag) public func placeholderBeginWindowProxyDrag() -> Int32 { unimplementedStatus }
@c(BringToFront) public func placeholderBringToFront() { notImplemented("BringToFront") }
@c(CalcMenuSize) public func placeholderCalcMenuSize() { notImplemented("CalcMenuSize") }
@c(CalcVis) public func placeholderCalcVis() { notImplemented("CalcVis") }
@c(CalcVisBehind) public func placeholderCalcVisBehind() { notImplemented("CalcVisBehind") }
@c(CallInScrapPromises) public func placeholderCallInScrapPromises() -> Int32 { unimplementedStatus }
@c(CanDocBeOpened) public func placeholderCanDocBeOpened() -> Int16 { Int16(unimplementedStatus) }
@c(CancelMenuTracking) public func placeholderCancelMenuTracking() -> Int32 { unimplementedStatus }
@c(CautionAlert) public func placeholderCautionAlert() { notImplemented("CautionAlert") }
@c(ChangeControlPropertyAttributes) public func placeholderChangeControlPropertyAttributes() -> Int32 { unimplementedStatus }
@c(ChangeDragBehaviors) public func placeholderChangeDragBehaviors() -> Int16 { Int16(unimplementedStatus) }
@c(ChangeMenuAttributes) public func placeholderChangeMenuAttributes() -> Int32 { unimplementedStatus }
@c(ChangeMenuItemAttributes) public func placeholderChangeMenuItemAttributes() -> Int32 { unimplementedStatus }
@c(ChangeMenuItemPropertyAttributes) public func placeholderChangeMenuItemPropertyAttributes() -> Int32 { unimplementedStatus }
@c(ChangeMouseTrackingRegion) public func placeholderChangeMouseTrackingRegion() -> Int32 { unimplementedStatus }
@c(ChangeWindowAttributes) public func placeholderChangeWindowAttributes() -> Int32 { unimplementedStatus }
@c(ChangeWindowGroupAttributes) public func placeholderChangeWindowGroupAttributes() -> Int32 { unimplementedStatus }
@c(ChangeWindowPropertyAttributes) public func placeholderChangeWindowPropertyAttributes() -> Int32 { unimplementedStatus }
@c(CheckMenuItem) public func placeholderCheckMenuItem() { notImplemented("CheckMenuItem") }
@c(CheckUpdate) public func placeholderCheckUpdate() { notImplemented("CheckUpdate") }
@c(ClearCurrentScrap) public func placeholderClearCurrentScrap() -> Int32 { unimplementedStatus }
@c(ClearKeyboardFocus) public func placeholderClearKeyboardFocus() -> Int16 { Int16(unimplementedStatus) }
@c(ClearMenuBar) public func placeholderClearMenuBar() { notImplemented("ClearMenuBar") }
@c(ClearScrap) public func placeholderClearScrap() -> Int32 { unimplementedStatus }
@c(ClipAbove) public func placeholderClipAbove() { notImplemented("ClipAbove") }
@c(ClipMouseTrackingRegion) public func placeholderClipMouseTrackingRegion() -> Int32 { unimplementedStatus }
@c(ClipWindowMouseTrackingRegions) public func placeholderClipWindowMouseTrackingRegions() -> Int32 { unimplementedStatus }
@c(CloneWindow) public func placeholderCloneWindow() -> Int32 { unimplementedStatus }
@c(CloseDataBrowserContainer) public func placeholderCloseDataBrowserContainer() -> Int32 { unimplementedStatus }
@c(CloseDrawer) public func placeholderCloseDrawer() -> Int32 { unimplementedStatus }
@c(CloseStandardSheet) public func placeholderCloseStandardSheet() -> Int32 { unimplementedStatus }
@c(CloseTextService) public func placeholderCloseTextService() -> Int16 { Int16(unimplementedStatus) }
@c(CollapseAllWindows) public func placeholderCollapseAllWindows() -> Int32 { unimplementedStatus }
@c(CollapseWindow) public func placeholderCollapseWindow() -> Int32 { unimplementedStatus }
@c(ConstrainWindowToScreen) public func placeholderConstrainWindowToScreen() -> Int32 { unimplementedStatus }
@c(ContextualMenuSelect) public func placeholderContextualMenuSelect() -> Int32 { unimplementedStatus }
@c(ConvertEventRefToEventRecord) public func placeholderConvertEventRefToEventRecord() { notImplemented("ConvertEventRefToEventRecord") }
@c(CopyControlTitleAsCFString) public func placeholderCopyControlTitleAsCFString() -> Int32 { unimplementedStatus }
@c(CopyDataBrowserEditText) public func placeholderCopyDataBrowserEditText() -> Int32 { unimplementedStatus }
@c(CopyMenuItemData) public func placeholderCopyMenuItemData() -> Int32 { unimplementedStatus }
@c(CopyMenuItemTextAsCFString) public func placeholderCopyMenuItemTextAsCFString() -> Int32 { unimplementedStatus }
@c(CopyMenuItems) public func placeholderCopyMenuItems() -> Int32 { unimplementedStatus }
@c(CopyMenuTitleAsCFString) public func placeholderCopyMenuTitleAsCFString() -> Int32 { unimplementedStatus }
@c(CopyServicesMenuCommandKeys) public func placeholderCopyServicesMenuCommandKeys() -> Int32 { unimplementedStatus }
@c(CopyTextServiceInputModeList) public func placeholderCopyTextServiceInputModeList() { notImplemented("CopyTextServiceInputModeList") }
@c(CopyWindowAlternateTitle) public func placeholderCopyWindowAlternateTitle() -> Int32 { unimplementedStatus }
@c(CopyWindowGroupName) public func placeholderCopyWindowGroupName() -> Int32 { unimplementedStatus }
@c(CopyWindowTitleAsCFString) public func placeholderCopyWindowTitleAsCFString() -> Int32 { unimplementedStatus }
@c(CountDITL) public func placeholderCountDITL() { notImplemented("CountDITL") }
@c(CountDragItemFlavors) public func placeholderCountDragItemFlavors() -> Int16 { Int16(unimplementedStatus) }
@c(CountDragItems) public func placeholderCountDragItems() -> Int16 { Int16(unimplementedStatus) }
@c(CountMenuItems) public func placeholderCountMenuItems() { notImplemented("CountMenuItems") }
@c(CountMenuItemsWithCommandID) public func placeholderCountMenuItemsWithCommandID() { notImplemented("CountMenuItemsWithCommandID") }
@c(CountSubControls) public func placeholderCountSubControls() -> Int16 { Int16(unimplementedStatus) }
@c(CountWindowGroupContents) public func placeholderCountWindowGroupContents() { notImplemented("CountWindowGroupContents") }
@c(CreateBevelButtonControl) public func placeholderCreateBevelButtonControl() -> Int32 { unimplementedStatus }
@c(CreateCGImageFromPixMaps) public func placeholderCreateCGImageFromPixMaps() -> Int32 { unimplementedStatus }
@c(CreateChasingArrowsControl) public func placeholderCreateChasingArrowsControl() -> Int32 { unimplementedStatus }
@c(CreateCheckBoxControl) public func placeholderCreateCheckBoxControl() -> Int32 { unimplementedStatus }
@c(CreateCheckGroupBoxControl) public func placeholderCreateCheckGroupBoxControl() -> Int32 { unimplementedStatus }
@c(CreateClockControl) public func placeholderCreateClockControl() -> Int32 { unimplementedStatus }
@c(CreateCustomControl) public func placeholderCreateCustomControl() -> Int32 { unimplementedStatus }
@c(CreateCustomList) public func placeholderCreateCustomList() -> Int32 { unimplementedStatus }
@c(CreateCustomMenu) public func placeholderCreateCustomMenu() -> Int32 { unimplementedStatus }
@c(CreateCustomWindow) public func placeholderCreateCustomWindow() -> Int32 { unimplementedStatus }
@c(CreateDataBrowserControl) public func placeholderCreateDataBrowserControl() -> Int32 { unimplementedStatus }
@c(CreateDisclosureButtonControl) public func placeholderCreateDisclosureButtonControl() -> Int32 { unimplementedStatus }
@c(CreateDisclosureTriangleControl) public func placeholderCreateDisclosureTriangleControl() -> Int32 { unimplementedStatus }
@c(CreateEditTextControl) public func placeholderCreateEditTextControl() -> Int32 { unimplementedStatus }
@c(CreateEditUnicodeTextControl) public func placeholderCreateEditUnicodeTextControl() -> Int32 { unimplementedStatus }
@c(CreateGroupBoxControl) public func placeholderCreateGroupBoxControl() -> Int32 { unimplementedStatus }
@c(CreateIconControl) public func placeholderCreateIconControl() -> Int32 { unimplementedStatus }
@c(CreateImageWellControl) public func placeholderCreateImageWellControl() -> Int32 { unimplementedStatus }
@c(CreateListBoxControl) public func placeholderCreateListBoxControl() -> Int32 { unimplementedStatus }
@c(CreateLittleArrowsControl) public func placeholderCreateLittleArrowsControl() -> Int32 { unimplementedStatus }
@c(CreateMenuBarFromNib) public func placeholderCreateMenuBarFromNib() -> Int32 { unimplementedStatus }
@c(CreateMenuFromNib) public func placeholderCreateMenuFromNib() -> Int32 { unimplementedStatus }
@c(CreateMouseTrackingRegion) public func placeholderCreateMouseTrackingRegion() -> Int32 { unimplementedStatus }
@c(CreateNewMenu) public func placeholderCreateNewMenu() -> Int32 { unimplementedStatus }
@c(CreateNewWindow) public func placeholderCreateNewWindow() -> Int32 { unimplementedStatus }
@c(CreateNibReference) public func placeholderCreateNibReference() -> Int32 { unimplementedStatus }
@c(CreateNibReferenceWithCFBundle) public func placeholderCreateNibReferenceWithCFBundle() -> Int32 { unimplementedStatus }
@c(CreatePictureControl) public func placeholderCreatePictureControl() -> Int32 { unimplementedStatus }
@c(CreatePlacardControl) public func placeholderCreatePlacardControl() -> Int32 { unimplementedStatus }
@c(CreatePopupArrowControl) public func placeholderCreatePopupArrowControl() -> Int32 { unimplementedStatus }
@c(CreatePopupButtonControl) public func placeholderCreatePopupButtonControl() -> Int32 { unimplementedStatus }
@c(CreatePopupGroupBoxControl) public func placeholderCreatePopupGroupBoxControl() -> Int32 { unimplementedStatus }
@c(CreateProgressBarControl) public func placeholderCreateProgressBarControl() -> Int32 { unimplementedStatus }
@c(CreatePushButtonControl) public func placeholderCreatePushButtonControl() -> Int32 { unimplementedStatus }
@c(CreatePushButtonWithIconControl) public func placeholderCreatePushButtonWithIconControl() -> Int32 { unimplementedStatus }
@c(CreateQDContextForCollapsedWindowDockTile) public func placeholderCreateQDContextForCollapsedWindowDockTile() -> Int32 { unimplementedStatus }
@c(CreateRadioButtonControl) public func placeholderCreateRadioButtonControl() -> Int32 { unimplementedStatus }
@c(CreateRadioGroupControl) public func placeholderCreateRadioGroupControl() -> Int32 { unimplementedStatus }
@c(CreateRelevanceBarControl) public func placeholderCreateRelevanceBarControl() -> Int32 { unimplementedStatus }
@c(CreateRootControl) public func placeholderCreateRootControl() -> Int16 { Int16(unimplementedStatus) }
@c(CreateRoundButtonControl) public func placeholderCreateRoundButtonControl() -> Int32 { unimplementedStatus }
@c(CreateScrollBarControl) public func placeholderCreateScrollBarControl() -> Int32 { unimplementedStatus }
@c(CreateScrollingTextBoxControl) public func placeholderCreateScrollingTextBoxControl() -> Int32 { unimplementedStatus }
@c(CreateSeparatorControl) public func placeholderCreateSeparatorControl() -> Int32 { unimplementedStatus }
@c(CreateSliderControl) public func placeholderCreateSliderControl() -> Int32 { unimplementedStatus }
@c(CreateStandardAlert) public func placeholderCreateStandardAlert() -> Int32 { unimplementedStatus }
@c(CreateStandardFontMenu) public func placeholderCreateStandardFontMenu() -> Int32 { unimplementedStatus }
@c(CreateStandardSheet) public func placeholderCreateStandardSheet() -> Int32 { unimplementedStatus }
@c(CreateStandardWindowMenu) public func placeholderCreateStandardWindowMenu() -> Int32 { unimplementedStatus }
@c(CreateStaticTextControl) public func placeholderCreateStaticTextControl() -> Int32 { unimplementedStatus }
@c(CreateTabsControl) public func placeholderCreateTabsControl() -> Int32 { unimplementedStatus }
@c(CreateTypeStringWithOSType) public func placeholderCreateTypeStringWithOSType() { notImplemented("CreateTypeStringWithOSType") }
@c(CreateUserPaneControl) public func placeholderCreateUserPaneControl() -> Int32 { unimplementedStatus }
@c(CreateWindowFromCollection) public func placeholderCreateWindowFromCollection() -> Int32 { unimplementedStatus }
@c(CreateWindowFromNib) public func placeholderCreateWindowFromNib() -> Int32 { unimplementedStatus }
@c(CreateWindowFromResource) public func placeholderCreateWindowFromResource() -> Int32 { unimplementedStatus }
@c(CreateWindowGroup) public func placeholderCreateWindowGroup() -> Int32 { unimplementedStatus }
@c(CreateWindowHeaderControl) public func placeholderCreateWindowHeaderControl() -> Int32 { unimplementedStatus }
@c(DataBrowserChangeAttributes) public func placeholderDataBrowserChangeAttributes() -> Int32 { unimplementedStatus }
@c(DataBrowserGetAttributes) public func placeholderDataBrowserGetAttributes() -> Int32 { unimplementedStatus }
@c(DataBrowserGetMetric) public func placeholderDataBrowserGetMetric() -> Int32 { unimplementedStatus }
@c(DataBrowserSetMetric) public func placeholderDataBrowserSetMetric() -> Int32 { unimplementedStatus }
@c(DeactivateControl) public func placeholderDeactivateControl() -> Int16 { Int16(unimplementedStatus) }
@c(DeactivateTSMDocument) public func placeholderDeactivateTSMDocument() -> Int16 { Int16(unimplementedStatus) }
@c(DeactivateTextService) public func placeholderDeactivateTextService() { notImplemented("DeactivateTextService") }
@c(DebugFlashWindowUpdateRgn) public func placeholderDebugFlashWindowUpdateRgn() { notImplemented("DebugFlashWindowUpdateRgn") }
@c(DebugFlashWindowVisRgn) public func placeholderDebugFlashWindowVisRgn() { notImplemented("DebugFlashWindowVisRgn") }
@c(DebugPrintAllWindowGroups) public func placeholderDebugPrintAllWindowGroups() { notImplemented("DebugPrintAllWindowGroups") }
@c(DebugPrintControl) public func placeholderDebugPrintControl() { notImplemented("DebugPrintControl") }
@c(DebugPrintControlHierarchy) public func placeholderDebugPrintControlHierarchy() { notImplemented("DebugPrintControlHierarchy") }
@c(DebugPrintDialogInfo) public func placeholderDebugPrintDialogInfo() { notImplemented("DebugPrintDialogInfo") }
@c(DebugPrintEventQueue) public func placeholderDebugPrintEventQueue() { notImplemented("DebugPrintEventQueue") }
@c(DebugPrintMenu) public func placeholderDebugPrintMenu() { notImplemented("DebugPrintMenu") }
@c(DebugPrintMenuItem) public func placeholderDebugPrintMenuItem() { notImplemented("DebugPrintMenuItem") }
@c(DebugPrintMenuList) public func placeholderDebugPrintMenuList() { notImplemented("DebugPrintMenuList") }
@c(DebugPrintTracedEvents) public func placeholderDebugPrintTracedEvents() { notImplemented("DebugPrintTracedEvents") }
@c(DebugPrintWindow) public func placeholderDebugPrintWindow() { notImplemented("DebugPrintWindow") }
@c(DebugPrintWindowGroup) public func placeholderDebugPrintWindowGroup() { notImplemented("DebugPrintWindowGroup") }
@c(DebugPrintWindowList) public func placeholderDebugPrintWindowList() { notImplemented("DebugPrintWindowList") }
@c(DebugSetEventTraceEnabled) public func placeholderDebugSetEventTraceEnabled() { notImplemented("DebugSetEventTraceEnabled") }
@c(DebugTraceEvent) public func placeholderDebugTraceEvent() { notImplemented("DebugTraceEvent") }
@c(DebugTraceEventByName) public func placeholderDebugTraceEventByName() { notImplemented("DebugTraceEventByName") }
@c(DeleteMCEntries) public func placeholderDeleteMCEntries() { notImplemented("DeleteMCEntries") }
@c(DeleteMenu) public func placeholderDeleteMenu() { notImplemented("DeleteMenu") }
@c(DeleteMenuItem) public func placeholderDeleteMenuItem() { notImplemented("DeleteMenuItem") }
@c(DeleteMenuItems) public func placeholderDeleteMenuItems() -> Int32 { unimplementedStatus }
@c(DeleteTSMDocument) public func placeholderDeleteTSMDocument() -> Int16 { Int16(unimplementedStatus) }
@c(DeselectTextService) public func placeholderDeselectTextService() -> Int32 { unimplementedStatus }
@c(DetachSheetWindow) public func placeholderDetachSheetWindow() -> Int32 { unimplementedStatus }
@c(DialogCopy) public func placeholderDialogCopy() { notImplemented("DialogCopy") }
@c(DialogCut) public func placeholderDialogCut() { notImplemented("DialogCut") }
@c(DialogDelete) public func placeholderDialogDelete() { notImplemented("DialogDelete") }
@c(DialogPaste) public func placeholderDialogPaste() { notImplemented("DialogPaste") }
@c(DialogSelect) public func placeholderDialogSelect() { notImplemented("DialogSelect") }
@c(DisableAllMenuItems) public func placeholderDisableAllMenuItems() { notImplemented("DisableAllMenuItems") }
@c(DisableControl) public func placeholderDisableControl() -> Int32 { unimplementedStatus }
@c(DisableMenuCommand) public func placeholderDisableMenuCommand() { notImplemented("DisableMenuCommand") }
@c(DisableMenuItem) public func placeholderDisableMenuItem() { notImplemented("DisableMenuItem") }
@c(DisableMenuItemIcon) public func placeholderDisableMenuItemIcon() { notImplemented("DisableMenuItemIcon") }
@c(DisableScreenUpdates) public func placeholderDisableScreenUpdates() -> Int32 { unimplementedStatus }
@c(DisposeAEFilterUPP) public func placeholderDisposeAEFilterUPP() { notImplemented("DisposeAEFilterUPP") }
@c(DisposeAEIdleUPP) public func placeholderDisposeAEIdleUPP() { notImplemented("DisposeAEIdleUPP") }
@c(DisposeCaretHookUPP) public func placeholderDisposeCaretHookUPP() { notImplemented("DisposeCaretHookUPP") }
@c(DisposeControl) public func placeholderDisposeControl() { notImplemented("DisposeControl") }
@c(DisposeControlActionUPP) public func placeholderDisposeControlActionUPP() { notImplemented("DisposeControlActionUPP") }
@c(DisposeControlCNTLToCollectionUPP) public func placeholderDisposeControlCNTLToCollectionUPP() { notImplemented("DisposeControlCNTLToCollectionUPP") }
@c(DisposeControlColorUPP) public func placeholderDisposeControlColorUPP() { notImplemented("DisposeControlColorUPP") }
@c(DisposeControlDefUPP) public func placeholderDisposeControlDefUPP() { notImplemented("DisposeControlDefUPP") }
@c(DisposeControlEditTextValidationUPP) public func placeholderDisposeControlEditTextValidationUPP() { notImplemented("DisposeControlEditTextValidationUPP") }
@c(DisposeControlKeyFilterUPP) public func placeholderDisposeControlKeyFilterUPP() { notImplemented("DisposeControlKeyFilterUPP") }
@c(DisposeControlUserPaneActivateUPP) public func placeholderDisposeControlUserPaneActivateUPP() { notImplemented("DisposeControlUserPaneActivateUPP") }
@c(DisposeControlUserPaneBackgroundUPP) public func placeholderDisposeControlUserPaneBackgroundUPP() { notImplemented("DisposeControlUserPaneBackgroundUPP") }
@c(DisposeControlUserPaneDrawUPP) public func placeholderDisposeControlUserPaneDrawUPP() { notImplemented("DisposeControlUserPaneDrawUPP") }
@c(DisposeControlUserPaneFocusUPP) public func placeholderDisposeControlUserPaneFocusUPP() { notImplemented("DisposeControlUserPaneFocusUPP") }
@c(DisposeControlUserPaneHitTestUPP) public func placeholderDisposeControlUserPaneHitTestUPP() { notImplemented("DisposeControlUserPaneHitTestUPP") }
@c(DisposeControlUserPaneIdleUPP) public func placeholderDisposeControlUserPaneIdleUPP() { notImplemented("DisposeControlUserPaneIdleUPP") }
@c(DisposeControlUserPaneKeyDownUPP) public func placeholderDisposeControlUserPaneKeyDownUPP() { notImplemented("DisposeControlUserPaneKeyDownUPP") }
@c(DisposeControlUserPaneTrackingUPP) public func placeholderDisposeControlUserPaneTrackingUPP() { notImplemented("DisposeControlUserPaneTrackingUPP") }
@c(DisposeDataBrowserAcceptDragUPP) public func placeholderDisposeDataBrowserAcceptDragUPP() { notImplemented("DisposeDataBrowserAcceptDragUPP") }
@c(DisposeDataBrowserAddDragItemUPP) public func placeholderDisposeDataBrowserAddDragItemUPP() { notImplemented("DisposeDataBrowserAddDragItemUPP") }
@c(DisposeDataBrowserDrawItemUPP) public func placeholderDisposeDataBrowserDrawItemUPP() { notImplemented("DisposeDataBrowserDrawItemUPP") }
@c(DisposeDataBrowserEditItemUPP) public func placeholderDisposeDataBrowserEditItemUPP() { notImplemented("DisposeDataBrowserEditItemUPP") }
@c(DisposeDataBrowserGetContextualMenuUPP) public func placeholderDisposeDataBrowserGetContextualMenuUPP() { notImplemented("DisposeDataBrowserGetContextualMenuUPP") }
@c(DisposeDataBrowserHitTestUPP) public func placeholderDisposeDataBrowserHitTestUPP() { notImplemented("DisposeDataBrowserHitTestUPP") }
@c(DisposeDataBrowserItemAcceptDragUPP) public func placeholderDisposeDataBrowserItemAcceptDragUPP() { notImplemented("DisposeDataBrowserItemAcceptDragUPP") }
@c(DisposeDataBrowserItemCompareUPP) public func placeholderDisposeDataBrowserItemCompareUPP() { notImplemented("DisposeDataBrowserItemCompareUPP") }
@c(DisposeDataBrowserItemDataUPP) public func placeholderDisposeDataBrowserItemDataUPP() { notImplemented("DisposeDataBrowserItemDataUPP") }
@c(DisposeDataBrowserItemDragRgnUPP) public func placeholderDisposeDataBrowserItemDragRgnUPP() { notImplemented("DisposeDataBrowserItemDragRgnUPP") }
@c(DisposeDataBrowserItemHelpContentUPP) public func placeholderDisposeDataBrowserItemHelpContentUPP() { notImplemented("DisposeDataBrowserItemHelpContentUPP") }
@c(DisposeDataBrowserItemNotificationUPP) public func placeholderDisposeDataBrowserItemNotificationUPP() { notImplemented("DisposeDataBrowserItemNotificationUPP") }
@c(DisposeDataBrowserItemNotificationWithItemUPP) public func placeholderDisposeDataBrowserItemNotificationWithItemUPP() { notImplemented("DisposeDataBrowserItemNotificationWithItemUPP") }
@c(DisposeDataBrowserItemReceiveDragUPP) public func placeholderDisposeDataBrowserItemReceiveDragUPP() { notImplemented("DisposeDataBrowserItemReceiveDragUPP") }
@c(DisposeDataBrowserItemUPP) public func placeholderDisposeDataBrowserItemUPP() { notImplemented("DisposeDataBrowserItemUPP") }
@c(DisposeDataBrowserPostProcessDragUPP) public func placeholderDisposeDataBrowserPostProcessDragUPP() { notImplemented("DisposeDataBrowserPostProcessDragUPP") }
@c(DisposeDataBrowserReceiveDragUPP) public func placeholderDisposeDataBrowserReceiveDragUPP() { notImplemented("DisposeDataBrowserReceiveDragUPP") }
@c(DisposeDataBrowserSelectContextualMenuUPP) public func placeholderDisposeDataBrowserSelectContextualMenuUPP() { notImplemented("DisposeDataBrowserSelectContextualMenuUPP") }
@c(DisposeDataBrowserTrackingUPP) public func placeholderDisposeDataBrowserTrackingUPP() { notImplemented("DisposeDataBrowserTrackingUPP") }
@c(DisposeDialog) public func placeholderDisposeDialog() { notImplemented("DisposeDialog") }
@c(DisposeDrag) public func placeholderDisposeDrag() -> Int16 { Int16(unimplementedStatus) }
@c(DisposeDragDrawingUPP) public func placeholderDisposeDragDrawingUPP() { notImplemented("DisposeDragDrawingUPP") }
@c(DisposeDragInputUPP) public func placeholderDisposeDragInputUPP() { notImplemented("DisposeDragInputUPP") }
@c(DisposeDragReceiveHandlerUPP) public func placeholderDisposeDragReceiveHandlerUPP() { notImplemented("DisposeDragReceiveHandlerUPP") }
@c(DisposeDragSendDataUPP) public func placeholderDisposeDragSendDataUPP() { notImplemented("DisposeDragSendDataUPP") }
@c(DisposeDragTrackingHandlerUPP) public func placeholderDisposeDragTrackingHandlerUPP() { notImplemented("DisposeDragTrackingHandlerUPP") }
@c(DisposeDrawHookUPP) public func placeholderDisposeDrawHookUPP() { notImplemented("DisposeDrawHookUPP") }
@c(DisposeEOLHookUPP) public func placeholderDisposeEOLHookUPP() { notImplemented("DisposeEOLHookUPP") }
@c(DisposeEditUnicodePostUpdateUPP) public func placeholderDisposeEditUnicodePostUpdateUPP() { notImplemented("DisposeEditUnicodePostUpdateUPP") }
@c(DisposeEventComparatorUPP) public func placeholderDisposeEventComparatorUPP() { notImplemented("DisposeEventComparatorUPP") }
@c(DisposeEventHandlerUPP) public func placeholderDisposeEventHandlerUPP() { notImplemented("DisposeEventHandlerUPP") }
@c(DisposeEventLoopIdleTimerUPP) public func placeholderDisposeEventLoopIdleTimerUPP() { notImplemented("DisposeEventLoopIdleTimerUPP") }
@c(DisposeEventLoopTimerUPP) public func placeholderDisposeEventLoopTimerUPP() { notImplemented("DisposeEventLoopTimerUPP") }
@c(DisposeGetScrapDataUPP) public func placeholderDisposeGetScrapDataUPP() { notImplemented("DisposeGetScrapDataUPP") }
@c(DisposeHMControlContentUPP) public func placeholderDisposeHMControlContentUPP() { notImplemented("DisposeHMControlContentUPP") }
@c(DisposeHMMenuItemContentUPP) public func placeholderDisposeHMMenuItemContentUPP() { notImplemented("DisposeHMMenuItemContentUPP") }
@c(DisposeHMMenuTitleContentUPP) public func placeholderDisposeHMMenuTitleContentUPP() { notImplemented("DisposeHMMenuTitleContentUPP") }
@c(DisposeHMWindowContentUPP) public func placeholderDisposeHMWindowContentUPP() { notImplemented("DisposeHMWindowContentUPP") }
@c(DisposeHighHookUPP) public func placeholderDisposeHighHookUPP() { notImplemented("DisposeHighHookUPP") }
@c(DisposeHitTestHookUPP) public func placeholderDisposeHitTestHookUPP() { notImplemented("DisposeHitTestHookUPP") }
@c(DisposeIndexToStringUPP) public func placeholderDisposeIndexToStringUPP() { notImplemented("DisposeIndexToStringUPP") }
@c(DisposeListClickLoopUPP) public func placeholderDisposeListClickLoopUPP() { notImplemented("DisposeListClickLoopUPP") }
@c(DisposeListDefUPP) public func placeholderDisposeListDefUPP() { notImplemented("DisposeListDefUPP") }
@c(DisposeListSearchUPP) public func placeholderDisposeListSearchUPP() { notImplemented("DisposeListSearchUPP") }
@c(DisposeMCInfo) public func placeholderDisposeMCInfo() { notImplemented("DisposeMCInfo") }
@c(DisposeMenu) public func placeholderDisposeMenu() { notImplemented("DisposeMenu") }
@c(DisposeMenuBar) public func placeholderDisposeMenuBar() -> Int32 { unimplementedStatus }
@c(DisposeMenuDefUPP) public func placeholderDisposeMenuDefUPP() { notImplemented("DisposeMenuDefUPP") }
@c(DisposeMenuItemDrawingUPP) public func placeholderDisposeMenuItemDrawingUPP() { notImplemented("DisposeMenuItemDrawingUPP") }
@c(DisposeMenuTitleDrawingUPP) public func placeholderDisposeMenuTitleDrawingUPP() { notImplemented("DisposeMenuTitleDrawingUPP") }
@c(DisposeModalFilterUPP) public func placeholderDisposeModalFilterUPP() { notImplemented("DisposeModalFilterUPP") }
@c(DisposeModalFilterYDUPP) public func placeholderDisposeModalFilterYDUPP() { notImplemented("DisposeModalFilterYDUPP") }
@c(DisposeNMUPP) public func placeholderDisposeNMUPP() { notImplemented("DisposeNMUPP") }
@c(DisposeNWidthHookUPP) public func placeholderDisposeNWidthHookUPP() { notImplemented("DisposeNWidthHookUPP") }
@c(DisposeNibReference) public func placeholderDisposeNibReference() { notImplemented("DisposeNibReference") }
@c(DisposeScrapPromiseKeeperUPP) public func placeholderDisposeScrapPromiseKeeperUPP() { notImplemented("DisposeScrapPromiseKeeperUPP") }
@c(DisposeTEClickLoopUPP) public func placeholderDisposeTEClickLoopUPP() { notImplemented("DisposeTEClickLoopUPP") }
@c(DisposeTEDoTextUPP) public func placeholderDisposeTEDoTextUPP() { notImplemented("DisposeTEDoTextUPP") }
@c(DisposeTEFindWordUPP) public func placeholderDisposeTEFindWordUPP() { notImplemented("DisposeTEFindWordUPP") }
@c(DisposeTERecalcUPP) public func placeholderDisposeTERecalcUPP() { notImplemented("DisposeTERecalcUPP") }
@c(DisposeTSMTEPostUpdateUPP) public func placeholderDisposeTSMTEPostUpdateUPP() { notImplemented("DisposeTSMTEPostUpdateUPP") }
@c(DisposeTSMTEPreUpdateUPP) public func placeholderDisposeTSMTEPreUpdateUPP() { notImplemented("DisposeTSMTEPreUpdateUPP") }
@c(DisposeTXNActionKeyMapperUPP) public func placeholderDisposeTXNActionKeyMapperUPP() { notImplemented("DisposeTXNActionKeyMapperUPP") }
@c(DisposeTXNActionNameMapperUPP) public func placeholderDisposeTXNActionNameMapperUPP() { notImplemented("DisposeTXNActionNameMapperUPP") }
@c(DisposeTXNContextualMenuSetupUPP) public func placeholderDisposeTXNContextualMenuSetupUPP() { notImplemented("DisposeTXNContextualMenuSetupUPP") }
@c(DisposeTXNFindUPP) public func placeholderDisposeTXNFindUPP() { notImplemented("DisposeTXNFindUPP") }
@c(DisposeTXNScrollInfoUPP) public func placeholderDisposeTXNScrollInfoUPP() { notImplemented("DisposeTXNScrollInfoUPP") }
@c(DisposeTextWidthHookUPP) public func placeholderDisposeTextWidthHookUPP() { notImplemented("DisposeTextWidthHookUPP") }
@c(DisposeThemeButtonDrawUPP) public func placeholderDisposeThemeButtonDrawUPP() { notImplemented("DisposeThemeButtonDrawUPP") }
@c(DisposeThemeDrawingState) public func placeholderDisposeThemeDrawingState() -> Int32 { unimplementedStatus }
@c(DisposeThemeEraseUPP) public func placeholderDisposeThemeEraseUPP() { notImplemented("DisposeThemeEraseUPP") }
@c(DisposeThemeIteratorUPP) public func placeholderDisposeThemeIteratorUPP() { notImplemented("DisposeThemeIteratorUPP") }
@c(DisposeThemeTabTitleDrawUPP) public func placeholderDisposeThemeTabTitleDrawUPP() { notImplemented("DisposeThemeTabTitleDrawUPP") }
@c(DisposeUserItemUPP) public func placeholderDisposeUserItemUPP() { notImplemented("DisposeUserItemUPP") }
@c(DisposeWidthHookUPP) public func placeholderDisposeWidthHookUPP() { notImplemented("DisposeWidthHookUPP") }
@c(DisposeWindow) public func placeholderDisposeWindow() { notImplemented("DisposeWindow") }
@c(DisposeWindowDefUPP) public func placeholderDisposeWindowDefUPP() { notImplemented("DisposeWindowDefUPP") }
@c(DisposeWindowPaintUPP) public func placeholderDisposeWindowPaintUPP() { notImplemented("DisposeWindowPaintUPP") }
@c(DisposeWindowTitleDrawingUPP) public func placeholderDisposeWindowTitleDrawingUPP() { notImplemented("DisposeWindowTitleDrawingUPP") }
@c(DragControl) public func placeholderDragControl() { notImplemented("DragControl") }
@c(DragGrayRgn) public func placeholderDragGrayRgn() { notImplemented("DragGrayRgn") }
@c(DragPostScroll) public func placeholderDragPostScroll() -> Int16 { Int16(unimplementedStatus) }
@c(DragPreScroll) public func placeholderDragPreScroll() -> Int16 { Int16(unimplementedStatus) }
@c(DragTheRgn) public func placeholderDragTheRgn() { notImplemented("DragTheRgn") }
@c(DragWindow) public func placeholderDragWindow() { notImplemented("DragWindow") }
@c(Draw1Control) public func placeholderDraw1Control() { notImplemented("Draw1Control") }
@c(DrawControlInCurrentPort) public func placeholderDrawControlInCurrentPort() { notImplemented("DrawControlInCurrentPort") }
@c(DrawControls) public func placeholderDrawControls() { notImplemented("DrawControls") }
@c(DrawDialog) public func placeholderDrawDialog() { notImplemented("DrawDialog") }
@c(DrawGrowIcon) public func placeholderDrawGrowIcon() { notImplemented("DrawGrowIcon") }
@c(DrawMenuBar) public func placeholderDrawMenuBar() { notImplemented("DrawMenuBar") }
@c(DrawThemeButton) public func placeholderDrawThemeButton() -> Int32 { unimplementedStatus }
@c(DrawThemeChasingArrows) public func placeholderDrawThemeChasingArrows() -> Int32 { unimplementedStatus }
@c(DrawThemeEditTextFrame) public func placeholderDrawThemeEditTextFrame() -> Int32 { unimplementedStatus }
@c(DrawThemeFocusRect) public func placeholderDrawThemeFocusRect() -> Int32 { unimplementedStatus }
@c(DrawThemeFocusRegion) public func placeholderDrawThemeFocusRegion() -> Int32 { unimplementedStatus }
@c(DrawThemeGenericWell) public func placeholderDrawThemeGenericWell() -> Int32 { unimplementedStatus }
@c(DrawThemeListBoxFrame) public func placeholderDrawThemeListBoxFrame() -> Int32 { unimplementedStatus }
@c(DrawThemeMenuBackground) public func placeholderDrawThemeMenuBackground() -> Int32 { unimplementedStatus }
@c(DrawThemeMenuBarBackground) public func placeholderDrawThemeMenuBarBackground() -> Int32 { unimplementedStatus }
@c(DrawThemeMenuItem) public func placeholderDrawThemeMenuItem() -> Int32 { unimplementedStatus }
@c(DrawThemeMenuSeparator) public func placeholderDrawThemeMenuSeparator() -> Int32 { unimplementedStatus }
@c(DrawThemeMenuTitle) public func placeholderDrawThemeMenuTitle() -> Int32 { unimplementedStatus }
@c(DrawThemeModelessDialogFrame) public func placeholderDrawThemeModelessDialogFrame() -> Int32 { unimplementedStatus }
@c(DrawThemePlacard) public func placeholderDrawThemePlacard() -> Int32 { unimplementedStatus }
@c(DrawThemePopupArrow) public func placeholderDrawThemePopupArrow() -> Int32 { unimplementedStatus }
@c(DrawThemePrimaryGroup) public func placeholderDrawThemePrimaryGroup() -> Int32 { unimplementedStatus }
@c(DrawThemeScrollBarArrows) public func placeholderDrawThemeScrollBarArrows() -> Int32 { unimplementedStatus }
@c(DrawThemeScrollBarDelimiters) public func placeholderDrawThemeScrollBarDelimiters() -> Int32 { unimplementedStatus }
@c(DrawThemeSecondaryGroup) public func placeholderDrawThemeSecondaryGroup() -> Int32 { unimplementedStatus }
@c(DrawThemeSeparator) public func placeholderDrawThemeSeparator() -> Int32 { unimplementedStatus }
@c(DrawThemeStandaloneGrowBox) public func placeholderDrawThemeStandaloneGrowBox() -> Int32 { unimplementedStatus }
@c(DrawThemeStandaloneNoGrowBox) public func placeholderDrawThemeStandaloneNoGrowBox() -> Int32 { unimplementedStatus }
@c(DrawThemeTab) public func placeholderDrawThemeTab() -> Int32 { unimplementedStatus }
@c(DrawThemeTabPane) public func placeholderDrawThemeTabPane() -> Int32 { unimplementedStatus }
@c(DrawThemeTextBox) public func placeholderDrawThemeTextBox() -> Int32 { unimplementedStatus }
@c(DrawThemeTickMark) public func placeholderDrawThemeTickMark() -> Int32 { unimplementedStatus }
@c(DrawThemeTitleBarWidget) public func placeholderDrawThemeTitleBarWidget() -> Int32 { unimplementedStatus }
@c(DrawThemeTrack) public func placeholderDrawThemeTrack() -> Int32 { unimplementedStatus }
@c(DrawThemeTrackTickMarks) public func placeholderDrawThemeTrackTickMarks() -> Int32 { unimplementedStatus }
@c(DrawThemeWindowFrame) public func placeholderDrawThemeWindowFrame() -> Int32 { unimplementedStatus }
@c(DrawThemeWindowHeader) public func placeholderDrawThemeWindowHeader() -> Int32 { unimplementedStatus }
@c(DrawThemeWindowListViewHeader) public func placeholderDrawThemeWindowListViewHeader() -> Int32 { unimplementedStatus }
@c(DumpControlHierarchy) public func placeholderDumpControlHierarchy() -> Int16 { Int16(unimplementedStatus) }
@c(DuplicateMenu) public func placeholderDuplicateMenu() -> Int32 { unimplementedStatus }
@c(DuplicateMenuBar) public func placeholderDuplicateMenuBar() -> Int32 { unimplementedStatus }
@c(EmbedControl) public func placeholderEmbedControl() -> Int16 { Int16(unimplementedStatus) }
@c(EnableAllMenuItems) public func placeholderEnableAllMenuItems() { notImplemented("EnableAllMenuItems") }
@c(EnableControl) public func placeholderEnableControl() -> Int32 { unimplementedStatus }
@c(EnableDataBrowserEditCommand) public func placeholderEnableDataBrowserEditCommand() { notImplemented("EnableDataBrowserEditCommand") }
@c(EnableMenuCommand) public func placeholderEnableMenuCommand() { notImplemented("EnableMenuCommand") }
@c(EnableMenuItem) public func placeholderEnableMenuItem() { notImplemented("EnableMenuItem") }
@c(EnableMenuItemIcon) public func placeholderEnableMenuItemIcon() { notImplemented("EnableMenuItemIcon") }
@c(EnableScreenUpdates) public func placeholderEnableScreenUpdates() -> Int32 { unimplementedStatus }
@c(EndAppModalStateForWindow) public func placeholderEndAppModalStateForWindow() -> Int32 { unimplementedStatus }
@c(EndCGContextForApplicationDockTile) public func placeholderEndCGContextForApplicationDockTile() { notImplemented("EndCGContextForApplicationDockTile") }
@c(EndQDContextForApplicationDockTile) public func placeholderEndQDContextForApplicationDockTile() { notImplemented("EndQDContextForApplicationDockTile") }
@c(EndThemeDragSound) public func placeholderEndThemeDragSound() -> Int32 { unimplementedStatus }
@c(EndUpdate) public func placeholderEndUpdate() { notImplemented("EndUpdate") }
@c(EndWindowProxyDrag) public func placeholderEndWindowProxyDrag() -> Int32 { unimplementedStatus }
@c(EraseMenuBackground) public func placeholderEraseMenuBackground() -> Int32 { unimplementedStatus }
@c(EventAvail) public func placeholderEventAvail() { notImplemented("EventAvail") }
@c(ExecuteDataBrowserEditCommand) public func placeholderExecuteDataBrowserEditCommand() -> Int32 { unimplementedStatus }
@c(ExtendFileTypeList) public func placeholderExtendFileTypeList() -> Int16 { Int16(unimplementedStatus) }
@c(FindControl) public func placeholderFindControl() { notImplemented("FindControl") }
@c(FindControlUnderMouse) public func placeholderFindControlUnderMouse() { notImplemented("FindControlUnderMouse") }
@c(FindDialogItem) public func placeholderFindDialogItem() { notImplemented("FindDialogItem") }
@c(FindWindow) public func placeholderFindWindow() { notImplemented("FindWindow") }
@c(FindWindowOfClass) public func placeholderFindWindowOfClass() -> Int32 { unimplementedStatus }
@c(FixTSMDocument) public func placeholderFixTSMDocument() -> Int16 { Int16(unimplementedStatus) }
@c(FixTextService) public func placeholderFixTextService() { notImplemented("FixTextService") }
@c(FlashMenuBar) public func placeholderFlashMenuBar() { notImplemented("FlashMenuBar") }
@c(ForEachDataBrowserItem) public func placeholderForEachDataBrowserItem() -> Int32 { unimplementedStatus }
@c(FrontNonFloatingWindow) public func placeholderFrontNonFloatingWindow() { notImplemented("FrontNonFloatingWindow") }
@c(FrontWindow) public func placeholderFrontWindow() { notImplemented("FrontWindow") }
@c(GetAlertStage) public func placeholderGetAlertStage() { notImplemented("GetAlertStage") }
@c(GetApplicationDockTileMenu) public func placeholderGetApplicationDockTileMenu() { notImplemented("GetApplicationDockTileMenu") }
@c(GetApplicationScript) public func placeholderGetApplicationScript() { notImplemented("GetApplicationScript") }
@c(GetAvailableWindowAttributes) public func placeholderGetAvailableWindowAttributes() { notImplemented("GetAvailableWindowAttributes") }
@c(GetAvailableWindowPositioningBounds) public func placeholderGetAvailableWindowPositioningBounds() -> Int32 { unimplementedStatus }
@c(GetAvailableWindowPositioningRegion) public func placeholderGetAvailableWindowPositioningRegion() -> Int32 { unimplementedStatus }
@c(GetBestControlRect) public func placeholderGetBestControlRect() -> Int16 { Int16(unimplementedStatus) }
@c(GetBevelButtonContentInfo) public func placeholderGetBevelButtonContentInfo() -> Int16 { Int16(unimplementedStatus) }
@c(GetBevelButtonMenuHandle) public func placeholderGetBevelButtonMenuHandle() -> Int16 { Int16(unimplementedStatus) }
@c(GetBevelButtonMenuValue) public func placeholderGetBevelButtonMenuValue() -> Int16 { Int16(unimplementedStatus) }
@c(GetCaretTime) public func placeholderGetCaretTime() { notImplemented("GetCaretTime") }
@c(GetControl32BitMaximum) public func placeholderGetControl32BitMaximum() { notImplemented("GetControl32BitMaximum") }
@c(GetControl32BitMinimum) public func placeholderGetControl32BitMinimum() { notImplemented("GetControl32BitMinimum") }
@c(GetControl32BitValue) public func placeholderGetControl32BitValue() { notImplemented("GetControl32BitValue") }
@c(GetControlAction) public func placeholderGetControlAction() { notImplemented("GetControlAction") }
@c(GetControlBounds) public func placeholderGetControlBounds() { notImplemented("GetControlBounds") }
@c(GetControlByID) public func placeholderGetControlByID() -> Int32 { unimplementedStatus }
@c(GetControlClickActivation) public func placeholderGetControlClickActivation() -> Int32 { unimplementedStatus }
@c(GetControlCommandID) public func placeholderGetControlCommandID() -> Int32 { unimplementedStatus }
@c(GetControlData) public func placeholderGetControlData() -> Int16 { Int16(unimplementedStatus) }
@c(GetControlDataHandle) public func placeholderGetControlDataHandle() { notImplemented("GetControlDataHandle") }
@c(GetControlDataSize) public func placeholderGetControlDataSize() -> Int16 { Int16(unimplementedStatus) }
@c(GetControlEventTarget) public func placeholderGetControlEventTarget() { notImplemented("GetControlEventTarget") }
@c(GetControlFeatures) public func placeholderGetControlFeatures() -> Int16 { Int16(unimplementedStatus) }
@c(GetControlHilite) public func placeholderGetControlHilite() { notImplemented("GetControlHilite") }
@c(GetControlID) public func placeholderGetControlID() -> Int32 { unimplementedStatus }
@c(GetControlKind) public func placeholderGetControlKind() -> Int32 { unimplementedStatus }
@c(GetControlMaximum) public func placeholderGetControlMaximum() { notImplemented("GetControlMaximum") }
@c(GetControlMinimum) public func placeholderGetControlMinimum() { notImplemented("GetControlMinimum") }
@c(GetControlOwner) public func placeholderGetControlOwner() { notImplemented("GetControlOwner") }
@c(GetControlPopupMenuHandle) public func placeholderGetControlPopupMenuHandle() { notImplemented("GetControlPopupMenuHandle") }
@c(GetControlPopupMenuID) public func placeholderGetControlPopupMenuID() { notImplemented("GetControlPopupMenuID") }
@c(GetControlProperty) public func placeholderGetControlProperty() -> Int32 { unimplementedStatus }
@c(GetControlPropertyAttributes) public func placeholderGetControlPropertyAttributes() -> Int32 { unimplementedStatus }
@c(GetControlPropertySize) public func placeholderGetControlPropertySize() -> Int32 { unimplementedStatus }
@c(GetControlReference) public func placeholderGetControlReference() { notImplemented("GetControlReference") }
@c(GetControlRegion) public func placeholderGetControlRegion() -> Int32 { unimplementedStatus }
@c(GetControlTitle) public func placeholderGetControlTitle() { notImplemented("GetControlTitle") }
@c(GetControlValue) public func placeholderGetControlValue() { notImplemented("GetControlValue") }
@c(GetControlVariant) public func placeholderGetControlVariant() { notImplemented("GetControlVariant") }
@c(GetControlViewSize) public func placeholderGetControlViewSize() { notImplemented("GetControlViewSize") }
@c(GetCurrentScrap) public func placeholderGetCurrentScrap() -> Int32 { unimplementedStatus }
@c(GetDataBrowserActiveItems) public func placeholderGetDataBrowserActiveItems() -> Int32 { unimplementedStatus }
@c(GetDataBrowserCallbacks) public func placeholderGetDataBrowserCallbacks() -> Int32 { unimplementedStatus }
@c(GetDataBrowserColumnViewDisplayType) public func placeholderGetDataBrowserColumnViewDisplayType() -> Int32 { unimplementedStatus }
@c(GetDataBrowserColumnViewPath) public func placeholderGetDataBrowserColumnViewPath() -> Int32 { unimplementedStatus }
@c(GetDataBrowserColumnViewPathLength) public func placeholderGetDataBrowserColumnViewPathLength() -> Int32 { unimplementedStatus }
@c(GetDataBrowserCustomCallbacks) public func placeholderGetDataBrowserCustomCallbacks() -> Int32 { unimplementedStatus }
@c(GetDataBrowserEditItem) public func placeholderGetDataBrowserEditItem() -> Int32 { unimplementedStatus }
@c(GetDataBrowserEditText) public func placeholderGetDataBrowserEditText() -> Int32 { unimplementedStatus }
@c(GetDataBrowserHasScrollBars) public func placeholderGetDataBrowserHasScrollBars() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemCount) public func placeholderGetDataBrowserItemCount() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataBooleanValue) public func placeholderGetDataBrowserItemDataBooleanValue() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataButtonValue) public func placeholderGetDataBrowserItemDataButtonValue() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataDateTime) public func placeholderGetDataBrowserItemDataDateTime() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataDrawState) public func placeholderGetDataBrowserItemDataDrawState() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataIcon) public func placeholderGetDataBrowserItemDataIcon() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataIconTransform) public func placeholderGetDataBrowserItemDataIconTransform() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataItemID) public func placeholderGetDataBrowserItemDataItemID() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataLongDateTime) public func placeholderGetDataBrowserItemDataLongDateTime() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataMaximum) public func placeholderGetDataBrowserItemDataMaximum() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataMenuRef) public func placeholderGetDataBrowserItemDataMenuRef() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataMinimum) public func placeholderGetDataBrowserItemDataMinimum() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataProperty) public func placeholderGetDataBrowserItemDataProperty() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataRGBColor) public func placeholderGetDataBrowserItemDataRGBColor() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataText) public func placeholderGetDataBrowserItemDataText() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemDataValue) public func placeholderGetDataBrowserItemDataValue() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemPartBounds) public func placeholderGetDataBrowserItemPartBounds() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItemState) public func placeholderGetDataBrowserItemState() -> Int32 { unimplementedStatus }
@c(GetDataBrowserItems) public func placeholderGetDataBrowserItems() -> Int32 { unimplementedStatus }
@c(GetDataBrowserListViewDisclosureColumn) public func placeholderGetDataBrowserListViewDisclosureColumn() -> Int32 { unimplementedStatus }
@c(GetDataBrowserListViewHeaderBtnHeight) public func placeholderGetDataBrowserListViewHeaderBtnHeight() -> Int32 { unimplementedStatus }
@c(GetDataBrowserListViewHeaderDesc) public func placeholderGetDataBrowserListViewHeaderDesc() -> Int32 { unimplementedStatus }
@c(GetDataBrowserListViewUsePlainBackground) public func placeholderGetDataBrowserListViewUsePlainBackground() -> Int32 { unimplementedStatus }
@c(GetDataBrowserPropertyFlags) public func placeholderGetDataBrowserPropertyFlags() -> Int32 { unimplementedStatus }
@c(GetDataBrowserScrollBarInset) public func placeholderGetDataBrowserScrollBarInset() -> Int32 { unimplementedStatus }
@c(GetDataBrowserScrollPosition) public func placeholderGetDataBrowserScrollPosition() -> Int32 { unimplementedStatus }
@c(GetDataBrowserSelectionAnchor) public func placeholderGetDataBrowserSelectionAnchor() -> Int32 { unimplementedStatus }
@c(GetDataBrowserSelectionFlags) public func placeholderGetDataBrowserSelectionFlags() -> Int32 { unimplementedStatus }
@c(GetDataBrowserSortOrder) public func placeholderGetDataBrowserSortOrder() -> Int32 { unimplementedStatus }
@c(GetDataBrowserSortProperty) public func placeholderGetDataBrowserSortProperty() -> Int32 { unimplementedStatus }
@c(GetDataBrowserTableViewColumnCount) public func placeholderGetDataBrowserTableViewColumnCount() -> Int32 { unimplementedStatus }
@c(GetDataBrowserTableViewColumnPosition) public func placeholderGetDataBrowserTableViewColumnPosition() -> Int32 { unimplementedStatus }
@c(GetDataBrowserTableViewColumnProperty) public func placeholderGetDataBrowserTableViewColumnProperty() -> Int32 { unimplementedStatus }
@c(GetDataBrowserTableViewColumnWidth) public func placeholderGetDataBrowserTableViewColumnWidth() -> Int32 { unimplementedStatus }
@c(GetDataBrowserTableViewGeometry) public func placeholderGetDataBrowserTableViewGeometry() -> Int32 { unimplementedStatus }
@c(GetDataBrowserTableViewHiliteStyle) public func placeholderGetDataBrowserTableViewHiliteStyle() -> Int32 { unimplementedStatus }
@c(GetDataBrowserTableViewItemID) public func placeholderGetDataBrowserTableViewItemID() -> Int32 { unimplementedStatus }
@c(GetDataBrowserTableViewItemRow) public func placeholderGetDataBrowserTableViewItemRow() -> Int32 { unimplementedStatus }
@c(GetDataBrowserTableViewItemRowHeight) public func placeholderGetDataBrowserTableViewItemRowHeight() -> Int32 { unimplementedStatus }
@c(GetDataBrowserTableViewNamedColumnWidth) public func placeholderGetDataBrowserTableViewNamedColumnWidth() -> Int32 { unimplementedStatus }
@c(GetDataBrowserTableViewRowHeight) public func placeholderGetDataBrowserTableViewRowHeight() -> Int32 { unimplementedStatus }
@c(GetDataBrowserTarget) public func placeholderGetDataBrowserTarget() -> Int32 { unimplementedStatus }
@c(GetDataBrowserUserState) public func placeholderGetDataBrowserUserState() -> Int32 { unimplementedStatus }
@c(GetDataBrowserViewStyle) public func placeholderGetDataBrowserViewStyle() -> Int32 { unimplementedStatus }
@c(GetDblTime) public func placeholderGetDblTime() { notImplemented("GetDblTime") }
@c(GetDefaultInputMethod) public func placeholderGetDefaultInputMethod() -> Int16 { Int16(unimplementedStatus) }
@c(GetDefaultInputMethodOfClass) public func placeholderGetDefaultInputMethodOfClass() -> Int32 { unimplementedStatus }
@c(GetDialogCancelItem) public func placeholderGetDialogCancelItem() { notImplemented("GetDialogCancelItem") }
@c(GetDialogDefaultItem) public func placeholderGetDialogDefaultItem() { notImplemented("GetDialogDefaultItem") }
@c(GetDialogFromWindow) public func placeholderGetDialogFromWindow() { notImplemented("GetDialogFromWindow") }
@c(GetDialogItem) public func placeholderGetDialogItem() { notImplemented("GetDialogItem") }
@c(GetDialogItemAsControl) public func placeholderGetDialogItemAsControl() -> Int16 { Int16(unimplementedStatus) }
@c(GetDialogItemText) public func placeholderGetDialogItemText() { notImplemented("GetDialogItemText") }
@c(GetDialogKeyboardFocusItem) public func placeholderGetDialogKeyboardFocusItem() { notImplemented("GetDialogKeyboardFocusItem") }
@c(GetDialogPort) public func placeholderGetDialogPort() { notImplemented("GetDialogPort") }
@c(GetDialogTextEditHandle) public func placeholderGetDialogTextEditHandle() { notImplemented("GetDialogTextEditHandle") }
@c(GetDialogTimeout) public func placeholderGetDialogTimeout() -> Int32 { unimplementedStatus }
@c(GetDialogWindow) public func placeholderGetDialogWindow() { notImplemented("GetDialogWindow") }
@c(GetDocumentKindString) public func placeholderGetDocumentKindString() -> Int16 { Int16(unimplementedStatus) }
@c(GetDragAllowableActions) public func placeholderGetDragAllowableActions() -> Int32 { unimplementedStatus }
@c(GetDragAttributes) public func placeholderGetDragAttributes() -> Int16 { Int16(unimplementedStatus) }
@c(GetDragDropAction) public func placeholderGetDragDropAction() -> Int32 { unimplementedStatus }
@c(GetDragHiliteColor) public func placeholderGetDragHiliteColor() -> Int16 { Int16(unimplementedStatus) }
@c(GetDragItemBounds) public func placeholderGetDragItemBounds() -> Int16 { Int16(unimplementedStatus) }
@c(GetDragItemReferenceNumber) public func placeholderGetDragItemReferenceNumber() -> Int16 { Int16(unimplementedStatus) }
@c(GetDragModifiers) public func placeholderGetDragModifiers() -> Int16 { Int16(unimplementedStatus) }
@c(GetDragMouse) public func placeholderGetDragMouse() -> Int16 { Int16(unimplementedStatus) }
@c(GetDragOrigin) public func placeholderGetDragOrigin() -> Int16 { Int16(unimplementedStatus) }
@c(GetDragPasteboard) public func placeholderGetDragPasteboard() -> Int32 { unimplementedStatus }
@c(GetDrawerCurrentEdge) public func placeholderGetDrawerCurrentEdge() { notImplemented("GetDrawerCurrentEdge") }
@c(GetDrawerOffsets) public func placeholderGetDrawerOffsets() -> Int32 { unimplementedStatus }
@c(GetDrawerParent) public func placeholderGetDrawerParent() { notImplemented("GetDrawerParent") }
@c(GetDrawerPreferredEdge) public func placeholderGetDrawerPreferredEdge() { notImplemented("GetDrawerPreferredEdge") }
@c(GetDrawerState) public func placeholderGetDrawerState() { notImplemented("GetDrawerState") }
@c(GetDropLocation) public func placeholderGetDropLocation() -> Int16 { Int16(unimplementedStatus) }
@c(GetFileTranslationPaths) public func placeholderGetFileTranslationPaths() { notImplemented("GetFileTranslationPaths") }
@c(GetFileTypesThatAppCanNativelyOpen) public func placeholderGetFileTypesThatAppCanNativelyOpen() -> Int16 { Int16(unimplementedStatus) }
@c(GetFlavorData) public func placeholderGetFlavorData() -> Int16 { Int16(unimplementedStatus) }
@c(GetFlavorDataSize) public func placeholderGetFlavorDataSize() -> Int16 { Int16(unimplementedStatus) }
@c(GetFlavorFlags) public func placeholderGetFlavorFlags() -> Int16 { Int16(unimplementedStatus) }
@c(GetFlavorType) public func placeholderGetFlavorType() -> Int16 { Int16(unimplementedStatus) }
@c(GetFontFamilyFromMenuSelection) public func placeholderGetFontFamilyFromMenuSelection() -> Int32 { unimplementedStatus }
@c(GetFrontWindowOfClass) public func placeholderGetFrontWindowOfClass() { notImplemented("GetFrontWindowOfClass") }
@c(GetGlobalMouse) public func placeholderGetGlobalMouse() { notImplemented("GetGlobalMouse") }
@c(GetGrayRgn) public func placeholderGetGrayRgn() { notImplemented("GetGrayRgn") }
@c(GetImageWellContentInfo) public func placeholderGetImageWellContentInfo() -> Int16 { Int16(unimplementedStatus) }
@c(GetIndMenuItemWithCommandID) public func placeholderGetIndMenuItemWithCommandID() -> Int32 { unimplementedStatus }
@c(GetIndexedSubControl) public func placeholderGetIndexedSubControl() -> Int16 { Int16(unimplementedStatus) }
@c(GetIndexedWindow) public func placeholderGetIndexedWindow() -> Int32 { unimplementedStatus }
@c(GetInputModePaletteMenu) public func placeholderGetInputModePaletteMenu() { notImplemented("GetInputModePaletteMenu") }
@c(GetItemCmd) public func placeholderGetItemCmd() { notImplemented("GetItemCmd") }
@c(GetItemIcon) public func placeholderGetItemIcon() { notImplemented("GetItemIcon") }
@c(GetItemMark) public func placeholderGetItemMark() { notImplemented("GetItemMark") }
@c(GetItemStyle) public func placeholderGetItemStyle() { notImplemented("GetItemStyle") }
@c(GetKeyboardFocus) public func placeholderGetKeyboardFocus() -> Int16 { Int16(unimplementedStatus) }
@c(GetLastUserEventTime) public func placeholderGetLastUserEventTime() { notImplemented("GetLastUserEventTime") }
@c(GetListActive) public func placeholderGetListActive() { notImplemented("GetListActive") }
@c(GetListCellIndent) public func placeholderGetListCellIndent() { notImplemented("GetListCellIndent") }
@c(GetListCellSize) public func placeholderGetListCellSize() { notImplemented("GetListCellSize") }
@c(GetListClickLocation) public func placeholderGetListClickLocation() { notImplemented("GetListClickLocation") }
@c(GetListClickLoop) public func placeholderGetListClickLoop() { notImplemented("GetListClickLoop") }
@c(GetListClickTime) public func placeholderGetListClickTime() { notImplemented("GetListClickTime") }
@c(GetListDataBounds) public func placeholderGetListDataBounds() { notImplemented("GetListDataBounds") }
@c(GetListDataHandle) public func placeholderGetListDataHandle() { notImplemented("GetListDataHandle") }
@c(GetListDefinition) public func placeholderGetListDefinition() { notImplemented("GetListDefinition") }
@c(GetListFlags) public func placeholderGetListFlags() { notImplemented("GetListFlags") }
@c(GetListHorizontalScrollBar) public func placeholderGetListHorizontalScrollBar() { notImplemented("GetListHorizontalScrollBar") }
@c(GetListMouseLocation) public func placeholderGetListMouseLocation() { notImplemented("GetListMouseLocation") }
@c(GetListPort) public func placeholderGetListPort() { notImplemented("GetListPort") }
@c(GetListRefCon) public func placeholderGetListRefCon() { notImplemented("GetListRefCon") }
@c(GetListSelectionFlags) public func placeholderGetListSelectionFlags() { notImplemented("GetListSelectionFlags") }
@c(GetListUserHandle) public func placeholderGetListUserHandle() { notImplemented("GetListUserHandle") }
@c(GetListVerticalScrollBar) public func placeholderGetListVerticalScrollBar() { notImplemented("GetListVerticalScrollBar") }
@c(GetListViewBounds) public func placeholderGetListViewBounds() { notImplemented("GetListViewBounds") }
@c(GetListVisibleCells) public func placeholderGetListVisibleCells() { notImplemented("GetListVisibleCells") }
@c(GetMBarHeight) public func placeholderGetMBarHeight() { notImplemented("GetMBarHeight") }
@c(GetMCEntry) public func placeholderGetMCEntry() { notImplemented("GetMCEntry") }
@c(GetMCInfo) public func placeholderGetMCInfo() { notImplemented("GetMCInfo") }
@c(GetMenu) public func placeholderGetMenu() { notImplemented("GetMenu") }
@c(GetMenuAttributes) public func placeholderGetMenuAttributes() -> Int32 { unimplementedStatus }
@c(GetMenuBar) public func placeholderGetMenuBar() { notImplemented("GetMenuBar") }
@c(GetMenuCommandMark) public func placeholderGetMenuCommandMark() -> Int32 { unimplementedStatus }
@c(GetMenuCommandProperty) public func placeholderGetMenuCommandProperty() -> Int32 { unimplementedStatus }
@c(GetMenuCommandPropertySize) public func placeholderGetMenuCommandPropertySize() -> Int32 { unimplementedStatus }
@c(GetMenuDefinition) public func placeholderGetMenuDefinition() -> Int32 { unimplementedStatus }
@c(GetMenuEventTarget) public func placeholderGetMenuEventTarget() { notImplemented("GetMenuEventTarget") }
@c(GetMenuExcludesMarkColumn) public func placeholderGetMenuExcludesMarkColumn() { notImplemented("GetMenuExcludesMarkColumn") }
@c(GetMenuFont) public func placeholderGetMenuFont() -> Int32 { unimplementedStatus }
@c(GetMenuHandle) public func placeholderGetMenuHandle() { notImplemented("GetMenuHandle") }
@c(GetMenuHeight) public func placeholderGetMenuHeight() { notImplemented("GetMenuHeight") }
@c(GetMenuID) public func placeholderGetMenuID() { notImplemented("GetMenuID") }
@c(GetMenuItemAttributes) public func placeholderGetMenuItemAttributes() -> Int32 { unimplementedStatus }
@c(GetMenuItemCommandID) public func placeholderGetMenuItemCommandID() -> Int16 { Int16(unimplementedStatus) }
@c(GetMenuItemCommandKey) public func placeholderGetMenuItemCommandKey() -> Int32 { unimplementedStatus }
@c(GetMenuItemFontID) public func placeholderGetMenuItemFontID() -> Int16 { Int16(unimplementedStatus) }
@c(GetMenuItemHierarchicalID) public func placeholderGetMenuItemHierarchicalID() -> Int16 { Int16(unimplementedStatus) }
@c(GetMenuItemHierarchicalMenu) public func placeholderGetMenuItemHierarchicalMenu() -> Int32 { unimplementedStatus }
@c(GetMenuItemIconHandle) public func placeholderGetMenuItemIconHandle() -> Int16 { Int16(unimplementedStatus) }
@c(GetMenuItemIndent) public func placeholderGetMenuItemIndent() -> Int32 { unimplementedStatus }
@c(GetMenuItemKeyGlyph) public func placeholderGetMenuItemKeyGlyph() -> Int16 { Int16(unimplementedStatus) }
@c(GetMenuItemModifiers) public func placeholderGetMenuItemModifiers() -> Int16 { Int16(unimplementedStatus) }
@c(GetMenuItemProperty) public func placeholderGetMenuItemProperty() -> Int32 { unimplementedStatus }
@c(GetMenuItemPropertyAttributes) public func placeholderGetMenuItemPropertyAttributes() -> Int32 { unimplementedStatus }
@c(GetMenuItemPropertySize) public func placeholderGetMenuItemPropertySize() -> Int32 { unimplementedStatus }
@c(GetMenuItemRefCon) public func placeholderGetMenuItemRefCon() -> Int16 { Int16(unimplementedStatus) }
@c(GetMenuItemText) public func placeholderGetMenuItemText() { notImplemented("GetMenuItemText") }
@c(GetMenuItemTextEncoding) public func placeholderGetMenuItemTextEncoding() -> Int16 { Int16(unimplementedStatus) }
@c(GetMenuRetainCount) public func placeholderGetMenuRetainCount() { notImplemented("GetMenuRetainCount") }
@c(GetMenuTitle) public func placeholderGetMenuTitle() { notImplemented("GetMenuTitle") }
@c(GetMenuTitleIcon) public func placeholderGetMenuTitleIcon() -> Int32 { unimplementedStatus }
@c(GetMenuType) public func placeholderGetMenuType() -> Int32 { unimplementedStatus }
@c(GetMenuWidth) public func placeholderGetMenuWidth() { notImplemented("GetMenuWidth") }
@c(GetModalDialogEventMask) public func placeholderGetModalDialogEventMask() -> Int32 { unimplementedStatus }
@c(GetMouse) public func placeholderGetMouse() { notImplemented("GetMouse") }
@c(GetMouseTrackingRegionID) public func placeholderGetMouseTrackingRegionID() -> Int32 { unimplementedStatus }
@c(GetMouseTrackingRegionRefCon) public func placeholderGetMouseTrackingRegionRefCon() -> Int32 { unimplementedStatus }
@c(GetNewCWindow) public func placeholderGetNewCWindow() { notImplemented("GetNewCWindow") }
@c(GetNewControl) public func placeholderGetNewControl() { notImplemented("GetNewControl") }
@c(GetNewDialog) public func placeholderGetNewDialog() { notImplemented("GetNewDialog") }
@c(GetNewMBar) public func placeholderGetNewMBar() { notImplemented("GetNewMBar") }
@c(GetNewWindow) public func placeholderGetNewWindow() { notImplemented("GetNewWindow") }
@c(GetNextEvent) public func placeholderGetNextEvent() { notImplemented("GetNextEvent") }
@c(GetNextWindow) public func placeholderGetNextWindow() { notImplemented("GetNextWindow") }
@c(GetNextWindowOfClass) public func placeholderGetNextWindowOfClass() { notImplemented("GetNextWindowOfClass") }
@c(GetParamText) public func placeholderGetParamText() { notImplemented("GetParamText") }
@c(GetPathFromTranslationDialog) public func placeholderGetPathFromTranslationDialog() -> Int16 { Int16(unimplementedStatus) }
@c(GetPreviousWindow) public func placeholderGetPreviousWindow() { notImplemented("GetPreviousWindow") }
@c(GetRootControl) public func placeholderGetRootControl() -> Int16 { Int16(unimplementedStatus) }
@c(GetScrapByName) public func placeholderGetScrapByName() -> Int32 { unimplementedStatus }
@c(GetScrapFlavorCount) public func placeholderGetScrapFlavorCount() -> Int32 { unimplementedStatus }
@c(GetScrapFlavorData) public func placeholderGetScrapFlavorData() -> Int32 { unimplementedStatus }
@c(GetScrapFlavorFlags) public func placeholderGetScrapFlavorFlags() -> Int32 { unimplementedStatus }
@c(GetScrapFlavorInfoList) public func placeholderGetScrapFlavorInfoList() -> Int32 { unimplementedStatus }
@c(GetScrapFlavorSize) public func placeholderGetScrapFlavorSize() -> Int32 { unimplementedStatus }
@c(GetScriptLanguageSupport) public func placeholderGetScriptLanguageSupport() { notImplemented("GetScriptLanguageSupport") }
@c(GetServiceList) public func placeholderGetServiceList() -> Int16 { Int16(unimplementedStatus) }
@c(GetSheetWindowParent) public func placeholderGetSheetWindowParent() -> Int32 { unimplementedStatus }
@c(GetStandardAlertDefaultParams) public func placeholderGetStandardAlertDefaultParams() -> Int32 { unimplementedStatus }
@c(GetStandardDropLocation) public func placeholderGetStandardDropLocation() -> Int32 { unimplementedStatus }
@c(GetStdFilterProc) public func placeholderGetStdFilterProc() -> Int16 { Int16(unimplementedStatus) }
@c(GetSuperControl) public func placeholderGetSuperControl() -> Int16 { Int16(unimplementedStatus) }
@c(GetTSMTEDialogDocumentID) public func placeholderGetTSMTEDialogDocumentID() { notImplemented("GetTSMTEDialogDocumentID") }
@c(GetTSMTEDialogTSMTERecHandle) public func placeholderGetTSMTEDialogTSMTERecHandle() { notImplemented("GetTSMTEDialogTSMTERecHandle") }
@c(GetTabContentRect) public func placeholderGetTabContentRect() -> Int16 { Int16(unimplementedStatus) }
@c(GetTextAndEncodingFromCFString) public func placeholderGetTextAndEncodingFromCFString() -> Int32 { unimplementedStatus }
@c(GetTextServiceLanguage) public func placeholderGetTextServiceLanguage() -> Int16 { Int16(unimplementedStatus) }
@c(GetTextServiceMenu) public func placeholderGetTextServiceMenu() { notImplemented("GetTextServiceMenu") }
@c(GetTextServiceProperty) public func placeholderGetTextServiceProperty() { notImplemented("GetTextServiceProperty") }
@c(GetTheme) public func placeholderGetTheme() -> Int32 { unimplementedStatus }
@c(GetThemeAccentColors) public func placeholderGetThemeAccentColors() -> Int32 { unimplementedStatus }
@c(GetThemeBrushAsColor) public func placeholderGetThemeBrushAsColor() -> Int32 { unimplementedStatus }
@c(GetThemeButtonBackgroundBounds) public func placeholderGetThemeButtonBackgroundBounds() -> Int32 { unimplementedStatus }
@c(GetThemeButtonContentBounds) public func placeholderGetThemeButtonContentBounds() -> Int32 { unimplementedStatus }
@c(GetThemeButtonRegion) public func placeholderGetThemeButtonRegion() -> Int32 { unimplementedStatus }
@c(GetThemeCheckBoxStyle) public func placeholderGetThemeCheckBoxStyle() -> Int32 { unimplementedStatus }
@c(GetThemeDrawingState) public func placeholderGetThemeDrawingState() -> Int32 { unimplementedStatus }
@c(GetThemeFont) public func placeholderGetThemeFont() -> Int32 { unimplementedStatus }
@c(GetThemeMenuBackgroundRegion) public func placeholderGetThemeMenuBackgroundRegion() -> Int32 { unimplementedStatus }
@c(GetThemeMenuBarHeight) public func placeholderGetThemeMenuBarHeight() -> Int32 { unimplementedStatus }
@c(GetThemeScrollBarArrowStyle) public func placeholderGetThemeScrollBarArrowStyle() -> Int32 { unimplementedStatus }
@c(GetThemeScrollBarThumbStyle) public func placeholderGetThemeScrollBarThumbStyle() -> Int32 { unimplementedStatus }
@c(GetThemeScrollBarTrackRect) public func placeholderGetThemeScrollBarTrackRect() -> Int32 { unimplementedStatus }
@c(GetThemeStandaloneGrowBoxBounds) public func placeholderGetThemeStandaloneGrowBoxBounds() -> Int32 { unimplementedStatus }
@c(GetThemeTabRegion) public func placeholderGetThemeTabRegion() -> Int32 { unimplementedStatus }
@c(GetThemeTextColor) public func placeholderGetThemeTextColor() -> Int32 { unimplementedStatus }
@c(GetThemeTextDimensions) public func placeholderGetThemeTextDimensions() -> Int32 { unimplementedStatus }
@c(GetThemeTextShadowOutset) public func placeholderGetThemeTextShadowOutset() -> Int32 { unimplementedStatus }
@c(GetThemeTrackBounds) public func placeholderGetThemeTrackBounds() -> Int32 { unimplementedStatus }
@c(GetThemeTrackDragRect) public func placeholderGetThemeTrackDragRect() -> Int32 { unimplementedStatus }
@c(GetThemeTrackLiveValue) public func placeholderGetThemeTrackLiveValue() -> Int32 { unimplementedStatus }
@c(GetThemeTrackThumbPositionFromOffset) public func placeholderGetThemeTrackThumbPositionFromOffset() -> Int32 { unimplementedStatus }
@c(GetThemeTrackThumbPositionFromRegion) public func placeholderGetThemeTrackThumbPositionFromRegion() -> Int32 { unimplementedStatus }
@c(GetThemeTrackThumbRgn) public func placeholderGetThemeTrackThumbRgn() -> Int32 { unimplementedStatus }
@c(GetThemeWindowRegion) public func placeholderGetThemeWindowRegion() -> Int32 { unimplementedStatus }
@c(GetThemeWindowRegionHit) public func placeholderGetThemeWindowRegionHit() { notImplemented("GetThemeWindowRegionHit") }
@c(GetTranslationExtensionName) public func placeholderGetTranslationExtensionName() -> Int16 { Int16(unimplementedStatus) }
@c(GetUserFocusEventTarget) public func placeholderGetUserFocusEventTarget() { notImplemented("GetUserFocusEventTarget") }
@c(GetUserFocusWindow) public func placeholderGetUserFocusWindow() { notImplemented("GetUserFocusWindow") }
@c(GetWRefCon) public func placeholderGetWRefCon() { notImplemented("GetWRefCon") }
@c(GetWTitle) public func placeholderGetWTitle() { notImplemented("GetWTitle") }
@c(GetWVariant) public func placeholderGetWVariant() { notImplemented("GetWVariant") }
@c(GetWindowActivationScope) public func placeholderGetWindowActivationScope() -> Int32 { unimplementedStatus }
@c(GetWindowAlpha) public func placeholderGetWindowAlpha() -> Int32 { unimplementedStatus }
@c(GetWindowAttributes) public func placeholderGetWindowAttributes() -> Int32 { unimplementedStatus }
@c(GetWindowBounds) public func placeholderGetWindowBounds() -> Int32 { unimplementedStatus }
@c(GetWindowCancelButton) public func placeholderGetWindowCancelButton() -> Int32 { unimplementedStatus }
@c(GetWindowClass) public func placeholderGetWindowClass() -> Int32 { unimplementedStatus }
@c(GetWindowContentColor) public func placeholderGetWindowContentColor() -> Int32 { unimplementedStatus }
@c(GetWindowContentPattern) public func placeholderGetWindowContentPattern() -> Int32 { unimplementedStatus }
@c(GetWindowDefaultButton) public func placeholderGetWindowDefaultButton() -> Int32 { unimplementedStatus }
@c(GetWindowDockTileMenu) public func placeholderGetWindowDockTileMenu() { notImplemented("GetWindowDockTileMenu") }
@c(GetWindowEventTarget) public func placeholderGetWindowEventTarget() { notImplemented("GetWindowEventTarget") }
@c(GetWindowFeatures) public func placeholderGetWindowFeatures() -> Int32 { unimplementedStatus }
@c(GetWindowFromPort) public func placeholderGetWindowFromPort() { notImplemented("GetWindowFromPort") }
@c(GetWindowGreatestAreaDevice) public func placeholderGetWindowGreatestAreaDevice() -> Int32 { unimplementedStatus }
@c(GetWindowGroup) public func placeholderGetWindowGroup() { notImplemented("GetWindowGroup") }
@c(GetWindowGroupAttributes) public func placeholderGetWindowGroupAttributes() -> Int32 { unimplementedStatus }
@c(GetWindowGroupContents) public func placeholderGetWindowGroupContents() -> Int32 { unimplementedStatus }
@c(GetWindowGroupLevel) public func placeholderGetWindowGroupLevel() -> Int32 { unimplementedStatus }
@c(GetWindowGroupLevelOfType) public func placeholderGetWindowGroupLevelOfType() -> Int32 { unimplementedStatus }
@c(GetWindowGroupOfClass) public func placeholderGetWindowGroupOfClass() { notImplemented("GetWindowGroupOfClass") }
@c(GetWindowGroupOwner) public func placeholderGetWindowGroupOwner() { notImplemented("GetWindowGroupOwner") }
@c(GetWindowGroupParent) public func placeholderGetWindowGroupParent() { notImplemented("GetWindowGroupParent") }
@c(GetWindowGroupRetainCount) public func placeholderGetWindowGroupRetainCount() { notImplemented("GetWindowGroupRetainCount") }
@c(GetWindowGroupSibling) public func placeholderGetWindowGroupSibling() { notImplemented("GetWindowGroupSibling") }
@c(GetWindowIdealUserState) public func placeholderGetWindowIdealUserState() -> Int32 { unimplementedStatus }
@c(GetWindowIndex) public func placeholderGetWindowIndex() -> Int32 { unimplementedStatus }
@c(GetWindowKind) public func placeholderGetWindowKind() { notImplemented("GetWindowKind") }
@c(GetWindowList) public func placeholderGetWindowList() { notImplemented("GetWindowList") }
@c(GetWindowModality) public func placeholderGetWindowModality() -> Int32 { unimplementedStatus }
@c(GetWindowOwnerCount) public func placeholderGetWindowOwnerCount() -> Int32 { unimplementedStatus }
@c(GetWindowPic) public func placeholderGetWindowPic() { notImplemented("GetWindowPic") }
@c(GetWindowPort) public func placeholderGetWindowPort() { notImplemented("GetWindowPort") }
@c(GetWindowPortBounds) public func placeholderGetWindowPortBounds() { notImplemented("GetWindowPortBounds") }
@c(GetWindowProperty) public func placeholderGetWindowProperty() -> Int32 { unimplementedStatus }
@c(GetWindowPropertyAttributes) public func placeholderGetWindowPropertyAttributes() -> Int32 { unimplementedStatus }
@c(GetWindowPropertySize) public func placeholderGetWindowPropertySize() -> Int32 { unimplementedStatus }
@c(GetWindowProxyAlias) public func placeholderGetWindowProxyAlias() -> Int32 { unimplementedStatus }
@c(GetWindowProxyFSSpec) public func placeholderGetWindowProxyFSSpec() -> Int32 { unimplementedStatus }
@c(GetWindowProxyIcon) public func placeholderGetWindowProxyIcon() -> Int32 { unimplementedStatus }
@c(GetWindowRegion) public func placeholderGetWindowRegion() -> Int32 { unimplementedStatus }
@c(GetWindowResizeLimits) public func placeholderGetWindowResizeLimits() -> Int32 { unimplementedStatus }
@c(GetWindowRetainCount) public func placeholderGetWindowRetainCount() { notImplemented("GetWindowRetainCount") }
@c(GetWindowStandardState) public func placeholderGetWindowStandardState() { notImplemented("GetWindowStandardState") }
@c(GetWindowStructurePort) public func placeholderGetWindowStructurePort() { notImplemented("GetWindowStructurePort") }
@c(GetWindowStructureWidths) public func placeholderGetWindowStructureWidths() -> Int32 { unimplementedStatus }
@c(GetWindowToolbar) public func placeholderGetWindowToolbar() -> Int32 { unimplementedStatus }
@c(GetWindowUserState) public func placeholderGetWindowUserState() { notImplemented("GetWindowUserState") }
@c(GetWindowWidgetHilite) public func placeholderGetWindowWidgetHilite() -> Int32 { unimplementedStatus }
@c(GrowWindow) public func placeholderGrowWindow() { notImplemented("GrowWindow") }
@c(HIAboutBox) public func placeholderHIAboutBox() -> Int32 { unimplementedStatus }
@c(HIApplicationCreateDockTileContext) public func placeholderHIApplicationCreateDockTileContext() { notImplemented("HIApplicationCreateDockTileContext") }
@c(HIApplicationGetCurrent) public func placeholderHIApplicationGetCurrent() { notImplemented("HIApplicationGetCurrent") }
@c(HIApplicationGetFocus) public func placeholderHIApplicationGetFocus() { notImplemented("HIApplicationGetFocus") }
@c(HIArchiveCopyDecodedCFType) public func placeholderHIArchiveCopyDecodedCFType() -> Int32 { unimplementedStatus }
@c(HIArchiveCopyEncodedData) public func placeholderHIArchiveCopyEncodedData() -> Int32 { unimplementedStatus }
@c(HIArchiveCreateForDecoding) public func placeholderHIArchiveCreateForDecoding() -> Int32 { unimplementedStatus }
@c(HIArchiveCreateForEncoding) public func placeholderHIArchiveCreateForEncoding() -> Int32 { unimplementedStatus }
@c(HIArchiveDecodeBoolean) public func placeholderHIArchiveDecodeBoolean() -> Int32 { unimplementedStatus }
@c(HIArchiveDecodeNumber) public func placeholderHIArchiveDecodeNumber() -> Int32 { unimplementedStatus }
@c(HIArchiveEncodeBoolean) public func placeholderHIArchiveEncodeBoolean() -> Int32 { unimplementedStatus }
@c(HIArchiveEncodeCFType) public func placeholderHIArchiveEncodeCFType() -> Int32 { unimplementedStatus }
@c(HIArchiveEncodeNumber) public func placeholderHIArchiveEncodeNumber() -> Int32 { unimplementedStatus }
@c(HIArchiveGetTypeID) public func placeholderHIArchiveGetTypeID() { notImplemented("HIArchiveGetTypeID") }
@c(HIComboBoxAppendTextItem) public func placeholderHIComboBoxAppendTextItem() -> Int32 { unimplementedStatus }
@c(HIComboBoxChangeAttributes) public func placeholderHIComboBoxChangeAttributes() -> Int32 { unimplementedStatus }
@c(HIComboBoxCopyTextItemAtIndex) public func placeholderHIComboBoxCopyTextItemAtIndex() -> Int32 { unimplementedStatus }
@c(HIComboBoxCreate) public func placeholderHIComboBoxCreate() -> Int32 { unimplementedStatus }
@c(HIComboBoxGetAttributes) public func placeholderHIComboBoxGetAttributes() -> Int32 { unimplementedStatus }
@c(HIComboBoxGetItemCount) public func placeholderHIComboBoxGetItemCount() { notImplemented("HIComboBoxGetItemCount") }
@c(HIComboBoxInsertTextItemAtIndex) public func placeholderHIComboBoxInsertTextItemAtIndex() -> Int32 { unimplementedStatus }
@c(HIComboBoxIsListVisible) public func placeholderHIComboBoxIsListVisible() { notImplemented("HIComboBoxIsListVisible") }
@c(HIComboBoxRemoveItemAtIndex) public func placeholderHIComboBoxRemoveItemAtIndex() -> Int32 { unimplementedStatus }
@c(HIComboBoxSetListVisible) public func placeholderHIComboBoxSetListVisible() -> Int32 { unimplementedStatus }
@c(HICopyAccessibilityActionDescription) public func placeholderHICopyAccessibilityActionDescription() { notImplemented("HICopyAccessibilityActionDescription") }
@c(HICopyAccessibilityRoleDescription) public func placeholderHICopyAccessibilityRoleDescription() { notImplemented("HICopyAccessibilityRoleDescription") }
@c(HICreateTransformedCGImage) public func placeholderHICreateTransformedCGImage() -> Int32 { unimplementedStatus }
@c(HIDisclosureTriangleGetDisplaysTitle) public func placeholderHIDisclosureTriangleGetDisplaysTitle() { notImplemented("HIDisclosureTriangleGetDisplaysTitle") }
@c(HIDisclosureTriangleSetDisplaysTitle) public func placeholderHIDisclosureTriangleSetDisplaysTitle() -> Int32 { unimplementedStatus }
@c(HIGetScaleFactor) public func placeholderHIGetScaleFactor() { notImplemented("HIGetScaleFactor") }
@c(HIGrowBoxViewIsTransparent) public func placeholderHIGrowBoxViewIsTransparent() { notImplemented("HIGrowBoxViewIsTransparent") }
@c(HIGrowBoxViewSetTransparent) public func placeholderHIGrowBoxViewSetTransparent() -> Int32 { unimplementedStatus }
@c(HIImageViewCopyImage) public func placeholderHIImageViewCopyImage() { notImplemented("HIImageViewCopyImage") }
@c(HIImageViewCreate) public func placeholderHIImageViewCreate() -> Int32 { unimplementedStatus }
@c(HIImageViewGetAlpha) public func placeholderHIImageViewGetAlpha() { notImplemented("HIImageViewGetAlpha") }
@c(HIImageViewGetAutoTransform) public func placeholderHIImageViewGetAutoTransform() { notImplemented("HIImageViewGetAutoTransform") }
@c(HIImageViewGetScaleToFit) public func placeholderHIImageViewGetScaleToFit() { notImplemented("HIImageViewGetScaleToFit") }
@c(HIImageViewIsOpaque) public func placeholderHIImageViewIsOpaque() { notImplemented("HIImageViewIsOpaque") }
@c(HIImageViewSetAlpha) public func placeholderHIImageViewSetAlpha() -> Int32 { unimplementedStatus }
@c(HIImageViewSetAutoTransform) public func placeholderHIImageViewSetAutoTransform() -> Int32 { unimplementedStatus }
@c(HIImageViewSetImage) public func placeholderHIImageViewSetImage() -> Int32 { unimplementedStatus }
@c(HIImageViewSetOpaque) public func placeholderHIImageViewSetOpaque() -> Int32 { unimplementedStatus }
@c(HIImageViewSetScaleToFit) public func placeholderHIImageViewSetScaleToFit() -> Int32 { unimplementedStatus }
@c(HIMenuCopyAttributedItemText) public func placeholderHIMenuCopyAttributedItemText() -> Int32 { unimplementedStatus }
@c(HIMenuCopyFont) public func placeholderHIMenuCopyFont() -> Int32 { unimplementedStatus }
@c(HIMenuCopyItemViewClass) public func placeholderHIMenuCopyItemViewClass() -> Int32 { unimplementedStatus }
@c(HIMenuCopyParents) public func placeholderHIMenuCopyParents() -> Int32 { unimplementedStatus }
@c(HIMenuGetContentView) public func placeholderHIMenuGetContentView() -> Int32 { unimplementedStatus }
@c(HIMenuGetItemView) public func placeholderHIMenuGetItemView() -> Int32 { unimplementedStatus }
@c(HIMenuItemViewCancelMenuTracking) public func placeholderHIMenuItemViewCancelMenuTracking() -> Int32 { unimplementedStatus }
@c(HIMenuItemViewGetEnclosingMenuItem) public func placeholderHIMenuItemViewGetEnclosingMenuItem() { notImplemented("HIMenuItemViewGetEnclosingMenuItem") }
@c(HIMenuSetAttributedItemText) public func placeholderHIMenuSetAttributedItemText() -> Int32 { unimplementedStatus }
@c(HIMenuSetFont) public func placeholderHIMenuSetFont() -> Int32 { unimplementedStatus }
@c(HIMenuSetItemViewClass) public func placeholderHIMenuSetItemViewClass() -> Int32 { unimplementedStatus }
@c(HIMenuSetSelection) public func placeholderHIMenuSetSelection() -> Int32 { unimplementedStatus }
@c(HIMenuViewGetMenu) public func placeholderHIMenuViewGetMenu() { notImplemented("HIMenuViewGetMenu") }
@c(HIObjectCopyCustomArchiveData) public func placeholderHIObjectCopyCustomArchiveData() -> Int32 { unimplementedStatus }
@c(HIObjectIsAccessibilityIgnored) public func placeholderHIObjectIsAccessibilityIgnored() { notImplemented("HIObjectIsAccessibilityIgnored") }
@c(HIObjectOverrideAccessibilityContainment) public func placeholderHIObjectOverrideAccessibilityContainment() -> Int32 { unimplementedStatus }
@c(HIObjectSetAccessibilityIgnored) public func placeholderHIObjectSetAccessibilityIgnored() -> Int32 { unimplementedStatus }
@c(HIObjectSetArchivingIgnored) public func placeholderHIObjectSetArchivingIgnored() -> Int32 { unimplementedStatus }
@c(HIObjectSetAuxiliaryAccessibilityAttribute) public func placeholderHIObjectSetAuxiliaryAccessibilityAttribute() -> Int32 { unimplementedStatus }
@c(HIObjectSetCustomArchiveData) public func placeholderHIObjectSetCustomArchiveData() -> Int32 { unimplementedStatus }
@c(HIScrollViewCanNavigate) public func placeholderHIScrollViewCanNavigate() { notImplemented("HIScrollViewCanNavigate") }
@c(HIScrollViewCreate) public func placeholderHIScrollViewCreate() -> Int32 { unimplementedStatus }
@c(HIScrollViewGetScrollBarAutoHide) public func placeholderHIScrollViewGetScrollBarAutoHide() { notImplemented("HIScrollViewGetScrollBarAutoHide") }
@c(HIScrollViewNavigate) public func placeholderHIScrollViewNavigate() -> Int32 { unimplementedStatus }
@c(HIScrollViewSetScrollBarAutoHide) public func placeholderHIScrollViewSetScrollBarAutoHide() -> Int32 { unimplementedStatus }
@c(HISearchFieldChangeAttributes) public func placeholderHISearchFieldChangeAttributes() -> Int32 { unimplementedStatus }
@c(HISearchFieldCopyDescriptiveText) public func placeholderHISearchFieldCopyDescriptiveText() -> Int32 { unimplementedStatus }
@c(HISearchFieldCreate) public func placeholderHISearchFieldCreate() -> Int32 { unimplementedStatus }
@c(HISearchFieldGetAttributes) public func placeholderHISearchFieldGetAttributes() -> Int32 { unimplementedStatus }
@c(HISearchFieldGetSearchMenu) public func placeholderHISearchFieldGetSearchMenu() -> Int32 { unimplementedStatus }
@c(HISearchFieldSetDescriptiveText) public func placeholderHISearchFieldSetDescriptiveText() -> Int32 { unimplementedStatus }
@c(HISearchFieldSetSearchMenu) public func placeholderHISearchFieldSetSearchMenu() -> Int32 { unimplementedStatus }
@c(HISegmentedViewChangeSegmentAttributes) public func placeholderHISegmentedViewChangeSegmentAttributes() -> Int32 { unimplementedStatus }
@c(HISegmentedViewCopySegmentImage) public func placeholderHISegmentedViewCopySegmentImage() -> Int32 { unimplementedStatus }
@c(HISegmentedViewCopySegmentLabel) public func placeholderHISegmentedViewCopySegmentLabel() -> Int32 { unimplementedStatus }
@c(HISegmentedViewCreate) public func placeholderHISegmentedViewCreate() -> Int32 { unimplementedStatus }
@c(HISegmentedViewGetSegmentAttributes) public func placeholderHISegmentedViewGetSegmentAttributes() { notImplemented("HISegmentedViewGetSegmentAttributes") }
@c(HISegmentedViewGetSegmentBehavior) public func placeholderHISegmentedViewGetSegmentBehavior() { notImplemented("HISegmentedViewGetSegmentBehavior") }
@c(HISegmentedViewGetSegmentCommand) public func placeholderHISegmentedViewGetSegmentCommand() { notImplemented("HISegmentedViewGetSegmentCommand") }
@c(HISegmentedViewGetSegmentContentWidth) public func placeholderHISegmentedViewGetSegmentContentWidth() { notImplemented("HISegmentedViewGetSegmentContentWidth") }
@c(HISegmentedViewGetSegmentCount) public func placeholderHISegmentedViewGetSegmentCount() { notImplemented("HISegmentedViewGetSegmentCount") }
@c(HISegmentedViewGetSegmentImageContentType) public func placeholderHISegmentedViewGetSegmentImageContentType() { notImplemented("HISegmentedViewGetSegmentImageContentType") }
@c(HISegmentedViewGetSegmentValue) public func placeholderHISegmentedViewGetSegmentValue() { notImplemented("HISegmentedViewGetSegmentValue") }
@c(HISegmentedViewIsSegmentEnabled) public func placeholderHISegmentedViewIsSegmentEnabled() { notImplemented("HISegmentedViewIsSegmentEnabled") }
@c(HISegmentedViewSetSegmentBehavior) public func placeholderHISegmentedViewSetSegmentBehavior() -> Int32 { unimplementedStatus }
@c(HISegmentedViewSetSegmentCommand) public func placeholderHISegmentedViewSetSegmentCommand() -> Int32 { unimplementedStatus }
@c(HISegmentedViewSetSegmentContentWidth) public func placeholderHISegmentedViewSetSegmentContentWidth() -> Int32 { unimplementedStatus }
@c(HISegmentedViewSetSegmentCount) public func placeholderHISegmentedViewSetSegmentCount() -> Int32 { unimplementedStatus }
@c(HISegmentedViewSetSegmentEnabled) public func placeholderHISegmentedViewSetSegmentEnabled() -> Int32 { unimplementedStatus }
@c(HISegmentedViewSetSegmentImage) public func placeholderHISegmentedViewSetSegmentImage() -> Int32 { unimplementedStatus }
@c(HISegmentedViewSetSegmentLabel) public func placeholderHISegmentedViewSetSegmentLabel() -> Int32 { unimplementedStatus }
@c(HISegmentedViewSetSegmentValue) public func placeholderHISegmentedViewSetSegmentValue() -> Int32 { unimplementedStatus }
@c(HISliderGetThumbOrientation) public func placeholderHISliderGetThumbOrientation() { notImplemented("HISliderGetThumbOrientation") }
@c(HISliderGetTickMarkCount) public func placeholderHISliderGetTickMarkCount() { notImplemented("HISliderGetTickMarkCount") }
@c(HISliderSetThumbOrientation) public func placeholderHISliderSetThumbOrientation() -> Int32 { unimplementedStatus }
@c(HISliderSetTickMarkCount) public func placeholderHISliderSetTickMarkCount() -> Int32 { unimplementedStatus }
@c(HITextViewCopyBackgroundColor) public func placeholderHITextViewCopyBackgroundColor() -> Int32 { unimplementedStatus }
@c(HITextViewCreate) public func placeholderHITextViewCreate() -> Int32 { unimplementedStatus }
@c(HITextViewGetTXNObject) public func placeholderHITextViewGetTXNObject() { notImplemented("HITextViewGetTXNObject") }
@c(HITextViewSetBackgroundColor) public func placeholderHITextViewSetBackgroundColor() -> Int32 { unimplementedStatus }
@c(HIToolbarAppendItem) public func placeholderHIToolbarAppendItem() -> Int32 { unimplementedStatus }
@c(HIToolbarChangeAttributes) public func placeholderHIToolbarChangeAttributes() -> Int32 { unimplementedStatus }
@c(HIToolbarCopyIdentifier) public func placeholderHIToolbarCopyIdentifier() -> Int32 { unimplementedStatus }
@c(HIToolbarCopyItems) public func placeholderHIToolbarCopyItems() -> Int32 { unimplementedStatus }
@c(HIToolbarCreate) public func placeholderHIToolbarCreate() -> Int32 { unimplementedStatus }
@c(HIToolbarCreateItemWithIdentifier) public func placeholderHIToolbarCreateItemWithIdentifier() -> Int32 { unimplementedStatus }
@c(HIToolbarGetAttributes) public func placeholderHIToolbarGetAttributes() -> Int32 { unimplementedStatus }
@c(HIToolbarGetDelegate) public func placeholderHIToolbarGetDelegate() { notImplemented("HIToolbarGetDelegate") }
@c(HIToolbarGetDisplayMode) public func placeholderHIToolbarGetDisplayMode() -> Int32 { unimplementedStatus }
@c(HIToolbarGetDisplaySize) public func placeholderHIToolbarGetDisplaySize() -> Int32 { unimplementedStatus }
@c(HIToolbarGetSelectedItemInWindow) public func placeholderHIToolbarGetSelectedItemInWindow() -> Int32 { unimplementedStatus }
@c(HIToolbarInsertItemAtIndex) public func placeholderHIToolbarInsertItemAtIndex() -> Int32 { unimplementedStatus }
@c(HIToolbarItemChangeAttributes) public func placeholderHIToolbarItemChangeAttributes() -> Int32 { unimplementedStatus }
@c(HIToolbarItemChangeAttributesInWindow) public func placeholderHIToolbarItemChangeAttributesInWindow() -> Int32 { unimplementedStatus }
@c(HIToolbarItemConfigDataChanged) public func placeholderHIToolbarItemConfigDataChanged() -> Int32 { unimplementedStatus }
@c(HIToolbarItemCopyHelpText) public func placeholderHIToolbarItemCopyHelpText() -> Int32 { unimplementedStatus }
@c(HIToolbarItemCopyIconRef) public func placeholderHIToolbarItemCopyIconRef() -> Int32 { unimplementedStatus }
@c(HIToolbarItemCopyIdentifier) public func placeholderHIToolbarItemCopyIdentifier() -> Int32 { unimplementedStatus }
@c(HIToolbarItemCopyImage) public func placeholderHIToolbarItemCopyImage() -> Int32 { unimplementedStatus }
@c(HIToolbarItemCopyLabel) public func placeholderHIToolbarItemCopyLabel() -> Int32 { unimplementedStatus }
@c(HIToolbarItemCopyMenu) public func placeholderHIToolbarItemCopyMenu() -> Int32 { unimplementedStatus }
@c(HIToolbarItemCreate) public func placeholderHIToolbarItemCreate() -> Int32 { unimplementedStatus }
@c(HIToolbarItemGetAttributes) public func placeholderHIToolbarItemGetAttributes() -> Int32 { unimplementedStatus }
@c(HIToolbarItemGetAttributesInWindow) public func placeholderHIToolbarItemGetAttributesInWindow() -> Int32 { unimplementedStatus }
@c(HIToolbarItemGetCommandID) public func placeholderHIToolbarItemGetCommandID() -> Int32 { unimplementedStatus }
@c(HIToolbarItemGetToolbar) public func placeholderHIToolbarItemGetToolbar() { notImplemented("HIToolbarItemGetToolbar") }
@c(HIToolbarItemIsEnabled) public func placeholderHIToolbarItemIsEnabled() { notImplemented("HIToolbarItemIsEnabled") }
@c(HIToolbarItemSetCommandID) public func placeholderHIToolbarItemSetCommandID() -> Int32 { unimplementedStatus }
@c(HIToolbarItemSetEnabled) public func placeholderHIToolbarItemSetEnabled() -> Int32 { unimplementedStatus }
@c(HIToolbarItemSetHelpText) public func placeholderHIToolbarItemSetHelpText() -> Int32 { unimplementedStatus }
@c(HIToolbarItemSetIconRef) public func placeholderHIToolbarItemSetIconRef() -> Int32 { unimplementedStatus }
@c(HIToolbarItemSetImage) public func placeholderHIToolbarItemSetImage() -> Int32 { unimplementedStatus }
@c(HIToolbarItemSetLabel) public func placeholderHIToolbarItemSetLabel() -> Int32 { unimplementedStatus }
@c(HIToolbarItemSetMenu) public func placeholderHIToolbarItemSetMenu() -> Int32 { unimplementedStatus }
@c(HIToolbarRemoveItemAtIndex) public func placeholderHIToolbarRemoveItemAtIndex() -> Int32 { unimplementedStatus }
@c(HIToolbarSetDelegate) public func placeholderHIToolbarSetDelegate() -> Int32 { unimplementedStatus }
@c(HIToolbarSetDisplayMode) public func placeholderHIToolbarSetDisplayMode() -> Int32 { unimplementedStatus }
@c(HIToolbarSetDisplaySize) public func placeholderHIToolbarSetDisplaySize() -> Int32 { unimplementedStatus }
@c(HIToolbarSetItemsWithIdentifiers) public func placeholderHIToolbarSetItemsWithIdentifiers() -> Int32 { unimplementedStatus }
@c(HIViewAddSubview) public func placeholderHIViewAddSubview() -> Int32 { unimplementedStatus }
@c(HIViewAdvanceFocus) public func placeholderHIViewAdvanceFocus() -> Int32 { unimplementedStatus }
@c(HIViewAdvanceFocusWithOptions) public func placeholderHIViewAdvanceFocusWithOptions() -> Int32 { unimplementedStatus }
@c(HIViewApplyLayout) public func placeholderHIViewApplyLayout() -> Int32 { unimplementedStatus }
@c(HIViewChangeAttributes) public func placeholderHIViewChangeAttributes() -> Int32 { unimplementedStatus }
@c(HIViewChangeFeatures) public func placeholderHIViewChangeFeatures() -> Int32 { unimplementedStatus }
@c(HIViewChangeTrackingArea) public func placeholderHIViewChangeTrackingArea() -> Int32 { unimplementedStatus }
@c(HIViewClick) public func placeholderHIViewClick() -> Int32 { unimplementedStatus }
@c(HIViewConvertPoint) public func placeholderHIViewConvertPoint() -> Int32 { unimplementedStatus }
@c(HIViewConvertRect) public func placeholderHIViewConvertRect() -> Int32 { unimplementedStatus }
@c(HIViewConvertRegion) public func placeholderHIViewConvertRegion() -> Int32 { unimplementedStatus }
@c(HIViewCopyImageContentWithSize) public func placeholderHIViewCopyImageContentWithSize() -> Int32 { unimplementedStatus }
@c(HIViewCopyShape) public func placeholderHIViewCopyShape() -> Int32 { unimplementedStatus }
@c(HIViewCopyText) public func placeholderHIViewCopyText() { notImplemented("HIViewCopyText") }
@c(HIViewCountSubviews) public func placeholderHIViewCountSubviews() { notImplemented("HIViewCountSubviews") }
@c(HIViewCreateOffscreenImage) public func placeholderHIViewCreateOffscreenImage() -> Int32 { unimplementedStatus }
@c(HIViewDisposeTrackingArea) public func placeholderHIViewDisposeTrackingArea() -> Int32 { unimplementedStatus }
@c(HIViewDrawCGImage) public func placeholderHIViewDrawCGImage() -> Int32 { unimplementedStatus }
@c(HIViewFindByID) public func placeholderHIViewFindByID() -> Int32 { unimplementedStatus }
@c(HIViewFlashDirtyArea) public func placeholderHIViewFlashDirtyArea() -> Int32 { unimplementedStatus }
@c(HIViewGetAttributes) public func placeholderHIViewGetAttributes() -> Int32 { unimplementedStatus }
@c(HIViewGetBounds) public func placeholderHIViewGetBounds() -> Int32 { unimplementedStatus }
@c(HIViewGetCommandID) public func placeholderHIViewGetCommandID() -> Int32 { unimplementedStatus }
@c(HIViewGetEventTarget) public func placeholderHIViewGetEventTarget() { notImplemented("HIViewGetEventTarget") }
@c(HIViewGetFeatures) public func placeholderHIViewGetFeatures() -> Int32 { unimplementedStatus }
@c(HIViewGetFirstSubview) public func placeholderHIViewGetFirstSubview() { notImplemented("HIViewGetFirstSubview") }
@c(HIViewGetFocus) public func placeholderHIViewGetFocus() -> Int32 { unimplementedStatus }
@c(HIViewGetFocusPart) public func placeholderHIViewGetFocusPart() -> Int32 { unimplementedStatus }
@c(HIViewGetFrame) public func placeholderHIViewGetFrame() -> Int32 { unimplementedStatus }
@c(HIViewGetID) public func placeholderHIViewGetID() -> Int32 { unimplementedStatus }
@c(HIViewGetIndexedSubview) public func placeholderHIViewGetIndexedSubview() -> Int32 { unimplementedStatus }
@c(HIViewGetKind) public func placeholderHIViewGetKind() -> Int32 { unimplementedStatus }
@c(HIViewGetLastSubview) public func placeholderHIViewGetLastSubview() { notImplemented("HIViewGetLastSubview") }
@c(HIViewGetLayoutInfo) public func placeholderHIViewGetLayoutInfo() -> Int32 { unimplementedStatus }
@c(HIViewGetMaximum) public func placeholderHIViewGetMaximum() { notImplemented("HIViewGetMaximum") }
@c(HIViewGetMinimum) public func placeholderHIViewGetMinimum() { notImplemented("HIViewGetMinimum") }
@c(HIViewGetNeedsDisplay) public func placeholderHIViewGetNeedsDisplay() { notImplemented("HIViewGetNeedsDisplay") }
@c(HIViewGetNextView) public func placeholderHIViewGetNextView() { notImplemented("HIViewGetNextView") }
@c(HIViewGetOptimalBounds) public func placeholderHIViewGetOptimalBounds() -> Int32 { unimplementedStatus }
@c(HIViewGetPartHit) public func placeholderHIViewGetPartHit() -> Int32 { unimplementedStatus }
@c(HIViewGetPreviousView) public func placeholderHIViewGetPreviousView() { notImplemented("HIViewGetPreviousView") }
@c(HIViewGetRoot) public func placeholderHIViewGetRoot() { notImplemented("HIViewGetRoot") }
@c(HIViewGetSizeConstraints) public func placeholderHIViewGetSizeConstraints() -> Int32 { unimplementedStatus }
@c(HIViewGetSubviewHit) public func placeholderHIViewGetSubviewHit() -> Int32 { unimplementedStatus }
@c(HIViewGetSuperview) public func placeholderHIViewGetSuperview() { notImplemented("HIViewGetSuperview") }
@c(HIViewGetThemeTextInfo) public func placeholderHIViewGetThemeTextInfo() -> Int32 { unimplementedStatus }
@c(HIViewGetTrackingAreaID) public func placeholderHIViewGetTrackingAreaID() -> Int32 { unimplementedStatus }
@c(HIViewGetValue) public func placeholderHIViewGetValue() { notImplemented("HIViewGetValue") }
@c(HIViewGetViewForMouseEvent) public func placeholderHIViewGetViewForMouseEvent() -> Int32 { unimplementedStatus }
@c(HIViewGetViewSize) public func placeholderHIViewGetViewSize() { notImplemented("HIViewGetViewSize") }
@c(HIViewGetWindow) public func placeholderHIViewGetWindow() { notImplemented("HIViewGetWindow") }
@c(HIViewIsActive) public func placeholderHIViewIsActive() { notImplemented("HIViewIsActive") }
@c(HIViewIsCompositingEnabled) public func placeholderHIViewIsCompositingEnabled() { notImplemented("HIViewIsCompositingEnabled") }
@c(HIViewIsDrawingEnabled) public func placeholderHIViewIsDrawingEnabled() { notImplemented("HIViewIsDrawingEnabled") }
@c(HIViewIsEnabled) public func placeholderHIViewIsEnabled() { notImplemented("HIViewIsEnabled") }
@c(HIViewIsLatentlyVisible) public func placeholderHIViewIsLatentlyVisible() { notImplemented("HIViewIsLatentlyVisible") }
@c(HIViewIsLayoutActive) public func placeholderHIViewIsLayoutActive() { notImplemented("HIViewIsLayoutActive") }
@c(HIViewIsLayoutLatentlyActive) public func placeholderHIViewIsLayoutLatentlyActive() { notImplemented("HIViewIsLayoutLatentlyActive") }
@c(HIViewIsValid) public func placeholderHIViewIsValid() { notImplemented("HIViewIsValid") }
@c(HIViewIsVisible) public func placeholderHIViewIsVisible() { notImplemented("HIViewIsVisible") }
@c(HIViewMoveBy) public func placeholderHIViewMoveBy() -> Int32 { unimplementedStatus }
@c(HIViewNewTrackingArea) public func placeholderHIViewNewTrackingArea() -> Int32 { unimplementedStatus }
@c(HIViewPlaceInSuperviewAt) public func placeholderHIViewPlaceInSuperviewAt() -> Int32 { unimplementedStatus }
@c(HIViewRegionChanged) public func placeholderHIViewRegionChanged() -> Int32 { unimplementedStatus }
@c(HIViewReleaseImageContent) public func placeholderHIViewReleaseImageContent() { notImplemented("HIViewReleaseImageContent") }
@c(HIViewRemoveFromSuperview) public func placeholderHIViewRemoveFromSuperview() -> Int32 { unimplementedStatus }
@c(HIViewRender) public func placeholderHIViewRender() -> Int32 { unimplementedStatus }
@c(HIViewReshapeStructure) public func placeholderHIViewReshapeStructure() -> Int32 { unimplementedStatus }
@c(HIViewResumeLayout) public func placeholderHIViewResumeLayout() -> Int32 { unimplementedStatus }
@c(HIViewRetainImageContent) public func placeholderHIViewRetainImageContent() { notImplemented("HIViewRetainImageContent") }
@c(HIViewScrollRect) public func placeholderHIViewScrollRect() -> Int32 { unimplementedStatus }
@c(HIViewSetActivated) public func placeholderHIViewSetActivated() -> Int32 { unimplementedStatus }
@c(HIViewSetBoundsOrigin) public func placeholderHIViewSetBoundsOrigin() -> Int32 { unimplementedStatus }
@c(HIViewSetCommandID) public func placeholderHIViewSetCommandID() -> Int32 { unimplementedStatus }
@c(HIViewSetDrawingEnabled) public func placeholderHIViewSetDrawingEnabled() -> Int32 { unimplementedStatus }
@c(HIViewSetEnabled) public func placeholderHIViewSetEnabled() -> Int32 { unimplementedStatus }
@c(HIViewSetFirstSubViewFocus) public func placeholderHIViewSetFirstSubViewFocus() -> Int32 { unimplementedStatus }
@c(HIViewSetFocus) public func placeholderHIViewSetFocus() -> Int32 { unimplementedStatus }
@c(HIViewSetFrame) public func placeholderHIViewSetFrame() -> Int32 { unimplementedStatus }
@c(HIViewSetHilite) public func placeholderHIViewSetHilite() -> Int32 { unimplementedStatus }
@c(HIViewSetID) public func placeholderHIViewSetID() -> Int32 { unimplementedStatus }
@c(HIViewSetImageContent) public func placeholderHIViewSetImageContent() -> Int32 { unimplementedStatus }
@c(HIViewSetLayoutInfo) public func placeholderHIViewSetLayoutInfo() -> Int32 { unimplementedStatus }
@c(HIViewSetMaximum) public func placeholderHIViewSetMaximum() -> Int32 { unimplementedStatus }
@c(HIViewSetMinimum) public func placeholderHIViewSetMinimum() -> Int32 { unimplementedStatus }
@c(HIViewSetNeedsDisplay) public func placeholderHIViewSetNeedsDisplay() -> Int32 { unimplementedStatus }
@c(HIViewSetNeedsDisplayInRect) public func placeholderHIViewSetNeedsDisplayInRect() -> Int32 { unimplementedStatus }
@c(HIViewSetNeedsDisplayInRegion) public func placeholderHIViewSetNeedsDisplayInRegion() -> Int32 { unimplementedStatus }
@c(HIViewSetNeedsDisplayInShape) public func placeholderHIViewSetNeedsDisplayInShape() -> Int32 { unimplementedStatus }
@c(HIViewSetNextFocus) public func placeholderHIViewSetNextFocus() -> Int32 { unimplementedStatus }
@c(HIViewSetSubviewsNeedDisplayInShape) public func placeholderHIViewSetSubviewsNeedDisplayInShape() -> Int32 { unimplementedStatus }
@c(HIViewSetText) public func placeholderHIViewSetText() -> Int32 { unimplementedStatus }
@c(HIViewSetTextFont) public func placeholderHIViewSetTextFont() -> Int32 { unimplementedStatus }
@c(HIViewSetTextHorizontalFlush) public func placeholderHIViewSetTextHorizontalFlush() -> Int32 { unimplementedStatus }
@c(HIViewSetTextTruncation) public func placeholderHIViewSetTextTruncation() -> Int32 { unimplementedStatus }
@c(HIViewSetTextVerticalFlush) public func placeholderHIViewSetTextVerticalFlush() -> Int32 { unimplementedStatus }
@c(HIViewSetUpTextColor) public func placeholderHIViewSetUpTextColor() -> Int32 { unimplementedStatus }
@c(HIViewSetValue) public func placeholderHIViewSetValue() -> Int32 { unimplementedStatus }
@c(HIViewSetViewSize) public func placeholderHIViewSetViewSize() -> Int32 { unimplementedStatus }
@c(HIViewSetVisible) public func placeholderHIViewSetVisible() -> Int32 { unimplementedStatus }
@c(HIViewSetZOrder) public func placeholderHIViewSetZOrder() -> Int32 { unimplementedStatus }
@c(HIViewShowsFocus) public func placeholderHIViewShowsFocus() { notImplemented("HIViewShowsFocus") }
@c(HIViewSimulateClick) public func placeholderHIViewSimulateClick() -> Int32 { unimplementedStatus }
@c(HIViewSubtreeContainsFocus) public func placeholderHIViewSubtreeContainsFocus() { notImplemented("HIViewSubtreeContainsFocus") }
@c(HIViewSuspendLayout) public func placeholderHIViewSuspendLayout() -> Int32 { unimplementedStatus }
@c(HIViewTrackMouseLocation) public func placeholderHIViewTrackMouseLocation() -> Int32 { unimplementedStatus }
@c(HIViewTrackMouseShape) public func placeholderHIViewTrackMouseShape() -> Int32 { unimplementedStatus }
@c(HIWindowChangeAttributes) public func placeholderHIWindowChangeAttributes() -> Int32 { unimplementedStatus }
@c(HIWindowChangeAvailability) public func placeholderHIWindowChangeAvailability() -> Int32 { unimplementedStatus }
@c(HIWindowChangeClass) public func placeholderHIWindowChangeClass() -> Int32 { unimplementedStatus }
@c(HIWindowChangeFeatures) public func placeholderHIWindowChangeFeatures() -> Int32 { unimplementedStatus }
@c(HIWindowConstrain) public func placeholderHIWindowConstrain() -> Int32 { unimplementedStatus }
@c(HIWindowCopyAvailablePositioningShape) public func placeholderHIWindowCopyAvailablePositioningShape() -> Int32 { unimplementedStatus }
@c(HIWindowCopyDrawers) public func placeholderHIWindowCopyDrawers() -> Int32 { unimplementedStatus }
@c(HIWindowCopyShape) public func placeholderHIWindowCopyShape() -> Int32 { unimplementedStatus }
@c(HIWindowCreate) public func placeholderHIWindowCreate() -> Int32 { unimplementedStatus }
@c(HIWindowCreateCollapsedDockTileContext) public func placeholderHIWindowCreateCollapsedDockTileContext() -> Int32 { unimplementedStatus }
@c(HIWindowFindAtLocation) public func placeholderHIWindowFindAtLocation() -> Int32 { unimplementedStatus }
@c(HIWindowFlush) public func placeholderHIWindowFlush() -> Int32 { unimplementedStatus }
@c(HIWindowFromCGWindowID) public func placeholderHIWindowFromCGWindowID() { notImplemented("HIWindowFromCGWindowID") }
@c(HIWindowGetAvailability) public func placeholderHIWindowGetAvailability() -> Int32 { unimplementedStatus }
@c(HIWindowGetAvailablePositioningBounds) public func placeholderHIWindowGetAvailablePositioningBounds() -> Int32 { unimplementedStatus }
@c(HIWindowGetBackingLocation) public func placeholderHIWindowGetBackingLocation() { notImplemented("HIWindowGetBackingLocation") }
@c(HIWindowGetBounds) public func placeholderHIWindowGetBounds() -> Int32 { unimplementedStatus }
@c(HIWindowGetCGWindowID) public func placeholderHIWindowGetCGWindowID() { notImplemented("HIWindowGetCGWindowID") }
@c(HIWindowGetContentBorderThickness) public func placeholderHIWindowGetContentBorderThickness() { notImplemented("HIWindowGetContentBorderThickness") }
@c(HIWindowGetGreatestAreaDisplay) public func placeholderHIWindowGetGreatestAreaDisplay() -> Int32 { unimplementedStatus }
@c(HIWindowGetIdealUserState) public func placeholderHIWindowGetIdealUserState() -> Int32 { unimplementedStatus }
@c(HIWindowGetProxyFSRef) public func placeholderHIWindowGetProxyFSRef() -> Int32 { unimplementedStatus }
@c(HIWindowGetScaleMode) public func placeholderHIWindowGetScaleMode() -> Int32 { unimplementedStatus }
@c(HIWindowGetSharingType) public func placeholderHIWindowGetSharingType() { notImplemented("HIWindowGetSharingType") }
@c(HIWindowGetThemeBackground) public func placeholderHIWindowGetThemeBackground() -> Int32 { unimplementedStatus }
@c(HIWindowInvalidateShadow) public func placeholderHIWindowInvalidateShadow() -> Int32 { unimplementedStatus }
@c(HIWindowIsAttributeAvailable) public func placeholderHIWindowIsAttributeAvailable() { notImplemented("HIWindowIsAttributeAvailable") }
@c(HIWindowIsDocumentModalTarget) public func placeholderHIWindowIsDocumentModalTarget() { notImplemented("HIWindowIsDocumentModalTarget") }
@c(HIWindowIsInStandardState) public func placeholderHIWindowIsInStandardState() { notImplemented("HIWindowIsInStandardState") }
@c(HIWindowReleaseCollapsedDockTileContext) public func placeholderHIWindowReleaseCollapsedDockTileContext() -> Int32 { unimplementedStatus }
@c(HIWindowSetBackingLocation) public func placeholderHIWindowSetBackingLocation() -> Int32 { unimplementedStatus }
@c(HIWindowSetBounds) public func placeholderHIWindowSetBounds() -> Int32 { unimplementedStatus }
@c(HIWindowSetContentBorderThickness) public func placeholderHIWindowSetContentBorderThickness() -> Int32 { unimplementedStatus }
@c(HIWindowSetIdealUserState) public func placeholderHIWindowSetIdealUserState() -> Int32 { unimplementedStatus }
@c(HIWindowSetProxyFSRef) public func placeholderHIWindowSetProxyFSRef() -> Int32 { unimplementedStatus }
@c(HIWindowSetSharingType) public func placeholderHIWindowSetSharingType() -> Int32 { unimplementedStatus }
@c(HIWindowSetToolbarView) public func placeholderHIWindowSetToolbarView() -> Int32 { unimplementedStatus }
@c(HIWindowShowsFocus) public func placeholderHIWindowShowsFocus() { notImplemented("HIWindowShowsFocus") }
@c(HIWindowTestAttribute) public func placeholderHIWindowTestAttribute() { notImplemented("HIWindowTestAttribute") }
@c(HIWindowTrackProxyDrag) public func placeholderHIWindowTrackProxyDrag() -> Int32 { unimplementedStatus }
@c(HMAreHelpTagsDisplayed) public func placeholderHMAreHelpTagsDisplayed() { notImplemented("HMAreHelpTagsDisplayed") }
@c(HMDisplayTag) public func placeholderHMDisplayTag() -> Int32 { unimplementedStatus }
@c(HMGetControlContentCallback) public func placeholderHMGetControlContentCallback() -> Int32 { unimplementedStatus }
@c(HMGetControlHelpContent) public func placeholderHMGetControlHelpContent() -> Int32 { unimplementedStatus }
@c(HMGetHelpMenu) public func placeholderHMGetHelpMenu() -> Int32 { unimplementedStatus }
@c(HMGetMenuItemContentCallback) public func placeholderHMGetMenuItemContentCallback() -> Int32 { unimplementedStatus }
@c(HMGetMenuItemHelpContent) public func placeholderHMGetMenuItemHelpContent() -> Int32 { unimplementedStatus }
@c(HMGetMenuTitleContentCallback) public func placeholderHMGetMenuTitleContentCallback() -> Int32 { unimplementedStatus }
@c(HMGetTagDelay) public func placeholderHMGetTagDelay() -> Int32 { unimplementedStatus }
@c(HMGetWindowContentCallback) public func placeholderHMGetWindowContentCallback() -> Int32 { unimplementedStatus }
@c(HMGetWindowHelpContent) public func placeholderHMGetWindowHelpContent() -> Int32 { unimplementedStatus }
@c(HMHideTag) public func placeholderHMHideTag() -> Int32 { unimplementedStatus }
@c(HMHideTagWithOptions) public func placeholderHMHideTagWithOptions() -> Int32 { unimplementedStatus }
@c(HMInstallControlContentCallback) public func placeholderHMInstallControlContentCallback() -> Int32 { unimplementedStatus }
@c(HMInstallMenuItemContentCallback) public func placeholderHMInstallMenuItemContentCallback() -> Int32 { unimplementedStatus }
@c(HMInstallMenuTitleContentCallback) public func placeholderHMInstallMenuTitleContentCallback() -> Int32 { unimplementedStatus }
@c(HMInstallWindowContentCallback) public func placeholderHMInstallWindowContentCallback() -> Int32 { unimplementedStatus }
@c(HMSetControlHelpContent) public func placeholderHMSetControlHelpContent() -> Int32 { unimplementedStatus }
@c(HMSetDialogHelpFromBalloonRsrc) public func placeholderHMSetDialogHelpFromBalloonRsrc() -> Int32 { unimplementedStatus }
@c(HMSetHelpTagsDisplayed) public func placeholderHMSetHelpTagsDisplayed() -> Int32 { unimplementedStatus }
@c(HMSetMenuHelpFromBalloonRsrc) public func placeholderHMSetMenuHelpFromBalloonRsrc() -> Int32 { unimplementedStatus }
@c(HMSetMenuItemHelpContent) public func placeholderHMSetMenuItemHelpContent() -> Int32 { unimplementedStatus }
@c(HMSetTagDelay) public func placeholderHMSetTagDelay() -> Int32 { unimplementedStatus }
@c(HMSetWindowHelpContent) public func placeholderHMSetWindowHelpContent() -> Int32 { unimplementedStatus }
@c(HandleControlClick) public func placeholderHandleControlClick() { notImplemented("HandleControlClick") }
@c(HandleControlContextualMenuClick) public func placeholderHandleControlContextualMenuClick() -> Int32 { unimplementedStatus }
@c(HandleControlDragReceive) public func placeholderHandleControlDragReceive() -> Int32 { unimplementedStatus }
@c(HandleControlDragTracking) public func placeholderHandleControlDragTracking() -> Int32 { unimplementedStatus }
@c(HandleControlKey) public func placeholderHandleControlKey() { notImplemented("HandleControlKey") }
@c(HandleControlSetCursor) public func placeholderHandleControlSetCursor() -> Int32 { unimplementedStatus }
@c(HideControl) public func placeholderHideControl() { notImplemented("HideControl") }
@c(HideDialogItem) public func placeholderHideDialogItem() { notImplemented("HideDialogItem") }
@c(HideDragHilite) public func placeholderHideDragHilite() -> Int16 { Int16(unimplementedStatus) }
@c(HideFloatingWindows) public func placeholderHideFloatingWindows() -> Int32 { unimplementedStatus }
@c(HideMenuBar) public func placeholderHideMenuBar() { notImplemented("HideMenuBar") }
@c(HidePaletteWindows) public func placeholderHidePaletteWindows() { notImplemented("HidePaletteWindows") }
@c(HideSheetWindow) public func placeholderHideSheetWindow() -> Int32 { unimplementedStatus }
@c(HideWindow) public func placeholderHideWindow() { notImplemented("HideWindow") }
@c(HiliteControl) public func placeholderHiliteControl() { notImplemented("HiliteControl") }
@c(HiliteMenu) public func placeholderHiliteMenu() { notImplemented("HiliteMenu") }
@c(HiliteWindow) public func placeholderHiliteWindow() { notImplemented("HiliteWindow") }
@c(HiliteWindowFrameForDrag) public func placeholderHiliteWindowFrameForDrag() -> Int32 { unimplementedStatus }
@c(HitTestThemeScrollBarArrows) public func placeholderHitTestThemeScrollBarArrows() { notImplemented("HitTestThemeScrollBarArrows") }
@c(HitTestThemeTrack) public func placeholderHitTestThemeTrack() { notImplemented("HitTestThemeTrack") }
@c(IdleControls) public func placeholderIdleControls() { notImplemented("IdleControls") }
@c(InitContextualMenus) public func placeholderInitContextualMenus() -> Int32 { unimplementedStatus }
@c(InitDataBrowserCallbacks) public func placeholderInitDataBrowserCallbacks() -> Int32 { unimplementedStatus }
@c(InitDataBrowserCustomCallbacks) public func placeholderInitDataBrowserCustomCallbacks() -> Int32 { unimplementedStatus }
@c(InitiateTextService) public func placeholderInitiateTextService() { notImplemented("InitiateTextService") }
@c(InputModePaletteItemHit) public func placeholderInputModePaletteItemHit() { notImplemented("InputModePaletteItemHit") }
@c(InsertDialogItem) public func placeholderInsertDialogItem() -> Int32 { unimplementedStatus }
@c(InsertFontResMenu) public func placeholderInsertFontResMenu() { notImplemented("InsertFontResMenu") }
@c(InsertIntlResMenu) public func placeholderInsertIntlResMenu() { notImplemented("InsertIntlResMenu") }
@c(InsertMenu) public func placeholderInsertMenu() { notImplemented("InsertMenu") }
@c(InsertMenuItem) public func placeholderInsertMenuItem() { notImplemented("InsertMenuItem") }
@c(InsertMenuItemText) public func placeholderInsertMenuItemText() -> Int32 { unimplementedStatus }
@c(InsertMenuItemTextWithCFString) public func placeholderInsertMenuItemTextWithCFString() -> Int32 { unimplementedStatus }
@c(InsertResMenu) public func placeholderInsertResMenu() { notImplemented("InsertResMenu") }
@c(InstallEventLoopIdleTimer) public func placeholderInstallEventLoopIdleTimer() -> Int32 { unimplementedStatus }
@c(InstallReceiveHandler) public func placeholderInstallReceiveHandler() -> Int16 { Int16(unimplementedStatus) }
@c(InstallStandardEventHandler) public func placeholderInstallStandardEventHandler() -> Int32 { unimplementedStatus }
@c(InstallTrackingHandler) public func placeholderInstallTrackingHandler() -> Int16 { Int16(unimplementedStatus) }
@c(InstallWindowContentPaintProc) public func placeholderInstallWindowContentPaintProc() -> Int32 { unimplementedStatus }
@c(InvalMenuBar) public func placeholderInvalMenuBar() { notImplemented("InvalMenuBar") }
@c(InvalWindowRect) public func placeholderInvalWindowRect() -> Int32 { unimplementedStatus }
@c(InvalWindowRgn) public func placeholderInvalWindowRgn() -> Int32 { unimplementedStatus }
@c(InvalidateMenuEnabling) public func placeholderInvalidateMenuEnabling() -> Int32 { unimplementedStatus }
@c(InvalidateMenuItems) public func placeholderInvalidateMenuItems() -> Int32 { unimplementedStatus }
@c(InvalidateMenuSize) public func placeholderInvalidateMenuSize() -> Int32 { unimplementedStatus }
@c(InvokeAEFilterUPP) public func placeholderInvokeAEFilterUPP() { notImplemented("InvokeAEFilterUPP") }
@c(InvokeAEIdleUPP) public func placeholderInvokeAEIdleUPP() { notImplemented("InvokeAEIdleUPP") }
@c(InvokeCaretHookUPP) public func placeholderInvokeCaretHookUPP() { notImplemented("InvokeCaretHookUPP") }
@c(InvokeControlActionUPP) public func placeholderInvokeControlActionUPP() { notImplemented("InvokeControlActionUPP") }
@c(InvokeControlCNTLToCollectionUPP) public func placeholderInvokeControlCNTLToCollectionUPP() -> Int32 { unimplementedStatus }
@c(InvokeControlColorUPP) public func placeholderInvokeControlColorUPP() -> Int32 { unimplementedStatus }
@c(InvokeControlDefUPP) public func placeholderInvokeControlDefUPP() { notImplemented("InvokeControlDefUPP") }
@c(InvokeControlEditTextValidationUPP) public func placeholderInvokeControlEditTextValidationUPP() { notImplemented("InvokeControlEditTextValidationUPP") }
@c(InvokeControlKeyFilterUPP) public func placeholderInvokeControlKeyFilterUPP() { notImplemented("InvokeControlKeyFilterUPP") }
@c(InvokeControlUserPaneActivateUPP) public func placeholderInvokeControlUserPaneActivateUPP() { notImplemented("InvokeControlUserPaneActivateUPP") }
@c(InvokeControlUserPaneBackgroundUPP) public func placeholderInvokeControlUserPaneBackgroundUPP() { notImplemented("InvokeControlUserPaneBackgroundUPP") }
@c(InvokeControlUserPaneDrawUPP) public func placeholderInvokeControlUserPaneDrawUPP() { notImplemented("InvokeControlUserPaneDrawUPP") }
@c(InvokeControlUserPaneFocusUPP) public func placeholderInvokeControlUserPaneFocusUPP() { notImplemented("InvokeControlUserPaneFocusUPP") }
@c(InvokeControlUserPaneHitTestUPP) public func placeholderInvokeControlUserPaneHitTestUPP() { notImplemented("InvokeControlUserPaneHitTestUPP") }
@c(InvokeControlUserPaneIdleUPP) public func placeholderInvokeControlUserPaneIdleUPP() { notImplemented("InvokeControlUserPaneIdleUPP") }
@c(InvokeControlUserPaneKeyDownUPP) public func placeholderInvokeControlUserPaneKeyDownUPP() { notImplemented("InvokeControlUserPaneKeyDownUPP") }
@c(InvokeControlUserPaneTrackingUPP) public func placeholderInvokeControlUserPaneTrackingUPP() { notImplemented("InvokeControlUserPaneTrackingUPP") }
@c(InvokeDataBrowserAcceptDragUPP) public func placeholderInvokeDataBrowserAcceptDragUPP() { notImplemented("InvokeDataBrowserAcceptDragUPP") }
@c(InvokeDataBrowserAddDragItemUPP) public func placeholderInvokeDataBrowserAddDragItemUPP() { notImplemented("InvokeDataBrowserAddDragItemUPP") }
@c(InvokeDataBrowserDrawItemUPP) public func placeholderInvokeDataBrowserDrawItemUPP() { notImplemented("InvokeDataBrowserDrawItemUPP") }
@c(InvokeDataBrowserEditItemUPP) public func placeholderInvokeDataBrowserEditItemUPP() { notImplemented("InvokeDataBrowserEditItemUPP") }
@c(InvokeDataBrowserGetContextualMenuUPP) public func placeholderInvokeDataBrowserGetContextualMenuUPP() { notImplemented("InvokeDataBrowserGetContextualMenuUPP") }
@c(InvokeDataBrowserHitTestUPP) public func placeholderInvokeDataBrowserHitTestUPP() { notImplemented("InvokeDataBrowserHitTestUPP") }
@c(InvokeDataBrowserItemAcceptDragUPP) public func placeholderInvokeDataBrowserItemAcceptDragUPP() { notImplemented("InvokeDataBrowserItemAcceptDragUPP") }
@c(InvokeDataBrowserItemCompareUPP) public func placeholderInvokeDataBrowserItemCompareUPP() { notImplemented("InvokeDataBrowserItemCompareUPP") }
@c(InvokeDataBrowserItemDataUPP) public func placeholderInvokeDataBrowserItemDataUPP() -> Int32 { unimplementedStatus }
@c(InvokeDataBrowserItemDragRgnUPP) public func placeholderInvokeDataBrowserItemDragRgnUPP() { notImplemented("InvokeDataBrowserItemDragRgnUPP") }
@c(InvokeDataBrowserItemHelpContentUPP) public func placeholderInvokeDataBrowserItemHelpContentUPP() { notImplemented("InvokeDataBrowserItemHelpContentUPP") }
@c(InvokeDataBrowserItemNotificationUPP) public func placeholderInvokeDataBrowserItemNotificationUPP() { notImplemented("InvokeDataBrowserItemNotificationUPP") }
@c(InvokeDataBrowserItemNotificationWithItemUPP) public func placeholderInvokeDataBrowserItemNotificationWithItemUPP() { notImplemented("InvokeDataBrowserItemNotificationWithItemUPP") }
@c(InvokeDataBrowserItemReceiveDragUPP) public func placeholderInvokeDataBrowserItemReceiveDragUPP() { notImplemented("InvokeDataBrowserItemReceiveDragUPP") }
@c(InvokeDataBrowserItemUPP) public func placeholderInvokeDataBrowserItemUPP() { notImplemented("InvokeDataBrowserItemUPP") }
@c(InvokeDataBrowserPostProcessDragUPP) public func placeholderInvokeDataBrowserPostProcessDragUPP() { notImplemented("InvokeDataBrowserPostProcessDragUPP") }
@c(InvokeDataBrowserReceiveDragUPP) public func placeholderInvokeDataBrowserReceiveDragUPP() { notImplemented("InvokeDataBrowserReceiveDragUPP") }
@c(InvokeDataBrowserSelectContextualMenuUPP) public func placeholderInvokeDataBrowserSelectContextualMenuUPP() { notImplemented("InvokeDataBrowserSelectContextualMenuUPP") }
@c(InvokeDataBrowserTrackingUPP) public func placeholderInvokeDataBrowserTrackingUPP() { notImplemented("InvokeDataBrowserTrackingUPP") }
@c(InvokeDragDrawingUPP) public func placeholderInvokeDragDrawingUPP() -> Int16 { Int16(unimplementedStatus) }
@c(InvokeDragInputUPP) public func placeholderInvokeDragInputUPP() -> Int16 { Int16(unimplementedStatus) }
@c(InvokeDragReceiveHandlerUPP) public func placeholderInvokeDragReceiveHandlerUPP() -> Int16 { Int16(unimplementedStatus) }
@c(InvokeDragSendDataUPP) public func placeholderInvokeDragSendDataUPP() -> Int16 { Int16(unimplementedStatus) }
@c(InvokeDragTrackingHandlerUPP) public func placeholderInvokeDragTrackingHandlerUPP() -> Int16 { Int16(unimplementedStatus) }
@c(InvokeDrawHookUPP) public func placeholderInvokeDrawHookUPP() { notImplemented("InvokeDrawHookUPP") }
@c(InvokeEOLHookUPP) public func placeholderInvokeEOLHookUPP() { notImplemented("InvokeEOLHookUPP") }
@c(InvokeEditUnicodePostUpdateUPP) public func placeholderInvokeEditUnicodePostUpdateUPP() { notImplemented("InvokeEditUnicodePostUpdateUPP") }
@c(InvokeEventComparatorUPP) public func placeholderInvokeEventComparatorUPP() { notImplemented("InvokeEventComparatorUPP") }
@c(InvokeEventHandlerUPP) public func placeholderInvokeEventHandlerUPP() -> Int32 { unimplementedStatus }
@c(InvokeEventLoopIdleTimerUPP) public func placeholderInvokeEventLoopIdleTimerUPP() { notImplemented("InvokeEventLoopIdleTimerUPP") }
@c(InvokeEventLoopTimerUPP) public func placeholderInvokeEventLoopTimerUPP() { notImplemented("InvokeEventLoopTimerUPP") }
@c(InvokeGetScrapDataUPP) public func placeholderInvokeGetScrapDataUPP() -> Int16 { Int16(unimplementedStatus) }
@c(InvokeHMControlContentUPP) public func placeholderInvokeHMControlContentUPP() -> Int32 { unimplementedStatus }
@c(InvokeHMMenuItemContentUPP) public func placeholderInvokeHMMenuItemContentUPP() -> Int32 { unimplementedStatus }
@c(InvokeHMMenuTitleContentUPP) public func placeholderInvokeHMMenuTitleContentUPP() -> Int32 { unimplementedStatus }
@c(InvokeHMWindowContentUPP) public func placeholderInvokeHMWindowContentUPP() -> Int32 { unimplementedStatus }
@c(InvokeHighHookUPP) public func placeholderInvokeHighHookUPP() { notImplemented("InvokeHighHookUPP") }
@c(InvokeHitTestHookUPP) public func placeholderInvokeHitTestHookUPP() { notImplemented("InvokeHitTestHookUPP") }
@c(InvokeIndexToStringUPP) public func placeholderInvokeIndexToStringUPP() { notImplemented("InvokeIndexToStringUPP") }
@c(InvokeListClickLoopUPP) public func placeholderInvokeListClickLoopUPP() { notImplemented("InvokeListClickLoopUPP") }
@c(InvokeListDefUPP) public func placeholderInvokeListDefUPP() { notImplemented("InvokeListDefUPP") }
@c(InvokeListSearchUPP) public func placeholderInvokeListSearchUPP() { notImplemented("InvokeListSearchUPP") }
@c(InvokeMenuDefUPP) public func placeholderInvokeMenuDefUPP() { notImplemented("InvokeMenuDefUPP") }
@c(InvokeMenuItemDrawingUPP) public func placeholderInvokeMenuItemDrawingUPP() { notImplemented("InvokeMenuItemDrawingUPP") }
@c(InvokeMenuTitleDrawingUPP) public func placeholderInvokeMenuTitleDrawingUPP() { notImplemented("InvokeMenuTitleDrawingUPP") }
@c(InvokeModalFilterUPP) public func placeholderInvokeModalFilterUPP() { notImplemented("InvokeModalFilterUPP") }
@c(InvokeModalFilterYDUPP) public func placeholderInvokeModalFilterYDUPP() { notImplemented("InvokeModalFilterYDUPP") }
@c(InvokeNMUPP) public func placeholderInvokeNMUPP() { notImplemented("InvokeNMUPP") }
@c(InvokeNWidthHookUPP) public func placeholderInvokeNWidthHookUPP() { notImplemented("InvokeNWidthHookUPP") }
@c(InvokeScrapPromiseKeeperUPP) public func placeholderInvokeScrapPromiseKeeperUPP() -> Int32 { unimplementedStatus }
@c(InvokeTEClickLoopUPP) public func placeholderInvokeTEClickLoopUPP() { notImplemented("InvokeTEClickLoopUPP") }
@c(InvokeTEDoTextUPP) public func placeholderInvokeTEDoTextUPP() { notImplemented("InvokeTEDoTextUPP") }
@c(InvokeTEFindWordUPP) public func placeholderInvokeTEFindWordUPP() { notImplemented("InvokeTEFindWordUPP") }
@c(InvokeTERecalcUPP) public func placeholderInvokeTERecalcUPP() { notImplemented("InvokeTERecalcUPP") }
@c(InvokeTSMTEPostUpdateUPP) public func placeholderInvokeTSMTEPostUpdateUPP() { notImplemented("InvokeTSMTEPostUpdateUPP") }
@c(InvokeTSMTEPreUpdateUPP) public func placeholderInvokeTSMTEPreUpdateUPP() { notImplemented("InvokeTSMTEPreUpdateUPP") }
@c(InvokeTXNActionKeyMapperUPP) public func placeholderInvokeTXNActionKeyMapperUPP() { notImplemented("InvokeTXNActionKeyMapperUPP") }
@c(InvokeTXNActionNameMapperUPP) public func placeholderInvokeTXNActionNameMapperUPP() { notImplemented("InvokeTXNActionNameMapperUPP") }
@c(InvokeTXNContextualMenuSetupUPP) public func placeholderInvokeTXNContextualMenuSetupUPP() { notImplemented("InvokeTXNContextualMenuSetupUPP") }
@c(InvokeTXNFindUPP) public func placeholderInvokeTXNFindUPP() -> Int32 { unimplementedStatus }
@c(InvokeTXNScrollInfoUPP) public func placeholderInvokeTXNScrollInfoUPP() { notImplemented("InvokeTXNScrollInfoUPP") }
@c(InvokeTextWidthHookUPP) public func placeholderInvokeTextWidthHookUPP() { notImplemented("InvokeTextWidthHookUPP") }
@c(InvokeThemeButtonDrawUPP) public func placeholderInvokeThemeButtonDrawUPP() { notImplemented("InvokeThemeButtonDrawUPP") }
@c(InvokeThemeEraseUPP) public func placeholderInvokeThemeEraseUPP() { notImplemented("InvokeThemeEraseUPP") }
@c(InvokeThemeIteratorUPP) public func placeholderInvokeThemeIteratorUPP() { notImplemented("InvokeThemeIteratorUPP") }
@c(InvokeThemeTabTitleDrawUPP) public func placeholderInvokeThemeTabTitleDrawUPP() { notImplemented("InvokeThemeTabTitleDrawUPP") }
@c(InvokeUserItemUPP) public func placeholderInvokeUserItemUPP() { notImplemented("InvokeUserItemUPP") }
@c(InvokeWidthHookUPP) public func placeholderInvokeWidthHookUPP() { notImplemented("InvokeWidthHookUPP") }
@c(InvokeWindowDefUPP) public func placeholderInvokeWindowDefUPP() { notImplemented("InvokeWindowDefUPP") }
@c(InvokeWindowPaintUPP) public func placeholderInvokeWindowPaintUPP() -> Int32 { unimplementedStatus }
@c(InvokeWindowTitleDrawingUPP) public func placeholderInvokeWindowTitleDrawingUPP() { notImplemented("InvokeWindowTitleDrawingUPP") }
@c(IsAppearanceClient) public func placeholderIsAppearanceClient() { notImplemented("IsAppearanceClient") }
@c(IsAutomaticControlDragTrackingEnabledForWindow) public func placeholderIsAutomaticControlDragTrackingEnabledForWindow() -> Int32 { unimplementedStatus }
@c(IsControlActive) public func placeholderIsControlActive() { notImplemented("IsControlActive") }
@c(IsControlDragTrackingEnabled) public func placeholderIsControlDragTrackingEnabled() -> Int32 { unimplementedStatus }
@c(IsControlEnabled) public func placeholderIsControlEnabled() { notImplemented("IsControlEnabled") }
@c(IsControlHilited) public func placeholderIsControlHilited() { notImplemented("IsControlHilited") }
@c(IsControlVisible) public func placeholderIsControlVisible() { notImplemented("IsControlVisible") }
@c(IsDataBrowserItemSelected) public func placeholderIsDataBrowserItemSelected() { notImplemented("IsDataBrowserItemSelected") }
@c(IsDialogEvent) public func placeholderIsDialogEvent() { notImplemented("IsDialogEvent") }
@c(IsEventInMask) public func placeholderIsEventInMask() { notImplemented("IsEventInMask") }
@c(IsMenuBarInvalid) public func placeholderIsMenuBarInvalid() { notImplemented("IsMenuBarInvalid") }
@c(IsMenuBarVisible) public func placeholderIsMenuBarVisible() { notImplemented("IsMenuBarVisible") }
@c(IsMenuCommandEnabled) public func placeholderIsMenuCommandEnabled() { notImplemented("IsMenuCommandEnabled") }
@c(IsMenuItemEnabled) public func placeholderIsMenuItemEnabled() { notImplemented("IsMenuItemEnabled") }
@c(IsMenuItemIconEnabled) public func placeholderIsMenuItemIconEnabled() { notImplemented("IsMenuItemIconEnabled") }
@c(IsMenuItemInvalid) public func placeholderIsMenuItemInvalid() { notImplemented("IsMenuItemInvalid") }
@c(IsMenuKeyEvent) public func placeholderIsMenuKeyEvent() { notImplemented("IsMenuKeyEvent") }
@c(IsMenuSizeInvalid) public func placeholderIsMenuSizeInvalid() { notImplemented("IsMenuSizeInvalid") }
@c(IsMouseCoalescingEnabled) public func placeholderIsMouseCoalescingEnabled() { notImplemented("IsMouseCoalescingEnabled") }
@c(IsShowContextualMenuClick) public func placeholderIsShowContextualMenuClick() { notImplemented("IsShowContextualMenuClick") }
@c(IsShowContextualMenuEvent) public func placeholderIsShowContextualMenuEvent() { notImplemented("IsShowContextualMenuEvent") }
@c(IsTSMTEDialog) public func placeholderIsTSMTEDialog() { notImplemented("IsTSMTEDialog") }
@c(IsTextServiceSelected) public func placeholderIsTextServiceSelected() { notImplemented("IsTextServiceSelected") }
@c(IsThemeInColor) public func placeholderIsThemeInColor() { notImplemented("IsThemeInColor") }
@c(IsValidAppearanceFileType) public func placeholderIsValidAppearanceFileType() { notImplemented("IsValidAppearanceFileType") }
@c(IsValidControlHandle) public func placeholderIsValidControlHandle() { notImplemented("IsValidControlHandle") }
@c(IsValidMenu) public func placeholderIsValidMenu() { notImplemented("IsValidMenu") }
@c(IsValidWindowClass) public func placeholderIsValidWindowClass() { notImplemented("IsValidWindowClass") }
@c(IsValidWindowPtr) public func placeholderIsValidWindowPtr() { notImplemented("IsValidWindowPtr") }
@c(IsWindowActive) public func placeholderIsWindowActive() { notImplemented("IsWindowActive") }
@c(IsWindowCollapsable) public func placeholderIsWindowCollapsable() { notImplemented("IsWindowCollapsable") }
@c(IsWindowCollapsed) public func placeholderIsWindowCollapsed() { notImplemented("IsWindowCollapsed") }
@c(IsWindowContainedInGroup) public func placeholderIsWindowContainedInGroup() { notImplemented("IsWindowContainedInGroup") }
@c(IsWindowHilited) public func placeholderIsWindowHilited() { notImplemented("IsWindowHilited") }
@c(IsWindowInStandardState) public func placeholderIsWindowInStandardState() { notImplemented("IsWindowInStandardState") }
@c(IsWindowLatentVisible) public func placeholderIsWindowLatentVisible() { notImplemented("IsWindowLatentVisible") }
@c(IsWindowModified) public func placeholderIsWindowModified() { notImplemented("IsWindowModified") }
@c(IsWindowPathSelectClick) public func placeholderIsWindowPathSelectClick() { notImplemented("IsWindowPathSelectClick") }
@c(IsWindowPathSelectEvent) public func placeholderIsWindowPathSelectEvent() { notImplemented("IsWindowPathSelectEvent") }
@c(IsWindowToolbarVisible) public func placeholderIsWindowToolbarVisible() { notImplemented("IsWindowToolbarVisible") }
@c(IsWindowUpdatePending) public func placeholderIsWindowUpdatePending() { notImplemented("IsWindowUpdatePending") }
@c(IsWindowVisible) public func placeholderIsWindowVisible() { notImplemented("IsWindowVisible") }
@c(IterateThemes) public func placeholderIterateThemes() -> Int32 { unimplementedStatus }
@c(KLGetCurrentKeyboardLayout) public func placeholderKLGetCurrentKeyboardLayout() -> Int32 { unimplementedStatus }
@c(KLGetKeyboardLayoutAtIndex) public func placeholderKLGetKeyboardLayoutAtIndex() -> Int32 { unimplementedStatus }
@c(KLGetKeyboardLayoutCount) public func placeholderKLGetKeyboardLayoutCount() -> Int32 { unimplementedStatus }
@c(KLGetKeyboardLayoutProperty) public func placeholderKLGetKeyboardLayoutProperty() -> Int32 { unimplementedStatus }
@c(KLGetKeyboardLayoutWithIdentifier) public func placeholderKLGetKeyboardLayoutWithIdentifier() -> Int32 { unimplementedStatus }
@c(KLGetKeyboardLayoutWithName) public func placeholderKLGetKeyboardLayoutWithName() -> Int32 { unimplementedStatus }
@c(KLSetCurrentKeyboardLayout) public func placeholderKLSetCurrentKeyboardLayout() -> Int32 { unimplementedStatus }
@c(KeyScript) public func placeholderKeyScript() { notImplemented("KeyScript") }
@c(KeyTranslate) public func placeholderKeyTranslate() { notImplemented("KeyTranslate") }
@c(KillControls) public func placeholderKillControls() { notImplemented("KillControls") }
@c(LActivate) public func placeholderLActivate() { notImplemented("LActivate") }
@c(LAddColumn) public func placeholderLAddColumn() { notImplemented("LAddColumn") }
@c(LAddRow) public func placeholderLAddRow() { notImplemented("LAddRow") }
@c(LAddToCell) public func placeholderLAddToCell() { notImplemented("LAddToCell") }
@c(LAutoScroll) public func placeholderLAutoScroll() { notImplemented("LAutoScroll") }
@c(LCellSize) public func placeholderLCellSize() { notImplemented("LCellSize") }
@c(LClick) public func placeholderLClick() { notImplemented("LClick") }
@c(LClrCell) public func placeholderLClrCell() { notImplemented("LClrCell") }
@c(LDelColumn) public func placeholderLDelColumn() { notImplemented("LDelColumn") }
@c(LDelRow) public func placeholderLDelRow() { notImplemented("LDelRow") }
@c(LDispose) public func placeholderLDispose() { notImplemented("LDispose") }
@c(LDraw) public func placeholderLDraw() { notImplemented("LDraw") }
@c(LGetCell) public func placeholderLGetCell() { notImplemented("LGetCell") }
@c(LGetCellDataLocation) public func placeholderLGetCellDataLocation() { notImplemented("LGetCellDataLocation") }
@c(LGetSelect) public func placeholderLGetSelect() { notImplemented("LGetSelect") }
@c(LLastClick) public func placeholderLLastClick() { notImplemented("LLastClick") }
@c(LMGetTheMenu) public func placeholderLMGetTheMenu() { notImplemented("LMGetTheMenu") }
@c(LMGetWordRedraw) public func placeholderLMGetWordRedraw() { notImplemented("LMGetWordRedraw") }
@c(LMSetKbdLast) public func placeholderLMSetKbdLast() { notImplemented("LMSetKbdLast") }
@c(LMSetKbdType) public func placeholderLMSetKbdType() { notImplemented("LMSetKbdType") }
@c(LMSetKeyRepThresh) public func placeholderLMSetKeyRepThresh() { notImplemented("LMSetKeyRepThresh") }
@c(LMSetKeyThresh) public func placeholderLMSetKeyThresh() { notImplemented("LMSetKeyThresh") }
@c(LMSetWordRedraw) public func placeholderLMSetWordRedraw() { notImplemented("LMSetWordRedraw") }
@c(LNew) public func placeholderLNew() { notImplemented("LNew") }
@c(LNextCell) public func placeholderLNextCell() { notImplemented("LNextCell") }
@c(LRect) public func placeholderLRect() { notImplemented("LRect") }
@c(LScroll) public func placeholderLScroll() { notImplemented("LScroll") }
@c(LSearch) public func placeholderLSearch() { notImplemented("LSearch") }
@c(LSetCell) public func placeholderLSetCell() { notImplemented("LSetCell") }
@c(LSetDrawingMode) public func placeholderLSetDrawingMode() { notImplemented("LSetDrawingMode") }
@c(LSetSelect) public func placeholderLSetSelect() { notImplemented("LSetSelect") }
@c(LSize) public func placeholderLSize() { notImplemented("LSize") }
@c(LUpdate) public func placeholderLUpdate() { notImplemented("LUpdate") }
@c(LoadScrap) public func placeholderLoadScrap() -> Int32 { unimplementedStatus }
@c(MenuChoice) public func placeholderMenuChoice() { notImplemented("MenuChoice") }
@c(MenuEvent) public func placeholderMenuEvent() { notImplemented("MenuEvent") }
@c(MenuHasEnabledItems) public func placeholderMenuHasEnabledItems() { notImplemented("MenuHasEnabledItems") }
@c(MenuKey) public func placeholderMenuKey() { notImplemented("MenuKey") }
@c(MenuSelect) public func placeholderMenuSelect() { notImplemented("MenuSelect") }
@c(ModalDialog) public func placeholderModalDialog() { notImplemented("ModalDialog") }
@c(MoveControl) public func placeholderMoveControl() { notImplemented("MoveControl") }
@c(MoveDataBrowserSelectionAnchor) public func placeholderMoveDataBrowserSelectionAnchor() -> Int32 { unimplementedStatus }
@c(MoveDialogItem) public func placeholderMoveDialogItem() -> Int16 { Int16(unimplementedStatus) }
@c(MoveMouseTrackingRegion) public func placeholderMoveMouseTrackingRegion() -> Int32 { unimplementedStatus }
@c(MoveWindow) public func placeholderMoveWindow() { notImplemented("MoveWindow") }
@c(MoveWindowMouseTrackingRegions) public func placeholderMoveWindowMouseTrackingRegions() -> Int32 { unimplementedStatus }
@c(MoveWindowStructure) public func placeholderMoveWindowStructure() -> Int32 { unimplementedStatus }
@c(NMInstall) public func placeholderNMInstall() -> Int16 { Int16(unimplementedStatus) }
@c(NMRemove) public func placeholderNMRemove() -> Int16 { Int16(unimplementedStatus) }
@c(NewAEFilterUPP) public func placeholderNewAEFilterUPP() { notImplemented("NewAEFilterUPP") }
@c(NewAEIdleUPP) public func placeholderNewAEIdleUPP() { notImplemented("NewAEIdleUPP") }
@c(NewCWindow) public func placeholderNewCWindow() { notImplemented("NewCWindow") }
@c(NewCaretHookUPP) public func placeholderNewCaretHookUPP() { notImplemented("NewCaretHookUPP") }
@c(NewColorDialog) public func placeholderNewColorDialog() { notImplemented("NewColorDialog") }
@c(NewControl) public func placeholderNewControl() { notImplemented("NewControl") }
@c(NewControlActionUPP) public func placeholderNewControlActionUPP() { notImplemented("NewControlActionUPP") }
@c(NewControlCNTLToCollectionUPP) public func placeholderNewControlCNTLToCollectionUPP() { notImplemented("NewControlCNTLToCollectionUPP") }
@c(NewControlColorUPP) public func placeholderNewControlColorUPP() { notImplemented("NewControlColorUPP") }
@c(NewControlDefUPP) public func placeholderNewControlDefUPP() { notImplemented("NewControlDefUPP") }
@c(NewControlEditTextValidationUPP) public func placeholderNewControlEditTextValidationUPP() { notImplemented("NewControlEditTextValidationUPP") }
@c(NewControlKeyFilterUPP) public func placeholderNewControlKeyFilterUPP() { notImplemented("NewControlKeyFilterUPP") }
@c(NewControlUserPaneActivateUPP) public func placeholderNewControlUserPaneActivateUPP() { notImplemented("NewControlUserPaneActivateUPP") }
@c(NewControlUserPaneBackgroundUPP) public func placeholderNewControlUserPaneBackgroundUPP() { notImplemented("NewControlUserPaneBackgroundUPP") }
@c(NewControlUserPaneDrawUPP) public func placeholderNewControlUserPaneDrawUPP() { notImplemented("NewControlUserPaneDrawUPP") }
@c(NewControlUserPaneFocusUPP) public func placeholderNewControlUserPaneFocusUPP() { notImplemented("NewControlUserPaneFocusUPP") }
@c(NewControlUserPaneHitTestUPP) public func placeholderNewControlUserPaneHitTestUPP() { notImplemented("NewControlUserPaneHitTestUPP") }
@c(NewControlUserPaneIdleUPP) public func placeholderNewControlUserPaneIdleUPP() { notImplemented("NewControlUserPaneIdleUPP") }
@c(NewControlUserPaneKeyDownUPP) public func placeholderNewControlUserPaneKeyDownUPP() { notImplemented("NewControlUserPaneKeyDownUPP") }
@c(NewControlUserPaneTrackingUPP) public func placeholderNewControlUserPaneTrackingUPP() { notImplemented("NewControlUserPaneTrackingUPP") }
@c(NewDataBrowserAcceptDragUPP) public func placeholderNewDataBrowserAcceptDragUPP() { notImplemented("NewDataBrowserAcceptDragUPP") }
@c(NewDataBrowserAddDragItemUPP) public func placeholderNewDataBrowserAddDragItemUPP() { notImplemented("NewDataBrowserAddDragItemUPP") }
@c(NewDataBrowserDrawItemUPP) public func placeholderNewDataBrowserDrawItemUPP() { notImplemented("NewDataBrowserDrawItemUPP") }
@c(NewDataBrowserEditItemUPP) public func placeholderNewDataBrowserEditItemUPP() { notImplemented("NewDataBrowserEditItemUPP") }
@c(NewDataBrowserGetContextualMenuUPP) public func placeholderNewDataBrowserGetContextualMenuUPP() { notImplemented("NewDataBrowserGetContextualMenuUPP") }
@c(NewDataBrowserHitTestUPP) public func placeholderNewDataBrowserHitTestUPP() { notImplemented("NewDataBrowserHitTestUPP") }
@c(NewDataBrowserItemAcceptDragUPP) public func placeholderNewDataBrowserItemAcceptDragUPP() { notImplemented("NewDataBrowserItemAcceptDragUPP") }
@c(NewDataBrowserItemCompareUPP) public func placeholderNewDataBrowserItemCompareUPP() { notImplemented("NewDataBrowserItemCompareUPP") }
@c(NewDataBrowserItemDataUPP) public func placeholderNewDataBrowserItemDataUPP() { notImplemented("NewDataBrowserItemDataUPP") }
@c(NewDataBrowserItemDragRgnUPP) public func placeholderNewDataBrowserItemDragRgnUPP() { notImplemented("NewDataBrowserItemDragRgnUPP") }
@c(NewDataBrowserItemHelpContentUPP) public func placeholderNewDataBrowserItemHelpContentUPP() { notImplemented("NewDataBrowserItemHelpContentUPP") }
@c(NewDataBrowserItemNotificationUPP) public func placeholderNewDataBrowserItemNotificationUPP() { notImplemented("NewDataBrowserItemNotificationUPP") }
@c(NewDataBrowserItemNotificationWithItemUPP) public func placeholderNewDataBrowserItemNotificationWithItemUPP() { notImplemented("NewDataBrowserItemNotificationWithItemUPP") }
@c(NewDataBrowserItemReceiveDragUPP) public func placeholderNewDataBrowserItemReceiveDragUPP() { notImplemented("NewDataBrowserItemReceiveDragUPP") }
@c(NewDataBrowserItemUPP) public func placeholderNewDataBrowserItemUPP() { notImplemented("NewDataBrowserItemUPP") }
@c(NewDataBrowserPostProcessDragUPP) public func placeholderNewDataBrowserPostProcessDragUPP() { notImplemented("NewDataBrowserPostProcessDragUPP") }
@c(NewDataBrowserReceiveDragUPP) public func placeholderNewDataBrowserReceiveDragUPP() { notImplemented("NewDataBrowserReceiveDragUPP") }
@c(NewDataBrowserSelectContextualMenuUPP) public func placeholderNewDataBrowserSelectContextualMenuUPP() { notImplemented("NewDataBrowserSelectContextualMenuUPP") }
@c(NewDataBrowserTrackingUPP) public func placeholderNewDataBrowserTrackingUPP() { notImplemented("NewDataBrowserTrackingUPP") }
@c(NewDialog) public func placeholderNewDialog() { notImplemented("NewDialog") }
@c(NewDrag) public func placeholderNewDrag() -> Int16 { Int16(unimplementedStatus) }
@c(NewDragDrawingUPP) public func placeholderNewDragDrawingUPP() { notImplemented("NewDragDrawingUPP") }
@c(NewDragInputUPP) public func placeholderNewDragInputUPP() { notImplemented("NewDragInputUPP") }
@c(NewDragReceiveHandlerUPP) public func placeholderNewDragReceiveHandlerUPP() { notImplemented("NewDragReceiveHandlerUPP") }
@c(NewDragSendDataUPP) public func placeholderNewDragSendDataUPP() { notImplemented("NewDragSendDataUPP") }
@c(NewDragTrackingHandlerUPP) public func placeholderNewDragTrackingHandlerUPP() { notImplemented("NewDragTrackingHandlerUPP") }
@c(NewDragWithPasteboard) public func placeholderNewDragWithPasteboard() -> Int32 { unimplementedStatus }
@c(NewDrawHookUPP) public func placeholderNewDrawHookUPP() { notImplemented("NewDrawHookUPP") }
@c(NewEOLHookUPP) public func placeholderNewEOLHookUPP() { notImplemented("NewEOLHookUPP") }
@c(NewEditUnicodePostUpdateUPP) public func placeholderNewEditUnicodePostUpdateUPP() { notImplemented("NewEditUnicodePostUpdateUPP") }
@c(NewEventComparatorUPP) public func placeholderNewEventComparatorUPP() { notImplemented("NewEventComparatorUPP") }
@c(NewEventHandlerUPP) public func placeholderNewEventHandlerUPP() { notImplemented("NewEventHandlerUPP") }
@c(NewEventLoopIdleTimerUPP) public func placeholderNewEventLoopIdleTimerUPP() { notImplemented("NewEventLoopIdleTimerUPP") }
@c(NewEventLoopTimerUPP) public func placeholderNewEventLoopTimerUPP() { notImplemented("NewEventLoopTimerUPP") }
@c(NewFeaturesDialog) public func placeholderNewFeaturesDialog() { notImplemented("NewFeaturesDialog") }
@c(NewGetScrapDataUPP) public func placeholderNewGetScrapDataUPP() { notImplemented("NewGetScrapDataUPP") }
@c(NewHMControlContentUPP) public func placeholderNewHMControlContentUPP() { notImplemented("NewHMControlContentUPP") }
@c(NewHMMenuItemContentUPP) public func placeholderNewHMMenuItemContentUPP() { notImplemented("NewHMMenuItemContentUPP") }
@c(NewHMMenuTitleContentUPP) public func placeholderNewHMMenuTitleContentUPP() { notImplemented("NewHMMenuTitleContentUPP") }
@c(NewHMWindowContentUPP) public func placeholderNewHMWindowContentUPP() { notImplemented("NewHMWindowContentUPP") }
@c(NewHighHookUPP) public func placeholderNewHighHookUPP() { notImplemented("NewHighHookUPP") }
@c(NewHitTestHookUPP) public func placeholderNewHitTestHookUPP() { notImplemented("NewHitTestHookUPP") }
@c(NewIndexToStringUPP) public func placeholderNewIndexToStringUPP() { notImplemented("NewIndexToStringUPP") }
@c(NewListClickLoopUPP) public func placeholderNewListClickLoopUPP() { notImplemented("NewListClickLoopUPP") }
@c(NewListDefUPP) public func placeholderNewListDefUPP() { notImplemented("NewListDefUPP") }
@c(NewListSearchUPP) public func placeholderNewListSearchUPP() { notImplemented("NewListSearchUPP") }
@c(NewMenu) public func placeholderNewMenu() { notImplemented("NewMenu") }
@c(NewMenuDefUPP) public func placeholderNewMenuDefUPP() { notImplemented("NewMenuDefUPP") }
@c(NewMenuItemDrawingUPP) public func placeholderNewMenuItemDrawingUPP() { notImplemented("NewMenuItemDrawingUPP") }
@c(NewMenuTitleDrawingUPP) public func placeholderNewMenuTitleDrawingUPP() { notImplemented("NewMenuTitleDrawingUPP") }
@c(NewModalFilterUPP) public func placeholderNewModalFilterUPP() { notImplemented("NewModalFilterUPP") }
@c(NewModalFilterYDUPP) public func placeholderNewModalFilterYDUPP() { notImplemented("NewModalFilterYDUPP") }
@c(NewNMUPP) public func placeholderNewNMUPP() { notImplemented("NewNMUPP") }
@c(NewNWidthHookUPP) public func placeholderNewNWidthHookUPP() { notImplemented("NewNWidthHookUPP") }
@c(NewScrapPromiseKeeperUPP) public func placeholderNewScrapPromiseKeeperUPP() { notImplemented("NewScrapPromiseKeeperUPP") }
@c(NewTEClickLoopUPP) public func placeholderNewTEClickLoopUPP() { notImplemented("NewTEClickLoopUPP") }
@c(NewTEDoTextUPP) public func placeholderNewTEDoTextUPP() { notImplemented("NewTEDoTextUPP") }
@c(NewTEFindWordUPP) public func placeholderNewTEFindWordUPP() { notImplemented("NewTEFindWordUPP") }
@c(NewTERecalcUPP) public func placeholderNewTERecalcUPP() { notImplemented("NewTERecalcUPP") }
@c(NewTSMDocument) public func placeholderNewTSMDocument() -> Int16 { Int16(unimplementedStatus) }
@c(NewTSMTEPostUpdateUPP) public func placeholderNewTSMTEPostUpdateUPP() { notImplemented("NewTSMTEPostUpdateUPP") }
@c(NewTSMTEPreUpdateUPP) public func placeholderNewTSMTEPreUpdateUPP() { notImplemented("NewTSMTEPreUpdateUPP") }
@c(NewTXNActionKeyMapperUPP) public func placeholderNewTXNActionKeyMapperUPP() { notImplemented("NewTXNActionKeyMapperUPP") }
@c(NewTXNActionNameMapperUPP) public func placeholderNewTXNActionNameMapperUPP() { notImplemented("NewTXNActionNameMapperUPP") }
@c(NewTXNContextualMenuSetupUPP) public func placeholderNewTXNContextualMenuSetupUPP() { notImplemented("NewTXNContextualMenuSetupUPP") }
@c(NewTXNFindUPP) public func placeholderNewTXNFindUPP() { notImplemented("NewTXNFindUPP") }
@c(NewTXNScrollInfoUPP) public func placeholderNewTXNScrollInfoUPP() { notImplemented("NewTXNScrollInfoUPP") }
@c(NewTextWidthHookUPP) public func placeholderNewTextWidthHookUPP() { notImplemented("NewTextWidthHookUPP") }
@c(NewThemeButtonDrawUPP) public func placeholderNewThemeButtonDrawUPP() { notImplemented("NewThemeButtonDrawUPP") }
@c(NewThemeEraseUPP) public func placeholderNewThemeEraseUPP() { notImplemented("NewThemeEraseUPP") }
@c(NewThemeIteratorUPP) public func placeholderNewThemeIteratorUPP() { notImplemented("NewThemeIteratorUPP") }
@c(NewThemeTabTitleDrawUPP) public func placeholderNewThemeTabTitleDrawUPP() { notImplemented("NewThemeTabTitleDrawUPP") }
@c(NewUserItemUPP) public func placeholderNewUserItemUPP() { notImplemented("NewUserItemUPP") }
@c(NewWidthHookUPP) public func placeholderNewWidthHookUPP() { notImplemented("NewWidthHookUPP") }
@c(NewWindow) public func placeholderNewWindow() { notImplemented("NewWindow") }
@c(NewWindowDefUPP) public func placeholderNewWindowDefUPP() { notImplemented("NewWindowDefUPP") }
@c(NewWindowPaintUPP) public func placeholderNewWindowPaintUPP() { notImplemented("NewWindowPaintUPP") }
@c(NewWindowTitleDrawingUPP) public func placeholderNewWindowTitleDrawingUPP() { notImplemented("NewWindowTitleDrawingUPP") }
@c(NormalizeThemeDrawingState) public func placeholderNormalizeThemeDrawingState() -> Int32 { unimplementedStatus }
@c(NoteAlert) public func placeholderNoteAlert() { notImplemented("NoteAlert") }
@c(OpenDataBrowserContainer) public func placeholderOpenDataBrowserContainer() -> Int32 { unimplementedStatus }
@c(OpenDrawer) public func placeholderOpenDrawer() -> Int32 { unimplementedStatus }
@c(OpenTextService) public func placeholderOpenTextService() -> Int16 { Int16(unimplementedStatus) }
@c(OverlayApplicationDockTileImage) public func placeholderOverlayApplicationDockTileImage() -> Int32 { unimplementedStatus }
@c(PaintBehind) public func placeholderPaintBehind() { notImplemented("PaintBehind") }
@c(PaintOne) public func placeholderPaintOne() { notImplemented("PaintOne") }
@c(ParamText) public func placeholderParamText() { notImplemented("ParamText") }
@c(PinRect) public func placeholderPinRect() { notImplemented("PinRect") }
@c(PlayThemeSound) public func placeholderPlayThemeSound() -> Int32 { unimplementedStatus }
@c(PopUpMenuSelect) public func placeholderPopUpMenuSelect() { notImplemented("PopUpMenuSelect") }
@c(PostEvent) public func placeholderPostEvent() -> Int16 { Int16(unimplementedStatus) }
@c(ProcessIsContextualMenuClient) public func placeholderProcessIsContextualMenuClient() { notImplemented("ProcessIsContextualMenuClient") }
@c(PutScrapFlavor) public func placeholderPutScrapFlavor() -> Int32 { unimplementedStatus }
@c(QuitAppModalLoopForWindow) public func placeholderQuitAppModalLoopForWindow() -> Int32 { unimplementedStatus }
@c(QuitApplicationEventLoop) public func placeholderQuitApplicationEventLoop() { notImplemented("QuitApplicationEventLoop") }
@c(RegisterAppearanceClient) public func placeholderRegisterAppearanceClient() -> Int32 { unimplementedStatus }
@c(RegisterControlDefinition) public func placeholderRegisterControlDefinition() -> Int32 { unimplementedStatus }
@c(RegisterListDefinition) public func placeholderRegisterListDefinition() -> Int32 { unimplementedStatus }
@c(RegisterMenuDefinition) public func placeholderRegisterMenuDefinition() -> Int32 { unimplementedStatus }
@c(RegisterToolboxObjectClass) public func placeholderRegisterToolboxObjectClass() -> Int32 { unimplementedStatus }
@c(RegisterWindowDefinition) public func placeholderRegisterWindowDefinition() -> Int32 { unimplementedStatus }
@c(ReleaseMenu) public func placeholderReleaseMenu() -> Int32 { unimplementedStatus }
@c(ReleaseMouseTrackingRegion) public func placeholderReleaseMouseTrackingRegion() -> Int32 { unimplementedStatus }
@c(ReleaseQDContextForCollapsedWindowDockTile) public func placeholderReleaseQDContextForCollapsedWindowDockTile() -> Int32 { unimplementedStatus }
@c(ReleaseWindow) public func placeholderReleaseWindow() -> Int32 { unimplementedStatus }
@c(ReleaseWindowGroup) public func placeholderReleaseWindowGroup() -> Int32 { unimplementedStatus }
@c(ReleaseWindowMouseTrackingRegions) public func placeholderReleaseWindowMouseTrackingRegions() -> Int32 { unimplementedStatus }
@c(RemoveControlProperty) public func placeholderRemoveControlProperty() -> Int32 { unimplementedStatus }
@c(RemoveDataBrowserItems) public func placeholderRemoveDataBrowserItems() -> Int32 { unimplementedStatus }
@c(RemoveDataBrowserTableViewColumn) public func placeholderRemoveDataBrowserTableViewColumn() -> Int32 { unimplementedStatus }
@c(RemoveDialogItems) public func placeholderRemoveDialogItems() -> Int32 { unimplementedStatus }
@c(RemoveMenuCommandProperty) public func placeholderRemoveMenuCommandProperty() -> Int32 { unimplementedStatus }
@c(RemoveMenuItemProperty) public func placeholderRemoveMenuItemProperty() -> Int32 { unimplementedStatus }
@c(RemoveReceiveHandler) public func placeholderRemoveReceiveHandler() -> Int16 { Int16(unimplementedStatus) }
@c(RemoveStandardEventHandler) public func placeholderRemoveStandardEventHandler() -> Int32 { unimplementedStatus }
@c(RemoveTrackingHandler) public func placeholderRemoveTrackingHandler() -> Int16 { Int16(unimplementedStatus) }
@c(RemoveWindowProperty) public func placeholderRemoveWindowProperty() -> Int32 { unimplementedStatus }
@c(RemoveWindowProxy) public func placeholderRemoveWindowProxy() -> Int32 { unimplementedStatus }
@c(RepositionWindow) public func placeholderRepositionWindow() -> Int32 { unimplementedStatus }
@c(ResetAlertStage) public func placeholderResetAlertStage() { notImplemented("ResetAlertStage") }
@c(ReshapeCustomWindow) public func placeholderReshapeCustomWindow() -> Int32 { unimplementedStatus }
@c(ResizeWindow) public func placeholderResizeWindow() { notImplemented("ResizeWindow") }
@c(RestoreApplicationDockTileImage) public func placeholderRestoreApplicationDockTileImage() -> Int32 { unimplementedStatus }
@c(RetainMenu) public func placeholderRetainMenu() -> Int32 { unimplementedStatus }
@c(RetainMouseTrackingRegion) public func placeholderRetainMouseTrackingRegion() -> Int32 { unimplementedStatus }
@c(RetainWindow) public func placeholderRetainWindow() -> Int32 { unimplementedStatus }
@c(RetainWindowGroup) public func placeholderRetainWindowGroup() -> Int32 { unimplementedStatus }
@c(RevealDataBrowserItem) public func placeholderRevealDataBrowserItem() -> Int32 { unimplementedStatus }
@c(ReverseKeyboardFocus) public func placeholderReverseKeyboardFocus() -> Int16 { Int16(unimplementedStatus) }
@c(RunAppModalLoopForWindow) public func placeholderRunAppModalLoopForWindow() -> Int32 { unimplementedStatus }
@c(RunApplicationEventLoop) public func placeholderRunApplicationEventLoop() { notImplemented("RunApplicationEventLoop") }
@c(RunStandardAlert) public func placeholderRunStandardAlert() -> Int32 { unimplementedStatus }
@c(ScrollMenuImage) public func placeholderScrollMenuImage() -> Int32 { unimplementedStatus }
@c(ScrollWindowRect) public func placeholderScrollWindowRect() -> Int32 { unimplementedStatus }
@c(ScrollWindowRegion) public func placeholderScrollWindowRegion() -> Int32 { unimplementedStatus }
@c(SelectDialogItemText) public func placeholderSelectDialogItemText() { notImplemented("SelectDialogItemText") }
@c(SelectTextService) public func placeholderSelectTextService() -> Int32 { unimplementedStatus }
@c(SelectWindow) public func placeholderSelectWindow() { notImplemented("SelectWindow") }
@c(SendAEFromTSMComponent) public func placeholderSendAEFromTSMComponent() -> Int16 { Int16(unimplementedStatus) }
@c(SendBehind) public func placeholderSendBehind() { notImplemented("SendBehind") }
@c(SendControlMessage) public func placeholderSendControlMessage() { notImplemented("SendControlMessage") }
@c(SendTextInputEvent) public func placeholderSendTextInputEvent() -> Int32 { unimplementedStatus }
@c(SendWindowGroupBehind) public func placeholderSendWindowGroupBehind() -> Int32 { unimplementedStatus }
@c(SetAnimatedThemeCursor) public func placeholderSetAnimatedThemeCursor() -> Int32 { unimplementedStatus }
@c(SetApplicationDockTileImage) public func placeholderSetApplicationDockTileImage() -> Int32 { unimplementedStatus }
@c(SetApplicationDockTileMenu) public func placeholderSetApplicationDockTileMenu() -> Int32 { unimplementedStatus }
@c(SetAutomaticControlDragTrackingEnabledForWindow) public func placeholderSetAutomaticControlDragTrackingEnabledForWindow() -> Int32 { unimplementedStatus }
@c(SetBevelButtonContentInfo) public func placeholderSetBevelButtonContentInfo() -> Int16 { Int16(unimplementedStatus) }
@c(SetBevelButtonGraphicAlignment) public func placeholderSetBevelButtonGraphicAlignment() -> Int16 { Int16(unimplementedStatus) }
@c(SetBevelButtonMenuValue) public func placeholderSetBevelButtonMenuValue() -> Int16 { Int16(unimplementedStatus) }
@c(SetBevelButtonTextAlignment) public func placeholderSetBevelButtonTextAlignment() -> Int16 { Int16(unimplementedStatus) }
@c(SetBevelButtonTextPlacement) public func placeholderSetBevelButtonTextPlacement() -> Int16 { Int16(unimplementedStatus) }
@c(SetBevelButtonTransform) public func placeholderSetBevelButtonTransform() -> Int16 { Int16(unimplementedStatus) }
@c(SetControl32BitMaximum) public func placeholderSetControl32BitMaximum() { notImplemented("SetControl32BitMaximum") }
@c(SetControl32BitMinimum) public func placeholderSetControl32BitMinimum() { notImplemented("SetControl32BitMinimum") }
@c(SetControl32BitValue) public func placeholderSetControl32BitValue() { notImplemented("SetControl32BitValue") }
@c(SetControlAction) public func placeholderSetControlAction() { notImplemented("SetControlAction") }
@c(SetControlBounds) public func placeholderSetControlBounds() { notImplemented("SetControlBounds") }
@c(SetControlColorProc) public func placeholderSetControlColorProc() -> Int32 { unimplementedStatus }
@c(SetControlCommandID) public func placeholderSetControlCommandID() -> Int32 { unimplementedStatus }
@c(SetControlData) public func placeholderSetControlData() -> Int16 { Int16(unimplementedStatus) }
@c(SetControlDataHandle) public func placeholderSetControlDataHandle() { notImplemented("SetControlDataHandle") }
@c(SetControlDragTrackingEnabled) public func placeholderSetControlDragTrackingEnabled() -> Int32 { unimplementedStatus }
@c(SetControlFontStyle) public func placeholderSetControlFontStyle() -> Int16 { Int16(unimplementedStatus) }
@c(SetControlID) public func placeholderSetControlID() -> Int32 { unimplementedStatus }
@c(SetControlMaximum) public func placeholderSetControlMaximum() { notImplemented("SetControlMaximum") }
@c(SetControlMinimum) public func placeholderSetControlMinimum() { notImplemented("SetControlMinimum") }
@c(SetControlPopupMenuHandle) public func placeholderSetControlPopupMenuHandle() { notImplemented("SetControlPopupMenuHandle") }
@c(SetControlPopupMenuID) public func placeholderSetControlPopupMenuID() { notImplemented("SetControlPopupMenuID") }
@c(SetControlProperty) public func placeholderSetControlProperty() -> Int32 { unimplementedStatus }
@c(SetControlReference) public func placeholderSetControlReference() { notImplemented("SetControlReference") }
@c(SetControlSupervisor) public func placeholderSetControlSupervisor() -> Int16 { Int16(unimplementedStatus) }
@c(SetControlTitle) public func placeholderSetControlTitle() { notImplemented("SetControlTitle") }
@c(SetControlTitleWithCFString) public func placeholderSetControlTitleWithCFString() -> Int32 { unimplementedStatus }
@c(SetControlValue) public func placeholderSetControlValue() { notImplemented("SetControlValue") }
@c(SetControlViewSize) public func placeholderSetControlViewSize() { notImplemented("SetControlViewSize") }
@c(SetControlVisibility) public func placeholderSetControlVisibility() -> Int16 { Int16(unimplementedStatus) }
@c(SetDataBrowserActiveItems) public func placeholderSetDataBrowserActiveItems() -> Int32 { unimplementedStatus }
@c(SetDataBrowserCallbacks) public func placeholderSetDataBrowserCallbacks() -> Int32 { unimplementedStatus }
@c(SetDataBrowserColumnViewDisplayType) public func placeholderSetDataBrowserColumnViewDisplayType() -> Int32 { unimplementedStatus }
@c(SetDataBrowserColumnViewPath) public func placeholderSetDataBrowserColumnViewPath() -> Int32 { unimplementedStatus }
@c(SetDataBrowserCustomCallbacks) public func placeholderSetDataBrowserCustomCallbacks() -> Int32 { unimplementedStatus }
@c(SetDataBrowserEditItem) public func placeholderSetDataBrowserEditItem() -> Int32 { unimplementedStatus }
@c(SetDataBrowserEditText) public func placeholderSetDataBrowserEditText() -> Int32 { unimplementedStatus }
@c(SetDataBrowserHasScrollBars) public func placeholderSetDataBrowserHasScrollBars() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataBooleanValue) public func placeholderSetDataBrowserItemDataBooleanValue() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataButtonValue) public func placeholderSetDataBrowserItemDataButtonValue() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataDateTime) public func placeholderSetDataBrowserItemDataDateTime() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataDrawState) public func placeholderSetDataBrowserItemDataDrawState() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataIcon) public func placeholderSetDataBrowserItemDataIcon() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataIconTransform) public func placeholderSetDataBrowserItemDataIconTransform() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataItemID) public func placeholderSetDataBrowserItemDataItemID() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataLongDateTime) public func placeholderSetDataBrowserItemDataLongDateTime() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataMaximum) public func placeholderSetDataBrowserItemDataMaximum() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataMenuRef) public func placeholderSetDataBrowserItemDataMenuRef() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataMinimum) public func placeholderSetDataBrowserItemDataMinimum() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataRGBColor) public func placeholderSetDataBrowserItemDataRGBColor() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataText) public func placeholderSetDataBrowserItemDataText() -> Int32 { unimplementedStatus }
@c(SetDataBrowserItemDataValue) public func placeholderSetDataBrowserItemDataValue() -> Int32 { unimplementedStatus }
@c(SetDataBrowserListViewDisclosureColumn) public func placeholderSetDataBrowserListViewDisclosureColumn() -> Int32 { unimplementedStatus }
@c(SetDataBrowserListViewHeaderBtnHeight) public func placeholderSetDataBrowserListViewHeaderBtnHeight() -> Int32 { unimplementedStatus }
@c(SetDataBrowserListViewHeaderDesc) public func placeholderSetDataBrowserListViewHeaderDesc() -> Int32 { unimplementedStatus }
@c(SetDataBrowserListViewUsePlainBackground) public func placeholderSetDataBrowserListViewUsePlainBackground() -> Int32 { unimplementedStatus }
@c(SetDataBrowserPropertyFlags) public func placeholderSetDataBrowserPropertyFlags() -> Int32 { unimplementedStatus }
@c(SetDataBrowserScrollBarInset) public func placeholderSetDataBrowserScrollBarInset() -> Int32 { unimplementedStatus }
@c(SetDataBrowserScrollPosition) public func placeholderSetDataBrowserScrollPosition() -> Int32 { unimplementedStatus }
@c(SetDataBrowserSelectedItems) public func placeholderSetDataBrowserSelectedItems() -> Int32 { unimplementedStatus }
@c(SetDataBrowserSelectionFlags) public func placeholderSetDataBrowserSelectionFlags() -> Int32 { unimplementedStatus }
@c(SetDataBrowserSortOrder) public func placeholderSetDataBrowserSortOrder() -> Int32 { unimplementedStatus }
@c(SetDataBrowserSortProperty) public func placeholderSetDataBrowserSortProperty() -> Int32 { unimplementedStatus }
@c(SetDataBrowserTableViewColumnPosition) public func placeholderSetDataBrowserTableViewColumnPosition() -> Int32 { unimplementedStatus }
@c(SetDataBrowserTableViewColumnWidth) public func placeholderSetDataBrowserTableViewColumnWidth() -> Int32 { unimplementedStatus }
@c(SetDataBrowserTableViewGeometry) public func placeholderSetDataBrowserTableViewGeometry() -> Int32 { unimplementedStatus }
@c(SetDataBrowserTableViewHiliteStyle) public func placeholderSetDataBrowserTableViewHiliteStyle() -> Int32 { unimplementedStatus }
@c(SetDataBrowserTableViewItemRow) public func placeholderSetDataBrowserTableViewItemRow() -> Int32 { unimplementedStatus }
@c(SetDataBrowserTableViewItemRowHeight) public func placeholderSetDataBrowserTableViewItemRowHeight() -> Int32 { unimplementedStatus }
@c(SetDataBrowserTableViewNamedColumnWidth) public func placeholderSetDataBrowserTableViewNamedColumnWidth() -> Int32 { unimplementedStatus }
@c(SetDataBrowserTableViewRowHeight) public func placeholderSetDataBrowserTableViewRowHeight() -> Int32 { unimplementedStatus }
@c(SetDataBrowserTarget) public func placeholderSetDataBrowserTarget() -> Int32 { unimplementedStatus }
@c(SetDataBrowserUserState) public func placeholderSetDataBrowserUserState() -> Int32 { unimplementedStatus }
@c(SetDataBrowserViewStyle) public func placeholderSetDataBrowserViewStyle() -> Int32 { unimplementedStatus }
@c(SetDefaultInputMethod) public func placeholderSetDefaultInputMethod() -> Int16 { Int16(unimplementedStatus) }
@c(SetDefaultInputMethodOfClass) public func placeholderSetDefaultInputMethodOfClass() -> Int32 { unimplementedStatus }
@c(SetDialogCancelItem) public func placeholderSetDialogCancelItem() -> Int16 { Int16(unimplementedStatus) }
@c(SetDialogDefaultItem) public func placeholderSetDialogDefaultItem() -> Int16 { Int16(unimplementedStatus) }
@c(SetDialogFont) public func placeholderSetDialogFont() { notImplemented("SetDialogFont") }
@c(SetDialogItem) public func placeholderSetDialogItem() { notImplemented("SetDialogItem") }
@c(SetDialogItemText) public func placeholderSetDialogItemText() { notImplemented("SetDialogItemText") }
@c(SetDialogTimeout) public func placeholderSetDialogTimeout() -> Int32 { unimplementedStatus }
@c(SetDialogTracksCursor) public func placeholderSetDialogTracksCursor() -> Int16 { Int16(unimplementedStatus) }
@c(SetDisclosureTriangleLastValue) public func placeholderSetDisclosureTriangleLastValue() -> Int16 { Int16(unimplementedStatus) }
@c(SetDragAllowableActions) public func placeholderSetDragAllowableActions() -> Int32 { unimplementedStatus }
@c(SetDragDrawingProc) public func placeholderSetDragDrawingProc() -> Int16 { Int16(unimplementedStatus) }
@c(SetDragDropAction) public func placeholderSetDragDropAction() -> Int32 { unimplementedStatus }
@c(SetDragImage) public func placeholderSetDragImage() -> Int16 { Int16(unimplementedStatus) }
@c(SetDragImageWithCGImage) public func placeholderSetDragImageWithCGImage() -> Int32 { unimplementedStatus }
@c(SetDragInputProc) public func placeholderSetDragInputProc() -> Int16 { Int16(unimplementedStatus) }
@c(SetDragItemBounds) public func placeholderSetDragItemBounds() -> Int16 { Int16(unimplementedStatus) }
@c(SetDragItemFlavorData) public func placeholderSetDragItemFlavorData() -> Int16 { Int16(unimplementedStatus) }
@c(SetDragMouse) public func placeholderSetDragMouse() -> Int16 { Int16(unimplementedStatus) }
@c(SetDragSendProc) public func placeholderSetDragSendProc() -> Int16 { Int16(unimplementedStatus) }
@c(SetDrawerOffsets) public func placeholderSetDrawerOffsets() -> Int32 { unimplementedStatus }
@c(SetDrawerParent) public func placeholderSetDrawerParent() -> Int32 { unimplementedStatus }
@c(SetDrawerPreferredEdge) public func placeholderSetDrawerPreferredEdge() -> Int32 { unimplementedStatus }
@c(SetDropLocation) public func placeholderSetDropLocation() -> Int16 { Int16(unimplementedStatus) }
@c(SetEventMask) public func placeholderSetEventMask() { notImplemented("SetEventMask") }
@c(SetImageWellContentInfo) public func placeholderSetImageWellContentInfo() -> Int16 { Int16(unimplementedStatus) }
@c(SetImageWellTransform) public func placeholderSetImageWellTransform() -> Int16 { Int16(unimplementedStatus) }
@c(SetItemCmd) public func placeholderSetItemCmd() { notImplemented("SetItemCmd") }
@c(SetItemIcon) public func placeholderSetItemIcon() { notImplemented("SetItemIcon") }
@c(SetItemMark) public func placeholderSetItemMark() { notImplemented("SetItemMark") }
@c(SetItemStyle) public func placeholderSetItemStyle() { notImplemented("SetItemStyle") }
@c(SetKeyboardFocus) public func placeholderSetKeyboardFocus() -> Int16 { Int16(unimplementedStatus) }
@c(SetListCellIndent) public func placeholderSetListCellIndent() { notImplemented("SetListCellIndent") }
@c(SetListClickLoop) public func placeholderSetListClickLoop() { notImplemented("SetListClickLoop") }
@c(SetListClickTime) public func placeholderSetListClickTime() { notImplemented("SetListClickTime") }
@c(SetListFlags) public func placeholderSetListFlags() { notImplemented("SetListFlags") }
@c(SetListLastClick) public func placeholderSetListLastClick() { notImplemented("SetListLastClick") }
@c(SetListPort) public func placeholderSetListPort() { notImplemented("SetListPort") }
@c(SetListRefCon) public func placeholderSetListRefCon() { notImplemented("SetListRefCon") }
@c(SetListSelectionFlags) public func placeholderSetListSelectionFlags() { notImplemented("SetListSelectionFlags") }
@c(SetListUserHandle) public func placeholderSetListUserHandle() { notImplemented("SetListUserHandle") }
@c(SetListViewBounds) public func placeholderSetListViewBounds() { notImplemented("SetListViewBounds") }
@c(SetMCEntries) public func placeholderSetMCEntries() { notImplemented("SetMCEntries") }
@c(SetMCInfo) public func placeholderSetMCInfo() { notImplemented("SetMCInfo") }
@c(SetMenuBar) public func placeholderSetMenuBar() { notImplemented("SetMenuBar") }
@c(SetMenuBarFromNib) public func placeholderSetMenuBarFromNib() -> Int32 { unimplementedStatus }
@c(SetMenuCommandMark) public func placeholderSetMenuCommandMark() -> Int32 { unimplementedStatus }
@c(SetMenuCommandProperty) public func placeholderSetMenuCommandProperty() -> Int32 { unimplementedStatus }
@c(SetMenuDefinition) public func placeholderSetMenuDefinition() -> Int32 { unimplementedStatus }
@c(SetMenuExcludesMarkColumn) public func placeholderSetMenuExcludesMarkColumn() -> Int32 { unimplementedStatus }
@c(SetMenuFlashCount) public func placeholderSetMenuFlashCount() { notImplemented("SetMenuFlashCount") }
@c(SetMenuFont) public func placeholderSetMenuFont() -> Int32 { unimplementedStatus }
@c(SetMenuHeight) public func placeholderSetMenuHeight() { notImplemented("SetMenuHeight") }
@c(SetMenuID) public func placeholderSetMenuID() { notImplemented("SetMenuID") }
@c(SetMenuItemCommandID) public func placeholderSetMenuItemCommandID() -> Int16 { Int16(unimplementedStatus) }
@c(SetMenuItemCommandKey) public func placeholderSetMenuItemCommandKey() -> Int32 { unimplementedStatus }
@c(SetMenuItemData) public func placeholderSetMenuItemData() -> Int32 { unimplementedStatus }
@c(SetMenuItemFontID) public func placeholderSetMenuItemFontID() -> Int16 { Int16(unimplementedStatus) }
@c(SetMenuItemHierarchicalID) public func placeholderSetMenuItemHierarchicalID() -> Int16 { Int16(unimplementedStatus) }
@c(SetMenuItemHierarchicalMenu) public func placeholderSetMenuItemHierarchicalMenu() -> Int32 { unimplementedStatus }
@c(SetMenuItemIconHandle) public func placeholderSetMenuItemIconHandle() -> Int16 { Int16(unimplementedStatus) }
@c(SetMenuItemIndent) public func placeholderSetMenuItemIndent() -> Int32 { unimplementedStatus }
@c(SetMenuItemKeyGlyph) public func placeholderSetMenuItemKeyGlyph() -> Int16 { Int16(unimplementedStatus) }
@c(SetMenuItemModifiers) public func placeholderSetMenuItemModifiers() -> Int16 { Int16(unimplementedStatus) }
@c(SetMenuItemProperty) public func placeholderSetMenuItemProperty() -> Int32 { unimplementedStatus }
@c(SetMenuItemRefCon) public func placeholderSetMenuItemRefCon() -> Int16 { Int16(unimplementedStatus) }
@c(SetMenuItemText) public func placeholderSetMenuItemText() { notImplemented("SetMenuItemText") }
@c(SetMenuItemTextEncoding) public func placeholderSetMenuItemTextEncoding() -> Int16 { Int16(unimplementedStatus) }
@c(SetMenuItemTextWithCFString) public func placeholderSetMenuItemTextWithCFString() -> Int32 { unimplementedStatus }
@c(SetMenuTitle) public func placeholderSetMenuTitle() -> Int32 { unimplementedStatus }
@c(SetMenuTitleIcon) public func placeholderSetMenuTitleIcon() -> Int32 { unimplementedStatus }
@c(SetMenuTitleWithCFString) public func placeholderSetMenuTitleWithCFString() -> Int32 { unimplementedStatus }
@c(SetMenuWidth) public func placeholderSetMenuWidth() { notImplemented("SetMenuWidth") }
@c(SetModalDialogEventMask) public func placeholderSetModalDialogEventMask() -> Int32 { unimplementedStatus }
@c(SetMouseCoalescingEnabled) public func placeholderSetMouseCoalescingEnabled() -> Int32 { unimplementedStatus }
@c(SetMouseTrackingRegionEnabled) public func placeholderSetMouseTrackingRegionEnabled() -> Int32 { unimplementedStatus }
@c(SetPortDialogPort) public func placeholderSetPortDialogPort() { notImplemented("SetPortDialogPort") }
@c(SetPortWindowPort) public func placeholderSetPortWindowPort() { notImplemented("SetPortWindowPort") }
@c(SetRootMenu) public func placeholderSetRootMenu() -> Int32 { unimplementedStatus }
@c(SetScrapPromiseKeeper) public func placeholderSetScrapPromiseKeeper() -> Int32 { unimplementedStatus }
@c(SetStandardDropLocation) public func placeholderSetStandardDropLocation() -> Int32 { unimplementedStatus }
@c(SetTSMTEDialogDocumentID) public func placeholderSetTSMTEDialogDocumentID() { notImplemented("SetTSMTEDialogDocumentID") }
@c(SetTSMTEDialogTSMTERecHandle) public func placeholderSetTSMTEDialogTSMTERecHandle() { notImplemented("SetTSMTEDialogTSMTERecHandle") }
@c(SetTabEnabled) public func placeholderSetTabEnabled() -> Int16 { Int16(unimplementedStatus) }
@c(SetTextServiceLanguage) public func placeholderSetTextServiceLanguage() -> Int16 { Int16(unimplementedStatus) }
@c(SetTextServiceProperty) public func placeholderSetTextServiceProperty() { notImplemented("SetTextServiceProperty") }
@c(SetTheme) public func placeholderSetTheme() -> Int32 { unimplementedStatus }
@c(SetThemeBackground) public func placeholderSetThemeBackground() -> Int32 { unimplementedStatus }
@c(SetThemeCursor) public func placeholderSetThemeCursor() -> Int32 { unimplementedStatus }
@c(SetThemeDrawingState) public func placeholderSetThemeDrawingState() -> Int32 { unimplementedStatus }
@c(SetThemePen) public func placeholderSetThemePen() -> Int32 { unimplementedStatus }
@c(SetThemeTextColor) public func placeholderSetThemeTextColor() -> Int32 { unimplementedStatus }
@c(SetThemeTextColorForWindow) public func placeholderSetThemeTextColorForWindow() -> Int32 { unimplementedStatus }
@c(SetThemeWindowBackground) public func placeholderSetThemeWindowBackground() -> Int32 { unimplementedStatus }
@c(SetTranslationAdvertisement) public func placeholderSetTranslationAdvertisement() -> Int16 { Int16(unimplementedStatus) }
@c(SetUpControlBackground) public func placeholderSetUpControlBackground() -> Int16 { Int16(unimplementedStatus) }
@c(SetUpControlTextColor) public func placeholderSetUpControlTextColor() -> Int16 { Int16(unimplementedStatus) }
@c(SetUserFocusWindow) public func placeholderSetUserFocusWindow() -> Int32 { unimplementedStatus }
@c(SetWRefCon) public func placeholderSetWRefCon() { notImplemented("SetWRefCon") }
@c(SetWTitle) public func placeholderSetWTitle() { notImplemented("SetWTitle") }
@c(SetWindowActivationScope) public func placeholderSetWindowActivationScope() -> Int32 { unimplementedStatus }
@c(SetWindowAlpha) public func placeholderSetWindowAlpha() -> Int32 { unimplementedStatus }
@c(SetWindowAlternateTitle) public func placeholderSetWindowAlternateTitle() -> Int32 { unimplementedStatus }
@c(SetWindowBounds) public func placeholderSetWindowBounds() -> Int32 { unimplementedStatus }
@c(SetWindowCancelButton) public func placeholderSetWindowCancelButton() -> Int32 { unimplementedStatus }
@c(SetWindowClass) public func placeholderSetWindowClass() -> Int32 { unimplementedStatus }
@c(SetWindowContentColor) public func placeholderSetWindowContentColor() -> Int32 { unimplementedStatus }
@c(SetWindowContentPattern) public func placeholderSetWindowContentPattern() -> Int32 { unimplementedStatus }
@c(SetWindowDefaultButton) public func placeholderSetWindowDefaultButton() -> Int32 { unimplementedStatus }
@c(SetWindowDockTileMenu) public func placeholderSetWindowDockTileMenu() -> Int32 { unimplementedStatus }
@c(SetWindowGroup) public func placeholderSetWindowGroup() -> Int32 { unimplementedStatus }
@c(SetWindowGroupLevel) public func placeholderSetWindowGroupLevel() -> Int32 { unimplementedStatus }
@c(SetWindowGroupLevelOfType) public func placeholderSetWindowGroupLevelOfType() -> Int32 { unimplementedStatus }
@c(SetWindowGroupName) public func placeholderSetWindowGroupName() -> Int32 { unimplementedStatus }
@c(SetWindowGroupOwner) public func placeholderSetWindowGroupOwner() -> Int32 { unimplementedStatus }
@c(SetWindowGroupParent) public func placeholderSetWindowGroupParent() -> Int32 { unimplementedStatus }
@c(SetWindowIdealUserState) public func placeholderSetWindowIdealUserState() -> Int32 { unimplementedStatus }
@c(SetWindowKind) public func placeholderSetWindowKind() { notImplemented("SetWindowKind") }
@c(SetWindowModality) public func placeholderSetWindowModality() -> Int32 { unimplementedStatus }
@c(SetWindowModified) public func placeholderSetWindowModified() -> Int32 { unimplementedStatus }
@c(SetWindowMouseTrackingRegionsEnabled) public func placeholderSetWindowMouseTrackingRegionsEnabled() -> Int32 { unimplementedStatus }
@c(SetWindowPic) public func placeholderSetWindowPic() { notImplemented("SetWindowPic") }
@c(SetWindowProperty) public func placeholderSetWindowProperty() -> Int32 { unimplementedStatus }
@c(SetWindowProxyAlias) public func placeholderSetWindowProxyAlias() -> Int32 { unimplementedStatus }
@c(SetWindowProxyCreatorAndType) public func placeholderSetWindowProxyCreatorAndType() -> Int32 { unimplementedStatus }
@c(SetWindowProxyFSSpec) public func placeholderSetWindowProxyFSSpec() -> Int32 { unimplementedStatus }
@c(SetWindowProxyIcon) public func placeholderSetWindowProxyIcon() -> Int32 { unimplementedStatus }
@c(SetWindowResizeLimits) public func placeholderSetWindowResizeLimits() -> Int32 { unimplementedStatus }
@c(SetWindowStandardState) public func placeholderSetWindowStandardState() { notImplemented("SetWindowStandardState") }
@c(SetWindowTitleWithCFString) public func placeholderSetWindowTitleWithCFString() -> Int32 { unimplementedStatus }
@c(SetWindowToolbar) public func placeholderSetWindowToolbar() -> Int32 { unimplementedStatus }
@c(SetWindowUserState) public func placeholderSetWindowUserState() { notImplemented("SetWindowUserState") }
@c(ShortenDITL) public func placeholderShortenDITL() { notImplemented("ShortenDITL") }
@c(ShowControl) public func placeholderShowControl() { notImplemented("ShowControl") }
@c(ShowDialogItem) public func placeholderShowDialogItem() { notImplemented("ShowDialogItem") }
@c(ShowDragHilite) public func placeholderShowDragHilite() -> Int16 { Int16(unimplementedStatus) }
@c(ShowFloatingWindows) public func placeholderShowFloatingWindows() -> Int32 { unimplementedStatus }
@c(ShowHide) public func placeholderShowHide() { notImplemented("ShowHide") }
@c(ShowHideWindowToolbar) public func placeholderShowHideWindowToolbar() -> Int32 { unimplementedStatus }
@c(ShowMenuBar) public func placeholderShowMenuBar() { notImplemented("ShowMenuBar") }
@c(ShowSheetWindow) public func placeholderShowSheetWindow() -> Int32 { unimplementedStatus }
@c(ShowWindow) public func placeholderShowWindow() { notImplemented("ShowWindow") }
@c(SizeControl) public func placeholderSizeControl() { notImplemented("SizeControl") }
@c(SizeDialogItem) public func placeholderSizeDialogItem() -> Int16 { Int16(unimplementedStatus) }
@c(SizeWindow) public func placeholderSizeWindow() { notImplemented("SizeWindow") }
@c(SortDataBrowserContainer) public func placeholderSortDataBrowserContainer() -> Int32 { unimplementedStatus }
@c(StandardAlert) public func placeholderStandardAlert() -> Int16 { Int16(unimplementedStatus) }
@c(StdFilterProc) public func placeholderStdFilterProc() { notImplemented("StdFilterProc") }
@c(StillDown) public func placeholderStillDown() { notImplemented("StillDown") }
@c(StopAlert) public func placeholderStopAlert() { notImplemented("StopAlert") }
@c(StoreWindowIntoCollection) public func placeholderStoreWindowIntoCollection() -> Int32 { unimplementedStatus }
@c(TEActivate) public func placeholderTEActivate() { notImplemented("TEActivate") }
@c(TEAutoView) public func placeholderTEAutoView() { notImplemented("TEAutoView") }
@c(TECalText) public func placeholderTECalText() { notImplemented("TECalText") }
@c(TEClick) public func placeholderTEClick() { notImplemented("TEClick") }
@c(TEContinuousStyle) public func placeholderTEContinuousStyle() { notImplemented("TEContinuousStyle") }
@c(TECopy) public func placeholderTECopy() { notImplemented("TECopy") }
@c(TECustomHook) public func placeholderTECustomHook() { notImplemented("TECustomHook") }
@c(TECut) public func placeholderTECut() { notImplemented("TECut") }
@c(TEDeactivate) public func placeholderTEDeactivate() { notImplemented("TEDeactivate") }
@c(TEDelete) public func placeholderTEDelete() { notImplemented("TEDelete") }
@c(TEDispose) public func placeholderTEDispose() { notImplemented("TEDispose") }
@c(TEFeatureFlag) public func placeholderTEFeatureFlag() { notImplemented("TEFeatureFlag") }
@c(TEFromScrap) public func placeholderTEFromScrap() -> Int16 { Int16(unimplementedStatus) }
@c(TEGetDoTextHook) public func placeholderTEGetDoTextHook() { notImplemented("TEGetDoTextHook") }
@c(TEGetFindWordHook) public func placeholderTEGetFindWordHook() { notImplemented("TEGetFindWordHook") }
@c(TEGetHeight) public func placeholderTEGetHeight() { notImplemented("TEGetHeight") }
@c(TEGetHiliteRgn) public func placeholderTEGetHiliteRgn() -> Int16 { Int16(unimplementedStatus) }
@c(TEGetOffset) public func placeholderTEGetOffset() { notImplemented("TEGetOffset") }
@c(TEGetPoint) public func placeholderTEGetPoint() { notImplemented("TEGetPoint") }
@c(TEGetRecalcHook) public func placeholderTEGetRecalcHook() { notImplemented("TEGetRecalcHook") }
@c(TEGetScrapHandle) public func placeholderTEGetScrapHandle() { notImplemented("TEGetScrapHandle") }
@c(TEGetScrapLength) public func placeholderTEGetScrapLength() { notImplemented("TEGetScrapLength") }
@c(TEGetStyle) public func placeholderTEGetStyle() { notImplemented("TEGetStyle") }
@c(TEGetStyleHandle) public func placeholderTEGetStyleHandle() { notImplemented("TEGetStyleHandle") }
@c(TEGetStyleScrapHandle) public func placeholderTEGetStyleScrapHandle() { notImplemented("TEGetStyleScrapHandle") }
@c(TEGetText) public func placeholderTEGetText() { notImplemented("TEGetText") }
@c(TEIdle) public func placeholderTEIdle() { notImplemented("TEIdle") }
@c(TEInsert) public func placeholderTEInsert() { notImplemented("TEInsert") }
@c(TEKey) public func placeholderTEKey() { notImplemented("TEKey") }
@c(TENew) public func placeholderTENew() { notImplemented("TENew") }
@c(TENumStyles) public func placeholderTENumStyles() { notImplemented("TENumStyles") }
@c(TEPaste) public func placeholderTEPaste() { notImplemented("TEPaste") }
@c(TEPinScroll) public func placeholderTEPinScroll() { notImplemented("TEPinScroll") }
@c(TEReplaceStyle) public func placeholderTEReplaceStyle() { notImplemented("TEReplaceStyle") }
@c(TEScrapHandle) public func placeholderTEScrapHandle() { notImplemented("TEScrapHandle") }
@c(TEScroll) public func placeholderTEScroll() { notImplemented("TEScroll") }
@c(TESelView) public func placeholderTESelView() { notImplemented("TESelView") }
@c(TESetAlignment) public func placeholderTESetAlignment() { notImplemented("TESetAlignment") }
@c(TESetClickLoop) public func placeholderTESetClickLoop() { notImplemented("TESetClickLoop") }
@c(TESetDoTextHook) public func placeholderTESetDoTextHook() { notImplemented("TESetDoTextHook") }
@c(TESetFindWordHook) public func placeholderTESetFindWordHook() { notImplemented("TESetFindWordHook") }
@c(TESetRecalcHook) public func placeholderTESetRecalcHook() { notImplemented("TESetRecalcHook") }
@c(TESetScrapHandle) public func placeholderTESetScrapHandle() { notImplemented("TESetScrapHandle") }
@c(TESetScrapLength) public func placeholderTESetScrapLength() { notImplemented("TESetScrapLength") }
@c(TESetSelect) public func placeholderTESetSelect() { notImplemented("TESetSelect") }
@c(TESetStyle) public func placeholderTESetStyle() { notImplemented("TESetStyle") }
@c(TESetStyleHandle) public func placeholderTESetStyleHandle() { notImplemented("TESetStyleHandle") }
@c(TESetText) public func placeholderTESetText() { notImplemented("TESetText") }
@c(TEStyleInsert) public func placeholderTEStyleInsert() { notImplemented("TEStyleInsert") }
@c(TEStyleNew) public func placeholderTEStyleNew() { notImplemented("TEStyleNew") }
@c(TEStylePaste) public func placeholderTEStylePaste() { notImplemented("TEStylePaste") }
@c(TETextBox) public func placeholderTETextBox() { notImplemented("TETextBox") }
@c(TEToScrap) public func placeholderTEToScrap() -> Int16 { Int16(unimplementedStatus) }
@c(TEUpdate) public func placeholderTEUpdate() { notImplemented("TEUpdate") }
@c(TEUseStyleScrap) public func placeholderTEUseStyleScrap() { notImplemented("TEUseStyleScrap") }
@c(TSMCopyInputMethodEnabledInputModes) public func placeholderTSMCopyInputMethodEnabledInputModes() { notImplemented("TSMCopyInputMethodEnabledInputModes") }
@c(TSMInputModePaletteLoadButtons) public func placeholderTSMInputModePaletteLoadButtons() { notImplemented("TSMInputModePaletteLoadButtons") }
@c(TSMInputModePaletteUpdateButtons) public func placeholderTSMInputModePaletteUpdateButtons() { notImplemented("TSMInputModePaletteUpdateButtons") }
@c(TSMSelectInputMode) public func placeholderTSMSelectInputMode() -> Int32 { unimplementedStatus }
@c(TSMSetInlineInputRegion) public func placeholderTSMSetInlineInputRegion() -> Int32 { unimplementedStatus }
@c(TXNActivate) public func placeholderTXNActivate() -> Int32 { unimplementedStatus }
@c(TXNAdjustCursor) public func placeholderTXNAdjustCursor() { notImplemented("TXNAdjustCursor") }
@c(TXNAttachObjectToWindow) public func placeholderTXNAttachObjectToWindow() -> Int32 { unimplementedStatus }
@c(TXNAttachObjectToWindowRef) public func placeholderTXNAttachObjectToWindowRef() -> Int32 { unimplementedStatus }
@c(TXNBeginActionGroup) public func placeholderTXNBeginActionGroup() -> Int32 { unimplementedStatus }
@c(TXNCanRedo) public func placeholderTXNCanRedo() { notImplemented("TXNCanRedo") }
@c(TXNCanRedoAction) public func placeholderTXNCanRedoAction() { notImplemented("TXNCanRedoAction") }
@c(TXNCanUndo) public func placeholderTXNCanUndo() { notImplemented("TXNCanUndo") }
@c(TXNCanUndoAction) public func placeholderTXNCanUndoAction() { notImplemented("TXNCanUndoAction") }
@c(TXNClear) public func placeholderTXNClear() -> Int32 { unimplementedStatus }
@c(TXNClearActionChangeCount) public func placeholderTXNClearActionChangeCount() -> Int32 { unimplementedStatus }
@c(TXNClearCountForActionType) public func placeholderTXNClearCountForActionType() -> Int32 { unimplementedStatus }
@c(TXNClearUndo) public func placeholderTXNClearUndo() -> Int32 { unimplementedStatus }
@c(TXNClick) public func placeholderTXNClick() { notImplemented("TXNClick") }
@c(TXNConvertFromPublicScrap) public func placeholderTXNConvertFromPublicScrap() -> Int32 { unimplementedStatus }
@c(TXNConvertToPublicScrap) public func placeholderTXNConvertToPublicScrap() -> Int32 { unimplementedStatus }
@c(TXNCopy) public func placeholderTXNCopy() -> Int32 { unimplementedStatus }
@c(TXNCopyTypeIdentifiersForRange) public func placeholderTXNCopyTypeIdentifiersForRange() -> Int32 { unimplementedStatus }
@c(TXNCountRunsInRange) public func placeholderTXNCountRunsInRange() -> Int32 { unimplementedStatus }
@c(TXNCreateObject) public func placeholderTXNCreateObject() -> Int32 { unimplementedStatus }
@c(TXNCut) public func placeholderTXNCut() -> Int32 { unimplementedStatus }
@c(TXNDataSize) public func placeholderTXNDataSize() { notImplemented("TXNDataSize") }
@c(TXNDeleteObject) public func placeholderTXNDeleteObject() { notImplemented("TXNDeleteObject") }
@c(TXNDisposeFontMenuObject) public func placeholderTXNDisposeFontMenuObject() -> Int32 { unimplementedStatus }
@c(TXNDoFontMenuSelection) public func placeholderTXNDoFontMenuSelection() -> Int32 { unimplementedStatus }
@c(TXNDragReceiver) public func placeholderTXNDragReceiver() -> Int16 { Int16(unimplementedStatus) }
@c(TXNDragTracker) public func placeholderTXNDragTracker() -> Int16 { Int16(unimplementedStatus) }
@c(TXNDraw) public func placeholderTXNDraw() { notImplemented("TXNDraw") }
@c(TXNDrawCFStringTextBox) public func placeholderTXNDrawCFStringTextBox() -> Int32 { unimplementedStatus }
@c(TXNDrawObject) public func placeholderTXNDrawObject() -> Int32 { unimplementedStatus }
@c(TXNDrawUnicodeTextBox) public func placeholderTXNDrawUnicodeTextBox() -> Int32 { unimplementedStatus }
@c(TXNEchoMode) public func placeholderTXNEchoMode() -> Int32 { unimplementedStatus }
@c(TXNEndActionGroup) public func placeholderTXNEndActionGroup() -> Int32 { unimplementedStatus }
@c(TXNFind) public func placeholderTXNFind() -> Int32 { unimplementedStatus }
@c(TXNFlattenObjectToCFDataRef) public func placeholderTXNFlattenObjectToCFDataRef() -> Int32 { unimplementedStatus }
@c(TXNFocus) public func placeholderTXNFocus() { notImplemented("TXNFocus") }
@c(TXNForceUpdate) public func placeholderTXNForceUpdate() { notImplemented("TXNForceUpdate") }
@c(TXNGetAccessibilityHIObject) public func placeholderTXNGetAccessibilityHIObject() -> Int32 { unimplementedStatus }
@c(TXNGetActionChangeCount) public func placeholderTXNGetActionChangeCount() -> Int32 { unimplementedStatus }
@c(TXNGetChangeCount) public func placeholderTXNGetChangeCount() { notImplemented("TXNGetChangeCount") }
@c(TXNGetCommandEventSupport) public func placeholderTXNGetCommandEventSupport() -> Int32 { unimplementedStatus }
@c(TXNGetContinuousTypeAttributes) public func placeholderTXNGetContinuousTypeAttributes() -> Int32 { unimplementedStatus }
@c(TXNGetCountForActionType) public func placeholderTXNGetCountForActionType() -> Int32 { unimplementedStatus }
@c(TXNGetData) public func placeholderTXNGetData() -> Int32 { unimplementedStatus }
@c(TXNGetDataEncoded) public func placeholderTXNGetDataEncoded() -> Int32 { unimplementedStatus }
@c(TXNGetEventTarget) public func placeholderTXNGetEventTarget() -> Int32 { unimplementedStatus }
@c(TXNGetFontDefaults) public func placeholderTXNGetFontDefaults() -> Int32 { unimplementedStatus }
@c(TXNGetFontMenuHandle) public func placeholderTXNGetFontMenuHandle() -> Int32 { unimplementedStatus }
@c(TXNGetHIRect) public func placeholderTXNGetHIRect() -> Int32 { unimplementedStatus }
@c(TXNGetIndexedRunInfoFromRange) public func placeholderTXNGetIndexedRunInfoFromRange() -> Int32 { unimplementedStatus }
@c(TXNGetLineCount) public func placeholderTXNGetLineCount() -> Int32 { unimplementedStatus }
@c(TXNGetLineMetrics) public func placeholderTXNGetLineMetrics() -> Int32 { unimplementedStatus }
@c(TXNGetRectBounds) public func placeholderTXNGetRectBounds() -> Int32 { unimplementedStatus }
@c(TXNGetSelection) public func placeholderTXNGetSelection() { notImplemented("TXNGetSelection") }
@c(TXNGetSleepTicks) public func placeholderTXNGetSleepTicks() { notImplemented("TXNGetSleepTicks") }
@c(TXNGetSpellCheckAsYouType) public func placeholderTXNGetSpellCheckAsYouType() { notImplemented("TXNGetSpellCheckAsYouType") }
@c(TXNGetTXNObjectControls) public func placeholderTXNGetTXNObjectControls() -> Int32 { unimplementedStatus }
@c(TXNGetViewRect) public func placeholderTXNGetViewRect() { notImplemented("TXNGetViewRect") }
@c(TXNGetWindowRef) public func placeholderTXNGetWindowRef() { notImplemented("TXNGetWindowRef") }
@c(TXNGrowWindow) public func placeholderTXNGrowWindow() { notImplemented("TXNGrowWindow") }
@c(TXNHIPointToOffset) public func placeholderTXNHIPointToOffset() -> Int32 { unimplementedStatus }
@c(TXNIdle) public func placeholderTXNIdle() { notImplemented("TXNIdle") }
@c(TXNInitTextension) public func placeholderTXNInitTextension() -> Int32 { unimplementedStatus }
@c(TXNIsObjectAttachedToSpecificWindow) public func placeholderTXNIsObjectAttachedToSpecificWindow() -> Int32 { unimplementedStatus }
@c(TXNIsObjectAttachedToWindow) public func placeholderTXNIsObjectAttachedToWindow() { notImplemented("TXNIsObjectAttachedToWindow") }
@c(TXNIsScrapPastable) public func placeholderTXNIsScrapPastable() { notImplemented("TXNIsScrapPastable") }
@c(TXNIsSelectionEmpty) public func placeholderTXNIsSelectionEmpty() { notImplemented("TXNIsSelectionEmpty") }
@c(TXNKeyDown) public func placeholderTXNKeyDown() { notImplemented("TXNKeyDown") }
@c(TXNNewFontMenuObject) public func placeholderTXNNewFontMenuObject() -> Int32 { unimplementedStatus }
@c(TXNNewObject) public func placeholderTXNNewObject() -> Int32 { unimplementedStatus }
@c(TXNOffsetToHIPoint) public func placeholderTXNOffsetToHIPoint() -> Int32 { unimplementedStatus }
@c(TXNOffsetToPoint) public func placeholderTXNOffsetToPoint() -> Int32 { unimplementedStatus }
@c(TXNPageSetup) public func placeholderTXNPageSetup() -> Int32 { unimplementedStatus }
@c(TXNPaste) public func placeholderTXNPaste() -> Int32 { unimplementedStatus }
@c(TXNPointToOffset) public func placeholderTXNPointToOffset() -> Int32 { unimplementedStatus }
@c(TXNPrepareFontMenu) public func placeholderTXNPrepareFontMenu() -> Int32 { unimplementedStatus }
@c(TXNPrint) public func placeholderTXNPrint() -> Int32 { unimplementedStatus }
@c(TXNReadFromCFURL) public func placeholderTXNReadFromCFURL() -> Int32 { unimplementedStatus }
@c(TXNRecalcTextLayout) public func placeholderTXNRecalcTextLayout() { notImplemented("TXNRecalcTextLayout") }
@c(TXNRedo) public func placeholderTXNRedo() { notImplemented("TXNRedo") }
@c(TXNRegisterScrollInfoProc) public func placeholderTXNRegisterScrollInfoProc() { notImplemented("TXNRegisterScrollInfoProc") }
@c(TXNResizeFrame) public func placeholderTXNResizeFrame() { notImplemented("TXNResizeFrame") }
@c(TXNRevert) public func placeholderTXNRevert() -> Int32 { unimplementedStatus }
@c(TXNSave) public func placeholderTXNSave() -> Int32 { unimplementedStatus }
@c(TXNScroll) public func placeholderTXNScroll() -> Int32 { unimplementedStatus }
@c(TXNSelectAll) public func placeholderTXNSelectAll() { notImplemented("TXNSelectAll") }
@c(TXNSetActionNameMapper) public func placeholderTXNSetActionNameMapper() -> Int32 { unimplementedStatus }
@c(TXNSetBackground) public func placeholderTXNSetBackground() -> Int32 { unimplementedStatus }
@c(TXNSetCommandEventSupport) public func placeholderTXNSetCommandEventSupport() -> Int32 { unimplementedStatus }
@c(TXNSetContextualMenuSetup) public func placeholderTXNSetContextualMenuSetup() -> Int32 { unimplementedStatus }
@c(TXNSetData) public func placeholderTXNSetData() -> Int32 { unimplementedStatus }
@c(TXNSetDataFromCFURLRef) public func placeholderTXNSetDataFromCFURLRef() -> Int32 { unimplementedStatus }
@c(TXNSetDataFromFile) public func placeholderTXNSetDataFromFile() -> Int32 { unimplementedStatus }
@c(TXNSetEventTarget) public func placeholderTXNSetEventTarget() -> Int32 { unimplementedStatus }
@c(TXNSetFontDefaults) public func placeholderTXNSetFontDefaults() -> Int32 { unimplementedStatus }
@c(TXNSetFrameBounds) public func placeholderTXNSetFrameBounds() { notImplemented("TXNSetFrameBounds") }
@c(TXNSetHIRectBounds) public func placeholderTXNSetHIRectBounds() { notImplemented("TXNSetHIRectBounds") }
@c(TXNSetRectBounds) public func placeholderTXNSetRectBounds() { notImplemented("TXNSetRectBounds") }
@c(TXNSetScrollbarState) public func placeholderTXNSetScrollbarState() -> Int32 { unimplementedStatus }
@c(TXNSetSelection) public func placeholderTXNSetSelection() -> Int32 { unimplementedStatus }
@c(TXNSetSpellCheckAsYouType) public func placeholderTXNSetSpellCheckAsYouType() -> Int32 { unimplementedStatus }
@c(TXNSetTXNObjectControls) public func placeholderTXNSetTXNObjectControls() -> Int32 { unimplementedStatus }
@c(TXNSetTypeAttributes) public func placeholderTXNSetTypeAttributes() -> Int32 { unimplementedStatus }
@c(TXNSetViewRect) public func placeholderTXNSetViewRect() { notImplemented("TXNSetViewRect") }
@c(TXNShowOffset) public func placeholderTXNShowOffset() { notImplemented("TXNShowOffset") }
@c(TXNShowSelection) public func placeholderTXNShowSelection() { notImplemented("TXNShowSelection") }
@c(TXNTerminateTextension) public func placeholderTXNTerminateTextension() { notImplemented("TXNTerminateTextension") }
@c(TXNUndo) public func placeholderTXNUndo() { notImplemented("TXNUndo") }
@c(TXNUpdate) public func placeholderTXNUpdate() { notImplemented("TXNUpdate") }
@c(TXNVersionInformation) public func placeholderTXNVersionInformation() { notImplemented("TXNVersionInformation") }
@c(TXNWriteRangeToCFURL) public func placeholderTXNWriteRangeToCFURL() -> Int32 { unimplementedStatus }
@c(TXNZoomWindow) public func placeholderTXNZoomWindow() { notImplemented("TXNZoomWindow") }
@c(TerminateTextService) public func placeholderTerminateTextService() { notImplemented("TerminateTextService") }
@c(TestControl) public func placeholderTestControl() { notImplemented("TestControl") }
@c(TextServiceEventRef) public func placeholderTextServiceEventRef() { notImplemented("TextServiceEventRef") }
@c(ToggleDrawer) public func placeholderToggleDrawer() -> Int32 { unimplementedStatus }
@c(TrackBox) public func placeholderTrackBox() { notImplemented("TrackBox") }
@c(TrackControl) public func placeholderTrackControl() { notImplemented("TrackControl") }
@c(TrackDrag) public func placeholderTrackDrag() -> Int16 { Int16(unimplementedStatus) }
@c(TrackGoAway) public func placeholderTrackGoAway() { notImplemented("TrackGoAway") }
@c(TrackMouseLocation) public func placeholderTrackMouseLocation() -> Int32 { unimplementedStatus }
@c(TrackMouseLocationWithOptions) public func placeholderTrackMouseLocationWithOptions() -> Int32 { unimplementedStatus }
@c(TrackMouseRegion) public func placeholderTrackMouseRegion() -> Int32 { unimplementedStatus }
@c(TrackWindowProxyDrag) public func placeholderTrackWindowProxyDrag() -> Int32 { unimplementedStatus }
@c(TrackWindowProxyFromExistingDrag) public func placeholderTrackWindowProxyFromExistingDrag() -> Int32 { unimplementedStatus }
@c(TransitionWindow) public func placeholderTransitionWindow() -> Int32 { unimplementedStatus }
@c(TransitionWindowAndParent) public func placeholderTransitionWindowAndParent() -> Int32 { unimplementedStatus }
@c(TransitionWindowWithOptions) public func placeholderTransitionWindowWithOptions() -> Int32 { unimplementedStatus }
@c(TranslateFile) public func placeholderTranslateFile() -> Int16 { Int16(unimplementedStatus) }
@c(TranslateScrap) public func placeholderTranslateScrap() -> Int16 { Int16(unimplementedStatus) }
@c(TruncateThemeText) public func placeholderTruncateThemeText() -> Int32 { unimplementedStatus }
@c(TypeSelectClear) public func placeholderTypeSelectClear() { notImplemented("TypeSelectClear") }
@c(TypeSelectCompare) public func placeholderTypeSelectCompare() { notImplemented("TypeSelectCompare") }
@c(TypeSelectFindItem) public func placeholderTypeSelectFindItem() { notImplemented("TypeSelectFindItem") }
@c(TypeSelectNewKey) public func placeholderTypeSelectNewKey() { notImplemented("TypeSelectNewKey") }
@c(UnloadScrap) public func placeholderUnloadScrap() -> Int32 { unimplementedStatus }
@c(UnregisterAppearanceClient) public func placeholderUnregisterAppearanceClient() -> Int32 { unimplementedStatus }
@c(UnregisterToolboxObjectClass) public func placeholderUnregisterToolboxObjectClass() -> Int32 { unimplementedStatus }
@c(UpdateCollapsedWindowDockTile) public func placeholderUpdateCollapsedWindowDockTile() -> Int32 { unimplementedStatus }
@c(UpdateControls) public func placeholderUpdateControls() { notImplemented("UpdateControls") }
@c(UpdateDataBrowserItems) public func placeholderUpdateDataBrowserItems() -> Int32 { unimplementedStatus }
@c(UpdateDialog) public func placeholderUpdateDialog() { notImplemented("UpdateDialog") }
@c(UpdateDragHilite) public func placeholderUpdateDragHilite() -> Int16 { Int16(unimplementedStatus) }
@c(UpdateInvalidMenuItems) public func placeholderUpdateInvalidMenuItems() -> Int32 { unimplementedStatus }
@c(UpdateStandardFontMenu) public func placeholderUpdateStandardFontMenu() -> Int32 { unimplementedStatus }
@c(UpdateTranslationProgress) public func placeholderUpdateTranslationProgress() -> Int16 { Int16(unimplementedStatus) }
@c(UseInputWindow) public func placeholderUseInputWindow() -> Int16 { Int16(unimplementedStatus) }
@c(UseThemeFont) public func placeholderUseThemeFont() -> Int32 { unimplementedStatus }
@c(ValidWindowRect) public func placeholderValidWindowRect() -> Int32 { unimplementedStatus }
@c(ValidWindowRgn) public func placeholderValidWindowRgn() -> Int32 { unimplementedStatus }
@c(WaitMouseMoved) public func placeholderWaitMouseMoved() { notImplemented("WaitMouseMoved") }
@c(WaitMouseUp) public func placeholderWaitMouseUp() { notImplemented("WaitMouseUp") }
@c(WaitNextEvent) public func placeholderWaitNextEvent() { notImplemented("WaitNextEvent") }
@c(WindowPathSelect) public func placeholderWindowPathSelect() -> Int32 { unimplementedStatus }
@c(ZoomRects) public func placeholderZoomRects() -> Int16 { Int16(unimplementedStatus) }
@c(ZoomRegion) public func placeholderZoomRegion() -> Int16 { Int16(unimplementedStatus) }
@c(ZoomWindow) public func placeholderZoomWindow() { notImplemented("ZoomWindow") }
@c(ZoomWindowIdeal) public func placeholderZoomWindowIdeal() -> Int32 { unimplementedStatus }

// Exported by the 32-bit library but declared by no header of the current SDK.
@c(ActivatePalette) public func placeholderActivatePalette() { notImplemented("ActivatePalette") }
@c(AnimateEntry) public func placeholderAnimateEntry() { notImplemented("AnimateEntry") }
@c(AnimatePalette) public func placeholderAnimatePalette() { notImplemented("AnimatePalette") }
@c(AutoPositionWindow) public func placeholderAutoPositionWindow() { notImplemented("AutoPositionWindow") }
@c(BlockUntilNextEventMatchingListInMode) public func placeholderBlockUntilNextEventMatchingListInMode() { notImplemented("BlockUntilNextEventMatchingListInMode") }
@c(CalculateDecayedScrollDelay) public func placeholderCalculateDecayedScrollDelay() { notImplemented("CalculateDecayedScrollDelay") }
@c(CheckWindowPosition) public func placeholderCheckWindowPosition() { notImplemented("CheckWindowPosition") }
@c(ConfirmAppShowHideEvent) public func placeholderConfirmAppShowHideEvent() { notImplemented("ConfirmAppShowHideEvent") }
@c(ConvertPlatformEventRecordAndPost) public func placeholderConvertPlatformEventRecordAndPost() { notImplemented("ConvertPlatformEventRecordAndPost") }
@c(ConvertRawKeyToEventRecord) public func placeholderConvertRawKeyToEventRecord() { notImplemented("ConvertRawKeyToEventRecord") }
@c(CouldBeMenuKeyEvent) public func placeholderCouldBeMenuKeyEvent() { notImplemented("CouldBeMenuKeyEvent") }
@c(CreateCGImageFromPixMapList) public func placeholderCreateCGImageFromPixMapList() { notImplemented("CreateCGImageFromPixMapList") }
@c(CreateControlEvent) public func placeholderCreateControlEvent() { notImplemented("CreateControlEvent") }
@c(CreateLanguageIdentifierForItl2ResID) public func placeholderCreateLanguageIdentifierForItl2ResID() { notImplemented("CreateLanguageIdentifierForItl2ResID") }
@c(CreateLocaleIdentifierForItl0Itl1ResID) public func placeholderCreateLocaleIdentifierForItl0Itl1ResID() { notImplemented("CreateLocaleIdentifierForItl0Itl1ResID") }
@c(CreateNibReferenceFromURLInSimulator) public func placeholderCreateNibReferenceFromURLInSimulator() { notImplemented("CreateNibReferenceFromURLInSimulator") }
@c(CreatePortForWindow) public func placeholderCreatePortForWindow() { notImplemented("CreatePortForWindow") }
@c(CreateShrinkToFitEditControl) public func placeholderCreateShrinkToFitEditControl() { notImplemented("CreateShrinkToFitEditControl") }
@c(CreateWindowWithCGSWindow) public func placeholderCreateWindowWithCGSWindow() { notImplemented("CreateWindowWithCGSWindow") }
@c(DisableTextService) public func placeholderDisableTextService() { notImplemented("DisableTextService") }
@c(DisposeDataBrowserCompareUPP) public func placeholderDisposeDataBrowserCompareUPP() { notImplemented("DisposeDataBrowserCompareUPP") }
@c(DisposeDataBrowserCustomAcceptDragUPP) public func placeholderDisposeDataBrowserCustomAcceptDragUPP() { notImplemented("DisposeDataBrowserCustomAcceptDragUPP") }
@c(DisposeDataBrowserCustomDragRgnUPP) public func placeholderDisposeDataBrowserCustomDragRgnUPP() { notImplemented("DisposeDataBrowserCustomDragRgnUPP") }
@c(DisposeDataBrowserCustomDrawUPP) public func placeholderDisposeDataBrowserCustomDrawUPP() { notImplemented("DisposeDataBrowserCustomDrawUPP") }
@c(DisposeDataBrowserCustomEditUPP) public func placeholderDisposeDataBrowserCustomEditUPP() { notImplemented("DisposeDataBrowserCustomEditUPP") }
@c(DisposeDataBrowserCustomHitTestUPP) public func placeholderDisposeDataBrowserCustomHitTestUPP() { notImplemented("DisposeDataBrowserCustomHitTestUPP") }
@c(DisposeDataBrowserCustomReceiveDragUPP) public func placeholderDisposeDataBrowserCustomReceiveDragUPP() { notImplemented("DisposeDataBrowserCustomReceiveDragUPP") }
@c(DisposeDataBrowserCustomTrackingUPP) public func placeholderDisposeDataBrowserCustomTrackingUPP() { notImplemented("DisposeDataBrowserCustomTrackingUPP") }
@c(DisposeDataBrowserGetHelpContentUPP) public func placeholderDisposeDataBrowserGetHelpContentUPP() { notImplemented("DisposeDataBrowserGetHelpContentUPP") }
@c(DisposeDataBrowserGetSetItemDataUPP) public func placeholderDisposeDataBrowserGetSetItemDataUPP() { notImplemented("DisposeDataBrowserGetSetItemDataUPP") }
@c(DisposeEventLoopObserverUPP) public func placeholderDisposeEventLoopObserverUPP() { notImplemented("DisposeEventLoopObserverUPP") }
@c(DisposeEventParamPromiseUPP) public func placeholderDisposeEventParamPromiseUPP() { notImplemented("DisposeEventParamPromiseUPP") }
@c(DisposeMenuItemDrawingWithContextUPP) public func placeholderDisposeMenuItemDrawingWithContextUPP() { notImplemented("DisposeMenuItemDrawingWithContextUPP") }
@c(DisposeMenuTitleDrawingWithContextUPP) public func placeholderDisposeMenuTitleDrawingWithContextUPP() { notImplemented("DisposeMenuTitleDrawingWithContextUPP") }
@c(DisposeNavPreviewMetadataUPP) public func placeholderDisposeNavPreviewMetadataUPP() { notImplemented("DisposeNavPreviewMetadataUPP") }
@c(DisposePalette) public func placeholderDisposePalette() { notImplemented("DisposePalette") }
@c(DisposeTXNActionNameMapperWithUserDataUPP) public func placeholderDisposeTXNActionNameMapperWithUserDataUPP() { notImplemented("DisposeTXNActionNameMapperWithUserDataUPP") }
@c(DisposeTXNIncomingDataFilterUPP) public func placeholderDisposeTXNIncomingDataFilterUPP() { notImplemented("DisposeTXNIncomingDataFilterUPP") }
@c(DisposeTXNInvalidationUPP) public func placeholderDisposeTXNInvalidationUPP() { notImplemented("DisposeTXNInvalidationUPP") }
@c(DisposeTXNMouseLocationUPP) public func placeholderDisposeTXNMouseLocationUPP() { notImplemented("DisposeTXNMouseLocationUPP") }
@c(DisposeTXNScrollUPP) public func placeholderDisposeTXNScrollUPP() { notImplemented("DisposeTXNScrollUPP") }
@c(DisposeThemeTabTitleDrawWithContextUPP) public func placeholderDisposeThemeTabTitleDrawWithContextUPP() { notImplemented("DisposeThemeTabTitleDrawWithContextUPP") }
@c(Dispose_DataBrowserItemNotificationUPP) public func placeholderDispose_DataBrowserItemNotificationUPP() { notImplemented("Dispose_DataBrowserItemNotificationUPP") }
@c(DrawThemeText) public func placeholderDrawThemeText() { notImplemented("DrawThemeText") }
@c(EnableTextService) public func placeholderEnableTextService() { notImplemented("EnableTextService") }
@c(EraseWindowRegion) public func placeholderEraseWindowRegion() { notImplemented("EraseWindowRegion") }
@c(GetApplicationEventLaunchData) public func placeholderGetApplicationEventLaunchData() { notImplemented("GetApplicationEventLaunchData") }
@c(GetAuxiliaryControlRecord) public func placeholderGetAuxiliaryControlRecord() { notImplemented("GetAuxiliaryControlRecord") }
@c(GetCarbonAccessibilityCallbacks) public func placeholderGetCarbonAccessibilityCallbacks() { notImplemented("GetCarbonAccessibilityCallbacks") }
@c(GetControlSystemProperty) public func placeholderGetControlSystemProperty() { notImplemented("GetControlSystemProperty") }
@c(GetDITLItemRectangle) public func placeholderGetDITLItemRectangle() { notImplemented("GetDITLItemRectangle") }
@c(GetDataBrowserItemDataMenu) public func placeholderGetDataBrowserItemDataMenu() { notImplemented("GetDataBrowserItemDataMenu") }
@c(GetDataBrowserItemDataType) public func placeholderGetDataBrowserItemDataType() { notImplemented("GetDataBrowserItemDataType") }
@c(GetDragRegion) public func placeholderGetDragRegion() { notImplemented("GetDragRegion") }
@c(GetEventAttributes) public func placeholderGetEventAttributes() { notImplemented("GetEventAttributes") }
@c(GetEventHandlerFromCallRef) public func placeholderGetEventHandlerFromCallRef() { notImplemented("GetEventHandlerFromCallRef") }
@c(GetEventPlatformEventRecord) public func placeholderGetEventPlatformEventRecord() { notImplemented("GetEventPlatformEventRecord") }
@c(GetEventPriority) public func placeholderGetEventPriority() { notImplemented("GetEventPriority") }
@c(GetItlResourceIDsForLocale) public func placeholderGetItlResourceIDsForLocale() { notImplemented("GetItlResourceIDsForLocale") }
@c(GetKeyScriptState) public func placeholderGetKeyScriptState() { notImplemented("GetKeyScriptState") }
@c(GetKeyStringScript) public func placeholderGetKeyStringScript() { notImplemented("GetKeyStringScript") }
@c(GetKeyboardEventKeyChar) public func placeholderGetKeyboardEventKeyChar() { notImplemented("GetKeyboardEventKeyChar") }
@c(GetKeyboardEventKeyCode) public func placeholderGetKeyboardEventKeyCode() { notImplemented("GetKeyboardEventKeyCode") }
@c(GetKeyboardEventKeyModifiers) public func placeholderGetKeyboardEventKeyModifiers() { notImplemented("GetKeyboardEventKeyModifiers") }
@c(GetKeyboardType) public func placeholderGetKeyboardType() { notImplemented("GetKeyboardType") }
@c(GetMainMenuNameFromNibRef) public func placeholderGetMainMenuNameFromNibRef() { notImplemented("GetMainMenuNameFromNibRef") }
@c(GetMenuBarEventTarget) public func placeholderGetMenuBarEventTarget() { notImplemented("GetMenuBarEventTarget") }
@c(GetMenuItemBounds) public func placeholderGetMenuItemBounds() { notImplemented("GetMenuItemBounds") }
@c(GetMenuTitleRect) public func placeholderGetMenuTitleRect() { notImplemented("GetMenuTitleRect") }
@c(GetNativeWindowFromWindowRef) public func placeholderGetNativeWindowFromWindowRef() { notImplemented("GetNativeWindowFromWindowRef") }
@c(GetNextMenu) public func placeholderGetNextMenu() { notImplemented("GetNextMenu") }
@c(GetPalette) public func placeholderGetPalette() { notImplemented("GetPalette") }
@c(GetPixMapList) public func placeholderGetPixMapList() { notImplemented("GetPixMapList") }
@c(GetPixMapListBoundsCG) public func placeholderGetPixMapListBoundsCG() { notImplemented("GetPixMapListBoundsCG") }
@c(GetPixMapListCount) public func placeholderGetPixMapListCount() { notImplemented("GetPixMapListCount") }
@c(GetPreviousMenu) public func placeholderGetPreviousMenu() { notImplemented("GetPreviousMenu") }
@c(GetScriptKeyString) public func placeholderGetScriptKeyString() { notImplemented("GetScriptKeyString") }
@c(GetThemeFontInfo) public func placeholderGetThemeFontInfo() { notImplemented("GetThemeFontInfo") }
@c(GetThemeTabDrawRegion) public func placeholderGetThemeTabDrawRegion() { notImplemented("GetThemeTabDrawRegion") }
@c(GetThemeTabDrawRegionWithDrawInfo) public func placeholderGetThemeTabDrawRegionWithDrawInfo() { notImplemented("GetThemeTabDrawRegionWithDrawInfo") }
@c(GetThemeTabPaneContentRegion) public func placeholderGetThemeTabPaneContentRegion() { notImplemented("GetThemeTabPaneContentRegion") }
@c(GetThemeTabPaneDrawRegion) public func placeholderGetThemeTabPaneDrawRegion() { notImplemented("GetThemeTabPaneDrawRegion") }
@c(GetThemeWindowTitleBaselineOffset) public func placeholderGetThemeWindowTitleBaselineOffset() { notImplemented("GetThemeWindowTitleBaselineOffset") }
@c(GetTopLevelObjectsFromNibRef) public func placeholderGetTopLevelObjectsFromNibRef() { notImplemented("GetTopLevelObjectsFromNibRef") }
@c(GetWindowGadgetDropThreshold) public func placeholderGetWindowGadgetDropThreshold() { notImplemented("GetWindowGadgetDropThreshold") }
@c(GetWindowNamesFromNibRef) public func placeholderGetWindowNamesFromNibRef() { notImplemented("GetWindowNamesFromNibRef") }
@c(GetWindowRefFromNativeWindow) public func placeholderGetWindowRefFromNativeWindow() { notImplemented("GetWindowRefFromNativeWindow") }
@c(GetWindowSystemProperty) public func placeholderGetWindowSystemProperty() { notImplemented("GetWindowSystemProperty") }
@c(GetWindowTransform) public func placeholderGetWindowTransform() { notImplemented("GetWindowTransform") }
@c(HICocoaViewCreate) public func placeholderHICocoaViewCreate() { notImplemented("HICocoaViewCreate") }
@c(HICocoaViewGetView) public func placeholderHICocoaViewGetView() { notImplemented("HICocoaViewGetView") }
@c(HICocoaViewSetView) public func placeholderHICocoaViewSetView() { notImplemented("HICocoaViewSetView") }
@c(HIDragGetMouse) public func placeholderHIDragGetMouse() { notImplemented("HIDragGetMouse") }
@c(HIDragGetOrigin) public func placeholderHIDragGetOrigin() { notImplemented("HIDragGetOrigin") }
@c(HIDragSetMouse) public func placeholderHIDragSetMouse() { notImplemented("HIDragSetMouse") }
@c(HIDragTrack) public func placeholderHIDragTrack() { notImplemented("HIDragTrack") }
@c(HIDragWaitForGesture) public func placeholderHIDragWaitForGesture() { notImplemented("HIDragWaitForGesture") }
@c(HIEditUnicodeTextSetFormatter) public func placeholderHIEditUnicodeTextSetFormatter() { notImplemented("HIEditUnicodeTextSetFormatter") }
@c(HILevelIndicatorGetCriticalValue) public func placeholderHILevelIndicatorGetCriticalValue() { notImplemented("HILevelIndicatorGetCriticalValue") }
@c(HILevelIndicatorGetMajorTickMarkCount) public func placeholderHILevelIndicatorGetMajorTickMarkCount() { notImplemented("HILevelIndicatorGetMajorTickMarkCount") }
@c(HILevelIndicatorGetStyle) public func placeholderHILevelIndicatorGetStyle() { notImplemented("HILevelIndicatorGetStyle") }
@c(HILevelIndicatorGetTickMarkCount) public func placeholderHILevelIndicatorGetTickMarkCount() { notImplemented("HILevelIndicatorGetTickMarkCount") }
@c(HILevelIndicatorGetTickMarkPosition) public func placeholderHILevelIndicatorGetTickMarkPosition() { notImplemented("HILevelIndicatorGetTickMarkPosition") }
@c(HILevelIndicatorGetWarningValue) public func placeholderHILevelIndicatorGetWarningValue() { notImplemented("HILevelIndicatorGetWarningValue") }
@c(HILevelIndicatorHasDarkBackground) public func placeholderHILevelIndicatorHasDarkBackground() { notImplemented("HILevelIndicatorHasDarkBackground") }
@c(HILevelIndicatorSetCriticalValue) public func placeholderHILevelIndicatorSetCriticalValue() { notImplemented("HILevelIndicatorSetCriticalValue") }
@c(HILevelIndicatorSetHasDarkBackground) public func placeholderHILevelIndicatorSetHasDarkBackground() { notImplemented("HILevelIndicatorSetHasDarkBackground") }
@c(HILevelIndicatorSetMajorTickMarkCount) public func placeholderHILevelIndicatorSetMajorTickMarkCount() { notImplemented("HILevelIndicatorSetMajorTickMarkCount") }
@c(HILevelIndicatorSetStyle) public func placeholderHILevelIndicatorSetStyle() { notImplemented("HILevelIndicatorSetStyle") }
@c(HILevelIndicatorSetTickMarkCount) public func placeholderHILevelIndicatorSetTickMarkCount() { notImplemented("HILevelIndicatorSetTickMarkCount") }
@c(HILevelIndicatorSetTickMarkPosition) public func placeholderHILevelIndicatorSetTickMarkPosition() { notImplemented("HILevelIndicatorSetTickMarkPosition") }
@c(HILevelIndicatorSetWarningValue) public func placeholderHILevelIndicatorSetWarningValue() { notImplemented("HILevelIndicatorSetWarningValue") }
@c(HIPerfTestDrawWindow) public func placeholderHIPerfTestDrawWindow() { notImplemented("HIPerfTestDrawWindow") }
@c(HIPerfTestLiveResize) public func placeholderHIPerfTestLiveResize() { notImplemented("HIPerfTestLiveResize") }
@c(HIPerfTestLiveScroll) public func placeholderHIPerfTestLiveScroll() { notImplemented("HIPerfTestLiveScroll") }
@c(HIPerfTestMenuBarScan) public func placeholderHIPerfTestMenuBarScan() { notImplemented("HIPerfTestMenuBarScan") }
@c(HIScrollViewGetAllowGrow) public func placeholderHIScrollViewGetAllowGrow() { notImplemented("HIScrollViewGetAllowGrow") }
@c(HIScrollViewSetAllowGrow) public func placeholderHIScrollViewSetAllowGrow() { notImplemented("HIScrollViewSetAllowGrow") }
@c(HITextViewChangeAttributes) public func placeholderHITextViewChangeAttributes() { notImplemented("HITextViewChangeAttributes") }
@c(HIThemeSetTextStroke) public func placeholderHIThemeSetTextStroke() { notImplemented("HIThemeSetTextStroke") }
@c(HIViewDrawNSImage) public func placeholderHIViewDrawNSImage() { notImplemented("HIViewDrawNSImage") }
@c(HIViewGetClickThrough) public func placeholderHIViewGetClickThrough() { notImplemented("HIViewGetClickThrough") }
@c(HIViewRenderInContext) public func placeholderHIViewRenderInContext() { notImplemented("HIViewRenderInContext") }
@c(HIViewSetClickThrough) public func placeholderHIViewSetClickThrough() { notImplemented("HIViewSetClickThrough") }
@c(HIWindowGetBottomBarHeight) public func placeholderHIWindowGetBottomBarHeight() { notImplemented("HIWindowGetBottomBarHeight") }
@c(HIWindowSetBottomBarHeight) public func placeholderHIWindowSetBottomBarHeight() { notImplemented("HIWindowSetBottomBarHeight") }
@c(HLTBEventDispatcher) public func placeholderHLTBEventDispatcher() { notImplemented("HLTBEventDispatcher") }
@c(HMSetMenuItem) public func placeholderHMSetMenuItem() { notImplemented("HMSetMenuItem") }
@c(IBCarbonControlCreateOrderedAuxiliaryDataTypeNames) public func placeholderIBCarbonControlCreateOrderedAuxiliaryDataTypeNames() { notImplemented("IBCarbonControlCreateOrderedAuxiliaryDataTypeNames") }
@c(IBCarbonControlGetAuxiliaryDataTypeForTypeCode) public func placeholderIBCarbonControlGetAuxiliaryDataTypeForTypeCode() { notImplemented("IBCarbonControlGetAuxiliaryDataTypeForTypeCode") }
@c(IBCarbonControlGetAuxiliaryKeys) public func placeholderIBCarbonControlGetAuxiliaryKeys() { notImplemented("IBCarbonControlGetAuxiliaryKeys") }
@c(IBCarbonControlGetAuxiliaryValue) public func placeholderIBCarbonControlGetAuxiliaryValue() { notImplemented("IBCarbonControlGetAuxiliaryValue") }
@c(IBCarbonControlGetDefaultValueForAuxiliaryDataType) public func placeholderIBCarbonControlGetDefaultValueForAuxiliaryDataType() { notImplemented("IBCarbonControlGetDefaultValueForAuxiliaryDataType") }
@c(IBCarbonControlGetFormatForAuxiliaryDataType) public func placeholderIBCarbonControlGetFormatForAuxiliaryDataType() { notImplemented("IBCarbonControlGetFormatForAuxiliaryDataType") }
@c(IBCarbonControlIsValidAuxiliaryValueForType) public func placeholderIBCarbonControlIsValidAuxiliaryValueForType() { notImplemented("IBCarbonControlIsValidAuxiliaryValueForType") }
@c(IBCarbonControlPrepareAuxiliaryValuesForIB) public func placeholderIBCarbonControlPrepareAuxiliaryValuesForIB() { notImplemented("IBCarbonControlPrepareAuxiliaryValuesForIB") }
@c(IBCarbonControlPrepareAuxiliaryValuesForSave) public func placeholderIBCarbonControlPrepareAuxiliaryValuesForSave() { notImplemented("IBCarbonControlPrepareAuxiliaryValuesForSave") }
@c(IBCarbonControlRemoveAuxiliaryValue) public func placeholderIBCarbonControlRemoveAuxiliaryValue() { notImplemented("IBCarbonControlRemoveAuxiliaryValue") }
@c(IBCarbonControlSetAuxiliaryValue) public func placeholderIBCarbonControlSetAuxiliaryValue() { notImplemented("IBCarbonControlSetAuxiliaryValue") }
@c(IBCarbonHIViewGetParameterNames) public func placeholderIBCarbonHIViewGetParameterNames() { notImplemented("IBCarbonHIViewGetParameterNames") }
@c(IBCarbonHIViewGetParameterValue) public func placeholderIBCarbonHIViewGetParameterValue() { notImplemented("IBCarbonHIViewGetParameterValue") }
@c(IBCarbonHIViewPrepareParameterValuesForIB) public func placeholderIBCarbonHIViewPrepareParameterValuesForIB() { notImplemented("IBCarbonHIViewPrepareParameterValuesForIB") }
@c(IBCarbonHIViewRemoveParameterValue) public func placeholderIBCarbonHIViewRemoveParameterValue() { notImplemented("IBCarbonHIViewRemoveParameterValue") }
@c(IBCarbonHIViewSetParameterValue) public func placeholderIBCarbonHIViewSetParameterValue() { notImplemented("IBCarbonHIViewSetParameterValue") }
@c(IBCreateStringFromOSType) public func placeholderIBCreateStringFromOSType() { notImplemented("IBCreateStringFromOSType") }
@c(IBOSTypeFromString) public func placeholderIBOSTypeFromString() { notImplemented("IBOSTypeFromString") }
@c(IBXCoderCodeArray) public func placeholderIBXCoderCodeArray() { notImplemented("IBXCoderCodeArray") }
@c(IBXCoderCodeBoolean) public func placeholderIBXCoderCodeBoolean() { notImplemented("IBXCoderCodeBoolean") }
@c(IBXCoderCodeChar) public func placeholderIBXCoderCodeChar() { notImplemented("IBXCoderCodeChar") }
@c(IBXCoderCodeDictionary) public func placeholderIBXCoderCodeDictionary() { notImplemented("IBXCoderCodeDictionary") }
@c(IBXCoderCodeDouble) public func placeholderIBXCoderCodeDouble() { notImplemented("IBXCoderCodeDouble") }
@c(IBXCoderCodeFloat) public func placeholderIBXCoderCodeFloat() { notImplemented("IBXCoderCodeFloat") }
@c(IBXCoderCodeInt) public func placeholderIBXCoderCodeInt() { notImplemented("IBXCoderCodeInt") }
@c(IBXCoderCodeLong) public func placeholderIBXCoderCodeLong() { notImplemented("IBXCoderCodeLong") }
@c(IBXCoderCodeOSType) public func placeholderIBXCoderCodeOSType() { notImplemented("IBXCoderCodeOSType") }
@c(IBXCoderCodeObject) public func placeholderIBXCoderCodeObject() { notImplemented("IBXCoderCodeObject") }
@c(IBXCoderCodeShort) public func placeholderIBXCoderCodeShort() { notImplemented("IBXCoderCodeShort") }
@c(IBXCoderCodeString) public func placeholderIBXCoderCodeString() { notImplemented("IBXCoderCodeString") }
@c(IBXCoderCodeUnsignedChar) public func placeholderIBXCoderCodeUnsignedChar() { notImplemented("IBXCoderCodeUnsignedChar") }
@c(IBXCoderCodeUnsignedInt) public func placeholderIBXCoderCodeUnsignedInt() { notImplemented("IBXCoderCodeUnsignedInt") }
@c(IBXCoderCodeUnsignedLong) public func placeholderIBXCoderCodeUnsignedLong() { notImplemented("IBXCoderCodeUnsignedLong") }
@c(IBXCoderCodeUnsignedShort) public func placeholderIBXCoderCodeUnsignedShort() { notImplemented("IBXCoderCodeUnsignedShort") }
@c(IBXCoderCreate) public func placeholderIBXCoderCreate() { notImplemented("IBXCoderCreate") }
@c(IBXCoderDelete) public func placeholderIBXCoderDelete() { notImplemented("IBXCoderDelete") }
@c(IBXCoderGetCoding) public func placeholderIBXCoderGetCoding() { notImplemented("IBXCoderGetCoding") }
@c(IBXDecoderContext) public func placeholderIBXDecoderContext() { notImplemented("IBXDecoderContext") }
@c(IBXDecoderCreate) public func placeholderIBXDecoderCreate() { notImplemented("IBXDecoderCreate") }
@c(IBXDecoderDecodeBoolean) public func placeholderIBXDecoderDecodeBoolean() { notImplemented("IBXDecoderDecodeBoolean") }
@c(IBXDecoderDecodeDouble) public func placeholderIBXDecoderDecodeDouble() { notImplemented("IBXDecoderDecodeDouble") }
@c(IBXDecoderDecodeFloat) public func placeholderIBXDecoderDecodeFloat() { notImplemented("IBXDecoderDecodeFloat") }
@c(IBXDecoderDecodeInt) public func placeholderIBXDecoderDecodeInt() { notImplemented("IBXDecoderDecodeInt") }
@c(IBXDecoderDecodeLong) public func placeholderIBXDecoderDecodeLong() { notImplemented("IBXDecoderDecodeLong") }
@c(IBXDecoderDecodeOSType) public func placeholderIBXDecoderDecodeOSType() { notImplemented("IBXDecoderDecodeOSType") }
@c(IBXDecoderDecodeObject) public func placeholderIBXDecoderDecodeObject() { notImplemented("IBXDecoderDecodeObject") }
@c(IBXDecoderDecodeShort) public func placeholderIBXDecoderDecodeShort() { notImplemented("IBXDecoderDecodeShort") }
@c(IBXDecoderDecodeString) public func placeholderIBXDecoderDecodeString() { notImplemented("IBXDecoderDecodeString") }
@c(IBXDecoderDecodeUnsignedInt) public func placeholderIBXDecoderDecodeUnsignedInt() { notImplemented("IBXDecoderDecodeUnsignedInt") }
@c(IBXDecoderDecodeUnsignedShort) public func placeholderIBXDecoderDecodeUnsignedShort() { notImplemented("IBXDecoderDecodeUnsignedShort") }
@c(IBXDecoderDelete) public func placeholderIBXDecoderDelete() { notImplemented("IBXDecoderDelete") }
@c(IBXDecoderIsRunningInSimulator) public func placeholderIBXDecoderIsRunningInSimulator() { notImplemented("IBXDecoderIsRunningInSimulator") }
@c(IBXDecoderLoad) public func placeholderIBXDecoderLoad() { notImplemented("IBXDecoderLoad") }
@c(IBXDecoderLoadFromData) public func placeholderIBXDecoderLoadFromData() { notImplemented("IBXDecoderLoadFromData") }
@c(IBXDecoderSetIsRunningInSimulator) public func placeholderIBXDecoderSetIsRunningInSimulator() { notImplemented("IBXDecoderSetIsRunningInSimulator") }
@c(INIT_ScriptHL) public func placeholderINIT_ScriptHL() { notImplemented("INIT_ScriptHL") }
@c(InstallEventLoopTimerInMode) public func placeholderInstallEventLoopTimerInMode() { notImplemented("InstallEventLoopTimerInMode") }
@c(InstallIdleTimer) public func placeholderInstallIdleTimer() { notImplemented("InstallIdleTimer") }
@c(IntlCountResources) public func placeholderIntlCountResources() { notImplemented("IntlCountResources") }
@c(IntlGetIndexedResInfo) public func placeholderIntlGetIndexedResInfo() { notImplemented("IntlGetIndexedResInfo") }
@c(IntlGetScriptCustomResourceID) public func placeholderIntlGetScriptCustomResourceID() { notImplemented("IntlGetScriptCustomResourceID") }
@c(IntlGetValue) public func placeholderIntlGetValue() { notImplemented("IntlGetValue") }
@c(IntlIsCustom) public func placeholderIntlIsCustom() { notImplemented("IntlIsCustom") }
@c(IntlResourceIDToScriptCode) public func placeholderIntlResourceIDToScriptCode() { notImplemented("IntlResourceIDToScriptCode") }
@c(IntlSetValue) public func placeholderIntlSetValue() { notImplemented("IntlSetValue") }
@c(InvalidateMenuBarFilter) public func placeholderInvalidateMenuBarFilter() { notImplemented("InvalidateMenuBarFilter") }
@c(InvokeDataBrowserCompareUPP) public func placeholderInvokeDataBrowserCompareUPP() { notImplemented("InvokeDataBrowserCompareUPP") }
@c(InvokeDataBrowserCustomAcceptDragUPP) public func placeholderInvokeDataBrowserCustomAcceptDragUPP() { notImplemented("InvokeDataBrowserCustomAcceptDragUPP") }
@c(InvokeDataBrowserCustomDragRgnUPP) public func placeholderInvokeDataBrowserCustomDragRgnUPP() { notImplemented("InvokeDataBrowserCustomDragRgnUPP") }
@c(InvokeDataBrowserCustomDrawUPP) public func placeholderInvokeDataBrowserCustomDrawUPP() { notImplemented("InvokeDataBrowserCustomDrawUPP") }
@c(InvokeDataBrowserCustomEditUPP) public func placeholderInvokeDataBrowserCustomEditUPP() { notImplemented("InvokeDataBrowserCustomEditUPP") }
@c(InvokeDataBrowserCustomHitTestUPP) public func placeholderInvokeDataBrowserCustomHitTestUPP() { notImplemented("InvokeDataBrowserCustomHitTestUPP") }
@c(InvokeDataBrowserCustomReceiveDragUPP) public func placeholderInvokeDataBrowserCustomReceiveDragUPP() { notImplemented("InvokeDataBrowserCustomReceiveDragUPP") }
@c(InvokeDataBrowserCustomTrackingUPP) public func placeholderInvokeDataBrowserCustomTrackingUPP() { notImplemented("InvokeDataBrowserCustomTrackingUPP") }
@c(InvokeDataBrowserGetHelpContentUPP) public func placeholderInvokeDataBrowserGetHelpContentUPP() { notImplemented("InvokeDataBrowserGetHelpContentUPP") }
@c(InvokeDataBrowserGetSetItemDataUPP) public func placeholderInvokeDataBrowserGetSetItemDataUPP() { notImplemented("InvokeDataBrowserGetSetItemDataUPP") }
@c(InvokeEventLoopObserverUPP) public func placeholderInvokeEventLoopObserverUPP() { notImplemented("InvokeEventLoopObserverUPP") }
@c(InvokeEventParamPromiseUPP) public func placeholderInvokeEventParamPromiseUPP() { notImplemented("InvokeEventParamPromiseUPP") }
@c(InvokeMenuItemDrawingWithContextUPP) public func placeholderInvokeMenuItemDrawingWithContextUPP() { notImplemented("InvokeMenuItemDrawingWithContextUPP") }
@c(InvokeMenuTitleDrawingWithContextUPP) public func placeholderInvokeMenuTitleDrawingWithContextUPP() { notImplemented("InvokeMenuTitleDrawingWithContextUPP") }
@c(InvokeNavPreviewMetadataUPP) public func placeholderInvokeNavPreviewMetadataUPP() { notImplemented("InvokeNavPreviewMetadataUPP") }
@c(InvokeTXNActionNameMapperWithUserDataUPP) public func placeholderInvokeTXNActionNameMapperWithUserDataUPP() { notImplemented("InvokeTXNActionNameMapperWithUserDataUPP") }
@c(InvokeTXNIncomingDataFilterUPP) public func placeholderInvokeTXNIncomingDataFilterUPP() { notImplemented("InvokeTXNIncomingDataFilterUPP") }
@c(InvokeTXNInvalidationUPP) public func placeholderInvokeTXNInvalidationUPP() { notImplemented("InvokeTXNInvalidationUPP") }
@c(InvokeTXNMouseLocationUPP) public func placeholderInvokeTXNMouseLocationUPP() { notImplemented("InvokeTXNMouseLocationUPP") }
@c(InvokeTXNScrollUPP) public func placeholderInvokeTXNScrollUPP() { notImplemented("InvokeTXNScrollUPP") }
@c(InvokeThemeTabTitleDrawWithContextUPP) public func placeholderInvokeThemeTabTitleDrawWithContextUPP() { notImplemented("InvokeThemeTabTitleDrawWithContextUPP") }
@c(Invoke_DataBrowserItemNotificationUPP) public func placeholderInvoke_DataBrowserItemNotificationUPP() { notImplemented("Invoke_DataBrowserItemNotificationUPP") }
@c(IsCurrentTSMDocumentUnicode) public func placeholderIsCurrentTSMDocumentUnicode() { notImplemented("IsCurrentTSMDocumentUnicode") }
@c(IsEventInInstantMouser) public func placeholderIsEventInInstantMouser() { notImplemented("IsEventInInstantMouser") }
@c(IsPortOnscreen) public func placeholderIsPortOnscreen() { notImplemented("IsPortOnscreen") }
@c(IsSystemMenu) public func placeholderIsSystemMenu() { notImplemented("IsSystemMenu") }
@c(IsTextServiceEnabled) public func placeholderIsTextServiceEnabled() { notImplemented("IsTextServiceEnabled") }
@c(KLCreateKCAPDataForKbdType) public func placeholderKLCreateKCAPDataForKbdType() { notImplemented("KLCreateKCAPDataForKbdType") }
@c(KLGetCurrentKCHRitlk) public func placeholderKLGetCurrentKCHRitlk() { notImplemented("KLGetCurrentKCHRitlk") }
@c(KLSetCurrentKCHRitlk) public func placeholderKLSetCurrentKCHRitlk() { notImplemented("KLSetCurrentKCHRitlk") }
@c(KeyEventMatchesMenuItem) public func placeholderKeyEventMatchesMenuItem() { notImplemented("KeyEventMatchesMenuItem") }
@c(KeyEventMatchesUniCharAndModifiers) public func placeholderKeyEventMatchesUniCharAndModifiers() { notImplemented("KeyEventMatchesUniCharAndModifiers") }
@c(KeyEventSetDerivedData) public func placeholderKeyEventSetDerivedData() { notImplemented("KeyEventSetDerivedData") }
@c(KeyTranslateWithKeyboardType) public func placeholderKeyTranslateWithKeyboardType() { notImplemented("KeyTranslateWithKeyboardType") }
@c(LMGetCurFMInput) public func placeholderLMGetCurFMInput() { notImplemented("LMGetCurFMInput") }
@c(LMSetCurFMInput) public func placeholderLMSetCurFMInput() { notImplemented("LMSetCurFMInput") }
@c(LNGGetDefaultLanguage) public func placeholderLNGGetDefaultLanguage() { notImplemented("LNGGetDefaultLanguage") }
@c(LNGGetProcessLanguage) public func placeholderLNGGetProcessLanguage() { notImplemented("LNGGetProcessLanguage") }
@c(LNGGetProcessRegion) public func placeholderLNGGetProcessRegion() { notImplemented("LNGGetProcessRegion") }
@c(LNGGetProcessScript) public func placeholderLNGGetProcessScript() { notImplemented("LNGGetProcessScript") }
@c(LNGGetViewsScript) public func placeholderLNGGetViewsScript() { notImplemented("LNGGetViewsScript") }
@c(LNGLanguageToScript) public func placeholderLNGLanguageToScript() { notImplemented("LNGLanguageToScript") }
@c(LNGRegionToLanguage) public func placeholderLNGRegionToLanguage() { notImplemented("LNGRegionToLanguage") }
@c(LNGRegionToScript) public func placeholderLNGRegionToScript() { notImplemented("LNGRegionToScript") }
@c(LaunchAppleCharacterPalette) public func placeholderLaunchAppleCharacterPalette() { notImplemented("LaunchAppleCharacterPalette") }
@c(NSetPalette) public func placeholderNSetPalette() { notImplemented("NSetPalette") }
@c(NavCopyPreviewMetadata) public func placeholderNavCopyPreviewMetadata() { notImplemented("NavCopyPreviewMetadata") }
@c(NavCreatePreviewMDReference) public func placeholderNavCreatePreviewMDReference() { notImplemented("NavCreatePreviewMDReference") }
@c(NavDisposePreviewMDReference) public func placeholderNavDisposePreviewMDReference() { notImplemented("NavDisposePreviewMDReference") }
@c(NewDataBrowserCompareUPP) public func placeholderNewDataBrowserCompareUPP() { notImplemented("NewDataBrowserCompareUPP") }
@c(NewDataBrowserCustomAcceptDragUPP) public func placeholderNewDataBrowserCustomAcceptDragUPP() { notImplemented("NewDataBrowserCustomAcceptDragUPP") }
@c(NewDataBrowserCustomDragRgnUPP) public func placeholderNewDataBrowserCustomDragRgnUPP() { notImplemented("NewDataBrowserCustomDragRgnUPP") }
@c(NewDataBrowserCustomDrawUPP) public func placeholderNewDataBrowserCustomDrawUPP() { notImplemented("NewDataBrowserCustomDrawUPP") }
@c(NewDataBrowserCustomEditUPP) public func placeholderNewDataBrowserCustomEditUPP() { notImplemented("NewDataBrowserCustomEditUPP") }
@c(NewDataBrowserCustomHitTestUPP) public func placeholderNewDataBrowserCustomHitTestUPP() { notImplemented("NewDataBrowserCustomHitTestUPP") }
@c(NewDataBrowserCustomReceiveDragUPP) public func placeholderNewDataBrowserCustomReceiveDragUPP() { notImplemented("NewDataBrowserCustomReceiveDragUPP") }
@c(NewDataBrowserCustomTrackingUPP) public func placeholderNewDataBrowserCustomTrackingUPP() { notImplemented("NewDataBrowserCustomTrackingUPP") }
@c(NewDataBrowserGetHelpContentUPP) public func placeholderNewDataBrowserGetHelpContentUPP() { notImplemented("NewDataBrowserGetHelpContentUPP") }
@c(NewDataBrowserGetSetItemDataUPP) public func placeholderNewDataBrowserGetSetItemDataUPP() { notImplemented("NewDataBrowserGetSetItemDataUPP") }
@c(NewEventLoopObserverUPP) public func placeholderNewEventLoopObserverUPP() { notImplemented("NewEventLoopObserverUPP") }
@c(NewEventParamPromiseUPP) public func placeholderNewEventParamPromiseUPP() { notImplemented("NewEventParamPromiseUPP") }
@c(NewMenuItemDrawingWithContextUPP) public func placeholderNewMenuItemDrawingWithContextUPP() { notImplemented("NewMenuItemDrawingWithContextUPP") }
@c(NewMenuTitleDrawingWithContextUPP) public func placeholderNewMenuTitleDrawingWithContextUPP() { notImplemented("NewMenuTitleDrawingWithContextUPP") }
@c(NewNavPreviewMetadataUPP) public func placeholderNewNavPreviewMetadataUPP() { notImplemented("NewNavPreviewMetadataUPP") }
@c(NewTXNActionNameMapperWithUserDataUPP) public func placeholderNewTXNActionNameMapperWithUserDataUPP() { notImplemented("NewTXNActionNameMapperWithUserDataUPP") }
@c(NewTXNIncomingDataFilterUPP) public func placeholderNewTXNIncomingDataFilterUPP() { notImplemented("NewTXNIncomingDataFilterUPP") }
@c(NewTXNInvalidationUPP) public func placeholderNewTXNInvalidationUPP() { notImplemented("NewTXNInvalidationUPP") }
@c(NewTXNMouseLocationUPP) public func placeholderNewTXNMouseLocationUPP() { notImplemented("NewTXNMouseLocationUPP") }
@c(NewTXNScrollUPP) public func placeholderNewTXNScrollUPP() { notImplemented("NewTXNScrollUPP") }
@c(NewThemeTabTitleDrawWithContextUPP) public func placeholderNewThemeTabTitleDrawWithContextUPP() { notImplemented("NewThemeTabTitleDrawWithContextUPP") }
@c(New_DataBrowserItemNotificationUPP) public func placeholderNew_DataBrowserItemNotificationUPP() { notImplemented("New_DataBrowserItemNotificationUPP") }
@c(OpenThemeResFile) public func placeholderOpenThemeResFile() { notImplemented("OpenThemeResFile") }
@c(OpenThemeResFileMapped) public func placeholderOpenThemeResFileMapped() { notImplemented("OpenThemeResFileMapped") }
@c(PostEventToQueueInternal) public func placeholderPostEventToQueueInternal() { notImplemented("PostEventToQueueInternal") }
@c(PostFakeMenuSelectionEvent) public func placeholderPostFakeMenuSelectionEvent() { notImplemented("PostFakeMenuSelectionEvent") }
@c(ProcessInputSourceSwitchEventCandidate) public func placeholderProcessInputSourceSwitchEventCandidate() { notImplemented("ProcessInputSourceSwitchEventCandidate") }
@c(ProcessInputSourceSwitchKeySequenceCandidate) public func placeholderProcessInputSourceSwitchKeySequenceCandidate() { notImplemented("ProcessInputSourceSwitchKeySequenceCandidate") }
@c(RebuildKeybdMenu) public func placeholderRebuildKeybdMenu() { notImplemented("RebuildKeybdMenu") }
@c(RegisterSystemControlDefinition) public func placeholderRegisterSystemControlDefinition() { notImplemented("RegisterSystemControlDefinition") }
@c(RegisterToolboxListener) public func placeholderRegisterToolboxListener() { notImplemented("RegisterToolboxListener") }
@c(RegisterUndoEventForHIObject) public func placeholderRegisterUndoEventForHIObject() { notImplemented("RegisterUndoEventForHIObject") }
@c(RejectAppShowHideEvent) public func placeholderRejectAppShowHideEvent() { notImplemented("RejectAppShowHideEvent") }
@c(RemoveMenuItemSystemProperty) public func placeholderRemoveMenuItemSystemProperty() { notImplemented("RemoveMenuItemSystemProperty") }
@c(SMInitializeGestaltValues) public func placeholderSMInitializeGestaltValues() { notImplemented("SMInitializeGestaltValues") }
@c(SetCocoaAccessibilityCallbacks) public func placeholderSetCocoaAccessibilityCallbacks() { notImplemented("SetCocoaAccessibilityCallbacks") }
@c(SetControlSystemProperty) public func placeholderSetControlSystemProperty() { notImplemented("SetControlSystemProperty") }
@c(SetDataBrowserItemDataMenu) public func placeholderSetDataBrowserItemDataMenu() { notImplemented("SetDataBrowserItemDataMenu") }
@c(SetDialogItemRectangle) public func placeholderSetDialogItemRectangle() { notImplemented("SetDialogItemRectangle") }
@c(SetDragRegion) public func placeholderSetDragRegion() { notImplemented("SetDragRegion") }
@c(SetDragTrashIcon) public func placeholderSetDragTrashIcon() { notImplemented("SetDragTrashIcon") }
@c(SetDragTrashLabel) public func placeholderSetDragTrashLabel() { notImplemented("SetDragTrashLabel") }
@c(SetEventHandlerUserData) public func placeholderSetEventHandlerUserData() { notImplemented("SetEventHandlerUserData") }
@c(SetHighlightColor) public func placeholderSetHighlightColor() { notImplemented("SetHighlightColor") }
@c(SetKeyScriptState) public func placeholderSetKeyScriptState() { notImplemented("SetKeyScriptState") }
@c(SetKeyboardEventKeyChar) public func placeholderSetKeyboardEventKeyChar() { notImplemented("SetKeyboardEventKeyChar") }
@c(SetKeyboardEventKeyCode) public func placeholderSetKeyboardEventKeyCode() { notImplemented("SetKeyboardEventKeyCode") }
@c(SetKeyboardEventKeyModifiers) public func placeholderSetKeyboardEventKeyModifiers() { notImplemented("SetKeyboardEventKeyModifiers") }
@c(SetMenuItemSystemProperty) public func placeholderSetMenuItemSystemProperty() { notImplemented("SetMenuItemSystemProperty") }
@c(SetNextMenu) public func placeholderSetNextMenu() { notImplemented("SetNextMenu") }
@c(SetPalette) public func placeholderSetPalette() { notImplemented("SetPalette") }
@c(SetSystemAppMenuSectionAllowed) public func placeholderSetSystemAppMenuSectionAllowed() { notImplemented("SetSystemAppMenuSectionAllowed") }
@c(SetThemeBackgroundForWindow) public func placeholderSetThemeBackgroundForWindow() { notImplemented("SetThemeBackgroundForWindow") }
@c(SetThemeCursorWithOptions) public func placeholderSetThemeCursorWithOptions() { notImplemented("SetThemeCursorWithOptions") }
@c(SetWindowTransform) public func placeholderSetWindowTransform() { notImplemented("SetWindowTransform") }
@c(SyncWindowToCGSWindow) public func placeholderSyncWindowToCGSWindow() { notImplemented("SyncWindowToCGSWindow") }
@c(SynchronizeAppTSMContextWithPrefs) public func placeholderSynchronizeAppTSMContextWithPrefs() { notImplemented("SynchronizeAppTSMContextWithPrefs") }
@c(TBStringCreateWithBytes) public func placeholderTBStringCreateWithBytes() { notImplemented("TBStringCreateWithBytes") }
@c(TEShowHideCaret) public func placeholderTEShowHideCaret() { notImplemented("TEShowHideCaret") }
@c(TISCreateCompressedInfoStringForInputSource) public func placeholderTISCreateCompressedInfoStringForInputSource() { notImplemented("TISCreateCompressedInfoStringForInputSource") }
@c(TISGetAppleKeyLayoutCount) public func placeholderTISGetAppleKeyLayoutCount() { notImplemented("TISGetAppleKeyLayoutCount") }
@c(TISGetAppleKeyLayoutIndexForKeyLayoutName) public func placeholderTISGetAppleKeyLayoutIndexForKeyLayoutName() { notImplemented("TISGetAppleKeyLayoutIndexForKeyLayoutName") }
@c(TISGetAppleKeyLayoutIndexForNumericID) public func placeholderTISGetAppleKeyLayoutIndexForNumericID() { notImplemented("TISGetAppleKeyLayoutIndexForNumericID") }
@c(TISGetAppleKeyLayoutKLPropertyAtIndex) public func placeholderTISGetAppleKeyLayoutKLPropertyAtIndex() { notImplemented("TISGetAppleKeyLayoutKLPropertyAtIndex") }
@c(TISInputMethodDataFileReaderCreateBasicProperties) public func placeholderTISInputMethodDataFileReaderCreateBasicProperties() { notImplemented("TISInputMethodDataFileReaderCreateBasicProperties") }
@c(TISInputMethodDataFileReaderCreatePropertyListAndWordList) public func placeholderTISInputMethodDataFileReaderCreatePropertyListAndWordList() { notImplemented("TISInputMethodDataFileReaderCreatePropertyListAndWordList") }
@c(TISWriteKeyLayoutCollection) public func placeholderTISWriteKeyLayoutCollection() { notImplemented("TISWriteKeyLayoutCollection") }
@c(TSMCanChangeInputSourceEnabledState) public func placeholderTSMCanChangeInputSourceEnabledState() { notImplemented("TSMCanChangeInputSourceEnabledState") }
@c(TSMCopyDynamicInputModes) public func placeholderTSMCopyDynamicInputModes() { notImplemented("TSMCopyDynamicInputModes") }
@c(TSMCopyTextInputGlobalProperty) public func placeholderTSMCopyTextInputGlobalProperty() { notImplemented("TSMCopyTextInputGlobalProperty") }
@c(TSMCreateInputSourceForKeyboardLayoutRef) public func placeholderTSMCreateInputSourceForKeyboardLayoutRef() { notImplemented("TSMCreateInputSourceForKeyboardLayoutRef") }
@c(TSMCreateInputSourceRefForIndex) public func placeholderTSMCreateInputSourceRefForIndex() { notImplemented("TSMCreateInputSourceRefForIndex") }
@c(TSMCurrentAsciiCapableInputSourceRefCreate) public func placeholderTSMCurrentAsciiCapableInputSourceRefCreate() { notImplemented("TSMCurrentAsciiCapableInputSourceRefCreate") }
@c(TSMCurrentKeyboardInputSourceRefCreate) public func placeholderTSMCurrentKeyboardInputSourceRefCreate() { notImplemented("TSMCurrentKeyboardInputSourceRefCreate") }
@c(TSMDefaultAsciiCapableKeyboardLayoutCopy) public func placeholderTSMDefaultAsciiCapableKeyboardLayoutCopy() { notImplemented("TSMDefaultAsciiCapableKeyboardLayoutCopy") }
@c(TSMDeselectInputSource) public func placeholderTSMDeselectInputSource() { notImplemented("TSMDeselectInputSource") }
@c(TSMDisableInputSource) public func placeholderTSMDisableInputSource() { notImplemented("TSMDisableInputSource") }
@c(TSMEnableInputSource) public func placeholderTSMEnableInputSource() { notImplemented("TSMEnableInputSource") }
@c(TSMGetComponentForBundle) public func placeholderTSMGetComponentForBundle() { notImplemented("TSMGetComponentForBundle") }
@c(TSMGetDeadKeyState) public func placeholderTSMGetDeadKeyState() { notImplemented("TSMGetDeadKeyState") }
@c(TSMGetDefaultAsciiCapableKeyboardLayout) public func placeholderTSMGetDefaultAsciiCapableKeyboardLayout() { notImplemented("TSMGetDefaultAsciiCapableKeyboardLayout") }
@c(TSMGetInputSourceCount) public func placeholderTSMGetInputSourceCount() { notImplemented("TSMGetInputSourceCount") }
@c(TSMGetInputSourceCountWithFilteredAdditions) public func placeholderTSMGetInputSourceCountWithFilteredAdditions() { notImplemented("TSMGetInputSourceCountWithFilteredAdditions") }
@c(TSMGetInputSourceProperty) public func placeholderTSMGetInputSourceProperty() { notImplemented("TSMGetInputSourceProperty") }
@c(TSMGetInputSourcePropertyWithSetter) public func placeholderTSMGetInputSourcePropertyWithSetter() { notImplemented("TSMGetInputSourcePropertyWithSetter") }
@c(TSMGetKeyboardLayoutOverride) public func placeholderTSMGetKeyboardLayoutOverride() { notImplemented("TSMGetKeyboardLayoutOverride") }
@c(TSMInputSourceGetTypeID) public func placeholderTSMInputSourceGetTypeID() { notImplemented("TSMInputSourceGetTypeID") }
@c(TSMIsEventInsideWindowInlineRegion) public func placeholderTSMIsEventInsideWindowInlineRegion() { notImplemented("TSMIsEventInsideWindowInlineRegion") }
@c(TSMIsInkWithMouseEnabled) public func placeholderTSMIsInkWithMouseEnabled() { notImplemented("TSMIsInkWithMouseEnabled") }
@c(TSMIsInputSourceAccessUnrestricted) public func placeholderTSMIsInputSourceAccessUnrestricted() { notImplemented("TSMIsInputSourceAccessUnrestricted") }
@c(TSMIsInputSourceAsciiCapable) public func placeholderTSMIsInputSourceAsciiCapable() { notImplemented("TSMIsInputSourceAsciiCapable") }
@c(TSMKeyTranslate) public func placeholderTSMKeyTranslate() { notImplemented("TSMKeyTranslate") }
@c(TSMKeyTranslateWithInputSource) public func placeholderTSMKeyTranslateWithInputSource() { notImplemented("TSMKeyTranslateWithInputSource") }
@c(TSMPreviousKeyboardInputSourceRefCreate) public func placeholderTSMPreviousKeyboardInputSourceRefCreate() { notImplemented("TSMPreviousKeyboardInputSourceRefCreate") }
@c(TSMProcessInkEvent) public func placeholderTSMProcessInkEvent() { notImplemented("TSMProcessInkEvent") }
@c(TSMProcessMouseEvent) public func placeholderTSMProcessMouseEvent() { notImplemented("TSMProcessMouseEvent") }
@c(TSMProcessRawKeyCode) public func placeholderTSMProcessRawKeyCode() { notImplemented("TSMProcessRawKeyCode") }
@c(TSMProcessRawKeyEvent) public func placeholderTSMProcessRawKeyEvent() { notImplemented("TSMProcessRawKeyEvent") }
@c(TSMProcessTabletEvent) public func placeholderTSMProcessTabletEvent() { notImplemented("TSMProcessTabletEvent") }
@c(TSMRegisterDynamicInputModes) public func placeholderTSMRegisterDynamicInputModes() { notImplemented("TSMRegisterDynamicInputModes") }
@c(TSMRegisterTextServiceInstall) public func placeholderTSMRegisterTextServiceInstall() { notImplemented("TSMRegisterTextServiceInstall") }
@c(TSMResetDeadKeyStateFromEvent) public func placeholderTSMResetDeadKeyStateFromEvent() { notImplemented("TSMResetDeadKeyStateFromEvent") }
@c(TSMSelectInputSource) public func placeholderTSMSelectInputSource() { notImplemented("TSMSelectInputSource") }
@c(TSMSetCurrentAsciiCapableInputSource) public func placeholderTSMSetCurrentAsciiCapableInputSource() { notImplemented("TSMSetCurrentAsciiCapableInputSource") }
@c(TSMSetDeadKeyState) public func placeholderTSMSetDeadKeyState() { notImplemented("TSMSetDeadKeyState") }
@c(TSMSetDefaultAsciiCapableKeyboardLayout) public func placeholderTSMSetDefaultAsciiCapableKeyboardLayout() { notImplemented("TSMSetDefaultAsciiCapableKeyboardLayout") }
@c(TSMSetInkWithMouseEnabled) public func placeholderTSMSetInkWithMouseEnabled() { notImplemented("TSMSetInkWithMouseEnabled") }
@c(TSMSetKeyboardLayoutOverride) public func placeholderTSMSetKeyboardLayoutOverride() { notImplemented("TSMSetKeyboardLayoutOverride") }
@c(TSMSetTextInputGlobalProperty) public func placeholderTSMSetTextInputGlobalProperty() { notImplemented("TSMSetTextInputGlobalProperty") }
@c(TSMShouldTextInputMenuBeDisplayed) public func placeholderTSMShouldTextInputMenuBeDisplayed() { notImplemented("TSMShouldTextInputMenuBeDisplayed") }
@c(TSMUnrestrictInputSourceAccess) public func placeholderTSMUnrestrictInputSourceAccess() { notImplemented("TSMUnrestrictInputSourceAccess") }
@c(TSMUpgradePrefBundleIDsToLeopard) public func placeholderTSMUpgradePrefBundleIDsToLeopard() { notImplemented("TSMUpgradePrefBundleIDsToLeopard") }
@c(TSMUpgradeScriptMgrPrefsToInputSourcePrefs) public func placeholderTSMUpgradeScriptMgrPrefsToInputSourcePrefs() { notImplemented("TSMUpgradeScriptMgrPrefsToInputSourcePrefs") }
@c(TXNBeginPrinting) public func placeholderTXNBeginPrinting() { notImplemented("TXNBeginPrinting") }
@c(TXNBindObjectToWindowRef) public func placeholderTXNBindObjectToWindowRef() { notImplemented("TXNBindObjectToWindowRef") }
@c(TXNCountLinesToPrint) public func placeholderTXNCountLinesToPrint() { notImplemented("TXNCountLinesToPrint") }
@c(TXNDrawInRectangle) public func placeholderTXNDrawInRectangle() { notImplemented("TXNDrawInRectangle") }
@c(TXNEmptyUndoStack) public func placeholderTXNEmptyUndoStack() { notImplemented("TXNEmptyUndoStack") }
@c(TXNEndPrinting) public func placeholderTXNEndPrinting() { notImplemented("TXNEndPrinting") }
@c(TXNGetAllLineMetrics) public func placeholderTXNGetAllLineMetrics() { notImplemented("TXNGetAllLineMetrics") }
@c(TXNGetDataFilter) public func placeholderTXNGetDataFilter() { notImplemented("TXNGetDataFilter") }
@c(TXNGetReferencedData) public func placeholderTXNGetReferencedData() { notImplemented("TXNGetReferencedData") }
@c(TXNGetTSMDocumentID) public func placeholderTXNGetTSMDocumentID() { notImplemented("TXNGetTSMDocumentID") }
@c(TXNLLActivate) public func placeholderTXNLLActivate() { notImplemented("TXNLLActivate") }
@c(TXNLLClear) public func placeholderTXNLLClear() { notImplemented("TXNLLClear") }
@c(TXNLLClick) public func placeholderTXNLLClick() { notImplemented("TXNLLClick") }
@c(TXNLLCopy) public func placeholderTXNLLCopy() { notImplemented("TXNLLCopy") }
@c(TXNLLCut) public func placeholderTXNLLCut() { notImplemented("TXNLLCut") }
@c(TXNLLDetachTXNObject) public func placeholderTXNLLDetachTXNObject() { notImplemented("TXNLLDetachTXNObject") }
@c(TXNLLDraw) public func placeholderTXNLLDraw() { notImplemented("TXNLLDraw") }
@c(TXNLLFocus) public func placeholderTXNLLFocus() { notImplemented("TXNLLFocus") }
@c(TXNLLGetAttachedWindow) public func placeholderTXNLLGetAttachedWindow() { notImplemented("TXNLLGetAttachedWindow") }
@c(TXNLLGetSelection) public func placeholderTXNLLGetSelection() { notImplemented("TXNLLGetSelection") }
@c(TXNLLIdle) public func placeholderTXNLLIdle() { notImplemented("TXNLLIdle") }
@c(TXNLLPaste) public func placeholderTXNLLPaste() { notImplemented("TXNLLPaste") }
@c(TXNLLRedo) public func placeholderTXNLLRedo() { notImplemented("TXNLLRedo") }
@c(TXNLLScroll) public func placeholderTXNLLScroll() { notImplemented("TXNLLScroll") }
@c(TXNLLSelectAll) public func placeholderTXNLLSelectAll() { notImplemented("TXNLLSelectAll") }
@c(TXNLLSetBackground) public func placeholderTXNLLSetBackground() { notImplemented("TXNLLSetBackground") }
@c(TXNLLSetData) public func placeholderTXNLLSetData() { notImplemented("TXNLLSetData") }
@c(TXNLLSetSelection) public func placeholderTXNLLSetSelection() { notImplemented("TXNLLSetSelection") }
@c(TXNLLSetTypeAttributes) public func placeholderTXNLLSetTypeAttributes() { notImplemented("TXNLLSetTypeAttributes") }
@c(TXNLLShowSelection) public func placeholderTXNLLShowSelection() { notImplemented("TXNLLShowSelection") }
@c(TXNLLUndo) public func placeholderTXNLLUndo() { notImplemented("TXNLLUndo") }
@c(TXNPrintPage) public func placeholderTXNPrintPage() { notImplemented("TXNPrintPage") }
@c(TXNRedraw) public func placeholderTXNRedraw() { notImplemented("TXNRedraw") }
@c(TXNRegisterInvalidationProc) public func placeholderTXNRegisterInvalidationProc() { notImplemented("TXNRegisterInvalidationProc") }
@c(TXNRegisterMouseLocationProc) public func placeholderTXNRegisterMouseLocationProc() { notImplemented("TXNRegisterMouseLocationProc") }
@c(TXNRegisterScrollProc) public func placeholderTXNRegisterScrollProc() { notImplemented("TXNRegisterScrollProc") }
@c(TXNSetDataFilter) public func placeholderTXNSetDataFilter() { notImplemented("TXNSetDataFilter") }
@c(TXNSetHITextViewAdminMode) public func placeholderTXNSetHITextViewAdminMode() { notImplemented("TXNSetHITextViewAdminMode") }
@c(TXNSetMouseLocation) public func placeholderTXNSetMouseLocation() { notImplemented("TXNSetMouseLocation") }
@c(TXNTextBox) public func placeholderTXNTextBox() { notImplemented("TXNTextBox") }
@c(TXNUnbindObject) public func placeholderTXNUnbindObject() { notImplemented("TXNUnbindObject") }
@c(TestWindowLiveResizePerformance) public func placeholderTestWindowLiveResizePerformance() { notImplemented("TestWindowLiveResizePerformance") }
@c(TransitionWindowAndParentCallback) public func placeholderTransitionWindowAndParentCallback() { notImplemented("TransitionWindowAndParentCallback") }
@c(UnregisterToolboxListener) public func placeholderUnregisterToolboxListener() { notImplemented("UnregisterToolboxListener") }
@c(UpdatePrefsFromJaguar) public func placeholderUpdatePrefsFromJaguar() { notImplemented("UpdatePrefsFromJaguar") }
@c(WhatPal) public func placeholderWhatPal() { notImplemented("WhatPal") }
@c(ZoomRectsAsync) public func placeholderZoomRectsAsync() { notImplemented("ZoomRectsAsync") }
@c(ZoomRegionAsync) public func placeholderZoomRegionAsync() { notImplemented("ZoomRegionAsync") }
@c(_AcquireNextEvent) public func placeholder_AcquireNextEvent() { notImplemented("_AcquireNextEvent") }
@c(_BeginAppModalState) public func placeholder_BeginAppModalState() { notImplemented("_BeginAppModalState") }
@c(_CancelMenuTracking) public func placeholder_CancelMenuTracking() { notImplemented("_CancelMenuTracking") }
@c(_CancelMenuTracking2) public func placeholder_CancelMenuTracking2() { notImplemented("_CancelMenuTracking2") }
@c(_CancelMouseCapture) public func placeholder_CancelMouseCapture() { notImplemented("_CancelMouseCapture") }
@c(_ChangeEventLoopTimerAttributes) public func placeholder_ChangeEventLoopTimerAttributes() { notImplemented("_ChangeEventLoopTimerAttributes") }
@c(_CheckForMenuCancelEvent) public func placeholder_CheckForMenuCancelEvent() { notImplemented("_CheckForMenuCancelEvent") }
@c(_ClassicCDEFAdapterRegisterClass) public func placeholder_ClassicCDEFAdapterRegisterClass() { notImplemented("_ClassicCDEFAdapterRegisterClass") }
@c(_CloseDrawer) public func placeholder_CloseDrawer() { notImplemented("_CloseDrawer") }
@c(_CloseDrawer2) public func placeholder_CloseDrawer2() { notImplemented("_CloseDrawer2") }
@c(_CloseMenu) public func placeholder_CloseMenu() { notImplemented("_CloseMenu") }
@c(_ContextualMenuInsertItems) public func placeholder_ContextualMenuInsertItems() { notImplemented("_ContextualMenuInsertItems") }
@c(_ContextualMenuReleaseItems) public func placeholder_ContextualMenuReleaseItems() { notImplemented("_ContextualMenuReleaseItems") }
@c(_CopyControlAggregateClipRegion) public func placeholder_CopyControlAggregateClipRegion() { notImplemented("_CopyControlAggregateClipRegion") }
@c(_CopyControlClipRegion) public func placeholder_CopyControlClipRegion() { notImplemented("_CopyControlClipRegion") }
@c(_CreateApplicationFromNib) public func placeholder_CreateApplicationFromNib() { notImplemented("_CreateApplicationFromNib") }
@c(_CreateFlattenedInputSource) public func placeholder_CreateFlattenedInputSource() { notImplemented("_CreateFlattenedInputSource") }
@c(_CreateInputModeArrayForInputMethodInUIOrder) public func placeholder_CreateInputModeArrayForInputMethodInUIOrder() { notImplemented("_CreateInputModeArrayForInputMethodInUIOrder") }
@c(_CreateNibReferenceFromBundle) public func placeholder_CreateNibReferenceFromBundle() { notImplemented("_CreateNibReferenceFromBundle") }
@c(_CreatePrivateDialogRefAndBindToWindowRef) public func placeholder_CreatePrivateDialogRefAndBindToWindowRef() { notImplemented("_CreatePrivateDialogRefAndBindToWindowRef") }
@c(_CreateUnflattenedInputSource) public func placeholder_CreateUnflattenedInputSource() { notImplemented("_CreateUnflattenedInputSource") }
@c(_CreateViewFromNib) public func placeholder_CreateViewFromNib() { notImplemented("_CreateViewFromNib") }
@c(_DebugFlushThemeTextCache) public func placeholder_DebugFlushThemeTextCache() { notImplemented("_DebugFlushThemeTextCache") }
@c(_DetachSheetWindow) public func placeholder_DetachSheetWindow() { notImplemented("_DetachSheetWindow") }
@c(_EndAppModalState) public func placeholder_EndAppModalState() { notImplemented("_EndAppModalState") }
@c(_EventQueueGetEventLimit) public func placeholder_EventQueueGetEventLimit() { notImplemented("_EventQueueGetEventLimit") }
@c(_EventQueueSetEventLimit) public func placeholder_EventQueueSetEventLimit() { notImplemented("_EventQueueSetEventLimit") }
@c(_FindMenuUnderMouse) public func placeholder_FindMenuUnderMouse() { notImplemented("_FindMenuUnderMouse") }
@c(_FirstEventTime) public func placeholder_FirstEventTime() { notImplemented("_FirstEventTime") }
@c(_FlattenMenuItems) public func placeholder_FlattenMenuItems() { notImplemented("_FlattenMenuItems") }
@c(_FlattenMenuItems2) public func placeholder_FlattenMenuItems2() { notImplemented("_FlattenMenuItems2") }
@c(_GestaltKeyboardTypeSelector) public func placeholder_GestaltKeyboardTypeSelector() { notImplemented("_GestaltKeyboardTypeSelector") }
@c(_GetActiveSystemUIMode) public func placeholder_GetActiveSystemUIMode() { notImplemented("_GetActiveSystemUIMode") }
@c(_GetAllEventsOfClass) public func placeholder_GetAllEventsOfClass() { notImplemented("_GetAllEventsOfClass") }
@c(_GetControlClickThrough) public func placeholder_GetControlClickThrough() { notImplemented("_GetControlClickThrough") }
@c(_GetCurrentMenuContext) public func placeholder_GetCurrentMenuContext() { notImplemented("_GetCurrentMenuContext") }
@c(_GetDefaultMenuFont) public func placeholder_GetDefaultMenuFont() { notImplemented("_GetDefaultMenuFont") }
@c(_GetDefaultMenuWindowLevel) public func placeholder_GetDefaultMenuWindowLevel() { notImplemented("_GetDefaultMenuWindowLevel") }
@c(_GetDrawerCurrentEdge) public func placeholder_GetDrawerCurrentEdge() { notImplemented("_GetDrawerCurrentEdge") }
@c(_GetDrawerOffsets) public func placeholder_GetDrawerOffsets() { notImplemented("_GetDrawerOffsets") }
@c(_GetDrawerParent) public func placeholder_GetDrawerParent() { notImplemented("_GetDrawerParent") }
@c(_GetDrawerParentWindow) public func placeholder_GetDrawerParentWindow() { notImplemented("_GetDrawerParentWindow") }
@c(_GetDrawerPreferredEdge) public func placeholder_GetDrawerPreferredEdge() { notImplemented("_GetDrawerPreferredEdge") }
@c(_GetEventPlatformEventRecord) public func placeholder_GetEventPlatformEventRecord() { notImplemented("_GetEventPlatformEventRecord") }
@c(_GetMenuCallout) public func placeholder_GetMenuCallout() { notImplemented("_GetMenuCallout") }
@c(_GetMenuItemIconSize) public func placeholder_GetMenuItemIconSize() { notImplemented("_GetMenuItemIconSize") }
@c(_GetMenuMinimumWidth) public func placeholder_GetMenuMinimumWidth() { notImplemented("_GetMenuMinimumWidth") }
@c(_GetMenuTitleBounds) public func placeholder_GetMenuTitleBounds() { notImplemented("_GetMenuTitleBounds") }
@c(_GetMenuWindowLevel) public func placeholder_GetMenuWindowLevel() { notImplemented("_GetMenuWindowLevel") }
@c(_GetMouseCoalescingState) public func placeholder_GetMouseCoalescingState() { notImplemented("_GetMouseCoalescingState") }
@c(_GetMouseCoalescingStateWithPenButtons) public func placeholder_GetMouseCoalescingStateWithPenButtons() { notImplemented("_GetMouseCoalescingStateWithPenButtons") }
@c(_GetOpenMenuDirection) public func placeholder_GetOpenMenuDirection() { notImplemented("_GetOpenMenuDirection") }
@c(_GetRunLoopFromEventLoop) public func placeholder_GetRunLoopFromEventLoop() { notImplemented("_GetRunLoopFromEventLoop") }
@c(_GetSymbolicHotKeyValue) public func placeholder_GetSymbolicHotKeyValue() { notImplemented("_GetSymbolicHotKeyValue") }
@c(_GetSymbolicHotKeyValue2) public func placeholder_GetSymbolicHotKeyValue2() { notImplemented("_GetSymbolicHotKeyValue2") }
@c(_GetThemeTextColorForThemeBrush) public func placeholder_GetThemeTextColorForThemeBrush() { notImplemented("_GetThemeTextColorForThemeBrush") }
@c(_GetUnflattenedMenuTag) public func placeholder_GetUnflattenedMenuTag() { notImplemented("_GetUnflattenedMenuTag") }
@c(_GetWindowCGContext) public func placeholder_GetWindowCGContext() { notImplemented("_GetWindowCGContext") }
@c(_GetWindowCGOrderingEnabled) public func placeholder_GetWindowCGOrderingEnabled() { notImplemented("_GetWindowCGOrderingEnabled") }
@c(_GetWindowReshapingEnabled) public func placeholder_GetWindowReshapingEnabled() { notImplemented("_GetWindowReshapingEnabled") }
@c(_GetWindowResizeLimits) public func placeholder_GetWindowResizeLimits() { notImplemented("_GetWindowResizeLimits") }
@c(_GetWindowShadow) public func placeholder_GetWindowShadow() { notImplemented("_GetWindowShadow") }
@c(_GetWindowThemeBrush) public func placeholder_GetWindowThemeBrush() { notImplemented("_GetWindowThemeBrush") }
@c(_GetWindowZOrderingEnabled) public func placeholder_GetWindowZOrderingEnabled() { notImplemented("_GetWindowZOrderingEnabled") }
@c(_HIAccessibleObjectCreateWithHIObjectAndIdentifier) public func placeholder_HIAccessibleObjectCreateWithHIObjectAndIdentifier() { notImplemented("_HIAccessibleObjectCreateWithHIObjectAndIdentifier") }
@c(_HIAccessibleObjectGetHIObject) public func placeholder_HIAccessibleObjectGetHIObject() { notImplemented("_HIAccessibleObjectGetHIObject") }
@c(_HIAccessibleObjectGetIdentifier) public func placeholder_HIAccessibleObjectGetIdentifier() { notImplemented("_HIAccessibleObjectGetIdentifier") }
@c(_HIAccessibleObjectGetTypeID) public func placeholder_HIAccessibleObjectGetTypeID() { notImplemented("_HIAccessibleObjectGetTypeID") }
@c(_HIApplicationPopFocus) public func placeholder_HIApplicationPopFocus() { notImplemented("_HIApplicationPopFocus") }
@c(_HIApplicationPushFocus) public func placeholder_HIApplicationPushFocus() { notImplemented("_HIApplicationPushFocus") }
@c(_HIApplicationRegisterClass) public func placeholder_HIApplicationRegisterClass() { notImplemented("_HIApplicationRegisterClass") }
@c(_HIAskSaveChangesRegisterClass) public func placeholder_HIAskSaveChangesRegisterClass() { notImplemented("_HIAskSaveChangesRegisterClass") }
@c(_HIBevelButtonRegisterClass) public func placeholder_HIBevelButtonRegisterClass() { notImplemented("_HIBevelButtonRegisterClass") }
@c(_HIChasingArrowsRegisterClass) public func placeholder_HIChasingArrowsRegisterClass() { notImplemented("_HIChasingArrowsRegisterClass") }
@c(_HICheckBoxRegisterClass) public func placeholder_HICheckBoxRegisterClass() { notImplemented("_HICheckBoxRegisterClass") }
@c(_HIClockViewRegisterClass) public func placeholder_HIClockViewRegisterClass() { notImplemented("_HIClockViewRegisterClass") }
@c(_HICocoaViewRegisterClass) public func placeholder_HICocoaViewRegisterClass() { notImplemented("_HICocoaViewRegisterClass") }
@c(_HIComboBoxRegisterClass) public func placeholder_HIComboBoxRegisterClass() { notImplemented("_HIComboBoxRegisterClass") }
@c(_HIDataBrowserRegisterClass) public func placeholder_HIDataBrowserRegisterClass() { notImplemented("_HIDataBrowserRegisterClass") }
@c(_HIDisclosureButtonRegisterClass) public func placeholder_HIDisclosureButtonRegisterClass() { notImplemented("_HIDisclosureButtonRegisterClass") }
@c(_HIDisclosureTriangleRegisterClass) public func placeholder_HIDisclosureTriangleRegisterClass() { notImplemented("_HIDisclosureTriangleRegisterClass") }
@c(_HIGroupBoxRegisterClass) public func placeholder_HIGroupBoxRegisterClass() { notImplemented("_HIGroupBoxRegisterClass") }
@c(_HIIconViewRegisterClass) public func placeholder_HIIconViewRegisterClass() { notImplemented("_HIIconViewRegisterClass") }
@c(_HIImageViewRegisterClass) public func placeholder_HIImageViewRegisterClass() { notImplemented("_HIImageViewRegisterClass") }
@c(_HIImageWellRegisterClass) public func placeholder_HIImageWellRegisterClass() { notImplemented("_HIImageWellRegisterClass") }
@c(_HILevelIndicatorRegisterClass) public func placeholder_HILevelIndicatorRegisterClass() { notImplemented("_HILevelIndicatorRegisterClass") }
@c(_HILittleArrowsRegisterClass) public func placeholder_HILittleArrowsRegisterClass() { notImplemented("_HILittleArrowsRegisterClass") }
@c(_HIMenuBarFrameViewRegisterClass) public func placeholder_HIMenuBarFrameViewRegisterClass() { notImplemented("_HIMenuBarFrameViewRegisterClass") }
@c(_HIMenuBarViewCreate) public func placeholder_HIMenuBarViewCreate() { notImplemented("_HIMenuBarViewCreate") }
@c(_HIMenuBarViewRegisterClass) public func placeholder_HIMenuBarViewRegisterClass() { notImplemented("_HIMenuBarViewRegisterClass") }
@c(_HIMenuCopyItemViewClass) public func placeholder_HIMenuCopyItemViewClass() { notImplemented("_HIMenuCopyItemViewClass") }
@c(_HIMenuCopyParents) public func placeholder_HIMenuCopyParents() { notImplemented("_HIMenuCopyParents") }
@c(_HIMenuGetItemIndent) public func placeholder_HIMenuGetItemIndent() { notImplemented("_HIMenuGetItemIndent") }
@c(_HIMenuGetItemView) public func placeholder_HIMenuGetItemView() { notImplemented("_HIMenuGetItemView") }
@c(_HIMenuGetMenuBarHeight) public func placeholder_HIMenuGetMenuBarHeight() { notImplemented("_HIMenuGetMenuBarHeight") }
@c(_HIMenuHasSubmenus) public func placeholder_HIMenuHasSubmenus() { notImplemented("_HIMenuHasSubmenus") }
@c(_HIMenuItemViewCancelMenuTracking) public func placeholder_HIMenuItemViewCancelMenuTracking() { notImplemented("_HIMenuItemViewCancelMenuTracking") }
@c(_HIMenuItemViewIsContainedInMenu) public func placeholder_HIMenuItemViewIsContainedInMenu() { notImplemented("_HIMenuItemViewIsContainedInMenu") }
@c(_HIMenuPerformKeyboardNavigation) public func placeholder_HIMenuPerformKeyboardNavigation() { notImplemented("_HIMenuPerformKeyboardNavigation") }
@c(_HIMenuRegisterClass) public func placeholder_HIMenuRegisterClass() { notImplemented("_HIMenuRegisterClass") }
@c(_HIMenuSetItemIndent) public func placeholder_HIMenuSetItemIndent() { notImplemented("_HIMenuSetItemIndent") }
@c(_HIMenuSetItemViewClass) public func placeholder_HIMenuSetItemViewClass() { notImplemented("_HIMenuSetItemViewClass") }
@c(_HIMenuViewRegisterClass) public func placeholder_HIMenuViewRegisterClass() { notImplemented("_HIMenuViewRegisterClass") }
@c(_HINewWindowFromNibRegisterClass) public func placeholder_HINewWindowFromNibRegisterClass() { notImplemented("_HINewWindowFromNibRegisterClass") }
@c(_HINumericTextFilterRegisterClass) public func placeholder_HINumericTextFilterRegisterClass() { notImplemented("_HINumericTextFilterRegisterClass") }
@c(_HIObjectClearWeakRef) public func placeholder_HIObjectClearWeakRef() { notImplemented("_HIObjectClearWeakRef") }
@c(_HIObjectOverrideAccessibilityContainment) public func placeholder_HIObjectOverrideAccessibilityContainment() { notImplemented("_HIObjectOverrideAccessibilityContainment") }
@c(_HIObjectSetAutomaticAccessibilityAttributes) public func placeholder_HIObjectSetAutomaticAccessibilityAttributes() { notImplemented("_HIObjectSetAutomaticAccessibilityAttributes") }
@c(_HIObjectStoreWeakRef) public func placeholder_HIObjectStoreWeakRef() { notImplemented("_HIObjectStoreWeakRef") }
@c(_HIOpenReopenNewRegisterClass) public func placeholder_HIOpenReopenNewRegisterClass() { notImplemented("_HIOpenReopenNewRegisterClass") }
@c(_HIPictureViewRegisterClass) public func placeholder_HIPictureViewRegisterClass() { notImplemented("_HIPictureViewRegisterClass") }
@c(_HIPlacardViewRegisterClass) public func placeholder_HIPlacardViewRegisterClass() { notImplemented("_HIPlacardViewRegisterClass") }
@c(_HIPopupArrowRegisterClass) public func placeholder_HIPopupArrowRegisterClass() { notImplemented("_HIPopupArrowRegisterClass") }
@c(_HIPopupButtonRegisterClass) public func placeholder_HIPopupButtonRegisterClass() { notImplemented("_HIPopupButtonRegisterClass") }
@c(_HIProgressBarRegisterClass) public func placeholder_HIProgressBarRegisterClass() { notImplemented("_HIProgressBarRegisterClass") }
@c(_HIPushButtonRegisterClass) public func placeholder_HIPushButtonRegisterClass() { notImplemented("_HIPushButtonRegisterClass") }
@c(_HIQuitWithReviewRegisterClass) public func placeholder_HIQuitWithReviewRegisterClass() { notImplemented("_HIQuitWithReviewRegisterClass") }
@c(_HIRadioButtonRegisterClass) public func placeholder_HIRadioButtonRegisterClass() { notImplemented("_HIRadioButtonRegisterClass") }
@c(_HIRadioGroupRegisterClass) public func placeholder_HIRadioGroupRegisterClass() { notImplemented("_HIRadioGroupRegisterClass") }
@c(_HIRawObjectRegisterClass) public func placeholder_HIRawObjectRegisterClass() { notImplemented("_HIRawObjectRegisterClass") }
@c(_HIRelevanceBarRegisterClass) public func placeholder_HIRelevanceBarRegisterClass() { notImplemented("_HIRelevanceBarRegisterClass") }
@c(_HIRepositionWindowRegisterClass) public func placeholder_HIRepositionWindowRegisterClass() { notImplemented("_HIRepositionWindowRegisterClass") }
@c(_HIRoundButtonRegisterClass) public func placeholder_HIRoundButtonRegisterClass() { notImplemented("_HIRoundButtonRegisterClass") }
@c(_HIScrollBarRegisterClass) public func placeholder_HIScrollBarRegisterClass() { notImplemented("_HIScrollBarRegisterClass") }
@c(_HIScrollViewRegisterClass) public func placeholder_HIScrollViewRegisterClass() { notImplemented("_HIScrollViewRegisterClass") }
@c(_HISearchFieldRegisterClass) public func placeholder_HISearchFieldRegisterClass() { notImplemented("_HISearchFieldRegisterClass") }
@c(_HISegmentViewGetIsInset) public func placeholder_HISegmentViewGetIsInset() { notImplemented("_HISegmentViewGetIsInset") }
@c(_HISegmentViewGetSegmentEnabled) public func placeholder_HISegmentViewGetSegmentEnabled() { notImplemented("_HISegmentViewGetSegmentEnabled") }
@c(_HISegmentViewRegisterClass) public func placeholder_HISegmentViewRegisterClass() { notImplemented("_HISegmentViewRegisterClass") }
@c(_HISegmentViewSetIsInset) public func placeholder_HISegmentViewSetIsInset() { notImplemented("_HISegmentViewSetIsInset") }
@c(_HISegmentViewSetSegmentEnabled) public func placeholder_HISegmentViewSetSegmentEnabled() { notImplemented("_HISegmentViewSetSegmentEnabled") }
@c(_HISegmentViewSetSegments) public func placeholder_HISegmentViewSetSegments() { notImplemented("_HISegmentViewSetSegments") }
@c(_HISidebarViewRegisterClass) public func placeholder_HISidebarViewRegisterClass() { notImplemented("_HISidebarViewRegisterClass") }
@c(_HISliderRegisterClass) public func placeholder_HISliderRegisterClass() { notImplemented("_HISliderRegisterClass") }
@c(_HISplitViewCreate) public func placeholder_HISplitViewCreate() { notImplemented("_HISplitViewCreate") }
@c(_HISplitViewRegisterClass) public func placeholder_HISplitViewRegisterClass() { notImplemented("_HISplitViewRegisterClass") }
@c(_HISplitViewTwoRegisterClass) public func placeholder_HISplitViewTwoRegisterClass() { notImplemented("_HISplitViewTwoRegisterClass") }
@c(_HIStandardMenuViewRegisterClass) public func placeholder_HIStandardMenuViewRegisterClass() { notImplemented("_HIStandardMenuViewRegisterClass") }
@c(_HIStaticTextViewRegisterClass) public func placeholder_HIStaticTextViewRegisterClass() { notImplemented("_HIStaticTextViewRegisterClass") }
@c(_HIStdAppDelegateRegisterClass) public func placeholder_HIStdAppDelegateRegisterClass() { notImplemented("_HIStdAppDelegateRegisterClass") }
@c(_HIStdAppHandlerRegisterClass) public func placeholder_HIStdAppHandlerRegisterClass() { notImplemented("_HIStdAppHandlerRegisterClass") }
@c(_HIStdEventLoopRegisterClass) public func placeholder_HIStdEventLoopRegisterClass() { notImplemented("_HIStdEventLoopRegisterClass") }
@c(_HIStdWindowDelegateRegisterClass) public func placeholder_HIStdWindowDelegateRegisterClass() { notImplemented("_HIStdWindowDelegateRegisterClass") }
@c(_HITabbedViewRegisterClass) public func placeholder_HITabbedViewRegisterClass() { notImplemented("_HITabbedViewRegisterClass") }
@c(_HITextChangeModifiesWindowRegisterClass) public func placeholder_HITextChangeModifiesWindowRegisterClass() { notImplemented("_HITextChangeModifiesWindowRegisterClass") }
@c(_HITextFieldRegisterClass) public func placeholder_HITextFieldRegisterClass() { notImplemented("_HITextFieldRegisterClass") }
@c(_HITextFilterRegisterClass) public func placeholder_HITextFilterRegisterClass() { notImplemented("_HITextFilterRegisterClass") }
@c(_HITextLengthFilterRegisterClass) public func placeholder_HITextLengthFilterRegisterClass() { notImplemented("_HITextLengthFilterRegisterClass") }
@c(_HITextViewRegisterClass) public func placeholder_HITextViewRegisterClass() { notImplemented("_HITextViewRegisterClass") }
@c(_HIThemeCreateImage) public func placeholder_HIThemeCreateImage() { notImplemented("_HIThemeCreateImage") }
@c(_HIThemeDrawAppleMenuTitle) public func placeholder_HIThemeDrawAppleMenuTitle() { notImplemented("_HIThemeDrawAppleMenuTitle") }
@c(_HIThemeDrawSegment) public func placeholder_HIThemeDrawSegment() { notImplemented("_HIThemeDrawSegment") }
@c(_HIThemeDrawSelectionMarquee) public func placeholder_HIThemeDrawSelectionMarquee() { notImplemented("_HIThemeDrawSelectionMarquee") }
@c(_HIThemeDrawTitleBarWidgetInRect) public func placeholder_HIThemeDrawTitleBarWidgetInRect() { notImplemented("_HIThemeDrawTitleBarWidgetInRect") }
@c(_HIThemeDrawWell) public func placeholder_HIThemeDrawWell() { notImplemented("_HIThemeDrawWell") }
@c(_HIThemeGetChasingArrowDimensions) public func placeholder_HIThemeGetChasingArrowDimensions() { notImplemented("_HIThemeGetChasingArrowDimensions") }
@c(_HIThemeGetMenuBarLogoRect) public func placeholder_HIThemeGetMenuBarLogoRect() { notImplemented("_HIThemeGetMenuBarLogoRect") }
@c(_HIThemeGetMenuCalloutDimensions) public func placeholder_HIThemeGetMenuCalloutDimensions() { notImplemented("_HIThemeGetMenuCalloutDimensions") }
@c(_HIThemeGetWindowGrowSides) public func placeholder_HIThemeGetWindowGrowSides() { notImplemented("_HIThemeGetWindowGrowSides") }
@c(_HIThemeGetWindowTitleBaselineOffset) public func placeholder_HIThemeGetWindowTitleBaselineOffset() { notImplemented("_HIThemeGetWindowTitleBaselineOffset") }
@c(_HIThemeRefreshPreferences) public func placeholder_HIThemeRefreshPreferences() { notImplemented("_HIThemeRefreshPreferences") }
@c(_HIThemeSetColor) public func placeholder_HIThemeSetColor() { notImplemented("_HIThemeSetColor") }
@c(_HIThemeSetDrawingCallback) public func placeholder_HIThemeSetDrawingCallback() { notImplemented("_HIThemeSetDrawingCallback") }
@c(_HIThemeSetTextColor) public func placeholder_HIThemeSetTextColor() { notImplemented("_HIThemeSetTextColor") }
@c(_HIToolbarItemRegisterClass) public func placeholder_HIToolbarItemRegisterClass() { notImplemented("_HIToolbarItemRegisterClass") }
@c(_HIToolbarSetItemsWithIdentifiers) public func placeholder_HIToolbarSetItemsWithIdentifiers() { notImplemented("_HIToolbarSetItemsWithIdentifiers") }
@c(_HIToolbarViewRegisterClass) public func placeholder_HIToolbarViewRegisterClass() { notImplemented("_HIToolbarViewRegisterClass") }
@c(_HIToolbarViewSetUseWindowColor) public func placeholder_HIToolbarViewSetUseWindowColor() { notImplemented("_HIToolbarViewSetUseWindowColor") }
@c(_HITypeRegister) public func placeholder_HITypeRegister() { notImplemented("_HITypeRegister") }
@c(_HITypeUnregister) public func placeholder_HITypeUnregister() { notImplemented("_HITypeUnregister") }
@c(_HIUntitledWindowRegisterClass) public func placeholder_HIUntitledWindowRegisterClass() { notImplemented("_HIUntitledWindowRegisterClass") }
@c(_HIUserPaneRegisterClass) public func placeholder_HIUserPaneRegisterClass() { notImplemented("_HIUserPaneRegisterClass") }
@c(_HIViewAdvanceFocusFollowingView) public func placeholder_HIViewAdvanceFocusFollowingView() { notImplemented("_HIViewAdvanceFocusFollowingView") }
@c(_HIViewChangeTrackingArea) public func placeholder_HIViewChangeTrackingArea() { notImplemented("_HIViewChangeTrackingArea") }
@c(_HIViewCopyDecodedImageContent) public func placeholder_HIViewCopyDecodedImageContent() { notImplemented("_HIViewCopyDecodedImageContent") }
@c(_HIViewCopyEncodedImageContent) public func placeholder_HIViewCopyEncodedImageContent() { notImplemented("_HIViewCopyEncodedImageContent") }
@c(_HIViewCopyIconFromContent) public func placeholder_HIViewCopyIconFromContent() { notImplemented("_HIViewCopyIconFromContent") }
@c(_HIViewCopyImageContent) public func placeholder_HIViewCopyImageContent() { notImplemented("_HIViewCopyImageContent") }
@c(_HIViewCopyImageFromContent) public func placeholder_HIViewCopyImageFromContent() { notImplemented("_HIViewCopyImageFromContent") }
@c(_HIViewCopySubViews) public func placeholder_HIViewCopySubViews() { notImplemented("_HIViewCopySubViews") }
@c(_HIViewCopyVisibleShape) public func placeholder_HIViewCopyVisibleShape() { notImplemented("_HIViewCopyVisibleShape") }
@c(_HIViewCreateOffscreenImage) public func placeholder_HIViewCreateOffscreenImage() { notImplemented("_HIViewCreateOffscreenImage") }
@c(_HIViewDisposeTrackingArea) public func placeholder_HIViewDisposeTrackingArea() { notImplemented("_HIViewDisposeTrackingArea") }
@c(_HIViewGetAlertIconBounds) public func placeholder_HIViewGetAlertIconBounds() { notImplemented("_HIViewGetAlertIconBounds") }
@c(_HIViewGetTrackingAreaID) public func placeholder_HIViewGetTrackingAreaID() { notImplemented("_HIViewGetTrackingAreaID") }
@c(_HIViewInvalidateRectBehind) public func placeholder_HIViewInvalidateRectBehind() { notImplemented("_HIViewInvalidateRectBehind") }
@c(_HIViewIsCompositingEnabled) public func placeholder_HIViewIsCompositingEnabled() { notImplemented("_HIViewIsCompositingEnabled") }
@c(_HIViewNewTrackingArea) public func placeholder_HIViewNewTrackingArea() { notImplemented("_HIViewNewTrackingArea") }
@c(_HIViewNotifySetFocusPart) public func placeholder_HIViewNotifySetFocusPart() { notImplemented("_HIViewNotifySetFocusPart") }
@c(_HIViewPlotAlertIcon) public func placeholder_HIViewPlotAlertIcon() { notImplemented("_HIViewPlotAlertIcon") }
@c(_HIViewPlotIcon) public func placeholder_HIViewPlotIcon() { notImplemented("_HIViewPlotIcon") }
@c(_HIViewRegisterClass) public func placeholder_HIViewRegisterClass() { notImplemented("_HIViewRegisterClass") }
@c(_HIViewReleaseImageContent) public func placeholder_HIViewReleaseImageContent() { notImplemented("_HIViewReleaseImageContent") }
@c(_HIViewRetainImageContent) public func placeholder_HIViewRetainImageContent() { notImplemented("_HIViewRetainImageContent") }
@c(_HIViewScrollRectWithOptions) public func placeholder_HIViewScrollRectWithOptions() { notImplemented("_HIViewScrollRectWithOptions") }
@c(_HIViewSetBoundsSize) public func placeholder_HIViewSetBoundsSize() { notImplemented("_HIViewSetBoundsSize") }
@c(_HIViewSetCompositingEnabled) public func placeholder_HIViewSetCompositingEnabled() { notImplemented("_HIViewSetCompositingEnabled") }
@c(_HIViewSetImageContent) public func placeholder_HIViewSetImageContent() { notImplemented("_HIViewSetImageContent") }
@c(_HIViewSetNeedsDisplayInRect) public func placeholder_HIViewSetNeedsDisplayInRect() { notImplemented("_HIViewSetNeedsDisplayInRect") }
@c(_HIViewWindowWrapperDefRegisterClass) public func placeholder_HIViewWindowWrapperDefRegisterClass() { notImplemented("_HIViewWindowWrapperDefRegisterClass") }
@c(_HIVisualSeparatorRegisterClass) public func placeholder_HIVisualSeparatorRegisterClass() { notImplemented("_HIVisualSeparatorRegisterClass") }
@c(_HIWindowAdjustSheetEffect) public func placeholder_HIWindowAdjustSheetEffect() { notImplemented("_HIWindowAdjustSheetEffect") }
@c(_HIWindowAutoReleasesFocus) public func placeholder_HIWindowAutoReleasesFocus() { notImplemented("_HIWindowAutoReleasesFocus") }
@c(_HIWindowFromCommand) public func placeholder_HIWindowFromCommand() { notImplemented("_HIWindowFromCommand") }
@c(_HIWindowGetContentBorderThickness) public func placeholder_HIWindowGetContentBorderThickness() { notImplemented("_HIWindowGetContentBorderThickness") }
@c(_HIWindowGetNeedsQDPrepWhenDrawingViews) public func placeholder_HIWindowGetNeedsQDPrepWhenDrawingViews() { notImplemented("_HIWindowGetNeedsQDPrepWhenDrawingViews") }
@c(_HIWindowGetToolbarItemView) public func placeholder_HIWindowGetToolbarItemView() { notImplemented("_HIWindowGetToolbarItemView") }
@c(_HIWindowHeaderViewRegisterClass) public func placeholder_HIWindowHeaderViewRegisterClass() { notImplemented("_HIWindowHeaderViewRegisterClass") }
@c(_HIWindowPrepareForVisibility) public func placeholder_HIWindowPrepareForVisibility() { notImplemented("_HIWindowPrepareForVisibility") }
@c(_HIWindowSetAutoReleaseFocus) public func placeholder_HIWindowSetAutoReleaseFocus() { notImplemented("_HIWindowSetAutoReleaseFocus") }
@c(_HIWindowSetContentBorderThickness) public func placeholder_HIWindowSetContentBorderThickness() { notImplemented("_HIWindowSetContentBorderThickness") }
@c(_HIWindowSetFlushTimeout) public func placeholder_HIWindowSetFlushTimeout() { notImplemented("_HIWindowSetFlushTimeout") }
@c(_HIWindowSetNeedsQDPrepWhenDrawingViews) public func placeholder_HIWindowSetNeedsQDPrepWhenDrawingViews() { notImplemented("_HIWindowSetNeedsQDPrepWhenDrawingViews") }
@c(_HLTBAddEventSourceToMode) public func placeholder_HLTBAddEventSourceToMode() { notImplemented("_HLTBAddEventSourceToMode") }
@c(_HLTBRemoveEventSourceFromMode) public func placeholder_HLTBRemoveEventSourceFromMode() { notImplemented("_HLTBRemoveEventSourceFromMode") }
@c(_HandleHelpSymbolicHotKey) public func placeholder_HandleHelpSymbolicHotKey() { notImplemented("_HandleHelpSymbolicHotKey") }
@c(_HandleMenuSelection) public func placeholder_HandleMenuSelection() { notImplemented("_HandleMenuSelection") }
@c(_HandlePopUpMenuSelection) public func placeholder_HandlePopUpMenuSelection() { notImplemented("_HandlePopUpMenuSelection") }
@c(_HandlePopUpMenuSelection2) public func placeholder_HandlePopUpMenuSelection2() { notImplemented("_HandlePopUpMenuSelection2") }
@c(_HandlePopUpMenuSelection3) public func placeholder_HandlePopUpMenuSelection3() { notImplemented("_HandlePopUpMenuSelection3") }
@c(_HandlePopUpMenuSelection4) public func placeholder_HandlePopUpMenuSelection4() { notImplemented("_HandlePopUpMenuSelection4") }
@c(_HandlePopUpMenuSelection5) public func placeholder_HandlePopUpMenuSelection5() { notImplemented("_HandlePopUpMenuSelection5") }
@c(_HandlePopUpMenuSelection6) public func placeholder_HandlePopUpMenuSelection6() { notImplemented("_HandlePopUpMenuSelection6") }
@c(_HandlePopUpMenuSelection7) public func placeholder_HandlePopUpMenuSelection7() { notImplemented("_HandlePopUpMenuSelection7") }
@c(_HiliteMenuTitle) public func placeholder_HiliteMenuTitle() { notImplemented("_HiliteMenuTitle") }
@c(_InitHLTB) public func placeholder_InitHLTB() { notImplemented("_InitHLTB") }
@c(_InstallEventLoopObserver) public func placeholder_InstallEventLoopObserver() { notImplemented("_InstallEventLoopObserver") }
@c(_InstallReceiveHandlerUsingRefCon) public func placeholder_InstallReceiveHandlerUsingRefCon() { notImplemented("_InstallReceiveHandlerUsingRefCon") }
@c(_InstallTrackingHandlerUsingRefCon) public func placeholder_InstallTrackingHandlerUsingRefCon() { notImplemented("_InstallTrackingHandlerUsingRefCon") }
@c(_InvalidateAllEnabledInputSourceState) public func placeholder_InvalidateAllEnabledInputSourceState() { notImplemented("_InvalidateAllEnabledInputSourceState") }
@c(_IsFullTabbingEnabled) public func placeholder_IsFullTabbingEnabled() { notImplemented("_IsFullTabbingEnabled") }
@c(_IsMenuAlreadyPopulated) public func placeholder_IsMenuAlreadyPopulated() { notImplemented("_IsMenuAlreadyPopulated") }
@c(_IsSymbolicHotKeyEvent) public func placeholder_IsSymbolicHotKeyEvent() { notImplemented("_IsSymbolicHotKeyEvent") }
@c(_IsValidThemeBrush) public func placeholder_IsValidThemeBrush() { notImplemented("_IsValidThemeBrush") }
@c(_LoadPerformanceMenu) public func placeholder_LoadPerformanceMenu() { notImplemented("_LoadPerformanceMenu") }
@c(_MenuIterCount) public func placeholder_MenuIterCount() { notImplemented("_MenuIterCount") }
@c(_MenuIterCreate) public func placeholder_MenuIterCreate() { notImplemented("_MenuIterCreate") }
@c(_MenuIterCurrent) public func placeholder_MenuIterCurrent() { notImplemented("_MenuIterCurrent") }
@c(_MenuIterFirst) public func placeholder_MenuIterFirst() { notImplemented("_MenuIterFirst") }
@c(_MenuIterNext) public func placeholder_MenuIterNext() { notImplemented("_MenuIterNext") }
@c(_MenuIterRelease) public func placeholder_MenuIterRelease() { notImplemented("_MenuIterRelease") }
@c(_NotifyEventLoopObservers) public func placeholder_NotifyEventLoopObservers() { notImplemented("_NotifyEventLoopObservers") }
@c(_OpenAndSelectSubmenu) public func placeholder_OpenAndSelectSubmenu() { notImplemented("_OpenAndSelectSubmenu") }
@c(_OpenDrawer) public func placeholder_OpenDrawer() { notImplemented("_OpenDrawer") }
@c(_OpenDrawer2) public func placeholder_OpenDrawer2() { notImplemented("_OpenDrawer2") }
@c(_OpenMenu) public func placeholder_OpenMenu() { notImplemented("_OpenMenu") }
@c(_OpenMenuWithOptions) public func placeholder_OpenMenuWithOptions() { notImplemented("_OpenMenuWithOptions") }
@c(_OpenSubmenu) public func placeholder_OpenSubmenu() { notImplemented("_OpenSubmenu") }
@c(_OpenSubmenuFromItem) public func placeholder_OpenSubmenuFromItem() { notImplemented("_OpenSubmenuFromItem") }
@c(_PushMouseCoalescingState) public func placeholder_PushMouseCoalescingState() { notImplemented("_PushMouseCoalescingState") }
@c(_PushMouseCoalescingStateWithPenButtons) public func placeholder_PushMouseCoalescingStateWithPenButtons() { notImplemented("_PushMouseCoalescingStateWithPenButtons") }
@c(_QuitAppModalLoop) public func placeholder_QuitAppModalLoop() { notImplemented("_QuitAppModalLoop") }
@c(_RegisterSharedDockClientWithRunLoop) public func placeholder_RegisterSharedDockClientWithRunLoop() { notImplemented("_RegisterSharedDockClientWithRunLoop") }
@c(_RegisterStandardEventClasses) public func placeholder_RegisterStandardEventClasses() { notImplemented("_RegisterStandardEventClasses") }
@c(_ReleaseMouseCapture) public func placeholder_ReleaseMouseCapture() { notImplemented("_ReleaseMouseCapture") }
@c(_RemoveEventLoopObserver) public func placeholder_RemoveEventLoopObserver() { notImplemented("_RemoveEventLoopObserver") }
@c(_RemoveMouseCoalescingState) public func placeholder_RemoveMouseCoalescingState() { notImplemented("_RemoveMouseCoalescingState") }
@c(_RemoveReceiveHandlerUsingRefCon) public func placeholder_RemoveReceiveHandlerUsingRefCon() { notImplemented("_RemoveReceiveHandlerUsingRefCon") }
@c(_RemoveTrackingHandlerUsingRefCon) public func placeholder_RemoveTrackingHandlerUsingRefCon() { notImplemented("_RemoveTrackingHandlerUsingRefCon") }
@c(_RunAppModalLoop) public func placeholder_RunAppModalLoop() { notImplemented("_RunAppModalLoop") }
@c(_SetAppleMenuEnabled) public func placeholder_SetAppleMenuEnabled() { notImplemented("_SetAppleMenuEnabled") }
@c(_SetAppleMenuInstallerMode) public func placeholder_SetAppleMenuInstallerMode() { notImplemented("_SetAppleMenuInstallerMode") }
@c(_SetControlClickThrough) public func placeholder_SetControlClickThrough() { notImplemented("_SetControlClickThrough") }
@c(_SetControlClipRegion) public func placeholder_SetControlClipRegion() { notImplemented("_SetControlClipRegion") }
@c(_SetDefaultMenuFont) public func placeholder_SetDefaultMenuFont() { notImplemented("_SetDefaultMenuFont") }
@c(_SetDefaultMenuWindowLevel) public func placeholder_SetDefaultMenuWindowLevel() { notImplemented("_SetDefaultMenuWindowLevel") }
@c(_SetDrawerOffsets) public func placeholder_SetDrawerOffsets() { notImplemented("_SetDrawerOffsets") }
@c(_SetDrawerParent) public func placeholder_SetDrawerParent() { notImplemented("_SetDrawerParent") }
@c(_SetDrawerParentWindow) public func placeholder_SetDrawerParentWindow() { notImplemented("_SetDrawerParentWindow") }
@c(_SetDrawerPreferredEdge) public func placeholder_SetDrawerPreferredEdge() { notImplemented("_SetDrawerPreferredEdge") }
@c(_SetFullTabbingEnabled) public func placeholder_SetFullTabbingEnabled() { notImplemented("_SetFullTabbingEnabled") }
@c(_SetJavaThreadHook) public func placeholder_SetJavaThreadHook() { notImplemented("_SetJavaThreadHook") }
@c(_SetMenuCallout) public func placeholder_SetMenuCallout() { notImplemented("_SetMenuCallout") }
@c(_SetMenuItemIconSize) public func placeholder_SetMenuItemIconSize() { notImplemented("_SetMenuItemIconSize") }
@c(_SetMenuMinimumWidth) public func placeholder_SetMenuMinimumWidth() { notImplemented("_SetMenuMinimumWidth") }
@c(_SetMenuSelection) public func placeholder_SetMenuSelection() { notImplemented("_SetMenuSelection") }
@c(_SetMenuTrackingShouldReraiseNSExceptions) public func placeholder_SetMenuTrackingShouldReraiseNSExceptions() { notImplemented("_SetMenuTrackingShouldReraiseNSExceptions") }
@c(_SetMenuWindowLevel) public func placeholder_SetMenuWindowLevel() { notImplemented("_SetMenuWindowLevel") }
@c(_SetMouseCapture) public func placeholder_SetMouseCapture() { notImplemented("_SetMouseCapture") }
@c(_SetThemeTextColorWithContext) public func placeholder_SetThemeTextColorWithContext() { notImplemented("_SetThemeTextColorWithContext") }
@c(_SetWindowCGOrderingEnabled) public func placeholder_SetWindowCGOrderingEnabled() { notImplemented("_SetWindowCGOrderingEnabled") }
@c(_SetWindowReshapingEnabled) public func placeholder_SetWindowReshapingEnabled() { notImplemented("_SetWindowReshapingEnabled") }
@c(_SetWindowResizeLimits) public func placeholder_SetWindowResizeLimits() { notImplemented("_SetWindowResizeLimits") }
@c(_SetWindowShadow) public func placeholder_SetWindowShadow() { notImplemented("_SetWindowShadow") }
@c(_SetWindowZOrderingEnabled) public func placeholder_SetWindowZOrderingEnabled() { notImplemented("_SetWindowZOrderingEnabled") }
@c(_SimulateMenuClosed) public func placeholder_SimulateMenuClosed() { notImplemented("_SimulateMenuClosed") }
@c(_SimulateMenuOpening) public func placeholder_SimulateMenuOpening() { notImplemented("_SimulateMenuOpening") }
@c(_SimulateMenuSelection) public func placeholder_SimulateMenuSelection() { notImplemented("_SimulateMenuSelection") }
@c(_SyncWindowWithCGAfterMove) public func placeholder_SyncWindowWithCGAfterMove() { notImplemented("_SyncWindowWithCGAfterMove") }
@c(_TSMCopySelectableInputSourcesInUIOrder) public func placeholder_TSMCopySelectableInputSourcesInUIOrder() { notImplemented("_TSMCopySelectableInputSourcesInUIOrder") }
@c(_TSMParentInputMethodInputSourceForInputModeCreate) public func placeholder_TSMParentInputMethodInputSourceForInputModeCreate() { notImplemented("_TSMParentInputMethodInputSourceForInputModeCreate") }
@c(_ToggleDrawer) public func placeholder_ToggleDrawer() { notImplemented("_ToggleDrawer") }
@c(_TrackMouseLocationWithOptions) public func placeholder_TrackMouseLocationWithOptions() { notImplemented("_TrackMouseLocationWithOptions") }
@c(_TrackMouseLocationWithOptions2) public func placeholder_TrackMouseLocationWithOptions2() { notImplemented("_TrackMouseLocationWithOptions2") }
@c(_UnflattenMenuItems) public func placeholder_UnflattenMenuItems() { notImplemented("_UnflattenMenuItems") }
@c(_UnresolveLinkedMenuItem) public func placeholder_UnresolveLinkedMenuItem() { notImplemented("_UnresolveLinkedMenuItem") }
@c(_UpdateDataBrowserItemsNoSort) public func placeholder_UpdateDataBrowserItemsNoSort() { notImplemented("_UpdateDataBrowserItemsNoSort") }
@c(_UseMainRunLoopForCurrentThread) public func placeholder_UseMainRunLoopForCurrentThread() { notImplemented("_UseMainRunLoopForCurrentThread") }
#endif
