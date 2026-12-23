#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <dispatch/dispatch.h>
#ifdef __OBJC__

@protocol OS_nw_browse_descriptor <NSObject>
@end

/// A description of the services that a browser looks for.
typedef NSObject<OS_nw_browse_descriptor> *nw_browse_descriptor_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_browse_descriptor;
/// A description of the services that a browser looks for.
typedef struct nw_browse_descriptor *nw_browse_descriptor_t;
#endif
/// Describes Bonjour services by their type and domain. Without a domain it is the usual one.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_browse_descriptor_t _Nonnull nw_browse_descriptor_create_bonjour_service(const char * _Nonnull type, const char * _Nullable domain);
/// The type of the Bonjour services, or `NULL` if others are looked for.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) const char * _Nonnull nw_browse_descriptor_get_bonjour_service_type(nw_browse_descriptor_t _Nonnull descriptor);
/// The domain of the Bonjour services, or `NULL` if none was given.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) const char * _Nullable nw_browse_descriptor_get_bonjour_service_domain(nw_browse_descriptor_t _Nonnull descriptor);
/// Says whether the results should have the TXT records of the services.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browse_descriptor_set_include_txt_record(nw_browse_descriptor_t _Nonnull descriptor, bool include_txt_record);
/// Whether the results should have the TXT records of the services.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_browse_descriptor_get_include_txt_record(nw_browse_descriptor_t _Nonnull descriptor);
/// Describes the services of an app by their name.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) nw_browse_descriptor_t _Nonnull nw_browse_descriptor_create_application_service(const char * _Nonnull application_service_name);
/// The name of the app's services, or `NULL` if others are looked for.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) const char * _Nullable nw_browse_descriptor_get_application_service_name(nw_browse_descriptor_t _Nonnull descriptor);

#ifdef __cplusplus
}
#endif
