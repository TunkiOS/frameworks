// Copies made-up files in a folder of its own and checks what the program is told. Compiled with -DSYSTEM it runs against Apple's library,
// on macOS 27.0.
#import <Bom/Bom.h>
#import <Foundation/Foundation.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <sys/xattr.h>

static int checks, failures;
#define CHECK(condition) do { checks++; if (!(condition)) { failures++; printf("FAIL %s:%d %s\n", __FILE__, __LINE__, #condition); } } while (0)

static NSString *root;
static NSString *at(NSString *path) { return [root stringByAppendingPathComponent:path]; }
static void put(NSString *path, NSData *data, mode_t mode) {
    [NSFileManager.defaultManager createDirectoryAtPath:at(path).stringByDeletingLastPathComponent withIntermediateDirectories:YES attributes:nil error:nil];
    [data writeToFile:at(path) atomically:NO];
    chmod(at(path).UTF8String, mode);
}
static NSData *text(NSString *string) { return [string dataUsingEncoding:NSUTF8StringEncoding]; }
static NSString *read_text(NSString *path) { return [NSString stringWithContentsOfFile:at(path) encoding:NSUTF8StringEncoding error:nil]; }
static struct stat info(NSString *path) {
    struct stat result = {0};
    lstat(at(path).UTF8String, &result);
    return result;
}
static BOOL exists(NSString *path) { return info(path).st_mode != 0; }

// MARK: - What a copier says

static NSMutableArray<NSString *> *events;
static NSString *skipped, *stopped, *cancelled;
static int32_t error_answer;
static BOMCopierRef expected;

static int32_t started(BOMCopierRef copier, const char *path, int32_t type, off_t size) {
    CHECK(copier == expected);
    NSString *name = @(path);
    [events addObject:[NSString stringWithFormat:@"start %@ %d %lld", name, type, type == kBOMCopierItemFile ? size : 0]];
    if ([name isEqual:cancelled]) BOMCopierCancelCopy(copier);
    return [name isEqual:skipped] ? kBOMCopierSkip : [name isEqual:stopped] ? kBOMCopierStop : kBOMCopierContinue;
}
static void finished(BOMCopierRef copier, const char *path, int32_t type, off_t size) { [events addObject:[NSString stringWithFormat:@"finish %s", path]]; }
static void updated(BOMCopierRef copier, const char *path, off_t written, off_t added) { [events addObject:[NSString stringWithFormat:@"update %s %lld", path, written]]; }
static void fatal(BOMCopierRef copier, const char *message) { [events addObject:[NSString stringWithFormat:@"fatal %s", message]]; }
static int32_t conflict(BOMCopierRef copier, const char *path, int32_t existing, int32_t type) {
    [events addObject:[NSString stringWithFormat:@"conflict %@ %d %d", @(path).lastPathComponent, existing, type]];
    return kBOMCopierContinue;
}
static int32_t failed(BOMCopierRef copier, const char *path, int32_t error) {
    [events addObject:[NSString stringWithFormat:@"error %@ %d", @(path).lastPathComponent, error]];
    return error_answer;
}

static int32_t copy(NSString *from, NSString *to, NSDictionary *options) {
    events = [NSMutableArray array];
    BOMCopierRef copier = expected = BOMCopierNew();
    BOMCopierSetCopyFileStartedHandler(copier, started);
    BOMCopierSetCopyFileFinishedHandler(copier, finished);
    BOMCopierSetCopyFileUpdateHandler(copier, updated);
    BOMCopierSetFatalErrorHandler(copier, fatal);
    BOMCopierSetFileConflictErrorHandler(copier, conflict);
    BOMCopierSetFileErrorHandler(copier, failed);
    int32_t result = BOMCopierCopyWithOptions(copier, at(from).fileSystemRepresentation, at(to).fileSystemRepresentation, (__bridge CFDictionaryRef)options);
    BOMCopierFree(copier);
    return result;
}
static BOOL said(NSString *event) { return [events containsObject:event]; }
static BOOL in_order(NSString *first, NSString *second) {
    NSUInteger a = [events indexOfObject:first], b = [events indexOfObject:second];
    return a != NSNotFound && b != NSNotFound && a < b;
}

