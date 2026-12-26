/*
 * XPC: messages between processes, and the objects they are made of. See
 * xpc(3), xpc_object(3) and "XPC" in Apple's documentation. This header has
 * the objects, and includes the rest of the library's.
 *
 * A function that reads a value gives zero, false or NULL if the object is
 * of another kind, or if there is nothing under the key; times are in
 * nanoseconds since 1970.
 */
#ifndef _SYSROOT_XPC_XPC_H
#define _SYSROOT_XPC_XPC_H

#include <bsm/audit.h>
#include <mach/message.h>
#include <stdarg.h>
#include <sys/types.h>
#include <unistd.h>
#include <uuid/uuid.h>
#include <xpc/base.h>

#include <xpc/activity.h>
#include <xpc/connection.h>
#include <xpc/endpoint.h>
#include <xpc/listener.h>
#include <xpc/peer_requirement.h>
#include <xpc/rich_error.h>
#include <xpc/session.h>

#define XPC_API_VERSION 20200610

OS_ASSUME_NONNULL_BEGIN

/* The kinds of object. Those of connections, endpoints, activities, sessions
 * and rich errors are in the headers of each. */
_SYSROOT_XPC_TYPE(null)
_SYSROOT_XPC_TYPE(bool)
_SYSROOT_XPC_TYPE(int64)
_SYSROOT_XPC_TYPE(uint64)
_SYSROOT_XPC_TYPE(double)
_SYSROOT_XPC_TYPE(date)
_SYSROOT_XPC_TYPE(data)
_SYSROOT_XPC_TYPE(string)
_SYSROOT_XPC_TYPE(uuid)
_SYSROOT_XPC_TYPE(fd)
_SYSROOT_XPC_TYPE(shmem)
_SYSROOT_XPC_TYPE(array)
_SYSROOT_XPC_TYPE(dictionary)
_SYSROOT_XPC_TYPE(error)
#define XPC_TYPE_NULL (&_xpc_type_null)
#define XPC_TYPE_BOOL (&_xpc_type_bool)
#define XPC_TYPE_INT64 (&_xpc_type_int64)
#define XPC_TYPE_UINT64 (&_xpc_type_uint64)
#define XPC_TYPE_DOUBLE (&_xpc_type_double)
#define XPC_TYPE_DATE (&_xpc_type_date)
#define XPC_TYPE_DATA (&_xpc_type_data)
#define XPC_TYPE_STRING (&_xpc_type_string)
#define XPC_TYPE_UUID (&_xpc_type_uuid)
#define XPC_TYPE_FD (&_xpc_type_fd)
#define XPC_TYPE_SHMEM (&_xpc_type_shmem)
#define XPC_TYPE_ARRAY (&_xpc_type_array)
#define XPC_TYPE_DICTIONARY (&_xpc_type_dictionary)
#define XPC_TYPE_ERROR (&_xpc_type_error)

/* Any object: its kind, and the name of one; whether two have equal values;
 * a hash that agrees with that; a deep copy, for the kinds that have one;
 * and a text to print, which free(3) takes. */
OS_EXPORT xpc_type_t xpc_get_type(xpc_object_t object) OS_WARN_RESULT;
OS_EXPORT const char *xpc_type_get_name(xpc_type_t type);
OS_EXPORT bool xpc_equal(xpc_object_t first, xpc_object_t second) OS_WARN_RESULT;
OS_EXPORT size_t xpc_hash(xpc_object_t object) OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t _Nullable xpc_copy(xpc_object_t object) OS_WARN_RESULT;
OS_EXPORT char *xpc_copy_description(xpc_object_t object) OS_WARN_RESULT;

/* Reference counting, which is an error where the compiler does it. */
OS_EXPORT xpc_object_t xpc_retain(xpc_object_t object);
OS_EXPORT void xpc_release(xpc_object_t object);
#if __has_feature(objc_arc) && !OS_OBJECT_SWIFT3
#define xpc_retain(object) [(object) retain]
#define xpc_release(object) [(object) release]
#endif

