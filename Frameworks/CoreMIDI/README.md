# CoreMIDI

A clean-room implementation of the CoreMIDI framework: Objective-C headers
(`include/CoreMIDI`) and an implementation in Swift (`Sources`), with the C
functions exported by `@c`. Under it, the system's MIDI hardware and other
programs' MIDI endpoints come from the platform layer's MIDI extension
(`org.tunki.midi`, see `TKPMIDI.h`). The framework opens the platform library
named by `TKP_PLATFORM_LIBRARY` (default `libTunkiPlatform.dylib` or `.so`).

Without the extension the framework still works among the program's own
virtual sources and destinations, which are routed in the process.

## What is here

- **Services** (`MIDIServices.h`): clients and their notifications, input and
  output ports (function, block and protocol-aware forms), devices, entities
  and endpoints, virtual sources and destinations, object properties of every
  type, `MIDIObjectGetProperties`, finding objects by unique identifier,
  `MIDISend`, `MIDISendEventList`, `MIDIReceived`, `MIDIReceivedEventList`,
  system exclusive requests (`MIDISendSysex`, `MIDISendUMPSysex`), flushing
  and restarting, and packet list and event list building.
- **Thru connections** (`MIDIThruConnection.h`): create, change, find and
  dispose, and the routing itself: channel map, velocity and note ranges, the
  system-message and controller filters, the note, velocity, pressure,
  program and pitch-bend transforms, and seven-bit control transforms with
  value maps. Connections last as long as the process; a persistent owner
  names a group of them to find again but does not keep them after exit.
- **Setup** (`MIDISetup.h`): external devices, entities and their endpoints.
  The old setup-document calls and the serial-port calls answer that they
  are not permitted, as they are no longer supported.
- **Messages** (`MIDIMessages.h`): the message constants and the builders for
  MIDI 1.0 and MIDI 2.0 channel voice words, system and system exclusive
  words and the utility messages.

The platform carries MIDI 1.0 bytes. The framework converts between them and
Universal MIDI Packets: an input port created for protocol 2.0 receives
channel voice messages widened to their MIDI 2.0 form, and event lists sent
in either protocol go out as MIDI 1.0. Times are host ticks, converted
to and from the platform's seconds.

## Not here

- Drivers (`MIDIDriver.h`), `MIDIDeviceCreate`, the configuration and
  device-database calls.
- MIDI Capability Inquiry and the Universal MIDI Packet endpoint and function
  block managers, the network session, and the Bluetooth interface.
- `MIDISendUMPSysex8`, which answers that it is not permitted: the platform
  has no eight-bit system exclusive.
- `MIDIEventListForEachEvent`, the stream, flex data and function block
  message builders.
- Control transforms on fourteen-bit controllers, RPNs and NRPNs are kept in
  a connection's parameters but not applied.

## Observed behavior

These follow what the system's own library does when called with the same
arguments, observed through its public interface on a Mac:

- The string behind each `kMIDIProperty...` constant.
- Invalid object references answer -50 (`paramErr`); `MIDISend`,
  `MIDIReceived` and the like answer 0 whatever happens to the data.
- A virtual endpoint has no entity: `MIDIEndpointGetEntity` answers
  `kMIDIObjectNotFound`.
- Disconnecting a source that is not connected answers `kMIDINoConnection`;
  connecting a destination answers `kMIDIWrongEndpointType`.
- Setup-change notifications arrive on the run loop of the thread that
  created the client, objects added carry parent 0 and type -1 when they have
  none, and a setup change follows each addition or removal.
- Removing a property that is not there is not an error.
- `MIDIThruConnectionParamsInitialize` leaves the channel map the identity,
  `highNote` 127 and everything else zero, and the parameters a connection
  returns carry both the reference and the unique identifier of each
  endpoint.

The exact layout of a deep property list, the order in which the entries of
`MIDIObjectGetProperties` appear, and the bytes `MIDIEventPacketSysexBytesForGroup`
returns for partial packets have not been compared against the system.

## Tests

`Scripts/test-coremidi.sh` builds the framework next to the system's own
(linked by `@rpath`), a mock platform library (`Tests/MockPlatform.c`) and the
tests (`Tests/main.swift`), and runs them twice: with the mock's MIDI
extension and without it.

## Portable Swift module

The new CoreMIDIPrivate module contains timed messages, MIDI byte-stream parsing, and Universal MIDI Packet conversion. Transport and reference management remain in the framework.
