#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSApplication.h>
#import <AppKit/NSHelpManager.h>

@class NSButton, NSImage, NSView, NSWindow, NSError;
@protocol NSAlertDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A message to the user in a small window of its own, with a choice of
/// buttons, run as a modal window or as a sheet.
NS_SWIFT_UI_ACTOR
@interface NSAlert : NSObject

/// The headline, in bold.
@property (copy) NSString *messageText;
/// The text under the headline.
@property (copy) NSString *informativeText;
/// The picture beside the text; the application's icon unless set.
@property (null_resettable, strong) NSImage *icon;
/// Adds a button, the first one rightmost or topmost, and answers it.
- (NSButton *)addButtonWithTitle:(NSString *)title;
/// The buttons in the order added.
@property (readonly, copy) NSArray<NSButton *> *buttons;
/// The kind of message: a warning, information or critical.
@property NSAlertStyle alertStyle;
/// Whether a help button shows.
@property BOOL showsHelp;
/// The help anchor the help button opens when the delegate does not answer.
@property (nullable, copy) NSHelpAnchorName helpAnchor;
/// The object asked to show help.
@property (nullable, weak) id<NSAlertDelegate> delegate;
/// A view of the caller's placed above the buttons.
@property (nullable, strong) NSView *accessoryView;
/// Places the parts in the window now.
- (void)layout;
/// Shows the alert as a modal window and answers with the button pressed.
- (NSModalResponse)runModal;
/// Whether a check box to suppress the alert shows.
@property BOOL showsSuppressionButton;
/// The check box that suppresses the alert.
@property (nullable, readonly, strong) NSButton *suppressionButton;
/// Shows the alert as a sheet of the window; the handler is given the button pressed.
- (void)beginSheetModalForWindow:(NSWindow *)sheetWindow completionHandler:(void (^ _Nullable)(NSModalResponse returnCode))handler;
/// The panel the alert is shown in.
@property (readonly, strong) NSWindow *window;

@end

/// Making an alert for an error.
@interface NSAlert (NSAlertFactory)
/// An alert that describes an error: its description, its recovery
/// suggestion and its recovery options as buttons.
+ (NSAlert *)alertWithError:(NSError *)error;
@end

/// The older ways to make and show an alert.
@interface NSAlert (NSAlertDeprecated)
/// An alert of up to three buttons whose answers are those of the alert panel functions.
+ (NSAlert *)alertWithMessageText:(nullable NSString *)message defaultButton:(nullable NSString *)defaultButton alternateButton:(nullable NSString *)alternateButton otherButton:(nullable NSString *)otherButton informativeTextWithFormat:(NSString *)format, ... NS_FORMAT_FUNCTION(5,6);
/// Shows the alert as a sheet and sends the delegate the selector with the button pressed.
- (void)beginSheetModalForWindow:(NSWindow *)window modalDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo;
@end

NS_ASSUME_NONNULL_END

/// Runs an alert and answers NSAlertDefaultReturn, NSAlertAlternateReturn or NSAlertOtherReturn.
extern NSInteger NSRunAlertPanel(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) NS_FORMAT_FUNCTION(2,6);
/// Runs an informational alert and answers as NSRunAlertPanel.
extern NSInteger NSRunInformationalAlertPanel(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) NS_FORMAT_FUNCTION(2,6);
/// Runs a critical alert and answers as NSRunAlertPanel.
extern NSInteger NSRunCriticalAlertPanel(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) NS_FORMAT_FUNCTION(2,6);
/// Runs an alert; the window is not used.
extern NSInteger NSRunAlertPanelRelativeToWindow(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, ...);
/// Runs an informational alert; the window is not used.
extern NSInteger NSRunInformationalAlertPanelRelativeToWindow(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, ...);
/// Runs a critical alert; the window is not used.
extern NSInteger NSRunCriticalAlertPanelRelativeToWindow(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, ...);
/// Shows an alert as a sheet of the window and tells the delegate when it ends and when it is dismissed.
extern void NSBeginAlertSheet(NSString *title, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, id modalDelegate, SEL didEndSelector, SEL didDismissSelector, void *contextInfo, NSString *msgFormat, ...) NS_FORMAT_FUNCTION(10,11);
/// Shows an informational alert as a sheet, as NSBeginAlertSheet.
extern void NSBeginInformationalAlertSheet(NSString *title, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, id modalDelegate, SEL didEndSelector, SEL didDismissSelector, void *contextInfo, NSString *msgFormat, ...) NS_FORMAT_FUNCTION(10,11);
/// Shows a critical alert as a sheet, as NSBeginAlertSheet.
extern void NSBeginCriticalAlertSheet(NSString *title, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, id modalDelegate, SEL didEndSelector, SEL didDismissSelector, void *contextInfo, NSString *msgFormat, ...) NS_FORMAT_FUNCTION(10,11);
/// The panel of an alert, made but not shown.
extern id NSGetAlertPanel(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) NS_FORMAT_FUNCTION(2,6);
/// The panel of an informational alert, made but not shown.
extern id NSGetInformationalAlertPanel(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) NS_FORMAT_FUNCTION(2,6);
/// The panel of a critical alert, made but not shown.
extern id NSGetCriticalAlertPanel(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) NS_FORMAT_FUNCTION(2,6);
/// Closes and lets go of a panel from NSGetAlertPanel.
extern void NSReleaseAlertPanel(id panel);
