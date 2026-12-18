/*
 * The core of the MIDI interface: clients, ports, devices, entities and
 * endpoints, the properties of those objects, and sending and receiving
 * MIDI data as packet lists (MIDI 1.0 bytes) and event lists (Universal
 * MIDI Packets).
 */
#ifndef __MIDIServices_h__
#define __MIDIServices_h__

#pragma mark    Includes
#include <Availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <stddef.h>

#define MIDI_API_UNAVAILABLE_NON_MACOS       \
	__OS_AVAILABILITY(bridgeos, unavailable) \
	__OS_AVAILABILITY(ios, unavailable)      \
	__OS_AVAILABILITY(tvos, unavailable)     \
	__OS_AVAILABILITY(watchos, unavailable)

CF_ASSUME_NONNULL_BEGIN

#ifdef __cplusplus

extern "C" {

#endif

#if defined(__has_attribute) && __has_attribute(nonblocking)
#  ifdef __cplusplus
#    define MIDI_REALTIME_API [[clang::nonblocking]]
#  else
#    define MIDI_REALTIME_API __attribute__((nonblocking))
#  endif

#else
#    define MIDI_REALTIME_API

#endif

#pragma mark	Error Constants

/** The errors the MIDI functions report. */
CF_ENUM(OSStatus) {
	/** The client reference is not valid. */
	kMIDIInvalidClient		= -10830,
	/** The port reference is not valid. */
	kMIDIInvalidPort		= -10831,
	/** The operation does not apply to this kind of endpoint. */
	kMIDIWrongEndpointType	= -10832,
	/** The port is not connected to that source. */
	kMIDINoConnection		= -10833,
	/** No such endpoint. */
	kMIDIUnknownEndpoint	= -10834,
	/** The object has no such property. */
	kMIDIUnknownProperty	= -10835,
	/** The property has a different type. */
	kMIDIWrongPropertyType	= -10836,
	/** There is no current setup. */
	kMIDINoCurrentSetup		= -10837,
	/** Sending a message to the MIDI server failed. */
	kMIDIMessageSendErr		= -10838,
	/** The MIDI server could not start. */
	kMIDIServerStartErr		= -10839,
	/** A setup could not be read. */
	kMIDISetupFormatErr		= -10840,
	/** The call was made from the wrong thread. */
	kMIDIWrongThread		= -10841,
	/** No such object. */
	kMIDIObjectNotFound		= -10842,
	/** The unique identifier is already in use. */
	kMIDIIDNotUnique		= -10843,
	/** The operation is not permitted. */
	kMIDINotPermitted       = -10844,
	/** An error with no better name. */
	kMIDIUnknownError		= -10845
};

#pragma mark	Types

/** A handle to any object the MIDI system tracks: a client, port, device, entity or endpoint. */
typedef UInt32 MIDIObjectRef;

/** A handle to a client, a program's connection to the MIDI system. */
typedef MIDIObjectRef MIDIClientRef;

/** A handle to an input or output port of a client. */
typedef MIDIObjectRef MIDIPortRef;

/** A handle to a device, such as a keyboard or an interface. */
typedef MIDIObjectRef MIDIDeviceRef;

/** A handle to an entity, a group of endpoints that work together as one function of a device. */
typedef MIDIObjectRef MIDIEntityRef;

/** A handle to an endpoint, a source or destination of MIDI data. */
typedef MIDIObjectRef MIDIEndpointRef;

/** A time on the host clock, in the units the system counts; zero means now. */
typedef UInt64							MIDITimeStamp;

/** What kind of object a handle refers to. */
typedef CF_ENUM(SInt32, MIDIObjectType) {
	/** Some other kind of object. */
	kMIDIObjectType_Other				= -1,
	/** A device. */
	kMIDIObjectType_Device				= 0,
	/** An entity. */
	kMIDIObjectType_Entity				= 1,
	/** A source. */
	kMIDIObjectType_Source				= 2,
	/** A destination. */
	kMIDIObjectType_Destination			= 3,
	/** An external device. */
	kMIDIObjectType_ExternalDevice		= 0x10 | kMIDIObjectType_Device,
	/** An entity of an external device. */
	kMIDIObjectType_ExternalEntity		= 0x10 | kMIDIObjectType_Entity,
	/** A source of an external device. */
	kMIDIObjectType_ExternalSource		= 0x10 | kMIDIObjectType_Source,
	/** A destination of an external device. */
	kMIDIObjectType_ExternalDestination	= 0x10 | kMIDIObjectType_Destination
};

static const MIDIObjectType kMIDIObjectType_ExternalMask		= (MIDIObjectType)0x10;

/** An identifier that stays the same for an object between runs. */
typedef SInt32							MIDIUniqueID;

/** The value that is never a valid unique identifier. */
CF_ENUM(MIDIUniqueID) {
	/** No identifier. */
	kMIDIInvalidUniqueID = 0
};

/** Which version of the MIDI protocol an endpoint or port speaks. */
typedef CF_ENUM(SInt32, MIDIProtocolID) {
	/** MIDI 1.0 messages. */
	kMIDIProtocol_1_0 = 1,
	/** MIDI 2.0 messages. */
	kMIDIProtocol_2_0 = 2,
};

/** A list of timestamped Universal MIDI Packet events. */
typedef struct MIDIEventList			MIDIEventList;

/** A list of timestamped MIDI 1.0 byte packets. */
typedef struct MIDIPacketList			MIDIPacketList;

/** A request to send a long system exclusive message in the background. */
typedef struct MIDISysexSendRequest		MIDISysexSendRequest;

/** A request to send a long system exclusive message, given as Universal MIDI Packet words, in the background. */
typedef struct MIDISysexSendRequestUMP MIDISysexSendRequestUMP;

/** The header every setup-change notification starts with. */
typedef struct MIDINotification			MIDINotification;

#pragma mark	Callback Functions

/** Called when the MIDI setup changes. */
typedef void
(*MIDINotifyProc)(const MIDINotification *message, void * __nullable refCon);

/** A block called when the MIDI setup changes. */
typedef void
(^MIDINotifyBlock)(const MIDINotification *message);

/** A block called with incoming events as Universal MIDI Packets. */
typedef void
(^MIDIReceiveBlock)(const MIDIEventList *evtlist, void * __nullable srcConnRefCon)
	MIDI_REALTIME_API;

/** Called with incoming MIDI 1.0 packets. */
typedef void
(*MIDIReadProc)(const MIDIPacketList *pktlist, void * __nullable readProcRefCon,
	void * __nullable srcConnRefCon)
		MIDI_REALTIME_API
		API_DEPRECATED("use MIDIReceiveBlock and MIDIEventLists", macos(10.0, API_TO_BE_DEPRECATED), ios(4.2, API_TO_BE_DEPRECATED)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;

/** A block called with incoming MIDI 1.0 packets. */
typedef void
(^MIDIReadBlock)(const MIDIPacketList *pktlist, void * __nullable srcConnRefCon)
	MIDI_REALTIME_API
	API_DEPRECATED("use MIDIReceiveBlock and MIDIEventLists", macos(10.11, API_TO_BE_DEPRECATED), ios(9.0, API_TO_BE_DEPRECATED)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;

/** Called when a system exclusive send request is complete. */
typedef void
(*MIDICompletionProc)(MIDISysexSendRequest *request);

/** Called when a Universal MIDI Packet system exclusive send request is complete. */
typedef void (*MIDICompletionProcUMP)(MIDISysexSendRequestUMP* request);

#pragma mark	Structures
#pragma pack(push, 4)
	struct MIDIEventPacket
	{
		MIDITimeStamp timeStamp;
		UInt32 wordCount;
		UInt32 words[64];
	};

/** One timestamped Universal MIDI Packet message, up to 64 words. */
typedef struct MIDIEventPacket		MIDIEventPacket;

/** The layout of an event list. */
struct MIDIEventList
{
	MIDIProtocolID protocol;
	UInt32 numPackets;
	MIDIEventPacket packet[1];
};

/** A list of timestamped Universal MIDI Packet events. */
typedef struct MIDIEventList MIDIEventList;

/** One timestamped MIDI 1.0 message, or several complete ones. */
struct MIDIPacket
{
	MIDITimeStamp		timeStamp;
	UInt16				length;
	Byte				data[256];
};

/** A packet of MIDI 1.0 bytes. */
typedef struct MIDIPacket			MIDIPacket;

/** The layout of a packet list. */
struct MIDIPacketList
{
	UInt32  			numPackets;
	MIDIPacket  		packet[1];
};
#pragma pack(pop)

/** The layout of a system exclusive send request. */
struct MIDISysexSendRequest
{
	MIDIEndpointRef		destination;
	const Byte *  		data;
	UInt32				bytesToSend;
	Boolean				complete;
	Byte				reserved[3];
	MIDICompletionProc 	completionProc;
	void * __nullable	completionRefCon;
};

/** The layout of a Universal MIDI Packet system exclusive send request. */
struct MIDISysexSendRequestUMP
{
	MIDIEndpointRef destination;
	UInt32* words;
	UInt32 wordsToSend;
	Boolean complete;
	MIDICompletionProcUMP completionProc;
	void* __nullable completionRefCon;
};

/** The kinds of notification a client can receive. */
typedef CF_ENUM(SInt32, MIDINotificationMessageID) {
	/** Something in the setup changed; look again. */
	kMIDIMsgSetupChanged			= 1,
	/** An object was added. */
	kMIDIMsgObjectAdded				= 2,
	/** An object was removed. */
	kMIDIMsgObjectRemoved			= 3,
	/** A property of an object changed. */
	kMIDIMsgPropertyChanged			= 4,
	/** A thru connection was added, changed or removed. */
	kMIDIMsgThruConnectionsChanged	= 5,
	/** The owner of a serial port changed. */
	kMIDIMsgSerialPortOwnerChanged	= 6,
	/** A driver reported an error. */
	kMIDIMsgIOError					= 7,
	/** The first value reserved for the implementation. */
	kMIDIMsgInternalStart API_UNAVAILABLE(macos) = 0x1000,
};

/** The layout of the notification header. */
struct MIDINotification
{
	MIDINotificationMessageID	messageID;
	UInt32						messageSize;
};

/** Describes an object that was added or removed. */
struct MIDIObjectAddRemoveNotification
{
	MIDINotificationMessageID	messageID;
	UInt32						messageSize;
	MIDIObjectRef				parent;
	MIDIObjectType				parentType;
	MIDIObjectRef				child;
	MIDIObjectType				childType;
};

/** The type of an add or remove notification. */
typedef struct MIDIObjectAddRemoveNotification MIDIObjectAddRemoveNotification;

/** Describes a property that changed. */
struct MIDIObjectPropertyChangeNotification
{
	MIDINotificationMessageID	messageID;
	UInt32						messageSize;
	MIDIObjectRef				object;
	MIDIObjectType				objectType;
	CFStringRef					propertyName;
};

/** The type of a property change notification. */
typedef struct MIDIObjectPropertyChangeNotification MIDIObjectPropertyChangeNotification;

/** Describes an error a driver reported. */
struct MIDIIOErrorNotification
{
	MIDINotificationMessageID	messageID;
	UInt32						messageSize;
	MIDIDeviceRef				driverDevice;
	OSStatus					errorCode;
};

/** The type of an I/O error notification. */
typedef struct MIDIIOErrorNotification MIDIIOErrorNotification;

/** The name of an object. */
extern const CFStringRef	kMIDIPropertyName					API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The maker of a device. */
extern const CFStringRef	kMIDIPropertyManufacturer			API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The model of a device. */
extern const CFStringRef	kMIDIPropertyModel					API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The unique identifier of an object. */
extern const CFStringRef	kMIDIPropertyUniqueID				API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The device identifier used in system exclusive messages. */
extern const CFStringRef	kMIDIPropertyDeviceID				API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** A bit set of the channels an object receives on. */
extern const CFStringRef	kMIDIPropertyReceiveChannels		API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** A bit set of the channels an object transmits on. */
extern const CFStringRef	kMIDIPropertyTransmitChannels		API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The fastest rate, in bytes per second, at which a device accepts system exclusive data. */
extern const CFStringRef	kMIDIPropertyMaxSysExSpeed			API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** How far ahead of time, in microseconds, a destination wants events to be scheduled. */
extern const CFStringRef	kMIDIPropertyAdvanceScheduleTimeMuSec	API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Whether an entity is part of the device's own hardware. */
extern const CFStringRef	kMIDIPropertyIsEmbeddedEntity			API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Whether an endpoint sends to every device on a network. */
extern const CFStringRef	kMIDIPropertyIsBroadcast				API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The entity that carries the device's real-time messages. */
extern const CFStringRef	kMIDIPropertySingleRealtimeEntity		API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The unique identifier of what an endpoint is connected to. */
extern const CFStringRef	kMIDIPropertyConnectionUniqueID			API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Whether an object is present but not usable at the moment. */
extern const CFStringRef	kMIDIPropertyOffline					API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Whether an object is hidden from applications that list the system's endpoints. */
extern const CFStringRef	kMIDIPropertyPrivate					API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the driver that owns an object. */
extern const CFStringRef	kMIDIPropertyDriverOwner				API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for factory patch name file. */
extern const CFStringRef	kMIDIPropertyFactoryPatchNameFile		API_DEPRECATED_WITH_REPLACEMENT("kMIDIPropertyNameConfiguration", macos(10.1, 10.2)) MIDI_API_UNAVAILABLE_NON_MACOS;

/** The name of the property for user patch name file. */
extern const CFStringRef	kMIDIPropertyUserPatchNameFile			API_DEPRECATED_WITH_REPLACEMENT("kMIDIPropertyNameConfiguration", macos(10.1, 10.2)) MIDI_API_UNAVAILABLE_NON_MACOS;

/** The name of the property for name configuration. */
extern const CFStringRef	kMIDIPropertyNameConfiguration			API_DEPRECATED_WITH_REPLACEMENT("kMIDIPropertyNameConfigurationDictionary", macos(10.2, 10.15), ios(4.2, 13.0)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;

/** The name of the property for name configuration dictionary. */
extern const CFStringRef    kMIDIPropertyNameConfigurationDictionary            API_AVAILABLE(macos(10.15), ios(13.0)) API_UNAVAILABLE(tvos, watchos);

/** The path of a picture of a device. */
extern const CFStringRef	kMIDIPropertyImage						API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The version of a device's driver. */
extern const CFStringRef	kMIDIPropertyDriverVersion				API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for supports general midi. */
extern const CFStringRef	kMIDIPropertySupportsGeneralMIDI		API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for supports mmc. */
extern const CFStringRef	kMIDIPropertySupportsMMC				API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for can route. */
extern const CFStringRef	kMIDIPropertyCanRoute					API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for receives clock. */
extern const CFStringRef	kMIDIPropertyReceivesClock				API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for receives mtc. */
extern const CFStringRef	kMIDIPropertyReceivesMTC				API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for receives notes. */
extern const CFStringRef	kMIDIPropertyReceivesNotes				API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for receives program changes. */
extern const CFStringRef	kMIDIPropertyReceivesProgramChanges		API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for receives bank select msb. */
extern const CFStringRef	kMIDIPropertyReceivesBankSelectMSB		API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for receives bank select lsb. */
extern const CFStringRef	kMIDIPropertyReceivesBankSelectLSB		API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for transmits clock. */
extern const CFStringRef	kMIDIPropertyTransmitsClock				API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for transmits mtc. */
extern const CFStringRef	kMIDIPropertyTransmitsMTC				API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for transmits notes. */
extern const CFStringRef	kMIDIPropertyTransmitsNotes				API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for transmits program changes. */
extern const CFStringRef	kMIDIPropertyTransmitsProgramChanges	API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for transmits bank select msb. */
extern const CFStringRef	kMIDIPropertyTransmitsBankSelectMSB		API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for transmits bank select lsb. */
extern const CFStringRef	kMIDIPropertyTransmitsBankSelectLSB		API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for pan disrupts stereo. */
extern const CFStringRef	kMIDIPropertyPanDisruptsStereo			API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for is sampler. */
extern const CFStringRef	kMIDIPropertyIsSampler					API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for is drum machine. */
extern const CFStringRef	kMIDIPropertyIsDrumMachine				API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for is mixer. */
extern const CFStringRef	kMIDIPropertyIsMixer					API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for is effect unit. */
extern const CFStringRef	kMIDIPropertyIsEffectUnit				API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for max receive channels. */
extern const CFStringRef	kMIDIPropertyMaxReceiveChannels			API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for max transmit channels. */
extern const CFStringRef	kMIDIPropertyMaxTransmitChannels		API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for driver device editor app. */
extern const CFStringRef	kMIDIPropertyDriverDeviceEditorApp		API_AVAILABLE(macos(10.3), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for supports show control. */
extern const CFStringRef	kMIDIPropertySupportsShowControl		API_AVAILABLE(macos(10.4), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The name to show people: the object's own, with its device's when that helps. */
extern const CFStringRef	kMIDIPropertyDisplayName				API_AVAILABLE(macos(10.4), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The protocol an endpoint speaks, as a MIDIProtocolID. */
extern const CFStringRef	kMIDIPropertyProtocolID					API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for ump active group bitmap. */
extern const CFStringRef kMIDIPropertyUMPActiveGroupBitmap API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for ump can transmit groupless. */
extern const CFStringRef kMIDIPropertyUMPCanTransmitGroupless API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for associated endpoint. */
extern const CFStringRef kMIDIPropertyAssociatedEndpoint API_AVAILABLE(macos(15.0), ios(18.0)) API_UNAVAILABLE(tvos, watchos);

/** The name of the property for ump enabled. */
extern const CFStringRef kMIDIPropertyUMPEnabled API_UNAVAILABLE(macos, ios, tvos, watchos);

#pragma mark	Clients

/** Creates a client, with a function to call when the setup changes. */
extern OSStatus
MIDIClientCreate(	CFStringRef					name,
					MIDINotifyProc __nullable	notifyProc,
					void * __nullable			notifyRefCon,
					MIDIClientRef *				outClient )				API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Creates a client, with a block to call when the setup changes. */
extern OSStatus
MIDIClientCreateWithBlock(
					CFStringRef					name,
					MIDIClientRef *				outClient,
					MIDINotifyBlock __nullable	notifyBlock )			API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(tvos, watchos);

/** Disposes of a client and everything it created. */
extern OSStatus
MIDIClientDispose(	MIDIClientRef client )					API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

#pragma mark	Ports

/** Creates an input port that receives events in the given protocol through a block. */
extern OSStatus
MIDIInputPortCreateWithProtocol(MIDIClientRef	client,
								CFStringRef		portName,
								MIDIProtocolID	protocol,
								MIDIPortRef *	outPort,
								MIDIReceiveBlock receiveBlock )	API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(tvos, watchos);

/** Creates an input port that receives MIDI 1.0 packets through a function. */
extern OSStatus
MIDIInputPortCreate(	MIDIClientRef		client,
						CFStringRef			portName,
						MIDIReadProc		readProc,
						void * __nullable	refCon,
						MIDIPortRef * 		outPort )
				API_DEPRECATED_WITH_REPLACEMENT("MIDIInputPortCreateWithProtocol",
												macos(10.0, API_TO_BE_DEPRECATED), ios(4.2, API_TO_BE_DEPRECATED)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;

/** Creates an input port that receives MIDI 1.0 packets through a block. */
extern OSStatus
MIDIInputPortCreateWithBlock(	MIDIClientRef	client,
								CFStringRef		portName,
								MIDIPortRef *	outPort,
								MIDIReadBlock	readBlock )
					API_DEPRECATED_WITH_REPLACEMENT("MIDIInputPortCreateWithProtocol",
													macos(10.11, API_TO_BE_DEPRECATED), ios(9.0, API_TO_BE_DEPRECATED)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;

/** Creates an output port. */
extern OSStatus
MIDIOutputPortCreate(	MIDIClientRef	client,
						CFStringRef		portName,
						MIDIPortRef *	outPort )			API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Disposes of a port. */
extern OSStatus
MIDIPortDispose(	MIDIPortRef port )						API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Connects a source to an input port, so the port receives its data. */
extern OSStatus
MIDIPortConnectSource(	MIDIPortRef		port,
						MIDIEndpointRef	source,
						void * __nullable			connRefCon )		API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Disconnects a source from an input port. */
extern OSStatus
MIDIPortDisconnectSource(	MIDIPortRef		port,
							MIDIEndpointRef	source )		API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

#pragma mark	Devices

/** The number of devices in the system. */
extern ItemCount
MIDIGetNumberOfDevices(void)								API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The device at an index, or zero if there is none. */
extern MIDIDeviceRef
MIDIGetDevice(	ItemCount deviceIndex0 )					API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The number of entities a device has. */
extern ItemCount
MIDIDeviceGetNumberOfEntities(	MIDIDeviceRef device )		API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The entity of a device at an index. */
extern MIDIEntityRef
MIDIDeviceGetEntity(	MIDIDeviceRef	device,
						ItemCount		entityIndex0 )		API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

#pragma mark	Entities

/** The number of sources an entity has. */
extern ItemCount
MIDIEntityGetNumberOfSources(	MIDIEntityRef entity )		API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The source of an entity at an index. */
extern MIDIEndpointRef
MIDIEntityGetSource(	MIDIEntityRef entity,
						ItemCount sourceIndex0 )			API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The number of destinations an entity has. */
extern ItemCount
MIDIEntityGetNumberOfDestinations(	MIDIEntityRef entity )	API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The destination of an entity at an index. */
extern MIDIEndpointRef
MIDIEntityGetDestination(	MIDIEntityRef	entity,
							ItemCount		destIndex0 )	API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Finds the device an entity belongs to. */
extern OSStatus
MIDIEntityGetDevice(		MIDIEntityRef		inEntity,
							MIDIDeviceRef * __nullable		outDevice)	API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

#pragma mark	Endpoints

/** The number of sources in the system. */
extern ItemCount
MIDIGetNumberOfSources(void)								API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The source at an index, or zero if there is none. */
extern MIDIEndpointRef
MIDIGetSource(	ItemCount sourceIndex0 )					API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The number of destinations in the system. */
extern ItemCount
MIDIGetNumberOfDestinations(void)							API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The destination at an index, or zero if there is none. */
extern MIDIEndpointRef
MIDIGetDestination(	ItemCount destIndex0 )					API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Finds the entity an endpoint belongs to; a virtual endpoint has none. */
extern OSStatus
MIDIEndpointGetEntity(		MIDIEndpointRef		inEndpoint,
							MIDIEntityRef * __nullable		outEntity)	API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Creates a virtual destination that receives events in the given protocol through a block. */
extern OSStatus
MIDIDestinationCreateWithProtocol(	MIDIClientRef 	client,
									CFStringRef  		name,
									MIDIProtocolID		protocol,
									MIDIEndpointRef *	outDest,
									MIDIReceiveBlock	readBlock ) API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(tvos, watchos);

/** Creates a virtual destination that receives MIDI 1.0 packets through a function. */
extern OSStatus
MIDIDestinationCreate(	MIDIClientRef 		client,
						CFStringRef  		name,
						MIDIReadProc 		readProc,
						void * __nullable	refCon,
						MIDIEndpointRef *	outDest )
				API_DEPRECATED_WITH_REPLACEMENT("MIDIDestinationCreateWithProtocol",
												macos(10.0, API_TO_BE_DEPRECATED), ios(4.2, API_TO_BE_DEPRECATED)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;

/** Creates a virtual destination that receives MIDI 1.0 packets through a block. */
extern OSStatus
MIDIDestinationCreateWithBlock(	MIDIClientRef 		client,
								CFStringRef  		name,
								MIDIEndpointRef * 	outDest,
								MIDIReadBlock 		readBlock )
					API_DEPRECATED_WITH_REPLACEMENT("MIDIDestinationCreateWithProtocol",
													macos(10.11, API_TO_BE_DEPRECATED), ios(9.0, API_TO_BE_DEPRECATED)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;

/** Creates a virtual source that sends events in the given protocol. */
extern OSStatus
MIDISourceCreateWithProtocol(	MIDIClientRef 		client,
								CFStringRef  		name,
								MIDIProtocolID		protocol,
								MIDIEndpointRef * 	outSrc ) API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(tvos, watchos);

/** Creates a virtual source. */
extern OSStatus
MIDISourceCreate(	MIDIClientRef 		client,
					CFStringRef  		name,
					MIDIEndpointRef * 	outSrc )
			API_DEPRECATED_WITH_REPLACEMENT("MIDISourceCreateWithProtocol",
											macos(10.0, API_TO_BE_DEPRECATED), ios(4.2, API_TO_BE_DEPRECATED)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;

/** Disposes of a virtual endpoint. */
extern OSStatus
MIDIEndpointDispose(	MIDIEndpointRef endpt )				API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

#pragma mark	External Devices

/** The number of external devices. */
extern ItemCount
MIDIGetNumberOfExternalDevices(void)						API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** The external device at an index. */
extern MIDIDeviceRef
MIDIGetExternalDevice(	ItemCount deviceIndex0 )			API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

#pragma mark	Objects and Properties

/** Reads an integer property. */
extern OSStatus
MIDIObjectGetIntegerProperty(	MIDIObjectRef	obj,
								CFStringRef		propertyID,
								SInt32 *		outValue )	API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Sets an integer property. */
extern OSStatus
MIDIObjectSetIntegerProperty(	MIDIObjectRef	obj,
								CFStringRef		propertyID,
								SInt32			value )		API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Reads a string property. */
extern OSStatus
MIDIObjectGetStringProperty(	MIDIObjectRef			obj,
								CFStringRef				propertyID,
								CFStringRef __nullable * __nonnull str )		API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Sets a string property. */
extern OSStatus
MIDIObjectSetStringProperty(	MIDIObjectRef	obj,
								CFStringRef		propertyID,
								CFStringRef		str )		API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Reads a data property. */
extern OSStatus
MIDIObjectGetDataProperty(		MIDIObjectRef			obj,
								CFStringRef				propertyID,
								CFDataRef __nullable * __nonnull outData )	API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Sets a data property. */
extern OSStatus
MIDIObjectSetDataProperty(		MIDIObjectRef	obj,
								CFStringRef		propertyID,
								CFDataRef		data )		API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Reads a dictionary property. */
extern OSStatus
MIDIObjectGetDictionaryProperty(	MIDIObjectRef					obj,
									CFStringRef						propertyID,
									CFDictionaryRef __nullable * __nonnull outDict )
															API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Sets a dictionary property. */
extern OSStatus
MIDIObjectSetDictionaryProperty(MIDIObjectRef	obj,
								CFStringRef		propertyID,
								CFDictionaryRef dict )		API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Reads all of an object's properties as a property list, optionally with those of the objects below it. */
extern OSStatus
MIDIObjectGetProperties(		MIDIObjectRef 		obj,
								CFPropertyListRef __nullable * __nonnull outProperties,
								Boolean				deep )	API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Removes a property. */
extern OSStatus
MIDIObjectRemoveProperty(		MIDIObjectRef 		obj,
								CFStringRef			propertyID )
															API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Finds an object by its unique identifier. */
extern OSStatus
MIDIObjectFindByUniqueID(	MIDIUniqueID 		inUniqueID,
							MIDIObjectRef * __nullable outObject,
							MIDIObjectType * __nullable outObjectType)
															API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

#pragma mark	MIDI I/O

/** Sends events to a destination through an output port. */
extern OSStatus
MIDISendEventList(	MIDIPortRef 				port,
					MIDIEndpointRef 			dest,
					const MIDIEventList *		evtlist )
						MIDI_REALTIME_API
						API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(tvos, watchos);

/** Sends MIDI 1.0 packets to a destination through an output port. */
extern OSStatus
MIDISend(	MIDIPortRef 			port,
			MIDIEndpointRef 		dest,
			const MIDIPacketList *	pktlist )
				MIDI_REALTIME_API
				API_DEPRECATED_WITH_REPLACEMENT("MIDISendEventList",
					macos(10.0, API_TO_BE_DEPRECATED), ios(4.2, API_TO_BE_DEPRECATED)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;

/** Starts sending a system exclusive message in the background. */
extern OSStatus
MIDISendSysex(MIDISysexSendRequest* request) API_AVAILABLE(macos(10.0), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Starts sending a seven-bit system exclusive message given as Universal MIDI Packets. */
extern OSStatus
MIDISendUMPSysex(MIDISysexSendRequestUMP* umpRequest) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos);

/** Starts sending an eight-bit system exclusive message given as Universal MIDI Packets. */
extern OSStatus
MIDISendUMPSysex8(MIDISysexSendRequestUMP* umpRequest) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos);

/** Extracts the system exclusive bytes a packet carries for one group. */
extern OSStatus
MIDIEventPacketSysexBytesForGroup(const MIDIEventPacket* pkt, UInt8 groupIndex, CFDataRef __nullable* __nonnull outData) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos);

/** Delivers events from a virtual source to the destinations and ports connected to it. */
extern OSStatus
MIDIReceivedEventList(	MIDIEndpointRef			src,
						const MIDIEventList *	evtlist )
							MIDI_REALTIME_API
							API_AVAILABLE(macos(11.0), ios(14.0)) API_UNAVAILABLE(tvos, watchos);

/** Delivers MIDI 1.0 packets from a virtual source to the destinations and ports connected to it. */
extern OSStatus
MIDIReceived(	MIDIEndpointRef			src,
				const MIDIPacketList * 	pktlist )
					MIDI_REALTIME_API
					API_DEPRECATED_WITH_REPLACEMENT("MIDIReceivedEventList",
						macos(10.0, API_TO_BE_DEPRECATED), ios(4.2, API_TO_BE_DEPRECATED)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;

/** Drops events scheduled for the future on a destination, or on all of them when zero. */
extern OSStatus
MIDIFlushOutput(	MIDIEndpointRef		dest )				API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Restarts the system's MIDI drivers; this implementation has none to restart. */
extern OSStatus
MIDIRestart(void)											API_AVAILABLE(macos(10.1), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

#pragma mark Event Lists

/** The packet that follows one in an event list. */
CF_INLINE MIDIEventPacket *MIDIEventPacketNext(const MIDIEventPacket *pkt)
{
    return (MIDIEventPacket *)(&pkt->words[pkt->wordCount]);
}

/** Prepares an event list to receive events. */
extern MIDIEventPacket *
MIDIEventListInit(	MIDIEventList *evtlist,
					MIDIProtocolID protocol)
						MIDI_REALTIME_API
						API_AVAILABLE(macos(11.0), ios(14.0), tvos(15.0), watchos(8.0));

/** Adds an event to a list, returning the new end or null when it does not fit. */
extern MIDIEventPacket *
MIDIEventListAdd(	MIDIEventList *		evtlist,
					ByteCount			listSize,
					MIDIEventPacket *	curPacket,
					MIDITimeStamp		time,
					ByteCount			wordCount,
					const UInt32 *		words)
						MIDI_REALTIME_API
						API_AVAILABLE(macos(11.0), ios(14.0), tvos(15.0), watchos(8.0));

#pragma mark Packet Lists (Deprecated in favor of Event Lists)

/** The packet that follows one in a packet list. On ARM the next packet starts on a four-byte boundary. */
CF_INLINE MIDIPacket *MIDIPacketNext(const MIDIPacket *pkt)
{
    uintptr_t end = (uintptr_t)&pkt->data[pkt->length];
#if TARGET_CPU_ARM || TARGET_CPU_ARM64
    end = (end + 3) & ~(uintptr_t)3;
#endif
    return (MIDIPacket *)end;
}

/** Prepares a packet list to receive packets. */
extern MIDIPacket *
MIDIPacketListInit(	MIDIPacketList *pktlist )
			MIDI_REALTIME_API
			API_DEPRECATED_WITH_REPLACEMENT("MIDIEventListInit",
											macos(10.0, API_TO_BE_DEPRECATED), ios(4.2, API_TO_BE_DEPRECATED)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;

/** Adds a packet to a list, returning the new end or null when it does not fit. */
extern MIDIPacket *
MIDIPacketListAdd(	MIDIPacketList *	pktlist,
					ByteCount			listSize,
					MIDIPacket *		curPacket,
					MIDITimeStamp		time,
					ByteCount			nData,
					const Byte *		data)
			MIDI_REALTIME_API
			API_DEPRECATED_WITH_REPLACEMENT("MIDIEventListAdd",
											macos(10.0, API_TO_BE_DEPRECATED), ios(4.2, API_TO_BE_DEPRECATED)) __TVOS_PROHIBITED __WATCHOS_PROHIBITED;

#ifdef __cplusplus
}

#endif

CF_ASSUME_NONNULL_END

#endif
