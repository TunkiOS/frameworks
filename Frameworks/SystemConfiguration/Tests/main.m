// Tests the C interface of SystemConfiguration. Every check holds for the system's framework too; the expected values were observed there
// on macOS 27.0. Nothing is written: neither to the dynamic store nor to a file of preferences.
#import <Foundation/Foundation.h>
#import <SystemConfiguration/SystemConfiguration.h>
#import <SystemConfiguration/CaptiveNetwork.h>
#import <SystemConfiguration/SCDynamicStoreCopyDHCPInfo.h>
#import <TargetConditionals.h>
#import <arpa/inet.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static int failures, checks;
#define CHECK(condition) do { checks++; if (!(condition)) { failures++; printf("FAILED line %d: %s [%d]\n", __LINE__, #condition, SCError()); } } while (0)
#define FAILS(expression, status) do { checks++; if ((expression) || SCError() != (status)) { failures++; printf("FAILED line %d: %s [%d]\n", __LINE__, #expression, SCError()); } } while (0)
#define SAME(object, other) CHECK([(__bridge id)(object) isEqual:(other)])
#define COPIED(object, other) CHECK([CFBridgingRelease(object) isEqual:(other)])

static struct sockaddr_in Version4(const char *text) {
    struct sockaddr_in address = {.sin_len = sizeof address, .sin_family = AF_INET};
    inet_pton(AF_INET, text, &address.sin_addr);
    return address;
}
static struct sockaddr_in6 Version6(const char *text) {
    struct sockaddr_in6 address = {.sin6_len = sizeof address, .sin6_family = AF_INET6};
    inet_pton(AF_INET6, text, &address.sin6_addr);
    return address;
}

static int retains, releases, calls;
static SCNetworkReachabilityFlags lastFlags;
static void *lastInfo;
static const void *Retain(const void *info) { retains++; return info; }
static void Release(const void *info) { releases++; }
static void Called(SCNetworkReachabilityRef target, SCNetworkReachabilityFlags flags, void *info) { calls++; lastFlags = flags; lastInfo = info; }
static void Run(double seconds) { CFRunLoopRunInMode(kCFRunLoopDefaultMode, seconds, false); }

static SCNetworkReachabilityFlags Flags(SCNetworkReachabilityRef target) {
    SCNetworkReachabilityFlags flags = 0xFFFFFFFF;
    CHECK(target != NULL);
    if (target) { CHECK(SCNetworkReachabilityGetFlags(target, &flags)); CFRelease(target); }
    return flags;
}

static void TestErrors(void) {
    CHECK(!strcmp(SCErrorString(kSCStatusOK), "Success!") && !strcmp(SCErrorString(kSCStatusFailed), "Failed!"));
    CHECK(!strcmp(SCErrorString(kSCStatusNoKey), "No such key") && !strcmp(SCErrorString(kSCStatusNotifierActive), "Notifier is currently active"));
    CHECK(!strcmp(SCErrorString(kSCStatusMaxLink), "Maximum link count exceeded") && !strcmp(SCErrorString(5002), "Network connection information not available at this time"));
    CHECK(!strcmp(SCErrorString(ENOENT), strerror(ENOENT)) && !strcmp(SCErrorString(1008), "unknown error code"));
    FAILS(SCNetworkReachabilityCreateWithName(NULL, ""), kSCStatusInvalidArgument);
    NSError *error = CFBridgingRelease(SCCopyLastError());
    CHECK([error.domain isEqual:(__bridge id)kCFErrorDomainSystemConfiguration] && error.code == kSCStatusInvalidArgument);
    CHECK([error.localizedDescription containsString:@"Invalid argument"]);
    __block int other = -1;
    dispatch_semaphore_t done = dispatch_semaphore_create(0);
    [NSThread detachNewThreadWithBlock:^{ other = SCError(); dispatch_semaphore_signal(done); }];
    dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
    CHECK(other == kSCStatusOK);
}

