// Tests of SharedFileList through its public interface. Compiled with SYSTEM defined, the program tests the
// system's framework, and then leaves out everything that would change one of the user's lists: only what a
// list answers when asked is checked there. What was observed is of macOS 27.0.
#import <Foundation/Foundation.h>
#ifdef SYSTEM
#import <CoreServices/CoreServices.h>
#else
#import <SharedFileList/SharedFileList.h>
#endif
#include <dlfcn.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)

static NSArray<NSString *> *SystemNames(void) {
    return @[(__bridge NSString *)kLSSharedFileListFavoriteVolumes, (__bridge NSString *)kLSSharedFileListFavoriteItems,
             (__bridge NSString *)kLSSharedFileListRecentApplicationItems, (__bridge NSString *)kLSSharedFileListRecentDocumentItems,
             (__bridge NSString *)kLSSharedFileListRecentServerItems, (__bridge NSString *)kLSSharedFileListSessionLoginItems,
             (__bridge NSString *)kLSSharedFileListGlobalLoginItems];
}

static void TestConstants(void) {
    CHECK((uintptr_t)kLSSharedFileListItemBeforeFirst == 1);
    CHECK((uintptr_t)kLSSharedFileListItemLast == 2);
    CHECK([(__bridge NSString *)kLSSharedFileListRecentDocumentItems isEqual:@"com.apple.LSSharedFileList.RecentDocuments"]);
    CHECK([(__bridge NSString *)kLSSharedFileListRecentItemsMaxAmount isEqual:@"com.apple.LSSharedFileList.MaxAmount"]);
    CHECK([(__bridge NSString *)kLSSharedFileListItemHidden isEqual:@"com.apple.LSSharedFileList.ItemIsHidden"]);
    CHECK([(__bridge NSString *)kLSSharedFileListLoginItemHidden isEqual:@"com.apple.loginitem.HideOnLaunch"]);
    CHECK(kLSSharedFileListNoUserInteraction == 1);
    CHECK(kLSSharedFileListDoNotMountVolumes == 2);
}

static void TestLists(void) {
    CHECK(LSSharedFileListGetTypeID() != LSSharedFileListItemGetTypeID());
    NSString *name = CFBridgingRelease(CFCopyTypeIDDescription(LSSharedFileListGetTypeID()));
    CHECK([name isEqual:@"LSSharedFileList"]);
    name = CFBridgingRelease(CFCopyTypeIDDescription(LSSharedFileListItemGetTypeID()));
    CHECK([name isEqual:@"LSSharedFileListItem"]);

    NSArray<NSString *> *names = [SystemNames() arrayByAddingObject:@"org.example.made-up-list"];
    for (NSString *listName in names) {
        LSSharedFileListRef list = LSSharedFileListCreate(NULL, (__bridge CFStringRef)listName, NULL);
        CHECK(list != NULL);
        if (!list) continue;
        CHECK(CFGetTypeID(list) == LSSharedFileListGetTypeID());
        LSSharedFileListRef again = LSSharedFileListCreate(kCFAllocatorDefault, (__bridge CFStringRef)listName, NULL);
        CHECK(again == list);
        UInt32 seed = 0;
        CFArrayRef snapshot = LSSharedFileListCopySnapshot(list, &seed);
        CHECK(snapshot != NULL);
        CHECK(seed == LSSharedFileListGetSeedValue(list));
        CFTypeRef nothing = LSSharedFileListCopyProperty(list, CFSTR("org.example.nothing"));
        CHECK(nothing == NULL);
        if (snapshot) CFRelease(snapshot);
        if (again) CFRelease(again);
        CFRelease(list);
    }
    LSSharedFileListRef made = LSSharedFileListCreate(NULL, CFSTR("org.example.made-up-list"), NULL);
    LSSharedFileListRef other = LSSharedFileListCreate(NULL, CFSTR("org.example.another-list"), NULL);
    CHECK(made != other);
    NSArray *items = CFBridgingRelease(LSSharedFileListCopySnapshot(made, NULL));
    CHECK(items != nil && items.count == 0);
    CFRelease(made);
    CFRelease(other);
}

