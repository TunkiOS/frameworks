#import <RunningBoardServices/RunningBoardServices.h>

__asm__(".linker_option \"-framework\", \"Foundation\"");

NSErrorDomain const RBSAssertionErrorDomain = @"RBSAssertionErrorDomain";
NSString *const RBSAssertionErrorDomainKey = @"RBSAssertionDomain";
NSErrorDomain const RBSRequestErrorDomain = @"RBSRequestErrorDomain";
NSErrorDomain const RBSServiceErrorDomain = @"RBSServiceErrorDomain";