// MARK: - Archives

static void little(NSMutableData *data, uint32_t value, int size) {
    for (int index = 0; index < size; index++) [data appendBytes:&(uint8_t){value >> (8 * index)} length:1];
}
static uint32_t crc(NSData *data) {
    uint32_t sum = ~0u;
    for (NSUInteger index = 0; index < data.length; index++) {
        sum ^= ((const uint8_t *)data.bytes)[index];
        for (int bit = 0; bit < 8; bit++) sum = sum >> 1 ^ (sum & 1 ? 0xEDB88320 : 0);
    }
    return ~sum;
}
/// A zip of names, Unix modes and data that isn't compressed. The date is 2001-02-03 04:05:06.
static NSData *zip(NSArray<NSArray *> *items) {
    NSMutableData *out = [NSMutableData data], *directory = [NSMutableData data];
    for (NSArray *item in items) {
        NSData *name = text(item[0]), *data = item[2];
        uint32_t mode = [item[1] unsignedIntValue], place = (uint32_t)out.length;
        NSMutableData *shared = [NSMutableData data];
        little(shared, 20, 2), little(shared, 0, 2), little(shared, 0, 2);
        little(shared, 4 << 11 | 5 << 5 | 3, 2), little(shared, 21 << 9 | 2 << 5 | 3, 2);
        little(shared, crc(data), 4), little(shared, (uint32_t)data.length, 4), little(shared, (uint32_t)data.length, 4);
        little(shared, (uint32_t)name.length, 2), little(shared, 0, 2);
        little(out, 0x04034B50, 4), [out appendData:shared], [out appendData:name], [out appendData:data];
        little(directory, 0x02014B50, 4), little(directory, 3 << 8 | 20, 2), [directory appendData:shared];
        little(directory, 0, 2), little(directory, 0, 2), little(directory, 0, 2), little(directory, mode << 16, 4), little(directory, place, 4);
        [directory appendData:name];
    }
    uint32_t start = (uint32_t)out.length;
    [out appendData:directory];
    little(out, 0x06054B50, 4), little(out, 0, 4), little(out, (uint32_t)items.count, 2), little(out, (uint32_t)items.count, 2);
    little(out, (uint32_t)directory.length, 4), little(out, start, 4), little(out, 0, 2);
    return out;
}
static NSData *cpio(NSArray<NSArray *> *items) {
    NSMutableData *out = [NSMutableData data];
    for (NSArray *item in [items arrayByAddingObject:@[@"TRAILER!!!", @0, NSData.data]]) {
        NSData *name = text(item[0]), *data = item[2];
        [out appendData:text([NSString stringWithFormat:@"070707%06o%06o%06o%06o%06o%06o%06o%011o%06o%011o", 1, 1, [item[1] unsignedIntValue], 0, 0, 1, 0, 981173106,
                                                        (unsigned)name.length + 1, (unsigned)data.length])];
        [out appendData:name], [out appendBytes:"" length:1], [out appendData:data];
    }
    return out;
}

// MARK: - Tests

static void test_copier(void) {
    BOMCopierRef copier = BOMCopierNew();
    CHECK(copier != NULL);
    CHECK(BOMCopierUserData(copier) == NULL);
    BOMCopierSetUserData(copier, &checks);
    CHECK(BOMCopierUserData(copier) == &checks);
    // Without any of the program's functions.
    CHECK(BOMCopierCopy(copier, at(@"plain").UTF8String, at(@"quiet").UTF8String) == 0);
    CHECK([read_text(@"quiet") isEqual:@"junk\n"]);
    CHECK(BOMCopierCopy(copier, at(@"nothing").UTF8String, at(@"quiet2").UTF8String) == 1);
    BOMCopierFree(copier);
}

