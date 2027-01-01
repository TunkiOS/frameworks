// Tests of IOKit through its public interface. The first part holds for the system's framework too: compiled without this one, the
// program tests that. The second part needs the platform library of the tests, which TKP_PLATFORM_LIBRARY names, and only runs with it.
// What the documentation doesn't say was observed on macOS 27.0. No input device of the system is opened.
#import <Foundation/Foundation.h>
#import <IOKit/IOBSD.h>
#import <IOKit/IOCFPlugIn.h>
#import <IOKit/IOKitLib.h>
#import <IOKit/hid/IOHIDLib.h>
#import <IOKit/ps/IOPowerSources.h>
#import <IOKit/pwr_mgt/IOPMLib.h>
#import <dlfcn.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wnonnull"

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)

static const kern_return_t noObject = 0x10000003, badArgument = 0xE00002C2, noDevice = 0xE00002C0, unsupported = 0xE00002C7, notOpen = 0xE00002CD, notFound = 0xE00002F0;

static NSDictionary *Dictionary(CFTypeRef dictionary) { return CFBridgingRelease(dictionary); }
static io_service_t Find(NSDictionary *matching) { return IOServiceGetMatchingService(0, CFBridgingRetain(matching)); }
static int Count(NSDictionary *matching) {
    io_iterator_t iterator = 0;
    if (IOServiceGetMatchingServices(0, CFBridgingRetain(matching), &iterator) != 0) return -1;
    int count = 0;
    for (io_service_t service; (service = IOIteratorNext(iterator)) != 0; IOObjectRelease(service)) count++;
    IOObjectRelease(iterator);
    return count;
}
static NSString *Name(io_object_t entry) {
    io_name_t name;
    return IORegistryEntryGetName(entry, name) == 0 ? @(name) : nil;
}
static NSArray *Names(io_iterator_t iterator) {
    NSMutableArray *names = [NSMutableArray new];
    for (io_object_t entry; (entry = IOIteratorNext(iterator)) != 0; IOObjectRelease(entry)) [names addObject:Name(entry)];
    return names;
}
static id Property(io_object_t entry, CFStringRef key) { return CFBridgingRelease(IORegistryEntryCreateCFProperty(entry, key, NULL, 0)); }
static NSString *Superclass(NSString *name) { return CFBridgingRelease(IOObjectCopySuperclassForClass((__bridge CFStringRef)name)); }
/// Runs the run loop until something is so, or it has taken too long.
static BOOL Wait(BOOL (^isSo)(void)) {
    for (int turn = 0; turn < 300 && !isSo(); turn++) CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.01, false);
    return isSo();
}

/// What finds the machine itself. Set before the tests run.
static NSDictionary *expert;

static void testMatchingDictionaries(void) {
    CHECK([Dictionary(IOServiceMatching("IOMedia")) isEqual:@{@"IOProviderClass": @"IOMedia"}]);
    CHECK([Dictionary(IOServiceNameMatching("x")) isEqual:@{@"IONameMatch": @"x"}]);
    CHECK([Dictionary(IOBSDNameMatching(0, 5, "en0")) isEqual:@{@"BSD Name": @"en0"}]);
    CHECK([Dictionary(IORegistryEntryIDMatching(77)) isEqual:@{@"IORegistryEntryID": @77}]);
    CFMutableDictionaryRef matching = IOServiceMatching("IOPlatformExpertDevice");
    CFDictionarySetValue(matching, CFSTR("a"), CFSTR("b"));
    CFRetain(matching);
    IOObjectRelease(IOServiceGetMatchingService(0, matching));
    CHECK(CFGetRetainCount(matching) == 1);
    CFRelease(matching);
}

static void testMatching(void) {
    io_iterator_t iterator = 77;
    CHECK(IOServiceGetMatchingService(0, NULL) == 0);
    CHECK(IOServiceGetMatchingServices(0, NULL, &iterator) == badArgument && iterator == 77);
    CHECK(IOServiceGetMatchingServices(0, IOServiceMatching("NoSuchClass"), &iterator) == 0 && iterator == 0);
    io_service_t platform = Find(expert);
    uint64_t identifier = 0;
    CHECK(platform != 0 && IORegistryEntryGetRegistryEntryID(platform, &identifier) == 0 && identifier > 0x100000100);
    int all = Count(@{});
    CHECK(all > 1 && Count(expert) == 1);
    // What can't be matched is ignored, though the system then leaves out some services that it finds with an empty dictionary.
    int ignored = Count(@{@"NoSuchKey": @1});
    CHECK(ignored > 1 && ignored <= all);
    CHECK(Count(@{@"IOProviderClass": @5}) == ignored && Count(@{@"IOClass": @"IOPlatformExpertDevice"}) == ignored);
    CHECK(Count(@{@"IOProviderClass": @"IOPlatformExpertDevice", @"NoSuchKey": @1}) == 1);
    CHECK(Count(@{@"IONameMatch": Name(platform)}) == 1 && Count(@{@"IONameMatch": @[@"zz", Name(platform)]}) == 1);
    CHECK(Count(@{@"IONameMatch": @"zz"}) == 0 && Count(@{@"IONameMatch": @5}) == 0 && Count(@{@"IONameMatch": @"Root"}) == 0);
    CHECK(Count(@{@"IORegistryEntryID": @(identifier)}) == 1 && Count(@{@"IORegistryEntryID": @(identifier), @"IOProviderClass": @"IOMedia"}) == 0);
    CHECK(Count(@{@"IORegistryEntryID": @"x"}) == ignored);
    CHECK(Count(@{@"IOPathMatch": @"IOService:/"}) == 1 && Count(@{@"IOPathMatch": @"IOService:/zz"}) == 0);
    CHECK(Count(@{@"IOProviderClass": @"IOPlatformExpertDevice", @"IOPropertyMatch": @{@"IOPlatformUUID": Property(platform, CFSTR("IOPlatformUUID"))}}) == 1 && Count(@{@"IOPropertyMatch": @"x"}) == 0);
    CHECK(Count(@{@"IOPropertyMatch": @{@"IOPlatformUUID": @"zz"}}) == 0);
    CHECK(Count(@{@"IOProviderClass": @"IOPlatformExpertDevice", @"IOPropertyExistsMatch": @"IOPlatformUUID"}) == 1 && Count(@{@"IOProviderClass": @"IOPlatformExpertDevice", @"IOPropertyExistsMatch": @[@"zz", @"IOPlatformUUID"]}) == 1);
    CHECK(Count(@{@"IOPropertyExistsMatch": @"zz"}) == 0 && Count(@{@"BSD Name": @5}) == 0);
    CHECK(Count(@{@"IOProviderClass": @"IOPlatformExpertDevice", @"IOLocationMatch": @"zz"}) == 0);
    boolean_t matches = 5;
    CHECK(IOServiceMatchPropertyTable(platform, (__bridge CFDictionaryRef)expert, &matches) == 0 && matches == 1);
    CHECK(IOServiceMatchPropertyTable(platform, (__bridge CFDictionaryRef)@{@"IOProviderClass": @"IOMedia"}, &matches) == 0 && matches == 0);
    io_object_t root = IORegistryGetRootEntry(0);
    CHECK(IOServiceMatchPropertyTable(root, (__bridge CFDictionaryRef)@{}, &matches) == badArgument);
    IOObjectRelease(root);
    IOObjectRelease(platform);
}

