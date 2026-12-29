#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <CoreServices/CoreServices.h>

// The Apple event an application launched with no files gets: open
// application. AppKit installs its handler for it as launching starts, in
// place of any the program installed before, and sends the event before
// launching is done. A handler the program installs meanwhile, as it is told
// launching will finish, is the one called then, in place of AppKit's.
// NSApplication sends these two messages from -finishLaunching and before it
// tells that launching finished.

@interface NSApplication (LaunchEvent)
- (void)_compatInstallOpenApplicationHandler;
- (void)_compatSendOpenApplicationEvent;
@end

/// AppKit's handler: the delegate is asked whether an untitled file is opened, and then to open it.
static OSErr openApplication(const AppleEvent *event, AppleEvent *reply, SRefCon context) {
    NSApplication *application = NSApp;
    id<NSApplicationDelegate> delegate = application.delegate;
    BOOL opens = ![delegate respondsToSelector:@selector(applicationShouldOpenUntitledFile:)]
        || [delegate applicationShouldOpenUntitledFile:application];
    if (opens && [delegate respondsToSelector:@selector(applicationOpenUntitledFile:)]) {
        [delegate applicationOpenUntitledFile:application];
    }
    return noErr;
}

@implementation NSApplication (LaunchEvent)

- (void)_compatInstallOpenApplicationHandler {
    AEInstallEventHandler(kCoreEventClass, kAEOpenApplication, openApplication, 0, false);
}

- (void)_compatSendOpenApplicationEvent {
    AEEventHandlerUPP handler = NULL;
    SRefCon context = 0;
    if (AEGetEventHandler(kCoreEventClass, kAEOpenApplication, &handler, &context, false) != noErr || !handler) { return; }
    // To this process: kCurrentProcess.
    ProcessSerialNumber process = { 0, 2 };
    AEAddressDesc target;
    if (AECreateDesc(typeProcessSerialNumber, &process, sizeof process, &target) != noErr) { return; }
    AppleEvent event, reply;
    AEInitializeDesc(&reply);
    if (AECreateAppleEvent(kCoreEventClass, kAEOpenApplication, &target, kAutoGenerateReturnID, kAnyTransactionID, &event) == noErr) {
        handler(&event, &reply, context);
        AEDisposeDesc(&event);
        AEDisposeDesc(&reply);
    }
    AEDisposeDesc(&target);
}

@end

#endif