static void test_folders(void) {
    CHECK(copy(@"tree", @"copy", nil) == 0);
    CHECK([read_text(@"copy/a.txt") isEqual:@"hello\n"]);
    CHECK(info(@"copy/a.txt").st_mode == (S_IFREG | 0640));
    CHECK(info(@"copy/a.txt").st_mtime == 946800240);
    CHECK(info(@"copy/run").st_mode == (S_IFREG | 0755));
    CHECK(S_ISLNK(info(@"copy/link").st_mode));
    CHECK([read_text(@"copy/link") isEqual:@"hello\n"]);
    CHECK(info(@"copy/sub/big").st_size == 300000);
    CHECK(S_ISDIR(info(@"copy/sub/empty").st_mode));
    CHECK(getxattr(at(@"copy/a.txt").UTF8String, "com.example.x", NULL, 0, 0, 0) == -1);

    CHECK(said(@"start ./a.txt 1 6") && said(@"update ./a.txt 6") && said(@"finish ./a.txt"));
    CHECK(said(@"start ./link 3 0") && said(@"finish ./link"));
    CHECK(said(@"start ./sub 2 0") && said(@"start ./sub/big 1 300000"));
    CHECK(in_order(@"start ./sub 2 0", @"start ./sub/big 1 300000"));
    CHECK(in_order(@"finish ./sub/big", @"finish ./sub"));
    // Of the source itself nothing is said.
    CHECK(!said(@"start . 2 0"));
    CHECK(in_order(@"update ./sub/big 131072", @"update ./sub/big 262144"));
    CHECK(in_order(@"update ./sub/big 262144", @"update ./sub/big 300000"));

    // What is there is replaced, and what else is there stays.
    put(@"copy/other", text(@"other"), 0644);
    put(@"copy/run", text(@"longer than it was before"), 0600);
    CHECK(copy(@"tree", @"copy", nil) == 0);
    CHECK([read_text(@"copy/other") isEqual:@"other"]);
    CHECK([read_text(@"copy/run") isEqual:@"#!/bin/sh\n"]);

    CHECK(copy(@"tree", @"attributes", @{@"copyExtendedAttributes": @YES}) == 0);
    CHECK(getxattr(at(@"attributes/a.txt").UTF8String, "com.example.x", NULL, 0, 0, 0) == 5);
}

static void test_files(void) {
    CHECK(copy(@"plain", @"file", nil) == 0);
    CHECK([events isEqual:(@[@"start ./plain 1 5", @"update ./plain 5", @"finish ./plain"])]);
    CHECK([read_text(@"file") isEqual:@"junk\n"]);
    CHECK(copy(@"plain", @"new/folders/file", nil) == 0);
    CHECK([read_text(@"new/folders/file") isEqual:@"junk\n"]);
    CHECK(copy(@"plain", @"new", nil) == 0);
    CHECK([read_text(@"new/plain") isEqual:@"junk\n"]);
    // A link that is the source is followed, and one in the copy's place is replaced.
    CHECK(copy(@"tree/link", @"followed", nil) == 0);
    CHECK(S_ISREG(info(@"followed").st_mode) && [events.firstObject isEqual:@"start ./a.txt 1 6"]);
    put(@"named", text(@"safe"), 0644);
    symlink(at(@"named").UTF8String, at(@"onto").UTF8String);
    CHECK(copy(@"plain", @"onto", nil) == 0);
    CHECK(S_ISREG(info(@"onto").st_mode));
    CHECK([read_text(@"named") isEqual:@"safe"]);

    CHECK(copy(@"nothing", @"none", nil) == 1);
    CHECK(events.count == 1 && [events[0] isEqual:([NSString stringWithFormat:@"fatal Cannot get the real path for source '%@'", at(@"nothing")])]);
    CHECK(!exists(@"none"));
    CHECK(copy(@"tree", @"none", @{@"keepParent": @YES}) == 1);
    CHECK([events isEqual:@[@"fatal keepParent is only for archives"]]);
}

