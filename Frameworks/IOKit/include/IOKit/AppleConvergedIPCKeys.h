#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern enum {
    kACIPCUserClientOpen,
    kACIPCUserClientClose,
    kACIPCUserClientWrite,
    kACIPCUserClientRead,
    kACIPCUserClientSendImage,
    kACIPCUserClientRegisterRead,
    kACIPCUserClientAbortChannel,
    kACIPCUserClientStartChannel,
    kACIPCUserClientNumCommands
} AppleConvergedIPCUserClientCommands;

extern enum {
    kACIPCControlUserClientOpen,
    kACIPCControlUserClientClose,
    kACIPCControlUserClientLogRead,
    kACIPCControlUserClientLoggerTune,
    kACIPCControlUserClientForceDoorbellFlush,
    kACIPCControlUserClientSetInterposerId,
    kACIPCControlUserClientNumCommands
} AppleConvergedIPCControlUserClientCommands;

extern enum {
    kACIPCLoggerKnobSubsystemInterface
} AppleConvergedIPCLoggerKnobSubsystems;

extern enum {
    kACIPCLoggerKnobInterfaceFlavorLogBinary
} AppleConvergedIPCLoggerKnobInterfaceFlavors;

#ifdef __cplusplus
}
#endif
