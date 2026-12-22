// Placeholder bodies for what vmnet declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vmnet/vmnet.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vmnet: %s is not implemented\n", name);
    abort();
}

xpc_object_t _Nullable vmnet_copy_shared_interface_list(void) { Stop(__func__); }
vmnet_return_t vmnet_interface_add_ip_port_forwarding_rule(interface_ref _Nonnull interface, uint8_t protocol, uint16_t external_port, uint8_t address_family, const void * _Nonnull internal_address, uint16_t internal_port, vmnet_interface_completion_handler_t _Nullable handler) { Stop(__func__); }
vmnet_return_t vmnet_interface_add_port_forwarding_rule(interface_ref _Nonnull interface, uint8_t protocol, uint16_t external_port, struct in_addr internal_address, uint16_t internal_port, vmnet_interface_completion_handler_t _Nullable handler) { Stop(__func__); }
vmnet_return_t vmnet_interface_get_ip_port_forwarding_rules(interface_ref _Nonnull interface, u_int8_t address_family, vmnet_interface_get_ip_port_forwarding_rules_handler_t _Nonnull handler) { Stop(__func__); }
vmnet_return_t vmnet_interface_get_port_forwarding_rules(interface_ref _Nonnull interface, vmnet_interface_get_port_forwarding_rules_handler_t _Nonnull handler) { Stop(__func__); }
vmnet_return_t vmnet_interface_remove_ip_port_forwarding_rule(interface_ref _Nonnull interface, uint8_t protocol, uint16_t external_port, uint8_t address_family, vmnet_interface_completion_handler_t _Nullable handler) { Stop(__func__); }
vmnet_return_t vmnet_interface_remove_port_forwarding_rule(interface_ref _Nonnull interface, uint8_t protocol, uint16_t external_port, vmnet_interface_completion_handler_t _Nullable handler) { Stop(__func__); }
vmnet_return_t vmnet_interface_set_event_callback(interface_ref _Nonnull interface, interface_event_t event_mask, dispatch_queue_t _Nullable queue, vmnet_interface_event_callback_t _Nullable callback) { Stop(__func__); }
interface_ref _Nullable vmnet_interface_start_with_network(vmnet_network_ref _Nonnull network, xpc_object_t _Nonnull interface_desc, dispatch_queue_t _Nonnull queue, vmnet_start_interface_completion_handler_t _Nonnull start_block) { Stop(__func__); }
vmnet_return_t vmnet_ip_port_forwarding_rule_get_details(xpc_object_t _Nonnull rule, uint8_t * _Nonnull protocol, uint16_t * _Nonnull external_port, uint8_t address_family, void * _Nonnull internal_address, uint16_t * _Nonnull internal_port) { Stop(__func__); }
vmnet_return_t vmnet_network_configuration_add_dhcp_reservation(vmnet_network_configuration_ref _Nonnull config, const ether_addr_t * _Nonnull client, const struct in_addr * _Nonnull reservation) { Stop(__func__); }
vmnet_return_t vmnet_network_configuration_add_port_forwarding_rule(vmnet_network_configuration_ref _Nonnull config, uint8_t protocol, sa_family_t address_family, uint16_t internal_port, uint16_t external_port, const void * _Nonnull internal_address) { Stop(__func__); }
vmnet_network_configuration_ref _Nullable vmnet_network_configuration_create(vmnet_mode_t mode, vmnet_return_t * _Nullable status) { Stop(__func__); }
void vmnet_network_configuration_disable_dhcp(vmnet_network_configuration_ref _Nonnull config) { Stop(__func__); }
void vmnet_network_configuration_disable_dns_proxy(vmnet_network_configuration_ref _Nonnull config) { Stop(__func__); }
void vmnet_network_configuration_disable_nat44(vmnet_network_configuration_ref _Nonnull config) { Stop(__func__); }
void vmnet_network_configuration_disable_nat66(vmnet_network_configuration_ref _Nonnull config) { Stop(__func__); }
void vmnet_network_configuration_disable_router_advertisement(vmnet_network_configuration_ref _Nonnull config) { Stop(__func__); }
vmnet_return_t vmnet_network_configuration_set_external_interface(vmnet_network_configuration_ref _Nonnull config, const char * _Nonnull interface_name) { Stop(__func__); }
vmnet_return_t vmnet_network_configuration_set_ipv4_subnet(vmnet_network_configuration_ref _Nonnull config, const struct in_addr * _Nonnull subnet_addr, const struct in_addr * _Nonnull subnet_mask) { Stop(__func__); }
vmnet_return_t vmnet_network_configuration_set_ipv6_prefix(vmnet_network_configuration_ref _Nonnull config, const struct in6_addr * _Nonnull prefix, uint8_t len) { Stop(__func__); }
vmnet_return_t vmnet_network_configuration_set_mtu(vmnet_network_configuration_ref _Nonnull config, uint32_t mtu) { Stop(__func__); }
xpc_object_t _Nullable vmnet_network_copy_serialization(vmnet_network_ref _Nonnull network, vmnet_return_t * _Nullable status) { Stop(__func__); }
vmnet_network_ref _Nullable vmnet_network_create(vmnet_network_configuration_ref _Nonnull configuration, vmnet_return_t * _Nullable status) { Stop(__func__); }
vmnet_network_ref _Nullable vmnet_network_create_with_serialization(xpc_object_t _Nonnull network, vmnet_return_t * _Nullable status) { Stop(__func__); }
void vmnet_network_get_ipv4_subnet(vmnet_network_ref _Nonnull network, struct in_addr * _Nonnull subnet, struct in_addr * _Nonnull mask) { Stop(__func__); }
void vmnet_network_get_ipv6_prefix(vmnet_network_ref _Nonnull network, struct in6_addr * _Nonnull prefix, uint8_t * _Nonnull prefix_len) { Stop(__func__); }
vmnet_return_t vmnet_port_forwarding_rule_get_details(xpc_object_t _Nonnull rule, uint8_t * _Nonnull protocol, uint16_t * _Nonnull external_port, struct in_addr * _Nonnull internal_address, uint16_t * _Nonnull internal_port) { Stop(__func__); }
vmnet_return_t vmnet_read(interface_ref _Nonnull interface, struct vmpktdesc * _Nonnull packets, int * _Nonnull pktcnt) { Stop(__func__); }
interface_ref _Nullable vmnet_start_interface(xpc_object_t _Nonnull interface_desc, dispatch_queue_t _Nonnull queue, vmnet_start_interface_completion_handler_t _Nonnull handler) { Stop(__func__); }
vmnet_return_t vmnet_stop_interface(interface_ref _Nonnull interface, dispatch_queue_t _Nonnull queue, vmnet_interface_completion_handler_t _Nonnull handler) { Stop(__func__); }
vmnet_return_t vmnet_write(interface_ref _Nonnull interface, struct vmpktdesc * _Nonnull packets, int * _Nonnull pktcnt) { Stop(__func__); }