static void TestReachability(void) {
    const SCNetworkReachabilityFlags here = kSCNetworkReachabilityFlagsReachable | kSCNetworkReachabilityFlagsIsLocalAddress | kSCNetworkReachabilityFlagsIsDirect;
    struct sockaddr_in loopback = Version4("127.0.0.1"), far = Version4("198.51.100.1"), any = Version4("0.0.0.0"), other = Version4("127.9.9.9");
    struct sockaddr_in6 loopback6 = Version6("::1");
    CHECK(Flags(SCNetworkReachabilityCreateWithAddress(NULL, (void *)&loopback)) == here);
    CHECK(Flags(SCNetworkReachabilityCreateWithAddress(NULL, (void *)&other)) == here);
    CHECK(Flags(SCNetworkReachabilityCreateWithAddress(NULL, (void *)&loopback6)) == here);
    CHECK(Flags(SCNetworkReachabilityCreateWithName(NULL, "localhost")) == here);
    CHECK(Flags(SCNetworkReachabilityCreateWithName(NULL, "127.0.0.1")) == here);
    CHECK(Flags(SCNetworkReachabilityCreateWithAddressPair(NULL, (void *)&loopback, NULL)) == here);
    CHECK(!(Flags(SCNetworkReachabilityCreateWithAddressPair(NULL, (void *)&loopback, (void *)&far)) & kSCNetworkReachabilityFlagsIsLocalAddress));
    // Any address stands for the way out.
    CHECK((Flags(SCNetworkReachabilityCreateWithAddress(NULL, (void *)&any)) & kSCNetworkReachabilityFlagsReachable) == (Flags(SCNetworkReachabilityCreateWithAddress(NULL, (void *)&far)) & kSCNetworkReachabilityFlagsReachable));

    struct sockaddr_in strange = loopback, shortened = loopback;
    strange.sin_family = 99;
    shortened.sin_len = 3;
    FAILS(SCNetworkReachabilityCreateWithAddress(NULL, (void *)&strange), kSCStatusInvalidArgument);
    FAILS(SCNetworkReachabilityCreateWithAddress(NULL, (void *)&shortened), kSCStatusInvalidArgument);
    FAILS(SCNetworkReachabilityCreateWithAddressPair(NULL, NULL, NULL), kSCStatusInvalidArgument);

    // Unscheduling: only something that is nowhere can't be taken off.
    CFRunLoopRef loop = CFRunLoopGetCurrent();
    SCNetworkReachabilityRef target = SCNetworkReachabilityCreateWithAddress(NULL, (void *)&loopback);
    CHECK(CFGetTypeID(target) == SCNetworkReachabilityGetTypeID());
    COPIED(CFCopyTypeIDDescription(SCNetworkReachabilityGetTypeID()), @"SCNetworkReachability");
    FAILS(SCNetworkReachabilityUnscheduleFromRunLoop(target, loop, kCFRunLoopDefaultMode), kSCStatusInvalidArgument);
    FAILS(SCNetworkReachabilitySetDispatchQueue(target, NULL), kSCStatusInvalidArgument);
    CHECK(SCNetworkReachabilityScheduleWithRunLoop(target, loop, kCFRunLoopDefaultMode));
    FAILS(SCNetworkReachabilitySetDispatchQueue(target, dispatch_get_main_queue()), kSCStatusInvalidArgument);
    CHECK(SCNetworkReachabilityUnscheduleFromRunLoop(target, loop, kCFRunLoopCommonModes));
    CHECK(SCNetworkReachabilityUnscheduleFromRunLoop(target, loop, kCFRunLoopDefaultMode));
    FAILS(SCNetworkReachabilityUnscheduleFromRunLoop(target, loop, kCFRunLoopDefaultMode), kSCStatusInvalidArgument);
    CHECK(SCNetworkReachabilitySetDispatchQueue(target, dispatch_get_main_queue()));
    FAILS(SCNetworkReachabilitySetDispatchQueue(target, dispatch_get_main_queue()), kSCStatusInvalidArgument);
    CHECK(SCNetworkReachabilitySetDispatchQueue(target, NULL));

    // The context is kept until there is another one.
    SCNetworkReachabilityContext context = {0, (void *)7, Retain, Release, NULL};
    CHECK(SCNetworkReachabilitySetCallback(target, Called, &context) && retains == 1 && releases == 0);
    CHECK(SCNetworkReachabilitySetCallback(target, Called, &context) && retains == 2 && releases == 1);
    CHECK(SCNetworkReachabilitySetCallback(target, NULL, NULL) && retains == 2 && releases == 2);

    // First callback: an address has none, and a name has one when it has been found.
    calls = 0;
    CHECK(SCNetworkReachabilitySetCallback(target, Called, &context) && SCNetworkReachabilityScheduleWithRunLoop(target, loop, kCFRunLoopDefaultMode));
    Run(0.5);
    CHECK(calls == 0);
    CHECK(SCNetworkReachabilityUnscheduleFromRunLoop(target, loop, kCFRunLoopDefaultMode));
    CFRelease(target);
    // It can go a little later.
    for (int i = 0; i < 100 && releases < 3; i++) usleep(10000);
    CHECK(retains == 3 && releases == 3);
    target = SCNetworkReachabilityCreateWithName(NULL, "localhost");
    CHECK(SCNetworkReachabilitySetCallback(target, Called, &context) && SCNetworkReachabilityScheduleWithRunLoop(target, loop, kCFRunLoopDefaultMode));
    Run(1);
    CHECK(calls == 1 && lastFlags == here && lastInfo == (void *)7);
    CHECK(SCNetworkReachabilityUnscheduleFromRunLoop(target, loop, kCFRunLoopDefaultMode));
    CHECK(SCNetworkReachabilitySetDispatchQueue(target, dispatch_get_main_queue()));
    Run(1);
    CHECK(calls == 2);
    CHECK(SCNetworkReachabilitySetDispatchQueue(target, NULL));
    CFRelease(target);
}

