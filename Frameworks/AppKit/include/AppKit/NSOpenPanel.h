#import <AppKit/NSSavePanel.h>

NS_ASSUME_NONNULL_BEGIN

/// A panel that asks for files or folders to open.
@interface NSOpenPanel : NSSavePanel

/// The files chosen.
@property (readonly, copy) NSArray<NSURL *> *URLs;
/// Whether an alias chosen gives the file it points to.
@property BOOL resolvesAliases;
/// Whether more than one item may be chosen.
@property BOOL allowsMultipleSelection;
/// Whether files may be chosen.
@property BOOL canChooseFiles;
/// Whether folders may be chosen.
@property BOOL canChooseDirectories;
/// Whether conflicting versions of cloud files are resolved.
@property BOOL canResolveUbiquitousConflicts;
/// Whether cloud files are downloaded when chosen.
@property BOOL canDownloadUbiquitousContents;
/// Whether the accessory view is shown.
@property (getter=isAccessoryViewDisclosed) BOOL accessoryViewDisclosed;

@end

/// The way to make an open panel.
@interface NSOpenPanel (NSOpenPanelFactory)
/// A new open panel.
+ (NSOpenPanel *)openPanel NS_SWIFT_NAME(openPanel());
@end

@interface NSOpenPanel (NSDeprecated)
/// The paths chosen.
- (NSArray *)filenames API_DEPRECATED("", macos(10.0,10.6));
/// Runs the panel for a window and sends the delegate the answer.
- (void)beginSheetForDirectory:(nullable NSString *)path file:(nullable NSString *)name types:(nullable NSArray *)fileTypes modalForWindow:(nullable NSWindow *)docWindow modalDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo API_DEPRECATED("", macos(10.0,10.6));
/// Runs the panel on its own and sends the delegate the answer.
- (void)beginForDirectory:(nullable NSString *)path file:(nullable NSString *)name types:(nullable NSArray *)fileTypes modelessDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo API_DEPRECATED("", macos(10.0,10.6));
/// Runs the panel in a folder for some types.
- (NSInteger)runModalForDirectory:(nullable NSString *)path file:(nullable NSString *)name types:(nullable NSArray *)fileTypes API_DEPRECATED("", macos(10.0,10.6));
/// Runs the panel for some types.
- (NSInteger)runModalForTypes:(nullable NSArray *)fileTypes API_DEPRECATED("", macos(10.0,10.6));
@end

NS_ASSUME_NONNULL_END
