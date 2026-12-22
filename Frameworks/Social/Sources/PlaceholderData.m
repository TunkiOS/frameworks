// The constants Social exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <Social/Social.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const SLServiceTypeFacebook = @"com.apple.social.facebook";
NSString *const SLServiceTypeLinkedIn = @"com.apple.social.linkedin";
NSString *const SLServiceTypeSinaWeibo = @"com.apple.social.sinaweibo";
NSString *const SLServiceTypeTencentWeibo = @"com.apple.social.tencentweibo";
NSString *const SLServiceTypeTwitter = @"com.apple.social.twitter";
