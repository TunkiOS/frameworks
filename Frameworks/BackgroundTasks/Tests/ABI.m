#import <BackgroundTasks/BackgroundTasks.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <assert.h>
#import <string.h>

_Static_assert(BGTaskSchedulerErrorCodeUnavailable == 1, "unavailable error value");
_Static_assert(BGTaskSchedulerErrorCodeTooManyPendingTaskRequests == 2, "pending error value");
_Static_assert(BGTaskSchedulerErrorCodeNotPermitted == 3, "permission error value");
_Static_assert(BGTaskSchedulerErrorCodeImmediateRunIneligible == 4, "ineligible error value");

static void method(Class cls, SEL selector, const char *result, unsigned int argumentCount) {
    Method value = class_getInstanceMethod(cls, selector);
    assert(value);
    char *type = method_copyReturnType(value);
    assert(strcmp(type, result) == 0);
    free(type);
    assert(method_getNumberOfArguments(value) == argumentCount + 2);
}

int main(void) {
    @autoreleasepool {
        for (NSString *name in @[@"BGTaskRequest", @"BGAppRefreshTaskRequest", @"BGProcessingTaskRequest",
                                 @"BGHealthResearchTaskRequest", @"BGTask", @"BGAppRefreshTask", @"BGProcessingTask",
                                 @"BGHealthResearchTask", @"BGTaskScheduler"]) {
            Class cls = NSClassFromString(name);
            assert(cls && strstr(class_getImageName(cls), ".build/framework-tests/BackgroundTasks.framework/"));
        }
        assert(class_getSuperclass(BGHealthResearchTaskRequest.class) == BGProcessingTaskRequest.class);
        assert(class_getSuperclass(BGHealthResearchTask.class) == BGProcessingTask.class);
        assert([BGTaskSchedulerErrorDomain isEqualToString:@"BGTaskSchedulerErrorDomain"]);
        method(BGTaskRequest.class, @selector(identifier), "@", 0);
        method(BGTaskRequest.class, @selector(earliestBeginDate), "@", 0);
        method(BGTask.class, @selector(setTaskCompletedWithSuccess:), "v", 1);
        method(BGTask.class, @selector(expirationHandler), "@?", 0);
        method(BGTaskScheduler.class, @selector(registerForTaskWithIdentifier:usingQueue:launchHandler:), @encode(BOOL), 3);
        method(BGTaskScheduler.class, @selector(submitTaskRequest:error:), @encode(BOOL), 2);
        BGProcessingTaskRequest *request = [[BGProcessingTaskRequest alloc] initWithIdentifier:@"test"];
        request.requiresExternalPower = YES;
        request.requiresNetworkConnectivity = YES;
        request.earliestBeginDate = [NSDate dateWithTimeIntervalSince1970:1234];
        BGProcessingTaskRequest *copy = [request copy];
        assert(copy != request && [copy.identifier isEqualToString:request.identifier]);
        assert(copy.requiresExternalPower && copy.requiresNetworkConnectivity);
        assert([copy.earliestBeginDate isEqual:request.earliestBeginDate]);
        copy.requiresExternalPower = NO;
        assert(request.requiresExternalPower);
        BGHealthResearchTaskRequest *research = [[BGHealthResearchTaskRequest alloc] initWithIdentifier:@"research"];
        assert(!research.protectionTypeOfRequiredData);
        research.protectionTypeOfRequiredData = NSFileProtectionComplete;
        assert([research.protectionTypeOfRequiredData isEqual:NSFileProtectionComplete]);
        BGTaskScheduler *scheduler = BGTaskScheduler.sharedScheduler;
        assert(scheduler && scheduler == BGTaskScheduler.sharedScheduler);
        assert([scheduler registerForTaskWithIdentifier:@"test" usingQueue:nil launchHandler:^(BGTask *task) { assert(!"unexpected launch"); }]);
        NSError *error = nil;
        assert([scheduler submitTaskRequest:request error:&error] && error == nil);
        __block BOOL callback = NO;
        [scheduler getPendingTaskRequestsWithCompletionHandler:^(NSArray<BGTaskRequest *> *requests) {
            assert(requests.count == 0);
            callback = YES;
        }];
        assert(callback);
        if (@available(macCatalyst 27.0, *)) {
            method(BGTaskScheduler.class, @selector(submitTaskRequest:completionHandler:), "v", 2);
            __block BOOL submitted = NO;
            [scheduler submitTaskRequest:request completionHandler:^(NSError *result) {
                assert(result == nil);
                submitted = YES;
            }];
            assert(submitted);
        }
    }
}
