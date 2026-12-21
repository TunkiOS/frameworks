#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSImage, NSColor, NSRunningApplication, NSWorkspaceOpenConfiguration, UTType, NSAppleEventDescriptor;

NS_ASSUME_NONNULL_BEGIN

/// The system's services for files and applications: opening, finding the
/// application for a file, icons, the trash and the running applications.
/// On macOS it asks Launch Services.
@interface NSWorkspace : NSObject

/// The shared workspace.
@property (class, readonly, strong) NSWorkspace *sharedWorkspace NS_SWIFT_NAME(shared);
/// The center the workspace's notifications are posted to.
@property (readonly, strong) NSNotificationCenter *notificationCenter;
/// Opens a URL with its default application; whether it was opened.
- (BOOL)openURL:(NSURL *)url NS_SWIFT_NAME(open(_:));
/// Opens a URL with its default application, then calls the handler.
- (void)openURL:(NSURL *)url configuration:(NSWorkspaceOpenConfiguration *)configuration completionHandler:(void (^ _Nullable)(NSRunningApplication *_Nullable app, NSError *_Nullable error))completionHandler NS_SWIFT_NAME(open(_:configuration:completionHandler:));
/// Opens URLs with an application, then calls the handler.
- (void)openURLs:(NSArray<NSURL *> *)urls withApplicationAtURL:(NSURL *)applicationURL configuration:(NSWorkspaceOpenConfiguration *)configuration completionHandler:(void (^ _Nullable)(NSRunningApplication *_Nullable app, NSError *_Nullable error))completionHandler NS_SWIFT_NAME(open(_:withApplicationAt:configuration:completionHandler:));
/// Launches an application, then calls the handler.
- (void)openApplicationAtURL:(NSURL *)applicationURL configuration:(NSWorkspaceOpenConfiguration *)configuration completionHandler:(void (^ _Nullable)(NSRunningApplication *_Nullable app, NSError *_Nullable error))completionHandler;
/// Shows a file in the file viewer.
- (BOOL)selectFile:(nullable NSString *)fullPath inFileViewerRootedAtPath:(NSString *)rootFullPath;
/// Shows files in the file viewer.
- (void)activateFileViewerSelectingURLs:(NSArray<NSURL *> *)fileURLs;
/// Shows the results of a search; there is no search window here.
- (BOOL)showSearchResultsForQueryString:(NSString *)queryString;
/// Tells the workspace a folder changed; nothing needs telling here.
- (void)noteFileSystemChanged:(NSString *)path;
/// Whether a path is a folder shown as one file.
- (BOOL)isFilePackageAtPath:(NSString *)fullPath;
/// The icon of a file.
- (NSImage *)iconForFile:(NSString *)fullPath;
/// The icon of some files.
- (nullable NSImage *)iconForFiles:(NSArray<NSString *> *)fullPaths;
/// The icon of a type of file.
- (NSImage *)iconForContentType:(UTType *)contentType NS_SWIFT_NAME(icon(for:));
/// Sets a file's icon; icons cannot be written here.
- (BOOL)setIcon:(nullable NSImage *)image forFile:(NSString *)fullPath options:(NSWorkspaceIconCreationOptions)options;
/// The names of the file labels.
@property (readonly, copy) NSArray<NSString *> *fileLabels;
/// The colours of the file labels.
@property (readonly, copy) NSArray<NSColor *> *fileLabelColors API_UNAVAILABLE(macCatalyst);
/// Moves files to the trash, then gives the handler where they went.
- (void)recycleURLs:(NSArray<NSURL *> *)URLs completionHandler:(void (^ _Nullable)(NSDictionary<NSURL *, NSURL *> * newURLs, NSError * _Nullable error))handler NS_SWIFT_NAME(recycle(_:completionHandler:));
/// Copies files next to themselves, then gives the handler the copies.
- (void)duplicateURLs:(NSArray<NSURL *> *)URLs completionHandler:(void (^ _Nullable)(NSDictionary<NSURL *, NSURL *> * newURLs, NSError * _Nullable error))handler NS_SWIFT_NAME(duplicate(_:completionHandler:));
/// What a path's file system is.
- (BOOL)getFileSystemInfoForPath:(NSString *)fullPath isRemovable:(nullable BOOL *)removableFlag isWritable:(nullable BOOL *)writableFlag isUnmountable:(nullable BOOL *)unmountableFlag description:(NSString * _Nullable * _Nullable)description type:(NSString * _Nullable * _Nullable)fileSystemType;
/// Unmounts a volume by path.
- (BOOL)unmountAndEjectDeviceAtPath:(NSString *)path;
/// Unmounts a volume.
- (BOOL)unmountAndEjectDeviceAtURL:(NSURL *)url error:(NSError **)error;
/// Asks for more time before the system powers off; none is given here.
- (NSInteger)extendPowerOffBy:(NSInteger)requested;
/// Hides the other applications; only this one's windows are known here.
- (void)hideOtherApplications;
/// The application of a bundle identifier.
- (nullable NSURL *)URLForApplicationWithBundleIdentifier:(NSString *)bundleIdentifier NS_SWIFT_NAME(urlForApplication(withBundleIdentifier:));
/// Every application of a bundle identifier.
- (NSArray<NSURL *> *)URLsForApplicationsWithBundleIdentifier:(NSString *)bundleIdentifier NS_SWIFT_NAME(urlsForApplications(withBundleIdentifier:));
/// The default application for a URL.
- (nullable NSURL *)URLForApplicationToOpenURL:(NSURL *)url NS_SWIFT_NAME(urlForApplication(toOpen:));
/// The applications that can open a URL.
- (NSArray<NSURL *> *)URLsForApplicationsToOpenURL:(NSURL *)url NS_SWIFT_NAME(urlsForApplications(toOpen:));
/// Makes an application the default for the type of a file.
- (void)setDefaultApplicationAtURL:(NSURL *)applicationURL toOpenContentTypeOfFileAtURL:(NSURL *)url completionHandler:(void (^_Nullable)(NSError *_Nullable error))completionHandler NS_SWIFT_NAME(setDefaultApplication(at:toOpenContentTypeOfFileAt:completion:));
/// Makes an application the default for a URL scheme.
- (void)setDefaultApplicationAtURL:(NSURL *)applicationURL toOpenURLsWithScheme:(NSString *)urlScheme completionHandler:(void (^_Nullable)(NSError *_Nullable error))completionHandler NS_SWIFT_NAME(setDefaultApplication(at:toOpenURLsWithScheme:completion:));
/// Makes an application the default for one file.
- (void)setDefaultApplicationAtURL:(NSURL *)applicationURL toOpenFileAtURL:(NSURL *)url completionHandler:(void (^_Nullable)(NSError *_Nullable error))completionHandler NS_SWIFT_NAME(setDefaultApplication(at:toOpenFileAt:completion:));
/// The default application for a type.
- (nullable NSURL *)URLForApplicationToOpenContentType:(UTType *)contentType NS_SWIFT_NAME(urlForApplication(toOpen:));
/// The applications that can open a type.
- (NSArray<NSURL *> *)URLsForApplicationsToOpenContentType:(UTType *)contentType NS_SWIFT_NAME(urlsForApplications(toOpen:));
/// Makes an application the default for a type.
- (void)setDefaultApplicationAtURL:(NSURL *)applicationURL toOpenContentType:(UTType *)contentType completionHandler:(void (^_Nullable)(NSError *_Nullable error))completionHandler NS_SWIFT_NAME(setDefaultApplication(at:toOpen:completion:));
/// The active application.
@property (nullable, readonly, strong) NSRunningApplication *frontmostApplication;
/// The application that owns the menu bar.
@property (nullable, readonly, strong) NSRunningApplication *menuBarOwningApplication;

