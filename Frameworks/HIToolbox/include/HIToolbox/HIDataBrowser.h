/// The data browser: list and column views of items with properties.
#ifndef __HIDATABROWSER__
#define __HIDATABROWSER__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/HIView.h>
#include <HIToolbox/MacHelp.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The HIObject class identifier of the HI data browser.
#define kHIDataBrowserClassID CFSTR ("com.apple.HIDataBrowser")

/// Constants.
enum {
    /// Control kind data browser.
    kControlKindDataBrowser = 'datb'
};

/// Err data browser values.
enum {
    /// Err data browser: not configured.
    errDataBrowserNotConfigured = -4970,
    /// Err data browser: item not found.
    errDataBrowserItemNotFound = -4971,
    /// Err data browser: item not added.
    errDataBrowserItemNotAdded = -4975,
    /// Err data browser: property not found.
    errDataBrowserPropertyNotFound = -4972,
    /// Err data browser: invalid property part.
    errDataBrowserInvalidPropertyPart = -4973,
    /// Err data browser: invalid property data.
    errDataBrowserInvalidPropertyData = -4974,
    /// Err data browser: property not supported.
    errDataBrowserPropertyNotSupported = -4979
};

/// Control data browser values.
enum {
    /// Control data browser: includes frame and focus tag.
    kControlDataBrowserIncludesFrameAndFocusTag = 'brdr',
    /// Control data browser: key filter tag.
    kControlDataBrowserKeyFilterTag = kControlKeyFilterTag,
    /// Control data browser: edit text key filter tag.
    kControlDataBrowserEditTextKeyFilterTag = kControlDataBrowserKeyFilterTag,
    /// Control data browser: edit text validation proc tag.
    kControlDataBrowserEditTextValidationProcTag = 'vali'
};

/// The data browser view style type.
typedef OSType DataBrowserViewStyle;

/// Data browser values.
enum {
    /// Data browser: no view.
    kDataBrowserNoView = 0x3F3F3F3F,
    /// Data browser: list view.
    kDataBrowserListView = 'lstv',
    /// Data browser: column view.
    kDataBrowserColumnView = 'clmv'
};

/// The data browser selection flags type.
typedef UInt32 DataBrowserSelectionFlags;

/// Data browser values.
enum {
    /// Data browser: drag select.
    kDataBrowserDragSelect = 1 << 0,
    /// Data browser: select only one.
    kDataBrowserSelectOnlyOne = 1 << 1,
    /// Data browser: reset selection.
    kDataBrowserResetSelection = 1 << 2,
    /// Data browser: cmd toggles selection.
    kDataBrowserCmdTogglesSelection = 1 << 3,
    /// Data browser: no disjoint selection.
    kDataBrowserNoDisjointSelection = 1 << 4,
    /// Data browser: always extend selection.
    kDataBrowserAlwaysExtendSelection = 1 << 5,
    /// Data browser: never empty selection set.
    kDataBrowserNeverEmptySelectionSet = 1 << 6
};

/// The data browser sort order type.
typedef UInt16 DataBrowserSortOrder;

/// Data browser order values.
enum {
    /// Data browser order: undefined.
    kDataBrowserOrderUndefined = 0,
    /// Data browser order: increasing.
    kDataBrowserOrderIncreasing = 1,
    /// Data browser order: decreasing.
    kDataBrowserOrderDecreasing = 2
};

/// The data browser item ID type.
typedef unsigned long DataBrowserItemID;

/// Constants.
enum {
    /// Data browser no item.
    kDataBrowserNoItem = 0
};

/// The data browser item state type.
typedef UInt32 DataBrowserItemState;

/// Data browser values.
enum {
    /// Data browser: item no state.
    kDataBrowserItemNoState = 0,
    /// Data browser: item any state.
    kDataBrowserItemAnyState = -1,
    /// Data browser: item is selected.
    kDataBrowserItemIsSelected = 1 << 0,
    /// Data browser: container is open.
    kDataBrowserContainerIsOpen = 1 << 1,
    /// Data browser: item is drag target.
    kDataBrowserItemIsDragTarget = 1 << 2
};

/// The data browser reveal options type.
typedef UInt8 DataBrowserRevealOptions;

/// Data browser reveal values.
enum {
    /// Data browser reveal: only.
    kDataBrowserRevealOnly = 0,
    /// Data browser reveal: and center in view.
    kDataBrowserRevealAndCenterInView = 1 << 0,
    /// Data browser reveal: without selecting.
    kDataBrowserRevealWithoutSelecting = 1 << 1
};

/// The data browser set option type.
typedef UInt32 DataBrowserSetOption;

/// Data browser items values.
enum {
    /// Data browser items: add.
    kDataBrowserItemsAdd = 0,
    /// Data browser items: assign.
    kDataBrowserItemsAssign = 1,
    /// Data browser items: toggle.
    kDataBrowserItemsToggle = 2,
    /// Data browser items: remove.
    kDataBrowserItemsRemove = 3
};

/// The data browser selection anchor direction type.
typedef UInt32 DataBrowserSelectionAnchorDirection;

/// Data browser selection anchor values.
enum {
    /// Data browser selection anchor: up.
    kDataBrowserSelectionAnchorUp = 0,
    /// Data browser selection anchor: down.
    kDataBrowserSelectionAnchorDown = 1,
    /// Data browser selection anchor: left.
    kDataBrowserSelectionAnchorLeft = 2,
    /// Data browser selection anchor: right.
    kDataBrowserSelectionAnchorRight = 3
};

/// The data browser edit command type.
typedef UInt32 DataBrowserEditCommand;

/// Data browser edit msg values.
enum {
    /// Data browser edit msg: undo.
    kDataBrowserEditMsgUndo = kHICommandUndo,
    /// Data browser edit msg: redo.
    kDataBrowserEditMsgRedo = kHICommandRedo,
    /// Data browser edit msg: cut.
    kDataBrowserEditMsgCut = kHICommandCut,
    /// Data browser edit msg: copy.
    kDataBrowserEditMsgCopy = kHICommandCopy,
    /// Data browser edit msg: paste.
    kDataBrowserEditMsgPaste = kHICommandPaste,
    /// Data browser edit msg: clear.
    kDataBrowserEditMsgClear = kHICommandClear,
    /// Data browser edit msg: select all.
    kDataBrowserEditMsgSelectAll = kHICommandSelectAll
};

/// The data browser item notification type.
typedef UInt32 DataBrowserItemNotification;

/// Data browser values.
enum {
    /// Data browser: item added.
    kDataBrowserItemAdded = 1,
    /// Data browser: item removed.
    kDataBrowserItemRemoved = 2,
    /// Data browser: edit started.
    kDataBrowserEditStarted = 3,
    /// Data browser: edit stopped.
    kDataBrowserEditStopped = 4,
    /// Data browser: item selected.
    kDataBrowserItemSelected = 5,
    /// Data browser: item deselected.
    kDataBrowserItemDeselected = 6,
    /// Data browser: item double clicked.
    kDataBrowserItemDoubleClicked = 7,
    /// Data browser: container opened.
    kDataBrowserContainerOpened = 8,
    /// Data browser: container closing.
    kDataBrowserContainerClosing = 9,
    /// Data browser: container closed.
    kDataBrowserContainerClosed = 10,
    /// Data browser: container sorting.
    kDataBrowserContainerSorting = 11,
    /// Data browser: container sorted.
    kDataBrowserContainerSorted = 12,
    /// Data browser: user toggled container.
    kDataBrowserUserToggledContainer = 16,
    /// Data browser: target changed.
    kDataBrowserTargetChanged = 15,
    /// Data browser: user state changed.
    kDataBrowserUserStateChanged = 13,
    /// Data browser: selection set changed.
    kDataBrowserSelectionSetChanged = 14
};

/// Data browser values.
enum {
    /// Data browser: item no property.
    kDataBrowserItemNoProperty = 0,
    /// Data browser: item is active property.
    kDataBrowserItemIsActiveProperty = 1,
    /// Data browser: item is selectable property.
    kDataBrowserItemIsSelectableProperty = 2,
    /// Data browser: item is editable property.
    kDataBrowserItemIsEditableProperty = 3,
    /// Data browser: item is container property.
    kDataBrowserItemIsContainerProperty = 4,
    /// Data browser: container is openable property.
    kDataBrowserContainerIsOpenableProperty = 5,
    /// Data browser: container is closable property.
    kDataBrowserContainerIsClosableProperty = 6,
    /// Data browser: container is sortable property.
    kDataBrowserContainerIsSortableProperty = 7,
    /// Data browser: item self identity property.
    kDataBrowserItemSelfIdentityProperty = 8,
    /// Data browser: container alias ID property.
    kDataBrowserContainerAliasIDProperty = 9,
    /// Data browser: column view preview property.
    kDataBrowserColumnViewPreviewProperty = 10,
    /// Data browser: item parent container property.
    kDataBrowserItemParentContainerProperty = 11
};

/// The data browser property ID type.
typedef unsigned long DataBrowserPropertyID;

/// The data browser property type type.
typedef OSType DataBrowserPropertyType;

/// Data browser values.
enum {
    /// Data browser: custom type.
    kDataBrowserCustomType = 0x3F3F3F3F,
    /// Data browser: icon type.
    kDataBrowserIconType = 'icnr',
    /// Data browser: text type.
    kDataBrowserTextType = 'text',
    /// Data browser: date time type.
    kDataBrowserDateTimeType = 'date',
    /// Data browser: slider type.
    kDataBrowserSliderType = 'sldr',
    /// Data browser: checkbox type.
    kDataBrowserCheckboxType = 'chbx',
    /// Data browser: progress bar type.
    kDataBrowserProgressBarType = 'prog',
    /// Data browser: relevance rank type.
    kDataBrowserRelevanceRankType = 'rank',
    /// Data browser: popup menu type.
    kDataBrowserPopupMenuType = 'menu',
    /// Data browser: icon and text type.
    kDataBrowserIconAndTextType = 'ticn'
};

/// The data browser property part type.
typedef OSType DataBrowserPropertyPart;

