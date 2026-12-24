// BSDispatchMain, called through this project's header. Every check holds for Apple's BaseBoard on macOS 27.0 too.
#import <BaseBoard/BaseBoard.h>
#import <Foundation/Foundation.h>
#import <pthread.h>

static int passed, failed;
#define CHECK(condition) do { if (condition) passed++; else { failed++; printf("line %d: %s\n", __LINE__, #condition); } } while (0)

int main(void) {
    @autoreleasepool {
        // On the main thread the block runs before the call returns, also when one call is inside another.
        __block int ran = 0;
        BSDispatchMain(^{ ran = pthread_main_np() ? 1 : -1; });
        CHECK(ran == 1);
        NSMutableString *order = [NSMutableString new];
        BSDispatchMain(^{
            [order appendString:@"a"];
            BSDispatchMain(^{ [order appendString:@"b"]; });
            [order appendString:@"c"];
        });
        CHECK([order isEqual:@"abc"]);

        // From another thread it returns at once, and the block runs on the main thread when the main queue is served.
        __block int atReturn = -1, onMain = -1, finished = 0;
        dispatch_semaphore_t returned = dispatch_semaphore_create(0);
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{
            BSDispatchMain(^{
                onMain = pthread_main_np();
                finished = 1;
                CFRunLoopStop(CFRunLoopGetMain());
            });
            atReturn = finished;
            dispatch_semaphore_signal(returned);
        });
        // The main thread waits here, so the block can't have run when the other thread's call returns.
        CHECK(dispatch_semaphore_wait(returned, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC)) == 0);
        CHECK(atReturn == 0 && finished == 0);
        CFRunLoopRunInMode(kCFRunLoopDefaultMode, 10, false);
        CHECK(finished == 1 && onMain == 1);

        // Blocks from one thread run in the order they were given.
        NSMutableArray *seen = [NSMutableArray new];
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{
            for (int index = 0; index < 20; index++) BSDispatchMain(^{ [seen addObject:@(index)]; });
            BSDispatchMain(^{ CFRunLoopStop(CFRunLoopGetMain()); });
        });
        CFRunLoopRunInMode(kCFRunLoopDefaultMode, 10, false);
        NSMutableArray *wanted = [NSMutableArray new];
        for (int index = 0; index < 20; index++) [wanted addObject:@(index)];
        CHECK([seen isEqual:wanted]);
        printf("%d passed, %d failed\n", passed, failed);
    }
    return failed != 0;
}