/* No value; and the two booleans, which are the same object each time. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_null_create(void) OS_WARN_RESULT;
_SYSROOT_OS_DATA(const struct _xpc_bool_s _xpc_bool_true)
_SYSROOT_OS_DATA(const struct _xpc_bool_s _xpc_bool_false)
#define XPC_BOOL_TRUE _SYSROOT_XPC_CONSTANT(_xpc_bool_true)
#define XPC_BOOL_FALSE _SYSROOT_XPC_CONSTANT(_xpc_bool_false)
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_bool_create(bool value) OS_WARN_RESULT;
OS_EXPORT bool xpc_bool_get_value(xpc_object_t object);

/* Numbers. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_int64_create(int64_t value) OS_WARN_RESULT;
OS_EXPORT int64_t xpc_int64_get_value(xpc_object_t object) OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_uint64_create(uint64_t value) OS_WARN_RESULT;
OS_EXPORT uint64_t xpc_uint64_get_value(xpc_object_t object) OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_double_create(double value) OS_WARN_RESULT;
OS_EXPORT double xpc_double_get_value(xpc_object_t object) OS_WARN_RESULT;

/* Dates: one given, and now. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_date_create(int64_t nanoseconds) OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_date_create_from_current(void) OS_WARN_RESULT;
OS_EXPORT int64_t xpc_date_get_value(xpc_object_t object) OS_WARN_RESULT;

/* Bytes: a copy of a buffer, or dispatch's. The pointer is the object's own.
 * xpc_data_get_bytes() copies some out, and gives how many. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_data_create(const void *_Nullable bytes, size_t count) OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_data_create_with_dispatch_data(dispatch_data_t data) OS_WARN_RESULT;
OS_EXPORT size_t xpc_data_get_length(xpc_object_t object) OS_WARN_RESULT;
OS_EXPORT const void *_Nullable xpc_data_get_bytes_ptr(xpc_object_t object) OS_WARN_RESULT;
OS_EXPORT size_t xpc_data_get_bytes(xpc_object_t object, void *into, size_t offset, size_t count) OS_WARN_RESULT;

/* Strings: UTF-8, copied, and ended by a zero that the length leaves out. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_string_create(const char *text) OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_string_create_with_format(const char *format, ...)
    OS_FORMAT_PRINTF(1, 2) OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_string_create_with_format_and_arguments(const char *format,
                                                                                        va_list values)
    OS_FORMAT_PRINTF(1, 0) OS_WARN_RESULT;
OS_EXPORT size_t xpc_string_get_length(xpc_object_t object) OS_WARN_RESULT;
OS_EXPORT const char *_Nullable xpc_string_get_string_ptr(xpc_object_t object) OS_WARN_RESULT;

/* A UUID's 16 bytes. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_uuid_create(const unsigned char *bytes) OS_WARN_RESULT;
OS_EXPORT const uint8_t *_Nullable xpc_uuid_get_bytes(xpc_object_t object);

/* A file that is open. Each end has a descriptor of its own: the object has
 * a duplicate, and gives another, which is the caller's to close. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t _Nullable xpc_fd_create(int descriptor) OS_WARN_RESULT;
OS_EXPORT int xpc_fd_dup(xpc_object_t object) OS_WARN_RESULT;

/* Memory from mmap(2) or mach_vm_allocate(), to share. Mapping it gives how
 * much there is, or 0, and where; vm_deallocate() or munmap(2) undoes it. */
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_shmem_create(void *memory, size_t size) OS_WARN_RESULT;
OS_EXPORT size_t xpc_shmem_map(xpc_object_t object, void *_Nullable *_Nonnull memory) OS_WARN_RESULT;

/*
 * Arrays. An index must be below the count, or XPC_ARRAY_APPEND for a
 * function that sets a value, which then adds one. The array keeps its
 * values, and what the get functions return is still its own.
 */
#define XPC_ARRAY_APPEND (~(size_t)0)
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_array_create(const xpc_object_t _Nonnull *_Nullable values,
                                                             size_t count)
    OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_array_create_empty(void) OS_WARN_RESULT;
OS_EXPORT size_t xpc_array_get_count(xpc_object_t array) OS_WARN_RESULT;
OS_EXPORT xpc_object_t xpc_array_get_value(xpc_object_t array, size_t index);
OS_EXPORT void xpc_array_set_value(xpc_object_t array, size_t index, xpc_object_t value);
OS_EXPORT void xpc_array_append_value(xpc_object_t array, xpc_object_t value);

/* Calls a block for each value, in order, until one says false; and gives
 * whether none did. */
#ifdef __BLOCKS__
typedef bool (^xpc_array_applier_t)(size_t index, xpc_object_t value);
OS_EXPORT bool xpc_array_apply(xpc_object_t array, OS_NOESCAPE xpc_array_applier_t applier);
#endif

