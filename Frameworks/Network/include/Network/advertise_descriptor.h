#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <Network/txt_record.h>
#include <sys/types.h>
#include <stdbool.h>
#include <stdint.h>
#ifdef __OBJC__

@protocol OS_nw_advertise_descriptor <NSObject>
@end

/// A description of a service that a listener advertises.
typedef NSObject<OS_nw_advertise_descriptor> *nw_advertise_descriptor_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_advertise_descriptor;
/// A description of a service that a listener advertises.
typedef struct nw_advertise_descriptor *nw_advertise_descriptor_t;
#endif
/// Describes a Bonjour service. Without a name it has the name of the machine, and without a domain the usual one.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_advertise_descriptor_t _Nullable nw_advertise_descriptor_create_bonjour_service(const char * _Nullable name, const char * _Nonnull type, const char * _Nullable domain);
/// Gives the service a TXT record, from its bytes.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_advertise_descriptor_set_txt_record(nw_advertise_descriptor_t _Nonnull advertise_descriptor, const void * _Nullable txt_record, size_t txt_length);
/// Says whether a service whose name is taken fails, in place of getting another name.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) void nw_advertise_descriptor_set_no_auto_rename(nw_advertise_descriptor_t _Nonnull advertise_descriptor, bool no_auto_rename);
/// Whether a service whose name is taken fails.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_advertise_descriptor_get_no_auto_rename(nw_advertise_descriptor_t _Nonnull advertise_descriptor);
/// Gives the service a TXT record.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) void nw_advertise_descriptor_set_txt_record_object(nw_advertise_descriptor_t _Nonnull advertise_descriptor, nw_txt_record_t _Nullable txt_record);
/// The TXT record of the service, if it has one.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_txt_record_t _Nullable nw_advertise_descriptor_copy_txt_record_object(nw_advertise_descriptor_t _Nonnull advertise_descriptor);
/// Describes a service of an app, for its other copies on devices nearby.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) nw_advertise_descriptor_t _Nonnull nw_advertise_descriptor_create_application_service(const char * _Nonnull application_service_name);
/// The name of an app's service, or `NULL` for a Bonjour service.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) const char * _Nullable nw_advertise_descriptor_get_application_service_name(nw_advertise_descriptor_t _Nonnull advertise_descriptor);

#ifdef __cplusplus
}
#endif