static void test_answers(void) {
    skipped = @"./sub";
    CHECK(copy(@"tree", @"skipped", nil) == 0);
    CHECK(!exists(@"skipped/sub") && exists(@"skipped/a.txt") && !said(@"start ./sub/big 1 300000") && !said(@"finish ./sub"));
    skipped = nil;
    stopped = @"./sub/big";
    CHECK(copy(@"tree", @"stopped", nil) == 2);
    CHECK(!exists(@"stopped/sub/big") && !said(@"finish ./sub"));
    CHECK([events.lastObject isEqual:@"start ./sub/big 1 300000"]);
    stopped = nil;
    cancelled = @"./sub/big";
    CHECK(copy(@"tree", @"cancelled", nil) == 2);
    CHECK([events.lastObject isEqual:@"start ./sub/big 1 300000"]);
    cancelled = nil;

    // A folder where a file should go.
    for (int32_t answer = 0; answer <= 3; answer++) {
        NSString *to = [NSString stringWithFormat:@"conflict%d", answer];
        put([to stringByAppendingString:@"/a.txt/inside"], text(@"x"), 0644);
        error_answer = answer;
        CHECK(copy(@"tree", to, nil) == (answer == 0 ? 1 : answer == 1 ? 0 : 2));
        CHECK(in_order(@"conflict a.txt 2 1", @"error a.txt 21"));
        CHECK(!said(@"start ./a.txt 1 6"));
        CHECK(exists([to stringByAppendingString:@"/a.txt/inside"]));
        if (answer < 2) CHECK(exists([to stringByAppendingString:@"/run"]));
    }
    error_answer = 0;
    put(@"other/sub", text(@"f"), 0644);
    CHECK(copy(@"tree", @"other", nil) == 1);
    CHECK(in_order(@"conflict sub 1 2", @"error sub 20"));
    CHECK([read_text(@"other/sub") isEqual:@"f"]);

    if (geteuid() != 0) {
        mkdir(at(@"locked").UTF8String, 0555);
        CHECK(copy(@"plain", @"locked/file", nil) == 1);
        CHECK(said(@"start ./plain 1 5") && said(@"error file 13") && !said(@"finish ./plain"));
    }
}

