// Tests of ServiceManagement's jobs through its public interface. Compiled with SYSTEM defined, the program
// tests the system's framework, and then makes only calls that can neither make nor remove a job: nothing is
// submitted that launchd could take, and only a made-up label is removed. What was observed is of macOS 27.0.
#import <Foundation/Foundation.h>
#import <ServiceManagement/ServiceManagement.h>
#include <dlfcn.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)

static CFStringRef const missing = CFSTR("org.example.service-management-tests.no-such-job");

static void CheckRefusal(Boolean taken, CFErrorRef error, NSInteger code) {
    CHECK(!taken);
    CHECK(error != NULL);
    if (!error) return;
    NSError *refusal = CFBridgingRelease(error);
    CHECK([refusal.domain isEqual:@"CFErrorDomainLaunchd"]);
    CHECK(refusal.code == code);
    CHECK(refusal.userInfo.count == 0);
}

static void TestRefusals(void) {
    CFErrorRef error = NULL;
    Boolean taken = SMJobSubmit(kSMDomainUserLaunchd, (__bridge CFDictionaryRef)@{}, NULL, &error);
    CheckRefusal(taken, error, kSMErrorInvalidPlist);
    error = NULL;
    NSDictionary *unlabeled = @{@"Program": @"/usr/bin/true"};
    taken = SMJobSubmit(kSMDomainUserLaunchd, (__bridge CFDictionaryRef)unlabeled, NULL, &error);
    CheckRefusal(taken, error, kSMErrorInvalidPlist);
    error = NULL;
    taken = SMJobSubmit(kSMDomainUserLaunchd, (CFDictionaryRef)CFSTR("not a dictionary"), NULL, &error);
    CheckRefusal(taken, error, kSMErrorInvalidSignature);
    error = NULL;
    taken = SMJobSubmit(kSMDomainSystemLaunchd, (__bridge CFDictionaryRef)@{}, NULL, &error);
    CheckRefusal(taken, error, kSMErrorAuthorizationFailure);
    CHECK(!SMJobSubmit(kSMDomainUserLaunchd, (__bridge CFDictionaryRef)@{}, NULL, NULL));

    error = NULL;
    CHECK(SMJobRemove(kSMDomainUserLaunchd, missing, NULL, false, &error));
    CHECK(error == NULL);
    CHECK(SMJobRemove(kSMDomainUserLaunchd, missing, NULL, true, &error));
    CHECK(error == NULL);
    CHECK(SMJobRemove(kSMDomainUserLaunchd, missing, NULL, false, NULL));
    Boolean removed = SMJobRemove(kSMDomainSystemLaunchd, missing, NULL, false, &error);
    CheckRefusal(removed, error, kSMErrorAuthorizationFailure);

    CHECK(SMJobCopyDictionary(kSMDomainUserLaunchd, missing) == NULL);
    CHECK(SMJobCopyDictionary(kSMDomainSystemLaunchd, missing) == NULL);
    NSArray *all = CFBridgingRelease(SMCopyAllJobDictionaries(kSMDomainUserLaunchd));
    CHECK([all isKindOfClass:NSArray.class]);
}

static void TestConstants(void) {
    CHECK([(__bridge NSString *)kSMDomainSystemLaunchd isEqual:@"kSMDomainSystemLaunchd"]);
    CHECK([(__bridge NSString *)kSMDomainUserLaunchd isEqual:@"kSMDomainUserLaunchd"]);
    CHECK(kSMErrorInternalFailure == 2 && kSMErrorInvalidSignature == 3 && kSMErrorAuthorizationFailure == 4);
    CHECK(kSMErrorInvalidPlist == 10);
}

#ifndef SYSTEM
static NSDictionary *Described(NSString *label) {
    return CFBridgingRelease(SMJobCopyDictionary(kSMDomainUserLaunchd, (__bridge CFStringRef)label));
}

