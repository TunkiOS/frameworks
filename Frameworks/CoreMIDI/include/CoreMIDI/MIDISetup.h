/*
 * Changes to the set of devices: adding and removing the devices, entities
 * and endpoints a program owns. Drivers and the serial-port calls of old
 * releases are not part of this implementation's working surface.
 */
#ifndef __MIDISetup_h__
#define __MIDISetup_h__
#ifndef __MIDIServices_h__
#include <CoreMIDI/MIDIServices.h>
#endif
CF_ASSUME_NONNULL_BEGIN
#ifdef __cplusplus
extern "C" {
#endif
/** A handle to a saved arrangement of devices; no longer in use. */
typedef MIDIObjectRef MIDISetupRef;
/** Creates an empty setup; no longer supported. */
extern OSStatus
MIDISetupCreate(	MIDISetupRef *outSetup )					API_DEPRECATED("No longer supported", macos(10.0, 10.6)) MIDI_API_UNAVAILABLE_NON_MACOS;
/** Disposes of a setup; no longer supported. */
extern OSStatus
MIDISetupDispose(	MIDISetupRef setup )						API_DEPRECATED("No longer supported", macos(10.0, 10.6)) MIDI_API_UNAVAILABLE_NON_MACOS;
/** Makes a setup current; no longer supported. */
extern OSStatus
MIDISetupInstall(	MIDISetupRef setup )						API_DEPRECATED("No longer supported", macos(10.0, 10.6)) MIDI_API_UNAVAILABLE_NON_MACOS;
/** Reads the current setup; no longer supported. */
extern OSStatus
MIDISetupGetCurrent(	MIDISetupRef *outSetup )				API_DEPRECATED("No longer supported", macos(10.0, 10.6)) MIDI_API_UNAVAILABLE_NON_MACOS;
/** Converts a setup to data; no longer supported. */
extern OSStatus
MIDISetupToData(	MIDISetupRef	setup,
					CFDataRef __nullable * __nonnull outData )	API_DEPRECATED("No longer supported", macos(10.0, 10.6)) MIDI_API_UNAVAILABLE_NON_MACOS;
/** Makes a setup from data; no longer supported. */
extern OSStatus
MIDISetupFromData(	CFDataRef 		data,
					MIDISetupRef *	outSetup)					API_DEPRECATED("No longer supported", macos(10.0, 10.6)) MIDI_API_UNAVAILABLE_NON_MACOS;
/** Adds an entity with the given number of sources and destinations to a device, speaking the given protocol. */
extern OSStatus
MIDIDeviceNewEntity(MIDIDeviceRef device, CFStringRef name, MIDIProtocolID protocol,
					Boolean embedded, ItemCount numSourceEndpoints,
					ItemCount numDestinationEndpoints, MIDIEntityRef *newEntity)
															API_AVAILABLE(macos(11.0), ios(14.0)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;
/** Adds an entity with the given number of sources and destinations to a device. */
extern OSStatus
MIDIDeviceAddEntity(MIDIDeviceRef device, CFStringRef name,
					Boolean embedded, ItemCount numSourceEndpoints,
					ItemCount numDestinationEndpoints, MIDIEntityRef *newEntity)
				API_DEPRECATED_WITH_REPLACEMENT("MIDIDeviceNewEntity", macos(10.0, API_TO_BE_DEPRECATED), ios(4.2, API_TO_BE_DEPRECATED)) API_UNAVAILABLE(tvos, watchos);
/** Removes an entity from a device. */
extern OSStatus
MIDIDeviceRemoveEntity(MIDIDeviceRef device, MIDIEntityRef entity)
																API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);
/** Changes the number of sources and destinations an entity has. */
extern OSStatus
MIDIEntityAddOrRemoveEndpoints(MIDIEntityRef entity, ItemCount numSourceEndpoints,
					ItemCount numDestinationEndpoints)			API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);
/** Adds a device to the system. */
extern OSStatus
MIDISetupAddDevice(		MIDIDeviceRef device )					API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);
/** Removes a device from the system. */
extern OSStatus
MIDISetupRemoveDevice(	MIDIDeviceRef device )				API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);
/** Adds an external device to the system. */
extern OSStatus
MIDISetupAddExternalDevice(	MIDIDeviceRef device )			API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);
/** Removes an external device from the system. */
extern OSStatus
MIDISetupRemoveExternalDevice( MIDIDeviceRef device )		API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);
/** Names the driver that owns a serial port; no longer supported. */
extern OSStatus
MIDIGetSerialPortOwner(	CFStringRef			portName,
						CFStringRef __nullable * __nonnull outDriverName )	API_DEPRECATED("No longer supported", macos(10.1, 10.6)) MIDI_API_UNAVAILABLE_NON_MACOS;
/** Gives a serial port to a driver; no longer supported. */
extern OSStatus
MIDISetSerialPortOwner(	CFStringRef			portName,
						CFStringRef			driverName )	API_DEPRECATED("No longer supported", macos(10.1, 10.6)) MIDI_API_UNAVAILABLE_NON_MACOS;
/** Lists the drivers that can own serial ports; no longer supported. */
extern OSStatus
MIDIGetSerialPortDrivers(	CFArrayRef __nullable * __nonnull outDriverNames )	API_DEPRECATED("No longer supported", macos(10.1, 10.6)) MIDI_API_UNAVAILABLE_NON_MACOS;
/** Creates an external device, one that stands for hardware connected to the computer rather than hardware the computer has. */
extern OSStatus
MIDIExternalDeviceCreate(CFStringRef name, CFStringRef manufacturer,
							CFStringRef model, MIDIDeviceRef *outDevice)
															API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);
#ifdef __cplusplus
}
#endif
CF_ASSUME_NONNULL_END
#endif
