// Tests of FSEvents through its public interface, in a folder made for them. They hold for the system's framework too:
// compiled with SYSTEM defined, the program tests that, and leaves out what the system does and this framework
// doesn't (a history of events) and what would change the Mac it runs on. What was observed is of macOS 27.0.
#import <Foundation/Foundation.h>
#ifdef SYSTEM
#import <CoreServices/CoreServices.h>
#else
#import <FSEvents/FSEvents.h>
#endif
#include <sys/stat.h>

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)

/// The folder the tests work in, as given to streams and with links resolved.
static NSString *folder, *resolved;

/// What a stream told: paths, flags and numbers, in order.
static NSMutableArray<NSString *> *paths;
static NSMutableArray<NSNumber *> *flags, *numbers;
static NSMutableArray<NSNumber *> *fileIDs;
static BOOL useCFTypes, useExtendedData, numbersGrow;
static const char *lastInfo;

static void Told(ConstFSEventStreamRef stream, void *info, size_t count, void *eventPaths, const FSEventStreamEventFlags *eventFlags,
                 const FSEventStreamEventId *eventIds) {
    lastInfo = info;
    for (size_t index = 0; index < count; index++) {
        NSString *path;
        if (useExtendedData) {
            NSDictionary *event = ((__bridge NSArray *)eventPaths)[index];
            path = event[(__bridge NSString *)kFSEventStreamEventExtendedDataPathKey];
            [fileIDs addObject:event[(__bridge NSString *)kFSEventStreamEventExtendedFileIDKey] ?: @0];
        } else if (useCFTypes) {
            path = ((__bridge NSArray *)eventPaths)[index];
        } else {
            path = [NSString stringWithUTF8String:((char **)eventPaths)[index]];
        }
        if (numbers.count && eventIds[index] <= numbers.lastObject.unsignedLongLongValue) numbersGrow = NO;
        [paths addObject:path ?: @""];
        [flags addObject:@(eventFlags[index])];
        [numbers addObject:@(eventIds[index])];
    }
}

static void Forget(void) {
    paths = [NSMutableArray new];
    flags = [NSMutableArray new];
    numbers = [NSMutableArray new];
    fileIDs = [NSMutableArray new];
    numbersGrow = YES;
}

static NSString *In(NSString *name) { return [resolved stringByAppendingPathComponent:name]; }

/// Whether an event of this path with all these bits was told.
static BOOL Heard(NSString *path, FSEventStreamEventFlags bits) {
    for (NSUInteger index = 0; index < paths.count; index++)
        if ([paths[index] isEqual:path] && (flags[index].unsignedIntValue & bits) == bits) return YES;
    return NO;
}

/// Runs the run loop until such an event was told, for a few seconds at most.
static BOOL Wait(NSString *path, FSEventStreamEventFlags bits) {
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow:5];
    while (!Heard(path, bits) && limit.timeIntervalSinceNow > 0)
        [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.05]];
    return Heard(path, bits);
}

static void Spin(NSTimeInterval seconds) { [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:seconds]]; }

static void Write(NSString *name, NSString *text) { [text writeToFile:In(name) atomically:NO encoding:NSUTF8StringEncoding error:NULL]; }

static FSEventStreamRef Make(NSArray *watched, FSEventStreamCreateFlags createFlags) {
    useCFTypes = (createFlags & kFSEventStreamCreateFlagUseCFTypes) != 0;
    useExtendedData = (createFlags & kFSEventStreamCreateFlagUseExtendedData) != 0;
    Forget();
    FSEventStreamContext context = {0, (void *)"info", NULL, NULL, NULL};
    return FSEventStreamCreate(NULL, Told, &context, (__bridge CFArrayRef)watched, kFSEventStreamEventIdSinceNow, 0.1, createFlags);
}

static void Finish(FSEventStreamRef stream) {
    FSEventStreamStop(stream);
    FSEventStreamInvalidate(stream);
    FSEventStreamRelease(stream);
}

static int retains, releases;
static const void *RetainInfo(const void *info) { retains++; return info; }
static void ReleaseInfo(const void *info) { releases++; }

