# QuickLookUI

Previews of files: `QLPreviewView`, and the panel that an app shows them in.

## Layout

- `include/QuickLookUI`: the declarations the SDK fixes, and what Swift hides of them.
- `Private/Sources/QuickLookUIPrivate`: how a file is shown, which of the items is, and how large the panel gets. It builds on
  Linux.
- `Sources`: the classes, in Objective-C, over AppKit and PDFKit. `Bridge.swift` connects them to the private module.

QuickLook is re-exported, as the system's does.

## Behavior

- Pictures, PDF documents, rich text and plain text are shown. Other files, and ones that can't be read, have their icon, name
  and size.
- The panel looks for its controller among the responders of the key window, the window, its delegate and its controller, and the
  app and its delegate. It shows the controller's items, moves among them with the arrow keys, and forgets the controller when it
  is closed, which the space bar and Escape do.
- Members of the panel that programs call and no header declares are there; a forced content type is only kept.
- The panel opens in the middle of the screen, out of the place that the delegate says.

## Not implemented

- Preview extensions and generators. Nothing calls a `QLPreviewProvider`, which refuses a request, or shows a `QLPreviewReply`,
  and a `QLFilePreviewRequest` has no file.
- Movies and sound, which `autostarts` is for, and folders' contents.
- HTML and other markup is shown as its source text, so that a preview loads nothing from the network.
- Texts are read up to 4 MB.
- `previewPanel:transitionImageForPreviewItem:contentRect:` is never called, and a display state is only kept.
- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared
  only: `-[NSObject acceptsPreviewPanelControl:]`, `-[NSObject beginPreviewPanelControl:]`, `-[NSObject endPreviewPanelControl:]`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh QuickLookUI
swift test --filter QuickLookUIPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh QuickLookUI .build/scaffolds/QuickLookUI
Scripts/check-scaffold.py QuickLookUI
```
