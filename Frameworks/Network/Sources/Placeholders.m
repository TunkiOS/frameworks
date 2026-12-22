// Placeholder bodies for what Network declares and this repository has not written yet.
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

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Network: %s is not implemented\n", name);
    abort();
}

nw_txt_record_t _Nullable nw_advertise_descriptor_copy_txt_record_object(nw_advertise_descriptor_t _Nonnull advertise_descriptor) { Stop(__func__); }
nw_advertise_descriptor_t _Nonnull nw_advertise_descriptor_create_application_service(const char * _Nonnull application_service_name) { Stop(__func__); }
nw_advertise_descriptor_t _Nullable nw_advertise_descriptor_create_bonjour_service(const char * _Nullable name, const char * _Nonnull type, const char * _Nullable domain) { Stop(__func__); }
const char * _Nullable nw_advertise_descriptor_get_application_service_name(nw_advertise_descriptor_t _Nonnull advertise_descriptor) { Stop(__func__); }
bool nw_advertise_descriptor_get_no_auto_rename(nw_advertise_descriptor_t _Nonnull advertise_descriptor) { Stop(__func__); }
void nw_advertise_descriptor_set_no_auto_rename(nw_advertise_descriptor_t _Nonnull advertise_descriptor, bool no_auto_rename) { Stop(__func__); }
void nw_advertise_descriptor_set_txt_record(nw_advertise_descriptor_t _Nonnull advertise_descriptor, const void * _Nullable txt_record, size_t txt_length) { Stop(__func__); }
void nw_advertise_descriptor_set_txt_record_object(nw_advertise_descriptor_t _Nonnull advertise_descriptor, nw_txt_record_t _Nullable txt_record) { Stop(__func__); }
nw_browse_descriptor_t _Nonnull nw_browse_descriptor_create_application_service(const char * _Nonnull application_service_name) { Stop(__func__); }
nw_browse_descriptor_t _Nonnull nw_browse_descriptor_create_bonjour_service(const char * _Nonnull type, const char * _Nullable domain) { Stop(__func__); }
const char * _Nullable nw_browse_descriptor_get_application_service_name(nw_browse_descriptor_t _Nonnull descriptor) { Stop(__func__); }
const char * _Nullable nw_browse_descriptor_get_bonjour_service_domain(nw_browse_descriptor_t _Nonnull descriptor) { Stop(__func__); }
const char * _Nonnull nw_browse_descriptor_get_bonjour_service_type(nw_browse_descriptor_t _Nonnull descriptor) { Stop(__func__); }
bool nw_browse_descriptor_get_include_txt_record(nw_browse_descriptor_t _Nonnull descriptor) { Stop(__func__); }
void nw_browse_descriptor_set_include_txt_record(nw_browse_descriptor_t _Nonnull descriptor, bool include_txt_record) { Stop(__func__); }
nw_endpoint_t _Nonnull nw_browse_result_copy_endpoint(nw_browse_result_t _Nonnull result) { Stop(__func__); }
nw_txt_record_t _Nullable nw_browse_result_copy_txt_record_object(nw_browse_result_t _Nonnull result) { Stop(__func__); }
void nw_browse_result_enumerate_interfaces(nw_browse_result_t _Nonnull result, nw_browse_result_enumerate_interface_t _Nonnull enumerator) { Stop(__func__); }
nw_browse_result_change_t nw_browse_result_get_changes(nw_browse_result_t _Nullable old_result, nw_browse_result_t _Nullable new_result) { Stop(__func__); }
size_t nw_browse_result_get_interfaces_count(nw_browse_result_t _Nonnull result) { Stop(__func__); }
void nw_browser_cancel(nw_browser_t _Nonnull browser) { Stop(__func__); }
nw_browse_descriptor_t _Nonnull nw_browser_copy_browse_descriptor(nw_browser_t _Nonnull browser) { Stop(__func__); }
nw_parameters_t _Nonnull nw_browser_copy_parameters(nw_browser_t _Nonnull browser) { Stop(__func__); }
nw_browser_t _Nonnull nw_browser_create(nw_browse_descriptor_t _Nonnull descriptor, nw_parameters_t _Nullable parameters) { Stop(__func__); }
void nw_browser_set_browse_results_changed_handler(nw_browser_t _Nonnull browser, nw_browser_browse_results_changed_handler_t _Nullable handler) { Stop(__func__); }
void nw_browser_set_queue(nw_browser_t _Nonnull browser, dispatch_queue_t _Nonnull queue) { Stop(__func__); }
void nw_browser_set_state_changed_handler(nw_browser_t _Nonnull browser, nw_browser_state_changed_handler_t _Nullable state_changed_handler) { Stop(__func__); }
void nw_browser_start(nw_browser_t _Nonnull browser) { Stop(__func__); }
void nw_connection_access_establishment_report(nw_connection_t _Nonnull connection, dispatch_queue_t _Nonnull queue, nw_establishment_report_access_block_t _Nonnull access_block) { Stop(__func__); }
void nw_connection_batch(nw_connection_t _Nonnull connection, dispatch_block_t _Nonnull batch_block) { Stop(__func__); }
void nw_connection_cancel(nw_connection_t _Nonnull connection) { Stop(__func__); }
void nw_connection_cancel_current_endpoint(nw_connection_t _Nonnull connection) { Stop(__func__); }
nw_path_t _Nullable nw_connection_copy_current_path(nw_connection_t _Nonnull connection) { Stop(__func__); }
char * _Nonnull nw_connection_copy_description(nw_connection_t _Nonnull connection) { Stop(__func__); }
nw_endpoint_t _Nonnull nw_connection_copy_endpoint(nw_connection_t _Nonnull connection) { Stop(__func__); }
nw_parameters_t _Nonnull nw_connection_copy_parameters(nw_connection_t _Nonnull connection) { Stop(__func__); }
nw_protocol_metadata_t _Nullable nw_connection_copy_protocol_metadata(nw_connection_t _Nonnull connection, nw_protocol_definition_t _Nonnull definition) { Stop(__func__); }
nw_connection_t _Nonnull nw_connection_create(nw_endpoint_t _Nonnull endpoint, nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_data_transfer_report_t _Nonnull nw_connection_create_new_data_transfer_report(nw_connection_t _Nonnull connection) { Stop(__func__); }
void nw_connection_force_cancel(nw_connection_t _Nonnull connection) { Stop(__func__); }
uint32_t nw_connection_get_maximum_datagram_size(nw_connection_t _Nonnull connection) { Stop(__func__); }
void nw_connection_group_cancel(nw_connection_group_t _Nonnull group) { Stop(__func__); }
nw_group_descriptor_t _Nonnull nw_connection_group_copy_descriptor(nw_connection_group_t _Nonnull group) { Stop(__func__); }
nw_endpoint_t _Nullable nw_connection_group_copy_local_endpoint_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context) { Stop(__func__); }
nw_parameters_t _Nonnull nw_connection_group_copy_parameters(nw_connection_group_t _Nonnull group) { Stop(__func__); }
nw_path_t _Nullable nw_connection_group_copy_path_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context) { Stop(__func__); }
nw_protocol_metadata_t _Nullable nw_connection_group_copy_protocol_metadata(nw_connection_group_t _Nonnull group, nw_protocol_definition_t _Nonnull definition) { Stop(__func__); }
nw_protocol_metadata_t _Nullable nw_connection_group_copy_protocol_metadata_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context, nw_protocol_definition_t _Nonnull definition) { Stop(__func__); }
nw_endpoint_t _Nullable nw_connection_group_copy_remote_endpoint_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context) { Stop(__func__); }
nw_connection_group_t _Nonnull nw_connection_group_create(nw_group_descriptor_t _Nonnull group_descriptor, nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_connection_t _Nullable nw_connection_group_extract_connection(nw_connection_group_t _Nonnull group, nw_endpoint_t _Nullable endpoint, nw_protocol_options_t _Nullable protocol_options) { Stop(__func__); }
nw_connection_t _Nullable nw_connection_group_extract_connection_for_message(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull context) { Stop(__func__); }
bool nw_connection_group_reinsert_extracted_connection(nw_connection_group_t _Nonnull group, nw_connection_t _Nonnull connection) { Stop(__func__); }
void nw_connection_group_reply(nw_connection_group_t _Nonnull group, nw_content_context_t _Nonnull inbound_message, nw_content_context_t _Nonnull outbound_message, dispatch_data_t _Nullable content) { Stop(__func__); }
void nw_connection_group_send_message(nw_connection_group_t _Nonnull group, dispatch_data_t _Nullable content, nw_endpoint_t _Nullable endpoint, nw_content_context_t _Nonnull context, nw_connection_group_send_completion_t _Nonnull completion) { Stop(__func__); }
void nw_connection_group_set_new_connection_handler(nw_connection_group_t _Nonnull group, nw_connection_group_new_connection_handler_t _Nullable new_connection_handler) { Stop(__func__); }
void nw_connection_group_set_queue(nw_connection_group_t _Nonnull group, dispatch_queue_t _Nonnull queue) { Stop(__func__); }
void nw_connection_group_set_receive_handler(nw_connection_group_t _Nonnull group, uint32_t maximum_message_size, bool reject_oversized_messages, nw_connection_group_receive_handler_t _Nullable receive_handler) { Stop(__func__); }
void nw_connection_group_set_state_changed_handler(nw_connection_group_t _Nonnull group, nw_connection_group_state_changed_handler_t _Nullable state_changed_handler) { Stop(__func__); }
void nw_connection_group_start(nw_connection_group_t _Nonnull group) { Stop(__func__); }
void nw_connection_receive(nw_connection_t _Nonnull connection, uint32_t minimum_incomplete_length, uint32_t maximum_length, nw_connection_receive_completion_t _Nonnull completion) { Stop(__func__); }
void nw_connection_receive_message(nw_connection_t _Nonnull connection, nw_connection_receive_completion_t _Nonnull completion) { Stop(__func__); }
void nw_connection_restart(nw_connection_t _Nonnull connection) { Stop(__func__); }
void nw_connection_send(nw_connection_t _Nonnull connection, dispatch_data_t _Nullable content, nw_content_context_t _Nonnull context, bool is_complete, nw_connection_send_completion_t _Nonnull completion) { Stop(__func__); }
void nw_connection_set_better_path_available_handler(nw_connection_t _Nonnull connection, nw_connection_boolean_event_handler_t _Nullable handler) { Stop(__func__); }
void nw_connection_set_path_changed_handler(nw_connection_t _Nonnull connection, nw_connection_path_event_handler_t _Nullable handler) { Stop(__func__); }
void nw_connection_set_queue(nw_connection_t _Nonnull connection, dispatch_queue_t _Nonnull queue) { Stop(__func__); }
void nw_connection_set_state_changed_handler(nw_connection_t _Nonnull connection, nw_connection_state_changed_handler_t _Nullable handler) { Stop(__func__); }
void nw_connection_set_viability_changed_handler(nw_connection_t _Nonnull connection, nw_connection_boolean_event_handler_t _Nullable handler) { Stop(__func__); }
void nw_connection_start(nw_connection_t _Nonnull connection) { Stop(__func__); }
nw_content_context_t _Nullable nw_content_context_copy_antecedent(nw_content_context_t _Nonnull context) { Stop(__func__); }
nw_protocol_metadata_t nw_content_context_copy_protocol_metadata(nw_content_context_t _Nonnull context, nw_protocol_definition_t _Nonnull protocol) { Stop(__func__); }
nw_content_context_t _Nonnull nw_content_context_create(const char * _Nonnull context_identifier) { Stop(__func__); }
void nw_content_context_foreach_protocol_metadata(nw_content_context_t _Nonnull context, void (^ _Nonnull foreach_block)(nw_protocol_definition_t _Nonnull __strong, nw_protocol_metadata_t _Nonnull)) { Stop(__func__); }
uint64_t nw_content_context_get_expiration_milliseconds(nw_content_context_t _Nonnull context) { Stop(__func__); }
const char * _Nonnull nw_content_context_get_identifier(nw_content_context_t _Nonnull context) { Stop(__func__); }
bool nw_content_context_get_is_final(nw_content_context_t _Nonnull context) { Stop(__func__); }
double nw_content_context_get_relative_priority(nw_content_context_t _Nonnull context) { Stop(__func__); }
void nw_content_context_set_antecedent(nw_content_context_t _Nonnull context, nw_content_context_t _Nullable antecedent_context) { Stop(__func__); }
void nw_content_context_set_expiration_milliseconds(nw_content_context_t _Nonnull context, uint64_t expiration_milliseconds) { Stop(__func__); }
void nw_content_context_set_is_final(nw_content_context_t _Nonnull context, bool is_final) { Stop(__func__); }
void nw_content_context_set_metadata_for_protocol(nw_content_context_t _Nonnull context, nw_protocol_metadata_t _Nonnull protocol_metadata) { Stop(__func__); }
void nw_content_context_set_relative_priority(nw_content_context_t _Nonnull context, double relative_priority) { Stop(__func__); }
void nw_data_transfer_report_collect(nw_data_transfer_report_t _Nonnull report, dispatch_queue_t _Nonnull queue, nw_data_transfer_report_collect_block_t _Nonnull collect_block) { Stop(__func__); }
nw_interface_t _Nonnull nw_data_transfer_report_copy_path_interface(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_duration_milliseconds(nw_data_transfer_report_t _Nonnull report) { Stop(__func__); }
uint32_t nw_data_transfer_report_get_path_count(nw_data_transfer_report_t _Nonnull report) { Stop(__func__); }
nw_interface_radio_type_t nw_data_transfer_report_get_path_radio_type(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_received_application_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_received_ip_packet_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_received_transport_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_received_transport_duplicate_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_received_transport_out_of_order_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_sent_application_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_sent_ip_packet_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_sent_transport_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_sent_transport_retransmitted_byte_count(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
nw_data_transfer_report_state_t nw_data_transfer_report_get_state(nw_data_transfer_report_t _Nonnull report) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_transport_minimum_rtt_milliseconds(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_transport_rtt_variance(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
uint64_t nw_data_transfer_report_get_transport_smoothed_rtt_milliseconds(nw_data_transfer_report_t _Nonnull report, uint32_t path_index) { Stop(__func__); }
char * _Nonnull nw_endpoint_copy_address_string(nw_endpoint_t _Nonnull endpoint) { Stop(__func__); }
char * _Nonnull nw_endpoint_copy_port_string(nw_endpoint_t _Nonnull endpoint) { Stop(__func__); }
nw_txt_record_t _Nullable nw_endpoint_copy_txt_record(nw_endpoint_t _Nonnull endpoint) { Stop(__func__); }
nw_endpoint_t _Nonnull nw_endpoint_create_address(const struct sockaddr * _Nonnull address) { Stop(__func__); }
nw_endpoint_t _Nonnull nw_endpoint_create_bonjour_service(const char * _Nonnull name, const char * _Nonnull type, const char * _Nonnull domain) { Stop(__func__); }
nw_endpoint_t _Nonnull nw_endpoint_create_host(const char * _Nonnull hostname, const char * _Nonnull port) { Stop(__func__); }
nw_endpoint_t _Nonnull nw_endpoint_create_url(const char * _Nonnull url) { Stop(__func__); }
const struct sockaddr * _Nonnull nw_endpoint_get_address(nw_endpoint_t _Nonnull endpoint) { Stop(__func__); }
const char * _Nonnull nw_endpoint_get_bonjour_service_domain(nw_endpoint_t _Nonnull endpoint) { Stop(__func__); }
const char * _Nonnull nw_endpoint_get_bonjour_service_name(nw_endpoint_t _Nonnull endpoint) { Stop(__func__); }
const char * _Nonnull nw_endpoint_get_bonjour_service_type(nw_endpoint_t _Nonnull endpoint) { Stop(__func__); }
const char * _Nonnull nw_endpoint_get_hostname(nw_endpoint_t _Nonnull endpoint) { Stop(__func__); }
uint16_t nw_endpoint_get_port(nw_endpoint_t _Nonnull endpoint) { Stop(__func__); }
const uint8_t * _Nullable nw_endpoint_get_signature(nw_endpoint_t _Nonnull endpoint, size_t * _Nonnull out_signature_length) { Stop(__func__); }
nw_endpoint_type_t nw_endpoint_get_type(nw_endpoint_t _Nonnull endpoint) { Stop(__func__); }
const char * _Nonnull nw_endpoint_get_url(nw_endpoint_t _Nonnull endpoint) { Stop(__func__); }
CFErrorRef _Nonnull nw_error_copy_cf_error(nw_error_t _Nonnull error) { Stop(__func__); }
int nw_error_get_error_code(nw_error_t _Nonnull error) { Stop(__func__); }
nw_error_domain_t nw_error_get_error_domain(nw_error_t _Nonnull error) { Stop(__func__); }
nw_endpoint_t _Nullable nw_establishment_report_copy_proxy_endpoint(nw_establishment_report_t _Nonnull report) { Stop(__func__); }
void nw_establishment_report_enumerate_protocols(nw_establishment_report_t _Nonnull report, nw_report_protocol_enumerator_t _Nonnull enumerate_block) { Stop(__func__); }
void nw_establishment_report_enumerate_resolution_reports(nw_establishment_report_t _Nonnull report, nw_report_resolution_report_enumerator_t _Nonnull enumerate_block) { Stop(__func__); }
void nw_establishment_report_enumerate_resolutions(nw_establishment_report_t _Nonnull report, nw_report_resolution_enumerator_t _Nonnull enumerate_block) { Stop(__func__); }
uint64_t nw_establishment_report_get_attempt_started_after_milliseconds(nw_establishment_report_t _Nonnull report) { Stop(__func__); }
uint64_t nw_establishment_report_get_duration_milliseconds(nw_establishment_report_t _Nonnull report) { Stop(__func__); }
uint32_t nw_establishment_report_get_previous_attempt_count(nw_establishment_report_t _Nonnull report) { Stop(__func__); }
bool nw_establishment_report_get_proxy_configured(nw_establishment_report_t _Nonnull report) { Stop(__func__); }
bool nw_establishment_report_get_used_proxy(nw_establishment_report_t _Nonnull report) { Stop(__func__); }
void nw_ethernet_channel_cancel(nw_ethernet_channel_t _Nonnull ethernet_channel) { Stop(__func__); }
nw_ethernet_channel_t _Nonnull nw_ethernet_channel_create(uint16_t ether_type, nw_interface_t _Nonnull interface) { Stop(__func__); }
nw_ethernet_channel_t _Nonnull nw_ethernet_channel_create_with_parameters(uint16_t ether_type, nw_interface_t _Nonnull interface, nw_parameters_t _Nonnull parameters) { Stop(__func__); }
uint32_t nw_ethernet_channel_get_maximum_payload_size(nw_ethernet_channel_t _Nonnull ethernet_channel) { Stop(__func__); }
void nw_ethernet_channel_send(nw_ethernet_channel_t _Nonnull ethernet_channel, dispatch_data_t _Nonnull content, uint16_t vlan_tag, nw_ethernet_address_t _Nonnull remote_address, nw_ethernet_channel_send_completion_t _Nonnull completion) { Stop(__func__); }
void nw_ethernet_channel_set_queue(nw_ethernet_channel_t _Nonnull ethernet_channel, dispatch_queue_t _Nonnull queue) { Stop(__func__); }
void nw_ethernet_channel_set_receive_handler(nw_ethernet_channel_t _Nonnull ethernet_channel, nw_ethernet_channel_receive_handler_t _Nullable handler) { Stop(__func__); }
void nw_ethernet_channel_set_state_changed_handler(nw_ethernet_channel_t _Nonnull ethernet_channel, nw_ethernet_channel_state_changed_handler_t _Nullable handler) { Stop(__func__); }
void nw_ethernet_channel_start(nw_ethernet_channel_t _Nonnull ethernet_channel) { Stop(__func__); }
void nw_framer_async(nw_framer_t _Nonnull framer, nw_framer_block_t _Nonnull async_block) { Stop(__func__); }
nw_endpoint_t _Nonnull nw_framer_copy_local_endpoint(nw_framer_t _Nonnull framer) { Stop(__func__); }
nw_protocol_options_t _Nonnull nw_framer_copy_options(nw_framer_t _Nonnull framer) { Stop(__func__); }
nw_parameters_t _Nonnull nw_framer_copy_parameters(nw_framer_t _Nonnull framer) { Stop(__func__); }
nw_endpoint_t _Nonnull nw_framer_copy_remote_endpoint(nw_framer_t _Nonnull framer) { Stop(__func__); }
nw_protocol_definition_t _Nonnull nw_framer_create_definition(const char * _Nonnull identifier, uint32_t flags, nw_framer_start_handler_t _Nonnull start_handler) { Stop(__func__); }
nw_protocol_options_t _Nonnull nw_framer_create_options(nw_protocol_definition_t _Nonnull framer_definition) { Stop(__func__); }
void nw_framer_deliver_input(nw_framer_t _Nonnull framer, const uint8_t * _Nonnull input_buffer, size_t input_length, nw_framer_message_t _Nonnull message, bool is_complete) { Stop(__func__); }
bool nw_framer_deliver_input_no_copy(nw_framer_t _Nonnull framer, size_t input_length, nw_framer_message_t _Nonnull message, bool is_complete) { Stop(__func__); }
void nw_framer_mark_failed_with_error(nw_framer_t _Nonnull framer, int error_code) { Stop(__func__); }
void nw_framer_mark_ready(nw_framer_t _Nonnull framer) { Stop(__func__); }
bool nw_framer_message_access_value(nw_framer_message_t _Nonnull message, const char * _Nonnull key, bool (^ _Nonnull access_value)(const void * _Nullable)) { Stop(__func__); }
id _Nullable nw_framer_message_copy_object_value(nw_framer_message_t _Nonnull message, const char * _Nonnull key) { Stop(__func__); }
nw_framer_message_t _Nonnull nw_framer_message_create(nw_framer_t _Nonnull framer) { Stop(__func__); }
void nw_framer_message_set_object_value(nw_framer_message_t _Nonnull message, const char * _Nonnull key, id _Nullable value) { Stop(__func__); }
void nw_framer_message_set_value(nw_framer_message_t _Nonnull message, const char * _Nonnull key, void * _Nullable value, nw_framer_message_dispose_value_t _Nullable dispose_value) { Stop(__func__); }
id _Nullable nw_framer_options_copy_object_value(nw_protocol_options_t _Nonnull options, const char * _Nonnull key) { Stop(__func__); }
void nw_framer_options_set_object_value(nw_protocol_options_t _Nonnull options, const char * _Nonnull key, id _Nullable value) { Stop(__func__); }
bool nw_framer_parse_input(nw_framer_t _Nonnull framer, size_t minimum_incomplete_length, size_t maximum_length, uint8_t * _Nullable temp_buffer, nw_framer_parse_completion_t _Nonnull parse) { Stop(__func__); }
bool nw_framer_parse_output(nw_framer_t _Nonnull framer, size_t minimum_incomplete_length, size_t maximum_length, uint8_t * _Nullable temp_buffer, nw_framer_parse_completion_t _Nonnull parse) { Stop(__func__); }
void nw_framer_pass_through_input(nw_framer_t _Nonnull framer) { Stop(__func__); }
void nw_framer_pass_through_output(nw_framer_t _Nonnull framer) { Stop(__func__); }
bool nw_framer_prepend_application_protocol(nw_framer_t _Nonnull framer, nw_protocol_options_t _Nonnull protocol_options) { Stop(__func__); }
nw_framer_message_t _Nonnull nw_framer_protocol_create_message(nw_protocol_definition_t _Nonnull definition) { Stop(__func__); }
void nw_framer_schedule_wakeup(nw_framer_t _Nonnull framer, uint64_t milliseconds) { Stop(__func__); }
void nw_framer_set_cleanup_handler(nw_framer_t _Nonnull framer, nw_framer_cleanup_handler_t _Nonnull cleanup_handler) { Stop(__func__); }
void nw_framer_set_input_handler(nw_framer_t _Nonnull framer, nw_framer_input_handler_t _Nonnull input_handler) { Stop(__func__); }
void nw_framer_set_output_handler(nw_framer_t _Nonnull framer, nw_framer_output_handler_t _Nonnull output_handler) { Stop(__func__); }
void nw_framer_set_stop_handler(nw_framer_t _Nonnull framer, nw_framer_stop_handler_t _Nonnull stop_handler) { Stop(__func__); }
void nw_framer_set_wakeup_handler(nw_framer_t _Nonnull framer, nw_framer_wakeup_handler_t _Nonnull wakeup_handler) { Stop(__func__); }
void nw_framer_write_output(nw_framer_t _Nonnull framer, const uint8_t * _Nonnull output_buffer, size_t output_length) { Stop(__func__); }
void nw_framer_write_output_data(nw_framer_t _Nonnull framer, dispatch_data_t _Nonnull output_data) { Stop(__func__); }
bool nw_framer_write_output_no_copy(nw_framer_t _Nonnull framer, size_t output_length) { Stop(__func__); }
bool nw_group_descriptor_add_endpoint(nw_group_descriptor_t _Nonnull descriptor, nw_endpoint_t _Nonnull endpoint) { Stop(__func__); }
nw_group_descriptor_t _Nonnull nw_group_descriptor_create_multicast(nw_endpoint_t _Nonnull multicast_group) { Stop(__func__); }
nw_group_descriptor_t _Nonnull nw_group_descriptor_create_multiplex(nw_endpoint_t _Nonnull remote_endpoint) { Stop(__func__); }
void nw_group_descriptor_enumerate_endpoints(nw_group_descriptor_t _Nonnull descriptor, nw_group_descriptor_enumerate_endpoints_block_t _Nonnull enumerate_block) { Stop(__func__); }
uint32_t nw_interface_get_index(nw_interface_t _Nonnull interface) { Stop(__func__); }
const char * _Nonnull nw_interface_get_name(nw_interface_t _Nonnull interface) { Stop(__func__); }
nw_interface_type_t nw_interface_get_type(nw_interface_t _Nonnull interface) { Stop(__func__); }
nw_protocol_metadata_t _Nonnull nw_ip_create_metadata(void) { Stop(__func__); }
nw_ip_ecn_flag_t nw_ip_metadata_get_ecn_flag(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
uint64_t nw_ip_metadata_get_receive_time(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
nw_service_class_t nw_ip_metadata_get_service_class(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
void nw_ip_metadata_set_ecn_flag(nw_protocol_metadata_t _Nonnull metadata, nw_ip_ecn_flag_t ecn_flag) { Stop(__func__); }
void nw_ip_metadata_set_service_class(nw_protocol_metadata_t _Nonnull metadata, nw_service_class_t service_class) { Stop(__func__); }
void nw_ip_options_set_calculate_receive_time(nw_protocol_options_t _Nonnull options, bool calculate_receive_time) { Stop(__func__); }
void nw_ip_options_set_disable_fragmentation(nw_protocol_options_t _Nonnull options, bool disable_fragmentation) { Stop(__func__); }
void nw_ip_options_set_disable_multicast_loopback(nw_protocol_options_t _Nonnull options, bool disable_multicast_loopback) { Stop(__func__); }
void nw_ip_options_set_hop_limit(nw_protocol_options_t _Nonnull options, uint8_t hop_limit) { Stop(__func__); }
void nw_ip_options_set_local_address_preference(nw_protocol_options_t _Nonnull options, nw_ip_local_address_preference_t preference) { Stop(__func__); }
void nw_ip_options_set_use_minimum_mtu(nw_protocol_options_t _Nonnull options, bool use_minimum_mtu) { Stop(__func__); }
void nw_ip_options_set_version(nw_protocol_options_t _Nonnull options, nw_ip_version_t version) { Stop(__func__); }
void nw_listener_cancel(nw_listener_t _Nonnull listener) { Stop(__func__); }
nw_listener_t _Nullable nw_listener_create(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_listener_t _Nullable nw_listener_create_with_connection(nw_connection_t _Nonnull connection, nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_listener_t _Nonnull nw_listener_create_with_launchd_key(nw_parameters_t _Nonnull parameters, const char * _Nonnull launchd_key) { Stop(__func__); }
nw_listener_t _Nullable nw_listener_create_with_port(const char * _Nonnull port, nw_parameters_t _Nonnull parameters) { Stop(__func__); }
uint32_t nw_listener_get_new_connection_limit(nw_listener_t _Nonnull listener) { Stop(__func__); }
uint16_t nw_listener_get_port(nw_listener_t _Nonnull listener) { Stop(__func__); }
void nw_listener_set_advertise_descriptor(nw_listener_t _Nonnull listener, nw_advertise_descriptor_t _Nullable advertise_descriptor) { Stop(__func__); }
void nw_listener_set_advertised_endpoint_changed_handler(nw_listener_t _Nonnull listener, nw_listener_advertised_endpoint_changed_handler_t _Nullable handler) { Stop(__func__); }
void nw_listener_set_new_connection_group_handler(nw_listener_t _Nonnull listener, nw_listener_new_connection_group_handler_t _Nullable handler) { Stop(__func__); }
void nw_listener_set_new_connection_handler(nw_listener_t _Nonnull listener, nw_listener_new_connection_handler_t _Nullable handler) { Stop(__func__); }
void nw_listener_set_new_connection_limit(nw_listener_t _Nonnull listener, uint32_t new_connection_limit) { Stop(__func__); }
void nw_listener_set_queue(nw_listener_t _Nonnull listener, dispatch_queue_t _Nonnull queue) { Stop(__func__); }
void nw_listener_set_state_changed_handler(nw_listener_t _Nonnull listener, nw_listener_state_changed_handler_t _Nullable handler) { Stop(__func__); }
void nw_listener_start(nw_listener_t _Nonnull listener) { Stop(__func__); }
bool nw_multicast_group_descriptor_get_disable_unicast_traffic(nw_group_descriptor_t _Nonnull multicast_descriptor) { Stop(__func__); }
void nw_multicast_group_descriptor_set_disable_unicast_traffic(nw_group_descriptor_t _Nonnull multicast_descriptor, bool disable_unicast_traffic) { Stop(__func__); }
void nw_multicast_group_descriptor_set_specific_source(nw_group_descriptor_t _Nonnull multicast_descriptor, nw_endpoint_t _Nonnull source) { Stop(__func__); }
void nw_parameters_clear_prohibited_interface_types(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
void nw_parameters_clear_prohibited_interfaces(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_parameters_t _Nonnull nw_parameters_copy(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_protocol_stack_t _Nonnull nw_parameters_copy_default_protocol_stack(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_endpoint_t _Nullable nw_parameters_copy_local_endpoint(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_interface_t _Nullable nw_parameters_copy_required_interface(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_parameters_t _Nonnull nw_parameters_create(void) { Stop(__func__); }
nw_parameters_t _Nonnull nw_parameters_create_application_service(void) { Stop(__func__); }
nw_parameters_t _Nonnull nw_parameters_create_custom_ip(uint8_t custom_ip_protocol_number, nw_parameters_configure_protocol_block_t _Nonnull configure_ip) { Stop(__func__); }
nw_parameters_t _Nonnull nw_parameters_create_quic(nw_parameters_configure_protocol_block_t _Nonnull configure_quic) { Stop(__func__); }
nw_parameters_t _Nonnull nw_parameters_create_secure_tcp(nw_parameters_configure_protocol_block_t _Nonnull configure_tls, nw_parameters_configure_protocol_block_t _Nonnull configure_tcp) { Stop(__func__); }
nw_parameters_t _Nonnull nw_parameters_create_secure_udp(nw_parameters_configure_protocol_block_t _Nonnull configure_dtls, nw_parameters_configure_protocol_block_t _Nonnull configure_udp) { Stop(__func__); }
bool nw_parameters_get_allow_ultra_constrained(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_parameters_attribution_t nw_parameters_get_attribution(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_parameters_expired_dns_behavior_t nw_parameters_get_expired_dns_behavior(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
bool nw_parameters_get_fast_open_enabled(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
bool nw_parameters_get_include_peer_to_peer(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
bool nw_parameters_get_local_only(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_multipath_service_t nw_parameters_get_multipath_service(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
bool nw_parameters_get_prefer_no_proxy(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
bool nw_parameters_get_prohibit_constrained(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
bool nw_parameters_get_prohibit_expensive(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_interface_type_t nw_parameters_get_required_interface_type(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
bool nw_parameters_get_reuse_local_address(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
nw_service_class_t nw_parameters_get_service_class(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
void nw_parameters_iterate_prohibited_interface_types(nw_parameters_t _Nonnull parameters, nw_parameters_iterate_interface_types_block_t _Nonnull iterate_block) { Stop(__func__); }
void nw_parameters_iterate_prohibited_interfaces(nw_parameters_t _Nonnull parameters, nw_parameters_iterate_interfaces_block_t _Nonnull iterate_block) { Stop(__func__); }
void nw_parameters_prohibit_interface(nw_parameters_t _Nonnull parameters, nw_interface_t _Nonnull interface) { Stop(__func__); }
void nw_parameters_prohibit_interface_type(nw_parameters_t _Nonnull parameters, nw_interface_type_t interface_type) { Stop(__func__); }
void nw_parameters_require_interface(nw_parameters_t _Nonnull parameters, nw_interface_t _Nullable interface) { Stop(__func__); }
bool nw_parameters_requires_dnssec_validation(nw_parameters_t _Nonnull parameters) { Stop(__func__); }
void nw_parameters_set_allow_ultra_constrained(nw_parameters_t _Nonnull parameters, bool allow_ultra_constrained) { Stop(__func__); }
void nw_parameters_set_attribution(nw_parameters_t _Nonnull parameters, nw_parameters_attribution_t attribution) { Stop(__func__); }
void nw_parameters_set_expired_dns_behavior(nw_parameters_t _Nonnull parameters, nw_parameters_expired_dns_behavior_t expired_dns_behavior) { Stop(__func__); }
void nw_parameters_set_fast_open_enabled(nw_parameters_t _Nonnull parameters, bool fast_open_enabled) { Stop(__func__); }
void nw_parameters_set_include_peer_to_peer(nw_parameters_t _Nonnull parameters, bool include_peer_to_peer) { Stop(__func__); }
void nw_parameters_set_local_endpoint(nw_parameters_t _Nonnull parameters, nw_endpoint_t _Nullable local_endpoint) { Stop(__func__); }
void nw_parameters_set_local_only(nw_parameters_t _Nonnull parameters, bool local_only) { Stop(__func__); }
void nw_parameters_set_multipath_service(nw_parameters_t _Nonnull parameters, nw_multipath_service_t multipath_service) { Stop(__func__); }
void nw_parameters_set_prefer_no_proxy(nw_parameters_t _Nonnull parameters, bool prefer_no_proxy) { Stop(__func__); }
void nw_parameters_set_privacy_context(nw_parameters_t _Nonnull parameters, nw_privacy_context_t _Nonnull privacy_context) { Stop(__func__); }
void nw_parameters_set_prohibit_constrained(nw_parameters_t _Nonnull parameters, bool prohibit_constrained) { Stop(__func__); }
void nw_parameters_set_prohibit_expensive(nw_parameters_t _Nonnull parameters, bool prohibit_expensive) { Stop(__func__); }
void nw_parameters_set_required_interface_type(nw_parameters_t _Nonnull parameters, nw_interface_type_t interface_type) { Stop(__func__); }
void nw_parameters_set_requires_dnssec_validation(nw_parameters_t _Nonnull parameters, bool requires_dnssec_validation) { Stop(__func__); }
void nw_parameters_set_reuse_local_address(nw_parameters_t _Nonnull parameters, bool reuse_local_address) { Stop(__func__); }
void nw_parameters_set_service_class(nw_parameters_t _Nonnull parameters, nw_service_class_t service_class) { Stop(__func__); }
nw_endpoint_t _Nullable nw_path_copy_effective_local_endpoint(nw_path_t _Nonnull path) { Stop(__func__); }
nw_endpoint_t _Nullable nw_path_copy_effective_remote_endpoint(nw_path_t _Nonnull path) { Stop(__func__); }
void nw_path_enumerate_gateways(nw_path_t _Nonnull path, nw_path_enumerate_gateways_block_t _Nonnull enumerate_block) { Stop(__func__); }
void nw_path_enumerate_interfaces(nw_path_t _Nonnull path, nw_path_enumerate_interfaces_block_t _Nonnull enumerate_block) { Stop(__func__); }
nw_link_quality_t nw_path_get_link_quality(nw_path_t _Nonnull path) { Stop(__func__); }
nw_path_status_t nw_path_get_status(nw_path_t _Nonnull path) { Stop(__func__); }
nw_path_unsatisfied_reason_t nw_path_get_unsatisfied_reason(nw_path_t _Nonnull path) { Stop(__func__); }
bool nw_path_has_dns(nw_path_t _Nonnull path) { Stop(__func__); }
bool nw_path_has_ipv4(nw_path_t _Nonnull path) { Stop(__func__); }
bool nw_path_has_ipv6(nw_path_t _Nonnull path) { Stop(__func__); }
bool nw_path_is_constrained(nw_path_t _Nonnull path) { Stop(__func__); }
bool nw_path_is_equal(nw_path_t _Nonnull path, nw_path_t _Nonnull other_path) { Stop(__func__); }
bool nw_path_is_expensive(nw_path_t _Nonnull path) { Stop(__func__); }
bool nw_path_is_ultra_constrained(nw_path_t _Nonnull path) { Stop(__func__); }
void nw_path_monitor_cancel(nw_path_monitor_t _Nonnull monitor) { Stop(__func__); }
nw_path_monitor_t _Nonnull nw_path_monitor_create(void) { Stop(__func__); }
nw_path_monitor_t _Nonnull nw_path_monitor_create_for_ethernet_channel(void) { Stop(__func__); }
nw_path_monitor_t _Nonnull nw_path_monitor_create_with_type(nw_interface_type_t required_interface_type) { Stop(__func__); }
void nw_path_monitor_prohibit_interface_type(nw_path_monitor_t _Nonnull monitor, nw_interface_type_t interface_type) { Stop(__func__); }
void nw_path_monitor_set_cancel_handler(nw_path_monitor_t _Nonnull monitor, nw_path_monitor_cancel_handler_t _Nonnull cancel_handler) { Stop(__func__); }
void nw_path_monitor_set_queue(nw_path_monitor_t _Nonnull monitor, dispatch_queue_t _Nonnull queue) { Stop(__func__); }
void nw_path_monitor_set_update_handler(nw_path_monitor_t _Nonnull monitor, nw_path_monitor_update_handler_t _Nonnull update_handler) { Stop(__func__); }
void nw_path_monitor_start(nw_path_monitor_t _Nonnull monitor) { Stop(__func__); }
bool nw_path_uses_interface_type(nw_path_t _Nonnull path, nw_interface_type_t interface_type) { Stop(__func__); }
void nw_privacy_context_add_proxy(nw_privacy_context_t _Nonnull privacy_context, nw_proxy_config_t _Nonnull proxy_config) { Stop(__func__); }
void nw_privacy_context_clear_proxies(nw_privacy_context_t _Nonnull privacy_context) { Stop(__func__); }
nw_privacy_context_t _Nonnull nw_privacy_context_create(const char * _Nonnull description) { Stop(__func__); }
void nw_privacy_context_disable_logging(nw_privacy_context_t _Nonnull privacy_context) { Stop(__func__); }
void nw_privacy_context_flush_cache(nw_privacy_context_t _Nonnull privacy_context) { Stop(__func__); }
void nw_privacy_context_require_encrypted_name_resolution(nw_privacy_context_t _Nonnull privacy_context, bool require_encrypted_name_resolution, nw_resolver_config_t _Nullable fallback_resolver_config) { Stop(__func__); }
nw_protocol_definition_t _Nonnull nw_protocol_copy_ip_definition(void) { Stop(__func__); }
nw_protocol_definition_t _Nonnull nw_protocol_copy_quic_definition(void) { Stop(__func__); }
nw_protocol_definition_t _Nonnull nw_protocol_copy_tcp_definition(void) { Stop(__func__); }
nw_protocol_definition_t _Nonnull nw_protocol_copy_tls_definition(void) { Stop(__func__); }
nw_protocol_definition_t _Nonnull nw_protocol_copy_udp_definition(void) { Stop(__func__); }
nw_protocol_definition_t _Nonnull nw_protocol_copy_ws_definition(void) { Stop(__func__); }
bool nw_protocol_definition_is_equal(nw_protocol_definition_t _Nonnull definition1, nw_protocol_definition_t _Nonnull definition2) { Stop(__func__); }
nw_protocol_definition_t _Nonnull nw_protocol_metadata_copy_definition(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
bool nw_protocol_metadata_is_framer_message(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
bool nw_protocol_metadata_is_ip(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
bool nw_protocol_metadata_is_quic(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
bool nw_protocol_metadata_is_tcp(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
bool nw_protocol_metadata_is_tls(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
bool nw_protocol_metadata_is_udp(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
bool nw_protocol_metadata_is_ws(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
nw_protocol_definition_t _Nonnull nw_protocol_options_copy_definition(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
bool nw_protocol_options_is_quic(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
void nw_protocol_stack_clear_application_protocols(nw_protocol_stack_t _Nonnull stack) { Stop(__func__); }
nw_protocol_options_t _Nullable nw_protocol_stack_copy_internet_protocol(nw_protocol_stack_t _Nonnull stack) { Stop(__func__); }
nw_protocol_options_t _Nullable nw_protocol_stack_copy_transport_protocol(nw_protocol_stack_t _Nonnull stack) { Stop(__func__); }
void nw_protocol_stack_iterate_application_protocols(nw_protocol_stack_t _Nonnull stack, nw_protocol_stack_iterate_protocols_block_t _Nonnull iterate_block) { Stop(__func__); }
void nw_protocol_stack_prepend_application_protocol(nw_protocol_stack_t _Nonnull stack, nw_protocol_options_t _Nonnull protocol) { Stop(__func__); }
void nw_protocol_stack_set_transport_protocol(nw_protocol_stack_t _Nonnull stack, nw_protocol_options_t _Nonnull protocol) { Stop(__func__); }
void nw_proxy_config_add_excluded_domain(nw_proxy_config_t _Nonnull config, const char * _Nonnull excluded_domain) { Stop(__func__); }
void nw_proxy_config_add_match_domain(nw_proxy_config_t _Nonnull config, const char * _Nonnull match_domain) { Stop(__func__); }
void nw_proxy_config_clear_excluded_domains(nw_proxy_config_t _Nonnull config) { Stop(__func__); }
void nw_proxy_config_clear_match_domains(nw_proxy_config_t _Nonnull config) { Stop(__func__); }
nw_proxy_config_t _Nonnull nw_proxy_config_create_http_connect(nw_endpoint_t _Nonnull proxy_endpoint, nw_protocol_options_t _Nullable proxy_tls_options) { Stop(__func__); }
nw_proxy_config_t _Nonnull nw_proxy_config_create_oblivious_http(nw_relay_hop_t _Nonnull relay, const char * _Nonnull relay_resource_path, const uint8_t * _Nonnull gateway_key_config, size_t gateway_key_config_length) { Stop(__func__); }
nw_proxy_config_t _Nonnull nw_proxy_config_create_relay(nw_relay_hop_t _Nonnull first_hop, nw_relay_hop_t _Nullable second_hop) { Stop(__func__); }
nw_proxy_config_t _Nonnull nw_proxy_config_create_socksv5(nw_endpoint_t _Nonnull proxy_endpoint) { Stop(__func__); }
void nw_proxy_config_enumerate_excluded_domains(nw_proxy_config_t _Nonnull config, nw_proxy_domain_enumerator_t _Nonnull enumerator) { Stop(__func__); }
void nw_proxy_config_enumerate_match_domains(nw_proxy_config_t _Nonnull config, nw_proxy_domain_enumerator_t _Nonnull enumerator) { Stop(__func__); }
bool nw_proxy_config_get_failover_allowed(nw_proxy_config_t _Nonnull proxy_config) { Stop(__func__); }
void nw_proxy_config_set_failover_allowed(nw_proxy_config_t _Nonnull proxy_config, bool failover_allowed) { Stop(__func__); }
void nw_proxy_config_set_username_and_password(nw_proxy_config_t _Nonnull proxy_config, const char * _Nonnull username, const char * _Nullable password) { Stop(__func__); }
void nw_quic_add_tls_application_protocol(nw_protocol_options_t _Nonnull options, const char * _Nonnull application_protocol) { Stop(__func__); }
sec_protocol_metadata_t _Nonnull nw_quic_copy_sec_protocol_metadata(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
sec_protocol_options_t _Nonnull nw_quic_copy_sec_protocol_options(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
nw_protocol_options_t _Nonnull nw_quic_create_options(void) { Stop(__func__); }
uint64_t nw_quic_get_application_error(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
const char * _Nullable nw_quic_get_application_error_reason(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
uint32_t nw_quic_get_idle_timeout(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
uint64_t nw_quic_get_initial_max_data(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
uint64_t nw_quic_get_initial_max_stream_data_bidirectional_local(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
uint64_t nw_quic_get_initial_max_stream_data_bidirectional_remote(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
uint64_t nw_quic_get_initial_max_stream_data_unidirectional(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
uint64_t nw_quic_get_initial_max_streams_bidirectional(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
uint64_t nw_quic_get_initial_max_streams_unidirectional(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
uint16_t nw_quic_get_keepalive_interval(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
uint64_t nw_quic_get_local_max_streams_bidirectional(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
uint64_t nw_quic_get_local_max_streams_unidirectional(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
uint16_t nw_quic_get_max_datagram_frame_size(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
uint16_t nw_quic_get_max_udp_payload_size(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
uint64_t nw_quic_get_remote_idle_timeout(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
uint64_t nw_quic_get_remote_max_streams_bidirectional(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
uint64_t nw_quic_get_remote_max_streams_unidirectional(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
uint64_t nw_quic_get_stream_application_error(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
uint64_t nw_quic_get_stream_id(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
bool nw_quic_get_stream_is_datagram(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
bool nw_quic_get_stream_is_unidirectional(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
uint8_t nw_quic_get_stream_type(nw_protocol_metadata_t _Nonnull stream_metadata) { Stop(__func__); }
uint16_t nw_quic_get_stream_usable_datagram_frame_size(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
void nw_quic_set_application_error(nw_protocol_metadata_t _Nonnull metadata, uint64_t application_error, const char * _Nullable reason) { Stop(__func__); }
void nw_quic_set_idle_timeout(nw_protocol_options_t _Nonnull options, uint32_t idle_timeout) { Stop(__func__); }
void nw_quic_set_initial_max_data(nw_protocol_options_t _Nonnull options, uint64_t initial_max_data) { Stop(__func__); }
void nw_quic_set_initial_max_stream_data_bidirectional_local(nw_protocol_options_t _Nonnull options, uint64_t initial_max_stream_data_bidirectional_local) { Stop(__func__); }
void nw_quic_set_initial_max_stream_data_bidirectional_remote(nw_protocol_options_t _Nonnull options, uint64_t initial_max_stream_data_bidirectional_remote) { Stop(__func__); }
void nw_quic_set_initial_max_stream_data_unidirectional(nw_protocol_options_t _Nonnull options, uint64_t initial_max_stream_data_unidirectional) { Stop(__func__); }
void nw_quic_set_initial_max_streams_bidirectional(nw_protocol_options_t _Nonnull options, uint64_t initial_max_streams_bidirectional) { Stop(__func__); }
void nw_quic_set_initial_max_streams_unidirectional(nw_protocol_options_t _Nonnull options, uint64_t initial_max_streams_unidirectional) { Stop(__func__); }
void nw_quic_set_keepalive_interval(nw_protocol_metadata_t _Nonnull metadata, uint16_t keepalive_interval) { Stop(__func__); }
void nw_quic_set_local_max_streams_bidirectional(nw_protocol_metadata_t _Nonnull metadata, uint64_t max_streams_bidirectional) { Stop(__func__); }
void nw_quic_set_local_max_streams_unidirectional(nw_protocol_metadata_t _Nonnull metadata, uint64_t max_streams_unidirectional) { Stop(__func__); }
void nw_quic_set_max_datagram_frame_size(nw_protocol_options_t _Nonnull options, uint16_t max_datagram_frame_size) { Stop(__func__); }
void nw_quic_set_max_udp_payload_size(nw_protocol_options_t _Nonnull options, uint16_t max_udp_payload_size) { Stop(__func__); }
void nw_quic_set_stream_application_error(nw_protocol_metadata_t _Nonnull metadata, uint64_t application_error) { Stop(__func__); }
void nw_quic_set_stream_is_datagram(nw_protocol_options_t _Nonnull options, bool is_datagram) { Stop(__func__); }
void nw_quic_set_stream_is_unidirectional(nw_protocol_options_t _Nonnull options, bool is_unidirectional) { Stop(__func__); }
void nw_relay_hop_add_additional_http_header_field(nw_relay_hop_t _Nonnull relay_hop, const char * _Nonnull field_name, const char * _Nonnull field_value) { Stop(__func__); }
nw_relay_hop_t _Nonnull nw_relay_hop_create(nw_endpoint_t _Nullable http3_relay_endpoint, nw_endpoint_t _Nullable http2_relay_endpoint, nw_protocol_options_t _Nullable relay_tls_options) { Stop(__func__); }
nw_endpoint_t _Nonnull nw_resolution_report_copy_preferred_endpoint(nw_resolution_report_t _Nonnull resolution_report) { Stop(__func__); }
nw_endpoint_t _Nonnull nw_resolution_report_copy_successful_endpoint(nw_resolution_report_t _Nonnull resolution_report) { Stop(__func__); }
uint32_t nw_resolution_report_get_endpoint_count(nw_resolution_report_t _Nonnull resolution_report) { Stop(__func__); }
uint64_t nw_resolution_report_get_milliseconds(nw_resolution_report_t _Nonnull resolution_report) { Stop(__func__); }
nw_report_resolution_protocol_t nw_resolution_report_get_protocol(nw_resolution_report_t _Nonnull resolution_report) { Stop(__func__); }
nw_report_resolution_source_t nw_resolution_report_get_source(nw_resolution_report_t _Nonnull resolution_report) { Stop(__func__); }
void nw_resolver_config_add_server_address(nw_resolver_config_t _Nonnull config, nw_endpoint_t _Nonnull server_address) { Stop(__func__); }
nw_resolver_config_t _Nonnull nw_resolver_config_create_https(nw_endpoint_t _Nonnull url_endpoint) { Stop(__func__); }
nw_resolver_config_t _Nonnull nw_resolver_config_create_tls(nw_endpoint_t _Nonnull server_endpoint) { Stop(__func__); }
nw_protocol_options_t _Nonnull nw_tcp_create_options(void) { Stop(__func__); }
uint32_t nw_tcp_get_available_receive_buffer(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
uint32_t nw_tcp_get_available_send_buffer(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
void nw_tcp_options_set_connection_timeout(nw_protocol_options_t _Nonnull options, uint32_t connection_timeout) { Stop(__func__); }
void nw_tcp_options_set_disable_ack_stretching(nw_protocol_options_t _Nonnull options, bool disable_ack_stretching) { Stop(__func__); }
void nw_tcp_options_set_disable_ecn(nw_protocol_options_t _Nonnull options, bool disable_ecn) { Stop(__func__); }
void nw_tcp_options_set_enable_fast_open(nw_protocol_options_t _Nonnull options, bool enable_fast_open) { Stop(__func__); }
void nw_tcp_options_set_enable_keepalive(nw_protocol_options_t _Nonnull options, bool enable_keepalive) { Stop(__func__); }
void nw_tcp_options_set_keepalive_count(nw_protocol_options_t _Nonnull options, uint32_t keepalive_count) { Stop(__func__); }
void nw_tcp_options_set_keepalive_idle_time(nw_protocol_options_t _Nonnull options, uint32_t keepalive_idle_time) { Stop(__func__); }
void nw_tcp_options_set_keepalive_interval(nw_protocol_options_t _Nonnull options, uint32_t keepalive_interval) { Stop(__func__); }
void nw_tcp_options_set_maximum_segment_size(nw_protocol_options_t _Nonnull options, uint32_t maximum_segment_size) { Stop(__func__); }
void nw_tcp_options_set_multipath_force_version(nw_protocol_options_t _Nonnull options, nw_multipath_version_t multipath_force_version) { Stop(__func__); }
void nw_tcp_options_set_no_delay(nw_protocol_options_t _Nonnull options, bool no_delay) { Stop(__func__); }
void nw_tcp_options_set_no_options(nw_protocol_options_t _Nonnull options, bool no_options) { Stop(__func__); }
void nw_tcp_options_set_no_push(nw_protocol_options_t _Nonnull options, bool no_push) { Stop(__func__); }
void nw_tcp_options_set_persist_timeout(nw_protocol_options_t _Nonnull options, uint32_t persist_timeout) { Stop(__func__); }
void nw_tcp_options_set_retransmit_connection_drop_time(nw_protocol_options_t _Nonnull options, uint32_t retransmit_connection_drop_time) { Stop(__func__); }
void nw_tcp_options_set_retransmit_fin_drop(nw_protocol_options_t _Nonnull options, bool retransmit_fin_drop) { Stop(__func__); }
int nw_tcp_set_max_pacing_rate(nw_protocol_metadata_t _Nonnull metadata, uint64_t max_pacing_rate) { Stop(__func__); }
sec_protocol_metadata_t _Nonnull nw_tls_copy_sec_protocol_metadata(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
sec_protocol_options_t _Nonnull nw_tls_copy_sec_protocol_options(nw_protocol_options_t _Nonnull options) { Stop(__func__); }
nw_protocol_options_t _Nonnull nw_tls_create_options(void) { Stop(__func__); }
bool nw_txt_record_access_bytes(nw_txt_record_t _Nonnull txt_record, nw_txt_record_access_bytes_t _Nonnull access_bytes) { Stop(__func__); }
bool nw_txt_record_access_key(nw_txt_record_t _Nonnull txt_record, const char * _Nonnull key, nw_txt_record_access_key_t _Nonnull access_value) { Stop(__func__); }
bool nw_txt_record_apply(nw_txt_record_t _Nonnull txt_record, nw_txt_record_applier_t _Nonnull applier) { Stop(__func__); }
nw_txt_record_t _Nullable nw_txt_record_copy(nw_txt_record_t _Nullable txt_record) { Stop(__func__); }
nw_txt_record_t _Nonnull nw_txt_record_create_dictionary(void) { Stop(__func__); }
nw_txt_record_t _Nonnull nw_txt_record_create_with_bytes(const uint8_t * _Nonnull txt_bytes, size_t txt_len) { Stop(__func__); }
nw_txt_record_find_key_t nw_txt_record_find_key(nw_txt_record_t _Nonnull txt_record, const char * _Nonnull key) { Stop(__func__); }
size_t nw_txt_record_get_key_count(nw_txt_record_t _Nullable txt_record) { Stop(__func__); }
bool nw_txt_record_is_dictionary(nw_txt_record_t _Nonnull txt_record) { Stop(__func__); }
bool nw_txt_record_is_equal(nw_txt_record_t _Nullable left, nw_txt_record_t _Nullable right) { Stop(__func__); }
bool nw_txt_record_remove_key(nw_txt_record_t _Nonnull txt_record, const char * _Nonnull key) { Stop(__func__); }
bool nw_txt_record_set_key(nw_txt_record_t _Nonnull txt_record, const char * _Nonnull key, const uint8_t * _Nullable value, size_t value_len) { Stop(__func__); }
nw_protocol_metadata_t _Nonnull nw_udp_create_metadata(void) { Stop(__func__); }
nw_protocol_options_t _Nonnull nw_udp_create_options(void) { Stop(__func__); }
void nw_udp_options_set_prefer_no_checksum(nw_protocol_options_t _Nonnull options, bool prefer_no_checksum) { Stop(__func__); }
nw_protocol_metadata_t _Nonnull nw_ws_create_metadata(nw_ws_opcode_t opcode) { Stop(__func__); }
nw_protocol_options_t _Nonnull nw_ws_create_options(nw_ws_version_t version) { Stop(__func__); }
nw_ws_response_t _Nonnull nw_ws_metadata_copy_server_response(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
nw_ws_close_code_t nw_ws_metadata_get_close_code(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
nw_ws_opcode_t nw_ws_metadata_get_opcode(nw_protocol_metadata_t _Nonnull metadata) { Stop(__func__); }
void nw_ws_metadata_set_close_code(nw_protocol_metadata_t _Nonnull metadata, nw_ws_close_code_t close_code) { Stop(__func__); }
void nw_ws_metadata_set_pong_handler(nw_protocol_metadata_t _Nonnull metadata, dispatch_queue_t _Nonnull client_queue, nw_ws_pong_handler_t _Nonnull pong_handler) { Stop(__func__); }
void nw_ws_options_add_additional_header(nw_protocol_options_t _Nonnull options, const char * _Nonnull name, const char * _Nonnull value) { Stop(__func__); }
void nw_ws_options_add_subprotocol(nw_protocol_options_t _Nonnull options, const char * _Nonnull subprotocol) { Stop(__func__); }
void nw_ws_options_set_auto_reply_ping(nw_protocol_options_t _Nonnull options, bool auto_reply_ping) { Stop(__func__); }
void nw_ws_options_set_client_request_handler(nw_protocol_options_t _Nonnull options, dispatch_queue_t _Nonnull client_queue, nw_ws_client_request_handler_t _Nonnull handler) { Stop(__func__); }
void nw_ws_options_set_maximum_message_size(nw_protocol_options_t _Nonnull options, size_t maximum_message_size) { Stop(__func__); }
void nw_ws_options_set_skip_handshake(nw_protocol_options_t _Nonnull options, bool skip_handshake) { Stop(__func__); }
bool nw_ws_request_enumerate_additional_headers(nw_ws_request_t _Nonnull request, nw_ws_additional_header_enumerator_t _Nonnull enumerator) { Stop(__func__); }
bool nw_ws_request_enumerate_subprotocols(nw_ws_request_t _Nonnull request, nw_ws_subprotocol_enumerator_t _Nonnull enumerator) { Stop(__func__); }
void nw_ws_response_add_additional_header(nw_ws_response_t _Nonnull response, const char * _Nonnull name, const char * _Nonnull value) { Stop(__func__); }
nw_ws_response_t _Nonnull nw_ws_response_create(nw_ws_response_status_t status, const char * _Nullable selected_subprotocol) { Stop(__func__); }
bool nw_ws_response_enumerate_additional_headers(nw_ws_response_t _Nonnull response, nw_ws_additional_header_enumerator_t _Nonnull enumerator) { Stop(__func__); }
const char * _Nullable nw_ws_response_get_selected_subprotocol(nw_ws_response_t _Nonnull response) { Stop(__func__); }
nw_ws_response_status_t nw_ws_response_get_status(nw_ws_response_t _Nullable response) { Stop(__func__); }

@implementation NSURLSessionConfiguration (NetworkPlaceholders)
- (NSArray<nw_proxy_config_t> *)proxyConfigurations { Stop(__func__); }
- (void)setProxyConfigurations:(NSArray<nw_proxy_config_t> *)value { Stop(__func__); }
@end
