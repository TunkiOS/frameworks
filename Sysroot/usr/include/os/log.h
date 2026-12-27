/*
 * The unified log. The compiler checks a message's format and packs its
 * arguments (see __builtin_os_log_format in clang's documentation), and the
 * library stores both; the text is made when somebody reads the log. A
 * format is printf(3)'s, with "%{public}s" and "%{private}s" to say what
 * may be shown. See os_log(3).
 */
#ifndef _SYSROOT_OS_LOG_H
#define _SYSROOT_OS_LOG_H

#include <mach/mach_port.h>
#include <os/object.h>
#include <os/trace_base.h>
#include <stdbool.h>
#include <stdint.h>

/* A log: a subsystem, such as "com.example.app", and a category in it. */
#if OS_OBJECT_SWIFT3
__attribute__((__swift_name__("OSLog")))
#endif
OS_OBJECT_DECL_CLASS(os_log);

/* How much a message matters. The first three may not be kept, or not even
 * recorded; an error and a fault always are. In Swift the os overlay
 * supplies the values, as OSLogType.info and so on. */
typedef enum __attribute__((__swift_name__("OSLogType"))) : uint8_t {
    OS_LOG_TYPE_DEFAULT OS_SWIFT_NAME(OSLogType.default) = 0x00,
    OS_LOG_TYPE_INFO OS_SWIFT_NAME(OSLogType.info) = 0x01,
    OS_LOG_TYPE_DEBUG OS_SWIFT_NAME(OSLogType.debug) = 0x02,
    OS_LOG_TYPE_ERROR OS_SWIFT_NAME(OSLogType.error) = 0x10,
    OS_LOG_TYPE_FAULT OS_SWIFT_NAME(OSLogType.fault) = 0x11
} os_log_type_t;

/* The log of a program that names none, and one that records nothing. */
_SYSROOT_OS_DATA(struct os_log_s _os_log_default)
_SYSROOT_OS_DATA(struct os_log_s _os_log_disabled)
#define OS_LOG_DEFAULT _SYSROOT_OS_GLOBAL(os_log_t, _os_log_default)
#define OS_LOG_DISABLED _SYSROOT_OS_GLOBAL(os_log_t, _os_log_disabled)

/* The log of a subsystem and a category, the same one each time. */
__BEGIN_DECLS
extern __attribute__((__visibility__("default"))) OS_OBJECT_RETURNS_RETAINED os_log_t
os_log_create(const char *subsystem, const char *category)
    OS_NOTHROW OS_WARN_RESULT OS_SWIFT_NAME(OSLog.init(__subsystem:category:));
__END_DECLS

/* Whether messages of a type are recorded now. */
OS_EXPORT bool os_log_type_enabled(os_log_t log, os_log_type_t type)
    OS_NOTHROW OS_WARN_RESULT OS_SWIFT_NAME(OSLog.isEnabled(self:type:));

/* What the macros call: the image, the log, and the packed arguments, whose
 * bytes are the caller's. The last three make a message show up as what it
 * is in a backtrace. */
OS_EXPORT void _os_log_impl(void *image, os_log_t log, os_log_type_t type, const char *format, uint8_t *bytes,
                            uint32_t size) OS_NOTHROW;
OS_EXPORT void _os_log_debug_impl(void *image, os_log_t log, os_log_type_t type, const char *format, uint8_t *bytes,
                                  uint32_t size) OS_NOTHROW;
OS_EXPORT void _os_log_error_impl(void *image, os_log_t log, os_log_type_t type, const char *format, uint8_t *bytes,
                                  uint32_t size) OS_NOTHROW;
OS_EXPORT void _os_log_fault_impl(void *image, os_log_t log, os_log_type_t type, const char *format, uint8_t *bytes,
                                  uint32_t size) OS_NOTHROW;

/* The format goes where the log's reader looks for it, as a constant. */
#define _SYSROOT_OS_LOG(send, log, type, message, ...) \
    __extension__({ \
        os_log_t _sysroot_log = (log); \
        os_log_type_t _sysroot_type = (type); \
        if (os_log_type_enabled(_sysroot_log, _sysroot_type)) { \
            __attribute__((__section__("__TEXT,__oslogstring,cstring_literals"))) \
            static const char _sysroot_format[] = message; \
            __attribute__((__aligned__(16), __uninitialized__)) \
            uint8_t _sysroot_bytes[__builtin_os_log_format_buffer_size(message, ##__VA_ARGS__)]; \
            send(&__dso_handle, _sysroot_log, _sysroot_type, _sysroot_format, \
                 (uint8_t *)__builtin_os_log_format(_sysroot_bytes, message, ##__VA_ARGS__), \
                 (uint32_t)sizeof(_sysroot_bytes)); \
        } \
    })

/* Log a message. */
#define os_log_with_type(log, type, format, ...) _SYSROOT_OS_LOG(_os_log_impl, log, type, format, ##__VA_ARGS__)
#define os_log(log, format, ...) _SYSROOT_OS_LOG(_os_log_impl, log, OS_LOG_TYPE_DEFAULT, format, ##__VA_ARGS__)
#define os_log_info(log, format, ...) _SYSROOT_OS_LOG(_os_log_impl, log, OS_LOG_TYPE_INFO, format, ##__VA_ARGS__)
#define os_log_debug(log, format, ...) \
    _SYSROOT_OS_LOG(_os_log_debug_impl, log, OS_LOG_TYPE_DEBUG, format, ##__VA_ARGS__)
#define os_log_error(log, format, ...) \
    _SYSROOT_OS_LOG(_os_log_error_impl, log, OS_LOG_TYPE_ERROR, format, ##__VA_ARGS__)
#define os_log_fault(log, format, ...) \
    _SYSROOT_OS_LOG(_os_log_fault_impl, log, OS_LOG_TYPE_FAULT, format, ##__VA_ARGS__)

#endif
