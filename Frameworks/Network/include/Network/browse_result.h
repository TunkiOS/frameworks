#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <Network/endpoint.h>
#include <Network/interface.h>
#ifdef __OBJC__

@protocol OS_nw_browse_result <NSObject>
@end

/// A service that a browser found.
typedef NSObject<OS_nw_browse_result> *nw_browse_result_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_browse_result;
/// A service that a browser found.
typedef struct nw_browse_result *nw_browse_result_t;
#endif
/// What is different between two results: any of the flags below.
typedef uint64_t nw_browse_result_change_t;

enum {
    /// No answer.
    nw_browse_result_change_invalid = 0,
    /// Nothing is different.
    nw_browse_result_change_identical = 1,
    /// The service is new.
    nw_browse_result_change_result_added = 2,
    /// The service is gone.
    nw_browse_result_change_result_removed = 4,
    /// The service can be reached over one more interface.
    nw_browse_result_change_interface_added = 8,
    /// The service can't be reached over one of the interfaces any more.
    nw_browse_result_change_interface_removed = 16,
    /// The TXT record is another.
    nw_browse_result_change_txt_record_changed = 32
};
/// The service, as something to connect to.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_endpoint_t _Nonnull nw_browse_result_copy_endpoint(nw_browse_result_t _Nonnull result);
/// Compares an old result with a new one. Either can be missing.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_browse_result_change_t nw_browse_result_get_changes(nw_browse_result_t _Nullable old_result, nw_browse_result_t _Nullable new_result);
/// The number of interfaces that the service was found on.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) size_t nw_browse_result_get_interfaces_count(nw_browse_result_t _Nonnull result);
/// The TXT record of the service, if it is known.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_txt_record_t _Nullable nw_browse_result_copy_txt_record_object(nw_browse_result_t _Nonnull result);
/// A block that gets an interface, and says whether it wants the next.
typedef bool (^nw_browse_result_enumerate_interface_t)(nw_interface_t _Nonnull);
/// Gives each interface that the service was found on.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browse_result_enumerate_interfaces(nw_browse_result_t _Nonnull result, __attribute__((noescape)) nw_browse_result_enumerate_interface_t _Nonnull enumerator);

#ifdef __cplusplus
}
#endif
