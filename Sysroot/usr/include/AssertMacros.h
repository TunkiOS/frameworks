/*
 * Macros that check a condition as a function runs. By name:
 *
 *   __Check     only looks, and only in a debug build;
 *   __Verify    always evaluates its argument, and looks in a debug build;
 *   __Require   goes to a label when the condition fails, in every build.
 *
 * With n before the name the condition has to be false, and with _noErr the
 * argument is an error number that has to be 0. _Action takes a statement to
 * run when the condition fails, _String a text to add to the message, and
 * _Quiet gives no message. Messages are on the standard error, in debug
 * builds only: those with DEBUG not 0, or DEBUG_ASSERT_PRODUCTION_CODE 0.
 */
#ifndef _SYSROOT_ASSERTMACROS_H
#define _SYSROOT_ASSERTMACROS_H

#ifndef DEBUG_ASSERT_PRODUCTION_CODE
#if defined(DEBUG) && DEBUG + 0
#define DEBUG_ASSERT_PRODUCTION_CODE 0
#else
#define DEBUG_ASSERT_PRODUCTION_CODE 1
#endif
#endif

/* What a program can set: its name, the type of a value in a message, and
 * what a message does. */
#ifndef DEBUG_ASSERT_COMPONENT_NAME_STRING
#define DEBUG_ASSERT_COMPONENT_NAME_STRING ""
#endif
#ifndef DEBUG_ASSERT_ERROR_TYPE
#define DEBUG_ASSERT_ERROR_TYPE long
#endif
#ifndef DEBUG_ASSERT_MESSAGE
#include <stdio.h>
#define DEBUG_ASSERT_MESSAGE(component, condition, label, message, file, line, value) \
    fprintf(stderr, "AssertMacros: %s, %s file: %s, line: %d, value: %ld\n", condition, \
            (message) ? (message) : "", file, line, (long)(value))
#endif

/* All the macros are made of these: a message, in a debug build; and what to
 * do if a condition fails or an error is not 0. */
#if DEBUG_ASSERT_PRODUCTION_CODE
#define _SYSROOT_ASSERT_TELL(text, label, message, value) ((void)0)
#define _SYSROOT_ASSERT_LOOK(statement) do { } while (0)
#else
#define _SYSROOT_ASSERT_TELL(text, label, message, value) \
    DEBUG_ASSERT_MESSAGE(DEBUG_ASSERT_COMPONENT_NAME_STRING, text, label, message, __FILE__, __LINE__, value)
#define _SYSROOT_ASSERT_LOOK(statement) statement
#endif
#define _SYSROOT_ASSERT_TRUE(condition, text, label, message, ...) \
    do { \
        if (__builtin_expect(!(condition), 0)) { \
            _SYSROOT_ASSERT_TELL(text, label, message, 0); \
            __VA_ARGS__; \
        } \
    } while (0)
#define _SYSROOT_ASSERT_ZERO(error, text, label, message, ...) \
    do { \
        DEBUG_ASSERT_ERROR_TYPE _sysroot_error = (DEBUG_ASSERT_ERROR_TYPE)(error); \
        if (__builtin_expect(_sysroot_error != 0, 0)) { \
            _SYSROOT_ASSERT_TELL(text, label, message, _sysroot_error); \
            __VA_ARGS__; \
        } \
    } while (0)
#define _SYSROOT_ASSERT_QUIET(condition, ...) \
    do { \
        if (__builtin_expect(!(condition), 0)) { \
            __VA_ARGS__; \
        } \
    } while (0)

/* A message by itself, and a condition for the compiler to check. */
#define __Debug_String(message) _SYSROOT_ASSERT_LOOK(_SYSROOT_ASSERT_TELL("", "", message, 0))
#ifdef __cplusplus
#define __Check_Compile_Time(condition) static_assert(condition, #condition)
#else
#define __Check_Compile_Time(condition) _Static_assert(condition, #condition)
#endif