static void testObjects(void) {
    io_service_t platform = Find(expert);
    io_object_t root = IORegistryGetRootEntry(0);
    io_name_t name;
    CHECK(IOObjectGetClass(platform, name) == 0 && strcmp(name, "IOPlatformExpertDevice") == 0);
    CHECK(IOObjectGetClass(root, name) == 0 && strcmp(name, "IORegistryEntry") == 0 && [Name(root) isEqual:@"Root"]);
    CHECK([CFBridgingRelease(IOObjectCopyClass(platform)) isEqual:@"IOPlatformExpertDevice"]);
    CHECK(IOObjectConformsTo(platform, "IOService") && IOObjectConformsTo(platform, "OSObject") && !IOObjectConformsTo(platform, "IOMedia"));
    CHECK([Superclass(@"IOPlatformExpertDevice") isEqual:@"IOService"] && [Superclass(@"IOService") isEqual:@"IORegistryEntry"]);
    CHECK([Superclass(@"IORegistryEntry") isEqual:@"OSObject"] && Superclass(@"OSObject") == nil && Superclass(@"NoSuchClass") == nil);
    CHECK([Superclass(@"IOEthernetInterface") isEqual:@"IONetworkInterface"] && [Superclass(@"IODVDMedia") isEqual:@"IOMedia"]);
    CHECK([Superclass(@"IOHIDDevice") isEqual:@"IOService"] && [Superclass(@"IOUserIterator") isEqual:@"OSIterator"]);
    CHECK([CFBridgingRelease(IOObjectCopyBundleIdentifierForClass(CFSTR("IOService"))) isEqual:@"__kernel__"]);
    CHECK([CFBridgingRelease(IOObjectCopyBundleIdentifierForClass(CFSTR("IOMedia"))) isEqual:@"com.apple.iokit.IOStorageFamily"]);
    CHECK(IOObjectCopyBundleIdentifierForClass(CFSTR("NoSuchClass")) == NULL);

    // The same object always has the same name, which counts how often it was given out.
    uint32_t count = IOObjectGetUserRetainCount(platform);
    io_service_t again = Find(expert);
    CHECK(again == platform && IOObjectIsEqualTo(again, platform) && IOObjectGetUserRetainCount(platform) == count + 1);
    CHECK(IOObjectRetain(platform) == 0 && IOObjectGetUserRetainCount(platform) == count + 2);
    CHECK(IOObjectRelease(platform) == 0 && IOObjectRelease(platform) == 0 && IOObjectGetUserRetainCount(platform) == count);
    CHECK(IOObjectGetKernelRetainCount(platform) > 0 && IOObjectGetRetainCount(platform) > 0);
    CHECK(!IOObjectIsEqualTo(platform, root));

    // Nothing.
    uint64_t identifier;
    CFMutableDictionaryRef properties;
    CHECK(IOObjectRelease(0) == 0 && IOObjectRetain(0) == 0 && IOObjectRelease(0x7777) == 15 && IOObjectRetain(0x7777) == 15);
    CHECK(IOObjectGetClass(0, name) == noObject && IOObjectGetClass(0x7777, name) == noObject && IORegistryEntryGetName(0, name) == noObject);
    CHECK(IORegistryEntryGetRegistryEntryID(0, &identifier) == noObject && IORegistryEntryCreateCFProperties(0, &properties, NULL, 0) == noObject);
    CHECK(!IOObjectConformsTo(0, "IOService") && IOObjectIsEqualTo(0, 0) && IOIteratorNext(0) == 0);
    mach_port_t port = 0;
    CHECK(IOMainPort(0, &port) == 0 && port != 0);
    IOObjectRelease(platform);
    IOObjectRelease(root);
}

static void testRegistry(void) {
    io_service_t platform = Find(expert);
    io_object_t root = IORegistryGetRootEntry(0), entry = 5;
    io_string_t path;
    CHECK(IORegistryEntryGetPath(platform, "IOService", path) == 0 && strcmp(path, "IOService:/") == 0);
    CHECK([CFBridgingRelease(IORegistryEntryCopyPath(platform, "IOService")) isEqual:@"IOService:/"]);
    CHECK(IORegistryEntryGetPath(root, "IOService", path) == badArgument && IORegistryEntryGetPath(platform, "Nope", path) == badArgument);
    CHECK(IORegistryEntryGetPath(platform, "IODeviceTree", path) == 0 && strcmp(path, "IODeviceTree:/") == 0);
    CHECK(IORegistryEntryCopyPath(platform, "Nope") == NULL);
    CHECK(IORegistryEntryFromPath(0, "IOService:/") == platform && IORegistryEntryCopyFromPath(0, CFSTR("IODeviceTree:/")) == platform);
    for (NSString *wrong in @[@"IOService:", @"IOService", @"Nope:/", @"IOService:/nope", @"", @"/"]) CHECK(IORegistryEntryFromPath(0, wrong.UTF8String) == 0);
    CHECK(IORegistryEntryGetParentEntry(root, "IOService", &entry) == noDevice && entry == 0);
    CHECK(IORegistryEntryGetParentEntry(platform, "IOService", &entry) == 0 && entry == root);
    CHECK(IORegistryEntryGetChildEntry(root, "IOService", &entry) == 0 && entry == platform);
    io_name_t name;
    CHECK(IORegistryEntryGetLocationInPlane(platform, "IOService", name) == notFound);

    // A plane that doesn't exist.
    CHECK(IORegistryEntryInPlane(platform, "IOService") && IORegistryEntryInPlane(platform, "IODeviceTree") && IORegistryEntryInPlane(platform, "Nope"));
    CHECK(IORegistryEntryGetNameInPlane(platform, "Nope", name) == 0);
    entry = 5;
    CHECK(IORegistryEntryGetParentEntry(platform, "Nope", &entry) == noDevice && entry == 0);
    entry = 5;
    CHECK(IORegistryEntryGetChildEntry(platform, "Nope", &entry) == noDevice && entry == 0);
    entry = 5;
    CHECK(IORegistryEntryGetChildIterator(platform, "Nope", &entry) == 0 && entry == 0);
    entry = 5;
    CHECK(IORegistryEntryCreateIterator(platform, "Nope", 1, &entry) == badArgument && entry == 5);
    CHECK(IORegistryCreateIterator(0, "Nope", 1, &entry) == badArgument && entry == 5);

    // Properties.
    CFMutableDictionaryRef properties = NULL;
    CHECK(IORegistryEntryCreateCFProperties(platform, &properties, NULL, 0) == 0 && Dictionary(properties)[@"IOPlatformUUID"] != nil);
    CHECK(IORegistryEntryCreateCFProperties(root, &properties, NULL, 0) == 0 && Dictionary(properties)[@"IOKitBuildVersion"] != nil);
    CHECK([[NSUUID alloc] initWithUUIDString:Property(platform, CFSTR("IOPlatformUUID"))] != nil && [Property(platform, CFSTR("IOPlatformSerialNumber")) length] > 0);
    NSData *model = Property(platform, CFSTR("model"));
    CHECK([model isKindOfClass:NSData.class] && ((const char *)model.bytes)[model.length - 1] == 0 && Property(platform, CFSTR("nope")) == nil);
    char bytes[4096];
    uint32_t size = sizeof bytes;
    CHECK(IORegistryEntryGetProperty(platform, "IOPlatformUUID", bytes, &size) == 0 && size == 37 && bytes[36] == 0);
    size = 3;
    CHECK(IORegistryEntryGetProperty(platform, "model", bytes, &size) == (kern_return_t)0xE00002BF && size == 3);
    CHECK(IORegistryEntryGetProperty(platform, "nope", bytes, &size) == (kern_return_t)0xE00002BE && size == 3);
    CHECK(IORegistryEntrySetCFProperty(platform, CFSTR("a"), CFSTR("b")) == unsupported);
    CHECK(CFBridgingRelease(IORegistryEntrySearchCFProperty(root, "IOService", CFSTR("IOPlatformUUID"), NULL, 1)) != nil);
    CHECK(IORegistryEntrySearchCFProperty(root, "IOService", CFSTR("IOPlatformUUID"), NULL, 0) == NULL);
    CHECK(CFBridgingRelease(IORegistryEntrySearchCFProperty(platform, "IOService", CFSTR("IOKitBuildVersion"), NULL, 3)) != nil);
    IOObjectRelease(platform);
    IOObjectRelease(root);
}