/// Waits until a job has no process, for a few seconds at most.
static NSDictionary *Ended(NSString *label) {
    for (int tries = 0; tries < 500; tries++) {
        NSDictionary *job = Described(label);
        if (!job || !job[@"PID"]) return job;
        usleep(10000);
    }
    return Described(label);
}

static void TestRunning(void) {
    NSString *label = @"org.example.service-management-tests.sleeper";
    NSDictionary *job = @{@"Label": label, @"Program": @"/bin/sleep", @"ProgramArguments": @[@"sleep", @"30"], @"KeepAlive": @NO};
    CFErrorRef error = (CFErrorRef)(void *)1;
    CHECK(SMJobSubmit(kSMDomainUserLaunchd, (__bridge CFDictionaryRef)job, NULL, &error));
    CHECK(error == NULL);

    NSDictionary *described = Described(label);
    CHECK([described[@"Label"] isEqual:label]);
    CHECK([described[@"Program"] isEqual:@"/bin/sleep"]);
    NSArray *arguments = @[@"sleep", @"30"];
    CHECK([described[@"ProgramArguments"] isEqual:arguments]);
    CHECK([described[@"LastExitStatus"] isEqual:@0]);
    pid_t process = [described[@"PID"] intValue];
    CHECK(process > 0 && kill(process, 0) == 0);
    CHECK(described[@"KeepAlive"] == nil);

    NSArray<NSDictionary *> *all = CFBridgingRelease(SMCopyAllJobDictionaries(kSMDomainUserLaunchd));
    CHECK(all.count == 1 && [all.firstObject[@"Label"] isEqual:label]);
    all = CFBridgingRelease(SMCopyAllJobDictionaries(kSMDomainSystemLaunchd));
    CHECK(all != nil && all.count == 0);
    CHECK(SMJobCopyDictionary(kSMDomainSystemLaunchd, (__bridge CFStringRef)label) == NULL);

    // A label that is taken is refused, and the job that has it goes on.
    error = NULL;
    Boolean again = SMJobSubmit(kSMDomainUserLaunchd, (__bridge CFDictionaryRef)job, NULL, &error);
    CheckRefusal(again, error, kSMErrorInternalFailure);
    CHECK([Described(label)[@"PID"] intValue] == process);

    CHECK(SMJobRemove(kSMDomainUserLaunchd, (__bridge CFStringRef)label, NULL, true, NULL));
    CHECK(kill(process, 0) != 0);
    CHECK(Described(label) == nil);
    all = CFBridgingRelease(SMCopyAllJobDictionaries(kSMDomainUserLaunchd));
    CHECK(all.count == 0);
}

static void TestEnding(void) {
    NSString *label = @"org.example.service-management-tests.ender";
    NSArray *arguments = @[@"sh", @"-c", @"exit 3"];
    NSDictionary *job = @{@"Label": label, @"ProgramArguments": arguments};
    CHECK(SMJobSubmit(kSMDomainUserLaunchd, (__bridge CFDictionaryRef)job, NULL, NULL));
    // A job whose program has ended is still there, with how it ended.
    NSDictionary *described = Ended(label);
    CHECK(described != nil);
    CHECK(described[@"PID"] == nil);
    CHECK(described[@"Program"] == nil);
    int status = [described[@"LastExitStatus"] intValue];
    CHECK(WIFEXITED(status) && WEXITSTATUS(status) == 3);
    CHECK(SMJobRemove(kSMDomainUserLaunchd, (__bridge CFStringRef)label, NULL, false, NULL));
    CHECK(Described(label) == nil);
    // The label is free again.
    CHECK(SMJobSubmit(kSMDomainUserLaunchd, (__bridge CFDictionaryRef)job, NULL, NULL));
    Ended(label);
    CHECK(SMJobRemove(kSMDomainUserLaunchd, (__bridge CFStringRef)label, NULL, true, NULL));
}

