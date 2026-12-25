#import "CollectionViewCoreTests.h"

NSString *CVCTestCaughtExceptionName(void (NS_NOESCAPE ^body)(void)) {
    @try {
        body();
    } @catch (NSException *exception) {
        return exception.name;
    }
    return nil;
}
