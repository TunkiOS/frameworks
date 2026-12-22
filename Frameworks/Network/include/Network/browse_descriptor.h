#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <dispatch/dispatch.h>
#ifdef __OBJC__

@protocol OS_nw_browse_descriptor <NSObject>
@end

typedef NSObject<OS_nw_browse_descriptor> *nw_browse_descriptor_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_browse_descriptor;
typedef struct nw_browse_descriptor *nw_browse_descriptor_t;
#endif
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_browse_descriptor_t _Nonnull nw_browse_descriptor_create_bonjour_service(const char * _Nonnull type, const char * _Nullable domain);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) const char * _Nonnull nw_browse_descriptor_get_bonjour_service_type(nw_browse_descriptor_t _Nonnull descriptor);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) const char * _Nullable nw_browse_descriptor_get_bonjour_service_domain(nw_browse_descriptor_t _Nonnull descriptor);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_browse_descriptor_set_include_txt_record(nw_browse_descriptor_t _Nonnull descriptor, bool include_txt_record);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) bool nw_browse_descriptor_get_include_txt_record(nw_browse_descriptor_t _Nonnull descriptor);
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) nw_browse_descriptor_t _Nonnull nw_browse_descriptor_create_application_service(const char * _Nonnull application_service_name);
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) const char * _Nullable nw_browse_descriptor_get_application_service_name(nw_browse_descriptor_t _Nonnull descriptor);

#ifdef __cplusplus
}
#endif
