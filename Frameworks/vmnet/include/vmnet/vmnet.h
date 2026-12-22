#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <dispatch/dispatch.h>
#include <xpc/xpc.h>
#include <objc/objc-api.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <netinet/in.h>
#include <net/ethernet.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum operating_modes_t : uint32_t;
typedef enum operating_modes_t operating_modes_t;

enum operating_modes_t : uint32_t {
    VMNET_HOST_MODE = 1000,
    VMNET_SHARED_MODE = 1001,
    VMNET_BRIDGED_MODE API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) = 1002
};
#else
typedef uint32_t operating_modes_t;

enum {
    VMNET_HOST_MODE = 1000,
    VMNET_SHARED_MODE = 1001,
    VMNET_BRIDGED_MODE API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) = 1002
};
#endif
typedef operating_modes_t vmnet_mode_t API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
#ifdef __OBJC__
enum interface_event_t : uint32_t;
typedef enum interface_event_t interface_event_t;

enum interface_event_t : uint32_t {
    VMNET_INTERFACE_PACKETS_AVAILABLE = 1 << 0
};
#else
typedef uint32_t interface_event_t;

enum {
    VMNET_INTERFACE_PACKETS_AVAILABLE = 1 << 0
};
#endif
#ifdef __OBJC__
enum vmnet_return_t : uint32_t;
typedef enum vmnet_return_t vmnet_return_t;

enum vmnet_return_t : uint32_t {
    VMNET_SUCCESS = 1000,
    VMNET_FAILURE = 1001,
    VMNET_MEM_FAILURE = 1002,
    VMNET_INVALID_ARGUMENT = 1003,
    VMNET_SETUP_INCOMPLETE = 1004,
    VMNET_INVALID_ACCESS = 1005,
    VMNET_PACKET_TOO_BIG = 1006,
    VMNET_BUFFER_EXHAUSTED = 1007,
    VMNET_TOO_MANY_PACKETS = 1008,
    VMNET_SHARING_SERVICE_BUSY = 1009,
    VMNET_NOT_AUTHORIZED = 1010
};
#else
typedef uint32_t vmnet_return_t;

enum {
    VMNET_SUCCESS = 1000,
    VMNET_FAILURE = 1001,
    VMNET_MEM_FAILURE = 1002,
    VMNET_INVALID_ARGUMENT = 1003,
    VMNET_SETUP_INCOMPLETE = 1004,
    VMNET_INVALID_ACCESS = 1005,
    VMNET_PACKET_TOO_BIG = 1006,
    VMNET_BUFFER_EXHAUSTED = 1007,
    VMNET_TOO_MANY_PACKETS = 1008,
    VMNET_SHARING_SERVICE_BUSY = 1009,
    VMNET_NOT_AUTHORIZED = 1010
};
#endif

