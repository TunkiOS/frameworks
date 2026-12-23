#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <stdlib.h>
#include <stdbool.h>
#include <stdint.h>
#ifdef __OBJC__

@protocol OS_nw_txt_record <NSObject>
@end

/// A TXT record: the keys and values that a Bonjour service tells of itself.
typedef NSObject<OS_nw_txt_record> *nw_txt_record_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_txt_record;
/// A TXT record: the keys and values that a Bonjour service tells of itself.
typedef struct nw_txt_record *nw_txt_record_t;
#endif

/// What a record has under a key.
typedef enum {
    /// The record isn't made of keys and values.
    nw_txt_record_find_key_invalid = 0,
    /// It doesn't have the key.
    nw_txt_record_find_key_not_present = 1,
    /// It has the key, without a value.
    nw_txt_record_find_key_no_value = 2,
    /// It has the key, with a value of no bytes.
    nw_txt_record_find_key_empty_value = 3,
    /// It has the key, with a value.
    nw_txt_record_find_key_non_empty_value = 4
} nw_txt_record_find_key_t;
/// Makes a record from the bytes that DNS has for it.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_txt_record_t _Nonnull nw_txt_record_create_with_bytes(const uint8_t * _Nonnull txt_bytes, size_t txt_len);
/// Makes a record without keys.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_txt_record_t _Nonnull nw_txt_record_create_dictionary(void);
/// Copies a record.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_txt_record_t _Nullable nw_txt_record_copy(nw_txt_record_t _Nullable txt_record);
/// What the record has under a key. Large and small letters are the same.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_txt_record_find_key_t nw_txt_record_find_key(nw_txt_record_t _Nonnull txt_record, const char * _Nonnull key);
/// A block that gets a key, what is there under it, and its value.
typedef bool (^nw_txt_record_access_key_t)(const char * _Nonnull, const nw_txt_record_find_key_t, const uint8_t * _Nullable, const size_t);
/// Calls a block with the value of a key, and returns what it says.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_access_key(nw_txt_record_t _Nonnull txt_record, const char * _Nonnull key, nw_txt_record_access_key_t _Nonnull access_value);
/// Sets a key and its value, which can be `NULL`. Returns `false` if the record can't have them.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_set_key(nw_txt_record_t _Nonnull txt_record, const char * _Nonnull key, const uint8_t * _Nullable value, size_t value_len);
/// Takes a key out of the record. Returns whether it was there.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_remove_key(nw_txt_record_t _Nonnull txt_record, const char * _Nonnull key);
/// How many keys the record has.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) size_t nw_txt_record_get_key_count(nw_txt_record_t _Nullable txt_record);
/// A block that gets the bytes of a record.
typedef bool (^nw_txt_record_access_bytes_t)(const uint8_t * _Nonnull, size_t);
/// Calls a block with the bytes of the record, and returns what it says.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_access_bytes(nw_txt_record_t _Nonnull txt_record, nw_txt_record_access_bytes_t _Nonnull access_bytes);
/// A block that gets a key, what is there under it, and its value, and says whether it wants the next.
typedef bool (^nw_txt_record_applier_t)(const char * _Nonnull, const nw_txt_record_find_key_t, const uint8_t * _Nonnull, const size_t);
/// Gives each key of the record. Returns `false` if the block wanted no more.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_apply(nw_txt_record_t _Nonnull txt_record, nw_txt_record_applier_t _Nonnull applier);
/// Whether two records have the same keys and values, in any order.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_is_equal(nw_txt_record_t _Nullable left, nw_txt_record_t _Nullable right);
/// Whether the record is made of keys and values.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_is_dictionary(nw_txt_record_t _Nonnull txt_record);

#ifdef __cplusplus
}
#endif
