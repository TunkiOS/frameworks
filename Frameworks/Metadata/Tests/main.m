// Tests of Metadata through its public interface. Nothing here changes anything but files of the test's own, so
// nearly all of it holds for the system's framework too: compiled with SYSTEM defined, the program tests that,
// and leaves out only what is a choice of this implementation. What was observed is of macOS 27.0.
#import <Foundation/Foundation.h>
#ifdef SYSTEM
#import <CoreServices/CoreServices.h>
#else
#import <Metadata/Metadata.h>
#endif

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)

static NSString *directory;

static NSString *Path(NSString *name) { return [directory stringByAppendingPathComponent:name]; }

static id Value(MDItemRef item, CFStringRef name) { return CFBridgingRelease(MDItemCopyAttribute(item, name)); }

static void TestItems(void) {
    CHECK(MDItemGetTypeID() != MDQueryGetTypeID() && MDItemGetTypeID() != MDLabelGetTypeID());
    NSString *typeName = CFBridgingRelease(CFCopyTypeIDDescription(MDItemGetTypeID()));
    CHECK([typeName isEqual:@"MDItem"]);

    CHECK(MDItemCreate(NULL, (__bridge CFStringRef)Path(@"nothing-here")) == NULL);
    CHECK(MDItemCreateWithURL(NULL, (__bridge CFURLRef)[NSURL fileURLWithPath:Path(@"nothing-here")]) == NULL);
    MDItemRef web = MDItemCreateWithURL(NULL, (__bridge CFURLRef)[NSURL URLWithString:@"https://example.org/"]);
    CHECK(web != NULL);
    if (web) CFRelease(web);

    MDItemRef item = MDItemCreate(NULL, (__bridge CFStringRef)Path(@"sample.txt"));
    CHECK(item != NULL);
    if (!item) return;
    CHECK(CFGetTypeID(item) == MDItemGetTypeID());
    MDItemRef again = MDItemCreateWithURL(kCFAllocatorDefault, (__bridge CFURLRef)[NSURL fileURLWithPath:Path(@"sample.txt")]);
    CHECK(again == item);
    if (again) CFRelease(again);

    NSArray *names = CFBridgingRelease(MDItemCopyAttributeNames(item));
    NSArray *expected = @[@"kMDItemFSContentChangeDate", @"kMDItemFSCreationDate", @"kMDItemFSCreatorCode", @"kMDItemFSFinderFlags",
                          @"kMDItemFSHasCustomIcon", @"kMDItemFSInvisible", @"kMDItemFSIsExtensionHidden", @"kMDItemFSIsStationery",
                          @"kMDItemFSLabel", @"kMDItemFSName", @"kMDItemFSNodeCount", @"kMDItemFSOwnerGroupID", @"kMDItemFSOwnerUserID",
                          @"kMDItemFSSize", @"kMDItemFSTypeCode"];
    CHECK([[NSSet setWithArray:names] isEqual:[NSSet setWithArray:expected]]);

    CHECK([Value(item, kMDItemFSName) isEqual:@"sample.txt"]);
    CHECK([Value(item, kMDItemDisplayName) isEqual:@"sample.txt"]);
    CHECK([Value(item, kMDItemTitle) isEqual:@"sample.txt"]);
    NSString *path = Value(item, kMDItemPath);
    CHECK([path.lastPathComponent isEqual:@"sample.txt"] && path.isAbsolutePath);
    CHECK([Value(item, kMDItemFSSize) isEqual:@6]);
    CHECK([Value(item, kMDItemFSNodeCount) isEqual:@6]);
    CHECK([Value(item, CFSTR("kMDItemLogicalSize")) isEqual:@6]);
    CHECK([Value(item, kMDItemContentType) isEqual:@"public.plain-text"]);
    NSArray *tree = Value(item, kMDItemContentTypeTree);
    NSSet *supertypes = [NSSet setWithArray:@[@"public.item", @"public.text", @"public.data", @"public.content", @"public.plain-text"]];
    CHECK([[NSSet setWithArray:tree] isEqual:supertypes]);
    CHECK([tree.lastObject isEqual:@"public.plain-text"]);
    CHECK([Value(item, kMDItemKind) isKindOfClass:NSString.class]);
    CHECK([Value(item, kMDItemFSInvisible) isEqual:@NO]);
    CHECK([Value(item, kMDItemFSIsExtensionHidden) isEqual:@NO]);
    CHECK([Value(item, kMDItemFSLabel) isEqual:@0]);
    CHECK([Value(item, CFSTR("kMDItemFSTypeCode")) isEqual:@0] && [Value(item, CFSTR("kMDItemFSCreatorCode")) isEqual:@0]);
    CHECK([Value(item, CFSTR("kMDItemFSFinderFlags")) isEqual:@0]);
    CHECK([Value(item, kMDItemFSOwnerUserID) isEqual:@(getuid())]);
    NSDictionary *onDisk = [NSFileManager.defaultManager attributesOfItemAtPath:Path(@"sample.txt") error:NULL];
    NSDate *changed = Value(item, kMDItemFSContentChangeDate);
    CHECK([changed isKindOfClass:NSDate.class] && fabs([changed timeIntervalSinceDate:onDisk.fileModificationDate]) < 1);
    NSDate *made = Value(item, kMDItemFSCreationDate);
    CHECK([made isKindOfClass:NSDate.class] && fabs([made timeIntervalSinceDate:onDisk.fileCreationDate]) < 1);
    CHECK([Value(item, kMDItemContentModificationDate) isEqual:changed]);
    CHECK([Value(item, kMDItemContentCreationDate) isEqual:made]);
    CHECK(Value(item, CFSTR("org.example.bogus")) == nil);
    CHECK(Value(item, CFSTR("kMDItemPhysicalSize")) == nil);

    NSArray *wanted = @[@"kMDItemFSName", @"org.example.bogus", @"kMDItemFSSize"];
    NSDictionary *some = CFBridgingRelease(MDItemCopyAttributes(item, (__bridge CFArrayRef)wanted));
    NSDictionary *expectedSome = @{@"kMDItemFSName": @"sample.txt", @"kMDItemFSSize": @6};
    CHECK([some isEqual:expectedSome]);
    NSDictionary *none = CFBridgingRelease(MDItemCopyAttributes(item, (__bridge CFArrayRef)@[]));
    CHECK(none != nil && none.count == 0);
    NSDictionary *listed = CFBridgingRelease(__MDItemCopyAttributesEllipsis1(item, kMDItemFSName, kMDItemFSSize, NULL));
    CHECK([listed isEqual:expectedSome]);
    NSArray *labels = CFBridgingRelease(MDItemCopyLabels(item));
    CHECK(labels != nil && labels.count == 0);

    // What is asked of an item is read anew.
    [@"hello, there\n" writeToFile:Path(@"sample.txt") atomically:NO encoding:NSUTF8StringEncoding error:NULL];
    CHECK([Value(item, kMDItemFSSize) isEqual:@13]);
    [@"hello\n" writeToFile:Path(@"sample.txt") atomically:NO encoding:NSUTF8StringEncoding error:NULL];
    CFRelease(item);

    MDItemRef folder = MDItemCreate(NULL, (__bridge CFStringRef)Path(@"folder"));
    CHECK(folder != NULL);
    if (folder) {
        CHECK([Value(folder, kMDItemContentType) isEqual:@"public.folder"]);
        NSSet *folderTypes = [NSSet setWithArray:@[@"public.directory", @"public.item", @"public.folder"]];
        CHECK([[NSSet setWithArray:Value(folder, kMDItemContentTypeTree)] isEqual:folderTypes]);
        CHECK([Value(folder, kMDItemFSSize) isEqual:@0]);
        CHECK([Value(folder, kMDItemFSNodeCount) isEqual:@0]);
        CFRelease(folder);
    }
    MDItemRef hidden = MDItemCreate(NULL, (__bridge CFStringRef)Path(@".hidden"));
    CHECK(hidden != NULL);
    if (hidden) {
        CHECK([Value(hidden, kMDItemFSInvisible) isEqual:@YES]);
        CHECK([Value(hidden, kMDItemContentType) isEqual:@"public.data"]);
        CFRelease(hidden);
    }

    NSArray *urls = @[[NSURL fileURLWithPath:Path(@"sample.txt")], [NSURL fileURLWithPath:Path(@"nothing-here")], [NSURL fileURLWithPath:Path(@"folder")]];
    NSArray *items = CFBridgingRelease(MDItemsCreateWithURLs(NULL, (__bridge CFArrayRef)urls));
    CHECK(items.count == 3);
    if (items.count == 3) {
        CHECK(CFGetTypeID((__bridge CFTypeRef)items[0]) == MDItemGetTypeID());
        CHECK(items[1] == (id)kCFNull);
        CHECK(CFGetTypeID((__bridge CFTypeRef)items[2]) == MDItemGetTypeID());
        NSArray *both = @[items[0], items[2]];
        NSArray *rows = CFBridgingRelease(MDItemsCopyAttributes((__bridge CFArrayRef)both, (__bridge CFArrayRef)wanted));
        CHECK(rows.count == 2);
        CHECK(rows.count == 2 && [rows[0] isEqual:expectedSome]);
        NSDictionary *folderRow = @{@"kMDItemFSName": @"folder", @"kMDItemFSSize": @0};
        CHECK(rows.count == 2 && [rows[1] isEqual:folderRow]);
    }
}

