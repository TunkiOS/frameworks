// Tests of DiskArbitration through its public interface. They hold for the system's framework too: compiled with
// SYSTEM defined, the program tests that, and leaves out what would ask the system's daemon to do something to a
// disk (claims, mounting, unmounting, ejecting, renaming). What was observed is of macOS 27.0.
#import <DiskArbitration/DiskArbitration.h>
#import <Foundation/Foundation.h>
#include <sys/mount.h>
#include <sys/stat.h>

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)

static void Spin(NSTimeInterval seconds) { [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:seconds]]; }

static void TestSessions(void) {
    DASessionRef session = DASessionCreate(NULL);
    CHECK(session != NULL);
    CHECK(CFGetTypeID(session) == DASessionGetTypeID());
    CHECK(DASessionGetTypeID() != DADiskGetTypeID());
    NSString *name = CFBridgingRelease(CFCopyTypeIDDescription(DASessionGetTypeID()));
    CHECK([name isEqual:@"DASession"]);
    name = CFBridgingRelease(CFCopyTypeIDDescription(DADiskGetTypeID()));
    CHECK([name isEqual:@"DADisk"]);
    CFRetain(session);
    CFRelease(session);
    DASessionScheduleWithRunLoop(session, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    DASessionUnscheduleFromRunLoop(session, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    DASessionSetDispatchQueue(session, dispatch_get_main_queue());
    DASessionSetDispatchQueue(session, NULL);
    CFRelease(session);
}

static void TestDisks(void) {
    DASessionRef session = DASessionCreate(NULL);
    DADiskRef root = DADiskCreateFromVolumePath(NULL, session, (__bridge CFURLRef)[NSURL fileURLWithPath:@"/"]);
    CHECK(root != NULL);
    if (!root) return;
    CHECK(CFGetTypeID(root) == DADiskGetTypeID());

    // The root is on a slice, named without "/dev/", as the system's list of mounts has it.
    struct statfs mounted;
    statfs("/", &mounted);
    const char *name = DADiskGetBSDName(root);
    CHECK(name != NULL && strncmp(name, "disk", 4) == 0);
    CHECK(name != NULL && strncmp(mounted.f_mntfromname, "/dev/", 5) == 0 && strcmp(name, mounted.f_mntfromname + 5) == 0);

    NSDictionary *description = CFBridgingRelease(DADiskCopyDescription(root));
    CHECK(description != nil);
    CHECK([description[(__bridge id)kDADiskDescriptionVolumeKindKey] isEqual:@(mounted.f_fstypename)]);
    CHECK([description[(__bridge id)kDADiskDescriptionVolumeMountableKey] isEqual:@YES]);
    CHECK([description[(__bridge id)kDADiskDescriptionVolumeNetworkKey] isEqual:@NO]);
    CHECK([[description[(__bridge id)kDADiskDescriptionVolumePathKey] path] isEqual:@"/"]);
    CHECK([description[(__bridge id)kDADiskDescriptionVolumeNameKey] length] > 0);
    NSString *volumeName;
    [[NSURL fileURLWithPath:@"/"] getResourceValue:&volumeName forKey:NSURLVolumeNameKey error:NULL];
    CHECK([description[(__bridge id)kDADiskDescriptionVolumeNameKey] isEqual:volumeName]);
    CHECK(name != NULL && [description[(__bridge id)kDADiskDescriptionMediaBSDNameKey] isEqual:@(name)]);
    CHECK([description[(__bridge id)kDADiskDescriptionMediaBSDUnitKey] intValue] == atoi(name + 4));
    CHECK([description[(__bridge id)kDADiskDescriptionMediaKindKey] isEqual:@"IOMedia"]);
    CHECK([description[(__bridge id)kDADiskDescriptionMediaLeafKey] isEqual:@YES]);
    CHECK([description[(__bridge id)kDADiskDescriptionMediaWholeKey] isEqual:@NO]);
    CHECK([description[(__bridge id)kDADiskDescriptionMediaWritableKey] boolValue] == !(mounted.f_flags & MNT_RDONLY));
    CHECK([description[(__bridge id)kDADiskDescriptionMediaBlockSizeKey] longLongValue] == mounted.f_bsize);
    CHECK([description[(__bridge id)kDADiskDescriptionMediaSizeKey] longLongValue] > 0);
    CHECK(description[(__bridge id)kDADiskDescriptionMediaEjectableKey] != nil);
    CHECK(description[(__bridge id)kDADiskDescriptionMediaRemovableKey] != nil);
    CHECK(description[(__bridge id)kDADiskDescriptionDeviceInternalKey] != nil);
    struct stat device;
    char path[64];
    snprintf(path, sizeof path, "/dev/%s", name);
    CHECK(stat(path, &device) == 0);
    CHECK([description[(__bridge id)kDADiskDescriptionMediaBSDMajorKey] intValue] == major(device.st_rdev));
    CHECK([description[(__bridge id)kDADiskDescriptionMediaBSDMinorKey] intValue] == minor(device.st_rdev));

    // Two references to one disk are equal, however they were made.
    DADiskRef again = DADiskCreateFromVolumePath(NULL, session, (__bridge CFURLRef)[NSURL fileURLWithPath:@"/"]);
    CHECK(again != root && CFEqual(again, root) && CFHash(again) == CFHash(root));
    DADiskRef named = DADiskCreateFromBSDName(NULL, session, name);
    CHECK(named != NULL && CFEqual(named, root));
    DADiskRef device2 = DADiskCreateFromBSDName(NULL, session, path);
    CHECK(device2 != NULL && CFEqual(device2, root));
    CHECK(strcmp(DADiskGetBSDName(device2), name) == 0);

    // Only the place something is mounted at is a volume.
    CHECK(DADiskCreateFromVolumePath(NULL, session, (__bridge CFURLRef)[NSURL fileURLWithPath:@"/usr"]) == NULL);
    CHECK(DADiskCreateFromVolumePath(NULL, session, (__bridge CFURLRef)[NSURL fileURLWithPath:@"/etc/hosts"]) == NULL);
    CHECK(DADiskCreateFromVolumePath(NULL, session, (__bridge CFURLRef)[NSURL fileURLWithPath:@"/no-such-place-here"]) == NULL);

    // The file system of device files is a disk with no name and nothing known of it.
    DADiskRef devices = DADiskCreateFromVolumePath(NULL, session, (__bridge CFURLRef)[NSURL fileURLWithPath:@"/dev"]);
    CHECK(devices != NULL);
    if (devices) {
        CHECK(DADiskGetBSDName(devices) == NULL);
        CHECK(DADiskCopyDescription(devices) == NULL);
        CHECK(DADiskCopyWholeDisk(devices) == NULL);
    }

    // A whole disk.
    DADiskRef whole = DADiskCopyWholeDisk(root);
    CHECK(whole != NULL && !CFEqual(whole, root));
    if (whole) {
        char expected[32];
        snprintf(expected, sizeof expected, "disk%d", atoi(name + 4));
        CHECK(strcmp(DADiskGetBSDName(whole), expected) == 0);
        NSDictionary *wholeDescription = CFBridgingRelease(DADiskCopyDescription(whole));
        CHECK([wholeDescription[(__bridge id)kDADiskDescriptionMediaWholeKey] isEqual:@YES]);
        CHECK([wholeDescription[(__bridge id)kDADiskDescriptionMediaLeafKey] isEqual:@NO]);
        CHECK([wholeDescription[(__bridge id)kDADiskDescriptionVolumeMountableKey] isEqual:@NO]);
        CHECK([wholeDescription[(__bridge id)kDADiskDescriptionVolumeNetworkKey] isEqual:@NO]);
        CHECK(wholeDescription[(__bridge id)kDADiskDescriptionVolumePathKey] == nil);
        CHECK(wholeDescription[(__bridge id)kDADiskDescriptionVolumeKindKey] == nil);
        CHECK([wholeDescription[(__bridge id)kDADiskDescriptionMediaBSDNameKey] isEqual:@(expected)]);
        DADiskRef wholeOfWhole = DADiskCopyWholeDisk(whole);
        CHECK(wholeOfWhole != NULL && CFEqual(wholeOfWhole, whole));
    }

    // A name no disk has still gives a disk, with the name and nothing else.
    DADiskRef nothing = DADiskCreateFromBSDName(NULL, session, "disk99s9"), word = DADiskCreateFromBSDName(NULL, session, "hello");
    CHECK(nothing != NULL && word != NULL);
    CHECK(strcmp(DADiskGetBSDName(nothing), "disk99s9") == 0 && strcmp(DADiskGetBSDName(word), "hello") == 0);
    CHECK(DADiskCopyDescription(nothing) == NULL && DADiskCopyDescription(word) == NULL);
    CHECK(DADiskCopyWholeDisk(nothing) == NULL && DADiskCopyWholeDisk(word) == NULL);
    CHECK(DADiskCopyIOMedia(nothing) == 0);
    CHECK(DADiskGetOptions(root) == kDADiskOptionDefault);
    CHECK(!DADiskIsClaimed(root));
}

static void TestDissenters(void) {
    DADissenterRef busy = DADissenterCreate(NULL, kDAReturnBusy, CFSTR("why"));
    CHECK(DADissenterGetStatus(busy) == kDAReturnBusy);
    CHECK((unsigned)DADissenterGetStatus(busy) == 0xF8DA0002);
    CHECK(CFEqual(DADissenterGetStatusString(busy), CFSTR("why")));
    CHECK(CFGetTypeID(busy) == CFDictionaryGetTypeID());
    NSDictionary *entries = (__bridge NSDictionary *)busy;
    CHECK(entries.count == 3);
    CHECK([entries[@"DAStatus"] intValue] == kDAReturnBusy && [entries[@"DAStatusString"] isEqual:@"why"]);
    CHECK([entries[@"DAProcessID"] intValue] == getpid());
    DADissenterRef silent = DADissenterCreate(NULL, kDAReturnNotPermitted, NULL);
    CHECK(DADissenterGetStatus(silent) == kDAReturnNotPermitted);
    CHECK(DADissenterGetStatusString(silent) == NULL);
    CHECK(((__bridge NSDictionary *)silent).count == 2);
    CHECK((unsigned)kDAReturnUnsupported == 0xF8DA000C);
}

static void TestConstants(void) {
    CHECK([(__bridge id)kDADiskDescriptionMatchMediaWhole isEqual:@{@"DAMediaWhole": @YES}]);
    CHECK([(__bridge id)kDADiskDescriptionMatchMediaUnformatted isEqual:@{@"DAMediaSize": @0}]);
    CHECK([(__bridge id)kDADiskDescriptionMatchVolumeMountable isEqual:@{@"DAVolumeMountable": @YES}]);
    CHECK([(__bridge id)kDADiskDescriptionMatchVolumeUnrecognized isEqual:@{@"DAVolumeMountable": @NO}]);
    CHECK([(__bridge id)kDADiskDescriptionWatchVolumeName isEqual:@[@"DAVolumeName"]]);
    CHECK([(__bridge id)kDADiskDescriptionWatchVolumePath isEqual:@[@"DAVolumePath"]]);
    CHECK(CFEqual(kDADiskDescriptionMediaBSDNameKey, CFSTR("DAMediaBSDName")));
}

static NSMutableArray<NSString *> *appeared, *wholes, *order;
static int contexts;

static void Appeared(DADiskRef disk, void *context) {
    if (context == &contexts) contexts++;
    const char *name = DADiskGetBSDName(disk);
    [appeared addObject:name ? @(name) : @""];
    [order addObject:@"appeared"];
}
static void WholeAppeared(DADiskRef disk, void *context) {
    const char *name = DADiskGetBSDName(disk);
    [wholes addObject:name ? @(name) : @""];
}
static void PeekLate(DADiskRef disk, void *context) { [order addObject:@"late"]; }
static void PeekEarly(DADiskRef disk, void *context) { [order addObject:@"early"]; }
static void Never(DADiskRef disk, void *context) { [appeared addObject:@"never"]; }

static void TestCallbacks(void) {
    appeared = [NSMutableArray new];
    wholes = [NSMutableArray new];
    order = [NSMutableArray new];
    DASessionRef session = DASessionCreate(NULL);
    DARegisterDiskAppearedCallback(session, NULL, Appeared, &contexts);
    DARegisterDiskAppearedCallback(session, kDADiskDescriptionMatchMediaWhole, WholeAppeared, NULL);
    DARegisterDiskAppearedCallback(session, NULL, Never, NULL);
    DAUnregisterCallback(session, Never, NULL);
    // Nothing is told while the session is scheduled nowhere.
    Spin(0.3);
    CHECK(appeared.count == 0);
    DASessionScheduleWithRunLoop(session, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow:5];
    struct statfs mounted;
    statfs("/", &mounted);
    NSString *root = @(mounted.f_mntfromname + 5);
    while (![appeared containsObject:root] && limit.timeIntervalSinceNow > 0) Spin(0.05);
    Spin(0.3);
    // Every disk there is appears, the root's and its whole disk among them; a pattern chooses.
    CHECK([appeared containsObject:root]);
    CHECK(![appeared containsObject:@"never"]);
    CHECK(contexts == (int)appeared.count);
    NSString *whole = [NSString stringWithFormat:@"disk%d", atoi(root.UTF8String + 4)];
    CHECK([appeared containsObject:whole]);
    CHECK([wholes containsObject:whole]);
    CHECK(![wholes containsObject:root]);
    DAUnregisterCallback(session, Appeared, &contexts);
    DAUnregisterCallback(session, WholeAppeared, NULL);
    DASessionUnscheduleFromRunLoop(session, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    CFRelease(session);

#ifndef SYSTEM
    // Peek callbacks come before those for disks that appear, lower orders first.
    order = [NSMutableArray new];
    session = DASessionCreate(NULL);
    NSDictionary *onlyRoot = @{(__bridge id)kDADiskDescriptionMediaBSDNameKey: root};
    DARegisterDiskAppearedCallback(session, (__bridge CFDictionaryRef)onlyRoot, Appeared, NULL);
    DARegisterDiskPeekCallback(session, (__bridge CFDictionaryRef)onlyRoot, 10, PeekLate, NULL);
    DARegisterDiskPeekCallback(session, (__bridge CFDictionaryRef)onlyRoot, -10, PeekEarly, NULL);
    DARegisterDiskDisappearedCallback(session, NULL, Never, NULL);
    DARegisterDiskDescriptionChangedCallback(session, NULL, kDADiskDescriptionWatchVolumeName, (DADiskDescriptionChangedCallback)Never, NULL);
    DASessionSetDispatchQueue(session, dispatch_get_main_queue());
    Spin(0.5);
    CHECK(order.count == 3);
    CHECK(![appeared containsObject:@"never"]);
    DASessionSetDispatchQueue(session, NULL);
    CFRelease(session);
#endif
}

#ifndef SYSTEM
static NSMutableArray<NSNumber *> *answers;
static BOOL refuseRelease;
static void Answered(DADiskRef disk, DADissenterRef dissenter, void *context) {
    [answers addObject:@(dissenter ? DADissenterGetStatus(dissenter) : kDAReturnSuccess)];
}
static DADissenterRef Release(DADiskRef disk, void *context) {
    return refuseRelease ? CFAutorelease(DADissenterCreate(NULL, kDAReturnBusy, NULL)) : NULL;
}

/// What this framework does where the system would ask its daemon.
static void TestRequests(void) {
    answers = [NSMutableArray new];
    DASessionRef session = DASessionCreate(NULL);
    DASessionSetDispatchQueue(session, dispatch_get_main_queue());
    DADiskRef disk = DADiskCreateFromBSDName(NULL, session, "disk98s1"), same = DADiskCreateFromBSDName(NULL, session, "/dev/disk98s1");

    // A claim holds for every reference to the disk, and its holder is asked before another gets it.
    DADiskClaim(disk, kDADiskClaimOptionDefault, Release, NULL, Answered, NULL);
    Spin(0.2);
    CHECK(answers.count == 1 && answers[0].intValue == kDAReturnSuccess);
    CHECK(DADiskIsClaimed(disk) && DADiskIsClaimed(same));
    refuseRelease = YES;
    DADiskClaim(same, kDADiskClaimOptionDefault, NULL, NULL, Answered, NULL);
    Spin(0.2);
    CHECK(answers.count == 2 && answers[1].intValue == kDAReturnBusy);
    refuseRelease = NO;
    DADiskClaim(same, kDADiskClaimOptionDefault, NULL, NULL, Answered, NULL);
    Spin(0.2);
    CHECK(answers.count == 3 && answers[2].intValue == kDAReturnSuccess);
    // The new holder gave no function to ask, so the next claim is refused.
    DADiskClaim(disk, kDADiskClaimOptionDefault, NULL, NULL, Answered, NULL);
    Spin(0.2);
    CHECK(answers.count == 4 && answers[3].intValue == kDAReturnNotPermitted);
    DADiskUnclaim(disk);
    CHECK(!DADiskIsClaimed(same));

    CHECK(DADiskSetOptions(disk, 4, true) == kDAReturnSuccess);
    CHECK(DADiskGetOptions(same) == 4);
    CHECK(DADiskSetOptions(same, 4, false) == kDAReturnSuccess);
    CHECK(DADiskGetOptions(disk) == 0);

    // Nothing here mounts, unmounts, ejects or renames, and says so.
    answers = [NSMutableArray new];
    DADiskMount(disk, NULL, kDADiskMountOptionDefault, Answered, NULL);
    DADiskMountWithArguments(disk, NULL, kDADiskMountOptionDefault, Answered, NULL, NULL);
    DADiskUnmount(disk, kDADiskUnmountOptionDefault, Answered, NULL);
    DADiskEject(disk, kDADiskEjectOptionDefault, Answered, NULL);
    DADiskRename(disk, CFSTR("Name"), kDADiskRenameOptionDefault, Answered, NULL);
    DADiskUnmount(disk, kDADiskUnmountOptionDefault, NULL, NULL);
    Spin(0.3);
    CHECK(answers.count == 5);
    for (NSNumber *status in answers) CHECK(status.intValue == kDAReturnUnsupported);
    CHECK(DADiskCreateFromIOMedia(NULL, session, 0) == NULL);

    DAApprovalSessionRef approvals = DAApprovalSessionCreate(NULL);
    CHECK(approvals != NULL && DAApprovalSessionGetTypeID() == DASessionGetTypeID());
    DAApprovalSessionScheduleWithRunLoop(approvals, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    DARegisterDiskMountApprovalCallback((DASessionRef)approvals, NULL, Release, NULL);
    DARegisterDiskUnmountApprovalCallback((DASessionRef)approvals, NULL, Release, NULL);
    DARegisterDiskEjectApprovalCallback((DASessionRef)approvals, NULL, Release, NULL);
    DAUnregisterApprovalCallback((DASessionRef)approvals, Release, NULL);
    DAApprovalSessionUnscheduleFromRunLoop(approvals, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    DASessionSetDispatchQueue(session, NULL);
}
#endif

int main(void) {
    @autoreleasepool {
        TestSessions();
        TestDisks();
        TestDissenters();
        TestConstants();
        TestCallbacks();
#ifndef SYSTEM
        TestRequests();
#endif
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