/// Data browser property values.
enum {
    /// Data browser property: enclosing part.
    kDataBrowserPropertyEnclosingPart = 0,
    /// Data browser property: content part.
    kDataBrowserPropertyContentPart = '----',
    /// Data browser property: disclosure part.
    kDataBrowserPropertyDisclosurePart = 'disc',
    /// Data browser property: text part.
    kDataBrowserPropertyTextPart = kDataBrowserTextType,
    /// Data browser property: icon part.
    kDataBrowserPropertyIconPart = kDataBrowserIconType,
    /// Data browser property: slider part.
    kDataBrowserPropertySliderPart = kDataBrowserSliderType,
    /// Data browser property: checkbox part.
    kDataBrowserPropertyCheckboxPart = kDataBrowserCheckboxType,
    /// Data browser property: progress bar part.
    kDataBrowserPropertyProgressBarPart = kDataBrowserProgressBarType,
    /// Data browser property: relevance rank part.
    kDataBrowserPropertyRelevanceRankPart = kDataBrowserRelevanceRankType
};

/// The data browser property flags type.
typedef UInt32 DataBrowserPropertyFlags;

/// Data browser values.
enum {
    /// Data browser: universal property flags mask.
    kDataBrowserUniversalPropertyFlagsMask = 0xFF,
    /// Data browser: property is mutable.
    kDataBrowserPropertyIsMutable = 1 << 0,
    /// Data browser: default property flags.
    kDataBrowserDefaultPropertyFlags = 0 << 0,
    /// Data browser: universal property flags.
    kDataBrowserUniversalPropertyFlags = kDataBrowserUniversalPropertyFlagsMask,
    /// Data browser: property is editable.
    kDataBrowserPropertyIsEditable = kDataBrowserPropertyIsMutable
};

/// Data browser values.
enum {
    /// Data browser: property flags offset.
    kDataBrowserPropertyFlagsOffset = 8,
    /// Data browser: property flags mask.
    kDataBrowserPropertyFlagsMask = 0xFF << kDataBrowserPropertyFlagsOffset,
    /// Data browser: checkbox tri state.
    kDataBrowserCheckboxTriState = 1 << kDataBrowserPropertyFlagsOffset,
    /// Data browser: date time relative.
    kDataBrowserDateTimeRelative = 1 << (kDataBrowserPropertyFlagsOffset),
    /// Data browser: date time date only.
    kDataBrowserDateTimeDateOnly = 1 << (kDataBrowserPropertyFlagsOffset + 1),
    /// Data browser: date time time only.
    kDataBrowserDateTimeTimeOnly = 1 << (kDataBrowserPropertyFlagsOffset + 2),
    /// Data browser: date time seconds too.
    kDataBrowserDateTimeSecondsToo = 1 << (kDataBrowserPropertyFlagsOffset + 3),
    /// Data browser: slider plain thumb.
    kDataBrowserSliderPlainThumb = kThemeThumbPlain << kDataBrowserPropertyFlagsOffset,
    /// Data browser: slider upward thumb.
    kDataBrowserSliderUpwardThumb = kThemeThumbUpward << kDataBrowserPropertyFlagsOffset,
    /// Data browser: slider downward thumb.
    kDataBrowserSliderDownwardThumb = kThemeThumbDownward << kDataBrowserPropertyFlagsOffset,
    /// Data browser: do not truncate text.
    kDataBrowserDoNotTruncateText = 3 << kDataBrowserPropertyFlagsOffset,
    /// Data browser: truncate text at end.
    kDataBrowserTruncateTextAtEnd = 2 << kDataBrowserPropertyFlagsOffset,
    /// Data browser: truncate text middle.
    kDataBrowserTruncateTextMiddle = 0 << kDataBrowserPropertyFlagsOffset,
    /// Data browser: truncate text at start.
    kDataBrowserTruncateTextAtStart = 1 << kDataBrowserPropertyFlagsOffset,
    /// Data browser: popup menu buttonless.
    kDataBrowserPopupMenuButtonless = 1 << kDataBrowserPropertyFlagsOffset,
    /// Data browser: property modification flags.
    kDataBrowserPropertyModificationFlags = kDataBrowserPropertyFlagsMask,
    /// Data browser: relative date time.
    kDataBrowserRelativeDateTime = kDataBrowserDateTimeRelative
};

/// Data browser view specific values.
enum {
    /// Data browser view specific: flags offset.
    kDataBrowserViewSpecificFlagsOffset = 16,
    /// Data browser view specific: flags mask.
    kDataBrowserViewSpecificFlagsMask = 0xFF << kDataBrowserViewSpecificFlagsOffset,
    /// Data browser view specific: property flags.
    kDataBrowserViewSpecificPropertyFlags = kDataBrowserViewSpecificFlagsMask
};

/// Data browser client property flags values.
enum {
    /// Data browser client property flags: offset.
    kDataBrowserClientPropertyFlagsOffset = 24,
    /// Data browser client property flags: mask.
    kDataBrowserClientPropertyFlagsMask = 0xFF << kDataBrowserClientPropertyFlagsOffset
};

/// The layout of a data browser property desc.
struct DataBrowserPropertyDesc {
    /// Property ID.
    DataBrowserPropertyID propertyID;
    /// Property type.
    DataBrowserPropertyType propertyType;
    /// Property flags.
    DataBrowserPropertyFlags propertyFlags;
};

/// The data browser property desc record.
typedef struct DataBrowserPropertyDesc DataBrowserPropertyDesc;

/// The callback signature for data browser item.
typedef void (*DataBrowserItemProcPtr)(DataBrowserItemID item, DataBrowserItemState state, void *clientData);

/// A universal procedure pointer to a data browser item callback.
typedef DataBrowserItemProcPtr DataBrowserItemUPP;