@end

/// How the workspace opens URLs and applications.
NS_SWIFT_NAME(NSWorkspace.OpenConfiguration)
@interface NSWorkspaceOpenConfiguration : NSObject <NSCopying>
/// Whether the user may be asked, as to allow an application from the internet.
@property BOOL promptsUserIfNeeded;
/// Whether what is opened is added to the recent items.
@property BOOL addsToRecentItems;
/// Whether the application is made active.
@property BOOL activates;
/// Whether the application is hidden.
@property BOOL hides;
/// Whether the other applications are hidden.
@property BOOL hidesOthers;
/// Whether the files are opened to be printed.
@property (getter=isForPrinting) BOOL forPrinting;
/// Whether a new copy of the application is launched even when one runs.
@property BOOL createsNewApplicationInstance;
/// Whether another version of the application that runs may be used.
@property BOOL allowsRunningApplicationSubstitution;
/// The arguments the application is launched with.
@property (copy) NSArray<NSString *> *arguments;
/// The environment the application is launched with.
@property (copy) NSDictionary<NSString *, NSString *> *environment;
/// The Apple event sent to the application.
@property (strong, nullable) NSAppleEventDescriptor *appleEvent;
/// The architecture the application is launched for, CPU_TYPE_ANY for its own choice.
@property cpu_type_t architecture;
/// Whether an http URL opens only in an application that claims it.
@property BOOL requiresUniversalLinks;
@end

/// The way to make an open configuration.
@interface NSWorkspaceOpenConfiguration (NSWorkspaceOpenConfigurationFactory)
/// A configuration with the defaults.
+ (instancetype)configuration;
@end

@interface NSWorkspace (NSWorkspaceRunningApplications)
/// The applications running for this user.
@property (readonly, copy) NSArray<NSRunningApplication *> *runningApplications;
@end

NS_ASSUME_NONNULL_END
