// The constants MailKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <MailKit/MailKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

const NSErrorDomain MEComposeSessionErrorDomain = @"MEComposeSessionErrorDomain";
const NSErrorDomain MEMessageSecurityErrorDomain = @"MEMessageSecurityErrorDomain";
