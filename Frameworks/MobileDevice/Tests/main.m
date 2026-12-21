// Tests for MobileDevice, written as a C client would use it, run against the
// mock libimobiledevice (MockLibimobiledevice.c).

#import <Foundation/Foundation.h>
#import <MobileDevice/MobileDevice.h>
#import <dlfcn.h>

extern int MockSetCount(void), MockRemoveCount(void), MockSSLCount(void);
extern const char *MockLastSet(void), *MockLastPosted(void);

static int passed, failed;
#define CHECK(cond) do { if (cond) passed++; else { failed++; printf("FAIL %s:%d %s\n", __FILE__, __LINE__, #cond); } } while (0)

static void spin(BOOL (^done)(void)) {
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow:5];
    while (!done() && [limit timeIntervalSinceNow] > 0)
        [NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.02]];
}

static void common(void) {
    NSString *text = CFBridgingRelease(AMDCopyErrorText(kAMDNotConnectedError));
    CHECK([text isEqual:@"MobileDevice error 0xe800000b"]);
    uint8_t enabled = 0;
    CHECK(AMSIsSyncServicesEnabled(&enabled) == 0 && enabled == 1);
    CFDictionaryRef info = NULL;
    CHECK(AMSGetDataClassInfoForTarget(0, &info) == 3);
    CHECK(AMSGetDataClassInfoForTarget(1, &info) == 0 && info && CFDictionaryGetCount(info) == 0);
    if (info) CFRelease(info);
    // The backups in the home folder's MobileSync folder, by their Info.plist.
    NSString *home = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString];
    NSString *backups = [home stringByAppendingPathComponent:@"Library/Application Support/MobileSync/Backup"];
    setenv("HOME", home.fileSystemRepresentation, 1);
    CFArrayRef sources = NULL;
    CHECK(AMSCopySourcesForRestoreCompatibleWith(1, &sources) == 0 && sources && CFArrayGetCount(sources) == 0);
    if (sources) CFRelease(sources);
    NSString *backup = [backups stringByAppendingPathComponent:@"MOCKUDID0001"];
    [NSFileManager.defaultManager createDirectoryAtPath:backup withIntermediateDirectories:YES attributes:nil error:NULL];
    [@{@"Device Name": @"Mock Phone"} writeToFile:[backup stringByAppendingPathComponent:@"Info.plist"] atomically:YES];
    [NSFileManager.defaultManager createDirectoryAtPath:[backups stringByAppendingPathComponent:@"empty"] withIntermediateDirectories:YES attributes:nil error:NULL];
    sources = NULL;
    CHECK(AMSCopySourcesForRestoreCompatibleWith(1, &sources) == 0 && sources && CFArrayGetCount(sources) == 1);
    CHECK(sources && [((__bridge NSArray *)sources).firstObject[@"Device Name"] isEqual:@"Mock Phone"]);
    if (sources) CFRelease(sources);
    [NSFileManager.defaultManager removeItemAtPath:home error:NULL];
    // A backup with no device attached.
    CHECK(AMSBackupWithOptions(1, CFSTR("MOCKUDID0001"), NULL, 0, NULL, NULL) == 3);
    // Every capability matches (the call has no declaration).
    intptr_t (*checkCapabilities)(intptr_t, intptr_t, intptr_t, intptr_t, CFDictionaryRef *, intptr_t) = dlsym(RTLD_DEFAULT, "AMDeviceSecureCheckCapabilitiesMatch");
    CFDictionaryRef capabilities = NULL;
    CHECK(checkCapabilities && checkCapabilities(0, 0, 0, 0, &capabilities, 0) == 0);
    CHECK(capabilities && [((__bridge NSDictionary *)capabilities)[@"CapabilitiesMatch"] isEqual:@YES]);
    if (capabilities) CFRelease(capabilities);
    // A call looked up by name before the framework will do anything.
    CHECK(dlsym(RTLD_DEFAULT, "AMDeviceActivate") != NULL);
    CHECK(dlsym(RTLD_DEFAULT, "AMRestoreRegisterForDeviceNotifications") != NULL);
}

typedef struct { int connected, disconnected; AMDeviceRef device; AMDeviceNotificationRef subscription; BOOL onMain; } Heard;

static void heard(const struct am_device_notification_callback_info *info, void *context) {
    Heard *state = context;
    if (info->msg == ADNCI_MSG_CONNECTED) { state->connected++; state->device = info->dev; }
    if (info->msg == ADNCI_MSG_DISCONNECTED) state->disconnected++;
    state->subscription = info->subscription;
    state->onMain = NSThread.isMainThread;
}

typedef struct { int calls; NSString *name; } Relayed;

static void relayed(CFStringRef name, void *context) {
    Relayed *state = context;
    state->name = [(__bridge NSString *)name copy];
    state->calls++;
}

typedef struct { int calls; AFCOperationRef operation; } Finished;
static Finished *finishedState;

static void finished(AFCConnectionRef connection, int code, AFCOperationRef operation) {
    (void)connection;
    CHECK(code == 1);
    finishedState->calls++;
    finishedState->operation = operation;
}

