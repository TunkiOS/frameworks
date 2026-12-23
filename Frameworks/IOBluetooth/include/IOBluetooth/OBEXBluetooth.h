#pragma once
#include <os/availability.h>
#include <IOBluetooth/OBEX.h>
#include <IOBluetooth/IOBluetoothUserLib.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Makes a session with a service.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError IOBluetoothOBEXSessionCreateWithIOBluetoothSDPServiceRecordRef(IOBluetoothSDPServiceRecordRef inSDPServiceRef, OBEXSessionRef *outSessionRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Makes a session with a channel of a device.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError IOBluetoothOBEXSessionCreateWithIOBluetoothDeviceRefAndChannelNumber(IOBluetoothDeviceRef inDeviceRef, BluetoothRFCOMMChannelID inChannelID, OBEXSessionRef *outSessionRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Makes a session of a channel that another device opened.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError IOBluetoothOBEXSessionCreateWithIncomingIOBluetoothRFCOMMChannel(IOBluetoothRFCOMMChannelRef inRFCOMMChannelRef, OBEXSessionEventCallback inCallback, void *inUserRefCon, OBEXSessionRef *outSessionRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Called when a session has its channel.
typedef void (*IOBluetoothOBEXSessionOpenConnectionCallback)(OBEXSessionRef, OBEXError, void *);
/// Opens the channel of a session.
API_UNAVAILABLE(ios, watchos, tvos) OBEXError IOBluetoothOBEXSessionOpenTransportConnection(OBEXSessionRef inSessionRef, IOBluetoothOBEXSessionOpenConnectionCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#ifdef __cplusplus
}
#endif