static void TestMaximumAmount(void) {
    NSArray *recent = @[(__bridge NSString *)kLSSharedFileListRecentApplicationItems, (__bridge NSString *)kLSSharedFileListRecentDocumentItems,
                        (__bridge NSString *)kLSSharedFileListRecentServerItems];
    for (NSString *listName in SystemNames()) {
        LSSharedFileListRef list = LSSharedFileListCreate(NULL, (__bridge CFStringRef)listName, NULL);
        NSNumber *amount = CFBridgingRelease(LSSharedFileListCopyProperty(list, kLSSharedFileListRecentItemsMaxAmount));
        if ([recent containsObject:listName]) {
            CHECK([amount isEqual:@10]);
        } else {
            CHECK(amount == nil);
        }
        CFRelease(list);
    }
}

#ifndef SYSTEM
static NSURL *File(NSString *name) { return [NSURL fileURLWithPath:[@"/tmp/shared-file-list-tests" stringByAppendingPathComponent:name]]; }

static NSArray<NSString *> *Names(LSSharedFileListRef list) {
    NSMutableArray *names = [NSMutableArray array];
    NSArray *items = CFBridgingRelease(LSSharedFileListCopySnapshot(list, NULL));
    for (id item in items) [names addObject:CFBridgingRelease(LSSharedFileListItemCopyDisplayName((__bridge LSSharedFileListItemRef)item))];
    return names;
}

static LSSharedFileListItemRef Put(LSSharedFileListRef list, LSSharedFileListItemRef after, NSString *name) {
    return LSSharedFileListInsertItemURL(list, after, NULL, NULL, (__bridge CFURLRef)File(name), NULL, NULL);
}

static void TestInserting(void) {
    LSSharedFileListRef list = LSSharedFileListCreate(NULL, CFSTR("org.example.inserting"), NULL);
    UInt32 seed = LSSharedFileListGetSeedValue(list);
    LSSharedFileListItemRef b = Put(list, kLSSharedFileListItemLast, @"b");
    CHECK(b != NULL);
    CHECK(CFGetTypeID(b) == LSSharedFileListItemGetTypeID());
    CHECK(LSSharedFileListGetSeedValue(list) != seed);
    LSSharedFileListItemRef a = Put(list, kLSSharedFileListItemBeforeFirst, @"a");
    LSSharedFileListItemRef d = Put(list, kLSSharedFileListItemLast, @"d");
    LSSharedFileListItemRef c = Put(list, b, @"c");
    NSArray *expected = @[@"a", @"b", @"c", @"d"];
    CHECK([Names(list) isEqual:expected]);
    CHECK(LSSharedFileListItemGetID(a) != 0);
    NSSet *ids = [NSSet setWithObjects:@(LSSharedFileListItemGetID(a)), @(LSSharedFileListItemGetID(b)), @(LSSharedFileListItemGetID(c)),
                  @(LSSharedFileListItemGetID(d)), nil];
    CHECK(ids.count == 4);

    UInt32 snapshotSeed = 0;
    NSArray *items = CFBridgingRelease(LSSharedFileListCopySnapshot(list, &snapshotSeed));
    CHECK(items.count == 4);
    CHECK(snapshotSeed == LSSharedFileListGetSeedValue(list));
    CHECK(items.count == 4 && (__bridge LSSharedFileListItemRef)items[0] == a);

    // An address already there keeps its item, which moves.
    LSSharedFileListItemRef again = Put(list, kLSSharedFileListItemLast, @"a");
    CHECK(again == a);
    expected = @[@"b", @"c", @"d", @"a"];
    CHECK([Names(list) isEqual:expected]);

    // An item of another list, or one taken out, is no place to put something after.
    LSSharedFileListRef other = LSSharedFileListCreate(NULL, CFSTR("org.example.inserting.other"), NULL);
    LSSharedFileListItemRef foreign = Put(other, kLSSharedFileListItemLast, @"foreign");
    seed = LSSharedFileListGetSeedValue(list);
    CHECK(Put(list, foreign, @"e") == NULL);
    CHECK(LSSharedFileListGetSeedValue(list) == seed);
    CHECK(Names(list).count == 4);

    CHECK(LSSharedFileListRemoveAllItems(list) == noErr);
    CHECK(Names(list).count == 0);
    CHECK(LSSharedFileListRemoveAllItems(other) == noErr);
    CFRelease(a); CFRelease(again); CFRelease(b); CFRelease(c); CFRelease(d); CFRelease(foreign);
    CFRelease(other);
    CFRelease(list);
}

