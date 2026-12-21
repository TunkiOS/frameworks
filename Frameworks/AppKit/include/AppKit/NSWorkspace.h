#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSImage, NSColor, NSRunningApplication, NSWorkspaceOpenConfiguration, UTType, NSAppleEventDescriptor, NSScreen, NSView;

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

/// The pictures on the desktops of the screens.
@interface NSWorkspace (NSDesktopImages)
/// Sets the picture of a screen's desktop; fails when the file cannot be read.
- (BOOL)setDesktopImageURL:(NSURL *)url forScreen:(NSScreen *)screen options:(NSDictionary<NSWorkspaceDesktopImageOptionKey, id> *)options error:(NSError **)error;
/// The picture on a screen's desktop.
- (nullable NSURL *)desktopImageURLForScreen:(NSScreen *)screen;
/// How the picture on a screen's desktop is drawn.
- (nullable NSDictionary<NSWorkspaceDesktopImageOptionKey, id> *)desktopImageOptionsForScreen:(NSScreen *)screen;
@end

/// Permission to change files that need an administrator.
NS_SWIFT_NAME(NSWorkspace.Authorization)
@interface NSWorkspaceAuthorization : NSObject
@end

/// Asking for permission to change protected files.
@interface NSWorkspace (NSWorkspaceAuthorization)
/// Asks for permission of a kind; the handler is given it or the reason it was refused.
- (void)requestAuthorizationOfType:(NSWorkspaceAuthorizationType)type completionHandler:(void (^)(NSWorkspaceAuthorization * _Nullable authorization, NSError * _Nullable error))completionHandler NS_SWIFT_NAME(requestAuthorization(to:completionHandler:));
@end

/// A file manager that acts with a permission.
@interface NSFileManager (NSWorkspaceAuthorization)
/// A file manager of its own that acts with the permission.
+ (instancetype)fileManagerWithAuthorization:(NSWorkspaceAuthorization *)authorization;
@end

/// The display settings of accessibility the user chose.
@interface NSWorkspace (NSWorkspaceAccessibilityDisplay)
/// Whether contrast is to be raised.
@property (readonly) BOOL accessibilityDisplayShouldIncreaseContrast;
/// Whether things are to be told apart by more than colour.
@property (readonly) BOOL accessibilityDisplayShouldDifferentiateWithoutColor;
/// Whether translucent surfaces are to be made opaque.
@property (readonly) BOOL accessibilityDisplayShouldReduceTransparency;
/// Whether motion is to be reduced.
@property (readonly) BOOL accessibilityDisplayShouldReduceMotion;
/// Whether colours are shown inverted.
@property (readonly) BOOL accessibilityDisplayShouldInvertColors;
@end

/// The assistive technologies running.
@interface NSWorkspace (NSWorkspaceAccessibility)
/// Whether VoiceOver is on.
@property (readonly, getter=isVoiceOverEnabled) BOOL voiceOverEnabled;
/// Whether Switch Control is on.
@property (readonly, getter=isSwitchControlEnabled) BOOL switchControlEnabled;
@end