#if TARGET_OS_OSX
static void Changed(SCDynamicStoreRef store, CFArrayRef keys, void *info) {}

static void TestKeys(void) {
    COPIED(SCDynamicStoreKeyCreate(NULL, CFSTR("%@/%d"), CFSTR("a"), 5), @"a/5");
    COPIED(SCDynamicStoreKeyCreateNetworkGlobalEntity(NULL, kSCDynamicStoreDomainState, kSCEntNetIPv4), @"State:/Network/Global/IPv4");
    COPIED(SCDynamicStoreKeyCreateNetworkInterface(NULL, kSCDynamicStoreDomainState), @"State:/Network/Interface");
    COPIED(SCDynamicStoreKeyCreateNetworkInterfaceEntity(NULL, kSCDynamicStoreDomainState, CFSTR("en0"), NULL), @"State:/Network/Interface/en0");
    COPIED(SCDynamicStoreKeyCreateNetworkInterfaceEntity(NULL, kSCDynamicStoreDomainState, CFSTR("en0"), kSCEntNetIPv6), @"State:/Network/Interface/en0/IPv6");
    COPIED(SCDynamicStoreKeyCreateNetworkServiceEntity(NULL, kSCDynamicStoreDomainSetup, CFSTR("X"), NULL), @"Setup:/Network/Service/X");
    COPIED(SCDynamicStoreKeyCreateNetworkServiceEntity(NULL, kSCDynamicStoreDomainSetup, CFSTR("X"), kSCEntNetDNS), @"Setup:/Network/Service/X/DNS");
    COPIED(SCDynamicStoreKeyCreateComputerName(NULL), @"Setup:/System");
    COPIED(SCDynamicStoreKeyCreateConsoleUser(NULL), @"State:/Users/ConsoleUser");
    COPIED(SCDynamicStoreKeyCreateHostNames(NULL), @"Setup:/Network/HostNames");
    COPIED(SCDynamicStoreKeyCreateLocation(NULL), @"Setup:");
    COPIED(SCDynamicStoreKeyCreateProxies(NULL), @"State:/Network/Global/Proxies");
}

