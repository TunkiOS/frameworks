/* Function-like macros of <os/log.h>: writing messages to the unified log.
   The compiler packs a message's arguments, by the types its format names,
   with __builtin_os_log_format; the library gets the format and that buffer. */
#ifndef _SYSROOT_MACROS_OS_LOG_H_
#define _SYSROOT_MACROS_OS_LOG_H_

/* Whether messages of a type are recorded for log now, so that costly
   arguments need not be made for nothing. */
#define os_log_info_enabled(log) os_log_type_enabled((log), OS_LOG_TYPE_INFO)
#define os_log_debug_enabled(log) os_log_type_enabled((log), OS_LOG_TYPE_DEBUG)

/* Define var, the text of a format string (a literal), in the section where
   the log's readers look for formats. */
#define __sysroot_os_log_text(var, text) \
    static const char var[] __attribute__((__section__(OS_LOG_STRING_SECTION))) = text

/* Define var, room for a message's packed arguments, given its format and
   arguments; and pack them, for the last two arguments of the library's
   functions: the buffer and its size. */
#define __sysroot_os_log_room(var, ...) \
    uint8_t var[__builtin_os_log_format_buffer_size(__VA_ARGS__)] OS_LOG_UNINITIALIZED
#define __sysroot_os_log_pack(var, ...) \
    (uint8_t *)__builtin_os_log_format(var, __VA_ARGS__), (uint32_t)sizeof(var)

/* Log a message. log and type are evaluated once; the arguments of the
   format only if the message is to be recorded. */
#define os_log_with_type(log, type, format, ...) __extension__({ \
    OS_LOG_PRAGMA_PUSH \
    os_log_t __sysroot_log = (log); \
    os_log_type_t __sysroot_type = (type); \
    if (os_log_type_enabled(__sysroot_log, __sysroot_type)) { \
        __sysroot_os_log_text(__sysroot_text, format); \
        __sysroot_os_log_room(__sysroot_buffer, format, ##__VA_ARGS__); \
        _os_log_impl((void *)&__dso_handle, __sysroot_log, __sysroot_type, __sysroot_text, \
                     __sysroot_os_log_pack(__sysroot_buffer, format, ##__VA_ARGS__)); \
    } \
    OS_LOG_PRAGMA_POP \
})

/* The same, for each type of message. */
#define os_log(log, format, ...) \
    os_log_with_type(log, OS_LOG_TYPE_DEFAULT, format, ##__VA_ARGS__)
#define os_log_info(log, format, ...) \
    os_log_with_type(log, OS_LOG_TYPE_INFO, format, ##__VA_ARGS__)
#define os_log_debug(log, format, ...) \
    os_log_with_type(log, OS_LOG_TYPE_DEBUG, format, ##__VA_ARGS__)
#define os_log_error(log, format, ...) \
    os_log_with_type(log, OS_LOG_TYPE_ERROR, format, ##__VA_ARGS__)
#define os_log_fault(log, format, ...) \
    os_log_with_type(log, OS_LOG_TYPE_FAULT, format, ##__VA_ARGS__)

#endif