static void testNetwork(void) {
    io_service_t interface = Find(@{@"BSD Name": @"en0"});
    // A machine need not have one.
    if (interface == 0) return;
    CHECK(IOObjectConformsTo(interface, "IONetworkInterface") && [Name(interface) isEqual:@"en0"]);
    CHECK([Property(interface, CFSTR("BSD Name")) isEqual:@"en0"] && [Property(interface, CFSTR("IOInterfaceUnit")) isEqual:@0]);
    CHECK(Count(@{@"IOProviderClass": @"IONetworkInterface", @"BSD Name": @"en0"}) == 1 && Count(@{@"IOProviderClass": @"IOMedia", @"BSD Name": @"en0"}) == 0);
    char bytes[64];
    uint32_t size = sizeof bytes;
    CHECK(IORegistryEntryGetProperty(interface, "IOBuiltin", bytes, &size) == 0 && (strcmp(bytes, "Yes") == 0 || strcmp(bytes, "No") == 0) && size == strlen(bytes) + 1);
    // The address is the controller's.
    io_object_t controller = 0;
    CHECK(IORegistryEntryGetParentEntry(interface, "IOService", &controller) == 0 && IOObjectConformsTo(controller, "IONetworkController"));
    CHECK(Property(interface, CFSTR("IOMACAddress")) == nil && [Property(controller, CFSTR("IOMACAddress")) length] == 6);
    CHECK([CFBridgingRelease(IORegistryEntrySearchCFProperty(interface, "IOService", CFSTR("IOMACAddress"), NULL, 3)) length] == 6);
    CHECK(IORegistryEntrySearchCFProperty(interface, "IOService", CFSTR("IOMACAddress"), NULL, 2) == NULL);
    NSDictionary *parent = @{@"IOProviderClass": @"IOPlatformExpertDevice"};
    CHECK(Count(@{@"BSD Name": @"en0", @"IOParentMatch": parent}) == 1 && Count(@{@"BSD Name": @"en0", @"IOParentMatch": @{@"IOProviderClass": @"IOMedia"}}) == 0);
    // A boolean is no number.
    id builtin = Property(interface, CFSTR("IOBuiltin"));
    CHECK(Count(@{@"BSD Name": @"en0", @"IOPropertyMatch": @{@"IOBuiltin": builtin}}) == 1 && Count(@{@"BSD Name": @"en0", @"IOPropertyMatch": @{@"IOBuiltin": @([builtin intValue])}}) == 0);
    io_string_t path;
    CHECK(IORegistryEntryGetPath(interface, "IOService", path) == 0 && IORegistryEntryFromPath(0, path) == interface && [@(path) hasSuffix:@"/en0"]);

    // Upward the walk ends at the root, and doesn't include the start.
    io_iterator_t iterator;
    CHECK(IORegistryEntryCreateIterator(interface, "IOService", 3, &iterator) == 0);
    NSArray *above = Names(iterator);
    CHECK(above.count > 2 && [above.lastObject isEqual:@"Root"] && [above[0] isEqual:Name(controller)]);
    CHECK(IORegistryEntryCreateIterator(interface, "IOService", 2, &iterator) == 0 && Names(iterator).count == 1);
    IOObjectRelease(controller);
    IOObjectRelease(interface);
}

static void walk(io_object_t entry, NSMutableArray *names) {
    io_iterator_t iterator;
    IORegistryEntryGetChildIterator(entry, "IOService", &iterator);
    for (io_object_t child; (child = IOIteratorNext(iterator)) != 0; IOObjectRelease(child)) [names addObject:Name(child)], walk(child, names);
    IOObjectRelease(iterator);
}

static void testIterators(void) {
    io_iterator_t iterator;
    io_service_t platform = Find(expert);
    io_name_t name;
    CHECK(IORegistryCreateIterator(0, "IOService", 0, &iterator) == 0 && IOObjectGetClass(iterator, name) == 0 && strcmp(name, "IOUserIterator") == 0);
    CHECK(IORegistryEntryGetName(iterator, name) == badArgument && IOIteratorIsValid(iterator) && !IOIteratorIsValid(platform) && IOIteratorNext(platform) == 0);
    CHECK(IOIteratorNext(iterator) == platform && IOIteratorNext(iterator) == 0);
    IOIteratorReset(iterator);
    CHECK(IOIteratorNext(iterator) == platform);
    CHECK(IORegistryIteratorEnterEntry(iterator) == 0 && IOIteratorNext(iterator) != 0);
    CHECK(IORegistryIteratorExitEntry(iterator) == 0 && IORegistryIteratorExitEntry(iterator) == noDevice);
    IOObjectRelease(iterator);
    CHECK(IOServiceGetMatchingServices(0, IOServiceMatching("IOPlatformExpertDevice"), &iterator) == 0 && IORegistryIteratorEnterEntry(iterator) == badArgument);
    IOObjectRelease(iterator);
    // Each entry comes before those below it. A small part is compared, as entries of the system come and go.
    io_service_t part = Find(@{@"BSD Name": @"en0"});
    if (part != 0) {
        io_object_t controller = 0;
        IORegistryEntryGetParentEntry(part, "IOService", &controller);
        NSMutableArray *below = [NSMutableArray new];
        walk(controller, below);
        CHECK(IORegistryEntryCreateIterator(controller, "IOService", 1, &iterator) == 0 && [Names(iterator) isEqual:below]);
    }
    IOObjectRelease(platform);
}

static void ignore(void *context, io_iterator_t iterator) { (*(int *)context)++; }
static void ignoreInterest(void *context, io_service_t service, uint32_t type, void *argument) {}

