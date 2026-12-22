#pragma once
#include <os/availability.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/graphics/IOFramebufferShared.h>
#include <IOKit/graphics/IOGraphicsInterface.h>

#ifdef __cplusplus
extern "C" {
#endif

extern kern_return_t IOFramebufferOpen(io_service_t service, task_port_t owningTask, unsigned int type, io_connect_t *connect);

enum {
    kIODisplayMatchingInfo = 256,
    kIODisplayOnlyPreferredName = 512,
    kIODisplayNoProductName = 1024
};
CFDictionaryRef IODisplayCreateInfoDictionary(io_service_t framebuffer, IOOptionBits options);
SInt32 IODisplayMatchDictionaries(CFDictionaryRef matching1, CFDictionaryRef matching2, IOOptionBits options);
io_service_t IODisplayForFramebuffer(io_service_t framebuffer, IOOptionBits options);
IOReturn IODisplaySetParameters(io_service_t service, IOOptionBits options, CFDictionaryRef params);
IOReturn IODisplaySetFloatParameter(io_service_t service, IOOptionBits options, CFStringRef parameterName, float value);
IOReturn IODisplaySetIntegerParameter(io_service_t service, IOOptionBits options, CFStringRef parameterName, SInt32 value);
IOReturn IODisplayCopyParameters(io_service_t service, IOOptionBits options, CFDictionaryRef *params);
IOReturn IODisplayCopyFloatParameters(io_service_t service, IOOptionBits options, CFDictionaryRef *params);
IOReturn IODisplayGetFloatParameter(io_service_t service, IOOptionBits options, CFStringRef parameterName, float *value);
IOReturn IODisplayGetIntegerRangeParameter(io_service_t service, IOOptionBits options, CFStringRef parameterName, SInt32 *value, SInt32 *min, SInt32 *max);
IOReturn IODisplayCommitParameters(io_service_t service, IOOptionBits options);

#ifdef __cplusplus
}
#endif