/// The older ways to open files, launch applications and ask about types.
@interface NSWorkspace (NSDeprecated)
/// Opens a file with its default application.
- (BOOL)openFile:(NSString *)fullPath;
/// Opens a file with the application of a name or path, or its default one.
- (BOOL)openFile:(NSString *)fullPath withApplication:(nullable NSString *)appName;
/// Opens a file with an application, bringing it forward when the flag is set.
- (BOOL)openFile:(NSString *)fullPath withApplication:(nullable NSString *)appName andDeactivate:(BOOL)flag;
/// Launches the application of a name or path.
- (BOOL)launchApplication:(NSString *)appName;
/// Launches the application at the URL and answers its process.
- (nullable NSRunningApplication *)launchApplicationAtURL:(NSURL *)url options:(NSWorkspaceLaunchOptions)options configuration:(NSDictionary<NSWorkspaceLaunchConfigurationKey, id> *)configuration error:(NSError **)error;
/// Opens the URL with its default application and answers its process.
- (nullable NSRunningApplication *)openURL:(NSURL *)url options:(NSWorkspaceLaunchOptions)options configuration:(NSDictionary<NSWorkspaceLaunchConfigurationKey, id> *)configuration error:(NSError **)error;
/// Opens the URLs with the application at a URL and answers its process.
- (nullable NSRunningApplication *)openURLs:(NSArray<NSURL *> *)urls withApplicationAtURL:(NSURL *)applicationURL options:(NSWorkspaceLaunchOptions)options configuration:(NSDictionary<NSWorkspaceLaunchConfigurationKey, id> *)configuration error:(NSError **)error;
/// Launches the application of a name or path; the flags are not used.
- (BOOL)launchApplication:(NSString *)appName showIcon:(BOOL)showIcon autolaunch:(BOOL)autolaunch;
/// The path of the application of a name.
- (nullable NSString *)fullPathForApplication:(NSString *)appName;
/// The path of the application of a bundle identifier.
- (nullable NSString *)absolutePathForAppBundleWithIdentifier:(NSString *)bundleIdentifier NS_SWIFT_NAME(absolutePathForApplication(withBundleIdentifier:));
/// Launches the application of a bundle identifier.
- (BOOL)launchAppWithBundleIdentifier:(NSString *)bundleIdentifier options:(NSWorkspaceLaunchOptions)options additionalEventParamDescriptor:(nullable NSAppleEventDescriptor *)descriptor launchIdentifier:(NSNumber * _Nullable * _Nullable)identifier NS_SWIFT_NAME(launchApplication(withBundleIdentifier:options:additionalEventParamDescriptor:launchIdentifier:));
/// Opens the URLs with the application of a bundle identifier, or their default ones.
- (BOOL)openURLs:(NSArray<NSURL *> *)urls withAppBundleIdentifier:(nullable NSString *)bundleIdentifier options:(NSWorkspaceLaunchOptions)options additionalEventParamDescriptor:(nullable NSAppleEventDescriptor *)descriptor launchIdentifiers:(NSArray<NSNumber *> * _Nullable * _Nullable)identifiers;
/// Opens a file with its default application.
- (BOOL)openTempFile:(NSString *)fullPath;
/// Nothing to do: applications are found when asked for.
- (void)findApplications;
/// Nothing to do: defaults are read when used.
- (void)noteUserDefaultsChanged;
/// Nothing is animated.
- (void)slideImage:(NSImage *)image from:(NSPoint)fromPoint to:(NSPoint)toPoint;
/// Nothing to do: volumes are mounted by the system.
- (void)checkForRemovableMedia;
/// Nothing to do: changes are seen without being told.
- (void)noteFileSystemChanged;
/// Always NO: changes are not tracked.
- (BOOL)fileSystemChanged;
/// Always NO: changes are not tracked.
- (BOOL)userDefaultsChanged;
/// The paths of the removable volumes mounted.
- (nullable NSArray *)mountNewRemovableMedia;
/// A description of the frontmost application.
- (nullable NSDictionary *)activeApplication;
/// The paths of the volumes mounted.
- (nullable NSArray *)mountedLocalVolumePaths;
/// The paths of the removable volumes mounted.
- (nullable NSArray *)mountedRemovableMedia;
/// Descriptions of the regular applications running.
- (nullable NSArray *)launchedApplications;
/// Opens a file with its default application; the image is not animated.
- (BOOL)openFile:(NSString *)fullPath fromImage:(nullable NSImage *)image at:(NSPoint)point inView:(nullable NSView *)view;
/// Moves, copies, links, duplicates, destroys or recycles files of a folder.
- (BOOL)performFileOperation:(NSWorkspaceFileOperationName)operation source:(NSString *)source destination:(NSString *)destination files:(NSArray *)files tag:(nullable NSInteger *)tag;
/// The application that opens a file and the file's extension.
- (BOOL)getInfoForFile:(NSString *)fullPath application:(NSString * _Nullable * _Nullable)appName type:(NSString * _Nullable * _Nullable)type;
/// The icon of a type given by extension, identifier or four-character code.
- (NSImage *)iconForFileType:(NSString *)fileType;
/// The type identifier of a file.
- (nullable NSString *)typeOfFile:(NSString *)absoluteFilePath error:(NSError **)outError;
/// The description of a type for the user.
- (nullable NSString *)localizedDescriptionForType:(NSString *)typeName;
/// The extension files of a type usually have.
- (nullable NSString *)preferredFilenameExtensionForType:(NSString *)typeName;
/// Whether files with an extension may be of a type.
- (BOOL)filenameExtension:(NSString *)filenameExtension isValidForType:(NSString *)typeName;
/// Whether one type is a kind of another.
- (BOOL)type:(NSString *)firstTypeName conformsToType:(NSString *)secondTypeName;
@end

NS_ASSUME_NONNULL_END
