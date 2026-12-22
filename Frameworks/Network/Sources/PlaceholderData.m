// The constants Network exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <Network/Network.h>
#import <Network/NSURLSession+Network.h>
#import <Network/advertise_descriptor.h>
#import <Network/browse_descriptor.h>
#import <Network/browse_result.h>
#import <Network/browser.h>
#import <Network/connection.h>
#import <Network/connection_group.h>
#import <Network/connection_report.h>
#import <Network/content_context.h>
#import <Network/endpoint.h>
#import <Network/error.h>
#import <Network/ethernet_channel.h>
#import <Network/framer_options.h>
#import <Network/group_descriptor.h>
#import <Network/interface.h>
#import <Network/ip_options.h>
#import <Network/listener.h>
#import <Network/nw_object.h>
#import <Network/parameters.h>
#import <Network/path.h>
#import <Network/path_monitor.h>
#import <Network/privacy_context.h>
#import <Network/protocol_options.h>
#import <Network/proxy_config.h>
#import <Network/quic_options.h>
#import <Network/resolver_config.h>
#import <Network/tcp_options.h>
#import <Network/tls_options.h>
#import <Network/txt_record.h>
#import <Network/udp_options.h>
#import <Network/ws_options.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");

const nw_connection_send_completion_t _Nonnull _nw_connection_send_idempotent_content;
const nw_content_context_t _Nonnull _nw_content_context_default_message;
const nw_content_context_t _Nonnull _nw_content_context_default_stream;
const nw_content_context_t _Nonnull _nw_content_context_final_send;
const uint32_t _nw_data_transfer_report_all_paths = 4294967295;
const nw_parameters_configure_protocol_block_t _Nonnull _nw_parameters_configure_protocol_default_configuration;
const nw_parameters_configure_protocol_block_t _Nonnull _nw_parameters_configure_protocol_disable;
const nw_privacy_context_t _Nonnull _nw_privacy_context_default_context;
const CFStringRef _Nonnull kNWErrorDomainDNS = CFSTR("kNWErrorDomainDNS");
const CFStringRef _Nonnull kNWErrorDomainPOSIX = CFSTR("NSPOSIXErrorDomain");
const CFStringRef _Nonnull kNWErrorDomainTLS = CFSTR("NSOSStatusErrorDomain");
const CFStringRef _Nonnull kNWErrorDomainWiFiAware = CFSTR("kNWErrorDomainWiFiAware");