struct vmpktdesc {
    size_t vm_pkt_size;
    struct iovec * _Nonnull vm_pkt_iov;
    uint32_t vm_pkt_iovcnt;
    uint32_t vm_flags;
};
struct vmnet_interface;
typedef struct vmnet_interface *interface_ref;
extern const char *const vmnet_operation_mode_key API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_shared_interface_name_key API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_mac_address_key API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_allocate_mac_address_key API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_mtu_key API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_max_packet_size_key API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_interface_id_key API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_start_address_key API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_end_address_key API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_subnet_mask_key API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_nat66_prefix_key API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_nat66_prefix_length_key API_DEPRECATED("No longer supported.", macos(10.15, 11.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_estimated_packets_available_key API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_network_identifier_key API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_host_ip_address_key API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_host_subnet_mask_key API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_host_ipv6_address_key API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_enable_tso_key API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_enable_isolation_key API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_enable_checksum_offload_key API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_enable_virtio_header_key API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_read_max_packets_key API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern const char *const vmnet_write_max_packets_key API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos);
typedef void (^vmnet_start_interface_completion_handler_t)(vmnet_return_t, xpc_object_t _Nullable);
interface_ref _Nullable vmnet_start_interface(xpc_object_t _Nonnull interface_desc, dispatch_queue_t _Nonnull queue, vmnet_start_interface_completion_handler_t _Nonnull handler) API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos);
typedef void (^vmnet_interface_event_callback_t)(interface_event_t, xpc_object_t _Nonnull);
vmnet_return_t vmnet_interface_set_event_callback(interface_ref _Nonnull interface, interface_event_t event_mask, dispatch_queue_t _Nullable queue, vmnet_interface_event_callback_t _Nullable callback) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_write(interface_ref _Nonnull interface, struct vmpktdesc * _Nonnull packets, int * _Nonnull pktcnt) API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_read(interface_ref _Nonnull interface, struct vmpktdesc * _Nonnull packets, int * _Nonnull pktcnt) API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos);
typedef void (^vmnet_interface_completion_handler_t)(vmnet_return_t);
vmnet_return_t vmnet_stop_interface(interface_ref _Nonnull interface, dispatch_queue_t _Nonnull queue, vmnet_interface_completion_handler_t _Nonnull handler) API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_interface_add_port_forwarding_rule(interface_ref _Nonnull interface, uint8_t protocol, uint16_t external_port, struct in_addr internal_address, uint16_t internal_port, vmnet_interface_completion_handler_t _Nullable handler) API_DEPRECATED("No longer supported.", macos(10.15, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_interface_remove_port_forwarding_rule(interface_ref _Nonnull interface, uint8_t protocol, uint16_t external_port, vmnet_interface_completion_handler_t _Nullable handler) API_DEPRECATED("No longer supported.", macos(10.15, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
typedef void (^vmnet_interface_get_port_forwarding_rules_handler_t)(xpc_object_t _Nullable);
vmnet_return_t vmnet_port_forwarding_rule_get_details(xpc_object_t _Nonnull rule, uint8_t * _Nonnull protocol, uint16_t * _Nonnull external_port, struct in_addr * _Nonnull internal_address, uint16_t * _Nonnull internal_port) API_DEPRECATED("No longer supported.", macos(10.15, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_interface_get_port_forwarding_rules(interface_ref _Nonnull interface, vmnet_interface_get_port_forwarding_rules_handler_t _Nonnull handler) API_DEPRECATED("No longer supported.", macos(10.15, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_interface_add_ip_port_forwarding_rule(interface_ref _Nonnull interface, uint8_t protocol, uint16_t external_port, uint8_t address_family, const void * _Nonnull internal_address, uint16_t internal_port, vmnet_interface_completion_handler_t _Nullable handler) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_interface_remove_ip_port_forwarding_rule(interface_ref _Nonnull interface, uint8_t protocol, uint16_t external_port, uint8_t address_family, vmnet_interface_completion_handler_t _Nullable handler) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
typedef void (^vmnet_interface_get_ip_port_forwarding_rules_handler_t)(xpc_object_t _Nullable);
vmnet_return_t vmnet_ip_port_forwarding_rule_get_details(xpc_object_t _Nonnull rule, uint8_t * _Nonnull protocol, uint16_t * _Nonnull external_port, uint8_t address_family, void * _Nonnull internal_address, uint16_t * _Nonnull internal_port) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_interface_get_ip_port_forwarding_rules(interface_ref _Nonnull interface, u_int8_t address_family, vmnet_interface_get_ip_port_forwarding_rules_handler_t _Nonnull handler) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
xpc_object_t _Nullable vmnet_copy_shared_interface_list(void) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
struct vmnet_network;
typedef struct vmnet_network *vmnet_network_ref;
struct vmnet_network_configuration;
typedef struct vmnet_network_configuration *vmnet_network_configuration_ref;
__attribute__((cf_returns_retained)) vmnet_network_configuration_ref _Nullable vmnet_network_configuration_create(vmnet_mode_t mode, vmnet_return_t * _Nullable status) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
__attribute__((cf_returns_retained)) vmnet_network_ref _Nullable vmnet_network_create(vmnet_network_configuration_ref _Nonnull configuration, vmnet_return_t * _Nullable status) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
void vmnet_network_get_ipv4_subnet(vmnet_network_ref _Nonnull network, struct in_addr * _Nonnull subnet, struct in_addr * _Nonnull mask) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
void vmnet_network_get_ipv6_prefix(vmnet_network_ref _Nonnull network, struct in6_addr * _Nonnull prefix, uint8_t * _Nonnull prefix_len) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
xpc_object_t _Nullable vmnet_network_copy_serialization(vmnet_network_ref _Nonnull network, vmnet_return_t * _Nullable status) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
__attribute__((cf_returns_retained)) vmnet_network_ref _Nullable vmnet_network_create_with_serialization(xpc_object_t _Nonnull network, vmnet_return_t * _Nullable status) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
interface_ref _Nullable vmnet_interface_start_with_network(vmnet_network_ref _Nonnull network, xpc_object_t _Nonnull interface_desc, dispatch_queue_t _Nonnull queue, vmnet_start_interface_completion_handler_t _Nonnull start_block) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_network_configuration_set_external_interface(vmnet_network_configuration_ref _Nonnull config, const char * _Nonnull interface_name) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
void vmnet_network_configuration_disable_nat44(vmnet_network_configuration_ref _Nonnull config) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
void vmnet_network_configuration_disable_nat66(vmnet_network_configuration_ref _Nonnull config) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
void vmnet_network_configuration_disable_dhcp(vmnet_network_configuration_ref _Nonnull config) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
void vmnet_network_configuration_disable_dns_proxy(vmnet_network_configuration_ref _Nonnull config) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
void vmnet_network_configuration_disable_router_advertisement(vmnet_network_configuration_ref _Nonnull config) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_network_configuration_set_ipv4_subnet(vmnet_network_configuration_ref _Nonnull config, const struct in_addr * _Nonnull subnet_addr, const struct in_addr * _Nonnull subnet_mask) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_network_configuration_set_ipv6_prefix(vmnet_network_configuration_ref _Nonnull config, const struct in6_addr * _Nonnull prefix, uint8_t len) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_network_configuration_add_port_forwarding_rule(vmnet_network_configuration_ref _Nonnull config, uint8_t protocol, sa_family_t address_family, uint16_t internal_port, uint16_t external_port, const void * _Nonnull internal_address) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_network_configuration_add_dhcp_reservation(vmnet_network_configuration_ref _Nonnull config, const ether_addr_t * _Nonnull client, const struct in_addr * _Nonnull reservation) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
vmnet_return_t vmnet_network_configuration_set_mtu(vmnet_network_configuration_ref _Nonnull config, uint32_t mtu) API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
