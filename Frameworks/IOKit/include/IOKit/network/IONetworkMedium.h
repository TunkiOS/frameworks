#pragma once
#include <os/availability.h>
#include <net/if_media.h>

typedef UInt32 IOMediumType;

#define kIOMediumType "Type"
#define kIOMediumFlags "Flags"
#define kIOMediumSpeed "Speed"
#define kIOMediumIndex "Index"

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOMediumEthernet = 32,
    kIOMediumEthernetAuto = (0 | 32),
    kIOMediumEthernetManual = (1 | 32),
    kIOMediumEthernetNone = (2 | 32),
    kIOMediumEthernet10BaseT = (3 | 32),
    kIOMediumEthernet10Base2 = (4 | 32),
    kIOMediumEthernet10Base5 = (5 | 32),
    kIOMediumEthernet100BaseTX = (6 | 32),
    kIOMediumEthernet100BaseFX = (7 | 32),
    kIOMediumEthernet100BaseT4 = (8 | 32),
    kIOMediumEthernet100BaseVG = (9 | 32),
    kIOMediumEthernet100BaseT2 = (10 | 32),
    kIOMediumEthernet1000BaseSX = (11 | 32),
    kIOMediumEthernet10BaseSTP = (12 | 32),
    kIOMediumEthernet10BaseFL = (13 | 32),
    kIOMediumEthernet1000BaseLX = (14 | 32),
    kIOMediumEthernet1000BaseCX = (15 | 32),
    kIOMediumEthernet1000BaseTX = (16 | 32),
    kIOMediumEthernet1000BaseT = (16 | 32),
    kIOMediumEthernetHomePNA1 = (17 | 32),
    kIOMediumEthernet10GBaseSR = (18 | 32),
    kIOMediumEthernet10GBaseLR = (19 | 32),
    kIOMediumEthernet10GBaseCX4 = (20 | 32),
    kIOMediumEthernet10GBaseT = (21 | 32),
    kIOMediumEthernet2500BaseT = (22 | 32),
    kIOMediumEthernet5000BaseT = (23 | 32)
};

enum {
    kIOMediumIEEE80211 = 128,
    kIOMediumIEEE80211Auto = (0 | 128),
    kIOMediumIEEE80211Manual = (1 | 128),
    kIOMediumIEEE80211None = (2 | 128),
    kIOMediumIEEE80211FH1 = (3 | 128),
    kIOMediumIEEE80211FH2 = (4 | 128),
    kIOMediumIEEE80211DS2 = (5 | 128),
    kIOMediumIEEE80211DS5 = (6 | 128),
    kIOMediumIEEE80211DS11 = (7 | 128),
    kIOMediumIEEE80211DS1 = (8 | 128),
    kIOMediumIEEE80211OptionAdhoc = 256
};

enum {
    kIOMediumOptionFullDuplex = 1048576,
    kIOMediumOptionHalfDuplex = 2097152,
    kIOMediumOptionFlowControl = 4194304,
    kIOMediumOptionEEE = 8388608,
    kIOMediumOptionFlag0 = 16777216,
    kIOMediumOptionFlag1 = 33554432,
    kIOMediumOptionFlag2 = 67108864,
    kIOMediumOptionLoopback = 134217728
};

enum {
    kIONetworkLinkValid = 1,
    kIONetworkLinkActive = 2,
    kIONetworkLinkNoNetworkChange = 4
};

#ifdef __cplusplus
}
#endif
