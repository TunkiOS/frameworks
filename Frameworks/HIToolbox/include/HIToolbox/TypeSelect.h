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

#if !__LP64__

/// The callback signature that gives the name of a list's item, and its script; false for an item with none.
typedef Boolean (*IndexToStringProcPtr)(short item, ScriptCode *itemsScript, StringPtr *itemsStringPtr, void *yourDataPtr);

/// The pointer for a function that names a list's items.
typedef IndexToStringProcPtr IndexToStringUPP;

/// Gives the pointer for a function that names a list's items.
extern IndexToStringUPP NewIndexToStringUPP(IndexToStringProcPtr userRoutine);

/// Lets go of the pointer for a function that names a list's items.
extern void DisposeIndexToStringUPP(IndexToStringUPP userUPP);

/// Calls a function that names a list's items, through its pointer.
extern Boolean InvokeIndexToStringUPP(short item, ScriptCode *itemsScript, StringPtr *itemsStringPtr, void *yourDataPtr, IndexToStringUPP userUPP);

/// Empties a type select record of its keys.
extern void TypeSelectClear(TypeSelectRecord *tsr);

/// Adds a key event's character to a type select record; true when the selection may have changed.
extern Boolean TypeSelectNewKey(const EventRecord *theEvent, TypeSelectRecord *tsr);

/// Finds the item of a list that a type select record's keys pick, its names given by a callback.
extern short TypeSelectFindItem(const TypeSelectRecord *tsr, short listSize, TSCode selectMode, IndexToStringUPP getStringProc, void *yourDataPtr);

/// Says how a type select record's keys sort against a string: -1 before, 0 the same, 1 after.
extern short TypeSelectCompare(const TypeSelectRecord *tsr, ScriptCode testStringScript, StringPtr testStringPtr);

#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __TYPESELECT__ */
