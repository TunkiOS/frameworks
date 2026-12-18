// Tests for MobileWiFi, written as a C client would use it, against the mock
// platform library (MockPlatform.c). Run as:  tests <mock library> [nowifi]

#import <Foundation/Foundation.h>
#import <MobileWiFi/MobileWiFi.h>

extern void MockReset(void);
extern int MockScanCount(void), MockJoinCount(void), MockPowerChanges(void);
extern const char *MockLastJoinSSID(void), *MockLastJoinPassphrase(void), *MockLastScanInterface(void);
extern void MockSetPowered(int on);

static int passed, failed;
#define CHECK(cond) do { if (cond) passed++; else { failed++; printf("FAIL %s:%d %s\n", __FILE__, __LINE__, #cond); } } while (0)

typedef struct { int calls; int error; long count; BOOL onMain; NSArray *networks; WiFiNetworkRef joined; WiFiDeviceClientRef device; } Outcome;

static void scanned(WiFiDeviceClientRef device, CFArrayRef networks, int error, void *context) {
    Outcome *outcome = context;
    outcome->calls++;
    outcome->error = error;
    outcome->device = device;
    outcome->count = networks ? CFArrayGetCount(networks) : -1;
    outcome->onMain = NSThread.isMainThread;
    outcome->networks = networks ? [(__bridge NSArray *)networks copy] : nil;
}

static void associated(WiFiDeviceClientRef device, WiFiNetworkRef network, int error, void *context) {
    Outcome *outcome = context;
    outcome->calls++;
    outcome->error = error;
    outcome->device = device;
    outcome->joined = network;
}

static void spin(Outcome *outcome, int want) {
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow:5];
    while (outcome->calls < want && [limit timeIntervalSinceNow] > 0)
        [NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.02]];
}

static NSString *ssidOf(id network) { return (__bridge NSString *)WiFiNetworkGetSSID((__bridge WiFiNetworkRef)network); }

static void networks(void) {
    NSDictionary *record = @{@"SSID_STR": @"Quay", @"CAPABILITIES": @0x11};
    WiFiNetworkRef quay = WiFiNetworkCreate(NULL, (__bridge CFDictionaryRef)record);
    CHECK(quay != NULL);
    CHECK([(__bridge NSString *)WiFiNetworkGetSSID(quay) isEqual:@"Quay"]);
    CHECK(WiFiNetworkRequiresPassword(quay));
    CHECK(WiFiNetworkCopyPassword(quay) == NULL);
    CHECK(WiFiNetworkSetPassword(quay, CFSTR("made up")));
    NSString *password = CFBridgingRelease(WiFiNetworkCopyPassword(quay));
    CHECK([password isEqual:@"made up"]);
    WiFiNetworkRemovePassword(quay);
    CHECK(WiFiNetworkCopyPassword(quay) == NULL);
    NSDictionary *copy = CFBridgingRelease(WiFiNetworkCopyRecord(quay));
    CHECK([copy isEqual:record]);

    CHECK(WiFiNetworkGetAssociationDate(quay, 0) == NULL);
    NSDate *date = [NSDate dateWithTimeIntervalSinceReferenceDate:1000];
    WiFiNetworkSetAssociationDate(quay, 0, (__bridge CFDateRef)date);
    CHECK([date isEqual:(__bridge NSDate *)WiFiNetworkGetAssociationDate(quay, 0)]);
    CHECK(WiFiNetworkGetAssociationDate(quay, 1) == NULL);
    WiFiNetworkSetAssociationDate(quay, 1, (__bridge CFDateRef)date);
    CHECK(WiFiNetworkGetAssociationDate(quay, 1) != NULL);
    WiFiNetworkSetAssociationDate(quay, 0, NULL);
    CHECK(WiFiNetworkGetAssociationDate(quay, 0) == NULL);
    CFRelease(quay);

    WiFiNetworkRef pier = WiFiNetworkCreate(NULL, (__bridge CFDictionaryRef)@{@"SSID_STR": @"Pier", @"CAPABILITIES": @1});
    CHECK(!WiFiNetworkRequiresPassword(pier));
    CFRelease(pier);
    WiFiNetworkRef secured = WiFiNetworkCreate(NULL, (__bridge CFDictionaryRef)@{@"SSID_STR": @"Suites", @"RSN_IE": @{}});
    CHECK(WiFiNetworkRequiresPassword(secured));
    CFRelease(secured);
    WiFiNetworkRef bytes = WiFiNetworkCreate(NULL, (__bridge CFDictionaryRef)@{@"SSID": [@"Raw" dataUsingEncoding:NSUTF8StringEncoding]});
    CHECK([(__bridge NSString *)WiFiNetworkGetSSID(bytes) isEqual:@"Raw"]);
    CFRelease(bytes);
    WiFiNetworkRef nameless = WiFiNetworkCreate(NULL, (__bridge CFDictionaryRef)@{@"CHANNEL": @6});
    CHECK(WiFiNetworkGetSSID(nameless) == NULL);
    CFRelease(nameless);
}

