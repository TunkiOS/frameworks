#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSPrintInfo, NSViewController, NSWindow;

NS_ASSUME_NONNULL_BEGIN

/// The print panel. Nothing is shown here: running it answers that it was cancelled.
@interface NSPrintPanel : NSObject

/// Adds a view controller shown in the panel.
- (void)addAccessoryController:(NSViewController<NSPrintPanelAccessorizing> *)accessoryController;
/// Removes a view controller shown in the panel.
- (void)removeAccessoryController:(NSViewController<NSPrintPanelAccessorizing> *)accessoryController;
/// The view controllers shown in the panel.
@property (readonly, copy) NSArray<__kindof NSViewController *> *accessoryControllers;
/// What the panel shows: copies and the page range by default.
@property NSPrintPanelOptions options;
/// Sets the title of the panel's default button.
- (void)setDefaultButtonTitle:(nullable NSString *)defaultButtonTitle;
/// The title of the panel's default button.
- (nullable NSString *)defaultButtonTitle;
/// The help anchor of the panel.
@property (nullable, copy) NSHelpAnchorName helpAnchor;
/// The kind of job the panel is for.
@property (nullable, copy) NSPrintPanelJobStyleHint jobStyleHint;
/// Runs the panel as a sheet and gives the handler its answer.
- (void)beginSheetUsingPrintInfo:(NSPrintInfo *)printInfo onWindow:(NSWindow *)parentWindow completionHandler:(void (^_Nullable)(NSPrintPanelResult result))handler;
/// Runs the panel for the settings.
- (NSInteger)runModalWithPrintInfo:(NSPrintInfo *)printInfo;
/// Runs the panel for the shared settings.
- (NSInteger)runModal;
/// The settings of the last run.
@property (readonly, strong) NSPrintInfo *printInfo;

@end

/// The way to make a panel.
@interface NSPrintPanel (NSPrintPanelFactory)
/// A print panel.
+ (NSPrintPanel *)printPanel;
@end

NS_ASSUME_NONNULL_END
