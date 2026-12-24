// The names of ApplePushService, read through this project's header. Every check holds for Apple's framework on macOS 27.0 too.
#import <ApplePushService/ApplePushService.h>

static int passed, failed;
#define CHECK(condition) do { if (condition) passed++; else { failed++; printf("line %d: %s\n", __LINE__, #condition); } } while (0)

int main(void) {
    @autoreleasepool {
        CHECK([APSEnvironmentDevelopment isEqual:@"development"]);
        CHECK([APSEnvironmentProduction isEqual:@"production"]);
        CHECK([APSEnvironmentDemo isEqual:@"demo"]);
        CHECK([APSEnvironmentDevelopment isKindOfClass:NSString.class] && [APSEnvironmentProduction isKindOfClass:NSString.class] && [APSEnvironmentDemo isKindOfClass:NSString.class]);
        printf("%d passed, %d failed\n", passed, failed);
    }
    return failed != 0;
}
