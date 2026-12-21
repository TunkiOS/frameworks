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

NS_ASSUME_NONNULL_END