static void TestSchema(void) {
    NSArray *all = CFBridgingRelease(MDSchemaCopyAllAttributes());
    CHECK(all.count >= 149);
    CHECK([all containsObject:@"kMDItemFSName"] && [all containsObject:@"kMDItemTitle"] && [all containsObject:@"kMDItemAuthors"]);
    struct { CFStringRef name; CFTypeID type; BOOL several; } known[] = {
        {kMDItemFSName, CFStringGetTypeID(), NO}, {kMDItemTitle, CFStringGetTypeID(), NO}, {kMDItemAuthors, CFStringGetTypeID(), YES},
        {kMDItemFSSize, CFNumberGetTypeID(), NO}, {kMDItemPixelWidth, CFNumberGetTypeID(), NO},
        {kMDItemContentCreationDate, CFDateGetTypeID(), NO}, {kMDItemStreamable, CFBooleanGetTypeID(), NO},
        {kMDItemKeywords, CFStringGetTypeID(), YES},
    };
    for (size_t index = 0; index < sizeof known / sizeof *known; index++) {
        NSDictionary *meta = CFBridgingRelease(MDSchemaCopyMetaAttributesForAttribute(known[index].name));
        CHECK(meta.count == 3);
        CHECK([meta[(__bridge NSString *)kMDAttributeName] isEqual:(__bridge NSString *)known[index].name]);
        CHECK([meta[(__bridge NSString *)kMDAttributeType] isEqual:@(known[index].type)]);
        CHECK([meta[(__bridge NSString *)kMDAttributeMultiValued] boolValue] == known[index].several);
        NSString *shown = CFBridgingRelease(MDSchemaCopyDisplayNameForAttribute(known[index].name));
        CHECK(shown.length > 0);
    }
    CHECK(MDSchemaCopyMetaAttributesForAttribute(CFSTR("org.example.bogus")) == NULL);
    CHECK(MDSchemaCopyDisplayNameForAttribute(CFSTR("org.example.bogus")) == NULL);
    CHECK(MDSchemaCopyDisplayDescriptionForAttribute(CFSTR("org.example.bogus")) == NULL);
    CHECK(MDSchemaCopyAttributesForContentType(CFSTR("org.example.bogus-type")) == NULL);
    NSDictionary *forText = CFBridgingRelease(MDSchemaCopyAttributesForContentType(CFSTR("public.plain-text")));
    CHECK([forText[(__bridge NSString *)kMDAttributeDisplayValues] isKindOfClass:NSArray.class]);
    CHECK([forText[(__bridge NSString *)kMDAttributeReadOnlyValues] isKindOfClass:NSArray.class]);
    CHECK([forText[(__bridge NSString *)kMDExporterAvaliable] isEqual:@NO]);
#ifndef SYSTEM
    NSString *shown = CFBridgingRelease(MDSchemaCopyDisplayNameForAttribute(kMDItemContentCreationDate));
    CHECK([shown isEqual:@"Content Creation Date"]);
    CHECK(MDSchemaCopyDisplayDescriptionForAttribute(kMDItemFSName) == NULL);
    CHECK(all.count == 149);
#endif
}