static void TestStore(void) {
    retains = releases = 0;
    SCDynamicStoreContext context = {0, (void *)7, Retain, Release, NULL};
    SCDynamicStoreRef store = SCDynamicStoreCreate(NULL, CFSTR("tests"), Changed, &context);
    CHECK(CFGetTypeID(store) == SCDynamicStoreGetTypeID() && retains == 1);
    COPIED(CFCopyTypeIDDescription(SCDynamicStoreGetTypeID()), @"SCDynamicStore");

    FAILS(SCDynamicStoreCopyValue(store, CFSTR("nope")), kSCStatusNoKey);
    FAILS(SCDynamicStoreCopyValue(NULL, CFSTR("nope")), kSCStatusNoKey);
    FAILS(SCDynamicStoreCopyValue((SCDynamicStoreRef)CFSTR("x"), CFSTR("nope")), kSCStatusNoStoreSession);
    FAILS(SCDynamicStoreCopyValue(store, (__bridge CFStringRef)(id)@5), kSCStatusFailed);
    NSDictionary *interfaces = CFBridgingRelease(SCDynamicStoreCopyValue(NULL, CFSTR("State:/Network/Interface")));
    CHECK([interfaces[@"Interfaces"] containsObject:@"lo0"]);
    NSDictionary *loopback = CFBridgingRelease(SCDynamicStoreCopyValue(store, CFSTR("State:/Network/Interface/lo0/IPv4")));
    CHECK([loopback[@"Addresses"] containsObject:@"127.0.0.1"] && [loopback[@"SubnetMasks"] containsObject:@"255.0.0.0"]);
    CHECK([[CFBridgingRelease(SCDynamicStoreCopyValue(store, CFSTR("State:/Network/Interface/lo0/IPv6"))) objectForKey:@"Addresses"] containsObject:@"::1"]);

    COPIED(SCDynamicStoreCopyKeyList(store, CFSTR("State:/Network/Interfac")), @[]);
    COPIED(SCDynamicStoreCopyKeyList(store, CFSTR("Network/Interface")), @[]);
    COPIED(SCDynamicStoreCopyKeyList(store, CFSTR("State:/Network/Interfac.")), @[@"State:/Network/Interface"]);
    FAILS(SCDynamicStoreCopyKeyList(store, CFSTR("(")), kSCStatusFailed);
    COPIED(SCDynamicStoreCopyMultiple(store, NULL, NULL), @{});
    COPIED(SCDynamicStoreCopyMultiple(store, NULL, (__bridge CFArrayRef)@[@"("]), @{});
    NSDictionary *several = CFBridgingRelease(SCDynamicStoreCopyMultiple(store, (__bridge CFArrayRef)@[@"nope", @"State:/Network/Interface", @5], (__bridge CFArrayRef)@[@"State:/Network/Interface/lo0/IPv."]));
    CHECK(several.count == 3 && [several[@"State:/Network/Interface/lo0/IPv4"] isEqual:loopback]);

    CHECK(SCDynamicStoreSetNotificationKeys(store, (__bridge CFArrayRef)@[@"a"], (__bridge CFArrayRef)@[@"b.*"]));
    FAILS(SCDynamicStoreSetNotificationKeys(store, NULL, (__bridge CFArrayRef)@[@"("]), kSCStatusInvalidArgument);
    FAILS(SCDynamicStoreSetNotificationKeys(store, (__bridge CFArrayRef)@[@5], NULL), kSCStatusInvalidArgument);
    CHECK(SCDynamicStoreSetNotificationKeys(store, NULL, NULL));
    COPIED(SCDynamicStoreCopyNotifiedKeys(store), @[]);
    SCDynamicStoreRef none = NULL;
    FAILS(SCDynamicStoreSetNotificationKeys(none, NULL, NULL), kSCStatusNoStoreSession);

    // Only the system writes.
    FAILS(SCDynamicStoreRemoveValue(store, CFSTR("com.example.nope")), kSCStatusAccessError);
    CHECK(SCDynamicStoreSetMultiple(store, NULL, NULL, NULL));
    CFRelease(store);
    CHECK(releases == 1);

    // Source: a session has one, or a queue.
    store = SCDynamicStoreCreate(NULL, CFSTR("tests"), Changed, NULL);
    FAILS(SCDynamicStoreSetDispatchQueue(store, NULL), kSCStatusInvalidArgument);
    CHECK(SCDynamicStoreSetDispatchQueue(store, dispatch_get_main_queue()));
    FAILS(SCDynamicStoreSetDispatchQueue(store, dispatch_get_main_queue()), kSCStatusNotifierActive);
    FAILS(SCDynamicStoreCreateRunLoopSource(NULL, store, 0), kSCStatusNotifierActive);
    CHECK(SCDynamicStoreSetDispatchQueue(store, NULL));
    CFRunLoopSourceRef source = SCDynamicStoreCreateRunLoopSource(NULL, store, 3), again = SCDynamicStoreCreateRunLoopSource(NULL, store, 4);
    CHECK(source && source == again && CFRunLoopSourceGetOrder(source) == 3);
    FAILS(SCDynamicStoreSetDispatchQueue(store, dispatch_get_main_queue()), kSCStatusNotifierActive);
    CFRunLoopSourceInvalidate(source);
    FAILS(SCDynamicStoreSetDispatchQueue(store, dispatch_get_main_queue()), kSCStatusNotifierActive);
    CFRelease(source);
    CFRelease(again);
    CFRelease(store);

    CFStringEncoding encoding = 0xFFFFFFFF;
    CHECK([CFBridgingRelease(SCDynamicStoreCopyComputerName(NULL, &encoding)) length] > 0 && encoding != 0xFFFFFFFF);
    NSString *name = CFBridgingRelease(SCDynamicStoreCopyLocalHostName(NULL));
    CHECK(name.length > 0 && ![name containsString:@"."]);
    CHECK([[CFBridgingRelease(SCDynamicStoreCopyProxies(NULL)) objectForKey:(__bridge id)kSCPropNetProxiesExceptionsList] containsObject:@"*.local"]);
    CHECK([CFBridgingRelease(SCDynamicStoreCopyLocation(NULL)) hasPrefix:@"/Sets/"]);
    FAILS(SCDynamicStoreCopyDHCPInfo(NULL, CFSTR("nope")), kSCStatusNoKey);
    NSDate *start = [NSDate dateWithTimeIntervalSince1970:1], *end = [NSDate dateWithTimeIntervalSince1970:2];
    NSData *data = [NSData dataWithBytes:"\5" length:1];
    CFDictionaryRef lease = (__bridge CFDictionaryRef)@{@"Option_53": data, @"LeaseStartTime": start, @"LeaseExpirationTime": end};
    SAME(DHCPInfoGetOptionData(lease, 53), data);
    CHECK(DHCPInfoGetOptionData(lease, 54) == NULL);
    SAME(DHCPInfoGetLeaseStartTime(lease), start);
    SAME(DHCPInfoGetLeaseExpirationTime(lease), end);

    SCNetworkConnectionFlags flags = 0;
    CHECK(SCNetworkCheckReachabilityByName("localhost", &flags) && flags == 0x30002);
    FAILS(SCNetworkCheckReachabilityByName("", &flags), kSCStatusInvalidArgument);
}

