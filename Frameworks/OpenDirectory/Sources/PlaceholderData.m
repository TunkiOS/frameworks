// The constants OpenDirectory exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <OpenDirectory/OpenDirectory.h>
#import <OpenDirectory/NSOpenDirectory.h>
#import <OpenDirectory/ODAttributeMap.h>
#import <OpenDirectory/ODConfiguration.h>
#import <OpenDirectory/ODContext.h>
#import <OpenDirectory/ODMappings.h>
#import <OpenDirectory/ODModuleEntry.h>
#import <OpenDirectory/ODNode.h>
#import <OpenDirectory/ODQuery.h>
#import <OpenDirectory/ODRecord.h>
#import <OpenDirectory/ODRecordMap.h>
#import <OpenDirectory/ODSession.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const ODFrameworkErrorDomain = @"com.apple.OpenDirectory";
NSString *const ODSessionProxyAddress = @"ProxyAddress";
NSString *const ODSessionProxyPassword = @"ProxyPassword";
NSString *const ODSessionProxyPort = @"ProxyPort";
NSString *const ODSessionProxyUsername = @"ProxyUsername";
NSString *const ODTrustTypeAnonymous = @"anonymous";
NSString *const ODTrustTypeJoined = @"joined";
NSString *const ODTrustTypeUsingCredentials = @"authenticated";
