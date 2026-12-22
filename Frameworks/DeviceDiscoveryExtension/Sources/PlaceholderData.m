// The constants DeviceDiscoveryExtension exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <DeviceDiscoveryExtension/DeviceDiscoveryExtension.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Network\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

const DDDeviceProtocolString DDDeviceProtocolStringDIAL = @"DIAL";
const DDDeviceProtocolString _Nonnull DDDeviceProtocolStringInvalid = @"Invalid";
NSString *const _Nonnull DDErrorDomain = @"DDErrorDomain";
