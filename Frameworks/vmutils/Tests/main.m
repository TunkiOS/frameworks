// Tests of vmutils through the interface that programs built against it use. Apple's framework is not on today's systems, so
// these hold for this one alone.
#import <vmutils/vmutils.h>
#import <unistd.h>

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)

int main(void) {
    @autoreleasepool {
        NSProcList *list = [[NSProcList alloc] init];
        NSArray<VMProcInfo *> *all = [list allProcInfos];
        CHECK([all isKindOfClass:[NSArray class]] && all.count > 0);
        VMProcInfo *mine = nil;
        pid_t last = 0;
        for (VMProcInfo *info in all) {
            CHECK([info isKindOfClass:[VMProcInfo class]]);
            CHECK(info.pid > last); // in order, each once
            last = info.pid;
            CHECK(info.name.length > 0 && [info.requestedAppName isEqualToString:info.name]);
            CHECK(!info.isCFM && !info.isApp);
            if (info.pid == getpid()) mine = info;
        }
        // This program is one of its user's processes, under the name it was started by.
        CHECK(mine != nil);
        CHECK([mine.name isEqualToString:NSProcessInfo.processInfo.processName]);
        // A list is of the moment it is asked.
        CHECK([[NSProcList new] allProcInfos] != all);
        // One made by itself is of no process.
        VMProcInfo *empty = [[VMProcInfo alloc] init];
        CHECK(empty.pid == 0 && empty.name == nil && empty.requestedAppName == nil && !empty.isCFM && !empty.isApp);
        // What programs ask before they send these.
        for (NSString *name in @[@"pid", @"name", @"requestedAppName", @"isCFM", @"isApp"]) CHECK([VMProcInfo instancesRespondToSelector:NSSelectorFromString(name)]);
        CHECK([NSProcList instancesRespondToSelector:@selector(allProcInfos)]);
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