static void test_archives(void) {
    NSArray *items = @[@[@"p/", @(S_IFDIR | 0755), NSData.data], @[@"p/a", @(S_IFREG | 0640), text(@"first")], @[@"p/link", @(S_IFLNK | 0755), text(@"a")],
                       @[@"q/r/run", @(S_IFREG | 0755), text(@"second")]];
    put(@"a.zip", zip(items), 0644);
    // Without an option, it is a file like others.
    CHECK(copy(@"a.zip", @"b.zip", nil) == 0);
    CHECK(info(@"b.zip").st_size == info(@"a.zip").st_size);

    CHECK(copy(@"a.zip", @"unzipped", @{@"extractPKZip": @YES}) == 0);
    CHECK([read_text(@"unzipped/p/a") isEqual:@"first"]);
    CHECK(info(@"unzipped/p/a").st_mode == (S_IFREG | 0640));
    struct tm date = {.tm_year = 101, .tm_mon = 1, .tm_mday = 3, .tm_hour = 4, .tm_min = 5, .tm_sec = 6, .tm_isdst = -1};
    CHECK(info(@"unzipped/p/a").st_mtime == mktime(&date));
    CHECK(S_ISLNK(info(@"unzipped/p/link").st_mode));
    CHECK([read_text(@"unzipped/p/link") isEqual:@"first"]);
    CHECK(info(@"unzipped/q/r/run").st_mode == (S_IFREG | 0755));
    CHECK(said(@"start p 2 0") && said(@"start p/a 1 5") && said(@"update p/a 5") && said(@"finish p/a") && said(@"finish p"));
    CHECK(said(@"start p/link 1 1") && said(@"update p/link 1") && said(@"finish p/link"));

    put(@"a.cpio", cpio(items), 0644);
    CHECK(copy(@"a.cpio", @"uncpio", @{@"extractCPIO": @YES}) == 0);
    CHECK([read_text(@"uncpio/p/link") isEqual:@"first"]);
    CHECK(info(@"uncpio/p/a").st_mode == (S_IFREG | 0640) && info(@"uncpio/p/a").st_mtime == 981173106);
    CHECK(said(@"start p/link 3 0"));

    // Names that lead out of the folder stay in it.
    put(@"out.zip", zip(@[@[@"../up", @(S_IFREG | 0644), text(@"1")], @[@"/top", @(S_IFREG | 0644), text(@"2")], @[@"a/../../b", @(S_IFREG | 0644), text(@"3")]]), 0644);
    CHECK(copy(@"out.zip", @"deep/unzipped", @{@"extractPKZip": @YES}) == 0);
    CHECK([read_text(@"deep/unzipped/up") isEqual:@"1"] && [read_text(@"deep/unzipped/top") isEqual:@"2"] && [read_text(@"deep/unzipped/b") isEqual:@"3"]);
    CHECK(!exists(@"deep/up") && !exists(@"deep/b"));
    CHECK(said(@"start up 1 1") && said(@"start /top 1 1") && said(@"start b 1 1"));

    // Nor is anything written through a link that the archive has.
    mkdir(at(@"outside").UTF8String, 0755);
    put(@"through.zip", zip(@[@[@"l", @(S_IFLNK | 0755), text(at(@"outside"))], @[@"l/evil", @(S_IFREG | 0644), text(@"x")]]), 0644);
    copy(@"through.zip", @"through", @{@"extractPKZip": @YES});
    CHECK(!exists(@"outside/evil"));

    CHECK(copy(@"plain", @"bad", @{@"extractPKZip": @YES}) == 2);
    CHECK([events isEqual:@[@"fatal Couldn't read PKZip signature"]]);
    put(@"long", [NSMutableData dataWithLength:1000], 0644);
    CHECK(copy(@"long", @"bad", @{@"extractCPIO": @YES}) == 2);
    CHECK([events isEqual:@[@"fatal cpio read error: bad file format"]]);
    put(@"cut.zip", [zip(items) subdataWithRange:NSMakeRange(0, 72)], 0644);
    CHECK(copy(@"cut.zip", @"cut", @{@"extractPKZip": @YES}) == 2);
    CHECK(said(@"finish p/a") && [events.lastObject isEqual:@"fatal Couldn't read pkzip signature."]);
    put(@"cut.zip", [zip(items) subdataWithRange:NSMakeRange(0, 80)], 0644);
    CHECK(copy(@"cut.zip", @"cut2", @{@"extractPKZip": @YES}) == 2);
    CHECK(said(@"finish p/a") && [events.lastObject isEqual:@"fatal Couldn't read pkzip local header"]);

    BOMCopierRef copier = BOMCopierNew();
    uint64_t count = 77;
    CHECK(BOMCopierCountFilesInArchive(copier, at(@"plain").UTF8String, &count, NULL) == 3 && count == 77);
    CHECK(BOMCopierCountFilesInArchive(copier, at(@"tree").UTF8String, &count, NULL) == 3 && count == 77);
    CHECK(BOMCopierCountFilesInArchive(copier, at(@"nothing").UTF8String, &count, NULL) == ENOENT && count == 77);
    CHECK(BOMCopierCountFilesInArchive(copier, at(@"a.zip").UTF8String, &count, NULL) == 0 && count == 4);
    count = 0;
    CHECK(BOMCopierCountFilesInArchive(copier, at(@"a.cpio").UTF8String, &count, NULL) == 0 && count == 4);
    BOMCopierFree(copier);
}

int main(void) {
    @autoreleasepool {
        char folder[] = "/tmp/bom-tests.XXXXXX", real[PATH_MAX];
        if (!mkdtemp(folder) || !realpath(folder, real)) return 1;
        root = @(real);
        put(@"tree/a.txt", text(@"hello\n"), 0640);
        setxattr(at(@"tree/a.txt").UTF8String, "com.example.x", "hello", 5, 0, 0);
        utimes(at(@"tree/a.txt").UTF8String, (struct timeval[]){{946800240, 0}, {946800240, 0}});
        put(@"tree/run", text(@"#!/bin/sh\n"), 0755);
        put(@"tree/sub/big", [NSMutableData dataWithLength:300000], 0644);
        mkdir(at(@"tree/sub/empty").UTF8String, 0755);
        symlink("a.txt", at(@"tree/link").UTF8String);
        put(@"plain", text(@"junk\n"), 0644);
        test_copier();
        test_folders();
        test_files();
        test_answers();
        test_archives();
        chmod(at(@"locked").UTF8String, 0755);
        [NSFileManager.defaultManager removeItemAtPath:root error:nil];
        printf("%d checks, %d failures\n", checks, failures);
        return failures != 0;
    }
}