static void TestSurroundings(void) {
    NSString *directory = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString];
    [NSFileManager.defaultManager createDirectoryAtPath:directory withIntermediateDirectories:YES attributes:nil error:NULL];
    setenv("SM_TESTS_INHERITED", "kept", 1);
    setenv("SM_TESTS_REPLACED", "old", 1);
    NSString *label = @"org.example.service-management-tests.writer";
    NSArray *arguments = @[@"sh", @"-c", @"printf '%s %s %s' \"$SM_TESTS_INHERITED\" \"$SM_TESTS_REPLACED\" \"$SM_TESTS_ADDED\" > out; pwd -P > where"];
    NSDictionary *job = @{@"Label": label, @"Program": @"/bin/sh", @"ProgramArguments": arguments, @"WorkingDirectory": directory,
                          @"EnvironmentVariables": @{@"SM_TESTS_REPLACED": @"new", @"SM_TESTS_ADDED": @"added"}};
    CHECK(SMJobSubmit(kSMDomainUserLaunchd, (__bridge CFDictionaryRef)job, NULL, NULL));
    NSDictionary *described = Ended(label);
    CHECK([described[@"LastExitStatus"] isEqual:@0]);
    NSString *written = [NSString stringWithContentsOfFile:[directory stringByAppendingPathComponent:@"out"] encoding:NSUTF8StringEncoding error:NULL];
    CHECK([written isEqual:@"kept new added"]);
    NSString *where = [NSString stringWithContentsOfFile:[directory stringByAppendingPathComponent:@"where"] encoding:NSUTF8StringEncoding error:NULL];
    char physical[PATH_MAX] = "";
    realpath(directory.fileSystemRepresentation, physical);
    where = [where stringByTrimmingCharactersInSet:NSCharacterSet.newlineCharacterSet];
    CHECK([where isEqual:@(physical)]);
    CHECK(SMJobRemove(kSMDomainUserLaunchd, (__bridge CFStringRef)label, NULL, true, NULL));
    [NSFileManager.defaultManager removeItemAtPath:directory error:NULL];
}

static void TestUnstartable(void) {
    NSString *label = @"org.example.service-management-tests.nothing";
    NSDictionary *job = @{@"Label": label, @"Program": @"/org.example/no/such/program"};
    CFErrorRef error = NULL;
    CHECK(SMJobSubmit(kSMDomainUserLaunchd, (__bridge CFDictionaryRef)job, NULL, &error));
    CHECK(error == NULL);
    NSDictionary *described = Described(label);
    CHECK(described != nil && described[@"PID"] == nil);
    CHECK(SMJobRemove(kSMDomainUserLaunchd, (__bridge CFStringRef)label, NULL, true, NULL));
}

static void TestSystemDomain(void) {
    NSString *label = @"org.example.service-management-tests.system";
    NSDictionary *job = @{@"Label": label, @"Program": @"/usr/bin/true"};
    CFErrorRef error = NULL;
    Boolean taken = SMJobSubmit(kSMDomainSystemLaunchd, (__bridge CFDictionaryRef)job, NULL, &error);
    CheckRefusal(taken, error, kSMErrorAuthorizationFailure);
    CHECK(SMJobCopyDictionary(kSMDomainSystemLaunchd, (__bridge CFStringRef)label) == NULL);
}
#endif

/// Whether the functions under test are the system's own, whatever the program was meant to be linked with.
/// Then nothing that changes a job is run.
static BOOL TestsTheSystem(void) {
    Dl_info image;
    return dladdr((void *)SMJobSubmit, &image) && image.dli_fname && strncmp(image.dli_fname, "/System/", 8) == 0;
}

int main(void) {
    @autoreleasepool {
        TestConstants();
        TestRefusals();
#ifndef SYSTEM
        if (TestsTheSystem()) {
            printf("linked with the system's framework: only what changes nothing was tested\n");
        } else {
            TestRunning();
            TestEnding();
            TestSurroundings();
            TestUnstartable();
            TestSystemDomain();
        }
#endif
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
