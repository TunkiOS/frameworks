# NavigationServices

Carbon's Navigation Services, which was a subframework of the 32-bit Carbon.
It is built only as a Linux library for 32-bit i386 and ppc,
`libNavigationServices.so`, for loaders that run 32-bit Mac programs on
Linux. There is no Mach-O build, and there are no headers here.

## What is here

`Sources32` exports 46 functions of the 32-bit `Navigation.h`. The other
three, `NavLoad`, `NavUnload` and `NavServicesCanRun`, are CarbonCore's.

The three alerts are shown: Save Changes, Discard Changes and Review
Changes. What each asks and its buttons are Graphite's
(`GraphiteNavigation`'s `NavAlert`); HIToolbox's `StandardAlert` shows it
and runs it until a button ends it.

The Open, Choose a File, Save and Choose a Folder dialogs are shown too
(`FilePanel.swift`). What a dialog lists, what its buttons do and where its
items are come from Graphite (`FileBrowser`, `NavGetFileDialog`,
`NavPutFileDialog`, `NavChooseFolderDialog` and `NavDialogLayout`). The
window is a movable modal dialog of HIToolbox's Dialog Manager, and its
file list a List Manager list with a definition procedure of ours
(`FileList.c`), which draws a row's name, gray for one that can't be
selected. A click selects, a double click opens, and the path pop-up above
the list goes to an enclosing folder or the desktop. From the keyboard:
Return and Enter press the default button, Escape and Command-period
Cancel, the arrows move the selection, Command with the up or down arrow
leaves or enters a folder, Command-D shows the desktop, and typing selects
the first name at or after what was typed. A Save dialog has a name field,
asks before a file is replaced, and has a New Folder button.
`FilePanelReply.swift` turns what was chosen into the reply's selection,
through CarbonCore's file references and AE's lists.

A program's filter function is asked about each folder and each file of
the type list's types (`FilePanelFilter.swift`), with the item as a
descriptor and a `NavFileOrFolderInfo` filled from the File Manager's
catalog information. What it refuses is listed dimmed, as documented, and
so is a file of a type the list leaves out.

The other three file dialogs use the same window. Choose Object lists
files, folders and volumes, and answers the selected row; its Open button
goes into a folder. Choose a Volume lists the volumes alone, with the one
the default selection is on selected. New Folder has a name field and
makes the folder in the place being looked at. Their models are Graphite's
too (`NavChooseObjectDialog`, `NavChooseVolumeDialog`,
`NavNewFolderDialog`).

- `NavigationCalls.swift`:
  - `NavGetDefaultDialogOptions` and `NavGetDefaultDialogCreationOptions`
    fill the options in with the defaults: `kNavDefaultNavDlogOptions`, and
    (-1, -1) for the place, which leaves it to the dialog.
  - `NavGetFile`, `NavChooseFile`, `NavPutFile` and `NavChooseFolder` show
    their dialog, starting in the folder the default location names. The
    reply's selection is a list of FSSpecs: the files or the folder chosen,
    or the file to save, which need not be there yet. A canceled dialog
    answers `userCanceledErr`, with a reply that isn't valid and has an
    empty selection. `NavPutFile` answers `paramErr` for
    `kNavDontResolveAliases`, as documented.
  - `NavChooseObject`, `NavChooseVolume` and `NavNewFolder` show theirs:
    the reply's selection is the FSSpec of the item chosen, or of the
    folder made.
  - `NavAskSaveChanges`, `NavCustomAskSaveChanges` and
    `NavAskDiscardChanges` show their alert, about the options' saved file
    or with the options' message, and answer with the button that ended it.
  - `NavDisposeReply` lets go of a reply's selection and save file name.
    `NavCompleteSave` and `NavTranslateFile` have nothing to translate.
  - The three kinds of universal procedure pointer are their procedures.
- `NavigationDialogs.swift`, the dialog references:
  - The ten `NavCreate…Dialog` calls make a dialog that remembers its kind,
    its event procedure and, for a Save dialog, its file name. The Discard
    Changes alert needs the options' save file name, as documented.
  - `NavDialogRun` tells the event procedure `kNavCBStart`, then shows the
    alert or the file dialog, then tells it `kNavCBUserAction`, with what
    the user did, and `kNavCBTerminate`, and returns. A program that
    answers the first with `kNavCtlTerminate` ends the run with no user
    action, as documented, and one that answers it with `kNavCtlCancel`
    ends it as canceled; nothing is shown either way.
  - While a file dialog's window is up the event procedure also hears
    `kNavCBEvent` for each idle event and for the update and activate
    events of other windows, `kNavCBSelectEntry` with the new selection
    as a list, `kNavCBNewLocation` with the folder now shown,
    `kNavCBAccept` for the default button and `kNavCBCancel` for the
    Cancel button. The record has the window, which
    `NavDialogGetWindow` also gives. `kNavCtlCancel`, `kNavCtlAccept`
    and `kNavCtlTerminate` sent from any of these act on the dialog.
    The older calls' event procedures hear the same.
  - `NavCustomControl` also reads and changes what a file dialog's window
    shows: the place (`kNavCtlShowDesktop`, `kNavCtlGetLocation`,
    `kNavCtlSetLocation`, `kNavCtlGotoParent`, `kNavCtlBrowserRedraw`),
    the selection (`kNavCtlGetSelection`, `kNavCtlSetSelection`,
    `kNavCtlShowSelection`, `kNavCtlOpenSelection`,
    `kNavCtlBrowserSelectAll`), the name field
    (`kNavCtlGetEditFileName`, `kNavCtlSetEditFileName`,
    `kNavCtlSelectEditFileName`), `kNavCtlNewFolder`,
    `kNavCtlIsPreviewShowing`, which says whether the dialog has a
    preview area, and
    `kNavCtlSetActionState`, which keeps the default button from ending
    the dialog.
  - A program's own items. Before a file dialog's window is made its
    event procedure hears `kNavCBCustomize`, with the place of the
    customization area in the record's `customRect`: it completes the
    rectangle to ask for room, is offered what the dialog made of that,
    which is less when the screen hasn't the room, and is asked again
    until it leaves the rectangle as it is, as documented. The window
    then has the area above its buttons, and every later record has it.
    `kNavCtlAddControlList` adds a 'DITL' whose items are placed from
    the area's top left, after the dialog's own;
    `kNavCtlGetFirstControlID` gives the number of the first of them;
    `kNavCtlAddControl` takes a control the program made in the
    dialog's window, which the dialog then draws with its own items. A press of the mouse in the area is passed on as
    `kNavCBEvent`.
  - A program's previews. A dialog that opens files, given a preview
    procedure and options that allow previews, has a preview area beside
    its list, 145 wide and as high as the list. When one file is
    selected the procedure is called with the file, as a list of one, in
    the record's event data, and the area in `previewRect`, and draws in
    the window. A press of the mouse in the area is passed on as
    `kNavCBEvent`.
  - `NavDialogGetReply` gives a file dialog's selection as FSRefs. For a
    Save dialog that is the folder to save in, with the name as a CFString
    in the reply's `saveFileName`, as documented; the name is also what
    `NavDialogGetSaveFileName` gives from then on.
  - `NavDialogGetUserAction`, `NavDialogGetWindow`,
    the Save dialog's file name and hidden extension, `NavCustomControl`
    and `NavDialogDispose`, which may be called from the event procedure.

Build it with `Scripts/build-navigationservices-32.sh`, after
`Scripts/build-hitoolbox-32-swift.sh`, which also calls it. It links
Graphite's shared library, HIToolbox, CarbonCore and AE, for a reply's
selection, and Core Foundation.
`Tests/Load32.c` finds all 46 and calls most of them, answering each alert
and file dialog with keys posted ahead of it; the file dialogs look in a
folder the test makes. `Scripts/test-navigationservices-32.sh` runs it
under qemu.

## Our own choices

These aren't confirmed against a Mac:

- What the Choose Object, Choose a Volume and New Folder dialogs look like
  and do, which the documentation leaves open: that Return in the object
  chooser chooses a selected folder and only the Open button or a double
  click goes into it; that the volume chooser never asks the filter
  function; that a new folder's name starts as the options' saved file
  name, or "untitled folder"; that a name already taken leaves the dialog
  up; and that the next dialog starts where the folder was made.
- The file dialogs' look: their titles, the wording, where the items are,
  the keys, and that the window is a movable modal dialog. The dialog that
  asks before a file is replaced, and its wording.
- That a file with no type counts as of every type in a type list. A file
  made on this system has no type, so a type list would otherwise dim them
  all. That a file of another type is dimmed and not left out.
- For a filter function: that the older calls give it an FSSpec and a
  dialog reference an FSRef, as each gives a reply's selection; that it is
  asked with `kNavFilteringBrowserList` only, each time the list is read,
  and not about volumes; and, in the information, that a folder is
  readable, writeable unless locked, and neither shared nor mounted, and
  that no fork is said to be open. A size over 4 GB is given as the most
  the field holds.
- That the dialogs draw no preview of their own, so that one with no
  preview procedure has no preview area, and that the user can't hide
  the area: `kNavCBAdjustPreview` is never sent. Where the area is, that
  it is cleared and framed before the procedure is called, whatever the
  procedure answers, and that the procedure is called again when the
  window is redrawn. That the dialogs have no Favorites or Recent menus
  and no Show pop-up.
- Where a dialog starts with no default location: the folder the last file
  dialog of this program was looking at, and the working folder before
  there was one. A default location that is no folder shows the desktop, as
  documented.
- That a file to save that isn't there yet is named, for the older calls,
  by an FSSpec of the folder's volume and ID and the name in Mac OS Roman.
- That `NavDialogGetReply` answers `fnfErr` when what was chosen is gone.
- The alerts' wording, and that they are caution alerts that can't be moved.
  An alert that can't be shown answers as canceled.
- That an alert ended with a button other than Cancel leaves a valid reply
  with an empty selection.
- That `NavDialogRun` tells the event procedure everything before it
  returns, whatever the dialog's modality.
- Which events a file dialog passes on as `kNavCBEvent`, the order of the
  messages, and that a selection or a place the dialog starts with isn't
  announced. That the older calls' event procedures hear
  `kNavCBUserAction` too, and get a dialog as the record's context. That
  the places and selections come as FSSpecs to the older calls and as
  FSRefs to dialog references, as the filter function's items do. That
  the desktop is announced as a place only where it is a folder, and that
  an alert's record has no window.
- What `NavCustomControl`'s messages take and give where the reference
  leaves it open: that a place or a selection read is a descriptor the
  program disposes of, an FSSpec or an FSRef as above; that a selection
  set names rows of the list shown and anything else in it is passed
  over; that a folder made is then the place shown; that a blocked
  action leaves the dialog up with the button still live; and that a
  message the dialog can't act on as it is answers
  `kNavCustomControlMessageFailedErr`.
- Where the customization area is, at the left margin where the buttons
  would be, the room kept around it, and that a program which never
  leaves the rectangle alone is asked 16 times and no more. That an area
  is as small as the program asks: the 400 by 40 a program may count on
  isn't forced on one that asks for less. That `kNavCBAdjustRect` is
  never sent, since the window can't be resized, and that the messages
  that add items answer `kNavCustomControlMessageFailedErr` in a dialog
  with no area, as `kNavCtlAddControl` does for what isn't a control of
  the dialog's window. That the dialog doesn't move or track an added
  control: the program places it, and tracks it from the presses of the
  mouse in the area that it is passed as `kNavCBEvent`.
- `NavLibraryVersion`'s answer, 3.0, and `kWindowModalityAppModal` as the
  default modality.
- The result codes for a dialog in the wrong state or of the wrong kind,
  for what isn't a dialog, and for the control messages that find nothing
  to act on.
- That `NavCreatePreview` keeps no preview.

## What is not

Previews of the dialogs' own, and the previews `NavCreatePreview` would
store. `NavCustomControl`'s messages that sort or scroll the
list, eject a volume or pick a pop-up menu item answer
`kNavCustomControlMessageFailedErr`. Translation and stationery.
Sheets: a dialog is always application-modal.