static void testNotifications(void) {
    IONotificationPortRef port = IONotificationPortCreate(0);
    int calls = 0;
    io_iterator_t iterator;
    CHECK(port != NULL && IONotificationPortGetMachPort(port) != 0);
    CFRunLoopSourceRef source = IONotificationPortGetRunLoopSource(port);
    CHECK(source != NULL && source == IONotificationPortGetRunLoopSource(port) && CFRunLoopSourceGetOrder(source) == 0);
    CFRunLoopAddSource(CFRunLoopGetCurrent(), source, kCFRunLoopDefaultMode);
    for (NSString *type in @[@"IOServiceFirstMatch", @"IOServiceMatched", @"IOServicePublish", @"IOServiceFirstPublish", @"IOServiceTerminate", @"IOServiceWillTerminate"]) {
        CHECK(IOServiceAddMatchingNotification(port, type.UTF8String, IOServiceMatching("IOPlatformExpertDevice"), ignore, &calls, &iterator) == 0 && iterator != 0);
        CHECK(Names(iterator).count == ([type hasSuffix:@"Terminate"] ? 0 : 1));
        IOIteratorReset(iterator);
        CHECK(IOIteratorNext(iterator) == 0);
        IOObjectRelease(iterator);
    }
    iterator = 5;
    CHECK(IOServiceAddMatchingNotification(port, "Nope", IOServiceMatching("IOPlatformExpertDevice"), ignore, &calls, &iterator) == unsupported && iterator == 5);
    iterator = 5;
    CHECK(IOServiceAddMatchingNotification(port, "IOServiceMatched", NULL, ignore, &calls, &iterator) == badArgument && iterator == 5);
    io_service_t platform = Find(expert);
    for (NSString *type in @[@"IOGeneralInterest", @"IOBusyInterest", @"IOAppPowerStateInterest", @"IOPriorityPowerStateInterest"]) {
        CHECK(IOServiceAddInterestNotification(port, platform, type.UTF8String, ignoreInterest, NULL, &iterator) == 0 && iterator != 0);
        IOObjectRelease(iterator);
    }
    iterator = 5;
    CHECK(IOServiceAddInterestNotification(port, platform, "Nope", ignoreInterest, NULL, &iterator) == unsupported && iterator == 5);
    iterator = 5;
    CHECK(IOServiceAddInterestNotification(port, 0, "IOGeneralInterest", ignoreInterest, NULL, &iterator) == noObject && iterator == 5);
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.05, false);
    CHECK(calls == 0);
    IONotificationPortDestroy(port);
    mach_port_t receiver = 0;
    CHECK(IOCreateReceivePort(53, &receiver) == 0 && receiver != 0 && IOCreateReceivePort(1, &receiver) == badArgument);
}

static void testConnections(void) {
    io_service_t platform = Find(expert);
    io_object_t root = IORegistryGetRootEntry(0);
    uint32_t busy = 5, one = 1;
    mach_timespec_t second = {1, 0};
    CHECK(IOServiceGetBusyState(platform, &busy) == 0 && IOServiceGetBusyState(root, &busy) == badArgument && IOServiceGetBusyState(0, &busy) == noObject);
    CHECK(IOServiceWaitQuiet(platform, &second) == 0 && IOServiceWaitQuiet(0, &second) == noObject && IOKitGetBusyState(0, &busy) == 0 && IOKitWaitQuiet(0, &second) == 0);
    io_connect_t connect = 5;
    CHECK(IOServiceOpen(platform, mach_task_self(), 0, &connect) != 0 && connect == 0);
    connect = 5;
    CHECK(IOServiceOpen(0, mach_task_self(), 0, &connect) == noObject && connect == 5);
    CHECK(IOServiceClose(0) == noObject && IOServiceAuthorize(0, 0) == badArgument && IOServiceOpenAsFileDescriptor(0, 0) == -1);
    uint64_t output[1];
    char bytes[4];
    size_t size = sizeof bytes;
    CHECK(IOConnectCallMethod(0, 0, NULL, 0, NULL, 0, output, &one, bytes, &size) == noObject && one == 1 && size == 4);
    CHECK(IOConnectCallScalarMethod(0, 0, NULL, 0, output, &one) == noObject && IOConnectCallStructMethod(0, 0, NULL, 0, bytes, &size) == noObject);
    CHECK(IOConnectTrap0(0, 0) == badArgument && IOConnectAddRef(0) == 0 && IOConnectRelease(0) == 0 && IOConnectGetService(0, &connect) == noObject);
    CHECK(IOConnectSetNotificationPort(0, 0, 0, 0) == noObject && IOConnectAddClient(0, 0) == noObject && IOConnectSetCFProperty(0, CFSTR("a"), CFSTR("b")) == noObject);
    mach_vm_address_t address = 0;
    mach_vm_size_t length = 0;
    CHECK(IOConnectMapMemory64(0, 0, mach_task_self(), &address, &length, 1) == noObject && IOConnectUnmapMemory64(0, 0, mach_task_self(), 0) == noObject);
    IOCFPlugInInterface **plugIn = (void *)5;
    SInt32 score = 5;
    CFUUIDRef type = CFUUIDCreate(NULL);
    CHECK(IOCreatePlugInInterfaceForService(platform, type, kIOCFPlugInInterfaceID, &plugIn, &score) == unsupported && plugIn == (void *)5 && score == 5);
    CHECK(IOCreatePlugInInterfaceForService(0, type, kIOCFPlugInInterfaceID, &plugIn, &score) == unsupported);
    CFRelease(type);
    IOObjectRelease(platform);
    IOObjectRelease(root);
}

static NSDictionary *Assertion(IOPMAssertionID assertion) { return Dictionary(IOPMAssertionCopyProperties(assertion)); }