static void files(AMDeviceRef device) {
    AMDServiceConnectionRef service = NULL;
    CHECK(AMDeviceSecureStartService(device, CFSTR("com.apple.afc"), NULL, &service) == 0 && service);
    int socket = AMDServiceConnectionGetSocket(service);
    CHECK(socket >= 0);
    Finished results = {0};
    finishedState = &results;
    AFCConnectionRef connection = AFCConnectionCreate(NULL, socket, 0, finished, NULL);
    CHECK(connection && AFCConnectionIsValid(connection));
    CHECK(AFCConnectionGetFSBlockSize(connection) == 4096);

    AFCOperationRef list = AFCOperationCreateReadDirectory(NULL, CFSTR("/"), (void *)7);
    CHECK(AFCOperationGetContext(list) == (void *)7);
    CHECK(AFCOperationGetResultStatus(list) == 0xE8004016);
    CHECK(AFCConnectionProcessOperation(connection, list, 5) == 0);
    CHECK(AFCOperationGetResultStatus(list) == 0);
    NSArray *names = (__bridge NSArray *)AFCOperationGetResultObject(list);
    CHECK([names isEqual:(@[@".", @"..", @"a.txt"])]);

    AFCOperationRef info = AFCOperationCreateGetFileInfo(NULL, CFSTR("/a.txt"), NULL);
    CHECK(AFCConnectionProcessOperation(connection, info, 5) == 0);
    NSDictionary *record = (__bridge NSDictionary *)AFCOperationGetResultObject(info);
    CHECK([record[@"st_size"] isEqual:@"42"] && [record[@"st_ifmt"] isEqual:@"S_IFREG"]);

    AFCOperationRef missing = AFCOperationCreateRemovePath(NULL, CFSTR("/missing"), NULL);
    CHECK(AFCConnectionProcessOperation(connection, missing, 5) == 0);
    CHECK(AFCOperationGetResultStatus(missing) == 0xE8004008);

    AFCOperationRef made = AFCOperationCreateMakeDirectory(NULL, CFSTR("/new"), NULL);
    CHECK(AFCConnectionProcessOperation(connection, made, 5) == 0);
    CHECK(AFCOperationGetResultStatus(made) == 0);
    CHECK(AFCOperationGetResultObject(made) == kCFNull);

    AFCOperationRef open = AFCOperationCreateOpenFile(NULL, CFSTR("/a.txt"), 1, NULL);
    CHECK(AFCConnectionProcessOperation(connection, open, 5) == 0);
    AFCFileDescriptorRef file = (AFCFileDescriptorRef)AFCOperationGetResultObject(open);
    CHECK(file != NULL);
    uint8_t buffer[16] = {0};
    AFCOperationRef read = AFCFileDescriptorCreateReadOperation(file, buffer, NULL, sizeof buffer, NULL);
    CHECK(read && AFCConnectionProcessOperation(connection, read, 5) == 0);
    CHECK(memcmp(buffer, "hello", 5) == 0);
    NSData *data = (__bridge NSData *)AFCOperationGetResultObject(read);
    CHECK(data.length == 5);

    // Asynchronously, reported on the run loop it is scheduled on.
    AFCConnectionScheduleWithRunLoop(connection, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    AFCOperationRef later = AFCOperationCreateReadDirectory(NULL, CFSTR("/"), NULL);
    CHECK(AFCConnectionSubmitOperation(connection, later) == 0);
    spin(^BOOL { return results.calls > 0; });
    CHECK(results.calls == 1 && results.operation == later);
    CHECK(AFCOperationGetResultStatus(later) == 0);
    AFCConnectionUnscheduleFromRunLoop(connection, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);

    AFCConnectionInvalidate(connection);
    CHECK(!AFCConnectionIsValid(connection));
    CHECK(AFCConnectionSubmitOperation(connection, later) == (int)0xE800400B);
    CFTypeRef operations[] = { list, info, missing, made, open, read, later };
    for (size_t i = 0; i < sizeof operations / sizeof operations[0]; i++) CFRelease(operations[i]);
    CFRelease(connection);
    AMDServiceConnectionInvalidate(service);
    CFRelease(service);
}

static void proxy(AMDeviceRef device) {
    AMDServiceConnectionRef service = NULL;
    CHECK(AMDeviceSecureStartService(device, CFSTR("com.apple.mobile.notification_proxy"), NULL, &service) == 0);
    CHECK(MockSSLCount() == 1);
    Relayed state = {0};
    CHECK(AMDSecureListenForNotifications(service, relayed, &state, 0) == 0);
    CHECK(AMDSecurePostNotification(service, CFSTR("com.example.posted"), 0) == 0);
    CHECK(strcmp(MockLastPosted(), "com.example.posted") == 0);
    CHECK(AMDSecureObserveNotification(service, CFSTR("com.example.observed")) == 0);
    spin(^BOOL { return state.calls > 0; });
    CHECK(state.calls == 1 && [state.name isEqual:@"com.example.observed"]);
    AMDServiceConnectionInvalidate(service);
    CFRelease(service);
}

static void present(void) {
    Heard state = {0};
    AMDeviceNotificationRef subscription = NULL;
    CHECK(AMDeviceNotificationSubscribe(heard, 0, 0, &state, &subscription) == 0 && subscription);
    spin(^BOOL { return state.connected > 0; });
    CHECK(state.connected == 1);
    CHECK(state.onMain);
    CHECK(state.subscription == subscription);
    AMDeviceRef device = state.device;
    CHECK(device != NULL);
    CHECK(AMDeviceIsValid(device) == 1);
    CHECK(AMDeviceGetInterfaceType(device) == 1);
    CHECK(AMDeviceGetConnectionID(device) != 0);
    NSString *udid = CFBridgingRelease(AMDeviceCopyDeviceIdentifier(device));
    CHECK([udid isEqual:@"MOCKUDID0001"]);

    // Before connecting, nothing works; the order is connect, validate, session.
    CHECK(AMDeviceCopyValue(device, NULL, CFSTR("DeviceName")) == NULL);
    CHECK(AMDeviceStartSession(device) == kAMDNotConnectedError);
    CHECK(AMDeviceConnect(device) == 0);
    CHECK(AMDeviceConnect(device) == 0);
    CHECK(AMDeviceValidatePairing(device) == 0);
    NSString *name = CFBridgingRelease(AMDeviceCopyValue(device, NULL, CFSTR("DeviceName")));
    CHECK([name isEqual:@"Mock Phone"]);
    CHECK(AMDeviceCopyValue(device, NULL, CFSTR("Missing")) == NULL);
    NSDictionary *all = CFBridgingRelease(AMDeviceCopyValue(device, NULL, NULL));
    CHECK([all[@"DeviceName"] isEqual:@"Mock Phone"]);
    CFErrorRef error = (CFErrorRef)0x1;
    NSString *again = CFBridgingRelease(AMDeviceCopyValueWithError(device, NULL, CFSTR("DeviceName"), &error));
    CHECK([again isEqual:@"Mock Phone"] && error == NULL);

    CHECK(AMDeviceSetValue(device, CFSTR("com.apple.mobile.sync"), CFSTR("Key"), CFSTR("v")) == 0);
    CHECK(MockSetCount() == 1 && strstr(MockLastSet(), "com.apple.mobile.sync/Key=") == MockLastSet() && strstr(MockLastSet(), "<string>v</string>"));
    CHECK(AMDeviceRemoveValue(device, CFSTR("com.apple.mobile.sync"), CFSTR("Key")) == 0 && MockRemoveCount() == 1);

    // Services need a session.
    AMDServiceConnectionRef service = NULL;
    CHECK(AMDeviceSecureStartService(device, CFSTR("com.apple.afc"), NULL, &service) == kAMDSessionInactiveError);
    CHECK(AMDeviceStopSession(device) == kAMDSessionInactiveError);
    CHECK(AMDeviceStartSession(device) == 0);
    CHECK(AMDeviceSecureStartService(device, CFSTR("com.example.nothing"), NULL, &service) == kAMDStartServiceError);

    files(device);
    proxy(device);

    CFDictionaryRef applications = NULL;
    CHECK(AMDeviceLookupApplications(device, NULL, &applications) == 0 && applications);
    CHECK(applications && [((__bridge NSDictionary *)applications)[@"com.example.app"][@"CFBundleName"] isEqual:@"Example"]);
    if (applications) CFRelease(applications);

    CFTypeRef assertion = NULL;
    CHECK(AMDevicePowerAssertionCreate(device, CFSTR("t"), CFSTR("n"), 1, NULL, &assertion) == 0 && assertion);
    if (assertion) CFRelease(assertion);
    uint32_t flags = 9;
    CHECK(AMDeviceGetWirelessBuddyFlags(device, &flags) == 0 && flags == 0);
    CFDataRef token = (CFDataRef)0x1;
    CHECK(AMDeviceCreateWakeupToken(device, NULL, &token) == kAMDUndefinedError && token == NULL);

    CHECK(AMDeviceStopSession(device) == 0);
    CHECK(AMDeviceDisconnect(device) == 0);

    // A second subscriber hears of the device already there.
    Heard second = {0};
    AMDeviceNotificationRef secondSubscription = NULL;
    CHECK(AMDeviceNotificationSubscribe(heard, 0, 0, &second, &secondSubscription) == 0);
    spin(^BOOL { return second.connected > 0; });
    CHECK(second.connected == 1 && second.device == device);
    CHECK(AMDeviceNotificationUnsubscribe(secondSubscription) == 0);
    CHECK(AMDeviceNotificationUnsubscribe(secondSubscription) == kAMDInvalidArgumentError);
    CHECK(AMDeviceNotificationUnsubscribe(subscription) == 0);
}

int main(int argc, char **argv) {
    @autoreleasepool {
        common();
        present();
    }
    printf("%d passed, %d failed\n", passed, failed);
    return failed != 0;
}