static void TestLabels(void) {
    NSString *typeName = CFBridgingRelease(CFCopyTypeIDDescription(MDLabelGetTypeID()));
    CHECK([typeName isEqual:@"MDLabel"]);
    NSArray *kinds = CFBridgingRelease(MDCopyLabelKinds());
    CHECK(kinds != nil && kinds.count == 0);
#ifndef SYSTEM
    NSArray *ofKind = CFBridgingRelease(MDCopyLabelsWithKind(CFSTR("org.example.kind")));
    CHECK(ofKind != nil && ofKind.count == 0);
    CHECK(MDLabelCreate(NULL, CFSTR("Name"), CFSTR("org.example.kind"), kMDLabelUserDomain) == NULL);
#endif
}

static void TestQueryText(void) {
    NSArray *taken = @[@"kMDItemFSName == \"a\"", @"kMDItemFSName = \"a\"", @"kMDItemFSName == \"a*\"cd", @"kMDItemFSSize > 10 && kMDItemFSSize <= 20",
                       @"(kMDItemFSName == 'a' || kMDItemFSSize != 3)", @"InRange(kMDItemFSSize, 1, 2)", @"kMDItemFSCreationDate > $time.now(-3600)",
                       @"\"a\" == kMDItemFSName", @"!(kMDItemFSName == \"a\")", @"kMDItemFSName == a", @"org.example.unknown == \"a\"",
                       @"   kMDItemFSSize == 5   ", @"kMDItemFSSize==5", @"true", @"kMDItemFSName == \"a\")", @"kMDItemFSName == \"a\" AND kMDItemFSSize == 5"];
    for (NSString *text in taken) {
        MDQueryRef query = MDQueryCreate(NULL, (__bridge CFStringRef)text, NULL, NULL);
        if (!query) fprintf(stderr, "not taken: %s\n", text.UTF8String);
        CHECK(query != NULL);
        if (query) CFRelease(query);
    }
    NSArray *refused = @[@"", @"this is ((( not a query", @"kMDItemFSName", @"== \"a\"", @"kMDItemFSName == ", @"kMDItemFSName == \"a\" &&", @"*",
                         @"(kMDItemFSName == \"a\""];
    for (NSString *text in refused) {
        MDQueryRef query = MDQueryCreate(NULL, (__bridge CFStringRef)text, NULL, NULL);
        if (query) fprintf(stderr, "taken: %s\n", text.UTF8String);
        CHECK(query == NULL);
    }
}