// Preferences of a file that isn't there, and is never written.
static SCPreferencesRef Preferences(void) {
    NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSUUID.UUID.UUIDString stringByAppendingString:@".plist"]];
    SCPreferencesRef preferences = SCPreferencesCreate(NULL, CFSTR("tests"), (__bridge CFStringRef)path);
    CHECK(preferences && SCError() == kSCStatusNoConfigFile);
    return preferences;
}

static void TestPreferences(void) {
    SCPreferencesRef preferences = Preferences();
    CHECK(CFGetTypeID(preferences) == SCPreferencesGetTypeID());
    COPIED(SCPreferencesCopyKeyList(preferences), @[]);
    CHECK(CFDataGetLength(SCPreferencesGetSignature(preferences)) > 0);
    FAILS(SCPreferencesGetValue(preferences, CFSTR("a")), kSCStatusNoKey);
    CHECK(SCPreferencesAddValue(preferences, CFSTR("a"), CFSTR("1")));
    FAILS(SCPreferencesAddValue(preferences, CFSTR("a"), CFSTR("1")), kSCStatusKeyExists);
    CHECK(SCPreferencesSetValue(preferences, CFSTR("a"), CFSTR("2")));
    SAME(SCPreferencesGetValue(preferences, CFSTR("a")), @"2");
    CHECK(SCPreferencesGetValue(preferences, CFSTR("a")) == SCPreferencesGetValue(preferences, CFSTR("a")));
    NSDictionary *mixed = @{@"number": @3, @"fraction": @1.5, @"yes": @YES, @"data": [NSData dataWithBytes:"x" length:1], @"list": @[@"y", @{}]};
    CHECK(SCPreferencesSetValue(preferences, CFSTR("b"), (__bridge CFTypeRef)mixed));
    SAME(SCPreferencesGetValue(preferences, CFSTR("b")), mixed);
    CHECK(SCPreferencesRemoveValue(preferences, CFSTR("b")));
    FAILS(SCPreferencesRemoveValue(preferences, CFSTR("b")), kSCStatusNoKey);
    FAILS(SCPreferencesUnlock(preferences), kSCStatusNeedLock);

    CHECK(SCPreferencesPathSetValue(preferences, CFSTR("/m/n/o"), (__bridge CFDictionaryRef)@{@"k": @1}));
    SAME(SCPreferencesPathGetValue(preferences, CFSTR("/m")), (@{@"n": @{@"o": @{@"k": @1}}}));
    for (NSString *path in @[@"/a", @"/nope", @"nope", @"/m/n/o/k"]) FAILS(SCPreferencesPathGetValue(preferences, (__bridge CFStringRef)path), kSCStatusNoKey);
    FAILS(SCPreferencesPathSetValue(preferences, CFSTR("/a/b"), (__bridge CFDictionaryRef)@{}), kSCStatusNoKey);
    CHECK(SCPreferencesPathSetLink(preferences, CFSTR("/link"), CFSTR("/m/n")));
    SAME(SCPreferencesPathGetLink(preferences, CFSTR("/link")), @"/m/n");
    FAILS(SCPreferencesPathGetLink(preferences, CFSTR("/m")), kSCStatusNoKey);
    FAILS(SCPreferencesPathSetLink(preferences, CFSTR("/other"), CFSTR("/nope")), kSCStatusNoKey);
    SAME(SCPreferencesPathGetValue(preferences, CFSTR("/link/o")), @{@"k": @1});
    SAME(SCPreferencesGetValue(preferences, CFSTR("link")), @{@"__LINK__": @"/m/n"});
    CHECK(SCPreferencesPathRemoveValue(preferences, CFSTR("/m/n/o")));
    FAILS(SCPreferencesPathGetValue(preferences, CFSTR("/m")), kSCStatusNoKey);
    NSString *child = CFBridgingRelease(SCPreferencesPathCreateUniqueChild(preferences, CFSTR("/fresh")));
    CHECK([child hasPrefix:@"/fresh/"] && [[NSUUID alloc] initWithUUIDString:child.lastPathComponent]);
    FAILS(SCPreferencesPathCreateUniqueChild(preferences, CFSTR("fresh")), kSCStatusNoKey);

    CHECK(SCPreferencesSetComputerName(preferences, CFSTR("My Mac"), kCFStringEncodingUTF8) && SCPreferencesSetLocalHostName(preferences, CFSTR("my-mac")));
    SAME(SCPreferencesPathGetValue(preferences, CFSTR("/System/System")), (@{@"ComputerName": @"My Mac", @"ComputerNameEncoding": @(kCFStringEncodingUTF8)}));
    SAME(SCPreferencesPathGetValue(preferences, CFSTR("/System/Network/HostNames")), @{@"LocalHostName": @"my-mac"});
    FAILS(SCPreferencesSetLocalHostName(preferences, CFSTR("my mac")), kSCStatusInvalidArgument);
    FAILS(SCPreferencesSetLocalHostName(preferences, CFSTR("a.b")), kSCStatusInvalidArgument);

    CFRunLoopRef loop = CFRunLoopGetCurrent();
    FAILS(SCPreferencesUnscheduleFromRunLoop(preferences, loop, kCFRunLoopDefaultMode), kSCStatusInvalidArgument);
    CHECK(SCPreferencesScheduleWithRunLoop(preferences, loop, kCFRunLoopDefaultMode));
    FAILS(SCPreferencesSetDispatchQueue(preferences, dispatch_get_main_queue()), kSCStatusInvalidArgument);
    CHECK(SCPreferencesUnscheduleFromRunLoop(preferences, loop, kCFRunLoopDefaultMode));
    // What was never written is gone.
    SCPreferencesSynchronize(preferences);
    COPIED(SCPreferencesCopyKeyList(preferences), @[]);
    CFRelease(preferences);
}

