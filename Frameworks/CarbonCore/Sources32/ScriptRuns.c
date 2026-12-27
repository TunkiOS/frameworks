// FindScriptRun, whose result is a structure that a Swift export can't give.
#if !defined(__APPLE__) && !defined(__LP64__)
#include "ClassicTypes.h"

typedef struct {
    SInt8 script, runVariant;
} ScriptRunStatus;

/// Tells how much of a text is of one script: all of it is Roman.
ScriptRunStatus FindScriptRun(const char *text, SInt32 length, SInt32 *used) {
    ScriptRunStatus roman = { 0, 0 };
    if (used) *used = text && length > 0 ? length : 0;
    return roman;
}
#endif
