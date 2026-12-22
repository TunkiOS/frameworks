#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSPrintInfo, NSViewController, NSWindow;

NS_ASSUME_NONNULL_BEGIN

/// The page setup panel. Nothing is shown here: running it leaves the
/// settings as they are and answers that it was cancelled.
@interface NSPageLayout : NSObject

/// Adds a view controller shown in the panel.
- (void)addAccessoryController:(NSViewController *)accessoryController;
/// Removes a view controller shown in the panel.
- (void)removeAccessoryController:(NSViewController *)accessoryController;
/// The view controllers shown in the panel.
@property (readonly, copy) NSArray<__kindof NSViewController *> *accessoryControllers;
/// Runs the panel as a sheet and gives the handler its answer.
- (void)beginSheetUsingPrintInfo:(NSPrintInfo *)printInfo onWindow:(NSWindow *)parentWindow completionHandler:(void (^_Nullable)(NSPageLayoutResult result))handler;
/// Runs the panel for the settings.
- (NSInteger)runModalWithPrintInfo:(NSPrintInfo *)printInfo;
/// Runs the panel for the shared settings.
- (NSInteger)runModal;
/// The settings of the last run.
@property (nullable, readonly, strong) NSPrintInfo *printInfo;

@end

/// The way to make a panel.
@interface NSPageLayout (NSPageLayoutFactory)
/// A page setup panel.
+ (NSPageLayout *)pageLayout;
@end

/// The older ways to run the panel and give it a view.
@interface NSPageLayout (NSPageLayoutServices)
/// Runs the panel for the settings, then sends the delegate
/// pageLayoutDidEnd:returnCode:contextInfo: on the main queue's next turn.
- (void)beginSheetWithPrintInfo:(NSPrintInfo *)printInfo modalForWindow:(NSWindow *)docWindow delegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo API_UNAVAILABLE(macCatalyst);
/// Shows the view in the panel, through a view controller added to the accessory controllers; nil takes it away.
- (void)setAccessoryView:(null_unspecified NSView *)accessoryView API_UNAVAILABLE(macCatalyst);
/// The view given to setAccessoryView:.
- (null_unspecified NSView *)accessoryView API_UNAVAILABLE(macCatalyst);
/// Reads the settings into the panel; the panel shows nothing, so there is nothing to read into.
- (void)readPrintInfo API_UNAVAILABLE(macCatalyst);
/// Writes the panel's choices to the settings; the panel shows nothing, so nothing changes.
- (void)writePrintInfo API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
