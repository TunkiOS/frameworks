#import <UIKitMacHelper/UIKitMacHelper.h>

__asm__(".linker_option \"-framework\", \"Foundation\"");

/// The value of a key in the user's defaults, if it is a number or text.
static id Setting(NSString *key) {
    id value = [NSUserDefaults.standardUserDefaults objectForKey:key];
    return [value isKindOfClass:NSNumber.class] || [value isKindOfClass:NSString.class] ? value : nil;
}

NSNumber *UINSDefaultsScaleFactor(void) {
    id value = Setting(@"iOSMacScaleFactor");
    return value ? @([value doubleValue]) : nil;
}

NSNumber *UINSDefaultsUserInterfaceIdiomMac(void) {
    id value = Setting(@"UIUserInterfaceIdiomMac");
    return value ? ([value boolValue] ? @YES : @NO) : nil;
}
