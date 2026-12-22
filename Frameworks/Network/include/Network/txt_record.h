#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <stdlib.h>
#include <stdbool.h>
#include <stdint.h>
#ifdef __OBJC__

@protocol OS_nw_txt_record <NSObject>
@end

typedef NSObject<OS_nw_txt_record> *nw_txt_record_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_txt_record;
typedef struct nw_txt_record *nw_txt_record_t;
#endif

typedef enum {
    nw_txt_record_find_key_invalid = 0,
    nw_txt_record_find_key_not_present = 1,
    nw_txt_record_find_key_no_value = 2,
    nw_txt_record_find_key_empty_value = 3,
    nw_txt_record_find_key_non_empty_value = 4
} nw_txt_record_find_key_t;
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_txt_record_t _Nonnull nw_txt_record_create_with_bytes(const uint8_t * _Nonnull txt_bytes, size_t txt_len);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_txt_record_t _Nonnull nw_txt_record_create_dictionary(void);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_txt_record_t _Nullable nw_txt_record_copy(nw_txt_record_t _Nullable txt_record);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_txt_record_find_key_t nw_txt_record_find_key(nw_txt_record_t _Nonnull txt_record, const char * _Nonnull key);
typedef bool (^nw_txt_record_access_key_t)(const char * _Nonnull, const nw_txt_record_find_key_t, const uint8_t * _Nullable, const size_t);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_access_key(nw_txt_record_t _Nonnull txt_record, const char * _Nonnull key, nw_txt_record_access_key_t _Nonnull access_value);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_set_key(nw_txt_record_t _Nonnull txt_record, const char * _Nonnull key, const uint8_t * _Nullable value, size_t value_len);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_remove_key(nw_txt_record_t _Nonnull txt_record, const char * _Nonnull key);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) size_t nw_txt_record_get_key_count(nw_txt_record_t _Nullable txt_record);
typedef bool (^nw_txt_record_access_bytes_t)(const uint8_t * _Nonnull, size_t);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_access_bytes(nw_txt_record_t _Nonnull txt_record, nw_txt_record_access_bytes_t _Nonnull access_bytes);
typedef bool (^nw_txt_record_applier_t)(const char * _Nonnull, const nw_txt_record_find_key_t, const uint8_t * _Nonnull, const size_t);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_apply(nw_txt_record_t _Nonnull txt_record, nw_txt_record_applier_t _Nonnull applier);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_is_equal(nw_txt_record_t _Nullable left, nw_txt_record_t _Nullable right);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_txt_record_is_dictionary(nw_txt_record_t _Nonnull txt_record);

#ifdef __cplusplus
}
#endif
