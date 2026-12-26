/*
 * The media a network interface can use, as ifconfig(8) shows them: a number
 * with the network's type, the cable or radio, options that depend on the
 * type and some that do not, and which of several transceivers.
 */
#ifndef _SYSROOT_NET_IF_MEDIA_H
#define _SYSROOT_NET_IF_MEDIA_H

/* The type of network. */
#define IFM_ETHER 0x20
#define IFM_TOKEN 0x40
#define IFM_FDDI 0x60
#define IFM_IEEE80211 0x80

/* Any type: chosen by itself, by hand, or nothing. */
#define IFM_AUTO 0
#define IFM_MANUAL 1
#define IFM_NONE 2

/* Any type: how it is used. */
#define IFM_FDX 0x100000
#define IFM_HDX 0x200000
#define IFM_FLOW 0x400000
#define IFM_EEE 0x800000
#define IFM_FLAG0 0x1000000
#define IFM_FLAG1 0x2000000
#define IFM_FLAG2 0x4000000
#define IFM_LOOP 0x8000000

/* The parts of the number. The cable's has five bits, and four more above
 * the options since there are more kinds than those can tell. */
#define IFM_NMASK 0xe0
#define IFM_TMASK_COMPAT 0x1f
#define IFM_TMASK_EXT 0xf0000
#define IFM_TMASK_EXT_SHIFT 11
#define IFM_TMASK (IFM_TMASK_COMPAT | IFM_TMASK_EXT)
#define IFM_OMASK 0xff00
#define IFM_GMASK 0xff00000
#define IFM_IMASK 0xf0000000
#define IFM_ISHIFT 28
#define IFM_INST_MAX (IFM_IMASK >> IFM_ISHIFT)
#define IFM_TYPE(media) ((media) & IFM_NMASK)
#define IFM_SUBTYPE(media) ((media) & IFM_TMASK)
#define IFM_TYPE_OPTIONS(media) ((media) & IFM_OMASK)
#define IFM_OPTIONS(media) ((media) & (IFM_OMASK | IFM_GMASK))
#define IFM_INST(media) (((media) & IFM_IMASK) >> IFM_ISHIFT)
#define IFM_MAKEWORD(type, subtype, options, instance) \
    ((type) | (subtype) | (options) | ((instance) << IFM_ISHIFT))

/* The cable's part from its number in a row, whose higher bits go above. */
#define IFM_X(number) (((number) & IFM_TMASK_COMPAT) | (((number) & 0x1e0) << IFM_TMASK_EXT_SHIFT))
#define IFM_X_SUBTYPE(number) IFM_X(number)

/* Ethernet, to 10 gigabits a second. */
#define IFM_10_T 3
#define IFM_10_2 4
#define IFM_10_5 5
#define IFM_100_TX 6
#define IFM_100_FX 7
#define IFM_100_T4 8
#define IFM_100_VG 9
#define IFM_100_T2 10
#define IFM_1000_SX 11
#define IFM_10_STP 12
#define IFM_10_FL 13
#define IFM_1000_LX 14
#define IFM_1000_CX 15
#define IFM_1000_T 16
#define IFM_HPNA_1 17
#define IFM_10G_SR 18
#define IFM_10G_LR 19
#define IFM_10G_CX4 20
#define IFM_10G_T 21
#define IFM_2500_T 22
#define IFM_5000_T 23
#define IFM_OTHER 31

/* Wi-Fi: rates of IEEE 802.11 and 802.11b, and a network without a base. */
#define IFM_IEEE80211_FH1 3
#define IFM_IEEE80211_FH2 4
#define IFM_IEEE80211_DS2 5
#define IFM_IEEE80211_DS5 6
#define IFM_IEEE80211_DS11 7
#define IFM_IEEE80211_DS1 8
#define IFM_IEEE80211_DS22 9
#define IFM_IEEE80211_ADHOC 0x100

/* What an interface tells of its link: that it can, that there is one, and
 * that it is on the network it slept on. */
#define IFM_AVALID 0x1
#define IFM_ACTIVE 0x2
#define IFM_WAKESAMENET 0x4

/* A name for one of the numbers above. */
struct ifmedia_description {
    int ifmt_word;
    const char *ifmt_string;
};

#endif