static int progressed, finished;
static BOOL finishedOnMain, progressFirst;
static void Told(CFNotificationCenterRef center, void *observer, CFNotificationName name, const void *object, CFDictionaryRef info) {
    if (CFEqual(name, kMDQueryProgressNotification)) {
        progressed++;
        progressFirst = finished == 0;
    } else {
        finished++;
        finishedOnMain = NSThread.isMainThread;
        CHECK(info == NULL);
    }
}

static void Watch(MDQueryRef query) {
    progressed = finished = 0;
    CFNotificationCenterRef center = CFNotificationCenterGetLocalCenter();
    CFNotificationCenterAddObserver(center, NULL, Told, kMDQueryProgressNotification, query, CFNotificationSuspensionBehaviorDeliverImmediately);
    CFNotificationCenterAddObserver(center, NULL, Told, kMDQueryDidFinishNotification, query, CFNotificationSuspensionBehaviorDeliverImmediately);
}

static void WaitForFinish(void) {
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow:10];
    while (!finished && limit.timeIntervalSinceNow > 0) [NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.02]];
}

static void TestQueries(void) {
    NSString *text = @"kMDItemFSName == \"org.example.no-such-file-7f3a91\"";
    NSArray *valueLists = @[@"kMDItemFSName"], *sorting = @[@"kMDItemFSSize", @"kMDItemFSName"];
    MDQueryRef query = MDQueryCreate(NULL, (__bridge CFStringRef)text, (__bridge CFArrayRef)valueLists, (__bridge CFArrayRef)sorting);
    CHECK(query != NULL);
    if (!query) return;
    CHECK(CFGetTypeID(query) == MDQueryGetTypeID());
    NSString *typeName = CFBridgingRelease(CFCopyTypeIDDescription(MDQueryGetTypeID()));
    CHECK([typeName isEqual:@"MDQuery"]);
    CHECK([CFBridgingRelease(MDQueryCopyQueryString(query)) isEqual:text]);
    CHECK([CFBridgingRelease(MDQueryCopyValueListAttributes(query)) isEqual:valueLists]);
    CHECK([CFBridgingRelease(MDQueryCopySortingAttributes(query)) isEqual:sorting]);

    MDQueryBatchingParams batching = MDQueryGetBatchingParameters(query);
    CHECK(batching.first_max_num == 5000 && batching.first_max_ms == 200);
    CHECK(batching.progress_max_num == 50000 && batching.progress_max_ms == 1000);
    CHECK(batching.update_max_num == 5000 && batching.update_max_ms == 1000);
    batching = (MDQueryBatchingParams){1, 2, 3, 4, 5, 6};
    MDQuerySetBatchingParameters(query, batching);
    batching = MDQueryGetBatchingParameters(query);
    CHECK(batching.first_max_num == 1 && batching.first_max_ms == 2 && batching.progress_max_num == 3);
    CHECK(batching.progress_max_ms == 4 && batching.update_max_num == 5 && batching.update_max_ms == 6);

    CHECK(MDQueryGetResultCount(query) == 0);
    CHECK(!MDQueryIsGatheringComplete(query));
    Watch(query);
    NSArray *scope = @[directory];
    MDQuerySetSearchScope(query, (__bridge CFArrayRef)scope, 0);
    MDQuerySetMaxCount(query, 10);
    MDQueryDisableUpdates(query);
    MDQueryEnableUpdates(query);
    CHECK(MDQueryExecute(query, kMDQueryWantsUpdates));
    CHECK(finished == 0 && progressed == 0);
    CHECK(!MDQueryIsGatheringComplete(query));
    CHECK(MDQueryExecute(query, 0));
    WaitForFinish();
    CHECK(finished == 1);
    CHECK(progressed == 1 && progressFirst);
    CHECK(finishedOnMain);
    CHECK(MDQueryIsGatheringComplete(query));
    CHECK(MDQueryGetResultCount(query) == 0);
    NSArray *values = CFBridgingRelease(MDQueryCopyValuesOfAttribute(query, kMDItemFSName));
    CHECK(values != nil && values.count == 0);
    CHECK(MDQueryGetCountOfResultsWithAttributeValue(query, kMDItemFSName, CFSTR("x")) == 0);
    CHECK(MDQueryGetIndexOfResult(query, (__bridge const void *)@"x") == -1);
    MDQueryStop(query);
    CHECK(MDQueryIsGatheringComplete(query));
    CHECK(!MDQueryExecute(query, 0));
    CFNotificationCenterRemoveEveryObserver(CFNotificationCenterGetLocalCenter(), NULL);
    CFRelease(query);

    // A query that is stopped before it is run counts as done and does not start.
    query = MDQueryCreate(NULL, (__bridge CFStringRef)text, NULL, NULL);
    CHECK([CFBridgingRelease(MDQueryCopyValueListAttributes(query)) isEqual:@[]]);
    CHECK([CFBridgingRelease(MDQueryCopySortingAttributes(query)) isEqual:@[]]);
    MDQueryStop(query);
    CHECK(MDQueryIsGatheringComplete(query));
    CHECK(!MDQueryExecute(query, 0));
    CFRelease(query);

    // Asked to be synchronous, a query tells that it is done before the call is over. The system finds the
    // file where its index covers the place; this implementation has no index and finds nothing.
    query = MDQueryCreate(NULL, CFSTR("kMDItemFSName == \"sample.txt\""), NULL, NULL);
    Watch(query);
    MDQuerySetSearchScope(query, (__bridge CFArrayRef)scope, 0);
    CHECK(MDQueryExecute(query, kMDQuerySynchronous));
    CHECK(finished == 1);
    CHECK(MDQueryIsGatheringComplete(query));
    CFNotificationCenterRemoveEveryObserver(CFNotificationCenterGetLocalCenter(), NULL);
#ifndef SYSTEM
    CHECK(MDQueryGetResultCount(query) == 0);
#endif
    CFRelease(query);

#ifndef SYSTEM
    query = MDQueryCreate(NULL, (__bridge CFStringRef)text, NULL, (__bridge CFArrayRef)sorting);
    NSArray *fewer = @[@"kMDItemFSName"], *others = @[@"kMDItemTitle"];
    CHECK(MDQuerySetSortOrder(query, (__bridge CFArrayRef)fewer));
    CHECK([CFBridgingRelease(MDQueryCopySortingAttributes(query)) isEqual:fewer]);
    CHECK(!MDQuerySetSortOrder(query, (__bridge CFArrayRef)others));
    CHECK(MDQuerySetSortOptionFlagsForAttribute(query, kMDItemFSName, kMDQueryReverseSortOrderFlag));
    CHECK(!MDQuerySetSortOptionFlagsForAttribute(query, kMDItemTitle, kMDQueryReverseSortOrderFlag));
    CHECK(MDQueryGetResultAtIndex(query, 0) == NULL);
    CHECK(MDQueryGetAttributeValueOfResultAtIndex(query, kMDItemFSName, 0) == NULL);
    // Told from the queue the query was given.
    dispatch_queue_t queue = dispatch_queue_create("org.example.metadata-tests", NULL);
    MDQuerySetDispatchQueue(query, queue);
    Watch(query);
    CHECK(MDQueryExecute(query, 0));
    NSDate *limit = [NSDate dateWithTimeIntervalSinceNow:5];
    while (!finished && limit.timeIntervalSinceNow > 0) usleep(1000);
    CHECK(finished == 1 && !finishedOnMain);
    CFNotificationCenterRemoveEveryObserver(CFNotificationCenterGetLocalCenter(), NULL);
    MDQueryRef subset = MDQueryCreateSubset(NULL, query, CFSTR("kMDItemFSSize > 1"), NULL, NULL);
    CHECK(subset != NULL && CFGetTypeID(subset) == MDQueryGetTypeID());
    CHECK(MDQueryCreateSubset(NULL, query, CFSTR("not a query"), NULL, NULL) == NULL);
    MDQueryRef forItems = MDQueryCreateForItems(NULL, CFSTR("kMDItemFSSize > 1"), NULL, NULL, (__bridge CFArrayRef)@[]);
    CHECK(forItems != NULL);
    if (subset) CFRelease(subset);
    if (forItems) CFRelease(forItems);
    CFRelease(query);
#endif
}

int main(void) {
    @autoreleasepool {
        directory = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString];
        [NSFileManager.defaultManager createDirectoryAtPath:Path(@"folder") withIntermediateDirectories:YES attributes:nil error:NULL];
        [@"hello\n" writeToFile:Path(@"sample.txt") atomically:NO encoding:NSUTF8StringEncoding error:NULL];
        [@"x" writeToFile:Path(@".hidden") atomically:NO encoding:NSUTF8StringEncoding error:NULL];
        TestItems();
        TestSchema();
        TestLabels();
        TestQueryText();
        TestQueries();
        [NSFileManager.defaultManager removeItemAtPath:directory error:NULL];
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
