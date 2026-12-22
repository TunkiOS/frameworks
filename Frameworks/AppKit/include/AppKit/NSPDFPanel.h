#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSPDFInfo, NSViewController, NSWindow;

NS_ASSUME_NONNULL_BEGIN

/// The panel that asks where to export a PDF. It asks through a save panel,
/// so it chooses what the save panel's chooser chooses.
API_UNAVAILABLE(macCatalyst) NS_SWIFT_UI_ACTOR
@interface NSPDFPanel : NSObject
/// A new panel.
+ (NSPDFPanel *)panel;
/// A view controller whose view the panel shows too.
@property (nullable, strong) NSViewController *accessoryController;
/// What the panel shows besides the file name; nothing by default.
@property NSPDFPanelOptions options;
/// The name the file is offered under; Untitled by default.
@property (copy) NSString *defaultFileName;
/// Asks for a file, stores it in the PDF info, then calls the handler on the
/// main queue's next turn with 1 when a file was chosen and 0 when not.
- (void)beginSheetWithPDFInfo:(NSPDFInfo *)pdfInfo modalForWindow:(nullable NSWindow *)docWindow completionHandler:(void (^)(NSInteger))completionHandler;
@end

NS_ASSUME_NONNULL_END
