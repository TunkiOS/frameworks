#pragma once
#include <os/availability.h>

#define kIONetworkStackUserCommandKey "IONetworkStackUserCommand"
#define kIONetworkStackUserCommand "IONetworkStackUserCommand"

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIONetworkStackRegisterInterfaceWithUnit = 0,
    kIONetworkStackRegisterInterfaceWithLowestUnit = 1,
    kIONetworkStackRegisterInterfaceAll = 2
};

#ifdef __cplusplus
}
#endif