static void TestMovingAndRemoving(void) {
    LSSharedFileListRef list = LSSharedFileListCreate(NULL, CFSTR("org.example.moving"), NULL);
    LSSharedFileListItemRef a = Put(list, kLSSharedFileListItemLast, @"a");
    LSSharedFileListItemRef b = Put(list, kLSSharedFileListItemLast, @"b");
    LSSharedFileListItemRef c = Put(list, kLSSharedFileListItemLast, @"c");
    CHECK(LSSharedFileListItemMove(list, c, kLSSharedFileListItemBeforeFirst) == noErr);
    NSArray *expected = @[@"c", @"a", @"b"];
    CHECK([Names(list) isEqual:expected]);
    CHECK(LSSharedFileListItemMove(list, c, a) == noErr);
    expected = @[@"a", @"c", @"b"];
    CHECK([Names(list) isEqual:expected]);
    CHECK(LSSharedFileListItemMove(list, a, kLSSharedFileListItemLast) == noErr);
    expected = @[@"c", @"b", @"a"];
    CHECK([Names(list) isEqual:expected]);
    CHECK(LSSharedFileListItemMove(list, a, a) == paramErr);

    UInt32 identifier = LSSharedFileListItemGetID(b);
    CHECK(LSSharedFileListItemRemove(list, b) == noErr);
    CHECK(LSSharedFileListItemRemove(list, b) == paramErr);
    CHECK(LSSharedFileListItemMove(list, b, kLSSharedFileListItemLast) == paramErr);
    CHECK(LSSharedFileListItemMove(list, a, b) == paramErr);
    expected = @[@"c", @"a"];
    CHECK([Names(list) isEqual:expected]);
    // A reference to an item that was taken out still answers.
    CHECK(LSSharedFileListItemGetID(b) == identifier);
    NSString *name = CFBridgingRelease(LSSharedFileListItemCopyDisplayName(b));
    CHECK([name isEqual:@"b"]);
    CHECK(LSSharedFileListItemRemove(list, kLSSharedFileListItemLast) == paramErr);

    CHECK(LSSharedFileListRemoveAllItems(list) == noErr);
    UInt32 seed = LSSharedFileListGetSeedValue(list);
    CHECK(LSSharedFileListRemoveAllItems(list) == noErr);
    CHECK(LSSharedFileListGetSeedValue(list) == seed);
    CFRelease(a); CFRelease(b); CFRelease(c);
    CFRelease(list);
}

