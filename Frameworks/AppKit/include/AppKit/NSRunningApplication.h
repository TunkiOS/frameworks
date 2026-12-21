#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSImage;

NS_ASSUME_NONNULL_BEGIN

/// A process running an application, found by its process identifier.
@interface NSRunningApplication : NSObject

/// Whether the process has ended.
@property (readonly, getter=isTerminated) BOOL terminated;
/// Whether the application has finished launching.
@property (readonly, getter=isFinishedLaunching) BOOL finishedLaunching;
/// Whether the application is hidden.
@property (readonly, getter=isHidden) BOOL hidden;
/// Whether the application is the active one.
@property (readonly, getter=isActive) BOOL active;
/// Whether the application owns the menu bar.
@property (readonly) BOOL ownsMenuBar;
/// Whether the application shows in the Dock and has a menu bar.
@property (readonly) NSApplicationActivationPolicy activationPolicy;
/// The application's name.
@property (nullable, readonly, copy) NSString *localizedName;
/// The identifier of the application's bundle.
@property (nullable, readonly, copy) NSString *bundleIdentifier;
/// The location of the application's bundle.
@property (nullable, readonly, copy) NSURL *bundleURL;
/// The location of the program the process runs.
@property (nullable, readonly, copy) NSURL *executableURL;
/// The process identifier.
@property (readonly) pid_t processIdentifier;
/// When the process started.
@property (nullable, readonly, copy) NSDate *launchDate;
/// The application's icon.
@property (nullable, readonly, strong) NSImage *icon;
/// The architecture the process runs, as a Mach-O CPU type.
@property (readonly) NSInteger executableArchitecture;
/// Hides the application; only this process can be hidden here.
- (BOOL)hide;
/// Shows the application; only this process can be shown here.
- (BOOL)unhide;
/// Makes the application active after another; only this process can be activated here.
- (BOOL)activateFromApplication:(NSRunningApplication *)application options:(NSApplicationActivationOptions)options NS_SWIFT_NAME(activate(from:options:));
/// Makes the application active; only this process can be activated here.
- (BOOL)activateWithOptions:(NSApplicationActivationOptions)options;
/// Asks the process to end.
- (BOOL)terminate;
/// Ends the process.
- (BOOL)forceTerminate;
/// The running processes of a bundle identifier.
+ (NSArray<NSRunningApplication *> *)runningApplicationsWithBundleIdentifier:(NSString *)bundleIdentifier;
/// The running application of this process.
@property (class, readonly, strong) __kindof NSRunningApplication *currentApplication;
/// Ends the applications that may be ended without asking; there are none here.
+ (void)terminateAutomaticallyTerminableApplications;

@end

/// The way to find a running application.
@interface NSRunningApplication (NSRunningApplicationFactory)
/// The application a process runs, nil when there is no such process.
+ (nullable instancetype)runningApplicationWithProcessIdentifier:(pid_t)pid;
@end

NS_ASSUME_NONNULL_END
