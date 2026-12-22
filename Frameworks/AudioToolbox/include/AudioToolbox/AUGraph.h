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
extern OSStatus NewAUGraph(AUGraph _Nullable * _Nonnull outGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus DisposeAUGraph(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphAddNode(AUGraph _Nonnull inGraph, const AudioComponentDescription * _Nonnull inDescription, AUNode * _Nonnull outNode) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphRemoveNode(AUGraph _Nonnull inGraph, AUNode inNode) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphGetNodeCount(AUGraph _Nonnull inGraph, UInt32 * _Nonnull outNumberOfNodes) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphGetIndNode(AUGraph _Nonnull inGraph, UInt32 inIndex, AUNode * _Nonnull outNode) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphNodeInfo(AUGraph _Nonnull inGraph, AUNode inNode, AudioComponentDescription * _Nullable outDescription, AudioUnit _Nullable * _Nullable outAudioUnit) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphNewNodeSubGraph(AUGraph _Nonnull inGraph, AUNode * _Nonnull outNode) API_DEPRECATED("No longer supported.", macos(10.2, 100000)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AUGraphGetNodeInfoSubGraph(const AUGraph _Nonnull inGraph, AUNode inNode, AUGraph _Nullable * _Nonnull outSubGraph) API_DEPRECATED("No longer supported.", macos(10.2, 100000)) API_UNAVAILABLE(ios, watchos, tvos);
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

struct AudioUnitNodeConnection {
    AUNode sourceNode;
    UInt32 sourceOutputNumber;
    AUNode destNode;
    UInt32 destInputNumber;
};
typedef struct AudioUnitNodeConnection AudioUnitNodeConnection;
typedef struct AudioUnitNodeConnection AUNodeConnection;

struct AUNodeRenderCallback {
    AUNode destNode;
    AudioUnitElement destInputNumber;
    AURenderCallbackStruct cback;
};
typedef struct AUNodeRenderCallback AUNodeRenderCallback;

struct AUNodeInteraction {
    UInt32 nodeInteractionType;
    union {
        AUNodeConnection connection;
        AUNodeRenderCallback inputCallback;
    } nodeInteraction;
};
typedef struct AUNodeInteraction AUNodeInteraction;
extern OSStatus AUGraphConnectNodeInput(AUGraph _Nonnull inGraph, AUNode inSourceNode, UInt32 inSourceOutputNumber, AUNode inDestNode, UInt32 inDestInputNumber) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphSetNodeInputCallback(AUGraph _Nonnull inGraph, AUNode inDestNode, UInt32 inDestInputNumber, const AURenderCallbackStruct * _Nonnull inInputCallback) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphDisconnectNodeInput(AUGraph _Nonnull inGraph, AUNode inDestNode, UInt32 inDestInputNumber) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphClearConnections(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphGetNumberOfInteractions(AUGraph _Nonnull inGraph, UInt32 * _Nonnull outNumInteractions) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphGetInteractionInfo(AUGraph _Nonnull inGraph, UInt32 inInteractionIndex, AUNodeInteraction * _Nonnull outInteraction) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphCountNodeInteractions(AUGraph _Nonnull inGraph, AUNode inNode, UInt32 * _Nonnull outNumInteractions) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphGetNodeInteractions(AUGraph _Nonnull inGraph, AUNode inNode, UInt32 * _Nonnull ioNumInteractions, AUNodeInteraction * _Nonnull outInteractions) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphUpdate(AUGraph _Nonnull inGraph, Boolean * _Nullable outIsUpdated) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphOpen(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphClose(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphInitialize(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphUninitialize(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphStart(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphStop(AUGraph _Nonnull inGraph) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphIsOpen(AUGraph _Nonnull inGraph, Boolean * _Nonnull outIsOpen) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphIsInitialized(AUGraph _Nonnull inGraph, Boolean * _Nonnull outIsInitialized) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphIsRunning(AUGraph _Nonnull inGraph, Boolean * _Nonnull outIsRunning) API_DEPRECATED("No longer supported.", macos(10.0, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphGetCPULoad(AUGraph _Nonnull inGraph, Float32 * _Nonnull outAverageCPULoad) API_DEPRECATED("No longer supported.", macos(10.1, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphGetMaxCPULoad(AUGraph _Nonnull inGraph, Float32 * _Nonnull outMaxLoad) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphAddRenderNotify(AUGraph _Nonnull inGraph, AURenderCallback _Nonnull inCallback, void * _Nullable inRefCon) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
extern OSStatus AUGraphRemoveRenderNotify(AUGraph _Nonnull inGraph, AURenderCallback _Nonnull inCallback, void * _Nullable inRefCon) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
struct ComponentDescription;
extern OSStatus AUGraphNewNode(AUGraph _Nonnull inGraph, const struct ComponentDescription * _Nonnull inDescription, UInt32 inClassDataSize, const void * _Nonnull inClassData, AUNode * _Nonnull outNode) API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AUGraphGetNodeInfo(AUGraph _Nonnull inGraph, AUNode inNode, struct ComponentDescription * _Nonnull outDescription, UInt32 * _Nonnull outClassDataSize, void * _Nullable * _Nullable outClassData, AudioUnit _Nullable * _Nullable outAudioUnit) API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AUGraphGetNumberOfConnections(AUGraph _Nonnull inGraph, UInt32 * _Nonnull outNumConnections) API_DEPRECATED("No longer supported.", macos(10.1, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AUGraphGetConnectionInfo(AUGraph _Nonnull inGraph, UInt32 inConnectionIndex, AUNode * _Nonnull outSourceNode, UInt32 * _Nonnull outSourceOutputNumber, AUNode * _Nonnull outDestNode, UInt32 * _Nonnull outDestInputNumber) API_DEPRECATED("No longer supported.", macos(10.1, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AUGraphCountNodeConnections(AUGraph _Nonnull inGraph, AUNode inNode, UInt32 * _Nonnull outNumConnections) API_DEPRECATED("No longer supported.", macos(10.3, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AUGraphGetNodeConnections(AUGraph _Nonnull inGraph, AUNode inNode, AudioUnitNodeConnection * _Nonnull outConnections, UInt32 * _Nonnull ioNumConnections) API_DEPRECATED("No longer supported.", macos(10.3, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
