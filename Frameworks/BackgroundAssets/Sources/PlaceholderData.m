// The constants BackgroundAssets exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <BackgroundAssets/BackgroundAssets.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

const NSErrorUserInfoKey BAAssetPackIdentifierErrorKey = @"BAAssetPackIdentifier";
const BADownloaderPriority BADownloaderPriorityDefault = 0;
const BADownloaderPriority BADownloaderPriorityMax = 1000;
const BADownloaderPriority BADownloaderPriorityMin = -1000;
NSString *const BAErrorDomain = @"BAErrorDomain";
const NSErrorUserInfoKey BAFailuresErrorKey = @"BAFailures";
const NSErrorDomain BAManagedErrorDomain = @"BAManagedErrorDomain";
const NSErrorUserInfoKey BASuccessesErrorKey = @"BASuccesses";
