#import <SafariServices/SafariServices.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const SFErrorDomain = @"SFErrorDomain";
#if !TARGET_OS_OSX
NSString *const SFContentBlockerErrorDomain = @"SFErrorDomain";
#endif

@implementation SFContentBlockerManager

// There is no Safari whose extensions these could be. Apple's answers the same for an identifier that nobody has, and not on the main thread either.
+ (void)reloadContentBlockerWithIdentifier:(NSString *)identifier completionHandler:(void (^)(NSError *))completionHandler {
    if (!completionHandler) return;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ completionHandler([NSError errorWithDomain:SFErrorDomain code:SFErrorNoExtensionFound userInfo:nil]); });
}
+ (void)getStateOfContentBlockerWithIdentifier:(NSString *)identifier completionHandler:(void (^)(SFContentBlockerState *, NSError *))completionHandler {
    [self reloadContentBlockerWithIdentifier:identifier completionHandler:^(NSError *error) { completionHandler(nil, error); }];
}

@end

@implementation SFContentBlockerState
@end