static void withDevice(WiFiManagerClientRef manager, WiFiDeviceClientRef device) {
    CHECK([(__bridge NSString *)WiFiDeviceClientGetInterfaceName(device) isEqual:@"wlan0"]);
    CHECK(WiFiDeviceClientGetPower(device));

    // The device in use now.
    WiFiNetworkRef current = WiFiDeviceClientCopyCurrentNetwork(device);
    CHECK(current != NULL);
    NSDictionary *record = CFBridgingRelease(WiFiNetworkCopyRecord(current));
    CHECK([ssidOf((__bridge id)current) isEqual:@"Office"]);
    CHECK([record[@"BSSID"] isEqual:@"02:00:00:00:00:01"]);
    CHECK([record[@"CHANNEL"] intValue] == 6 && [record[@"RSSI"] intValue] == -50);
    CHECK([record[@"RSN_IE"][@"IE_KEY_RSN_MCIPHER"] intValue] == 4);
    CHECK([record[@"RSN_IE"][@"IE_KEY_RSN_AUTHSELS"] isEqual:@[@2]]);
    CHECK(record[@"WPA_IE"] == nil);
    CHECK(WiFiNetworkRequiresPassword(current));
    CFRelease(current);

    // A scan returns every access point, on the run loop.
    Outcome all = {0};
    CHECK(WiFiDeviceClientScanAsync(device, NULL, scanned, &all) == 0);
    CHECK(strcmp(MockLastScanInterface(), "wlan0") == 0);
    spin(&all, 1);
    CHECK(all.calls == 1 && all.error == 0 && all.count == 4 && all.onMain && all.device == device);
    CHECK([ssidOf(all.networks[2]) isEqual:@"Pier"]);
    NSDictionary *legacy = CFBridgingRelease(WiFiNetworkCopyRecord((__bridge WiFiNetworkRef)all.networks[3]));
    CHECK(legacy[@"WPA_IE"] != nil && legacy[@"RSN_IE"] == nil);
    NSDictionary *open = CFBridgingRelease(WiFiNetworkCopyRecord((__bridge WiFiNetworkRef)all.networks[2]));
    CHECK(([open[@"CAPABILITIES"] intValue] & 0x10) == 0 && !WiFiNetworkRequiresPassword((__bridge WiFiNetworkRef)all.networks[2]));
    CHECK([open[@"SSID"] isEqual:[@"Pier" dataUsingEncoding:NSUTF8StringEncoding]]);

    // Options: merge, name filter, ignored mode.
    Outcome merged = {0};
    CHECK(WiFiDeviceClientScanAsync(device, (__bridge CFDictionaryRef)@{@"SCAN_MERGE": @YES}, scanned, &merged) == 0);
    spin(&merged, 1);
    CHECK(merged.count == 3);
    NSDictionary *strongest = CFBridgingRelease(WiFiNetworkCopyRecord((__bridge WiFiNetworkRef)merged.networks[0]));
    CHECK([strongest[@"RSSI"] intValue] == -50);
    Outcome named = {0};
    CHECK(WiFiDeviceClientScanAsync(device, (__bridge CFDictionaryRef)@{@"SSID_STR": @"Office", @"SCAN_PHY_MODE": @0x1c}, scanned, &named) == 0);
    spin(&named, 1);
    CHECK(named.count == 2);
    Outcome none = {0};
    CHECK(WiFiDeviceClientScanAsync(device, (__bridge CFDictionaryRef)@{@"SSID_STR": @"Nowhere"}, scanned, &none) == 0);
    spin(&none, 1);
    CHECK(none.calls == 1 && none.error == 0 && none.count == 0);

    // One scan at a time; a cancelled scan never calls back.
    Outcome first = {0}, second = {0};
    CHECK(WiFiDeviceClientScanAsync(device, NULL, scanned, &first) == 0);
    CHECK(WiFiDeviceClientScanAsync(device, NULL, scanned, &second) != 0);
    spin(&first, 1);
    CHECK(first.calls == 1 && second.calls == 0);
    Outcome cancelled = {0};
    CHECK(WiFiDeviceClientScanAsync(device, NULL, scanned, &cancelled) == 0);
    WiFiDeviceClientScanCancel(device);
    [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.3]];
    CHECK(cancelled.calls == 0);
    Outcome after = {0};
    CHECK(WiFiDeviceClientScanAsync(device, NULL, scanned, &after) == 0);
    spin(&after, 1);
    CHECK(after.calls == 1 && after.count == 4);

    // Joining: a password is needed, taken from the network.
    WiFiNetworkRef pier = (__bridge WiFiNetworkRef)all.networks[2];
    Outcome joinOpen = {0};
    CHECK(WiFiDeviceClientAssociateAsync(device, pier, associated, &joinOpen) == 0);
    spin(&joinOpen, 1);
    CHECK(joinOpen.calls == 1 && joinOpen.error == 0 && joinOpen.joined == pier);
    CHECK(strcmp(MockLastJoinSSID(), "Pier") == 0 && MockLastJoinPassphrase()[0] == 0);
    CHECK(WiFiNetworkGetAssociationDate(pier, 0) != NULL);

    WiFiNetworkRef office = (__bridge WiFiNetworkRef)all.networks[0];
    Outcome wrong = {0};
    WiFiNetworkSetPassword(office, CFSTR("guess"));
    CHECK(WiFiDeviceClientAssociateAsync(device, office, associated, &wrong) == 0);
    spin(&wrong, 1);
    CHECK(wrong.calls == 1 && wrong.error != 0);
    CHECK(WiFiNetworkGetAssociationDate(office, 0) == NULL);
    CHECK(strcmp(MockLastJoinPassphrase(), "guess") == 0);
    Outcome right = {0};
    WiFiNetworkSetPassword(office, CFSTR("correct horse"));
    CHECK(WiFiDeviceClientAssociateAsync(device, office, associated, &right) == 0);
    spin(&right, 1);
    CHECK(right.calls == 1 && right.error == 0);
    CHECK(WiFiNetworkGetAssociationDate(office, 0) != NULL);
    // No callback is allowed.
    CHECK(WiFiDeviceClientAssociateAsync(device, office, NULL, NULL) == 0);
    [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.2]];
    CHECK(MockJoinCount() == 4);
    // A network with no name cannot be joined.
    WiFiNetworkRef nameless = WiFiNetworkCreate(NULL, (__bridge CFDictionaryRef)@{@"CHANNEL": @1});
    CHECK(WiFiDeviceClientAssociateAsync(device, nameless, associated, &right) != 0);
    CFRelease(nameless);

    // Power, from the manager.
    CHECK(WiFiManagerClientSetPower(manager, false));
    CHECK(!WiFiDeviceClientGetPower(device));
    CHECK(WiFiDeviceClientCopyCurrentNetwork(device) == NULL);
    Outcome off = {0};
    CHECK(WiFiDeviceClientScanAsync(device, NULL, scanned, &off) != 0);
    CHECK(off.calls == 0);
    CHECK(WiFiManagerClientSetPower(manager, true));
    CHECK(WiFiDeviceClientGetPower(device));
    CHECK(MockPowerChanges() == 2);
}