/* An array's values without the objects around them. */
OS_EXPORT bool xpc_array_get_bool(xpc_object_t array, size_t index) OS_WARN_RESULT;
OS_EXPORT int64_t xpc_array_get_int64(xpc_object_t array, size_t index) OS_WARN_RESULT;
OS_EXPORT uint64_t xpc_array_get_uint64(xpc_object_t array, size_t index) OS_WARN_RESULT;
OS_EXPORT double xpc_array_get_double(xpc_object_t array, size_t index) OS_WARN_RESULT;
OS_EXPORT int64_t xpc_array_get_date(xpc_object_t array, size_t index) OS_WARN_RESULT;
OS_EXPORT const void *_Nullable xpc_array_get_data(xpc_object_t array, size_t index, size_t *_Nullable count)
    OS_WARN_RESULT;
OS_EXPORT const char *_Nullable xpc_array_get_string(xpc_object_t array, size_t index) OS_WARN_RESULT;
OS_EXPORT const uint8_t *_Nullable xpc_array_get_uuid(xpc_object_t array, size_t index) OS_WARN_RESULT;
OS_EXPORT xpc_object_t _Nullable xpc_array_get_array(xpc_object_t array, size_t index) OS_WARN_RESULT;
OS_EXPORT xpc_object_t _Nullable xpc_array_get_dictionary(xpc_object_t array, size_t index) OS_WARN_RESULT;
OS_EXPORT int xpc_array_dup_fd(xpc_object_t array, size_t index) OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_connection_t _Nullable xpc_array_create_connection(xpc_object_t array, size_t index)
    OS_WARN_RESULT;

OS_EXPORT void xpc_array_set_bool(xpc_object_t array, size_t index, bool value);
OS_EXPORT void xpc_array_set_int64(xpc_object_t array, size_t index, int64_t value);
OS_EXPORT void xpc_array_set_uint64(xpc_object_t array, size_t index, uint64_t value);
OS_EXPORT void xpc_array_set_double(xpc_object_t array, size_t index, double value);
OS_EXPORT void xpc_array_set_date(xpc_object_t array, size_t index, int64_t nanoseconds);
OS_EXPORT void xpc_array_set_data(xpc_object_t array, size_t index, const void *_Nullable bytes, size_t count);
OS_EXPORT void xpc_array_set_string(xpc_object_t array, size_t index, const char *text);
OS_EXPORT void xpc_array_set_uuid(xpc_object_t array, size_t index, const unsigned char *bytes);
OS_EXPORT void xpc_array_set_fd(xpc_object_t array, size_t index, int descriptor);
OS_EXPORT void xpc_array_set_connection(xpc_object_t array, size_t index, xpc_connection_t connection);

/*
 * Dictionaries, with strings for keys: every message is one. A NULL value
 * takes a key out. The reply to a message is a dictionary made from it, and
 * is sent on the connection the message came by, which is NULL for one that
 * did not come.
 */
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_dictionary_create(const char *const _Nonnull *_Nullable keys,
                                                                  const xpc_object_t _Nullable *_Nullable values,
                                                                  size_t count) OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t xpc_dictionary_create_empty(void) OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_object_t _Nullable xpc_dictionary_create_reply(xpc_object_t message) OS_WARN_RESULT;
OS_EXPORT xpc_connection_t _Nullable xpc_dictionary_get_remote_connection(xpc_object_t message) OS_WARN_RESULT;
OS_EXPORT size_t xpc_dictionary_get_count(xpc_object_t dictionary) OS_WARN_RESULT;
OS_EXPORT xpc_object_t _Nullable xpc_dictionary_get_value(xpc_object_t dictionary, const char *key) OS_WARN_RESULT;
OS_EXPORT void xpc_dictionary_set_value(xpc_object_t dictionary, const char *key, xpc_object_t _Nullable value);

/* As xpc_array_apply(), in no order. */
#ifdef __BLOCKS__
typedef bool (^xpc_dictionary_applier_t)(const char *key, xpc_object_t value);
OS_EXPORT bool xpc_dictionary_apply(xpc_object_t dictionary, OS_NOESCAPE xpc_dictionary_applier_t applier);
#endif