static void testAssertions(void) {
    CFStringRef type = kIOPMAssertionTypePreventUserIdleSystemSleep;
    IOPMAssertionID assertion = 7;
    CHECK(IOPMAssertionCreateWithName(type, 255, CFSTR("test"), &assertion) == 0 && assertion != 0);
    NSDictionary *properties = Assertion(assertion);
    CHECK([properties[@"AssertName"] isEqual:@"test"] && [properties[@"AssertType"] isEqual:(__bridge id)type] && [properties[@"AssertLevel"] isEqual:@255]);
    CHECK([properties[@"AssertPID"] isEqual:@(getpid())] && [properties[@"AssertionId"] isEqual:@(assertion)] && [properties[@"AssertStartWhen"] isKindOfClass:NSDate.class]);
    IOPMAssertionRetain(assertion);
    CHECK(IOPMAssertionRelease(assertion) == 0 && Assertion(assertion) != nil && IOPMAssertionRelease(assertion) == 0 && Assertion(assertion) == nil);
    CHECK(IOPMAssertionRelease(assertion) == badArgument && IOPMAssertionRelease(0) == badArgument);

    assertion = 7;
    CHECK(IOPMAssertionCreateWithName(type, 255, NULL, &assertion) == badArgument && assertion == 7);
    CHECK(IOPMAssertionCreateWithName(NULL, 255, CFSTR("test"), &assertion) == badArgument && assertion == 7);
    CHECK(IOPMAssertionCreateWithName(type, 255, CFSTR("test"), NULL) == badArgument);
    CHECK(IOPMAssertionCreateWithName(CFSTR("Zz"), 255, CFSTR("test"), &assertion) == badArgument && assertion == 0);
    CHECK(IOPMAssertionCreateWithProperties((__bridge CFDictionaryRef)@{@"AssertType": (__bridge id)type}, &assertion) == badArgument);

    CHECK(IOPMAssertionCreateWithName(type, 0, CFSTR("test"), &assertion) == 0 && [Assertion(assertion)[@"AssertLevel"] isEqual:@0]);
    CHECK(IOPMAssertionSetProperty(assertion, CFSTR("AssertLevel"), (__bridge CFTypeRef)@255) == 0 && [Assertion(assertion)[@"AssertLevel"] isEqual:@255]);
    CHECK(IOPMAssertionSetProperty(assertion, CFSTR("Zz"), CFSTR("v")) == 0 && [Assertion(assertion)[@"Zz"] isEqual:@"v"]);
    CHECK(IOPMAssertionSetProperty(99999, CFSTR("Zz"), CFSTR("v")) == badArgument);
    CFDictionaryRef all = NULL;
    CHECK(IOPMCopyAssertionsByProcess(&all) == 0 && [Dictionary(all)[@(getpid())] count] == 1);
    CHECK(IOPMCopyAssertionsStatus(&all) == 0 && [Dictionary(all)[(__bridge id)type] intValue] == 1);
    IOPMAssertionRelease(assertion);

    CHECK(IOPMAssertionCreateWithDescription(kIOPMAssertionTypeNoIdleSleep, CFSTR("name"), CFSTR("details"), CFSTR("reason"), NULL, 5, NULL, &assertion) == 0);
    properties = Assertion(assertion);
    CHECK([properties[@"Details"] isEqual:@"details"] && [properties[@"HumanReadableReason"] isEqual:@"reason"] && [properties[@"TimeoutSeconds"] isEqual:@5]);
    CHECK([properties[@"AssertTimeoutTimeLeft"] isEqual:@5] && [properties[@"AssertType"] isEqual:@"NoIdleSleepAssertion"]);
    IOPMAssertionRelease(assertion);
    CHECK(IOPMAssertionCreateWithProperties((__bridge CFDictionaryRef)@{@"AssertType": (__bridge id)type, @"AssertName": @"x", @"Q": @4}, &assertion) == 0);
    CHECK([Assertion(assertion)[@"Q"] isEqual:@4] && [Assertion(assertion)[@"AssertLevel"] isEqual:@255]);
    IOPMAssertionRelease(assertion);
    CHECK(IOPMAssertionCreate(type, 255, &assertion) == 0 && [Assertion(assertion)[@"AssertName"] isEqual:@"Nameless (via IOPMAssertionCreate)"]);
    IOPMAssertionRelease(assertion);
    assertion = 0;
    CHECK(IOPMDeclareNetworkClientActivity(CFSTR("n"), &assertion) == 0 && [Assertion(assertion)[@"TimeoutAction"] isEqual:@"TimeoutActionRelease"]);
    CHECK([Assertion(assertion)[@"TimeoutSeconds"] isEqual:@60] && [Assertion(assertion)[@"AssertType"] isEqual:@"NetworkClientActive"]);
    IOPMAssertionRelease(assertion);
}

static void testPower(void) {
    io_connect_t connect = IOPMFindPowerManagement(0);
    unsigned long minutes = 9;
    CHECK(connect != 0 && IOPMGetAggressiveness(connect, 1, &minutes) == 0 && IOPMGetAggressiveness(0, 1, &minutes) == (IOReturn)0xE00002BC);
    CHECK(IOPMSleepSystem(0) == (IOReturn)0xE00002BC && IOAllowPowerChange(0, 0) == (IOReturn)0xE00002BC && IOCancelPowerChange(0, 0) == (IOReturn)0xE00002BC);
    IOServiceClose(connect);
    CFArrayRef batteries;
    CHECK(IOPMCopyBatteryInfo(0, &batteries) == unsupported);
    IONotificationPortRef port = NULL;
    io_object_t notifier = 0;
    connect = IORegisterForSystemPower(NULL, &port, ignoreInterest, &notifier);
    CHECK(connect != 0 && port != NULL && notifier != 0);
    CHECK(IODeregisterForSystemPower(&notifier) == 0 && notifier == 0 && IODeregisterForSystemPower(&notifier) == 0);
    IONotificationPortDestroy(port);
    IOServiceClose(connect);
    int level = IOGetSystemLoadAdvisory();
    CHECK(level >= 1 && level <= 3 && [Dictionary(IOCopySystemLoadAdvisoryDetailed())[@"CombinedLevel"] isEqual:@(level)]);

    NSArray *sources = CFBridgingRelease(IOPSCopyPowerSourcesInfo());
    CHECK([sources isKindOfClass:NSArray.class] && [CFBridgingRelease(IOPSCopyPowerSourcesList((__bridge CFTypeRef)sources)) isEqual:sources]);
    CHECK(IOPSCopyPowerSourcesList(NULL) == NULL && IOPSGetPowerSourceDescription((__bridge CFTypeRef)sources, CFSTR("zz")) == (CFTypeRef)CFSTR("zz"));
    CHECK([(__bridge id)IOPSGetProvidingPowerSourceType((__bridge CFTypeRef)@[]) isEqual:@"AC Power"]);
    CFRunLoopSourceRef source = IOPSNotificationCreateRunLoopSource((void *)abort, NULL), limited = IOPSCreateLimitedPowerNotification((void *)abort, NULL);
    CHECK(source != NULL && limited != NULL);
    CFRelease(source);
    CFRelease(limited);
}

