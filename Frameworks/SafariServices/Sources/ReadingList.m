#include <TargetConditionals.h>
#if !TARGET_OS_OSX
#import <SafariServices/SafariServices.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

NSString *const SSReadingListErrorDomain = @"SSReadingListErrorDomain";
NSString *const SFAuthenticationErrorDomain = @"com.apple.SafariServices.Authentication";

@implementation SSReadingList

+ (SSReadingList *)defaultReadingList { return nil; }
+ (BOOL)supportsURL:(NSURL *)URL { return [@[@"http", @"https"] containsObject:URL.scheme.lowercaseString ?: @""]; }
- (BOOL)addReadingListItemWithURL:(NSURL *)URL title:(NSString *)title previewText:(NSString *)previewText error:(NSError **)error {
    if (error) *error = [NSError errorWithDomain:SSReadingListErrorDomain code:SSReadingListErrorURLSchemeNotAllowed userInfo:nil];
    return NO;
}

@end

@implementation SFAuthenticationSession

- (instancetype)initWithURL:(NSURL *)URL callbackURLScheme:(NSString *)callbackURLScheme completionHandler:(SFAuthenticationCompletionHandler)completionHandler {
    return [super init];
}
- (BOOL)start { return NO; }
- (void)cancel {}

@end
#endif
