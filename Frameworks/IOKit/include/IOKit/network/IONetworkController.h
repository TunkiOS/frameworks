#pragma once
#include <os/availability.h>

#define kIONetworkControllerClass "IONetworkController"
#define kIOVendor "IOVendor"
#define kIOModel "IOModel"
#define kIORevision "IORevision"
#define kIOFeatures "IOFeatures"
#define kIOMediumDictionary "IOMediumDictionary"
#define kIODefaultMedium "IODefaultMedium"
#define kIOSelectedMedium "IOSelectedMedium"
#define kIOActiveMedium "IOActiveMedium"
#define kIOLinkSpeed "IOLinkSpeed"
#define kIOLinkStatus "IOLinkStatus"
#define kIOLinkData "IOLinkData"
#define kIOPacketFilters "IOPacketFilters"
#define kIOMACAddress "IOMACAddress"
#define kIOMaxPacketSize "IOMaxPacketSize"
#define kIOMinPacketSize "IOMinPacketSize"
#define kIONetworkFilterGroup "IONetworkFilterGroup"

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOPacketFilterUnicast = 1,
    kIOPacketFilterBroadcast = 2,
    kIOPacketFilterMulticast = 16,
    kIOPacketFilterMulticastAll = 32,
    kIOPacketFilterPromiscuous = 256,
    kIOPacketFilterPromiscuousAll = 512
};

enum {
    kIONetworkFeatureNoBSDWait = 1,
    kIONetworkFeatureHardwareVlan = 2,
    kIONetworkFeatureSoftwareVlan = 4,
    kIONetworkFeatureMultiPages = 8,
    kIONetworkFeatureTSOIPv4 = 16,
    kIONetworkFeatureTSOIPv6 = 32,
    kIONetworkFeatureTransmitCompletionStatus = 64,
    kIONetworkFeatureHWTimeStamp = 128,
    kIONetworkFeatureSWTimeStamp = 256,
    kIONetworkFeatureLRO = 512
};

#ifdef __cplusplus
}
#endif
