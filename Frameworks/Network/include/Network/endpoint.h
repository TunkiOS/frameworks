#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <Network/interface.h>
#include <Network/txt_record.h>
#include <stdint.h>
#include <sys/socket.h>
#ifdef __OBJC__

@protocol OS_nw_endpoint <NSObject>
@end

typedef NSObject<OS_nw_endpoint> *nw_endpoint_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_endpoint;
typedef struct nw_endpoint *nw_endpoint_t;
#endif

typedef enum {
    nw_endpoint_type_invalid = 0,
    nw_endpoint_type_address = 1,
    nw_endpoint_type_host = 2,
    nw_endpoint_type_bonjour_service = 3,
    nw_endpoint_type_url = 4
} nw_endpoint_type_t;
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_type_t nw_endpoint_get_type(nw_endpoint_t _Nonnull endpoint);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nonnull nw_endpoint_create_host(const char * _Nonnull hostname, const char * _Nonnull port);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const char * _Nonnull nw_endpoint_get_hostname(nw_endpoint_t _Nonnull endpoint);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) char * _Nonnull nw_endpoint_copy_port_string(nw_endpoint_t _Nonnull endpoint);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint16_t nw_endpoint_get_port(nw_endpoint_t _Nonnull endpoint);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nonnull nw_endpoint_create_address(const struct sockaddr * _Nonnull address);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) char * _Nonnull nw_endpoint_copy_address_string(nw_endpoint_t _Nonnull endpoint);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const struct sockaddr * _Nonnull nw_endpoint_get_address(nw_endpoint_t _Nonnull endpoint);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nonnull nw_endpoint_create_bonjour_service(const char * _Nonnull name, const char * _Nonnull type, const char * _Nonnull domain);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const char * _Nonnull nw_endpoint_get_bonjour_service_name(nw_endpoint_t _Nonnull endpoint);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const char * _Nonnull nw_endpoint_get_bonjour_service_type(nw_endpoint_t _Nonnull endpoint);
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const char * _Nonnull nw_endpoint_get_bonjour_service_domain(nw_endpoint_t _Nonnull endpoint);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_endpoint_t _Nonnull nw_endpoint_create_url(const char * _Nonnull url);
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) const char * _Nonnull nw_endpoint_get_url(nw_endpoint_t _Nonnull endpoint);
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) nw_txt_record_t _Nullable nw_endpoint_copy_txt_record(nw_endpoint_t _Nonnull endpoint);
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) const uint8_t * _Nullable nw_endpoint_get_signature(nw_endpoint_t _Nonnull endpoint, size_t * _Nonnull out_signature_length);

#ifdef __cplusplus
}
#endif
