// The exported interface that stands for the protocol below others, such as a tunnel. The header declares it as a constant, so the
// variable has a name of its own here, and is filled when the library is loaded.
#import <Foundation/Foundation.h>

extern CFTypeRef SCKMakeIPv4Interface(void);
CFTypeRef SCKIPv4Interface __asm__("_kSCNetworkInterfaceIPv4") = NULL;

__attribute__((constructor)) static void MakeInterface(void) { SCKIPv4Interface = SCKMakeIPv4Interface(); }
