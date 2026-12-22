#pragma once
#include <os/availability.h>

#define kIONetworkInterfaceClass "IONetworkInterface"
#define kIONetworkData "IONetworkData"
#define kIOInterfaceType "IOInterfaceType"
#define kIOMaxTransferUnit "IOMaxTransferUnit"
#define kIOMediaAddressLength "IOMediaAddressLength"
#define kIOMediaHeaderLength "IOMediaHeaderLength"
#define kIOInterfaceFlags "IOInterfaceFlags"
#define kIOInterfaceExtraFlags "IOInterfaceExtraFlags"
#define kIOInterfaceUnit "IOInterfaceUnit"
#define kIOInterfaceState "IOInterfaceState"
#define kIOInterfaceNamePrefix "IOInterfaceNamePrefix"
#define kIOPrimaryInterface "IOPrimaryInterface"
#define kIOBuiltin "IOBuiltin"
#define kIOLocation "IOLocation"
#define kIONetworkNoBSDAttachKey "IONetworkNoBSDAttach"

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIONetworkInterfaceRegisteredState = 1,
    kIONetworkInterfaceOpenedState = 2,
    kIONetworkInterfaceDisabledState = 4
};

#ifdef __cplusplus
}
#endif
