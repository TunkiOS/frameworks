// The two functions of UIKitMacHelper that read the user's defaults, called through this project's header. The values are only put in
// the defaults of this process, and nothing is saved. Every check holds for Apple's UIKitMacHelper on macOS 27.0 too.
#import <UIKitMacHelper/UIKitMacHelper.h>

static int passed, failed;
#define CHECK(condition) do { if (condition) passed++; else { failed++; printf("line %d: %s\n", __LINE__, #condition); } } while (0)

static void set(NSString *key, id value) {
    [NSUserDefaults.standardUserDefaults removeVolatileDomainForName:NSArgumentDomain];
    if (value) [NSUserDefaults.standardUserDefaults setVolatileDomain:@{key: value} forName:NSArgumentDomain];
}
static BOOL isBoolean(NSNumber *number) { return number && CFGetTypeID((__bridge CFTypeRef)number) == CFBooleanGetTypeID(); }

int main(void) {
    @autoreleasepool {
        NSString *scale = @"iOSMacScaleFactor", *idiom = @"UIUserInterfaceIdiomMac";
        set(scale, nil);
        CHECK(UINSDefaultsScaleFactor() == nil && UINSDefaultsUserInterfaceIdiomMac() == nil);

        set(scale, @1.5);
        CHECK([UINSDefaultsScaleFactor() isEqual:@1.5] && strcmp(UINSDefaultsScaleFactor().objCType, @encode(double)) == 0);
        CHECK(UINSDefaultsUserInterfaceIdiomMac() == nil);
        set(scale, @"0.77");
        CHECK([UINSDefaultsScaleFactor() isEqual:@0.77]);
        set(scale, @"junk");
        CHECK([UINSDefaultsScaleFactor() isEqual:@0]);
        set(scale, @YES);
        CHECK([UINSDefaultsScaleFactor() isEqual:@1] && !isBoolean(UINSDefaultsScaleFactor()));
        set(scale, @0);
        CHECK([UINSDefaultsScaleFactor() isEqual:@0]);
        set(scale, @2);
        CHECK([UINSDefaultsScaleFactor() isEqual:@2]);
        set(scale, @[@1]);
        CHECK(UINSDefaultsScaleFactor() == nil);

        set(idiom, @YES);
        CHECK([UINSDefaultsUserInterfaceIdiomMac() isEqual:@YES] && isBoolean(UINSDefaultsUserInterfaceIdiomMac()) && UINSDefaultsScaleFactor() == nil);
        set(idiom, @0);
        CHECK([UINSDefaultsUserInterfaceIdiomMac() isEqual:@NO] && isBoolean(UINSDefaultsUserInterfaceIdiomMac()));
        set(idiom, @2);
        CHECK([UINSDefaultsUserInterfaceIdiomMac() isEqual:@YES]);
        set(idiom, @1.5);
        CHECK([UINSDefaultsUserInterfaceIdiomMac() isEqual:@YES]);
        set(idiom, @"0.77");
        CHECK([UINSDefaultsUserInterfaceIdiomMac() isEqual:@NO]);
        set(idiom, @"junk");
        CHECK([UINSDefaultsUserInterfaceIdiomMac() isEqual:@NO]);
        set(idiom, @"YES");
        CHECK([UINSDefaultsUserInterfaceIdiomMac() isEqual:@YES]);
        set(idiom, @[@1]);
        CHECK(UINSDefaultsUserInterfaceIdiomMac() == nil);
        set(idiom, nil);
        printf("%d passed, %d failed\n", passed, failed);
    }
    return failed != 0;
}
