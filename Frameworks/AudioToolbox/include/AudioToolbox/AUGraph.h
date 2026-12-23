#pragma once
#include <os/availability.h>
#include <AudioToolbox/AudioUnit.h>

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueAUGraph;
typedef struct OpaqueAUGraph *AUGraph;
typedef SInt32 AUNode;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kAUGraphErr_NodeNotFound = -10860,
    kAUGraphErr_InvalidConnection = -10861,
    kAUGraphErr_OutputNodeErr = -10862,
    kAUGraphErr_CannotDoInCurrentContext = -10863,
    kAUGraphErr_InvalidAudioUnit = -10864
};
#else

enum {
    kAUGraphErr_NodeNotFound = -10860,
    kAUGraphErr_InvalidConnection = -10861,
    kAUGraphErr_OutputNodeErr = -10862,
    kAUGraphErr_CannotDoInCurrentContext = -10863,
    kAUGraphErr_InvalidAudioUnit = -10864
};
#endif
/// Makes a graph without any nodes.
extern OSStatus NewAUGraph(AUGraph _Nullable * _Nonnull outGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Stops a graph, closes it and gets rid of it.
extern OSStatus DisposeAUGraph(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Adds a unit of some kind. The unit itself is made when the graph is opened.
extern OSStatus AUGraphAddNode(AUGraph _Nonnull inGraph, const AudioComponentDescription * _Nonnull inDescription, AUNode * _Nonnull outNode) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Takes a node out of a graph with everything that leads to it or from it.
extern OSStatus AUGraphRemoveNode(AUGraph _Nonnull inGraph, AUNode inNode) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// How many nodes a graph has.
extern OSStatus AUGraphGetNodeCount(AUGraph _Nonnull inGraph, UInt32 * _Nonnull outNumberOfNodes) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The node at a place in the order they were added.
extern OSStatus AUGraphGetIndNode(AUGraph _Nonnull inGraph, UInt32 inIndex, AUNode * _Nonnull outNode) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// What kind of unit a node is, and the unit itself once the graph is open.
extern OSStatus AUGraphNodeInfo(AUGraph _Nonnull inGraph, AUNode inNode, AudioComponentDescription * _Nullable outDescription, AudioUnit _Nullable * _Nullable outAudioUnit) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Adds a node that is a graph of its own.
extern OSStatus AUGraphNewNodeSubGraph(AUGraph _Nonnull inGraph, AUNode * _Nonnull outNode) API_DEPRECATED("No longer supported.", macos(10.2, 100000)) API_UNAVAILABLE(ios, watchos, tvos);
/// The graph inside a node.
extern OSStatus AUGraphGetNodeInfoSubGraph(const AUGraph _Nonnull inGraph, AUNode inNode, AUGraph _Nullable * _Nonnull outSubGraph) API_DEPRECATED("No longer supported.", macos(10.2, 100000)) API_UNAVAILABLE(ios, watchos, tvos);
/// Whether a node is a graph of its own.
extern OSStatus AUGraphIsNodeSubGraph(const AUGraph _Nonnull inGraph, AUNode inNode, Boolean * _Nonnull outFlag) API_DEPRECATED("No longer supported.", macos(10.2, 100000)) API_UNAVAILABLE(ios, watchos, tvos);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAUNodeInteraction_Connection = 1,
    kAUNodeInteraction_InputCallback = 2
};
#else

enum {
    kAUNodeInteraction_Connection = 1,
    kAUNodeInteraction_InputCallback = 2
};
#endif

/// A way from an output of one node to an input of another.
struct AudioUnitNodeConnection {
    AUNode sourceNode;
    UInt32 sourceOutputNumber;
    AUNode destNode;
    UInt32 destInputNumber;
};
typedef struct AudioUnitNodeConnection AudioUnitNodeConnection;
typedef struct AudioUnitNodeConnection AUNodeConnection;

/// A function that gives an input of a node its sound.
struct AUNodeRenderCallback {
    AUNode destNode;
    AudioUnitElement destInputNumber;
    AURenderCallbackStruct cback;
};
typedef struct AUNodeRenderCallback AUNodeRenderCallback;

/// One thing that a node's input or output is joined to.
struct AUNodeInteraction {
    UInt32 nodeInteractionType;
    union {
        AUNodeConnection connection;
        AUNodeRenderCallback inputCallback;
    } nodeInteraction;
};
typedef struct AUNodeInteraction AUNodeInteraction;
/// Leads an output of one node to an input of another.
extern OSStatus AUGraphConnectNodeInput(AUGraph _Nonnull inGraph, AUNode inSourceNode, UInt32 inSourceOutputNumber, AUNode inDestNode, UInt32 inDestInputNumber) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Has a function give an input of a node its sound.
extern OSStatus AUGraphSetNodeInputCallback(AUGraph _Nonnull inGraph, AUNode inDestNode, UInt32 inDestInputNumber, const AURenderCallbackStruct * _Nonnull inInputCallback) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Cuts whatever leads to an input of a node.
extern OSStatus AUGraphDisconnectNodeInput(AUGraph _Nonnull inGraph, AUNode inDestNode, UInt32 inDestInputNumber) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Cuts everything between the nodes.
extern OSStatus AUGraphClearConnections(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// How many connections and callbacks a graph has.
extern OSStatus AUGraphGetNumberOfInteractions(AUGraph _Nonnull inGraph, UInt32 * _Nonnull outNumInteractions) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// One of the connections and callbacks. The connections come first.
extern OSStatus AUGraphGetInteractionInfo(AUGraph _Nonnull inGraph, UInt32 inInteractionIndex, AUNodeInteraction * _Nonnull outInteraction) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// How many connections and callbacks concern one node.
extern OSStatus AUGraphCountNodeInteractions(AUGraph _Nonnull inGraph, AUNode inNode, UInt32 * _Nonnull outNumInteractions) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The connections and callbacks of one node.
extern OSStatus AUGraphGetNodeInteractions(AUGraph _Nonnull inGraph, AUNode inNode, UInt32 * _Nonnull ioNumInteractions, AUNodeInteraction * _Nonnull outInteractions) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Lets the changes since the graph was initialized take effect.
extern OSStatus AUGraphUpdate(AUGraph _Nonnull inGraph, Boolean * _Nullable outIsUpdated) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Makes the units of all nodes.
extern OSStatus AUGraphOpen(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Gets rid of the units, and keeps the nodes.
extern OSStatus AUGraphClose(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Connects the units and gets them ready, each after those it hears.
extern OSStatus AUGraphInitialize(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Undoes what initializing the graph did.
extern OSStatus AUGraphUninitialize(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Starts the output unit. A graph has to be stopped as often as it was started.
extern OSStatus AUGraphStart(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Stops the output unit, once every start has been answered.
extern OSStatus AUGraphStop(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Whether the units exist.
extern OSStatus AUGraphIsOpen(AUGraph _Nonnull inGraph, Boolean * _Nonnull outIsOpen) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Whether the units are ready to render.
extern OSStatus AUGraphIsInitialized(AUGraph _Nonnull inGraph, Boolean * _Nonnull outIsInitialized) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Whether the graph was started.
extern OSStatus AUGraphIsRunning(AUGraph _Nonnull inGraph, Boolean * _Nonnull outIsRunning) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The share of the available time that rendering takes, on average.
extern OSStatus AUGraphGetCPULoad(AUGraph _Nonnull inGraph, Float32 * _Nonnull outAverageCPULoad) API_DEPRECATED("No longer supported.", macos(10.1, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The highest share of the available time that a slice took since this was asked last.
extern OSStatus AUGraphGetMaxCPULoad(AUGraph _Nonnull inGraph, Float32 * _Nonnull outMaxLoad) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Has a function called before and after each slice of the graph.
extern OSStatus AUGraphAddRenderNotify(AUGraph _Nonnull inGraph, AURenderCallback _Nonnull inCallback, void * _Nullable inRefCon) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Stops calling a function around the graph's slices.
extern OSStatus AUGraphRemoveRenderNotify(AUGraph _Nonnull inGraph, AURenderCallback _Nonnull inCallback, void * _Nullable inRefCon) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
struct ComponentDescription;
/// Adds a unit. AUGraphAddNode is its successor.
extern OSStatus AUGraphNewNode(AUGraph _Nonnull inGraph, const struct ComponentDescription * _Nonnull inDescription, UInt32 inClassDataSize, const void * _Nonnull inClassData, AUNode * _Nonnull outNode) API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
/// What kind of unit a node is. AUGraphNodeInfo is its successor.
extern OSStatus AUGraphGetNodeInfo(AUGraph _Nonnull inGraph, AUNode inNode, struct ComponentDescription * _Nonnull outDescription, UInt32 * _Nonnull outClassDataSize, void * _Nullable * _Nullable outClassData, AudioUnit _Nullable * _Nullable outAudioUnit) API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
/// How many connections there are, callbacks not counted.
extern OSStatus AUGraphGetNumberOfConnections(AUGraph _Nonnull inGraph, UInt32 * _Nonnull outNumConnections) API_DEPRECATED("No longer supported.", macos(10.1, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
/// One of the connections, callbacks not counted.
extern OSStatus AUGraphGetConnectionInfo(AUGraph _Nonnull inGraph, UInt32 inConnectionIndex, AUNode * _Nonnull outSourceNode, UInt32 * _Nonnull outSourceOutputNumber, AUNode * _Nonnull outDestNode, UInt32 * _Nonnull outDestInputNumber) API_DEPRECATED("No longer supported.", macos(10.1, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
/// How many connections one node has.
extern OSStatus AUGraphCountNodeConnections(AUGraph _Nonnull inGraph, AUNode inNode, UInt32 * _Nonnull outNumConnections) API_DEPRECATED("No longer supported.", macos(10.3, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
/// The connections of one node.
extern OSStatus AUGraphGetNodeConnections(AUGraph _Nonnull inGraph, AUNode inNode, AudioUnitNodeConnection * _Nonnull outConnections, UInt32 * _Nonnull ioNumConnections) API_DEPRECATED("No longer supported.", macos(10.3, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
