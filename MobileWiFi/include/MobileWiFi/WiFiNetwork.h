#ifndef MOBILEWIFI_NETWORK_H
#define MOBILEWIFI_NETWORK_H

#include <CoreFoundation/CoreFoundation.h>

CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/**
 * A network: an access point seen in a scan, the one a device is on, or one
 * made from a record. It carries a record (a dictionary), a password that
 * lives only as long as the object, and two dates.
 */
typedef const struct __WiFiNetwork *WiFiNetworkRef;

/**
 * Makes a network from a record. The record's keys include "SSID_STR" (the
 * name, a string), "SSID" (the name's bytes, data), "BSSID" (the access
 * point's address, a string), "CHANNEL", "RSSI", "AP_MODE" and
 * "CAPABILITIES" (numbers; the capability bits are those of an 802.11
 * beacon, where 0x10 means the network is protected), and "RSN_IE" and
 * "WPA_IE" (dictionaries describing the security suites, with the keys
 * "IE_KEY_RSN_MCIPHER", "IE_KEY_RSN_UCIPHERS" and "IE_KEY_RSN_AUTHSELS", or
 * the same with WPA in place of RSN). The caller releases the result.
 */
CF_EXPORT WiFiNetworkRef _Nullable WiFiNetworkCreate(CFAllocatorRef _Nullable allocator, CFDictionaryRef record);

/** A copy of the network's record, which the caller releases. */
CF_EXPORT CFDictionaryRef _Nullable WiFiNetworkCopyRecord(WiFiNetworkRef network);

/** The network's name, owned by the network; null when the record has none. */
CF_EXPORT CFStringRef _Nullable WiFiNetworkGetSSID(WiFiNetworkRef network);

/** Whether joining the network takes a password. */
CF_EXPORT Boolean WiFiNetworkRequiresPassword(WiFiNetworkRef network);

/** The password set on the network, which the caller releases, or null if none is set. */
CF_EXPORT CFStringRef _Nullable WiFiNetworkCopyPassword(WiFiNetworkRef network);

/** Sets the network's password. Returns true when it was stored. */
CF_EXPORT Boolean WiFiNetworkSetPassword(WiFiNetworkRef network, CFStringRef password);

/** Forgets the network's password. */
CF_EXPORT void WiFiNetworkRemovePassword(WiFiNetworkRef network);

/**
 * One of the network's dates, owned by the network, or null if it is not
 * set. Kind 0 is when the network was joined; kind 1 is a second date the
 * caller keeps, such as the last attempt.
 */
CF_EXPORT CFDateRef _Nullable WiFiNetworkGetAssociationDate(WiFiNetworkRef network, int kind);

/** Sets one of the network's dates; a null date clears it. */
CF_EXPORT void WiFiNetworkSetAssociationDate(WiFiNetworkRef network, int kind, CFDateRef _Nullable date);

CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED

#endif