/// Wraps a procedure as a data browser item UPP.
extern DataBrowserItemUPP NewDataBrowserItemUPP(DataBrowserItemProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a data browser item UPP.
extern void DisposeDataBrowserItemUPP(DataBrowserItemUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a data browser item UPP wraps.
extern void InvokeDataBrowserItemUPP(DataBrowserItemID item, DataBrowserItemState state, void *clientData, DataBrowserItemUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the data browser item UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserItemUPP NewDataBrowserItemUPP(DataBrowserItemProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserItemUPP(DataBrowserItemUPP) { }
    inline void InvokeDataBrowserItemUPP(DataBrowserItemID item, DataBrowserItemState state, void *clientData, DataBrowserItemUPP userUPP) { (*userUPP)(item, state, clientData); }
#else
    #define NewDataBrowserItemUPP(userRoutine) ((DataBrowserItemUPP)userRoutine)
    #define DisposeDataBrowserItemUPP(userUPP)
    #define InvokeDataBrowserItemUPP(item, state, clientData, userUPP) (*userUPP)(item, state, clientData)
#endif

/// Data browser attribute values.
enum {
    /// Data browser attribute: none.
    kDataBrowserAttributeNone = 0,
    /// Data browser attribute: column view resize window.
    kDataBrowserAttributeColumnViewResizeWindow = (1 << 0),
    /// Data browser attribute: list view alternating row colors.
    kDataBrowserAttributeListViewAlternatingRowColors = (1 << 1),
    /// Data browser attribute: list view draw column dividers.
    kDataBrowserAttributeListViewDrawColumnDividers = (1 << 2),
    /// Data browser attribute: auto hide scroll bars.
    kDataBrowserAttributeAutoHideScrollBars = (1 << 3),
    /// Data browser attribute: reserve grow box space.
    kDataBrowserAttributeReserveGrowBoxSpace = (1 << 4)
};

/// Data browser metric values.
enum {
    /// Data browser metric: cell content inset.
    kDataBrowserMetricCellContentInset = 1,
    /// Data browser metric: icon and text gap.
    kDataBrowserMetricIconAndTextGap = 2,
    /// Data browser metric: disclosure column edge inset.
    kDataBrowserMetricDisclosureColumnEdgeInset = 3,
    /// Data browser metric: disclosure triangle and content gap.
    kDataBrowserMetricDisclosureTriangleAndContentGap = 4,
    /// Data browser metric: disclosure column per depth gap.
    kDataBrowserMetricDisclosureColumnPerDepthGap = 5,
    /// Data browser metric: last.
    kDataBrowserMetricLast = kDataBrowserMetricDisclosureColumnPerDepthGap
};

/// The data browser metric type.
typedef UInt32 DataBrowserMetric;

/// The data browser item data ref type.
typedef void *DataBrowserItemDataRef;

/// The callback signature for data browser item data.
typedef OSStatus (*DataBrowserItemDataProcPtr)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserItemDataRef itemData, Boolean setValue);

/// A universal procedure pointer to a data browser item data callback.
typedef DataBrowserItemDataProcPtr DataBrowserItemDataUPP;

/// The callback signature for data browser item compare.
typedef Boolean (*DataBrowserItemCompareProcPtr)(ControlRef browser, DataBrowserItemID itemOne, DataBrowserItemID itemTwo, DataBrowserPropertyID sortProperty);

/// A universal procedure pointer to a data browser item compare callback.
typedef DataBrowserItemCompareProcPtr DataBrowserItemCompareUPP;

/// The callback signature for data browser item notification with item.
typedef void (*DataBrowserItemNotificationWithItemProcPtr)(ControlRef browser, DataBrowserItemID item, DataBrowserItemNotification message, DataBrowserItemDataRef itemData);

/// The callback signature for data browser item notification.
typedef void (*DataBrowserItemNotificationProcPtr)(ControlRef browser, DataBrowserItemID item, DataBrowserItemNotification message);

/// A universal procedure pointer to a data browser item notification with item callback.
typedef DataBrowserItemNotificationWithItemProcPtr DataBrowserItemNotificationWithItemUPP;

/// A universal procedure pointer to a data browser item notification callback.
typedef DataBrowserItemNotificationProcPtr DataBrowserItemNotificationUPP;

/// The callback signature for data browser add drag item.
typedef Boolean (*DataBrowserAddDragItemProcPtr)(ControlRef browser, DragReference theDrag, DataBrowserItemID item, ItemReference *itemRef);

/// The callback signature for data browser accept drag.
typedef Boolean (*DataBrowserAcceptDragProcPtr)(ControlRef browser, DragReference theDrag, DataBrowserItemID item);

/// The callback signature for data browser receive drag.
typedef Boolean (*DataBrowserReceiveDragProcPtr)(ControlRef browser, DragReference theDrag, DataBrowserItemID item);

/// The callback signature for data browser post process drag.
typedef void (*DataBrowserPostProcessDragProcPtr)(ControlRef browser, DragReference theDrag, OSStatus trackDragResult);

/// A universal procedure pointer to a data browser add drag item callback.
typedef DataBrowserAddDragItemProcPtr DataBrowserAddDragItemUPP;

/// A universal procedure pointer to a data browser accept drag callback.
typedef DataBrowserAcceptDragProcPtr DataBrowserAcceptDragUPP;

/// A universal procedure pointer to a data browser receive drag callback.
typedef DataBrowserReceiveDragProcPtr DataBrowserReceiveDragUPP;

/// A universal procedure pointer to a data browser post process drag callback.
typedef DataBrowserPostProcessDragProcPtr DataBrowserPostProcessDragUPP;

/// The callback signature for data browser get contextual menu.
typedef void (*DataBrowserGetContextualMenuProcPtr)(ControlRef browser, MenuRef *menu, UInt32 *helpType, CFStringRef *helpItemString, AEDesc *selection);

/// The callback signature for data browser select contextual menu.
typedef void (*DataBrowserSelectContextualMenuProcPtr)(ControlRef browser, MenuRef menu, UInt32 selectionType, SInt16 menuID, MenuItemIndex menuItem);

/// A universal procedure pointer to a data browser get contextual menu callback.
typedef DataBrowserGetContextualMenuProcPtr DataBrowserGetContextualMenuUPP;

/// A universal procedure pointer to a data browser select contextual menu callback.
typedef DataBrowserSelectContextualMenuProcPtr DataBrowserSelectContextualMenuUPP;

/// The callback signature for data browser item help content.
typedef void (*DataBrowserItemHelpContentProcPtr)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent);

/// A universal procedure pointer to a data browser item help content callback.
typedef DataBrowserItemHelpContentProcPtr DataBrowserItemHelpContentUPP;

/// Wraps a procedure as a data browser item data UPP.
extern DataBrowserItemDataUPP NewDataBrowserItemDataUPP(DataBrowserItemDataProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a data browser item compare UPP.
extern DataBrowserItemCompareUPP NewDataBrowserItemCompareUPP(DataBrowserItemCompareProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a data browser item notification with item UPP.
extern DataBrowserItemNotificationWithItemUPP NewDataBrowserItemNotificationWithItemUPP(DataBrowserItemNotificationWithItemProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Wraps a procedure as a data browser item notification UPP.
extern DataBrowserItemNotificationUPP NewDataBrowserItemNotificationUPP(DataBrowserItemNotificationProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a data browser add drag item UPP.
extern DataBrowserAddDragItemUPP NewDataBrowserAddDragItemUPP(DataBrowserAddDragItemProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a data browser accept drag UPP.
extern DataBrowserAcceptDragUPP NewDataBrowserAcceptDragUPP(DataBrowserAcceptDragProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a data browser receive drag UPP.
extern DataBrowserReceiveDragUPP NewDataBrowserReceiveDragUPP(DataBrowserReceiveDragProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a data browser post process drag UPP.
extern DataBrowserPostProcessDragUPP NewDataBrowserPostProcessDragUPP(DataBrowserPostProcessDragProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a data browser get contextual menu UPP.
extern DataBrowserGetContextualMenuUPP NewDataBrowserGetContextualMenuUPP(DataBrowserGetContextualMenuProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a data browser select contextual menu UPP.
extern DataBrowserSelectContextualMenuUPP NewDataBrowserSelectContextualMenuUPP(DataBrowserSelectContextualMenuProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a data browser item help content UPP.
extern DataBrowserItemHelpContentUPP NewDataBrowserItemHelpContentUPP(DataBrowserItemHelpContentProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a data browser item data UPP.
extern void DisposeDataBrowserItemDataUPP(DataBrowserItemDataUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a data browser item compare UPP.
extern void DisposeDataBrowserItemCompareUPP(DataBrowserItemCompareUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a data browser item notification with item UPP.
extern void DisposeDataBrowserItemNotificationWithItemUPP(DataBrowserItemNotificationWithItemUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Releases a data browser item notification UPP.
extern void DisposeDataBrowserItemNotificationUPP(DataBrowserItemNotificationUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a data browser add drag item UPP.
extern void DisposeDataBrowserAddDragItemUPP(DataBrowserAddDragItemUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a data browser accept drag UPP.
extern void DisposeDataBrowserAcceptDragUPP(DataBrowserAcceptDragUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a data browser receive drag UPP.
extern void DisposeDataBrowserReceiveDragUPP(DataBrowserReceiveDragUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a data browser post process drag UPP.
extern void DisposeDataBrowserPostProcessDragUPP(DataBrowserPostProcessDragUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a data browser get contextual menu UPP.
extern void DisposeDataBrowserGetContextualMenuUPP(DataBrowserGetContextualMenuUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a data browser select contextual menu UPP.
extern void DisposeDataBrowserSelectContextualMenuUPP(DataBrowserSelectContextualMenuUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a data browser item help content UPP.
extern void DisposeDataBrowserItemHelpContentUPP(DataBrowserItemHelpContentUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a data browser item data UPP wraps.
extern OSStatus InvokeDataBrowserItemDataUPP(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserItemDataRef itemData, Boolean setValue, DataBrowserItemDataUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a data browser item compare UPP wraps.
extern Boolean InvokeDataBrowserItemCompareUPP(ControlRef browser, DataBrowserItemID itemOne, DataBrowserItemID itemTwo, DataBrowserPropertyID sortProperty, DataBrowserItemCompareUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a data browser item notification with item UPP wraps.
extern void InvokeDataBrowserItemNotificationWithItemUPP(ControlRef browser, DataBrowserItemID item, DataBrowserItemNotification message, DataBrowserItemDataRef itemData, DataBrowserItemNotificationWithItemUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Calls the procedure that a data browser item notification UPP wraps.
extern void InvokeDataBrowserItemNotificationUPP(ControlRef browser, DataBrowserItemID item, DataBrowserItemNotification message, DataBrowserItemNotificationUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a data browser add drag item UPP wraps.
extern Boolean InvokeDataBrowserAddDragItemUPP(ControlRef browser, DragReference theDrag, DataBrowserItemID item, ItemReference *itemRef, DataBrowserAddDragItemUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a data browser accept drag UPP wraps.
extern Boolean InvokeDataBrowserAcceptDragUPP(ControlRef browser, DragReference theDrag, DataBrowserItemID item, DataBrowserAcceptDragUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a data browser receive drag UPP wraps.
extern Boolean InvokeDataBrowserReceiveDragUPP(ControlRef browser, DragReference theDrag, DataBrowserItemID item, DataBrowserReceiveDragUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a data browser post process drag UPP wraps.
extern void InvokeDataBrowserPostProcessDragUPP(ControlRef browser, DragReference theDrag, OSStatus trackDragResult, DataBrowserPostProcessDragUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a data browser get contextual menu UPP wraps.
extern void InvokeDataBrowserGetContextualMenuUPP(ControlRef browser, MenuRef *menu, UInt32 *helpType, CFStringRef *helpItemString, AEDesc *selection, DataBrowserGetContextualMenuUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a data browser select contextual menu UPP wraps.
extern void InvokeDataBrowserSelectContextualMenuUPP(ControlRef browser, MenuRef menu, UInt32 selectionType, SInt16 menuID, MenuItemIndex menuItem, DataBrowserSelectContextualMenuUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a data browser item help content UPP wraps.
extern void InvokeDataBrowserItemHelpContentUPP(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, DataBrowserItemHelpContentUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the data browser item data UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserItemDataUPP NewDataBrowserItemDataUPP(DataBrowserItemDataProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserItemDataUPP(DataBrowserItemDataUPP) { }
    inline OSStatus InvokeDataBrowserItemDataUPP(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserItemDataRef itemData, Boolean setValue, DataBrowserItemDataUPP userUPP) { return (*userUPP)(browser, item, property, itemData, setValue); }
#else
    #define NewDataBrowserItemDataUPP(userRoutine) ((DataBrowserItemDataUPP)userRoutine)
    #define DisposeDataBrowserItemDataUPP(userUPP)
    #define InvokeDataBrowserItemDataUPP(browser, item, property, itemData, setValue, userUPP) (*userUPP)(browser, item, property, itemData, setValue)
#endif

/// Inline and macro forms of the data browser item compare UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserItemCompareUPP NewDataBrowserItemCompareUPP(DataBrowserItemCompareProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserItemCompareUPP(DataBrowserItemCompareUPP) { }
    inline Boolean InvokeDataBrowserItemCompareUPP(ControlRef browser, DataBrowserItemID itemOne, DataBrowserItemID itemTwo, DataBrowserPropertyID sortProperty, DataBrowserItemCompareUPP userUPP) { return (*userUPP)(browser, itemOne, itemTwo, sortProperty); }
#else
    #define NewDataBrowserItemCompareUPP(userRoutine) ((DataBrowserItemCompareUPP)userRoutine)
    #define DisposeDataBrowserItemCompareUPP(userUPP)
    #define InvokeDataBrowserItemCompareUPP(browser, itemOne, itemTwo, sortProperty, userUPP) (*userUPP)(browser, itemOne, itemTwo, sortProperty)
#endif

/// Inline and macro forms of the data browser item notification with item UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserItemNotificationWithItemUPP NewDataBrowserItemNotificationWithItemUPP(DataBrowserItemNotificationWithItemProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserItemNotificationWithItemUPP(DataBrowserItemNotificationWithItemUPP) { }
    inline void InvokeDataBrowserItemNotificationWithItemUPP(ControlRef browser, DataBrowserItemID item, DataBrowserItemNotification message, DataBrowserItemDataRef itemData, DataBrowserItemNotificationWithItemUPP userUPP) { (*userUPP)(browser, item, message, itemData); }
#else
    #define NewDataBrowserItemNotificationWithItemUPP(userRoutine) ((DataBrowserItemNotificationWithItemUPP)userRoutine)
    #define DisposeDataBrowserItemNotificationWithItemUPP(userUPP)
    #define InvokeDataBrowserItemNotificationWithItemUPP(browser, item, message, itemData, userUPP) (*userUPP)(browser, item, message, itemData)
#endif

/// Inline and macro forms of the data browser item notification UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserItemNotificationUPP NewDataBrowserItemNotificationUPP(DataBrowserItemNotificationProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserItemNotificationUPP(DataBrowserItemNotificationUPP) { }
    inline void InvokeDataBrowserItemNotificationUPP(ControlRef browser, DataBrowserItemID item, DataBrowserItemNotification message, DataBrowserItemNotificationUPP userUPP) { (*userUPP)(browser, item, message); }
#else
    #define NewDataBrowserItemNotificationUPP(userRoutine) ((DataBrowserItemNotificationUPP)userRoutine)
    #define DisposeDataBrowserItemNotificationUPP(userUPP)
    #define InvokeDataBrowserItemNotificationUPP(browser, item, message, userUPP) (*userUPP)(browser, item, message)
#endif

/// Inline and macro forms of the data browser add drag item UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserAddDragItemUPP NewDataBrowserAddDragItemUPP(DataBrowserAddDragItemProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserAddDragItemUPP(DataBrowserAddDragItemUPP) { }
    inline Boolean InvokeDataBrowserAddDragItemUPP(ControlRef browser, DragReference theDrag, DataBrowserItemID item, ItemReference *itemRef, DataBrowserAddDragItemUPP userUPP) { return (*userUPP)(browser, theDrag, item, itemRef); }
#else
    #define NewDataBrowserAddDragItemUPP(userRoutine) ((DataBrowserAddDragItemUPP)userRoutine)
    #define DisposeDataBrowserAddDragItemUPP(userUPP)
    #define InvokeDataBrowserAddDragItemUPP(browser, theDrag, item, itemRef, userUPP) (*userUPP)(browser, theDrag, item, itemRef)
#endif

/// Inline and macro forms of the data browser accept drag UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserAcceptDragUPP NewDataBrowserAcceptDragUPP(DataBrowserAcceptDragProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserAcceptDragUPP(DataBrowserAcceptDragUPP) { }
    inline Boolean InvokeDataBrowserAcceptDragUPP(ControlRef browser, DragReference theDrag, DataBrowserItemID item, DataBrowserAcceptDragUPP userUPP) { return (*userUPP)(browser, theDrag, item); }
#else
    #define NewDataBrowserAcceptDragUPP(userRoutine) ((DataBrowserAcceptDragUPP)userRoutine)
    #define DisposeDataBrowserAcceptDragUPP(userUPP)
    #define InvokeDataBrowserAcceptDragUPP(browser, theDrag, item, userUPP) (*userUPP)(browser, theDrag, item)
#endif

/// Inline and macro forms of the data browser receive drag UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserReceiveDragUPP NewDataBrowserReceiveDragUPP(DataBrowserReceiveDragProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserReceiveDragUPP(DataBrowserReceiveDragUPP) { }
    inline Boolean InvokeDataBrowserReceiveDragUPP(ControlRef browser, DragReference theDrag, DataBrowserItemID item, DataBrowserReceiveDragUPP userUPP) { return (*userUPP)(browser, theDrag, item); }
#else
    #define NewDataBrowserReceiveDragUPP(userRoutine) ((DataBrowserReceiveDragUPP)userRoutine)
    #define DisposeDataBrowserReceiveDragUPP(userUPP)
    #define InvokeDataBrowserReceiveDragUPP(browser, theDrag, item, userUPP) (*userUPP)(browser, theDrag, item)
#endif

/// Inline and macro forms of the data browser post process drag UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserPostProcessDragUPP NewDataBrowserPostProcessDragUPP(DataBrowserPostProcessDragProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserPostProcessDragUPP(DataBrowserPostProcessDragUPP) { }
    inline void InvokeDataBrowserPostProcessDragUPP(ControlRef browser, DragReference theDrag, OSStatus trackDragResult, DataBrowserPostProcessDragUPP userUPP) { (*userUPP)(browser, theDrag, trackDragResult); }
#else
    #define NewDataBrowserPostProcessDragUPP(userRoutine) ((DataBrowserPostProcessDragUPP)userRoutine)
    #define DisposeDataBrowserPostProcessDragUPP(userUPP)
    #define InvokeDataBrowserPostProcessDragUPP(browser, theDrag, trackDragResult, userUPP) (*userUPP)(browser, theDrag, trackDragResult)
#endif

/// Inline and macro forms of the data browser get contextual menu UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserGetContextualMenuUPP NewDataBrowserGetContextualMenuUPP(DataBrowserGetContextualMenuProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserGetContextualMenuUPP(DataBrowserGetContextualMenuUPP) { }
    inline void InvokeDataBrowserGetContextualMenuUPP(ControlRef browser, MenuRef *menu, UInt32 *helpType, CFStringRef *helpItemString, AEDesc *selection, DataBrowserGetContextualMenuUPP userUPP) { (*userUPP)(browser, menu, helpType, helpItemString, selection); }
#else
    #define NewDataBrowserGetContextualMenuUPP(userRoutine) ((DataBrowserGetContextualMenuUPP)userRoutine)
    #define DisposeDataBrowserGetContextualMenuUPP(userUPP)
    #define InvokeDataBrowserGetContextualMenuUPP(browser, menu, helpType, helpItemString, selection, userUPP) (*userUPP)(browser, menu, helpType, helpItemString, selection)
#endif

/// Inline and macro forms of the data browser select contextual menu UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserSelectContextualMenuUPP NewDataBrowserSelectContextualMenuUPP(DataBrowserSelectContextualMenuProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserSelectContextualMenuUPP(DataBrowserSelectContextualMenuUPP) { }
    inline void InvokeDataBrowserSelectContextualMenuUPP(ControlRef browser, MenuRef menu, UInt32 selectionType, SInt16 menuID, MenuItemIndex menuItem, DataBrowserSelectContextualMenuUPP userUPP) { (*userUPP)(browser, menu, selectionType, menuID, menuItem); }
#else
    #define NewDataBrowserSelectContextualMenuUPP(userRoutine) ((DataBrowserSelectContextualMenuUPP)userRoutine)
    #define DisposeDataBrowserSelectContextualMenuUPP(userUPP)
    #define InvokeDataBrowserSelectContextualMenuUPP(browser, menu, selectionType, menuID, menuItem, userUPP) (*userUPP)(browser, menu, selectionType, menuID, menuItem)
#endif

/// Inline and macro forms of the data browser item help content UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserItemHelpContentUPP NewDataBrowserItemHelpContentUPP(DataBrowserItemHelpContentProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserItemHelpContentUPP(DataBrowserItemHelpContentUPP) { }
    inline void InvokeDataBrowserItemHelpContentUPP(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, HMContentRequest inRequest, HMContentProvidedType *outContentProvided, HMHelpContentRec *ioHelpContent, DataBrowserItemHelpContentUPP userUPP) { (*userUPP)(browser, item, property, inRequest, outContentProvided, ioHelpContent); }
#else
    #define NewDataBrowserItemHelpContentUPP(userRoutine) ((DataBrowserItemHelpContentUPP)userRoutine)
    #define DisposeDataBrowserItemHelpContentUPP(userUPP)
    #define InvokeDataBrowserItemHelpContentUPP(browser, item, property, inRequest, outContentProvided, ioHelpContent, userUPP) (*userUPP)(browser, item, property, inRequest, outContentProvided, ioHelpContent)
#endif

/// Constants.
enum {
    /// Data browser latest callbacks.
    kDataBrowserLatestCallbacks = 0
};

/// The layout of a data browser callbacks.
struct DataBrowserCallbacks {
    /// Version.
    UInt32 version;
    union {
        struct {
            /// Item data callback.
            DataBrowserItemDataUPP itemDataCallback;
            /// Item compare callback.
            DataBrowserItemCompareUPP itemCompareCallback;
            /// Item notification callback.
            DataBrowserItemNotificationUPP itemNotificationCallback;
            /// Add drag item callback.
            DataBrowserAddDragItemUPP addDragItemCallback;
            /// Accept drag callback.
            DataBrowserAcceptDragUPP acceptDragCallback;
            /// Receive drag callback.
            DataBrowserReceiveDragUPP receiveDragCallback;
            /// Post process drag callback.
            DataBrowserPostProcessDragUPP postProcessDragCallback;
            /// Item help content callback.
            DataBrowserItemHelpContentUPP itemHelpContentCallback;
            /// Get contextual menu callback.
            DataBrowserGetContextualMenuUPP getContextualMenuCallback;
            /// Select contextual menu callback.
            DataBrowserSelectContextualMenuUPP selectContextualMenuCallback;
        /// V 1.
        } v1;
    /// U.
    } u;
};

/// The data browser callbacks record.
typedef struct DataBrowserCallbacks DataBrowserCallbacks;

/// Constants.
enum {
    /// Event class data browser.
    kEventClassDataBrowser = 'hidb'
};

/// Event param data browser values.
enum {
    /// Event param data browser: item ID.
    kEventParamDataBrowserItemID = 'dbid',
    /// Event param data browser: property ID.
    kEventParamDataBrowserPropertyID = 'dbpd',
    /// Event param data browser: item state.
    kEventParamDataBrowserItemState = 'dbis'
};

/// Constants.
enum {
    /// Event data browser draw custom item.
    kEventDataBrowserDrawCustomItem = 1
};

/// The data browser drag flags type.
typedef UInt32 DataBrowserDragFlags;

/// The data browser tracking result type.
typedef SInt16 DataBrowserTrackingResult;

/// Data browser values.
enum {
    /// Data browser: content hit.
    kDataBrowserContentHit = 1,
    /// Data browser: nothing hit.
    kDataBrowserNothingHit = 0,
    /// Data browser: stop tracking.
    kDataBrowserStopTracking = -1
};

/// The callback signature for data browser draw item.
typedef void (*DataBrowserDrawItemProcPtr)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserItemState itemState, const Rect *theRect, SInt16 gdDepth, Boolean colorDevice);

/// The callback signature for data browser edit item.
typedef Boolean (*DataBrowserEditItemProcPtr)(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, CFStringRef theString, Rect *maxEditTextRect, Boolean *shrinkToFit);

/// The callback signature for data browser hit test.
typedef Boolean (*DataBrowserHitTestProcPtr)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, const Rect *mouseRect);

/// The callback signature for data browser tracking.
typedef DataBrowserTrackingResult (*DataBrowserTrackingProcPtr)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, Point startPt, EventModifiers modifiers);

/// The callback signature for data browser item drag rgn.
typedef void (*DataBrowserItemDragRgnProcPtr)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, RgnHandle dragRgn);

/// The callback signature for data browser item accept drag.
typedef DataBrowserDragFlags (*DataBrowserItemAcceptDragProcPtr)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, DragReference theDrag);

/// The callback signature for data browser item receive drag.
typedef Boolean (*DataBrowserItemReceiveDragProcPtr)(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, DataBrowserDragFlags dragFlags, DragReference theDrag);

/// A universal procedure pointer to a data browser draw item callback.
typedef DataBrowserDrawItemProcPtr DataBrowserDrawItemUPP;

/// A universal procedure pointer to a data browser edit item callback.
typedef DataBrowserEditItemProcPtr DataBrowserEditItemUPP;

/// A universal procedure pointer to a data browser hit test callback.
typedef DataBrowserHitTestProcPtr DataBrowserHitTestUPP;

/// A universal procedure pointer to a data browser tracking callback.
typedef DataBrowserTrackingProcPtr DataBrowserTrackingUPP;

/// A universal procedure pointer to a data browser item drag rgn callback.
typedef DataBrowserItemDragRgnProcPtr DataBrowserItemDragRgnUPP;

/// A universal procedure pointer to a data browser item accept drag callback.
typedef DataBrowserItemAcceptDragProcPtr DataBrowserItemAcceptDragUPP;

/// A universal procedure pointer to a data browser item receive drag callback.
typedef DataBrowserItemReceiveDragProcPtr DataBrowserItemReceiveDragUPP;

/// Wraps a procedure as a data browser draw item UPP.
extern DataBrowserDrawItemUPP NewDataBrowserDrawItemUPP(DataBrowserDrawItemProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Wraps a procedure as a data browser edit item UPP.
extern DataBrowserEditItemUPP NewDataBrowserEditItemUPP(DataBrowserEditItemProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Wraps a procedure as a data browser hit test UPP.
extern DataBrowserHitTestUPP NewDataBrowserHitTestUPP(DataBrowserHitTestProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Wraps a procedure as a data browser tracking UPP.
extern DataBrowserTrackingUPP NewDataBrowserTrackingUPP(DataBrowserTrackingProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Wraps a procedure as a data browser item drag rgn UPP.
extern DataBrowserItemDragRgnUPP NewDataBrowserItemDragRgnUPP(DataBrowserItemDragRgnProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Wraps a procedure as a data browser item accept drag UPP.
extern DataBrowserItemAcceptDragUPP NewDataBrowserItemAcceptDragUPP(DataBrowserItemAcceptDragProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Wraps a procedure as a data browser item receive drag UPP.
extern DataBrowserItemReceiveDragUPP NewDataBrowserItemReceiveDragUPP(DataBrowserItemReceiveDragProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Releases a data browser draw item UPP.
extern void DisposeDataBrowserDrawItemUPP(DataBrowserDrawItemUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Releases a data browser edit item UPP.
extern void DisposeDataBrowserEditItemUPP(DataBrowserEditItemUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Releases a data browser hit test UPP.
extern void DisposeDataBrowserHitTestUPP(DataBrowserHitTestUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Releases a data browser tracking UPP.
extern void DisposeDataBrowserTrackingUPP(DataBrowserTrackingUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Releases a data browser item drag rgn UPP.
extern void DisposeDataBrowserItemDragRgnUPP(DataBrowserItemDragRgnUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Releases a data browser item accept drag UPP.
extern void DisposeDataBrowserItemAcceptDragUPP(DataBrowserItemAcceptDragUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Releases a data browser item receive drag UPP.
extern void DisposeDataBrowserItemReceiveDragUPP(DataBrowserItemReceiveDragUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Calls the procedure that a data browser draw item UPP wraps.
extern void InvokeDataBrowserDrawItemUPP(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserItemState itemState, const Rect *theRect, SInt16 gdDepth, Boolean colorDevice, DataBrowserDrawItemUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Calls the procedure that a data browser edit item UPP wraps.
extern Boolean InvokeDataBrowserEditItemUPP(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, CFStringRef theString, Rect *maxEditTextRect, Boolean *shrinkToFit, DataBrowserEditItemUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Calls the procedure that a data browser hit test UPP wraps.
extern Boolean InvokeDataBrowserHitTestUPP(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, const Rect *mouseRect, DataBrowserHitTestUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Calls the procedure that a data browser tracking UPP wraps.
extern DataBrowserTrackingResult InvokeDataBrowserTrackingUPP(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, Point startPt, EventModifiers modifiers, DataBrowserTrackingUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Calls the procedure that a data browser item drag rgn UPP wraps.
extern void InvokeDataBrowserItemDragRgnUPP(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, RgnHandle dragRgn, DataBrowserItemDragRgnUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Calls the procedure that a data browser item accept drag UPP wraps.
extern DataBrowserDragFlags InvokeDataBrowserItemAcceptDragUPP(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, DragReference theDrag, DataBrowserItemAcceptDragUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Calls the procedure that a data browser item receive drag UPP wraps.
extern Boolean InvokeDataBrowserItemReceiveDragUPP(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, DataBrowserDragFlags dragFlags, DragReference theDrag, DataBrowserItemReceiveDragUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_1_AND_LATER;

/// Inline and macro forms of the data browser draw item UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserDrawItemUPP NewDataBrowserDrawItemUPP(DataBrowserDrawItemProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserDrawItemUPP(DataBrowserDrawItemUPP) { }
    inline void InvokeDataBrowserDrawItemUPP(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserItemState itemState, const Rect *theRect, SInt16 gdDepth, Boolean colorDevice, DataBrowserDrawItemUPP userUPP) { (*userUPP)(browser, item, property, itemState, theRect, gdDepth, colorDevice); }
#else
    #define NewDataBrowserDrawItemUPP(userRoutine) ((DataBrowserDrawItemUPP)userRoutine)
    #define DisposeDataBrowserDrawItemUPP(userUPP)
    #define InvokeDataBrowserDrawItemUPP(browser, item, property, itemState, theRect, gdDepth, colorDevice, userUPP) (*userUPP)(browser, item, property, itemState, theRect, gdDepth, colorDevice)
#endif

/// Inline and macro forms of the data browser edit item UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserEditItemUPP NewDataBrowserEditItemUPP(DataBrowserEditItemProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserEditItemUPP(DataBrowserEditItemUPP) { }
    inline Boolean InvokeDataBrowserEditItemUPP(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, CFStringRef theString, Rect *maxEditTextRect, Boolean *shrinkToFit, DataBrowserEditItemUPP userUPP) { return (*userUPP)(browser, item, property, theString, maxEditTextRect, shrinkToFit); }
#else
    #define NewDataBrowserEditItemUPP(userRoutine) ((DataBrowserEditItemUPP)userRoutine)
    #define DisposeDataBrowserEditItemUPP(userUPP)
    #define InvokeDataBrowserEditItemUPP(browser, item, property, theString, maxEditTextRect, shrinkToFit, userUPP) (*userUPP)(browser, item, property, theString, maxEditTextRect, shrinkToFit)
#endif

/// Inline and macro forms of the data browser hit test UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserHitTestUPP NewDataBrowserHitTestUPP(DataBrowserHitTestProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserHitTestUPP(DataBrowserHitTestUPP) { }
    inline Boolean InvokeDataBrowserHitTestUPP(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, const Rect *mouseRect, DataBrowserHitTestUPP userUPP) { return (*userUPP)(browser, itemID, property, theRect, mouseRect); }
#else
    #define NewDataBrowserHitTestUPP(userRoutine) ((DataBrowserHitTestUPP)userRoutine)
    #define DisposeDataBrowserHitTestUPP(userUPP)
    #define InvokeDataBrowserHitTestUPP(browser, itemID, property, theRect, mouseRect, userUPP) (*userUPP)(browser, itemID, property, theRect, mouseRect)
#endif

/// Inline and macro forms of the data browser tracking UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserTrackingUPP NewDataBrowserTrackingUPP(DataBrowserTrackingProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserTrackingUPP(DataBrowserTrackingUPP) { }
    inline DataBrowserTrackingResult InvokeDataBrowserTrackingUPP(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, Point startPt, EventModifiers modifiers, DataBrowserTrackingUPP userUPP) { return (*userUPP)(browser, itemID, property, theRect, startPt, modifiers); }
#else
    #define NewDataBrowserTrackingUPP(userRoutine) ((DataBrowserTrackingUPP)userRoutine)
    #define DisposeDataBrowserTrackingUPP(userUPP)
    #define InvokeDataBrowserTrackingUPP(browser, itemID, property, theRect, startPt, modifiers, userUPP) (*userUPP)(browser, itemID, property, theRect, startPt, modifiers)
#endif

/// Inline and macro forms of the data browser item drag rgn UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserItemDragRgnUPP NewDataBrowserItemDragRgnUPP(DataBrowserItemDragRgnProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserItemDragRgnUPP(DataBrowserItemDragRgnUPP) { }
    inline void InvokeDataBrowserItemDragRgnUPP(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, RgnHandle dragRgn, DataBrowserItemDragRgnUPP userUPP) { (*userUPP)(browser, itemID, property, theRect, dragRgn); }
#else
    #define NewDataBrowserItemDragRgnUPP(userRoutine) ((DataBrowserItemDragRgnUPP)userRoutine)
    #define DisposeDataBrowserItemDragRgnUPP(userUPP)
    #define InvokeDataBrowserItemDragRgnUPP(browser, itemID, property, theRect, dragRgn, userUPP) (*userUPP)(browser, itemID, property, theRect, dragRgn)
#endif

/// Inline and macro forms of the data browser item accept drag UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserItemAcceptDragUPP NewDataBrowserItemAcceptDragUPP(DataBrowserItemAcceptDragProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserItemAcceptDragUPP(DataBrowserItemAcceptDragUPP) { }
    inline DataBrowserDragFlags InvokeDataBrowserItemAcceptDragUPP(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, const Rect *theRect, DragReference theDrag, DataBrowserItemAcceptDragUPP userUPP) { return (*userUPP)(browser, itemID, property, theRect, theDrag); }
#else
    #define NewDataBrowserItemAcceptDragUPP(userRoutine) ((DataBrowserItemAcceptDragUPP)userRoutine)
    #define DisposeDataBrowserItemAcceptDragUPP(userUPP)
    #define InvokeDataBrowserItemAcceptDragUPP(browser, itemID, property, theRect, theDrag, userUPP) (*userUPP)(browser, itemID, property, theRect, theDrag)
#endif

/// Inline and macro forms of the data browser item receive drag UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline DataBrowserItemReceiveDragUPP NewDataBrowserItemReceiveDragUPP(DataBrowserItemReceiveDragProcPtr userRoutine) { return userRoutine; }
    inline void DisposeDataBrowserItemReceiveDragUPP(DataBrowserItemReceiveDragUPP) { }
    inline Boolean InvokeDataBrowserItemReceiveDragUPP(ControlRef browser, DataBrowserItemID itemID, DataBrowserPropertyID property, DataBrowserDragFlags dragFlags, DragReference theDrag, DataBrowserItemReceiveDragUPP userUPP) { return (*userUPP)(browser, itemID, property, dragFlags, theDrag); }
#else
    #define NewDataBrowserItemReceiveDragUPP(userRoutine) ((DataBrowserItemReceiveDragUPP)userRoutine)
    #define DisposeDataBrowserItemReceiveDragUPP(userUPP)
    #define InvokeDataBrowserItemReceiveDragUPP(browser, itemID, property, dragFlags, theDrag, userUPP) (*userUPP)(browser, itemID, property, dragFlags, theDrag)
#endif

/// Constants.
enum {
    /// Data browser latest custom callbacks.
    kDataBrowserLatestCustomCallbacks = 0
};

/// The layout of a data browser custom callbacks.
struct DataBrowserCustomCallbacks {
    /// Version.
    UInt32 version;
    union {
        struct {
            /// Draw item callback.
            DataBrowserDrawItemUPP drawItemCallback;
            /// Edit text callback.
            DataBrowserEditItemUPP editTextCallback;
            /// Hit test callback.
            DataBrowserHitTestUPP hitTestCallback;
            /// Tracking callback.
            DataBrowserTrackingUPP trackingCallback;
            /// Drag region callback.
            DataBrowserItemDragRgnUPP dragRegionCallback;
            /// Accept drag callback.
            DataBrowserItemAcceptDragUPP acceptDragCallback;
            /// Receive drag callback.
            DataBrowserItemReceiveDragUPP receiveDragCallback;
        /// V 1.
        } v1;
    /// U.
    } u;
};

/// The data browser custom callbacks record.
typedef struct DataBrowserCustomCallbacks DataBrowserCustomCallbacks;

/// The data browser table view hilite style type.
typedef UInt32 DataBrowserTableViewHiliteStyle;

/// Data browser table view values.
enum {
    /// Data browser table view: minimal hilite.
    kDataBrowserTableViewMinimalHilite = 0,
    /// Data browser table view: fill hilite.
    kDataBrowserTableViewFillHilite = 1
};

/// The data browser table view property flags type.
typedef UInt32 DataBrowserTableViewPropertyFlags;

/// Constants.
enum {
    /// Data browser table view selection column.
    kDataBrowserTableViewSelectionColumn = 1 << kDataBrowserViewSpecificFlagsOffset
};

/// The data browser table view row index type.
typedef unsigned long DataBrowserTableViewRowIndex;

/// The data browser table view column index type.
typedef unsigned long DataBrowserTableViewColumnIndex;

/// The data browser table view column ID type.
typedef DataBrowserPropertyID DataBrowserTableViewColumnID;

/// The data browser table view column desc type.
typedef DataBrowserPropertyDesc DataBrowserTableViewColumnDesc;

/// Constants.
enum {
    /// Data browser table view last column.
    kDataBrowserTableViewLastColumn = -1
};

/// Data browser list view values.
enum {
    /// Data browser list view: selection column.
    kDataBrowserListViewSelectionColumn = kDataBrowserTableViewSelectionColumn,
    /// Data browser list view: movable column.
    kDataBrowserListViewMovableColumn = 1 << (kDataBrowserViewSpecificFlagsOffset + 1),
    /// Data browser list view: sortable column.
    kDataBrowserListViewSortableColumn = 1 << (kDataBrowserViewSpecificFlagsOffset + 2),
    /// Data browser list view: type select column.
    kDataBrowserListViewTypeSelectColumn = 1 << (kDataBrowserViewSpecificFlagsOffset + 3),
    /// Data browser list view: no gap for icon in header button.
    kDataBrowserListViewNoGapForIconInHeaderButton = 1 << (kDataBrowserViewSpecificFlagsOffset + 4),
    /// Data browser list view: default column flags.
    kDataBrowserListViewDefaultColumnFlags = kDataBrowserListViewMovableColumn + kDataBrowserListViewSortableColumn
};

/// The data browser list view property flags type.
typedef DataBrowserPropertyFlags DataBrowserListViewPropertyFlags;

/// Constants.
enum {
    /// Data browser list view latest header desc.
    kDataBrowserListViewLatestHeaderDesc = 0
};

/// The layout of a data browser list view header desc.
struct DataBrowserListViewHeaderDesc {
    /// Version.
    UInt32 version;
    /// Minimum width.
    UInt16 minimumWidth;
    /// Maximum width.
    UInt16 maximumWidth;
    /// Title offset.
    SInt16 titleOffset;
    /// Title string.
    CFStringRef titleString;
    /// Initial order.
    DataBrowserSortOrder initialOrder;
    /// Btn font style.
    ControlFontStyleRec btnFontStyle;
    /// Btn content info.
    ControlButtonContentInfo btnContentInfo;
};

/// The data browser list view header desc record.
typedef struct DataBrowserListViewHeaderDesc DataBrowserListViewHeaderDesc;

/// The layout of a data browser list view column desc.
struct DataBrowserListViewColumnDesc {
    /// Property desc.
    DataBrowserTableViewColumnDesc propertyDesc;
    /// Header btn desc.
    DataBrowserListViewHeaderDesc headerBtnDesc;
};

/// The data browser list view column desc record.
typedef struct DataBrowserListViewColumnDesc DataBrowserListViewColumnDesc;

/// Constants.
enum {
    /// Data browser list view append column.
    kDataBrowserListViewAppendColumn = kDataBrowserTableViewLastColumn
};

/// The layout of a data browser accessibility item info v 0.
struct DataBrowserAccessibilityItemInfoV0 {
    /// Container.
    DataBrowserItemID container;
    /// Item.
    DataBrowserItemID item;
    /// Column property.
    DataBrowserPropertyID columnProperty;
    /// Property part.
    DataBrowserPropertyPart propertyPart;
};

/// The data browser accessibility item info v 0 record.
typedef struct DataBrowserAccessibilityItemInfoV0 DataBrowserAccessibilityItemInfoV0;

/// The layout of a data browser accessibility item info v 1.
struct DataBrowserAccessibilityItemInfoV1 {
    /// Container.
    DataBrowserItemID container;
    /// Item.
    DataBrowserItemID item;
    /// Column property.
    DataBrowserPropertyID columnProperty;
    /// Property part.
    DataBrowserPropertyPart propertyPart;
    /// Row index.
    DataBrowserTableViewRowIndex rowIndex;
    /// Column index.
    DataBrowserTableViewColumnIndex columnIndex;
};

/// The data browser accessibility item info v 1 record.
typedef struct DataBrowserAccessibilityItemInfoV1 DataBrowserAccessibilityItemInfoV1;

/// The layout of a data browser accessibility item info.
struct DataBrowserAccessibilityItemInfo {
    /// Version.
    UInt32 version;
    union {
        /// V 0.
        DataBrowserAccessibilityItemInfoV0 v0;
        /// V 1.
        DataBrowserAccessibilityItemInfoV1 v1;
    /// U.
    } u;
};

/// The data browser accessibility item info record.
typedef struct DataBrowserAccessibilityItemInfo DataBrowserAccessibilityItemInfo;

#pragma pack(pop)

#if !__LP64__

/// Describes the part of a data browser that an element stands for, as the version of the record asked for.
/// paramErr for an element that isn't of this browser, errDataBrowserItemNotFound for one that is no item of it.
extern OSStatus AXUIElementGetDataBrowserItemInfo(AXUIElementRef inElement, ControlRef inDataBrowser, UInt32 inDesiredInfoVersion,
                                                  DataBrowserAccessibilityItemInfo *outInfo);

/// A new element for the part of a data browser that a record describes, which the caller releases; NULL
/// without a browser or a record.
extern AXUIElementRef AXUIElementCreateWithDataBrowserAndItemInfo(ControlRef inDataBrowser, const DataBrowserAccessibilityItemInfo *inInfo);

/// Makes a data browser, a list or a column view, in a window.
extern OSStatus CreateDataBrowserControl(WindowRef window, const Rect *boundsRect, DataBrowserViewStyle style, ControlRef *outControl);

/// Whether a data browser is a list or a column view.
extern OSStatus GetDataBrowserViewStyle(ControlRef browser, DataBrowserViewStyle *style);

/// Makes a data browser a list or a column view. A list then needs its columns.
extern OSStatus SetDataBrowserViewStyle(ControlRef browser, DataBrowserViewStyle style);

/// Sets and clears a data browser's attributes.
extern OSStatus DataBrowserChangeAttributes(ControlRef inDataBrowser, OptionBits inAttributesToSet, OptionBits inAttributesToClear);

/// A data browser's attributes.
extern OSStatus DataBrowserGetAttributes(ControlRef inDataBrowser, OptionBits *outAttributes);

/// Sets one of the spaces in a data browser's cells, or brings back the usual one.
extern OSStatus DataBrowserSetMetric(ControlRef inDataBrowser, DataBrowserMetric inMetric, Boolean inUseDefaultValue, CGFloat inValue);

/// One of the spaces in a data browser's cells, and whether it is the usual one.
extern OSStatus DataBrowserGetMetric(ControlRef inDataBrowser, DataBrowserMetric inMetric, Boolean *outUsingDefaultValue, CGFloat *outValue);

/// Adds items to a container, which opens. Without an array the container gets that many items, numbered from 1, for those it had.
extern OSStatus AddDataBrowserItems(ControlRef browser, DataBrowserItemID container, ItemCount numItems, const DataBrowserItemID *items, DataBrowserPropertyID preSortProperty);

/// Removes items from a container; all of them without an array.
extern OSStatus RemoveDataBrowserItems(ControlRef browser, DataBrowserItemID container, ItemCount numItems, const DataBrowserItemID *items, DataBrowserPropertyID preSortProperty);

/// Has a data browser ask again about items that changed.
extern OSStatus UpdateDataBrowserItems(ControlRef browser, DataBrowserItemID container, ItemCount numItems, const DataBrowserItemID *items, DataBrowserPropertyID preSortProperty, DataBrowserPropertyID propertyID);

/// Whether the text being edited can take an editing command now.
extern Boolean EnableDataBrowserEditCommand(ControlRef browser, DataBrowserEditCommand command);

/// Does an editing command to the text being edited.
extern OSStatus ExecuteDataBrowserEditCommand(ControlRef browser, DataBrowserEditCommand command);

/// The first and the last selected items.
extern OSStatus GetDataBrowserSelectionAnchor(ControlRef browser, DataBrowserItemID *first, DataBrowserItemID *last);

/// Moves the selection, or makes it larger, as an arrow key does.
extern OSStatus MoveDataBrowserSelectionAnchor(ControlRef browser, DataBrowserSelectionAnchorDirection direction, Boolean extendSelection);

/// Opens a container. The program is told, to add its items.
extern OSStatus OpenDataBrowserContainer(ControlRef browser, DataBrowserItemID container);

/// Closes a container, whose items are removed.
extern OSStatus CloseDataBrowserContainer(ControlRef browser, DataBrowserItemID container);

/// Puts a container's items in order, and those inside them if asked.
extern OSStatus SortDataBrowserContainer(ControlRef browser, DataBrowserItemID container, Boolean sortChildren);

/// Puts the items in a state, in a container or also inside its items, in a handle.
extern OSStatus GetDataBrowserItems(ControlRef browser, DataBrowserItemID container, Boolean recurse, DataBrowserItemState state, Handle items);

/// How many items GetDataBrowserItems would find.
extern OSStatus GetDataBrowserItemCount(ControlRef browser, DataBrowserItemID container, Boolean recurse, DataBrowserItemState state, ItemCount *numItems);

/// Calls a procedure for each item GetDataBrowserItems would find.
extern OSStatus ForEachDataBrowserItem(ControlRef browser, DataBrowserItemID container, Boolean recurse, DataBrowserItemState state, DataBrowserItemUPP callback, void *clientData);

/// Whether an item is selected.
extern Boolean IsDataBrowserItemSelected(ControlRef browser, DataBrowserItemID item);

/// Whether an item is selected, and whether it is open.
extern OSStatus GetDataBrowserItemState(ControlRef browser, DataBrowserItemID item, DataBrowserItemState *state);

/// Scrolls to an item, and selects it unless told not to.
extern OSStatus RevealDataBrowserItem(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID propertyID, DataBrowserRevealOptions options);

/// Selects items, with those selected or for them, or deselects them.
extern OSStatus SetDataBrowserSelectedItems(ControlRef browser, ItemCount numItems, const DataBrowserItemID *items, DataBrowserSetOption operation);

/// Brings back the columns' order, widths and sorting that GetDataBrowserUserState gave.
extern OSStatus SetDataBrowserUserState(ControlRef browser, CFDictionaryRef stateInfo);

/// How the user arranged the columns, for a program to keep. The caller releases it.
extern OSStatus GetDataBrowserUserState(ControlRef browser, CFDictionaryRef *stateInfo);

/// Whether the items can be active; if not, all are dimmed.
extern OSStatus SetDataBrowserActiveItems(ControlRef browser, Boolean active);

/// Whether the items can be active.
extern OSStatus GetDataBrowserActiveItems(ControlRef browser, Boolean *active);

/// Moves the ends of the scroll bars in, to leave room beside them.
extern OSStatus SetDataBrowserScrollBarInset(ControlRef browser, Rect *insetRect);

/// How far in the ends of the scroll bars are.
extern OSStatus GetDataBrowserScrollBarInset(ControlRef browser, Rect *insetRect);

/// Shows a container's items, or for an item that isn't one, the items it is among.
extern OSStatus SetDataBrowserTarget(ControlRef browser, DataBrowserItemID target);

/// The container whose items are shown.
extern OSStatus GetDataBrowserTarget(ControlRef browser, DataBrowserItemID *target);

/// Which way the items are in order, by the property that sorts.
extern OSStatus SetDataBrowserSortOrder(ControlRef browser, DataBrowserSortOrder order);

/// Which way the items are in order.
extern OSStatus GetDataBrowserSortOrder(ControlRef browser, DataBrowserSortOrder *order);

/// Scrolls a data browser, in pixels from the top and the left.
extern OSStatus SetDataBrowserScrollPosition(ControlRef browser, UInt32 top, UInt32 left);

/// How far a data browser is scrolled.
extern OSStatus GetDataBrowserScrollPosition(ControlRef browser, UInt32 *top, UInt32 *left);

/// Which scroll bars a data browser has.
extern OSStatus SetDataBrowserHasScrollBars(ControlRef browser, Boolean horiz, Boolean vert);

/// Which scroll bars a data browser has.
extern OSStatus GetDataBrowserHasScrollBars(ControlRef browser, Boolean *horiz, Boolean *vert);

/// Puts the items in order of a property, a list's column.
extern OSStatus SetDataBrowserSortProperty(ControlRef browser, DataBrowserPropertyID property);

/// The property the items are in order of.
extern OSStatus GetDataBrowserSortProperty(ControlRef browser, DataBrowserPropertyID *property);

/// How clicks and keys select items.
extern OSStatus SetDataBrowserSelectionFlags(ControlRef browser, DataBrowserSelectionFlags selectionFlags);

/// How clicks and keys select items.
extern OSStatus GetDataBrowserSelectionFlags(ControlRef browser, DataBrowserSelectionFlags *selectionFlags);

/// Sets the flags of a column's property.
extern OSStatus SetDataBrowserPropertyFlags(ControlRef browser, DataBrowserPropertyID property, DataBrowserPropertyFlags flags);

/// The flags of a column's property.
extern OSStatus GetDataBrowserPropertyFlags(ControlRef browser, DataBrowserPropertyID property, DataBrowserPropertyFlags *flags);

/// Changes the text being edited.
extern OSStatus SetDataBrowserEditText(ControlRef browser, CFStringRef text);

/// The text being edited. The caller releases it.
extern OSStatus CopyDataBrowserEditText(ControlRef browser, CFStringRef *text);

/// Puts the text being edited in a mutable string.
extern OSStatus GetDataBrowserEditText(ControlRef browser, CFMutableStringRef text);

/// Starts editing an item's text, or with no item ends the editing.
extern OSStatus SetDataBrowserEditItem(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property);

/// The item and the property whose text is being edited.
extern OSStatus GetDataBrowserEditItem(ControlRef browser, DataBrowserItemID *item, DataBrowserPropertyID *property);

/// Where a part of an item is, if it is in sight.
extern OSStatus GetDataBrowserItemPartBounds(ControlRef browser, DataBrowserItemID item, DataBrowserPropertyID property, DataBrowserPropertyPart part, Rect *bounds);

/// Answers with an icon.
extern OSStatus SetDataBrowserItemDataIcon(DataBrowserItemDataRef itemData, IconRef theData);

/// The icon that was set.
extern OSStatus GetDataBrowserItemDataIcon(DataBrowserItemDataRef itemData, IconRef *theData);

/// Answers with a text.
extern OSStatus SetDataBrowserItemDataText(DataBrowserItemDataRef itemData, CFStringRef theData);

/// The text that was set. The caller releases it.
extern OSStatus GetDataBrowserItemDataText(DataBrowserItemDataRef itemData, CFStringRef *theData);

/// Answers with a value.
extern OSStatus SetDataBrowserItemDataValue(DataBrowserItemDataRef itemData, SInt32 theData);

/// The value that was set.
extern OSStatus GetDataBrowserItemDataValue(DataBrowserItemDataRef itemData, SInt32 *theData);

/// Answers with a smallest value.
extern OSStatus SetDataBrowserItemDataMinimum(DataBrowserItemDataRef itemData, SInt32 theData);

/// The smallest value that was set.
extern OSStatus GetDataBrowserItemDataMinimum(DataBrowserItemDataRef itemData, SInt32 *theData);

/// Answers with a largest value.
extern OSStatus SetDataBrowserItemDataMaximum(DataBrowserItemDataRef itemData, SInt32 theData);

/// The largest value that was set.
extern OSStatus GetDataBrowserItemDataMaximum(DataBrowserItemDataRef itemData, SInt32 *theData);

/// Answers with an answer of yes or no.
extern OSStatus SetDataBrowserItemDataBooleanValue(DataBrowserItemDataRef itemData, Boolean theData);

/// The answer of yes or no that was set.
extern OSStatus GetDataBrowserItemDataBooleanValue(DataBrowserItemDataRef itemData, Boolean *theData);

/// Answers with a menu.
extern OSStatus SetDataBrowserItemDataMenuRef(DataBrowserItemDataRef itemData, MenuRef theData);

/// The menu that was set. The caller releases it.
extern OSStatus GetDataBrowserItemDataMenuRef(DataBrowserItemDataRef itemData, MenuRef *theData);

/// Answers with a color.
extern OSStatus SetDataBrowserItemDataRGBColor(DataBrowserItemDataRef itemData, const RGBColor *theData);

/// The color that was set.
extern OSStatus GetDataBrowserItemDataRGBColor(DataBrowserItemDataRef itemData, RGBColor *theData);

/// Answers with a drawing state.
extern OSStatus SetDataBrowserItemDataDrawState(DataBrowserItemDataRef itemData, ThemeDrawState theData);

/// The drawing state that was set.
extern OSStatus GetDataBrowserItemDataDrawState(DataBrowserItemDataRef itemData, ThemeDrawState *theData);

/// Answers with a button value.
extern OSStatus SetDataBrowserItemDataButtonValue(DataBrowserItemDataRef itemData, ThemeButtonValue theData);

/// The button value that was set.
extern OSStatus GetDataBrowserItemDataButtonValue(DataBrowserItemDataRef itemData, ThemeButtonValue *theData);

/// Answers with an icon's transform.
extern OSStatus SetDataBrowserItemDataIconTransform(DataBrowserItemDataRef itemData, IconTransformType theData);

/// The icon's transform that was set.
extern OSStatus GetDataBrowserItemDataIconTransform(DataBrowserItemDataRef itemData, IconTransformType *theData);

/// Answers with a date, in seconds since 1904.
extern OSStatus SetDataBrowserItemDataDateTime(DataBrowserItemDataRef itemData, SInt32 theData);

/// The date, in seconds since 1904 that was set.
extern OSStatus GetDataBrowserItemDataDateTime(DataBrowserItemDataRef itemData, SInt32 *theData);

/// Answers with a date, in seconds since 1904 as 64 bits.
extern OSStatus SetDataBrowserItemDataLongDateTime(DataBrowserItemDataRef itemData, const LongDateTime *theData);

/// The date, in seconds since 1904 as 64 bits that was set.
extern OSStatus GetDataBrowserItemDataLongDateTime(DataBrowserItemDataRef itemData, LongDateTime *theData);

/// Answers with an item.
extern OSStatus SetDataBrowserItemDataItemID(DataBrowserItemDataRef itemData, DataBrowserItemID theData);

/// The item that was set.
extern OSStatus GetDataBrowserItemDataItemID(DataBrowserItemDataRef itemData, DataBrowserItemID *theData);

/// The property the callback was asked about.
extern OSStatus GetDataBrowserItemDataProperty(DataBrowserItemDataRef itemData, DataBrowserPropertyID *theData);

/// Clears a record of callbacks of the version it says it has.
extern OSStatus InitDataBrowserCallbacks(DataBrowserCallbacks *callbacks);

/// The program's callbacks.
extern OSStatus GetDataBrowserCallbacks(ControlRef browser, DataBrowserCallbacks *callbacks);

/// Gives a data browser the program's callbacks.
extern OSStatus SetDataBrowserCallbacks(ControlRef browser, const DataBrowserCallbacks *callbacks);

/// Clears a record of custom callbacks of the version it says it has.
extern OSStatus InitDataBrowserCustomCallbacks(DataBrowserCustomCallbacks *callbacks);

/// The program's callbacks for columns it draws itself.
extern OSStatus GetDataBrowserCustomCallbacks(ControlRef browser, DataBrowserCustomCallbacks *callbacks);

/// Gives a data browser the callbacks for columns the program draws itself.
extern OSStatus SetDataBrowserCustomCallbacks(ControlRef browser, const DataBrowserCustomCallbacks *callbacks);

/// Removes a list's column.
extern OSStatus RemoveDataBrowserTableViewColumn(ControlRef browser, DataBrowserTableViewColumnID column);

/// How many columns a list has.
extern OSStatus GetDataBrowserTableViewColumnCount(ControlRef browser, UInt32 *numColumns);

/// How selected items are highlighted.
extern OSStatus SetDataBrowserTableViewHiliteStyle(ControlRef browser, DataBrowserTableViewHiliteStyle hiliteStyle);

/// How selected items are highlighted.
extern OSStatus GetDataBrowserTableViewHiliteStyle(ControlRef browser, DataBrowserTableViewHiliteStyle *hiliteStyle);

/// The height of the rows that have none of their own.
extern OSStatus SetDataBrowserTableViewRowHeight(ControlRef browser, UInt16 height);

/// The height of the rows that have none of their own.
extern OSStatus GetDataBrowserTableViewRowHeight(ControlRef browser, UInt16 *height);

/// The width of the columns that have none of their own.
extern OSStatus SetDataBrowserTableViewColumnWidth(ControlRef browser, UInt16 width);

/// The width of the columns that have none of their own.
extern OSStatus GetDataBrowserTableViewColumnWidth(ControlRef browser, UInt16 *width);

/// The height of an item's row, which counts if rows can differ.
extern OSStatus SetDataBrowserTableViewItemRowHeight(ControlRef browser, DataBrowserItemID item, UInt16 height);

/// The height of an item's row.
extern OSStatus GetDataBrowserTableViewItemRowHeight(ControlRef browser, DataBrowserItemID item, UInt16 *height);

/// The width of a column, which counts if columns can differ.
extern OSStatus SetDataBrowserTableViewNamedColumnWidth(ControlRef browser, DataBrowserTableViewColumnID column, UInt16 width);

/// The width of a column.
extern OSStatus GetDataBrowserTableViewNamedColumnWidth(ControlRef browser, DataBrowserTableViewColumnID column, UInt16 *width);

/// Whether columns can differ in width, and rows in height.
extern OSStatus SetDataBrowserTableViewGeometry(ControlRef browser, Boolean variableWidthColumns, Boolean variableHeightRows);

/// Whether columns can differ in width, and rows in height.
extern OSStatus GetDataBrowserTableViewGeometry(ControlRef browser, Boolean *variableWidthColumns, Boolean *variableHeightRows);

/// The item in a row, numbered from 0.
extern OSStatus GetDataBrowserTableViewItemID(ControlRef browser, DataBrowserTableViewRowIndex row, DataBrowserItemID *item);

/// Moves an item to a row.
extern OSStatus SetDataBrowserTableViewItemRow(ControlRef browser, DataBrowserItemID item, DataBrowserTableViewRowIndex row);

/// The row an item is in, numbered from 0.
extern OSStatus GetDataBrowserTableViewItemRow(ControlRef browser, DataBrowserItemID item, DataBrowserTableViewRowIndex *row);

/// Moves a column to a place, numbered from 0.
extern OSStatus SetDataBrowserTableViewColumnPosition(ControlRef browser, DataBrowserTableViewColumnID column, DataBrowserTableViewColumnIndex position);

/// The place of a column, numbered from 0.
extern OSStatus GetDataBrowserTableViewColumnPosition(ControlRef browser, DataBrowserTableViewColumnID column, DataBrowserTableViewColumnIndex *position);

/// The property of the column in a place.
extern OSStatus GetDataBrowserTableViewColumnProperty(ControlRef browser, DataBrowserTableViewColumnIndex column, DataBrowserTableViewColumnID *property);

/// Fits a list's columns in its width, if it has no horizontal scroll bar.
extern OSStatus AutoSizeDataBrowserListViewColumns(ControlRef browser);

/// Adds a column to a list at a place, or last.
extern OSStatus AddDataBrowserListViewColumn(ControlRef browser, DataBrowserListViewColumnDesc *columnDesc, DataBrowserTableViewColumnIndex position);

/// What the header of a column has. The caller releases the title.
extern OSStatus GetDataBrowserListViewHeaderDesc(ControlRef browser, DataBrowserTableViewColumnID column, DataBrowserListViewHeaderDesc *desc);

/// Changes what the header of a column has.
extern OSStatus SetDataBrowserListViewHeaderDesc(ControlRef browser, DataBrowserTableViewColumnID column, DataBrowserListViewHeaderDesc *desc);

/// The height of a list's headers; 0 for none.
extern OSStatus SetDataBrowserListViewHeaderBtnHeight(ControlRef browser, UInt16 height);

/// The height of a list's headers.
extern OSStatus GetDataBrowserListViewHeaderBtnHeight(ControlRef browser, UInt16 *height);

/// Whether a list is white behind its items.
extern OSStatus SetDataBrowserListViewUsePlainBackground(ControlRef browser, Boolean usePlainBackground);

/// Whether a list is white behind its items.
extern OSStatus GetDataBrowserListViewUsePlainBackground(ControlRef browser, Boolean *usePlainBackground);

/// The column with the containers' triangles, and whether an open one grows taller instead of showing rows.
extern OSStatus SetDataBrowserListViewDisclosureColumn(ControlRef browser, DataBrowserTableViewColumnID column, Boolean expandableRows);

/// The column with the containers' triangles.
extern OSStatus GetDataBrowserListViewDisclosureColumn(ControlRef browser, DataBrowserTableViewColumnID *column, Boolean *expandableRows);

/// Puts the containers a column view shows, from the first, in a handle.
extern OSStatus GetDataBrowserColumnViewPath(ControlRef browser, Handle path);

/// How many containers a column view shows.
extern OSStatus GetDataBrowserColumnViewPathLength(ControlRef browser, UInt32 *pathLength);

/// Shows containers, each inside the one before, in a column view.
extern OSStatus SetDataBrowserColumnViewPath(ControlRef browser, UInt32 length, const DataBrowserItemID *path);

/// What a column view's items show: an icon and text is all there is.
extern OSStatus SetDataBrowserColumnViewDisplayType(ControlRef browser, DataBrowserPropertyType propertyType);

/// What a column view's items show.
extern OSStatus GetDataBrowserColumnViewDisplayType(ControlRef browser, DataBrowserPropertyType *propertyType);

#endif

#ifdef __cplusplus
}
#endif

#endif /* __HIDATABROWSER__ */
