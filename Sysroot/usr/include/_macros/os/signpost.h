/* Function-like macros of <os/signpost.h>: marking events and intervals in
   the unified log. A name is a string literal; what may follow it is an
   os_log format, also a literal, and the format's arguments. */
#ifndef _SYSROOT_MACROS_OS_SIGNPOST_H_
#define _SYSROOT_MACROS_OS_SIGNPOST_H_

#if defined(__OBJC__)
/* The signpost identifier that stands for an object, for a given log. */
#define os_signpost_id_make_with_id(log, ptr) \
    os_signpost_id_make_with_pointer((log), (__bridge const void *)(id)(ptr))
#endif

/* The first argument of a list. */
#define __sysroot_os_first(first, ...) first

/* Emit a signpost of a type with emitfn, a function with the parameters of
   _os_signpost_emit_with_name_impl. log, type and spid are evaluated once,
   the arguments of the format only if the signpost is recorded: the log is
   enabled for signposts and spid is an identifier. The empty literal ahead
   of the variadic part is the format when there is none. */
#define _os_signpost_emit_with_type(emitfn, log, type, spid, name, ...) __extension__({ \
    OS_LOG_PRAGMA_PUSH \
    _Pragma("clang diagnostic ignored \"-Wformat-zero-length\"") \
    os_log_t __sysroot_log = (log); \
    os_signpost_type_t __sysroot_type = (type); \
    os_signpost_id_t __sysroot_spid = (spid); \
    if (__sysroot_spid != OS_SIGNPOST_ID_NULL && __sysroot_spid != OS_SIGNPOST_ID_INVALID \
        && os_signpost_enabled(__sysroot_log)) { \
        __sysroot_os_log_text(__sysroot_name, name); \
        __sysroot_os_log_text(__sysroot_text, __sysroot_os_first("" __VA_ARGS__, 0)); \
        __sysroot_os_log_room(__sysroot_buffer, "" __VA_ARGS__); \
        emitfn((void *)&__dso_handle, __sysroot_log, __sysroot_type, __sysroot_spid, \
               __sysroot_name, __sysroot_text, \
               __sysroot_os_log_pack(__sysroot_buffer, "" __VA_ARGS__)); \
    } \
    OS_LOG_PRAGMA_POP \
})
#define os_signpost_emit_with_type(log, type, spid, name, ...) \
    _os_signpost_emit_with_type(_os_signpost_emit_with_name_impl, log, type, spid, name, \
                                ##__VA_ARGS__)

/* The start and the end of an interval, matched by log, identifier and name,
   and an event that has no duration. */
#define os_signpost_interval_begin(log, interval_id, name, ...) \
    os_signpost_emit_with_type(log, OS_SIGNPOST_INTERVAL_BEGIN, interval_id, name, ##__VA_ARGS__)
#define os_signpost_interval_end(log, interval_id, name, ...) \
    os_signpost_emit_with_type(log, OS_SIGNPOST_INTERVAL_END, interval_id, name, ##__VA_ARGS__)
#define os_signpost_event_emit(log, event_id, name, ...) \
    os_signpost_emit_with_type(log, OS_SIGNPOST_EVENT, event_id, name, ##__VA_ARGS__)

#endif
