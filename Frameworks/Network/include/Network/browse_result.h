#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <Network/endpoint.h>
#include <Network/interface.h>
#ifdef __OBJC__

@protocol OS_nw_browse_result <NSObject>
@end

typedef NSObject<OS_nw_browse_result> *nw_browse_result_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_browse_result;
typedef struct nw_browse_result *nw_browse_result_t;
#endif
typedef uint64_t nw_browse_result_change_t;

enum {
    nw_browse_result_change_invalid = 0,
    nw_browse_result_change_identical = 1,
    nw_browse_result_change_result_added = 2,
    nw_browse_result_change_result_removed = 4,
    nw_browse_result_change_interface_added = 8,
    nw_browse_result_change_interface_removed = 16,
    nw_browse_result_change_txt_record_changed = 32
};
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_endpoint_t _Nonnull nw_browse_result_copy_endpoint(nw_browse_result_t _Nonnull result);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_browse_result_change_t nw_browse_result_get_changes(nw_browse_result_t _Nullable old_result, nw_browse_result_t _Nullable new_result);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) size_t nw_browse_result_get_interfaces_count(nw_browse_result_t _Nonnull result);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_txt_record_t _Nullable nw_browse_result_copy_txt_record_object(nw_browse_result_t _Nonnull result);
typedef bool (^nw_browse_result_enumerate_interface_t)(nw_interface_t _Nonnull);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browse_result_enumerate_interfaces(nw_browse_result_t _Nonnull result, __attribute__((noescape)) nw_browse_result_enumerate_interface_t _Nonnull enumerator);

#ifdef __cplusplus
}
#endif
