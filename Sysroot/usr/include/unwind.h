/*
 * Unwinding the stack: the language-independent half of C++ exceptions,
 * from "Itanium C++ ABI: Exception Handling", level I, with the calls for
 * backtraces that GCC added to it.
 */
#ifndef _SYSROOT_UNWIND_H
#define _SYSROOT_UNWIND_H

#include <stdint.h>
#include <sys/cdefs.h>

typedef enum {
    _URC_NO_REASON,
    _URC_FOREIGN_EXCEPTION_CAUGHT,
    _URC_FATAL_PHASE2_ERROR,
    _URC_FATAL_PHASE1_ERROR,
    _URC_NORMAL_STOP,
    _URC_END_OF_STACK,
    _URC_HANDLER_FOUND,
    _URC_INSTALL_CONTEXT,
    _URC_CONTINUE_UNWIND
} _Unwind_Reason_Code;

/* What a personality routine is asked to do: a set of these. */
typedef enum {
    _UA_SEARCH_PHASE = 1 << 0,
    _UA_CLEANUP_PHASE = 1 << 1,
    _UA_HANDLER_FRAME = 1 << 2,
    _UA_FORCE_UNWIND = 1 << 3,
    _UA_END_OF_STACK = 1 << 4
} _Unwind_Action;

/* A frame being unwound, known only through the functions below. */
typedef struct _Unwind_Context _Unwind_Context;

/* The head of every exception; the language's own part comes before it. */
typedef uint64_t _Unwind_Exception_Class;
typedef struct _Unwind_Exception _Unwind_Exception;
struct _Unwind_Exception {
    _Unwind_Exception_Class exception_class;
    void (*exception_cleanup)(_Unwind_Reason_Code why, _Unwind_Exception *exception);
    uintptr_t private_1;
    uintptr_t private_2;
} __attribute__((__aligned__));

/* What a language supplies for its frames, and what the callers of
 * _Unwind_ForcedUnwind() and _Unwind_Backtrace() supply. */
typedef _Unwind_Reason_Code (*_Unwind_Personality_Fn)(int version, _Unwind_Action actions, uint64_t exception_class,
                                                      _Unwind_Exception *exception, struct _Unwind_Context *context);
typedef _Unwind_Reason_Code (*_Unwind_Stop_Fn)(int version, _Unwind_Action actions,
                                               _Unwind_Exception_Class exception_class, _Unwind_Exception *exception,
                                               struct _Unwind_Context *context, void *argument);
typedef _Unwind_Reason_Code (*_Unwind_Trace_Fn)(struct _Unwind_Context *context, void *argument);

__BEGIN_DECLS

/* Throwing. The first returns only if it fails. */
extern _Unwind_Reason_Code _Unwind_RaiseException(_Unwind_Exception *exception);
extern _Unwind_Reason_Code _Unwind_ForcedUnwind(_Unwind_Exception *exception, _Unwind_Stop_Fn stop, void *argument);
extern _Unwind_Reason_Code _Unwind_Resume_or_Rethrow(_Unwind_Exception *exception);
extern void _Unwind_Resume(_Unwind_Exception *exception);
extern void _Unwind_DeleteException(_Unwind_Exception *exception);

/* A frame's registers: any one, the place it will return to, and the value
 * of the stack pointer before the call. */
extern uintptr_t _Unwind_GetGR(struct _Unwind_Context *context, int index);
extern void _Unwind_SetGR(struct _Unwind_Context *context, int index, uintptr_t value);
extern uintptr_t _Unwind_GetIP(struct _Unwind_Context *context);
extern void _Unwind_SetIP(struct _Unwind_Context *context, uintptr_t value);
extern uintptr_t _Unwind_GetIPInfo(struct _Unwind_Context *context, int *before_instruction);
extern uintptr_t _Unwind_GetCFA(struct _Unwind_Context *context);

/* The function a frame is in. */
extern uintptr_t _Unwind_GetRegionStart(struct _Unwind_Context *context);
extern uintptr_t _Unwind_GetLanguageSpecificData(struct _Unwind_Context *context);
extern uintptr_t _Unwind_GetDataRelBase(struct _Unwind_Context *context);
extern uintptr_t _Unwind_GetTextRelBase(struct _Unwind_Context *context);
extern void *_Unwind_FindEnclosingFunction(void *address);

/* Calls a function for each frame, from the caller's out. */
extern _Unwind_Reason_Code _Unwind_Backtrace(_Unwind_Trace_Fn trace, void *argument);

__END_DECLS

#endif