/* A dictionary's values without the objects around them. */
OS_EXPORT bool xpc_dictionary_get_bool(xpc_object_t dictionary, const char *key) OS_WARN_RESULT;
OS_EXPORT int64_t xpc_dictionary_get_int64(xpc_object_t dictionary, const char *key) OS_WARN_RESULT;
OS_EXPORT uint64_t xpc_dictionary_get_uint64(xpc_object_t dictionary, const char *key) OS_WARN_RESULT;
OS_EXPORT double xpc_dictionary_get_double(xpc_object_t dictionary, const char *key) OS_WARN_RESULT;
OS_EXPORT int64_t xpc_dictionary_get_date(xpc_object_t dictionary, const char *key) OS_WARN_RESULT;
OS_EXPORT const void *_Nullable xpc_dictionary_get_data(xpc_object_t dictionary, const char *key,
                                                        size_t *_Nullable count) OS_WARN_RESULT;
OS_EXPORT const char *_Nullable xpc_dictionary_get_string(xpc_object_t dictionary, const char *key) OS_WARN_RESULT;
OS_EXPORT const uint8_t *_Nullable xpc_dictionary_get_uuid(xpc_object_t dictionary, const char *key) OS_WARN_RESULT;
OS_EXPORT xpc_object_t _Nullable xpc_dictionary_get_array(xpc_object_t dictionary, const char *key) OS_WARN_RESULT;
OS_EXPORT xpc_object_t _Nullable xpc_dictionary_get_dictionary(xpc_object_t dictionary, const char *key) OS_WARN_RESULT;
OS_EXPORT int xpc_dictionary_dup_fd(xpc_object_t dictionary, const char *key) OS_WARN_RESULT;
OS_EXPORT XPC_RETURNS_RETAINED xpc_connection_t _Nullable xpc_dictionary_create_connection(xpc_object_t dictionary,
                                                                                         const char *key)
    OS_WARN_RESULT;
OS_EXPORT mach_port_t xpc_dictionary_copy_mach_send(xpc_object_t dictionary, const char *key) OS_WARN_RESULT;

OS_EXPORT void xpc_dictionary_set_bool(xpc_object_t dictionary, const char *key, bool value);
OS_EXPORT void xpc_dictionary_set_int64(xpc_object_t dictionary, const char *key, int64_t value);
OS_EXPORT void xpc_dictionary_set_uint64(xpc_object_t dictionary, const char *key, uint64_t value);
OS_EXPORT void xpc_dictionary_set_double(xpc_object_t dictionary, const char *key, double value);
OS_EXPORT void xpc_dictionary_set_date(xpc_object_t dictionary, const char *key, int64_t nanoseconds);
OS_EXPORT void xpc_dictionary_set_data(xpc_object_t dictionary, const char *key, const void *_Nullable bytes,
                                       size_t count);
OS_EXPORT void xpc_dictionary_set_string(xpc_object_t dictionary, const char *key, const char *text);
OS_EXPORT void xpc_dictionary_set_uuid(xpc_object_t dictionary, const char *key, const unsigned char *bytes);
OS_EXPORT void xpc_dictionary_set_fd(xpc_object_t dictionary, const char *key, int descriptor);
OS_EXPORT void xpc_dictionary_set_connection(xpc_object_t dictionary, const char *key, xpc_connection_t connection);
OS_EXPORT void xpc_dictionary_set_mach_send(xpc_object_t dictionary, const char *key, mach_port_t port);

/* A service's main(): each connection made to it goes to the function. */
typedef void (*xpc_connection_handler_t)(xpc_connection_t connection);
OS_EXPORT void xpc_main(xpc_connection_handler_t handler) OS_NORETURN;

/* While a transaction is open, launchd does not end an idle process. */
OS_EXPORT void xpc_transaction_begin(void);
OS_EXPORT void xpc_transaction_end(void);

/* The events of a stream that the job's launchd property list asks for; each
 * has its name under XPC_EVENT_KEY_NAME. */
_SYSROOT_OS_DATA(const char *const _xpc_event_key_name)
#define XPC_EVENT_KEY_NAME _xpc_event_key_name
#ifdef __BLOCKS__
OS_EXPORT void xpc_set_event_stream_handler(const char *stream, dispatch_queue_t _Nullable queue,
                                            _SYSROOT_XPC_CONCURRENT(xpc_handler_t) handler);
#endif

OS_ASSUME_NONNULL_END

#endif
