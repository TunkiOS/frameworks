/*
 * Signposts: marks in the log for tools that measure, at one moment or at
 * the start and end of an interval. A begin and an end belong together if
 * the log, the name and the identifier are the same. See "Recording
 * Performance Data" in Apple's documentation.
 */
#ifndef _SYSROOT_OS_SIGNPOST_H
#define _SYSROOT_OS_SIGNPOST_H

#include <os/log.h>

OS_ASSUME_NONNULL_BEGIN

/* An interval's identifier, and three that mean none, a mistake, and the
 * only interval of its name at a time. */
typedef uint64_t os_signpost_id_t;
#ifndef __swift__
#define OS_SIGNPOST_ID_NULL ((os_signpost_id_t)0)
#define OS_SIGNPOST_ID_INVALID (~(os_signpost_id_t)0)
#define OS_SIGNPOST_ID_EXCLUSIVE ((os_signpost_id_t)0xeeeeb0b5b2b2eeee)
#endif

/* A mark by itself, or an interval's. Swift has the values from the os
 * overlay. */
typedef enum __attribute__((__swift_name__("OSSignpostType"))) : uint8_t {
    OS_SIGNPOST_EVENT OS_SWIFT_NAME(OSSignpostType.event) = 0,
    OS_SIGNPOST_INTERVAL_BEGIN OS_SWIFT_NAME(OSSignpostType.begin) = 1,
    OS_SIGNPOST_INTERVAL_END OS_SWIFT_NAME(OSSignpostType.end) = 2
} os_signpost_type_t;

/* Whether somebody measures. */
OS_EXPORT bool os_signpost_enabled(os_log_t log) OS_NOTHROW OS_WARN_RESULT __attribute__((__swift_private__));

/* An identifier no other interval of the log has, and one for a pointer,
 * the same each time. */
OS_EXPORT os_signpost_id_t os_signpost_id_generate(os_log_t log) OS_NOTHROW OS_WARN_RESULT __attribute__((__swift_private__));
OS_EXPORT os_signpost_id_t os_signpost_id_make_with_pointer(os_log_t log, const void *_Nullable pointer)
    OS_NOTHROW OS_WARN_RESULT __attribute__((__swift_private__));

/* What the macros call, as in <os/log.h>. */
OS_EXPORT void _os_signpost_emit_with_name_impl(void *image, os_log_t log, os_signpost_type_t type,
                                                os_signpost_id_t identifier, const char *name, const char *format,
                                                uint8_t *bytes, uint32_t size) OS_NOTHROW;

#define _SYSROOT_OS_SIGNPOST(log, type, identifier, name, message, ...) \
    __extension__({ \
        os_log_t _sysroot_log = (log); \
        os_signpost_id_t _sysroot_id = (identifier); \
        if (_sysroot_id != OS_SIGNPOST_ID_NULL && _sysroot_id != OS_SIGNPOST_ID_INVALID && \
            os_signpost_enabled(_sysroot_log)) { \
            __attribute__((__section__("__TEXT,__oslogstring,cstring_literals"))) \
            static const char _sysroot_name[] = name; \
            __attribute__((__section__("__TEXT,__oslogstring,cstring_literals"))) \
            static const char _sysroot_format[] = message; \
            __attribute__((__aligned__(16), __uninitialized__)) \
            uint8_t _sysroot_bytes[__builtin_os_log_format_buffer_size(message, ##__VA_ARGS__)]; \
            _os_signpost_emit_with_name_impl( \
                &__dso_handle, _sysroot_log, type, _sysroot_id, _sysroot_name, _sysroot_format, \
                (uint8_t *)__builtin_os_log_format(_sysroot_bytes, message, ##__VA_ARGS__), \
                (uint32_t)sizeof(_sysroot_bytes)); \
        } \
    })

/* Mark a moment, a start or an end, with a message if one is given: what
 * follows the name is a format and its arguments. */
#define os_signpost_event_emit(log, identifier, name, ...) \
    _SYSROOT_OS_SIGNPOST(log, OS_SIGNPOST_EVENT, identifier, name, "" __VA_ARGS__)
#define os_signpost_interval_begin(log, identifier, name, ...) \
    _SYSROOT_OS_SIGNPOST(log, OS_SIGNPOST_INTERVAL_BEGIN, identifier, name, "" __VA_ARGS__)
#define os_signpost_interval_end(log, identifier, name, ...) \
    _SYSROOT_OS_SIGNPOST(log, OS_SIGNPOST_INTERVAL_END, identifier, name, "" __VA_ARGS__)

OS_ASSUME_NONNULL_END

#endif
