# MessageUI

The public Objective-C interface of MessageUI for iOS and Mac Catalyst. macOS has no such framework. There are no mail accounts here and
nothing sends messages, which is what a program is told when it asks, as it must before it shows either.

## What is here

- 7 headers, with the declarations the SDK fixes.
- `MFMailComposeViewController`: `canSendMail` is NO. One that is made all the same is an empty navigation controller, which keeps
  nothing and never tells its delegate anything.
- `MFMessageComposeViewController`: `canSendText`, `canSendSubject` and `canSendAttachments` are NO. It keeps its text and recipients, and
  takes no files.
- `MFMailDraft`, and the constants with the values that the system's library holds (`Sources/Constants.m`).

## What is not

- Anything to write a mail or a message in, and the assistant that makes drafts.
- Exports that no public header declares, and the Swift interface.

## Checking

```sh
Scripts/test-implemented-framework.sh MessageUI
```