static void TestInterfaces(void) {
    CFTypeID type = SCNetworkInterfaceGetTypeID();
    CHECK(CFGetTypeID(kSCNetworkInterfaceIPv4) == type);
    SAME(SCNetworkInterfaceGetInterfaceType(kSCNetworkInterfaceIPv4), (__bridge id)kSCNetworkInterfaceTypeIPv4);
    CHECK(SCNetworkInterfaceGetBSDName(kSCNetworkInterfaceIPv4) == NULL && SCNetworkInterfaceGetSupportedProtocolTypes(kSCNetworkInterfaceIPv4) == NULL);
    SAME(SCNetworkInterfaceGetSupportedInterfaceTypes(kSCNetworkInterfaceIPv4), (@[@"6to4", @"L2TP", @"IPSec"]));
    SCNetworkInterfaceRef tunnel = SCNetworkInterfaceCreateWithInterface(kSCNetworkInterfaceIPv4, kSCNetworkInterfaceTypeL2TP);
    SAME(SCNetworkInterfaceGetInterfaceType(tunnel), @"L2TP");
    SAME(SCNetworkInterfaceGetLocalizedDisplayName(tunnel), @"L2TP");
    SAME(SCNetworkInterfaceGetSupportedInterfaceTypes(tunnel), @[@"PPP"]);
    CHECK(SCNetworkInterfaceGetInterface(tunnel) == kSCNetworkInterfaceIPv4);
    CFRelease(tunnel);
    FAILS(SCNetworkInterfaceCreateWithInterface(kSCNetworkInterfaceIPv4, CFSTR("Zz")), kSCStatusInvalidArgument);
    CHECK(CNCopySupportedInterfaces() != (void *)1);

    // The rest is for one of the machine's, if it has any.
    NSArray *interfaces = CFBridgingRelease(SCNetworkInterfaceCopyAll());
    NSUInteger index = [interfaces indexOfObjectPassingTest:^BOOL(id each, NSUInteger i, BOOL *stop) {
        NSString *type = (__bridge id)SCNetworkInterfaceGetInterfaceType((__bridge SCNetworkInterfaceRef)each);
        return [type isEqual:@"Ethernet"] || [type isEqual:@"IEEE80211"];
    }];
    if (index == NSNotFound) { printf("no interfaces here\n"); return; }
    SCNetworkInterfaceRef interface = (__bridge SCNetworkInterfaceRef)interfaces[index];
    NSString *device = (__bridge id)SCNetworkInterfaceGetBSDName(interface), *title = (__bridge id)SCNetworkInterfaceGetLocalizedDisplayName(interface);
    CHECK(device.length > 0 && title.length > 0 && SCNetworkInterfaceGetInterface(interface) == NULL);
    CHECK(CFStringGetLength(SCNetworkInterfaceGetHardwareAddressString(interface)) == 17);
    SAME(SCNetworkInterfaceGetSupportedInterfaceTypes(interface), @[@"PPP"]);
    SAME(SCNetworkInterfaceGetSupportedProtocolTypes(interface), (@[@"DNS", @"IPv4", @"IPv6", @"Proxies", @"SMB"]));
    CHECK([CFBridgingRelease(SCNetworkInterfaceCopyAll()) containsObject:interfaces[index]]);
    int mtu = 0;
    CHECK(SCNetworkInterfaceCopyMTU(interface, &mtu, NULL, NULL) && mtu > 500);
    SCNetworkInterfaceRef layer = SCNetworkInterfaceCreateWithInterface(interface, kSCNetworkInterfaceTypePPP);
    SAME(SCNetworkInterfaceGetLocalizedDisplayName(layer), [@"PPP --> " stringByAppendingString:title]);
    CHECK(SCNetworkInterfaceGetBSDName(layer) == NULL && SCNetworkInterfaceGetSupportedInterfaceTypes(layer) == NULL);
    CFRelease(layer);

    SCPreferencesRef preferences = Preferences();
    FAILS(SCNetworkSetCopyCurrent(preferences), kSCStatusNoKey);
    COPIED(SCNetworkSetCopyAll(preferences), @[]);
    COPIED(SCNetworkServiceCopyAll(preferences), @[]);
    SCNetworkSetRef set = SCNetworkSetCreate(preferences), other = SCNetworkSetCreate(preferences);
    CHECK(CFGetTypeID(set) == SCNetworkSetGetTypeID() && SCNetworkSetGetName(set) == NULL && SCNetworkSetGetServiceOrder(set) == NULL);
    CHECK(SCNetworkSetSetName(set, CFSTR("One")) && SCNetworkSetSetName(set, CFSTR("One")));
    SAME(SCNetworkSetGetName(set), @"One");
    FAILS(SCNetworkSetSetName(other, CFSTR("One")), kSCStatusKeyExists);
    CHECK(SCNetworkSetSetCurrent(set));
    COPIED(SCNetworkSetCopyCurrent(preferences), (__bridge id)set);
    COPIED(SCNetworkSetCopy(preferences, SCNetworkSetGetSetID(set)), (__bridge id)set);
    FAILS(SCNetworkSetCopy(preferences, CFSTR("nope")), kSCStatusNoKey);
    FAILS(SCNetworkSetRemove(set), kSCStatusInvalidArgument);
    CHECK(SCNetworkSetRemove(other));

    SCNetworkServiceRef first = SCNetworkServiceCreate(preferences, interface), second = SCNetworkServiceCreate(preferences, interface);
    CHECK(CFGetTypeID(first) == SCNetworkServiceGetTypeID() && CFEqual(SCNetworkServiceGetInterface(first), interface));
    SAME(SCNetworkServiceGetName(first), title);
    COPIED(SCNetworkServiceCopyProtocols(first), @[]);
    CHECK(SCNetworkSetAddService(set, first) && SCNetworkSetAddService(set, first) && SCNetworkSetAddService(set, second));
    SAME(SCNetworkServiceGetName(second), [title stringByAppendingString:@" 2"]);
    SAME(SCNetworkSetGetServiceOrder(set), (@[(__bridge id)SCNetworkServiceGetServiceID(first), (__bridge id)SCNetworkServiceGetServiceID(second)]));
    CHECK(SCNetworkSetContainsInterface(set, interface));
    FAILS(SCNetworkServiceSetName(second, (__bridge CFStringRef)title), kSCStatusKeyExists);
    CHECK(SCNetworkServiceSetName(second, CFSTR("Mine")));
    CHECK(SCNetworkServiceGetEnabled(second) && SCNetworkServiceSetEnabled(second, false) && !SCNetworkServiceGetEnabled(second));
    CHECK([CFBridgingRelease(SCNetworkSetCopyServices(set)) count] == 2);
    CHECK(SCNetworkSetRemoveService(set, second) && [CFBridgingRelease(SCNetworkSetCopyServices(set)) isEqual:@[(__bridge id)first]]);

    CHECK(SCNetworkServiceEstablishDefaultConfiguration(first));
    CHECK([CFBridgingRelease(SCNetworkServiceCopyProtocols(first)) count] == 5);
    SCNetworkProtocolRef protocol = SCNetworkServiceCopyProtocol(first, kSCNetworkProtocolTypeIPv4);
    CHECK(CFGetTypeID(protocol) == SCNetworkProtocolGetTypeID());
    SAME(SCNetworkProtocolGetProtocolType(protocol), @"IPv4");
    SAME(SCNetworkProtocolGetConfiguration(protocol), @{@"ConfigMethod": @"DHCP"});
    CHECK(SCNetworkProtocolGetEnabled(protocol) && SCNetworkProtocolSetEnabled(protocol, false) && !SCNetworkProtocolGetEnabled(protocol));
    CHECK(SCNetworkProtocolSetConfiguration(protocol, (__bridge CFDictionaryRef)@{@"ConfigMethod": @"Manual"}));
    SAME(SCNetworkProtocolGetConfiguration(protocol), (@{@"ConfigMethod": @"Manual", @"__INACTIVE__": @1}));
    CHECK(SCNetworkProtocolSetConfiguration(protocol, NULL) && SCNetworkProtocolGetConfiguration(protocol) == NULL);
    FAILS(SCNetworkServiceCopyProtocol(first, CFSTR("Zz")), kSCStatusNoKey);
    FAILS(SCNetworkServiceAddProtocolType(first, CFSTR("Zz")), kSCStatusInvalidArgument);
    FAILS(SCNetworkServiceAddProtocolType(first, kSCNetworkProtocolTypeIPv4), kSCStatusKeyExists);
    CHECK(SCNetworkServiceRemoveProtocolType(first, kSCNetworkProtocolTypeIPv6));
    FAILS(SCNetworkServiceRemoveProtocolType(first, kSCNetworkProtocolTypeIPv6), kSCStatusNoKey);

    CHECK(SCNetworkServiceRemove(first));
    // Empty order: there is none.
    CHECK(SCNetworkSetGetServiceOrder(set) == NULL);
    SAME(SCNetworkSetGetName(set), @"One");
    FAILS(SCNetworkServiceRemove(first), kSCStatusInvalidArgument);
    FAILS(SCNetworkServiceCopyProtocols(first), kSCStatusFailed);
    CHECK(SCNetworkServiceGetInterface(first) != NULL);
    for (id object in @[(__bridge_transfer id)protocol, (__bridge_transfer id)first, (__bridge_transfer id)second, (__bridge_transfer id)set, (__bridge_transfer id)other]) (void)object;
    CFRelease(preferences);
}
#endif

int main(void) {
    @autoreleasepool {
        TestErrors();
        TestReachability();
#if TARGET_OS_OSX
        TestKeys();
        TestStore();
        TestPreferences();
        TestInterfaces();
#endif
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
