// The constants FSKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <FSKit/FSKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

const FSDirectoryCookie FSDirectoryCookieInitial = 0;
const FSDirectoryVerifier FSDirectoryVerifierInitial = 0;
const NSErrorDomain _Nonnull FSKitErrorDomain = @"FSKitErrorDomain";
double FSKitVersionNumber = 1;
const unsigned char FSKitVersionString[];
const FSOperationID FSOperationIDUnspecified = 0;
