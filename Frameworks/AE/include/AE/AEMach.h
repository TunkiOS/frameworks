#pragma once
#include <os/availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyReplyPortAttr = 'repp'
};
#else

enum {
    keyReplyPortAttr = 'repp'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    typeReplyPortAttr = keyReplyPortAttr
};
#else

enum {
    typeReplyPortAttr = keyReplyPortAttr
};
#endif
extern mach_port_t AEGetRegisteredMachPort(void) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEDecodeMessage(mach_msg_header_t *header, AppleEvent *event, AppleEvent *reply) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEProcessMessage(mach_msg_header_t *header) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AESendMessage(const AppleEvent *event, AppleEvent *reply, AESendMode sendMode, long timeOutInTicks) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
