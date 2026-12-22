// Placeholder bodies for what Social declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Social/Social.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Social: %s is not implemented\n", name);
    abort();
}


@implementation SLComposeServiceViewController
- (void)presentationAnimationDidFinish { Stop(__func__); }
- (NSTextView *)textView { Stop(__func__); }
- (NSString *)contentText { Stop(__func__); }
- (NSString *)placeholder { Stop(__func__); }
- (void)setPlaceholder:(NSString *)value { Stop(__func__); }
- (void)didSelectPost { Stop(__func__); }
- (void)didSelectCancel { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (BOOL)isContentValid { Stop(__func__); }
- (void)validateContent { Stop(__func__); }
- (NSNumber *)charactersRemaining { Stop(__func__); }
- (void)setCharactersRemaining:(NSNumber *)value { Stop(__func__); }
@end

@implementation SLRequest
+ (SLRequest *)requestForServiceType:(NSString *)serviceType requestMethod:(SLRequestMethod)requestMethod URL:(NSURL *)url parameters:(NSDictionary *)parameters { Stop(__func__); }
- (ACAccount *)account { Stop(__func__); }
- (void)setAccount:(ACAccount *)value { Stop(__func__); }
- (SLRequestMethod)requestMethod { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (NSDictionary *)parameters { Stop(__func__); }
- (void)addMultipartData:(NSData *)data withName:(NSString *)name type:(NSString *)type filename:(NSString *)filename { Stop(__func__); }
- (void)addMultipartData:(NSData *)data withName:(NSString *)name type:(NSString *)type { Stop(__func__); }
- (NSURLRequest *)preparedURLRequest { Stop(__func__); }
- (void)performRequestWithHandler:(SLRequestHandler)handler { Stop(__func__); }
@end
