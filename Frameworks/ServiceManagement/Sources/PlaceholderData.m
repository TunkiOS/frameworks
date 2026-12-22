// The constants ServiceManagement exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <ServiceManagement/ServiceManagement.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");

NSString *const _Nonnull SMAppServiceErrorDomain = @"SMAppServiceErrorDomain";
const CFStringRef kSMDomainSystemLaunchd = CFSTR("kSMDomainSystemLaunchd");
const CFStringRef kSMDomainUserLaunchd = CFSTR("kSMDomainUserLaunchd");
const CFStringRef kSMErrorDomainFramework = CFSTR("kSMErrorDomainFramework");
const CFStringRef kSMErrorDomainIPC = CFSTR("kSMErrorDomainIPC");
const CFStringRef kSMErrorDomainLaunchd = CFSTR("kSMErrorDomainLaunchd");
