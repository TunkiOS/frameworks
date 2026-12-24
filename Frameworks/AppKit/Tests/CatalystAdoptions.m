// The protocols a Mac Catalyst program sees AppKit's and the text system's
// classes adopt. Each line converts an object of the class to an object of
// the protocol, which the compiler accepts without a diagnostic only when
// the headers state the adoption. Scripts/test-appkit-catalyst.sh compiles
// this for Mac Catalyst with every diagnostic an error, against the SDK's
// headers and against this repository's: the same file has to pass both.
//
// On Mac Catalyst the SDK declares the text system in UIKit, not in AppKit,
// so the script puts UIKit's umbrella header ahead of this file for the
// SDK's compile; this repository's AppKit declares it itself.

#import <AppKit/AppKit.h>

#define ADOPTS(Class, Protocol) \
    __attribute__((unused)) static id<Protocol> Class##_adopts_##Protocol(Class *object) { return object; }

// Declared by AppKit on Mac Catalyst.
ADOPTS(NSToolbarItem, NSCopying)
ADOPTS(NSTouchBar, NSCoding)
ADOPTS(NSTouchBarItem, NSCoding)
ADOPTS(NSCursor, NSSecureCoding)

// The text system, which Mac Catalyst has from UIKit.
ADOPTS(NSTextContainer, NSSecureCoding)
ADOPTS(NSTextContainer, NSTextLayoutOrientationProvider)
ADOPTS(NSTextContentManager, NSSecureCoding)
ADOPTS(NSTextContentManager, NSTextElementProvider)
ADOPTS(NSTextContentStorage, NSTextStorageObserving)
ADOPTS(NSTextLayoutManager, NSSecureCoding)
ADOPTS(NSTextLayoutManager, NSTextSelectionDataSource)
ADOPTS(NSTextAttachment, NSSecureCoding)
ADOPTS(NSTextAttachment, NSTextAttachmentContainer)
ADOPTS(NSTextAttachment, NSTextAttachmentLayout)
ADOPTS(NSTextStorage, NSSecureCoding)
ADOPTS(NSLayoutManager, NSSecureCoding)
ADOPTS(NSParagraphStyle, NSCopying)
ADOPTS(NSParagraphStyle, NSMutableCopying)
ADOPTS(NSTextTab, NSCopying)
