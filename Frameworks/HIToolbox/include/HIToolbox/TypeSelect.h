/// Type selection: matching typed characters against a list of names.
#ifndef __TYPESELECT__
#define __TYPESELECT__

#include <HIToolbox/HIToolboxDependencies.h>
#include <HIToolbox/Events.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The TS code type.
typedef SInt16 TSCode;

/// Ts values.
enum {
    /// Ts: previous select mode.
    tsPreviousSelectMode = -1,
    /// Ts: normal select mode.
    tsNormalSelectMode = 0,
    /// Ts: next select mode.
    tsNextSelectMode = 1
};

/// The layout of a type select record.
struct TypeSelectRecord {
    /// Tsr last key time.
    UInt32 tsrLastKeyTime;
    /// Tsr script.
    ScriptCode tsrScript;
    /// Tsr key strokes.
    Str63 tsrKeyStrokes;
};

/// The type select record record.
typedef struct TypeSelectRecord TypeSelectRecord;

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __TYPESELECT__ */