static void TestItems(void) {
    LSSharedFileListRef list = LSSharedFileListCreate(NULL, CFSTR("org.example.items"), NULL);
    NSURL *url = File(@"My Notes.txt");
    NSDictionary *set = @{(__bridge NSString *)kLSSharedFileListItemHidden: @YES, @"org.example.kept": @"value", @"org.example.cleared": @1};
    NSArray *clear = @[@"org.example.cleared"];
    LSSharedFileListItemRef item = LSSharedFileListInsertItemURL(list, kLSSharedFileListItemLast, NULL, NULL, (__bridge CFURLRef)url,
                                                                 (__bridge CFDictionaryRef)set, (__bridge CFArrayRef)clear);
    NSString *name = CFBridgingRelease(LSSharedFileListItemCopyDisplayName(item));
    CHECK([name isEqual:@"My Notes.txt"]);
    NSNumber *hidden = CFBridgingRelease(LSSharedFileListItemCopyProperty(item, kLSSharedFileListItemHidden));
    CHECK([hidden isEqual:@YES]);
    NSString *kept = CFBridgingRelease(LSSharedFileListItemCopyProperty(item, CFSTR("org.example.kept")));
    CHECK([kept isEqual:@"value"]);
    CHECK(LSSharedFileListItemCopyProperty(item, CFSTR("org.example.cleared")) == NULL);
    CHECK(LSSharedFileListItemCopyProperty(item, kLSSharedFileListLoginItemHidden) == NULL);
    CHECK(LSSharedFileListItemSetProperty(item, kLSSharedFileListLoginItemHidden, kCFBooleanTrue) == noErr);
    hidden = CFBridgingRelease(LSSharedFileListItemCopyProperty(item, kLSSharedFileListLoginItemHidden));
    CHECK([hidden isEqual:@YES]);

    CFErrorRef error = (CFErrorRef)(void *)1;
    NSURL *resolved = CFBridgingRelease(LSSharedFileListItemCopyResolvedURL(item, kLSSharedFileListNoUserInteraction, &error));
    CHECK([resolved isEqual:url]);
    CHECK(error == NULL);
    CFURLRef out = NULL;
    CHECK(LSSharedFileListItemResolve(item, kLSSharedFileListNoUserInteraction | kLSSharedFileListDoNotMountVolumes, &out, NULL) == noErr);
    CHECK(out != NULL && CFEqual(out, (__bridge CFURLRef)url));
    if (out) CFRelease(out);
    CHECK(LSSharedFileListItemResolve(item, 0, NULL, NULL) == noErr);
    // A file that is not there has no file reference.
    FSRef reference;
    CHECK(LSSharedFileListItemResolve(item, 0, NULL, &reference) == fnfErr);
    CHECK(LSSharedFileListItemCopyIconRef(item) == NULL);

    // A name and an icon that are given are kept, and handed back as they were.
    IconRef icon = (IconRef)(void *)0x1000;
    LSSharedFileListItemRef named = LSSharedFileListInsertItemURL(list, kLSSharedFileListItemLast, CFSTR("Shown"), icon,
                                                                 (__bridge CFURLRef)File(@"other"), NULL, NULL);
    name = CFBridgingRelease(LSSharedFileListItemCopyDisplayName(named));
    CHECK([name isEqual:@"Shown"]);
    CHECK(LSSharedFileListItemCopyIconRef(named) == icon);

    // A server has its host for a name.
    LSSharedFileListItemRef server = LSSharedFileListInsertItemURL(list, kLSSharedFileListItemLast, NULL, NULL,
                                                                  (__bridge CFURLRef)[NSURL URLWithString:@"smb://server.example"], NULL, NULL);
    name = CFBridgingRelease(LSSharedFileListItemCopyDisplayName(server));
    CHECK([name isEqual:@"server.example"]);

    // The two places are no items.
    CHECK(LSSharedFileListItemGetID(kLSSharedFileListItemBeforeFirst) == 0);
    CHECK(LSSharedFileListItemCopyProperty(kLSSharedFileListItemLast, kLSSharedFileListItemHidden) == NULL);
    CHECK(LSSharedFileListItemSetProperty(kLSSharedFileListItemLast, kLSSharedFileListItemHidden, kCFBooleanTrue) == paramErr);

    LSSharedFileListRemoveAllItems(list);
    CFRelease(item); CFRelease(named); CFRelease(server);
    CFRelease(list);
}

static void TestFileReferences(void) {
    LSSharedFileListRef list = LSSharedFileListCreate(NULL, CFSTR("org.example.references"), NULL);
    FSRef reference;
    NSURL *root = [NSURL fileURLWithPath:@"/" isDirectory:YES];
    Boolean made = CFURLGetFSRef((__bridge CFURLRef)root, &reference);
    CHECK(made);
    if (made) {
        LSSharedFileListItemRef item = LSSharedFileListInsertItemFSRef(list, kLSSharedFileListItemLast, CFSTR("Root"), NULL, &reference, NULL, NULL);
        CHECK(item != NULL);
        if (item) {
            NSURL *resolved = CFBridgingRelease(LSSharedFileListItemCopyResolvedURL(item, 0, NULL));
            CHECK([resolved.path isEqual:@"/"]);
            FSRef back;
            memset(&back, 0, sizeof back);
            CFURLRef url = NULL;
            CHECK(LSSharedFileListItemResolve(item, 0, &url, &back) == noErr);
            CHECK(memcmp(&back, &reference, sizeof back) == 0);
            if (url) CFRelease(url);
            CFRelease(item);
        }
    }
    LSSharedFileListRemoveAllItems(list);
    CFRelease(list);
}