static void testElements(void) {
    IOHIDElementRef element = IOHIDElementCreateWithDictionary(NULL, (__bridge CFDictionaryRef)@{@"ElementCookie": @7, @"Type": @2, @"UsagePage": @9, @"Usage": @3, @"Size": @8, @"Max": @255});
    IOHIDElementRef other = IOHIDElementCreateWithDictionary(NULL, (__bridge CFDictionaryRef)@{});
    CHECK(CFGetTypeID(element) == IOHIDElementGetTypeID() && IOHIDElementGetTypeID() != IOHIDValueGetTypeID());
    CHECK(IOHIDElementGetCookie(element) == 0 && IOHIDElementGetType(element) == 0 && IOHIDElementGetUsagePage(element) == 0 && IOHIDElementGetUsage(element) == 0);
    CHECK(IOHIDElementGetReportSize(element) == 0 && IOHIDElementGetReportCount(element) == 0 && IOHIDElementGetLogicalMax(element) == 0);
    CHECK(IOHIDElementIsArray(element) && IOHIDElementHasPreferredState(element) && !IOHIDElementHasNullState(element) && !IOHIDElementIsRelative(element));
    CHECK(IOHIDElementGetDevice(element) == NULL && IOHIDElementGetParent(element) == NULL && IOHIDElementGetChildren(element) == NULL && IOHIDElementGetName(element) == NULL);
    CHECK(IOHIDElementGetProperty(element, CFSTR("Usage")) == NULL && IOHIDElementSetProperty(element, CFSTR("Zz"), CFSTR("v")) && CFEqual(IOHIDElementGetProperty(element, CFSTR("Zz")), CFSTR("v")));
    CHECK(IOHIDElementCopyAttached(element) == NULL);
    IOHIDElementAttach(element, other);
    NSArray *attached = CFBridgingRelease(IOHIDElementCopyAttached(element));
    CHECK([attached containsObject:(__bridge id)element]);
    IOHIDElementDetach(element, other);

    IOHIDValueRef value = IOHIDValueCreateWithIntegerValue(NULL, element, 123, 200);
    CHECK(CFGetTypeID(value) == IOHIDValueGetTypeID() && IOHIDValueGetTimeStamp(value) == 123 && IOHIDValueGetElement(value) == element);
    CHECK(IOHIDValueGetLength(value) == 0 && IOHIDValueGetIntegerValue(value) == 0 && isnan(IOHIDValueGetScaledValue(value, kIOHIDValueScaleTypePhysical)));
    CHECK(IOHIDValueCreateWithBytes(NULL, element, 5, (const uint8_t *)"", 0) == NULL);
    CFRelease(value);
    CFRelease(element);
    CFRelease(other);

    IOHIDManagerRef manager = IOHIDManagerCreate(NULL, 0);
    CHECK(CFGetTypeID(manager) == IOHIDManagerGetTypeID() && IOHIDManagerCopyDevices(manager) == NULL);
    IOHIDManagerSetDeviceMatching(manager, (__bridge CFDictionaryRef)@{@"VendorID": @0xFFFE});
    CHECK(IOHIDManagerCopyDevices(manager) == NULL);
    CHECK(IOHIDManagerGetProperty(manager, CFSTR("Zz")) == NULL && IOHIDManagerSetProperty(manager, CFSTR("Zz"), CFSTR("v")) && CFEqual(IOHIDManagerGetProperty(manager, CFSTR("Zz")), CFSTR("v")));
    CFRelease(manager);
    io_service_t platform = Find(expert);
    CHECK(IOHIDDeviceCreate(NULL, 0) == NULL && IOHIDDeviceCreate(NULL, platform) == NULL);
    IOObjectRelease(platform);
}

// MARK: With the platform library of the tests

static void (*mockConnect)(uint64_t, bool), (*mockMove)(uint64_t, uint32_t, double, double, double), (*mockSleep)(bool), (*mockCharge)(double, bool);
static uint32_t (*mockInhibitions)(void);

static int arrivals, departures, availabilities, terminations, reportLength;
static IOHIDDeviceRef pad;
static NSMutableArray *values;
static uint8_t lastReport[64];
static void arrived(void *context, IOReturn result, void *sender, IOHIDDeviceRef device) { arrivals++, pad = (IOHIDDeviceRef)CFRetain(device); }
static void left(void *context, IOReturn result, void *sender, IOHIDDeviceRef device) { departures++; }
static void removed(void *context, IOReturn result, void *sender) { departures += 100; }
static void changed(void *context, IOReturn result, void *sender, IOHIDValueRef value) {
    IOHIDElementRef element = IOHIDValueGetElement(value);
    [values addObject:@[@(IOHIDElementGetUsagePage(element)), @(IOHIDElementGetUsage(element)), @(IOHIDValueGetIntegerValue(value))]];
}
static void available(void *context, IOReturn result, void *sender) { availabilities++; }
static void reported(void *context, IOReturn result, void *sender, IOHIDReportType type, uint32_t identifier, uint8_t *report, CFIndex length) {
    reportLength = (int)length;
    memcpy(lastReport, report, MIN(length, 64));
}
static void terminated(void *context, io_service_t service, uint32_t message, void *argument) { if (message == 0xE0000010) terminations++; }

static IOHIDElementRef Element(uint32_t page, uint32_t usage) {
    NSArray *found = CFBridgingRelease(IOHIDDeviceCopyMatchingElements(pad, (__bridge CFDictionaryRef)@{@"UsagePage": @(page), @"Usage": @(usage)}, 0));
    // The device keeps its elements.
    return (__bridge IOHIDElementRef)found.lastObject;
}

