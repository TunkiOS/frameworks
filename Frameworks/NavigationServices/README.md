# NavigationServices

Carbon's Navigation Services, which was a subframework of the 32-bit Carbon.
It is built only as a Linux library for 32-bit i386 and ppc,
`libNavigationServices.so`, for loaders that run 32-bit Mac programs on
Linux. There is no Mach-O build, and there are no headers here.

## What is here

`Sources32` exports 46 functions of the 32-bit `Navigation.h`. The other
three, `NavLoad`, `NavUnload` and `NavServicesCanRun`, are CarbonCore's.

No dialog has a window yet. Until one does, every dialog ends at once as
though the user had canceled it, which loses nothing of the user's:

- `NavigationCalls.swift`:
  - `NavGetDefaultDialogOptions` and `NavGetDefaultDialogCreationOptions`
    fill the options in with the defaults: `kNavDefaultNavDlogOptions`, and
    (-1, -1) for the place, which leaves it to the dialog.
  - `NavGetFile`, `NavPutFile`, `NavChooseFile`, `NavChooseFolder`,
    `NavChooseVolume`, `NavChooseObject` and `NavNewFolder` answer
    `userCanceledErr`, with a reply that isn't valid and has an empty
    selection.
  - `NavAskSaveChanges`, `NavCustomAskSaveChanges` and
    `NavAskDiscardChanges` answer with their Cancel button.
  - `NavDisposeReply` lets go of a reply's selection and save file name.
    `NavCompleteSave` and `NavTranslateFile` have nothing to translate.
  - The three kinds of universal procedure pointer are their procedures.
- `NavigationDialogs.swift`, the dialog references:
  - The ten `NavCreate…Dialog` calls make a dialog that remembers its kind,
    its event procedure and, for a Save dialog, its file name. The Discard
    Changes alert needs the options' save file name, as documented.
  - `NavDialogRun` tells the event procedure `kNavCBStart`,
    `kNavCBUserAction` with `kNavUserActionCancel`, and `kNavCBTerminate`,
    then returns. A program that answers the first with `kNavCtlTerminate`
    ends the run with no user action, as documented.
  - `NavDialogGetUserAction`, `NavDialogGetReply`, `NavDialogGetWindow`,
    the Save dialog's file name and hidden extension, `NavCustomControl`
    and `NavDialogDispose`, which may be called from the event procedure.

Build it with `Scripts/build-navigationservices-32.sh`, after
`Scripts/build-hitoolbox-32-swift.sh`, which also calls it. It links AE,
for a reply's selection, and Core Foundation.
`Tests/Load32.c` finds all 46 and calls most of them;
`Scripts/test-navigationservices-32.sh` runs it under qemu.

## Our own choices

These aren't confirmed against a Mac:

- That a dialog with no window ends as canceled, and an alert with its
  Cancel button.
- That `NavDialogRun` tells the event procedure everything before it
  returns, whatever the dialog's modality, and that the older calls, which
  show nothing, don't call theirs.
- `NavLibraryVersion`'s answer, 3.0, and `kWindowModalityAppModal` as the
  default modality.
- The result codes for a dialog in the wrong state or of the wrong kind,
  for what isn't a dialog, and for the control messages that find nothing
  to act on.
- That `NavCreatePreview` keeps no preview.

## What is not

The dialogs' windows: the file list, the pop-ups, the alerts' text and
buttons. Their models are Graphite's (`GraphiteNavigation`), which this
library doesn't use yet.