static void TestBounds(void) {
    LSSharedFileListRef list = LSSharedFileListCreate(NULL, kLSSharedFileListRecentDocumentItems, NULL);
    for (int index = 0; index < 12; index++) {
        LSSharedFileListItemRef item = Put(list, kLSSharedFileListItemBeforeFirst, [NSString stringWithFormat:@"%d", index]);
        CFRelease(item);
    }
    NSArray<NSString *> *names = Names(list);
    CHECK(names.count == 10);
    CHECK([names.firstObject isEqual:@"11"]);
    CHECK([names.lastObject isEqual:@"2"]);

    CHECK(LSSharedFileListSetProperty(list, kLSSharedFileListRecentItemsMaxAmount, (__bridge CFNumberRef)@3) == noErr);
    NSNumber *amount = CFBridgingRelease(LSSharedFileListCopyProperty(list, kLSSharedFileListRecentItemsMaxAmount));
    CHECK([amount isEqual:@3]);
    names = Names(list);
    NSArray *expected = @[@"11", @"10", @"9"];
    CHECK([names isEqual:expected]);
    CHECK(LSSharedFileListSetProperty(list, kLSSharedFileListRecentItemsMaxAmount, NULL) == noErr);
    amount = CFBridgingRelease(LSSharedFileListCopyProperty(list, kLSSharedFileListRecentItemsMaxAmount));
    CHECK([amount isEqual:@10]);

    CHECK(LSSharedFileListSetProperty(list, kLSSharedFileListVolumesComputerVisible, kCFBooleanTrue) == noErr);
    NSNumber *visible = CFBridgingRelease(LSSharedFileListCopyProperty(list, kLSSharedFileListVolumesComputerVisible));
    CHECK([visible isEqual:@YES]);
    CHECK(LSSharedFileListSetProperty(list, kLSSharedFileListVolumesComputerVisible, NULL) == noErr);
    CHECK(LSSharedFileListCopyProperty(list, kLSSharedFileListVolumesComputerVisible) == NULL);
    LSSharedFileListRemoveAllItems(list);
    CFRelease(list);
}

static int calls;
static LSSharedFileListRef told;
static void Changed(LSSharedFileListRef list, void *context) {
    calls++;
    told = list;
    CHECK(context == &calls);
}

static void Spin(void) { [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.05]]; }

static void TestObservers(void) {
    LSSharedFileListRef list = LSSharedFileListCreate(NULL, CFSTR("org.example.observers"), NULL);
    LSSharedFileListAddObserver(list, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode, Changed, &calls);
    LSSharedFileListAddObserver(list, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode, Changed, &calls);
    LSSharedFileListItemRef a = Put(list, kLSSharedFileListItemLast, @"a");
    // The function is called from the run loop, not from inside the change.
    CHECK(calls == 0);
    Spin();
    CHECK(calls == 1);
    CHECK(told == list);
    LSSharedFileListItemRef b = Put(list, kLSSharedFileListItemLast, @"b");
    LSSharedFileListItemMove(list, b, kLSSharedFileListItemBeforeFirst);
    LSSharedFileListItemRemove(list, a);
    Spin();
    CHECK(calls == 4);
    // What changes nothing tells nobody.
    LSSharedFileListItemRemove(list, a);
    LSSharedFileListItemSetProperty(b, kLSSharedFileListItemHidden, kCFBooleanTrue);
    Spin();
    CHECK(calls == 4);
    LSSharedFileListRemoveObserver(list, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode, Changed, NULL);
    LSSharedFileListRemoveAllItems(list);
    Spin();
    CHECK(calls == 5);
    LSSharedFileListRemoveObserver(list, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode, Changed, &calls);
    CFRelease(Put(list, kLSSharedFileListItemLast, @"c"));
    Spin();
    CHECK(calls == 5);
    LSSharedFileListRemoveAllItems(list);
    CFRelease(a); CFRelease(b);
    CFRelease(list);
}

static void TestAuthorization(void) {
    LSSharedFileListRef list = LSSharedFileListCreate(NULL, CFSTR("org.example.authorization"), NULL);
    CHECK(LSSharedFileListSetAuthorization(list, (AuthorizationRef)(void *)0x1000) == noErr);
    CFRelease(list);
}
#endif

/// Whether the functions under test are the system's own, whatever the program was meant to be linked with.
/// Then nothing that changes a list is run.
static BOOL TestsTheSystem(void) {
    Dl_info image;
    return dladdr((void *)LSSharedFileListCreate, &image) && image.dli_fname && strncmp(image.dli_fname, "/System/", 8) == 0;
}

int main(void) {
    @autoreleasepool {
        TestConstants();
        TestLists();
        TestMaximumAmount();
#ifndef SYSTEM
        if (TestsTheSystem()) {
            printf("linked with the system's framework: only what changes nothing was tested\n");
        } else {
            TestInserting();
            TestMovingAndRemoving();
            TestItems();
            TestFileReferences();
            TestBounds();
            TestObservers();
            TestAuthorization();
        }
#endif
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
