/// The Dialog Manager: alerts, modal and modeless dialogs and their items.
#ifndef __DIALOGS__
#define __DIALOGS__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Events.h>
#include <HIToolbox/MacWindows.h>
#include <HIToolbox/TextEdit.h>
#include <HIToolbox/Controls.h>
#include <HIToolbox/CarbonEvents.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// Constants.
enum {
    /// Control dialog item.
    kControlDialogItem = 4,
    /// Button dialog item.
    kButtonDialogItem = kControlDialogItem | 0,
    /// Check box dialog item.
    kCheckBoxDialogItem = kControlDialogItem | 1,
    /// Radio button dialog item.
    kRadioButtonDialogItem = kControlDialogItem | 2,
    /// Resource control dialog item.
    kResourceControlDialogItem = kControlDialogItem | 3,
    /// Static text dialog item.
    kStaticTextDialogItem = 8,
    /// Edit text dialog item.
    kEditTextDialogItem = 16,
    /// Icon dialog item.
    kIconDialogItem = 32,
    /// Picture dialog item.
    kPictureDialogItem = 64,
    /// User dialog item.
    kUserDialogItem = 0,
    /// Help dialog item.
    kHelpDialogItem = 1,
    /// Item disable bit.
    kItemDisableBit = 128
};

/// Constants.
enum {
    /// Ctrl item.
    ctrlItem = 4,
    /// Btn ctrl.
    btnCtrl = 0,
    /// Chk ctrl.
    chkCtrl = 1,
    /// Rad ctrl.
    radCtrl = 2,
    /// Res ctrl.
    resCtrl = 3,
    /// Stat text.
    statText = 8,
    /// Edit text.
    editText = 16,
    /// Icon item.
    iconItem = 32,
    /// Pic item.
    picItem = 64,
    /// User item.
    userItem = 0,
    /// Item disable.
    itemDisable = 128
};

/// Constants.
enum {
    /// Std ok item index.
    kStdOkItemIndex = 1,
    /// Std cancel item index.
    kStdCancelItemIndex = 2,
    /// Ok.
    ok = kStdOkItemIndex,
    /// Cancel.
    cancel = kStdCancelItemIndex
};

/// Constants.
enum {
    /// Stop icon.
    kStopIcon = 0,
    /// Note icon.
    kNoteIcon = 1,
    /// Caution icon.
    kCautionIcon = 2,
    /// Stop icon.
    stopIcon = kStopIcon,
    /// Note icon.
    noteIcon = kNoteIcon,
    /// Caution icon.
    cautionIcon = kCautionIcon
};

/// The DITL method type.
typedef SInt16 DITLMethod;

/// Constants.
enum {
    /// Overlay DITL.
    overlayDITL = 0,
    /// Append DITL right.
    appendDITLRight = 1,
    /// Append DITL bottom.
    appendDITLBottom = 2
};

/// The stage list type.
typedef SInt16 StageList;

/// The dialog ref type.
typedef DialogPtr DialogRef;

/// The layout of a dialog template.
struct DialogTemplate {
    /// Bounds rect.
    Rect boundsRect;
    /// Proc ID.
    SInt16 procID;
    /// Visible.
    Boolean visible;
    /// Filler 1.
    Boolean filler1;
    /// Go away flag.
    Boolean goAwayFlag;
    /// Filler 2.
    Boolean filler2;
    /// Ref con.
    SInt32 refCon;
    /// Items ID.
    SInt16 itemsID;
    /// Title.
    Str255 title;
};

/// The dialog template record.
typedef struct DialogTemplate DialogTemplate;

/// A pointer to a dialog t.
typedef DialogTemplate *DialogTPtr;

/// The dialog t hndl type.
typedef DialogTPtr *DialogTHndl;

/// The layout of an alert template.
struct AlertTemplate {
    /// Bounds rect.
    Rect boundsRect;
    /// Items ID.
    SInt16 itemsID;
    /// Stages.
    StageList stages;
};

/// The alert template record.
typedef struct AlertTemplate AlertTemplate;

/// A pointer to a alert t.
typedef AlertTemplate *AlertTPtr;

/// The alert t hndl type.
typedef AlertTPtr *AlertTHndl;

/// The dialog item index zero based type.
typedef SInt16 DialogItemIndexZeroBased;

/// The dialog item index type.
typedef SInt16 DialogItemIndex;

