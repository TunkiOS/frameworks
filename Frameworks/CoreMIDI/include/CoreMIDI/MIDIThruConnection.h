/*
 * Thru connections: routes, held by the MIDI system, that copy data from
 * sources to destinations and can filter or change it on the way.
 */
#ifndef __MIDIThruConnection_h__
#define __MIDIThruConnection_h__

#include <CoreFoundation/CoreFoundation.h>
#include <CoreMIDI/MIDIServices.h>

CF_ASSUME_NONNULL_BEGIN

/** A handle to a thru connection. */
typedef MIDIObjectRef MIDIThruConnectionRef;

/** A table that maps each seven-bit value to another. */
struct MIDIValueMap {
    /** The replacement for each input value, indexed by that value. */
    UInt8           value[128];
};
typedef struct MIDIValueMap MIDIValueMap;

/** How a transform changes a value. */
typedef CF_ENUM(UInt16, MIDITransformType) {
    /** Leave the value alone. */
    kMIDITransform_None = 0,
    /** Drop the message. */
    kMIDITransform_FilterOut = 1,
    /** Turn a controller into another; the parameter is the number it becomes (control transforms only). */
    kMIDITransform_MapControl = 2,
    /** Add the parameter to the value. */
    kMIDITransform_Add = 8,
    /** Multiply the value by the parameter, read as a fixed-point number with four integer and twelve fraction bits. */
    kMIDITransform_Scale = 9,
    /** Raise values below the parameter up to it. */
    kMIDITransform_MinValue = 10,
    /** Lower values above the parameter down to it. */
    kMIDITransform_MaxValue = 11,
    /** Replace the value using the value map the parameter names by index. */
    kMIDITransform_MapValue = 12
};

enum {
    /** The most sources, and the most destinations, one connection can have. */
    kMIDIThruConnection_MaxEndpoints = 8
};

/** How wide a controller is and how it is addressed. */
typedef CF_ENUM(UInt8, MIDITransformControlType) {
    /** An ordinary seven-bit controller. */
    kMIDIControlType_7Bit = 0,
    /** A fourteen-bit controller built from a pair of seven-bit ones. */
    kMIDIControlType_14Bit = 1,
    /** A seven-bit registered parameter. */
    kMIDIControlType_7BitRPN = 2,
    /** A fourteen-bit registered parameter. */
    kMIDIControlType_14BitRPN = 3,
    /** A seven-bit non-registered parameter. */
    kMIDIControlType_7BitNRPN = 4,
    /** A fourteen-bit non-registered parameter. */
    kMIDIControlType_14BitNRPN = 5
};

/** A change to apply to one kind of message: how, and by what amount (`transform`, `param`). */
struct MIDITransform {
    MIDITransformType   transform;
    SInt16              param;
};
typedef struct MIDITransform MIDITransform;

/** A change to apply to one controller: which controller (`controlType`, `controlNumber`), what it becomes (`remappedControlType`), and the change (`transform`, `param`). */
struct MIDIControlTransform {
    MIDITransformControlType    controlType;
    MIDITransformControlType    remappedControlType;
    UInt16                      controlNumber;
    MIDITransformType           transform;
    SInt16                      param;
};
typedef struct MIDIControlTransform MIDIControlTransform;

/** An endpoint of a connection, given by reference (`endpointRef`) and by unique identifier (`uniqueID`), so a connection can name an endpoint that is not present at the moment. */
struct MIDIThruConnectionEndpoint {
    MIDIEndpointRef         endpointRef;
    MIDIUniqueID            uniqueID;
};
typedef struct MIDIThruConnectionEndpoint MIDIThruConnectionEndpoint;

/**
 * Everything that describes a connection: its `version` (zero), its
 * sources and destinations, a map from each input channel to an output
 * channel (a value of 0xFF drops that channel), the velocity range that
 * passes (a high velocity of zero means no upper limit), the note range that
 * passes (a low note above the high one inverts the range), a transform for each kind of channel message, flags that
 * drop whole classes of message, and the counts of the control transforms
 * and value maps that follow the structure in memory. The reserved members
 * must be zero.
 */
struct MIDIThruConnectionParams {
    UInt32                      version;
    UInt32                      numSources;
    MIDIThruConnectionEndpoint  sources[kMIDIThruConnection_MaxEndpoints];
    UInt32                      numDestinations;
    MIDIThruConnectionEndpoint  destinations[kMIDIThruConnection_MaxEndpoints];
    UInt8                   channelMap[16];
    UInt8                   lowVelocity, highVelocity;
    UInt8                   lowNote, highNote;
    MIDITransform           noteNumber;
    MIDITransform           velocity;
    MIDITransform           keyPressure;
    MIDITransform           channelPressure;
    MIDITransform           programChange;
    MIDITransform           pitchBend;
    UInt8                   filterOutSysEx;
    UInt8                   filterOutMTC;
    UInt8                   filterOutBeatClock;
    UInt8                   filterOutTuneRequest;
    UInt8                   reserved2[3];
    UInt8                   filterOutAllControls;
    UInt16                  numControlTransforms;
    UInt16                  numMaps;
    UInt16                  reserved3[4];
};
typedef struct MIDIThruConnectionParams MIDIThruConnectionParams;

/** The total size in bytes of a parameter block, including the control transforms and value maps that follow it. */
CF_INLINE size_t MIDIThruConnectionParamsSize(const MIDIThruConnectionParams *ptr)
{
    return sizeof(MIDIThruConnectionParams) + ptr->numControlTransforms * sizeof(MIDIControlTransform)
        + ptr->numMaps * sizeof(MIDIValueMap);
}

#ifdef __cplusplus
extern "C" {
#endif

/** Fills a parameter block with the defaults: no sources or destinations, every channel passed through unchanged, and nothing filtered. */
extern void
MIDIThruConnectionParamsInitialize(
                            MIDIThruConnectionParams *      inConnectionParams )
                                                                API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Creates a connection from a block of parameters (as data). A non-null owner makes the connection persistent: it stays after the creating program ends and can be found by that owner. */
extern OSStatus
MIDIThruConnectionCreate(   CFStringRef __nullable          inPersistentOwnerID,
                            CFDataRef                       inConnectionParams,
                            MIDIThruConnectionRef *         outConnection )
                                                                API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Removes a connection. */
extern OSStatus
MIDIThruConnectionDispose(  MIDIThruConnectionRef           connection )
                                                                API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Reads a connection's parameters as data. */
extern OSStatus
MIDIThruConnectionGetParams(MIDIThruConnectionRef           connection,
                            CFDataRef __nonnull * __nonnull outConnectionParams )
                                                                API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Replaces a connection's parameters. */
extern OSStatus
MIDIThruConnectionSetParams(MIDIThruConnectionRef           connection,
                            CFDataRef                       inConnectionParams )
                                                                API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

/** Finds the connections a persistent owner made, returning them as data holding an array of references. */
extern OSStatus
MIDIThruConnectionFind(     CFStringRef                     inPersistentOwnerID,
                            CFDataRef __nonnull * __nonnull outConnectionList )
                                                                API_AVAILABLE(macos(10.2), ios(4.2)) API_UNAVAILABLE(tvos, watchos);

#ifdef __cplusplus
}
#endif

CF_ASSUME_NONNULL_END

#endif
