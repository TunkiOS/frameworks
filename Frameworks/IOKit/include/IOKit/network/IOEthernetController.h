#pragma once
#include <os/availability.h>
#include <IOKit/network/IONetworkController.h>

#define kIOEthernetControllerClass "IOEthernetController"
#define kIOEthernetAddressSize 6
#define kIOEthernetMaxPacketSize 1518
#define kIOEthernetMinPacketSize 64
#define kIOEthernetCRCSize 4
#define kIOEthernetWakeOnLANFilterGroup "IOEthernetWakeOnLANFilterGroup"
#define kIOEthernetDisabledWakeOnLANFilterGroup "IOEthernetDisabledWakeOnLANFilterGroup"

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOEthernetWakeOnMagicPacket = 1,
    kIOEthernetWakeOnPacketAddressMatch = 2
};

#ifdef __cplusplus
}
#endif