static void testGamepad(void) {
    static int matches, terminates;
    io_iterator_t matched, gone;
    io_object_t interest;
    IONotificationPortRef port = IONotificationPortCreate(0);
    CFRunLoopAddSource(CFRunLoopGetCurrent(), IONotificationPortGetRunLoopSource(port), kCFRunLoopDefaultMode);
    CHECK(IOServiceAddMatchingNotification(port, "IOServiceFirstMatch", IOServiceMatching("IOHIDDevice"), ignore, &matches, &matched) == 0 && IOIteratorNext(matched) == 0);
    CHECK(IOServiceAddMatchingNotification(port, "IOServiceTerminate", IOServiceMatching("IOHIDDevice"), ignore, &terminates, &gone) == 0 && IOIteratorNext(gone) == 0);

    IOHIDManagerRef manager = IOHIDManagerCreate(NULL, 0);
    IOHIDManagerSetDeviceMatching(manager, (__bridge CFDictionaryRef)@{@"DeviceUsagePage": @1, @"DeviceUsage": @5});
    IOHIDManagerRegisterDeviceMatchingCallback(manager, arrived, NULL);
    IOHIDManagerRegisterDeviceRemovalCallback(manager, left, NULL);
    IOHIDManagerRegisterInputValueCallback(manager, changed, NULL);
    IOHIDManagerScheduleWithRunLoop(manager, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    CHECK(IOHIDManagerOpen(manager, 0) == 0 && IOHIDManagerCopyDevices(manager) == NULL);
    mockConnect(9, true);
    // The manager and the notification port hear of the device apart, in either order.
    CHECK(Wait(^{ return (BOOL)(arrivals > 0 && matches > 0); }));
    CHECK(arrivals == 1);
    CHECK(matches == 1);
    io_service_t service = IOIteratorNext(matched);
    CHECK(service != 0 && IOObjectConformsTo(service, "IOHIDDevice") && IOHIDDeviceGetService(pad) == service && IOIteratorNext(matched) == 0);
    CHECK(((NSSet *)CFBridgingRelease(IOHIDManagerCopyDevices(manager))).count == 1);
    CHECK(IOServiceAddInterestNotification(port, service, "IOGeneralInterest", terminated, NULL, &interest) == 0);

    CHECK(CFGetTypeID(pad) == IOHIDDeviceGetTypeID() && IOHIDDeviceConformsTo(pad, 1, 5) && !IOHIDDeviceConformsTo(pad, 1, 6));
    CHECK([(__bridge id)IOHIDDeviceGetProperty(pad, CFSTR("VendorID")) isEqual:@0x045E] && [(__bridge id)IOHIDDeviceGetProperty(pad, CFSTR("PrimaryUsage")) isEqual:@5]);
    CHECK(IOHIDDeviceGetProperty(pad, CFSTR("Zz")) == NULL && IOHIDDeviceSetProperty(pad, CFSTR("Zz"), CFSTR("v")) && CFEqual(IOHIDDeviceGetProperty(pad, CFSTR("Zz")), CFSTR("v")));
    NSArray *elements = CFBridgingRelease(IOHIDDeviceCopyMatchingElements(pad, NULL, 0));
    IOHIDElementRef first = (__bridge IOHIDElementRef)elements[0], button = Element(9, 1), axis = Element(1, 0x30), trigger = Element(1, 0x35);
    CHECK(elements.count == 22 && IOHIDElementGetType(first) == kIOHIDElementTypeCollection && CFArrayGetCount(IOHIDElementGetChildren(first)) == 21);
    CHECK(IOHIDElementGetParent(button) == first && IOHIDElementGetDevice(button) == pad && IOHIDElementGetParent(first) == NULL && IOHIDElementGetType(button) == kIOHIDElementTypeInput_Button);
    CHECK(IOHIDElementGetLogicalMin(axis) == -32768 && IOHIDElementGetPhysicalMax(axis) == 32767 && IOHIDElementGetReportSize(axis) == 16);
    CHECK(IOHIDDeviceCopyMatchingElements(pad, (__bridge CFDictionaryRef)@{@"UsagePage": @0x7777}, 0) == NULL);

    // Values as they come.
    values = [NSMutableArray new];
    uint8_t buffer[64];
    IOHIDDeviceRegisterInputReportCallback(pad, buffer, sizeof buffer, reported, NULL);
    IOHIDQueueRef queue = IOHIDQueueCreate(NULL, pad, 2, 0);
    IOHIDQueueAddElement(queue, button);
    IOHIDQueueRegisterValueAvailableCallback(queue, available, NULL);
    IOHIDQueueStart(queue);
    CHECK(IOHIDQueueContainsElement(queue, button) && !IOHIDQueueContainsElement(queue, axis) && IOHIDQueueGetDepth(queue) == 2 && IOHIDQueueGetDevice(queue) == pad);
    mockMove(9, 1 << 0 | 1 << 7, 1, -0.5, 1);
    CHECK(Wait(^{ return (BOOL)(values.count == 5 && reportLength != 0); }));
    CHECK([values isEqual:(@[@[@9, @1, @1], @[@9, @9, @1], @[@1, @0x30, @32767], @[@1, @0x31, @-16384], @[@1, @0x35, @255]])]);
    CHECK(reportLength == 12 && lastReport[0] == 1 && lastReport[1] == 1 && lastReport[2] == 0xFF && lastReport[3] == 0x7F && lastReport[11] == 255);
    CFIndex length = sizeof buffer;
    CHECK(IOHIDDeviceGetReport(pad, kIOHIDReportTypeInput, 0, buffer, &length) == 0 && length == 12 && memcmp(buffer, lastReport, 12) == 0);
    IOHIDValueRef value = NULL;
    CHECK(IOHIDDeviceGetValue(pad, trigger, &value) == 0 && IOHIDValueGetIntegerValue(value) == 255 && IOHIDValueGetScaledValue(value, kIOHIDValueScaleTypePhysical) == 255);
    IOHIDElementSetProperty(trigger, CFSTR(kIOHIDElementCalibrationMinKey), (__bridge CFTypeRef)@-100);
    IOHIDElementSetProperty(trigger, CFSTR(kIOHIDElementCalibrationMaxKey), (__bridge CFTypeRef)@100);
    CHECK(IOHIDValueGetScaledValue(value, kIOHIDValueScaleTypeCalibrated) == 100);
    CFDictionaryRef several = NULL;
    CHECK(IOHIDDeviceCopyValueMultiple(pad, (__bridge CFArrayRef)@[(__bridge id)trigger, (__bridge id)axis], &several) == 0 && CFDictionaryGetCount(several) == 2 && CFDictionaryGetValue(several, trigger) == value);
    CFRelease(several);
    IOHIDTransactionRef transaction = IOHIDTransactionCreate(NULL, pad, kIOHIDTransactionDirectionTypeInput, 0);
    IOHIDTransactionAddElement(transaction, axis);
    CHECK(IOHIDTransactionContainsElement(transaction, axis) && IOHIDTransactionGetValue(transaction, axis, 0) == NULL && IOHIDTransactionCommit(transaction) == 0);
    CHECK(IOHIDValueGetIntegerValue(IOHIDTransactionGetValue(transaction, axis, 0)) == 32767);
    IOHIDTransactionClear(transaction);
    CHECK(!IOHIDTransactionContainsElement(transaction, axis));
    IOHIDTransactionSetDirection(transaction, kIOHIDTransactionDirectionTypeOutput);
    IOHIDTransactionAddElement(transaction, axis);
    CHECK(!IOHIDTransactionContainsElement(transaction, axis));
    CFRelease(transaction);

    // Only what the program wants.
    [values removeAllObjects];
    IOHIDManagerSetInputValueMatching(manager, (__bridge CFDictionaryRef)@{@"UsagePage": @9});
    mockMove(9, 0, 0, 0, 0);
    CHECK(Wait(^{ return (BOOL)(values.count == 2); }) && availabilities == 1);
    IOHIDValueRef next = IOHIDQueueCopyNextValue(queue);
    CHECK(next != NULL && IOHIDValueGetIntegerValue(next) == 1);
    CFRelease(next);
    next = IOHIDQueueCopyNextValueWithTimeout(queue, 0.05);
    CHECK(next != NULL && IOHIDValueGetIntegerValue(next) == 0 && IOHIDQueueCopyNextValueWithTimeout(queue, 0.02) == NULL);
    CFRelease(next);
    CFRelease(queue);

    // Another device object for the same service is closed until it is opened.
    IOHIDDeviceRef same = IOHIDDeviceCreate(NULL, service);
    IOHIDElementRef sameButton = (IOHIDElementRef)CFArrayGetValueAtIndex(IOHIDElementGetChildren((__bridge IOHIDElementRef)((NSArray *)CFBridgingRelease(IOHIDDeviceCopyMatchingElements(same, NULL, 0)))[0]), 0);
    CHECK(IOHIDDeviceGetValue(same, sameButton, &value) == notOpen && IOHIDDeviceClose(same, 0) == notOpen && IOHIDDeviceGetReport(same, 0, 0, buffer, &length) == notOpen);
    CHECK(IOHIDDeviceOpen(same, 0) == 0 && IOHIDDeviceGetValue(same, sameButton, &value) == 0 && IOHIDValueGetIntegerValue(value) == 0);
    CHECK(IOHIDDeviceSetReport(same, kIOHIDReportTypeOutput, 0, buffer, 1) == unsupported && IOHIDDeviceClose(same, 0) == 0);
    CFRelease(same);

    // The older interface.
    IOCFPlugInInterface **plugIn = NULL;
    IOHIDDeviceInterface122 **device = NULL;
    SInt32 score = 5;
    CHECK(IOCreatePlugInInterfaceForService(service, kIOHIDDeviceUserClientTypeID, kIOCFPlugInInterfaceID, &plugIn, &score) == 0 && score == 0);
    CHECK((*plugIn)->QueryInterface(plugIn, CFUUIDGetUUIDBytes(kIOHIDQueueInterfaceID), (LPVOID *)&device) != 0 && device == NULL);
    CHECK((*plugIn)->QueryInterface(plugIn, CFUUIDGetUUIDBytes(kIOHIDDeviceInterfaceID), (LPVOID *)&device) == 0 && device != NULL);
    CHECK(IODestroyPlugInInterface(plugIn) == 0);
    IOHIDEventStruct event;
    CHECK((*device)->getElementValue(device, 2, &event) == notOpen && (*device)->open(device, 0) == 0 && (*device)->getElementValue(device, 2, &event) == 0 && event.value == 0);
    NSArray *described = Property(service, CFSTR("Elements"));
    CHECK([described[0][@"Elements"] count] == 21 && [described[0][@"Elements"][0][@"ElementCookie"] isEqual:@2]);
    CFArrayRef found = NULL;
    CHECK((*device)->copyMatchingElements(device, NULL, &found) == 0 && [CFBridgingRelease(found) count] == 22);
    IOHIDQueueInterface **events = (*device)->allocQueue(device);
    CFRunLoopSourceRef source = NULL;
    CHECK((*events)->create(events, 0, 8) == 0 && (*events)->addElement(events, 2, 0) == 0 && (*events)->hasElement(events, 2) && (*events)->addElement(events, 99, 0) == badArgument);
    CHECK((*events)->createAsyncEventSource(events, &source) == 0 && source != NULL && (*events)->getAsyncEventSource(events) == source && (*events)->start(events) == 0);
    AbsoluteTime zero = {0};
    CHECK((*events)->getNextEvent(events, &event, zero, 0) == (IOReturn)0xE00002E7);
    mockMove(9, 1, 0, 0, 0);
    CHECK((*events)->getNextEvent(events, &event, zero, 1000) == 0 && event.value == 1 && event.elementCookie == 2 && event.type == kIOHIDElementTypeInput_Button);
    CHECK((*events)->dispose(events) == 0 && (*events)->Release(events) == 0 && (*device)->close(device) == 0 && (*device)->Release(device) == 0);
    CFRelease(source);

    // It goes.
    IOHIDDeviceRegisterRemovalCallback(pad, removed, NULL);
    mockConnect(9, false);
    CHECK(Wait(^{ return (BOOL)(departures == 101 && terminations == 1 && terminates == 1); }));
    io_service_t last = IOIteratorNext(gone);
    CHECK(last == service && Count(@{@"IOProviderClass": @"IOHIDDevice"}) == 0 && IOHIDManagerCopyDevices(manager) == NULL && IOHIDDeviceOpen(pad, 0) != 0);
    CHECK(IOHIDManagerClose(manager, 0) == 0);
    CFRelease(manager);
    CFRelease(pad);
    for (NSNumber *object in @[@(matched), @(gone), @(interest), @(service), @(last)]) IOObjectRelease(object.unsignedIntValue);
    IONotificationPortDestroy(port);
}

static uint32_t sleepMessages[4];
static int sleepCount;
static void slept(void *context, io_service_t service, uint32_t message, void *argument) { if (sleepCount < 4) sleepMessages[sleepCount++] = message; }
static int powerChanges, kindChanges;
static void count(void *context) { (*(int *)context)++; }

static void testMockPower(void) {
    CHECK([CFBridgingRelease(IOPSCopyPowerSourcesInfo()) count] == 0 && IOPSGetTimeRemainingEstimate() == -2 && IOPSGetBatteryWarningLevel() == 1);
    CFRunLoopSourceRef source = IOPSNotificationCreateRunLoopSource(count, &powerChanges), limited = IOPSCreateLimitedPowerNotification(count, &kindChanges);
    CFRunLoopAddSource(CFRunLoopGetCurrent(), source, kCFRunLoopDefaultMode);
    CFRunLoopAddSource(CFRunLoopGetCurrent(), limited, kCFRunLoopDefaultMode);
    mockCharge(0.8, false);
    CHECK(Wait(^{ return (BOOL)(powerChanges == 1); }) && kindChanges == 0);
    NSArray *sources = CFBridgingRelease(IOPSCopyPowerSourcesInfo());
    CHECK(sources.count == 1 && [sources[0][@"Current Capacity"] isEqual:@80] && [sources[0][@"Is Charging"] isEqual:@YES] && [sources[0][@"Type"] isEqual:@"InternalBattery"]);
    CHECK(Count(@{@"IOProviderClass": @"IOPMPowerSource"}) == 1);
    mockCharge(0.04, true);
    CHECK(Wait(^{ return (BOOL)(powerChanges == 2); }) && kindChanges == 1);
    sources = CFBridgingRelease(IOPSCopyPowerSourcesInfo());
    CHECK([(__bridge id)IOPSGetProvidingPowerSourceType((__bridge CFTypeRef)sources) isEqual:@"Battery Power"] && IOPSGetTimeRemainingEstimate() == -1 && IOPSGetBatteryWarningLevel() == 3);
    CFRunLoopSourceInvalidate(source);
    CFRunLoopSourceInvalidate(limited);
    CFRelease(source);
    CFRelease(limited);

    IOPMAssertionID system = 0, display = 0;
    CHECK(mockInhibitions() == 0 && IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleSystemSleep, 255, CFSTR("a"), &system) == 0 && mockInhibitions() == 1);
    CHECK(IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleDisplaySleep, 255, CFSTR("b"), &display) == 0 && mockInhibitions() == 5);
    CHECK(IOPMAssertionSetProperty(display, CFSTR("AssertLevel"), (__bridge CFTypeRef)@0) == 0 && mockInhibitions() == 1);
    IOPMAssertionRelease(display);
    CHECK(IOPMAssertionRelease(system) == 0 && mockInhibitions() == 0);
    CHECK(IOPMAssertionCreateWithDescription(kIOPMAssertionTypePreventUserIdleSystemSleep, CFSTR("c"), NULL, NULL, NULL, 0.05, kIOPMAssertionTimeoutActionRelease, &system) == 0);
    CHECK(Wait(^{ return (BOOL)(mockInhibitions() == 0); }) && Assertion(system) == nil);

    IONotificationPortRef port = NULL;
    io_object_t notifier = 0;
    io_connect_t connect = IORegisterForSystemPower(NULL, &port, slept, &notifier);
    CFRunLoopAddSource(CFRunLoopGetCurrent(), IONotificationPortGetRunLoopSource(port), kCFRunLoopDefaultMode);
    mockSleep(true);
    CHECK(Wait(^{ return (BOOL)(sleepCount == 1); }) && sleepMessages[0] == 0xE0000280 && IOAllowPowerChange(connect, 1) == 0);
    mockSleep(false);
    CHECK(Wait(^{ return (BOOL)(sleepCount == 3); }) && sleepMessages[1] == 0xE0000320 && sleepMessages[2] == 0xE0000300);
    IODeregisterForSystemPower(&notifier);
    IONotificationPortDestroy(port);
    IOServiceClose(connect);
}

int main(void) {
    @autoreleasepool {
        expert = @{@"IOProviderClass": @"IOPlatformExpertDevice"};
        testMatchingDictionaries();
        testMatching();
        testObjects();
        testRegistry();
        testNetwork();
        testIterators();
        testNotifications();
        testConnections();
        testAssertions();
        testPower();
        testElements();
        const char *path = getenv("TKP_PLATFORM_LIBRARY");
        void *platform = path ? dlopen(path, RTLD_NOW) : NULL;
        if (platform) {
            mockConnect = dlsym(platform, "mockConnect"), mockMove = dlsym(platform, "mockMove"), mockSleep = dlsym(platform, "mockSleep");
            mockCharge = dlsym(platform, "mockCharge"), mockInhibitions = dlsym(platform, "mockInhibitions");
            testGamepad();
            testMockPower();
        }
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