static void TestCreation(void) {
    NSString *given = [folder stringByAppendingString:@"/sub/../sub/"], *missing = [folder stringByAppendingPathComponent:@"missing"];
    FSEventStreamContext context = {0, (void *)"info", RetainInfo, ReleaseInfo, NULL};
    FSEventStreamRef stream = FSEventStreamCreate(NULL, Told, &context, (__bridge CFArrayRef)@[given, missing],
                                                  kFSEventStreamEventIdSinceNow, 1.5, kFSEventStreamCreateFlagWatchRoot);
    CHECK(stream != NULL);
    CHECK(retains == 1 && releases == 0);
    // A path where something is comes back resolved; another, as it was given.
    NSArray *watched = CFBridgingRelease(FSEventStreamCopyPathsBeingWatched(stream));
    CHECK(watched.count == 2);
    CHECK([watched[0] isEqual:In(@"sub")]);
    CHECK([watched[1] isEqual:missing]);
    CHECK(FSEventStreamGetDeviceBeingWatched(stream) == 0);
    CHECK(FSEventStreamGetLatestEventId(stream) == kFSEventStreamEventIdSinceNow);

    NSString *text = CFBridgingRelease(FSEventStreamCopyDescription(stream));
    CHECK([text hasPrefix:@"FSEventStreamRef @ 0x"]);
    CHECK([text containsString:@"   numPathsToWatch = 2\n"]);
    CHECK([text containsString:@"        pathsToWatch[0] = '"]);
    NSString *second = [NSString stringWithFormat:@"        pathsToWatch[1] = '%@'\n", missing];
    CHECK([text containsString:second]);
    CHECK([text containsString:@"   latestEventId = -1\n"]);
    CHECK([text containsString:@"   latency = 1500000 (microseconds)\n"]);

    // Up to eight places can be left out, and not none.
    NSMutableArray *excluded = [NSMutableArray new];
    for (int index = 0; index < 9; index++) [excluded addObject:[folder stringByAppendingFormat:@"/x%d", index]];
    CHECK(!FSEventStreamSetExclusionPaths(stream, (__bridge CFArrayRef)excluded));
    [excluded removeLastObject];
    CHECK(FSEventStreamSetExclusionPaths(stream, (__bridge CFArrayRef)excluded));
    CHECK(!FSEventStreamSetExclusionPaths(stream, (__bridge CFArrayRef)@[]));

    // A stream that is scheduled nowhere doesn't start, and one that runs doesn't start again.
    CHECK(!FSEventStreamStart(stream));
    FSEventStreamScheduleWithRunLoop(stream, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    CHECK(FSEventStreamStart(stream));
    CHECK(!FSEventStreamStart(stream));
    FSEventStreamStop(stream);
    FSEventStreamUnscheduleFromRunLoop(stream, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    FSEventStreamInvalidate(stream);

    FSEventStreamRetain(stream);
    FSEventStreamRelease(stream);
    CHECK(releases == 0);
    FSEventStreamRelease(stream);
    CHECK(retains == 1 && releases == 1);

    CHECK(FSEventStreamCreate(NULL, Told, NULL, (__bridge CFArrayRef)@[], kFSEventStreamEventIdSinceNow, 0.1, 0) == NULL);
}

static void TestDirectoryEvents(void) {
    FSEventStreamRef stream = Make(@[folder], kFSEventStreamCreateFlagNone);
    FSEventStreamScheduleWithRunLoop(stream, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    CHECK(FSEventStreamStart(stream));
    Spin(0.3);
    Forget();

    // Without file events a stream tells the directory something changed in, with a slash at its end.
    Write(@"a.txt", @"1");
    CHECK(Wait([resolved stringByAppendingString:@"/"], 0));
    CHECK(lastInfo && strcmp(lastInfo, "info") == 0);
    CHECK(!Heard(In(@"a.txt"), 0));
    CHECK(FSEventStreamGetLatestEventId(stream) == numbers.lastObject.unsignedLongLongValue);
    CHECK(FSEventsGetCurrentEventId() >= numbers.lastObject.unsignedLongLongValue);

    Forget();
    rename(In(@"a.txt").fileSystemRepresentation, In(@"sub/b.txt").fileSystemRepresentation);
    CHECK(Wait([resolved stringByAppendingString:@"/"], 0));
    CHECK(Wait([resolved stringByAppendingString:@"/sub/"], 0));
    CHECK(numbersGrow);

    // A stopped stream tells nothing, also not later what happened meanwhile.
    FSEventStreamStop(stream);
    Spin(0.3);
    Forget();
    Write(@"stopped.txt", @"1");
    Spin(0.5);
    CHECK(paths.count == 0);
    unlink(In(@"stopped.txt").fileSystemRepresentation);
    unlink(In(@"sub/b.txt").fileSystemRepresentation);
    FSEventStreamUnscheduleFromRunLoop(stream, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    Finish(stream);
}

static void TestFileEvents(void) {
    FSEventStreamRef stream = Make(@[folder], kFSEventStreamCreateFlagFileEvents);
    FSEventStreamSetDispatchQueue(stream, dispatch_get_main_queue());
    CHECK(FSEventStreamStart(stream));
    Spin(0.3);
    Forget();

    Write(@"a.txt", @"1");
    CHECK(Wait(In(@"a.txt"), kFSEventStreamEventFlagItemCreated | kFSEventStreamEventFlagItemModified | kFSEventStreamEventFlagItemIsFile));

    Forget();
    Spin(0.3);
    chmod(In(@"a.txt").fileSystemRepresentation, 0600);
    CHECK(Wait(In(@"a.txt"), kFSEventStreamEventFlagItemChangeOwner | kFSEventStreamEventFlagItemIsFile));

    Forget();
    Spin(0.3);
    rename(In(@"a.txt").fileSystemRepresentation, In(@"sub/b.txt").fileSystemRepresentation);
    CHECK(Wait(In(@"a.txt"), kFSEventStreamEventFlagItemRenamed | kFSEventStreamEventFlagItemIsFile));
    CHECK(Wait(In(@"sub/b.txt"), kFSEventStreamEventFlagItemRenamed | kFSEventStreamEventFlagItemIsFile));

    Forget();
    Spin(0.3);
    mkdir(In(@"d").fileSystemRepresentation, 0755);
    CHECK(Wait(In(@"d"), kFSEventStreamEventFlagItemCreated | kFSEventStreamEventFlagItemIsDir));

    Forget();
    Spin(0.3);
    unlink(In(@"sub/b.txt").fileSystemRepresentation);
    rmdir(In(@"d").fileSystemRepresentation);
    FSEventStreamFlushSync(stream);
    (void)FSEventStreamFlushAsync(stream);
    CHECK(Wait(In(@"sub/b.txt"), kFSEventStreamEventFlagItemRemoved | kFSEventStreamEventFlagItemIsFile));
    CHECK(Wait(In(@"d"), kFSEventStreamEventFlagItemRemoved | kFSEventStreamEventFlagItemIsDir));
    CHECK(numbersGrow);

    FSEventStreamStop(stream);
    FSEventStreamSetDispatchQueue(stream, NULL);
    FSEventStreamInvalidate(stream);
    FSEventStreamRelease(stream);
}

static void TestCoreFoundationTypes(void) {
    FSEventStreamRef stream = Make(@[folder], kFSEventStreamCreateFlagFileEvents | kFSEventStreamCreateFlagUseCFTypes);
    FSEventStreamSetDispatchQueue(stream, dispatch_get_main_queue());
    CHECK(FSEventStreamStart(stream));
    Spin(0.3);
    Write(@"cf.txt", @"1");
    CHECK(Wait(In(@"cf.txt"), kFSEventStreamEventFlagItemCreated));
    Finish(stream);

    stream = Make(@[folder], kFSEventStreamCreateFlagFileEvents | kFSEventStreamCreateFlagUseCFTypes | kFSEventStreamCreateFlagUseExtendedData);
    FSEventStreamSetDispatchQueue(stream, dispatch_get_main_queue());
    CHECK(FSEventStreamStart(stream));
    Spin(0.3);
    Forget();
    struct stat info;
    stat(In(@"cf.txt").fileSystemRepresentation, &info);
    unlink(In(@"cf.txt").fileSystemRepresentation);
    CHECK(Wait(In(@"cf.txt"), kFSEventStreamEventFlagItemRemoved));
    CHECK(fileIDs.count == paths.count);
    NSUInteger index = [paths indexOfObject:In(@"cf.txt")];
    CHECK(index != NSNotFound && fileIDs[index].unsignedLongLongValue == info.st_ino);
    Finish(stream);
}

static void TestExclusions(void) {
    mkdir(In(@"sub/deep").fileSystemRepresentation, 0755);
    FSEventStreamRef stream = Make(@[folder], kFSEventStreamCreateFlagFileEvents);
    CHECK(FSEventStreamSetExclusionPaths(stream, (__bridge CFArrayRef)@[[folder stringByAppendingPathComponent:@"sub/deep"]]));
    FSEventStreamSetDispatchQueue(stream, dispatch_get_main_queue());
    CHECK(FSEventStreamStart(stream));
    Spin(0.3);
    Forget();
    Write(@"sub/deep/hidden.txt", @"1");
    Spin(0.4);
    Write(@"sub/seen.txt", @"1");
    CHECK(Wait(In(@"sub/seen.txt"), kFSEventStreamEventFlagItemCreated));
    CHECK(!Heard(In(@"sub/deep/hidden.txt"), 0));
    Finish(stream);
    unlink(In(@"sub/deep/hidden.txt").fileSystemRepresentation);
    unlink(In(@"sub/seen.txt").fileSystemRepresentation);
    rmdir(In(@"sub/deep").fileSystemRepresentation);
}

static void TestRoots(void) {
    NSString *missing = [folder stringByAppendingPathComponent:@"later"];
    FSEventStreamRef stream = Make(@[[folder stringByAppendingPathComponent:@"sub"], missing], kFSEventStreamCreateFlagWatchRoot);
    FSEventStreamScheduleWithRunLoop(stream, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    CHECK(FSEventStreamStart(stream));
    Spin(0.3);
    Forget();
    // A watched path that appears is told as it was given; one that moves away, by where it was.
    mkdir(missing.fileSystemRepresentation, 0755);
    CHECK(Wait(missing, kFSEventStreamEventFlagRootChanged));
    rename(In(@"sub").fileSystemRepresentation, In(@"sub2").fileSystemRepresentation);
    CHECK(Wait(In(@"sub"), kFSEventStreamEventFlagRootChanged));
    Finish(stream);
    rename(In(@"sub2").fileSystemRepresentation, In(@"sub").fileSystemRepresentation);
    rmdir(missing.fileSystemRepresentation);
}

static void TestHistory(void) {
    // A stream asked for what happened since an earlier event says when it has told all of that.
    FSEventStreamEventId since = FSEventsGetCurrentEventId();
    CHECK(since > 0);
    useCFTypes = useExtendedData = NO;
    Forget();
    FSEventStreamRef stream = FSEventStreamCreate(NULL, Told, NULL, (__bridge CFArrayRef)@[folder], since, 0.1, 0);
    CHECK(FSEventStreamGetLatestEventId(stream) == since);
    FSEventStreamSetDispatchQueue(stream, dispatch_get_main_queue());
    CHECK(FSEventStreamStart(stream));
    CHECK(Wait(resolved, kFSEventStreamEventFlagHistoryDone));
    Finish(stream);
    CHECK(FSEventsGetLastEventIdForDeviceBeforeTime(0, 0) == 0);
}

static void TestDevices(void) {
    struct stat info;
    stat(resolved.fileSystemRepresentation, &info);
    FSEventStreamRef stream = FSEventStreamCreateRelativeToDevice(NULL, Told, NULL, info.st_dev, (__bridge CFArrayRef)@[@"some/dir"],
                                                                  kFSEventStreamEventIdSinceNow, 0.1, 0);
    CHECK(stream != NULL);
    if (!stream) return;
    CHECK(FSEventStreamGetDeviceBeingWatched(stream) == info.st_dev);
    NSArray *watched = CFBridgingRelease(FSEventStreamCopyPathsBeingWatched(stream));
    CHECK(watched.count == 1 && [watched.firstObject isEqual:@"some/dir"]);
    FSEventStreamRelease(stream);
}

#ifndef SYSTEM
/// What this framework answers where the system has a history of events and this one keeps none.
static void TestNoHistory(void) {
    struct stat info;
    stat(resolved.fileSystemRepresentation, &info);
    CHECK(FSEventsCopyUUIDForDevice(info.st_dev) == NULL);
    CHECK(FSEventsGetLastEventIdForDeviceBeforeTime(info.st_dev, CFAbsoluteTimeGetCurrent()) == 0);
    CHECK(!FSEventsPurgeEventsForDeviceUpToEventId(info.st_dev, 1));
    CHECK(FSEventStreamCreateRelativeToDevice(NULL, Told, NULL, 0x7fff1234, (__bridge CFArrayRef)@[@"a"], kFSEventStreamEventIdSinceNow, 0.1, 0) == NULL);
}
#endif

int main(void) {
    @autoreleasepool {
        NSFileManager *files = NSFileManager.defaultManager;
        folder = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"fsevents-tests-%d", getpid()]];
        [files createDirectoryAtPath:[folder stringByAppendingPathComponent:@"sub"] withIntermediateDirectories:YES attributes:nil error:NULL];
        char *real = realpath(folder.fileSystemRepresentation, NULL);
        resolved = [NSString stringWithUTF8String:real];
        free(real);
        Forget();

        TestCreation();
        TestDirectoryEvents();
        TestFileEvents();
        TestCoreFoundationTypes();
        TestExclusions();
        TestRoots();
        TestHistory();
        TestDevices();
#ifndef SYSTEM
        TestNoHistory();
#endif
        [files removeItemAtPath:folder error:NULL];
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