int main(int argc, char **argv) {
    @autoreleasepool {
        BOOL nowifi = argc > 2 && strcmp(argv[2], "nowifi") == 0;
        if (nowifi) setenv("MOCK_NO_WIFI", "1", 1);
        setenv("TKP_PLATFORM_LIBRARY", argv[1], 1);
        MockReset();

        if (nowifi) {
            CHECK(WiFiManagerClientCreate(NULL, 0) == NULL);
            networks();
            printf("%d/%d checks passed\n", passed, passed + failed);
            return failed != 0;
        }

        networks();
        WiFiManagerClientRef manager = WiFiManagerClientCreate(NULL, 0);
        CHECK(manager != NULL);
        // Without a run loop there is nowhere to deliver a callback.
        CFArrayRef devices = WiFiManagerClientCopyDevices(manager);
        CHECK(CFArrayGetCount(devices) == 1);
        WiFiDeviceClientRef device = (WiFiDeviceClientRef)CFArrayGetValueAtIndex(devices, 0);
        CFRelease(devices);
        Outcome unscheduled = {0};
        CHECK(WiFiDeviceClientScanAsync(device, NULL, scanned, &unscheduled) != 0);
        CHECK(MockScanCount() == 0);

        WiFiManagerClientScheduleWithRunLoop(manager, CFRunLoopGetMain(), kCFRunLoopDefaultMode);
        // The same devices come every time, and outlive the array.
        CFArrayRef again = WiFiManagerClientCopyDevices(manager);
        CHECK(CFArrayGetValueAtIndex(again, 0) == device);
        CFRelease(again);
        CFArrayRef saved = WiFiManagerClientCopyNetworks(manager);
        CHECK(saved != NULL && CFArrayGetCount(saved) == 0);
        CFRelease(saved);

        withDevice(manager, device);

        // Callbacks stop when the run loop is unscheduled.
        WiFiManagerClientUnscheduleFromRunLoop(manager, CFRunLoopGetMain(), kCFRunLoopDefaultMode);
        Outcome gone = {0};
        CHECK(WiFiDeviceClientScanAsync(device, NULL, scanned, &gone) != 0);
        CFRelease(manager);
        printf("%d/%d checks passed\n", passed, passed + failed);
        return failed != 0;
    }
}