/* Looking, in a debug build. */
#define __Check(condition) _SYSROOT_ASSERT_LOOK(_SYSROOT_ASSERT_TRUE(condition, #condition, "", "", (void)0))
#define __Check_String(condition, message) \
    _SYSROOT_ASSERT_LOOK(_SYSROOT_ASSERT_TRUE(condition, #condition, "", message, (void)0))
#define __Check_noErr(error) _SYSROOT_ASSERT_LOOK(_SYSROOT_ASSERT_ZERO(error, #error " == 0 ", "", "", (void)0))
#define __Check_noErr_String(error, message) \
    _SYSROOT_ASSERT_LOOK(_SYSROOT_ASSERT_ZERO(error, #error " == 0 ", "", message, (void)0))
#define __nCheck(condition) _SYSROOT_ASSERT_LOOK(_SYSROOT_ASSERT_TRUE(!(condition), "!(" #condition ")", "", "", (void)0))
#define __nCheck_String(condition, message) \
    _SYSROOT_ASSERT_LOOK(_SYSROOT_ASSERT_TRUE(!(condition), "!(" #condition ")", "", message, (void)0))

/* Evaluating always. */
#define __Verify(condition) _SYSROOT_ASSERT_TRUE(condition, #condition, "", "", (void)0)
#define __Verify_String(condition, message) _SYSROOT_ASSERT_TRUE(condition, #condition, "", message, (void)0)
#define __Verify_Action(condition, action) _SYSROOT_ASSERT_TRUE(condition, #condition, "", "", action)
#define __Verify_noErr(error) _SYSROOT_ASSERT_ZERO(error, #error " == 0 ", "", "", (void)0)
#define __Verify_noErr_String(error, message) _SYSROOT_ASSERT_ZERO(error, #error " == 0 ", "", message, (void)0)
#define __Verify_noErr_Action(error, action) _SYSROOT_ASSERT_ZERO(error, #error " == 0 ", "", "", action)
#define __nVerify(condition) _SYSROOT_ASSERT_TRUE(!(condition), "!(" #condition ")", "", "", (void)0)
#define __nVerify_String(condition, message) \
    _SYSROOT_ASSERT_TRUE(!(condition), "!(" #condition ")", "", message, (void)0)

/* Leaving for a label. */
#define __Require(condition, label) _SYSROOT_ASSERT_TRUE(condition, #condition, #label, "", goto label)
#define __Require_String(condition, label, message) \
    _SYSROOT_ASSERT_TRUE(condition, #condition, #label, message, goto label)
#define __Require_Action(condition, label, action) \
    _SYSROOT_ASSERT_TRUE(condition, #condition, #label, "", { action; } goto label)
#define __Require_Action_String(condition, label, action, message) \
    _SYSROOT_ASSERT_TRUE(condition, #condition, #label, message, { action; } goto label)
#define __Require_Quiet(condition, label) _SYSROOT_ASSERT_QUIET(condition, goto label)
#define __Require_Action_Quiet(condition, label, action) \
    _SYSROOT_ASSERT_QUIET(condition, { action; } goto label)

#define __nRequire(condition, label) \
    _SYSROOT_ASSERT_TRUE(!(condition), "!(" #condition ")", #label, "", goto label)
#define __nRequire_String(condition, label, message) \
    _SYSROOT_ASSERT_TRUE(!(condition), "!(" #condition ")", #label, message, goto label)
#define __nRequire_Action(condition, label, action) \
    _SYSROOT_ASSERT_TRUE(!(condition), "!(" #condition ")", #label, "", { action; } goto label)
#define __nRequire_Action_String(condition, label, action, message) \
    _SYSROOT_ASSERT_TRUE(!(condition), "!(" #condition ")", #label, message, { action; } goto label)
#define __nRequire_Quiet(condition, label) _SYSROOT_ASSERT_QUIET(!(condition), goto label)
#define __nRequire_Action_Quiet(condition, label, action) \
    _SYSROOT_ASSERT_QUIET(!(condition), { action; } goto label)

#define __Require_noErr(error, label) _SYSROOT_ASSERT_ZERO(error, #error " == 0 ", #label, "", goto label)
#define __Require_noErr_String(error, label, message) \
    _SYSROOT_ASSERT_ZERO(error, #error " == 0 ", #label, message, goto label)
#define __Require_noErr_Action(error, label, action) \
    _SYSROOT_ASSERT_ZERO(error, #error " == 0 ", #label, "", { action; } goto label)
#define __Require_noErr_Action_String(error, label, action, message) \
    _SYSROOT_ASSERT_ZERO(error, #error " == 0 ", #label, message, { action; } goto label)
#define __Require_noErr_Quiet(error, label) _SYSROOT_ASSERT_QUIET((error) == 0, goto label)
#define __Require_noErr_Action_Quiet(error, label, action) \
    _SYSROOT_ASSERT_QUIET((error) == 0, { action; } goto label)

/* The names they had first, for a program that asks for them: they are
 * common words. */
#ifndef __ASSERT_MACROS_DEFINE_VERSIONS_WITHOUT_UNDERSCORES
#define __ASSERT_MACROS_DEFINE_VERSIONS_WITHOUT_UNDERSCORES 0
#endif
#if __ASSERT_MACROS_DEFINE_VERSIONS_WITHOUT_UNDERSCORES
#define debug_string(message) __Debug_String(message)
#define check_compile_time(condition) __Check_Compile_Time(condition)
#define check(condition) __Check(condition)
#define check_string(condition, message) __Check_String(condition, message)
#define check_noerr(error) __Check_noErr(error)
#define check_noerr_string(error, message) __Check_noErr_String(error, message)
#define ncheck(condition) __nCheck(condition)
#define ncheck_string(condition, message) __nCheck_String(condition, message)
#define verify(condition) __Verify(condition)
#define verify_string(condition, message) __Verify_String(condition, message)
#define verify_action(condition, action) __Verify_Action(condition, action)
#define verify_noerr(error) __Verify_noErr(error)
#define verify_noerr_string(error, message) __Verify_noErr_String(error, message)
#define verify_noerr_action(error, action) __Verify_noErr_Action(error, action)
#define nverify(condition) __nVerify(condition)
#define nverify_string(condition, message) __nVerify_String(condition, message)
#define require(condition, label) __Require(condition, label)
#define require_string(condition, label, message) __Require_String(condition, label, message)
#define require_action(condition, label, action) __Require_Action(condition, label, action)
#define require_action_string(condition, label, action, message) __Require_Action_String(condition, label, action, message)
#define require_quiet(condition, label) __Require_Quiet(condition, label)
#define require_action_quiet(condition, label, action) __Require_Action_Quiet(condition, label, action)
#define nrequire(condition, label) __nRequire(condition, label)
#define nrequire_string(condition, label, message) __nRequire_String(condition, label, message)
#define nrequire_action(condition, label, action) __nRequire_Action(condition, label, action)
#define nrequire_action_string(condition, label, action, message) __nRequire_Action_String(condition, label, action, message)
#define nrequire_quiet(condition, label) __nRequire_Quiet(condition, label)
#define nrequire_action_quiet(condition, label, action) __nRequire_Action_Quiet(condition, label, action)
#define require_noerr(error, label) __Require_noErr(error, label)
#define require_noerr_string(error, label, message) __Require_noErr_String(error, label, message)
#define require_noerr_action(error, label, action) __Require_noErr_Action(error, label, action)
#define require_noerr_action_string(error, label, action, message) __Require_noErr_Action_String(error, label, action, message)
#define require_noerr_quiet(error, label) __Require_noErr_Quiet(error, label)
#define require_noerr_action_quiet(error, label, action) __Require_noErr_Action_Quiet(error, label, action)
#endif

#endif