/// The dialog item type type.
typedef SInt16 DialogItemType;

/// The callback signature for sound.
typedef void (*SoundProcPtr)(SInt16 soundNumber);

/// The callback signature for modal filter.
typedef Boolean (*ModalFilterProcPtr)(DialogRef theDialog, EventRecord *theEvent, DialogItemIndex *itemHit);

/// The callback signature for modal filter YD.
typedef Boolean (*ModalFilterYDProcPtr)(DialogRef theDialog, EventRecord *theEvent, short *itemHit, void *yourDataPtr);

/// The callback signature for user item.
typedef void (*UserItemProcPtr)(DialogRef theDialog, DialogItemIndex itemNo);

/// A universal procedure pointer to a sound callback.
typedef SoundProcPtr SoundUPP;

/// A universal procedure pointer to a modal filter callback.
typedef ModalFilterProcPtr ModalFilterUPP;

/// A universal procedure pointer to a modal filter callback.
typedef ModalFilterYDProcPtr ModalFilterYDUPP;

/// A universal procedure pointer to an user item callback.
typedef UserItemProcPtr UserItemUPP;

/// Wraps a procedure as a modal filter UPP.
extern ModalFilterUPP NewModalFilterUPP(ModalFilterProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as a modal filter YD UPP.
extern ModalFilterYDUPP NewModalFilterYDUPP(ModalFilterYDProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Wraps a procedure as an user item UPP.
extern UserItemUPP NewUserItemUPP(UserItemProcPtr userRoutine) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a modal filter UPP.
extern void DisposeModalFilterUPP(ModalFilterUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases a modal filter YD UPP.
extern void DisposeModalFilterYDUPP(ModalFilterYDUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Releases an user item UPP.
extern void DisposeUserItemUPP(UserItemUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a modal filter UPP wraps.
extern Boolean InvokeModalFilterUPP(DialogRef theDialog, EventRecord *theEvent, DialogItemIndex *itemHit, ModalFilterUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that a modal filter YD UPP wraps.
extern Boolean InvokeModalFilterYDUPP(DialogRef theDialog, EventRecord *theEvent, short *itemHit, void *yourDataPtr, ModalFilterYDUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Calls the procedure that an user item UPP wraps.
extern void InvokeUserItemUPP(DialogRef theDialog, DialogItemIndex itemNo, UserItemUPP userUPP) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Inline and macro forms of the modal filter UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ModalFilterUPP NewModalFilterUPP(ModalFilterProcPtr userRoutine) { return userRoutine; }
    inline void DisposeModalFilterUPP(ModalFilterUPP) { }
    inline Boolean InvokeModalFilterUPP(DialogRef theDialog, EventRecord *theEvent, DialogItemIndex *itemHit, ModalFilterUPP userUPP) { return (*userUPP)(theDialog, theEvent, itemHit); }
#else
    #define NewModalFilterUPP(userRoutine) ((ModalFilterUPP)userRoutine)
    #define DisposeModalFilterUPP(userUPP)
    #define InvokeModalFilterUPP(theDialog, theEvent, itemHit, userUPP) (*userUPP)(theDialog, theEvent, itemHit)
#endif

/// Inline and macro forms of the modal filter YD UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline ModalFilterYDUPP NewModalFilterYDUPP(ModalFilterYDProcPtr userRoutine) { return userRoutine; }
    inline void DisposeModalFilterYDUPP(ModalFilterYDUPP) { }
    inline Boolean InvokeModalFilterYDUPP(DialogRef theDialog, EventRecord *theEvent, short *itemHit, void *yourDataPtr, ModalFilterYDUPP userUPP) { return (*userUPP)(theDialog, theEvent, itemHit, yourDataPtr); }
#else
    #define NewModalFilterYDUPP(userRoutine) ((ModalFilterYDUPP)userRoutine)
    #define DisposeModalFilterYDUPP(userUPP)
    #define InvokeModalFilterYDUPP(theDialog, theEvent, itemHit, yourDataPtr, userUPP) (*userUPP)(theDialog, theEvent, itemHit, yourDataPtr)
#endif

/// Inline and macro forms of the user item UPP routines: a UPP is the procedure itself.
#ifdef __cplusplus
    inline UserItemUPP NewUserItemUPP(UserItemProcPtr userRoutine) { return userRoutine; }
    inline void DisposeUserItemUPP(UserItemUPP) { }
    inline void InvokeUserItemUPP(DialogRef theDialog, DialogItemIndex itemNo, UserItemUPP userUPP) { (*userUPP)(theDialog, itemNo); }
#else
    #define NewUserItemUPP(userRoutine) ((UserItemUPP)userRoutine)
    #define DisposeUserItemUPP(userUPP)
    #define InvokeUserItemUPP(theDialog, itemNo, userUPP) (*userUPP)(theDialog, itemNo)
#endif

/// Alert values.
enum {
    /// Alert: stop alert.
    kAlertStopAlert = 0,
    /// Alert: note alert.
    kAlertNoteAlert = 1,
    /// Alert: caution alert.
    kAlertCautionAlert = 2,
    /// Alert: plain alert.
    kAlertPlainAlert = 3
};

/// The alert type type.
typedef SInt16 AlertType;

/// Alert default values.
enum {
    /// Alert default: OK text.
    kAlertDefaultOKText = -1,
    /// Alert default: cancel text.
    kAlertDefaultCancelText = -1,
    /// Alert default: other text.
    kAlertDefaultOtherText = -1
};

/// Alert std alert values.
enum {
    /// Alert std alert: OK button.
    kAlertStdAlertOKButton = 1,
    /// Alert std alert: cancel button.
    kAlertStdAlertCancelButton = 2,
    /// Alert std alert: other button.
    kAlertStdAlertOtherButton = 3,
    /// Alert std alert: help button.
    kAlertStdAlertHelpButton = 4
};

/// Dialog flags values.
enum {
    /// Dialog flags: use theme background.
    kDialogFlagsUseThemeBackground = (1 << 0),
    /// Dialog flags: use control hierarchy.
    kDialogFlagsUseControlHierarchy = (1 << 1),
    /// Dialog flags: handle movable modal.
    kDialogFlagsHandleMovableModal = (1 << 2),
    /// Dialog flags: use theme controls.
    kDialogFlagsUseThemeControls = (1 << 3),
    /// Dialog flags: use compositing.
    kDialogFlagsUseCompositing = (1 << 8)
};

/// Alert flags values.
enum {
    /// Alert flags: use theme background.
    kAlertFlagsUseThemeBackground = (1 << 0),
    /// Alert flags: use control hierarchy.
    kAlertFlagsUseControlHierarchy = (1 << 1),
    /// Alert flags: alert is movable.
    kAlertFlagsAlertIsMovable = (1 << 2),
    /// Alert flags: use theme controls.
    kAlertFlagsUseThemeControls = (1 << 3),
    /// Alert flags: use compositing.
    kAlertFlagsUseCompositing = (1 << 8)
};

/// Dialog font values.
enum {
    /// Dialog font: no font style.
    kDialogFontNoFontStyle = 0,
    /// Dialog font: use font mask.
    kDialogFontUseFontMask = 0x0001,
    /// Dialog font: use face mask.
    kDialogFontUseFaceMask = 0x0002,
    /// Dialog font: use size mask.
    kDialogFontUseSizeMask = 0x0004,
    /// Dialog font: use fore color mask.
    kDialogFontUseForeColorMask = 0x0008,
    /// Dialog font: use back color mask.
    kDialogFontUseBackColorMask = 0x0010,
    /// Dialog font: use mode mask.
    kDialogFontUseModeMask = 0x0020,
    /// Dialog font: use just mask.
    kDialogFontUseJustMask = 0x0040,
    /// Dialog font: use all mask.
    kDialogFontUseAllMask = 0x00FF,
    /// Dialog font: add font size mask.
    kDialogFontAddFontSizeMask = 0x0100,
    /// Dialog font: use font name mask.
    kDialogFontUseFontNameMask = 0x0200,
    /// Dialog font: add to meta font mask.
    kDialogFontAddToMetaFontMask = 0x0400
};

/// Constants.
enum {
    /// Dialog font use theme font ID mask.
    kDialogFontUseThemeFontIDMask = 0x0080
};

/// The layout of an alert std alert param rec.
struct AlertStdAlertParamRec {
    /// Movable.
    Boolean movable;
    /// Help button.
    Boolean helpButton;
    /// Filter proc.
    ModalFilterUPP filterProc;
    /// Default text.
    ConstStringPtr defaultText;
    /// Cancel text.
    ConstStringPtr cancelText;
    /// Other text.
    ConstStringPtr otherText;
    /// Default button.
    SInt16 defaultButton;
    /// Cancel button.
    SInt16 cancelButton;
    /// Position.
    UInt16 position;
};

/// The alert std alert param rec record.
typedef struct AlertStdAlertParamRec AlertStdAlertParamRec;

/// A pointer to a alert std alert param.
typedef AlertStdAlertParamRec *AlertStdAlertParamPtr;

/// Constants.
enum {
    /// HI command other.
    kHICommandOther = 'othr'
};

/// Std CF string alert version values.
enum {
    /// Std CF string alert version: one.
    kStdCFStringAlertVersionOne = 1,
    /// Std CF string alert version: two.
    kStdCFStringAlertVersionTwo = 2
};

/// Std alert do not values.
enum {
    /// Std alert do not: dispose sheet.
    kStdAlertDoNotDisposeSheet = 1 << 0,
    /// Std alert do not: animate on default.
    kStdAlertDoNotAnimateOnDefault = 1 << 1,
    /// Std alert do not: animate on cancel.
    kStdAlertDoNotAnimateOnCancel = 1 << 2,
    /// Std alert do not: animate on other.
    kStdAlertDoNotAnimateOnOther = 1 << 3,
    /// Std alert do not: close on help.
    kStdAlertDoNotCloseOnHelp = 1 << 4
};

/// The layout of an alert std CF string alert param rec.
struct AlertStdCFStringAlertParamRec {
    /// Version.
    UInt32 version;
    /// Movable.
    Boolean movable;
    /// Help button.
    Boolean helpButton;
    /// Default text.
    CFStringRef defaultText;
    /// Cancel text.
    CFStringRef cancelText;
    /// Other text.
    CFStringRef otherText;
    /// Default button.
    SInt16 defaultButton;
    /// Cancel button.
    SInt16 cancelButton;
    /// Position.
    UInt16 position;
    /// Flags.
    OptionBits flags;
    /// Icon.
    IconRef icon;
};

/// The alert std CF string alert param rec record.
typedef struct AlertStdCFStringAlertParamRec AlertStdCFStringAlertParamRec;

/// A pointer to a alert std CF string alert param.
typedef AlertStdCFStringAlertParamRec *AlertStdCFStringAlertParamPtr;

#if !__LP64__

// The Dialog Manager of the 32-bit Toolbox.

/// Makes a dialog in a new window from a bounds rectangle, a title and an item list handle.
extern DialogRef NewDialog(void *dStorage, const Rect *boundsRect, ConstStr255Param title, Boolean visible, SInt16 procID, WindowRef behind, Boolean goAwayFlag, SRefCon refCon, Handle items);

/// Makes a dialog in a new color window, as NewDialog does.
extern DialogRef NewColorDialog(void *dStorage, const Rect *boundsRect, ConstStr255Param title, Boolean visible, SInt16 procID, WindowRef behind, Boolean goAwayFlag, SRefCon refCon, Handle items);

/// Makes a dialog from the 'DLOG' resource of an ID and the 'DITL' it names.
extern DialogRef GetNewDialog(SInt16 dialogID, void *dStorage, WindowRef behind);

/// Disposes of a dialog, its window, its controls and its items' handles.
extern void DisposeDialog(DialogRef theDialog);

/// A dialog's window.
extern WindowRef GetDialogWindow(DialogRef dialog);

/// The dialog a window is, or NULL for a window that is not a dialog.
extern DialogRef GetDialogFromWindow(WindowRef window);

/// A dialog's window's graphics port.
extern CGrafPtr GetDialogPort(DialogRef dialog);

/// Makes a dialog's port the current port.
extern void SetPortDialogPort(DialogRef dialog);

/// The number of items in a dialog.
extern DialogItemIndex CountDITL(DialogRef theDialog);

/// An item's type, its handle and its rectangle.
extern void GetDialogItem(DialogRef theDialog, DialogItemIndex itemNo, DialogItemType *itemType, Handle *item, Rect *box);

/// Sets an item's type, handle and rectangle; a user item's handle is its drawing procedure.
extern void SetDialogItem(DialogRef theDialog, DialogItemIndex itemNo, DialogItemType itemType, Handle item, const Rect *box);

/// Fills a standard alert's parameters with their defaults.
extern OSStatus GetStandardAlertDefaultParams(AlertStdCFStringAlertParamPtr param, UInt32 version);

/// Makes a standard alert, not yet shown.
extern OSStatus CreateStandardAlert(AlertType alertType, CFStringRef error, CFStringRef explanation, const AlertStdCFStringAlertParamRec *param, DialogRef *outAlert);

/// Shows and runs a standard alert, then disposes of it.
extern OSStatus RunStandardAlert(DialogRef inAlert, ModalFilterUPP filterProc, DialogItemIndex *outItemHit);

/// Makes a standard alert as a sheet, not shown. Its buttons close it and send their commands to a target.
extern OSStatus CreateStandardSheet(AlertType alertType, CFStringRef error, CFStringRef explanation, const AlertStdCFStringAlertParamRec *param, EventTargetRef notifyTarget, DialogRef *outSheet);

/// Closes a standard sheet, sending its target a command unless that is 0.
extern OSStatus CloseStandardSheet(DialogRef inSheet, UInt32 inResultCommand);

/// Makes a dialog tall enough for its static text.
extern OSErr AutoSizeDialog(DialogRef inDialog);

/// Sets the font of the text of dialogs made from now on.
extern void SetDialogFont(SInt16 fontNum);

/// Adds the items of an item list to a dialog.
extern void AppendDITL(DialogRef theDialog, Handle theHandle, DITLMethod method);

/// Adds the items of a 'DITL' resource to a dialog.
extern OSErr AppendDialogItemList(DialogRef dialog, SInt16 ditlID, DITLMethod method);

/// Takes items off the end of a dialog's list.
extern void ShortenDITL(DialogRef theDialog, DialogItemIndex numberItems);

/// Puts a new item after the item of a number, or before them all after 0; the items after it are numbered one higher.
extern OSStatus InsertDialogItem(DialogRef theDialog, DialogItemIndex afterItem, DialogItemType itemType, Handle itemHandle, const Rect *box);

/// Takes a number of items out of a dialog, from the item of a number on, and disposes of their handles if asked.
extern OSStatus RemoveDialogItems(DialogRef theDialog, DialogItemIndex itemNo, DialogItemIndex amountToRemove, Boolean disposeItemData);

/// Gives a TextEdit record for the dialog's editable text item that has the focus.
extern TEHandle GetDialogTextEditHandle(DialogRef dialog);

/// Moves a dialog item, and its control with it.
extern OSErr MoveDialogItem(DialogRef inDialog, DialogItemIndex inItemNo, SInt16 inHoriz, SInt16 inVert);

/// Sizes a dialog item, and its control with it.
extern OSErr SizeDialogItem(DialogRef inDialog, DialogItemIndex inItemNo, SInt16 inWidth, SInt16 inHeight);

/// Has ModalDialog choose an item once some seconds pass with no event.
extern OSStatus SetDialogTimeout(DialogRef inDialog, DialogItemIndex inButtonToPress, UInt32 inSecondsToWait);

/// Reads a dialog's countdown.
extern OSStatus GetDialogTimeout(DialogRef inDialog, DialogItemIndex *outButtonToPress, UInt32 *outSecondsToWait, UInt32 *outSecondsRemaining);

/// Sets the events ModalDialog asks for.
extern OSStatus SetModalDialogEventMask(DialogRef inDialog, EventMask inMask);

/// Reads the events ModalDialog asks for.
extern OSStatus GetModalDialogEventMask(DialogRef inDialog, EventMask *outMask);

/// The control of an item that is one.
extern OSErr GetDialogItemAsControl(DialogRef inDialog, DialogItemIndex inItemNo, ControlRef *outControl);

/// The index, from 0, of the item a point is in, or -1.
extern DialogItemIndexZeroBased FindDialogItem(DialogRef theDialog, Point thePt);

/// Hides an item and erases where it was.
extern void HideDialogItem(DialogRef theDialog, DialogItemIndex itemNo);

/// Shows a hidden item again.
extern void ShowDialogItem(DialogRef theDialog, DialogItemIndex itemNo);

/// Copies a text item's text, by its handle.
extern void GetDialogItemText(Handle item, Str255 text);

/// Sets a text item's text, by its handle, and draws it.
extern void SetDialogItemText(Handle item, ConstStr255Param text);

/// Selects a range of an editable text item and gives it the focus.
extern void SelectDialogItemText(DialogRef theDialog, DialogItemIndex itemNo, SInt16 strtSel, SInt16 endSel);

/// The editable text item with the keyboard focus, or -1.
extern SInt16 GetDialogKeyboardFocusItem(DialogRef dialog);

/// Sets the four strings that replace ^0 through ^3 in static text items.
extern void ParamText(ConstStr255Param param0, ConstStr255Param param1, ConstStr255Param param2, ConstStr255Param param3);

/// Copies the four ParamText strings.
extern void GetParamText(StringPtr param0, StringPtr param1, StringPtr param2, StringPtr param3);

/// Sets the item that Return and Enter choose.
extern OSErr SetDialogDefaultItem(DialogRef theDialog, DialogItemIndex newItem);

/// The item that Return and Enter choose.
extern SInt16 GetDialogDefaultItem(DialogRef dialog);

/// Sets the item that Escape and Command-period choose.
extern OSErr SetDialogCancelItem(DialogRef theDialog, DialogItemIndex newItem);

/// The item that Escape and Command-period choose.
extern SInt16 GetDialogCancelItem(DialogRef dialog);

/// Sets whether the cursor becomes an I-beam over editable text.
extern OSErr SetDialogTracksCursor(DialogRef theDialog, Boolean tracks);

/// Draws every shown item of a dialog.
extern void DrawDialog(DialogRef theDialog);

/// Draws the items a region meets.
extern void UpdateDialog(DialogRef theDialog, RgnHandle updateRgn);

/// Cuts the focused edit text item's selection to TextEdit's private scrap.
extern void DialogCut(DialogRef theDialog);

/// Copies the focused edit text item's selection to TextEdit's private scrap.
extern void DialogCopy(DialogRef theDialog);

/// Puts TextEdit's private scrap in place of the focused item's selection.
extern void DialogPaste(DialogRef theDialog);

/// Deletes the focused edit text item's selection.
extern void DialogDelete(DialogRef theDialog);

#endif /* !__LP64__ */

#if !__LP64__

// Modal dialogs, dialog events and alerts.

/// Handles events for the front-most dialog until one involves an enabled item, giving that item's number.
extern void ModalDialog(ModalFilterUPP modalFilter, DialogItemIndex *itemHit);

/// Whether an event, a null one too, is for a dialog.
extern Boolean IsDialogEvent(const EventRecord *theEvent);

/// Handles an event for a dialog; true, with the item, when it involves an enabled item.
extern Boolean DialogSelect(const EventRecord *theEvent, DialogRef *theDialog, DialogItemIndex *itemHit);

/// The standard event filter: Return or Enter for the default item, Escape or Command-period for the cancel item.
extern Boolean StdFilterProc(DialogRef theDialog, EventRecord *event, DialogItemIndex *itemHit);

/// The standard event filter, for a filter of the program to call.
extern OSErr GetStdFilterProc(ModalFilterUPP *theProc);

/// Shows the alert of an 'ALRT' resource at its next stage, giving the item chosen, or -1 when the stage shows nothing.
extern DialogItemIndex Alert(SInt16 alertID, ModalFilterUPP modalFilter);

/// Alert, for an alert about a serious problem.
extern DialogItemIndex StopAlert(SInt16 alertID, ModalFilterUPP modalFilter);

/// Alert, for an alert that informs.
extern DialogItemIndex NoteAlert(SInt16 alertID, ModalFilterUPP modalFilter);

/// Alert, for an alert that warns.
extern DialogItemIndex CautionAlert(SInt16 alertID, ModalFilterUPP modalFilter);

/// The last alert's stage, 0 through 3.
extern SInt16 GetAlertStage(void);

/// Makes the next alert start at its first stage.
extern void ResetAlertStage(void);

/// Shows an alert of a message and explanation with standard or given buttons, giving the button chosen.
extern OSErr StandardAlert(AlertType inAlertType, ConstStr255Param inError, ConstStr255Param inExplanation, const AlertStdAlertParamRec *inAlertParam, SInt16 *outItemHit);

#endif /* !__LP64__ */

#pragma pack(pop)

#if !__LP64__
/// Makes a dialog with the features its flags (kDialogFlags) ask for.
extern DialogRef NewFeaturesDialog(void *inStorage, const Rect *inBoundsRect, ConstStr255Param inTitle, Boolean inIsVisible, SInt16 inProcID, WindowRef inBehind, Boolean inGoAwayFlag, SRefCon inRefCon, Handle inItemListHandle, UInt32 inFlags);
#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __DIALOGS__ */
