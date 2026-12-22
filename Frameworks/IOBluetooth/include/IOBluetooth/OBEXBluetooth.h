#pragma once
#include <os/availability.h>
#include <IOBluetooth/OBEX.h>
#include <IOBluetooth/IOBluetoothUserLib.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, watchos, tvos) OBEXError IOBluetoothOBEXSessionCreateWithIOBluetoothSDPServiceRecordRef(IOBluetoothSDPServiceRecordRef inSDPServiceRef, OBEXSessionRef *outSessionRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError IOBluetoothOBEXSessionCreateWithIOBluetoothDeviceRefAndChannelNumber(IOBluetoothDeviceRef inDeviceRef, BluetoothRFCOMMChannelID inChannelID, OBEXSessionRef *outSessionRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
API_UNAVAILABLE(ios, watchos, tvos) OBEXError IOBluetoothOBEXSessionCreateWithIncomingIOBluetoothRFCOMMChannel(IOBluetoothRFCOMMChannelRef inRFCOMMChannelRef, OBEXSessionEventCallback inCallback, void *inUserRefCon, OBEXSessionRef *outSessionRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef void (*IOBluetoothOBEXSessionOpenConnectionCallback)(OBEXSessionRef, OBEXError, void *);
API_UNAVAILABLE(ios, watchos, tvos) OBEXError IOBluetoothOBEXSessionOpenTransportConnection(OBEXSessionRef inSessionRef, IOBluetoothOBEXSessionOpenConnectionCallback inCallback, void *inUserRefCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#ifdef __cplusplus
}
#endif
