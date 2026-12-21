#import <AppKit/NSPanel.h>

@class NSView, UTType;
@protocol NSOpenSavePanelDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A panel that asks where to save a file. It keeps what the program sets
/// and asks the platform's file chooser when it runs; with no chooser it
/// is cancelled.
@interface NSSavePanel : NSPanel

/// The file chosen, or before a run the file the panel suggests.
@property (nullable, readonly, copy) NSURL *URL;
/// The folder the panel shows.
@property (nullable, copy) NSURL *directoryURL;
/// The types a file may be saved as; empty for any.
@property (copy) NSArray<UTType *> *allowedContentTypes;
/// Whether a name with an extension not allowed is kept as it is.
@property BOOL allowsOtherFileTypes;
/// The type chosen among those allowed.
@property (nullable, copy) UTType *currentContentType;
/// A view the program adds to the panel.
@property (nullable, strong) NSView *accessoryView;
/// Whether the panel shows the file browser.
@property (getter=isExpanded, readonly) BOOL expanded;
/// Whether the user may make folders.
@property BOOL canCreateDirectories;
/// Whether the user may choose to hide the extension.
@property BOOL canSelectHiddenExtension;
/// Whether the extension of the name is hidden.
@property (getter=isExtensionHidden) BOOL extensionHidden;
/// Whether packages are browsed as folders.
@property BOOL treatsFilePackagesAsDirectories;
/// The text of the button that accepts.
@property (null_resettable, copy) NSString *prompt;
/// The label of the name field.
@property (null_resettable, copy) NSString *nameFieldLabel;
/// The name in the name field.
@property (copy) NSString *nameFieldStringValue;
/// The text shown above the files.
@property (null_resettable, copy) NSString *message;
/// Whether hidden files are shown.
@property BOOL showsHiddenFiles;
/// Whether the tag field is shown.
@property BOOL showsTagField;
/// The tags given to the file.
@property (nullable, copy) NSArray<NSString *> *tagNames;
/// Whether a menu of the allowed types is shown.
@property BOOL showsContentTypes;
/// Asks the delegate again which files are enabled; nothing is shown here.
- (void)validateVisibleColumns;
/// Accepts, as the default button does.
- (IBAction)ok:(nullable id)sender;
/// Cancels.
- (IBAction)cancel:(nullable id)sender;
/// Runs the panel for a window and gives the handler the answer.
- (void)beginSheetModalForWindow:(NSWindow *)window completionHandler:(void (^)(NSModalResponse result))handler;
/// Runs the panel on its own and gives the handler the answer.
- (void)beginWithCompletionHandler:(void (^)(NSModalResponse result))handler;
/// Runs the panel until it is answered.
- (NSModalResponse)runModal;

@end

/// The ways to make a save panel.
@interface NSSavePanel (NSSavePanelFactory)
/// A new save panel.
+ (NSSavePanel *)savePanel;
@end

@interface NSSavePanel (NSDeprecated)
/// The path chosen.
- (NSString *)filename API_DEPRECATED("Use -URL instead", macos(10.0,10.6));
/// The path of the folder shown.
- (NSString *)directory API_DEPRECATED("Use -directoryURL instead", macos(10.0,10.6));
/// Sets the folder shown by path.
- (void)setDirectory:(nullable NSString *)path API_DEPRECATED("Use -setDirectoryURL: instead", macos(10.0,10.6));
/// The extension a file is saved with.
- (nullable NSString *)requiredFileType API_DEPRECATED("Use -allowedContentTypes instead", macos(10.0,10.6));
/// Sets the extension a file is saved with.
- (void)setRequiredFileType:(nullable NSString *)type API_DEPRECATED("Use -allowedContentTypes: instead", macos(10.0,10.6));
/// Runs the panel for a window and sends the delegate the answer.
- (void)beginSheetForDirectory:(nullable NSString *)path file:(nullable NSString *)name modalForWindow:(nullable NSWindow *)docWindow modalDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo API_DEPRECATED("Use -beginSheetModalForWindow:completionHandler: instead", macos(10.0,10.6));
/// Runs the panel in a folder with a name.
- (NSInteger)runModalForDirectory:(nullable NSString *)path file:(nullable NSString *)name API_DEPRECATED("Use -runModal instead", macos(10.0,10.6));
/// Does nothing.
- (IBAction)selectText:(nullable id)sender API_DEPRECATED("Default implementation does nothing.", macos(10.0,10.3));
/// The extensions or type identifiers a file may be saved as; nil for any.
@property (nullable, copy) NSArray<NSString *> *allowedFileTypes API_DEPRECATED("Use -allowedContentTypes instead", macos(10.3,12.0));
@end

#ifndef __swift__
/// What an older delegate of a save panel may answer. The panel asks it only
/// when the delegate has the method; nothing implements it here.
@interface NSObject (NSSavePanelDelegateDeprecated)
/// Whether the path the user chose may be taken; the panel stays open when not.
- (BOOL)panel:(id)sender isValidFilename:(NSString *)filename API_DEPRECATED("Use -panel:validateURL:error: instead", macos(10.0,10.6));
@end
#endif

NS_ASSUME_NONNULL_END
