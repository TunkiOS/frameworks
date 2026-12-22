// The constants vmnet exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <vmnet/vmnet.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

const char *const vmnet_allocate_mac_address_key;
const char *const vmnet_enable_checksum_offload_key;
const char *const vmnet_enable_isolation_key;
const char *const vmnet_enable_tso_key;
const char *const vmnet_enable_virtio_header_key;
const char *const vmnet_end_address_key;
const char *const vmnet_estimated_packets_available_key;
const char *const vmnet_host_ip_address_key;
const char *const vmnet_host_ipv6_address_key;
const char *const vmnet_host_subnet_mask_key;
const char *const vmnet_interface_id_key;
const char *const vmnet_mac_address_key;
const char *const vmnet_max_packet_size_key;
const char *const vmnet_mtu_key;
const char *const vmnet_nat66_prefix_key;
const char *const vmnet_nat66_prefix_length_key;
const char *const vmnet_network_identifier_key;
const char *const vmnet_operation_mode_key;
const char *const vmnet_read_max_packets_key;
const char *const vmnet_shared_interface_name_key;
const char *const vmnet_start_address_key;
const char *const vmnet_subnet_mask_key;
const char *const vmnet_write_max_packets_key;
