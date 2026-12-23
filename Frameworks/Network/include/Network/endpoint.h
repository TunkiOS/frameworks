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

/// One end of a connection: an address, a host, a URL or a service.
typedef NSObject<OS_nw_endpoint> *nw_endpoint_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_endpoint;
/// One end of a connection: an address, a host, a URL or a service.
typedef struct nw_endpoint *nw_endpoint_t;
#endif

/// The kinds of endpoints.
typedef enum {
    /// None.
    nw_endpoint_type_invalid = 0,
    /// An IP address with a port.
    nw_endpoint_type_address = 1,
    /// The name of a host with a port.
    nw_endpoint_type_host = 2,
    /// A Bonjour service.
    nw_endpoint_type_bonjour_service = 3,
    /// A URL.
    nw_endpoint_type_url = 4
} nw_endpoint_type_t;
/// The kind of the endpoint.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_type_t nw_endpoint_get_type(nw_endpoint_t _Nonnull endpoint);
/// Makes an endpoint of a host and a port, which is a number or the name of a service. A host written as an IP address makes an address.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nonnull nw_endpoint_create_host(const char * _Nonnull hostname, const char * _Nonnull port);
/// The host, or `NULL` for a service.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const char * _Nonnull nw_endpoint_get_hostname(nw_endpoint_t _Nonnull endpoint);
/// The port as text. The caller frees it.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) char * _Nonnull nw_endpoint_copy_port_string(nw_endpoint_t _Nonnull endpoint);
/// The port, or 0 if there is none.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) uint16_t nw_endpoint_get_port(nw_endpoint_t _Nonnull endpoint);
/// Makes an endpoint of a socket address.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nonnull nw_endpoint_create_address(const struct sockaddr * _Nonnull address);
/// The IP address as text, or `NULL` if the endpoint isn't one. The caller frees it.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) char * _Nonnull nw_endpoint_copy_address_string(nw_endpoint_t _Nonnull endpoint);
/// The socket address, or `NULL` if the endpoint isn't one.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const struct sockaddr * _Nonnull nw_endpoint_get_address(nw_endpoint_t _Nonnull endpoint);
/// Makes an endpoint of a Bonjour service.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_endpoint_t _Nonnull nw_endpoint_create_bonjour_service(const char * _Nonnull name, const char * _Nonnull type, const char * _Nonnull domain);
/// The name of the service, or `NULL` if the endpoint isn't one.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const char * _Nonnull nw_endpoint_get_bonjour_service_name(nw_endpoint_t _Nonnull endpoint);
/// The type of the service, or `NULL` if the endpoint isn't one.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const char * _Nonnull nw_endpoint_get_bonjour_service_type(nw_endpoint_t _Nonnull endpoint);
/// The domain of the service, or `NULL` if the endpoint isn't one.
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) const char * _Nonnull nw_endpoint_get_bonjour_service_domain(nw_endpoint_t _Nonnull endpoint);
/// Makes an endpoint of a URL, which has to have a scheme.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) nw_endpoint_t _Nonnull nw_endpoint_create_url(const char * _Nonnull url);
/// The text of the URL, or `NULL` if the endpoint isn't one.
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) const char * _Nonnull nw_endpoint_get_url(nw_endpoint_t _Nonnull endpoint);
/// The TXT record of a service that was found, or `nil`.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) nw_txt_record_t _Nullable nw_endpoint_copy_txt_record(nw_endpoint_t _Nonnull endpoint);
/// The bytes that identify the endpoint, if something gave it any.
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) const uint8_t * _Nullable nw_endpoint_get_signature(nw_endpoint_t _Nonnull endpoint, size_t * _Nonnull out_signature_length);

#ifdef __cplusplus
}
#endif
