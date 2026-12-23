#import <Foundation/Foundation.h>

/// What is left to do in a mail once it is shown.
typedef NS_ENUM(NSInteger, MFMailComposeControllerDeferredAction) {
    /// Nothing.
    MFMailComposeControllerDeferredActionNone,
    /// To put the insertion point where the text goes.
    MFMailComposeControllerDeferredActionAdjustInsertionPoint,
    /// To add the recipients that are missing.
    MFMailComposeControllerDeferredActionAddMissingRecipients,
};
