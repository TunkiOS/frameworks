#import <Foundation/Foundation.h>
#import <Network/Network.h>

const uint32_t _nw_data_transfer_report_all_paths = UINT32_MAX;
const CFStringRef kNWErrorDomainDNS = CFSTR("kNWErrorDomainDNS");
const CFStringRef kNWErrorDomainPOSIX = CFSTR("NSPOSIXErrorDomain");
const CFStringRef kNWErrorDomainTLS = CFSTR("NSOSStatusErrorDomain");
const CFStringRef kNWErrorDomainWiFiAware = CFSTR("kNWErrorDomainWiFiAware");

// These blocks stand for something, and are known by their addresses.
const nw_parameters_configure_protocol_block_t _nw_parameters_configure_protocol_default_configuration = ^(nw_protocol_options_t options) {};
const nw_parameters_configure_protocol_block_t _nw_parameters_configure_protocol_disable = ^(nw_protocol_options_t options) {};
const nw_connection_send_completion_t _nw_connection_send_idempotent_content = ^(nw_error_t error) {};

// These are objects of the classes in Swift. The headers declare them constant, so they are set once, when the library loads: before any
// code of a program that links it runs.
#define OBJECT(name) \
    extern const void *name##_storage __asm__("_" #name) __attribute__((visibility("default"))); \
    const void *name##_storage;
OBJECT(_nw_content_context_default_message)
OBJECT(_nw_content_context_final_send)
OBJECT(_nw_content_context_default_stream)
OBJECT(_nw_privacy_context_default_context)

extern const void *NetworkStandardObject(int number) __attribute__((visibility("hidden")));

__attribute__((constructor)) static void SetObjects(void) {
    _nw_content_context_default_message_storage = NetworkStandardObject(0);
    _nw_content_context_final_send_storage = NetworkStandardObject(1);
    _nw_content_context_default_stream_storage = NetworkStandardObject(2);
    _nw_privacy_context_default_context_storage = NetworkStandardObject(3);
}
