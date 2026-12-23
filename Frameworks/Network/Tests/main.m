// Tests the C interface of Network. Every check holds for the system's framework too; the expected values were observed there on macOS 27.0.
// Connections and listeners only use the loopback interface, and no service is advertised or looked for.
#import <Foundation/Foundation.h>
#import <Network/Network.h>
#import <Network/NSURLSession+Network.h>
#import <arpa/inet.h>

static int failures, checks;
static dispatch_queue_t queue;
#define CHECK(condition) do { checks++; if (!(condition)) { failures++; printf("FAILED line %d: %s\n", __LINE__, #condition); } } while (0)
#define TEXT(expression, expected) do { checks++; const char *text = (expression); if (!text || strcmp(text, expected)) { failures++; printf("FAILED line %d: %s is %s\n", __LINE__, #expression, text ?: "NULL"); } } while (0)
#define OWNED(expression, expected) do { char *owned = (expression); TEXT(owned, expected); free(owned); } while (0)

// MARK: Waiting for blocks

/// Runs other blocks until something is so, for five seconds at most.
static bool Until(bool (^condition)(void)) {
    for (int i = 0; i < 500; i++) {
        __block bool isSo;
        dispatch_sync(queue, ^{ isSo = condition(); });
        if (isSo) return true;
        usleep(10000);
    }
    return false;
}
#define UNTIL(condition) CHECK(Until(^bool { return (condition); }))
static void Settle(void) { usleep(200000); dispatch_sync(queue, ^{}); }

static int Code(nw_error_t error) { return error ? nw_error_get_error_code(error) : 0; }
static dispatch_data_t Data(const char *text) { return dispatch_data_create(text, strlen(text), NULL, DISPATCH_DATA_DESTRUCTOR_DEFAULT); }

/// What a connection has told.
@interface Peer : NSObject
@property nw_connection_t connection;
@property NSMutableArray<NSNumber *> *states;
@property int lastError, viable, paths;
@end
@implementation Peer
+ (instancetype)with:(nw_connection_t)connection {
    Peer *peer = [Peer new];
    peer.connection = connection;
    peer.states = [NSMutableArray new];
    __weak Peer *weak = peer;
    nw_connection_set_queue(connection, queue);
    nw_connection_set_state_changed_handler(connection, ^(nw_connection_state_t state, nw_error_t error) { [weak.states addObject:@(state)]; weak.lastError = Code(error); });
    nw_connection_set_viability_changed_handler(connection, ^(bool isViable) { weak.viable += isViable; });
    nw_connection_set_path_changed_handler(connection, ^(nw_path_t path) { weak.paths++; });
    return peer;
}
+ (instancetype)starting:(nw_connection_t)connection {
    Peer *peer = [self with:connection];
    nw_connection_start(connection);
    return peer;
}
- (int)state { return self.states.lastObject.intValue; }
@end

/// What a receive or a send brought.
@interface Answer : NSObject
@property bool isThere, isComplete, isFinal;
@property int error;
@property NSString *text, *name;
@property nw_content_context_t context;
@end
@implementation Answer
- (void)takeData:(dispatch_data_t)data context:(nw_content_context_t)context isComplete:(bool)isComplete error:(nw_error_t)error {
    self.text = data ? [[NSString alloc] initWithData:(NSData *)data encoding:NSISOLatin1StringEncoding] : nil;
    self.context = context;
    self.name = context ? @(nw_content_context_get_identifier(context)) : nil;
    self.isFinal = context && nw_content_context_get_is_final(context);
    self.isComplete = isComplete;
    self.error = Code(error);
    self.isThere = true;
}
@end
static Answer *Receive(Peer *peer, uint32_t minimum, uint32_t maximum) {
    Answer *answer = [Answer new];
    nw_connection_receive(peer.connection, minimum, maximum, ^(dispatch_data_t data, nw_content_context_t context, bool isComplete, nw_error_t error) {
        [answer takeData:data context:context isComplete:isComplete error:error];
    });
    return answer;
}
static Answer *ReceiveMessage(Peer *peer) {
    Answer *answer = [Answer new];
    nw_connection_receive_message(peer.connection, ^(dispatch_data_t data, nw_content_context_t context, bool isComplete, nw_error_t error) {
        [answer takeData:data context:context isComplete:isComplete error:error];
    });
    return answer;
}
static Answer *Send(Peer *peer, const char *text, nw_content_context_t context, bool isComplete) {
    Answer *answer = [Answer new];
    nw_connection_send(peer.connection, text ? Data(text) : nil, context, isComplete, ^(nw_error_t error) { answer.error = Code(error); answer.isThere = true; });
    return answer;
}
static bool Is(Answer *answer, NSString *text, NSString *name, bool isFinal, bool isComplete, int error) {
    Until(^bool { return answer.isThere; });
    bool isSame = answer.isThere && (text ? [answer.text isEqual:text] : !answer.text) && (name ? [answer.name isEqual:name] : !answer.name)
        && answer.isFinal == isFinal && answer.isComplete == isComplete && answer.error == error;
    if (!isSame) printf("there %d: %s in %s, final %d, complete %d, error %d\n", answer.isThere, answer.text.UTF8String ?: "nil", answer.name.UTF8String ?: "nil", answer.isFinal, answer.isComplete, answer.error);
    return isSame;
}
static bool Sent(Answer *answer, int error) {
    Until(^bool { return answer.isThere; });
    if (!answer.isThere || answer.error != error) printf("there %d: error %d\n", answer.isThere, answer.error);
    return answer.isThere && answer.error == error;
}
#define RECEIVED(...) CHECK(Is(__VA_ARGS__))
#define SENT(...) CHECK(Sent(__VA_ARGS__))

/// A listener on the loopback interface, and what it was given.
@interface Server : NSObject
@property nw_listener_t listener;
@property NSMutableArray<Peer *> *peers;
@property int state, error;
@end
@implementation Server
+ (instancetype)with:(nw_parameters_t)parameters {
    Server *server = [Server new];
    server.peers = [NSMutableArray new];
    nw_parameters_set_local_endpoint(parameters, nw_endpoint_create_host("127.0.0.1", "0"));
    server.listener = nw_listener_create(parameters);
    __weak Server *weak = server;
    nw_listener_set_queue(server.listener, queue);
    nw_listener_set_state_changed_handler(server.listener, ^(nw_listener_state_t state, nw_error_t error) { weak.state = state; weak.error = Code(error); });
    nw_listener_set_new_connection_handler(server.listener, ^(nw_connection_t connection) { [weak.peers addObject:[Peer starting:connection]]; });
    return server;
}
+ (instancetype)starting:(nw_parameters_t)parameters {
    Server *server = [self with:parameters];
    nw_listener_start(server.listener);
    CHECK(Until(^bool { return server.state == nw_listener_state_ready; }));
    return server;
}
- (nw_endpoint_t)endpoint { return nw_endpoint_create_host("127.0.0.1", self.port.UTF8String); }
- (NSString *)port { return [NSString stringWithFormat:@"%d", nw_listener_get_port(self.listener)]; }
- (Peer *)peer { CHECK(Until(^bool { return self.peers.lastObject.state == nw_connection_state_ready; })); return self.peers.lastObject; }
- (void)stop {
    for (Peer *peer in self.peers) nw_connection_cancel(peer.connection);
    nw_listener_cancel(self.listener);
    CHECK(Until(^bool { return self.state == nw_listener_state_cancelled; }));
}
@end

static nw_parameters_t TCP(void) { return nw_parameters_create_secure_tcp(NW_PARAMETERS_DISABLE_PROTOCOL, NW_PARAMETERS_DEFAULT_CONFIGURATION); }
static nw_parameters_t UDP(void) { return nw_parameters_create_secure_udp(NW_PARAMETERS_DISABLE_PROTOCOL, NW_PARAMETERS_DEFAULT_CONFIGURATION); }
static nw_parameters_t With(nw_protocol_options_t options) {
    nw_parameters_t parameters = TCP();
    nw_protocol_stack_prepend_application_protocol(nw_parameters_copy_default_protocol_stack(parameters), options);
    return parameters;
}
static Peer *Connect(nw_endpoint_t endpoint, nw_parameters_t parameters) { return [Peer starting:nw_connection_create(endpoint, parameters)]; }
static void Cancel(Peer *peer) { nw_connection_cancel(peer.connection); CHECK(Until(^bool { return peer.state == nw_connection_state_cancelled; })); }

// MARK: Objects

static void TestEndpoints(void) {
    nw_endpoint_t host = nw_endpoint_create_host("example.com", "https");
    CHECK(nw_endpoint_get_type(host) == nw_endpoint_type_host);
    TEXT(nw_endpoint_get_hostname(host), "example.com");
    CHECK(nw_endpoint_get_port(host) == 443);
    OWNED(nw_endpoint_copy_port_string(host), "443");
    CHECK(nw_endpoint_copy_address_string(host) == NULL && nw_endpoint_get_address(host) == NULL);
    TEXT(host.description.UTF8String, "example.com:443");
    for (NSString *port in @[@"zork", @"", @"99999"]) CHECK(nw_endpoint_create_host("example.com", port.UTF8String) == nil);
    // A host that is written as an address is one.
    nw_endpoint_t address = nw_endpoint_create_host("127.1", "80");
    CHECK(nw_endpoint_get_type(address) == nw_endpoint_type_address);
    OWNED(nw_endpoint_copy_address_string(address), "127.0.0.1");
    nw_endpoint_t scoped = nw_endpoint_create_host("fe80::1%lo0", "80");
    OWNED(nw_endpoint_copy_address_string(scoped), "fe80::1%lo0");
    TEXT(nw_endpoint_get_hostname(scoped), "fe80::1");
    TEXT(scoped.description.UTF8String, "fe80::1%lo0.80");
    CHECK(nw_endpoint_get_type(nw_endpoint_create_host("[::1]", "80")) == nw_endpoint_type_host);

    struct sockaddr_in version4 = {.sin_len = sizeof version4, .sin_family = AF_INET, .sin_port = htons(80), .sin_addr.s_addr = htonl(0x01020304)};
    nw_endpoint_t made = nw_endpoint_create_address((struct sockaddr *)&version4);
    TEXT(made.description.UTF8String, "1.2.3.4:80");
    CHECK(!memcmp(nw_endpoint_get_address(made), &version4, 8));
    version4.sin_len = 0;
    CHECK(nw_endpoint_create_address((struct sockaddr *)&version4) == nil);

    nw_endpoint_t service = nw_endpoint_create_bonjour_service("a b", "_http._tcp", "local");
    CHECK(nw_endpoint_get_type(service) == nw_endpoint_type_bonjour_service && nw_endpoint_get_hostname(service) == NULL);
    TEXT(nw_endpoint_get_bonjour_service_name(service), "a b");
    TEXT(nw_endpoint_get_bonjour_service_type(service), "_http._tcp");
    TEXT(nw_endpoint_get_bonjour_service_domain(service), "local");
    TEXT(service.description.UTF8String, "a\\032b._http._tcp.local.");

    struct { const char *text, *host; int port; } urls[] = {{"https://ex.com/a?b", "ex.com", 443}, {"ws://ex.com", "ex.com", 80}, {"wss://ex.com", "ex.com", 443},
        {"ftp://ex.com", "ex.com", 21}, {"zork://ex.com", "ex.com", 0}, {"http://[::1]:8/", "::1", 8}, {"mailto:a@b", "", 0}};
    for (size_t i = 0; i < sizeof urls / sizeof *urls; i++) {
        nw_endpoint_t url = nw_endpoint_create_url(urls[i].text);
        CHECK(nw_endpoint_get_type(url) == nw_endpoint_type_url && nw_endpoint_get_port(url) == urls[i].port);
        TEXT(nw_endpoint_get_hostname(url), urls[i].host);
        TEXT(nw_endpoint_get_url(url), urls[i].text);
    }
    CHECK(nw_endpoint_create_url("ex.com") == nil);
}

static int Find(nw_txt_record_t record, const char *key) { return nw_txt_record_find_key(record, key); }
static bool Set(nw_txt_record_t record, const char *key, const char *value) { return nw_txt_record_set_key(record, key, (const uint8_t *)value, value ? strlen(value) : 0); }
static NSString *Keys(nw_txt_record_t record) {
    NSMutableArray *keys = [NSMutableArray new];
    nw_txt_record_apply(record, ^bool(const char *key, nw_txt_record_find_key_t found, const uint8_t *value, size_t length) {
        [keys addObject:[NSString stringWithFormat:@"%s:%d:%zu", key, found, length]];
        return true;
    });
    return [keys componentsJoinedByString:@" "];
}

static void TestRecords(void) {
    nw_txt_record_t record = nw_txt_record_create_dictionary();
    CHECK(nw_txt_record_is_dictionary(record) && nw_txt_record_get_key_count(record) == 0);
    CHECK(nw_txt_record_access_bytes(record, ^bool(const uint8_t *bytes, size_t length) { return length == 1 && !bytes[0]; }));
    CHECK(Set(record, "a", "1") && Set(record, "b", NULL) && Set(record, "c", ""));
    CHECK([Keys(record) isEqual:@"a:4:1 b:2:0 c:3:0"]);
    // Case doesn't count, and what is replaced goes to the end.
    CHECK(Set(record, "A", "22") && [Keys(record) isEqual:@"b:2:0 c:3:0 A:4:2"] && Find(record, "a") == nw_txt_record_find_key_non_empty_value);
    CHECK(Find(record, "zork") == nw_txt_record_find_key_not_present);
    CHECK(!Set(record, "", "1") && !Set(record, "a=b", "1") && !Set(record, "a\n", "1"));
    char value[252] = {0};
    memset(value, 'x', 251);
    CHECK(!Set(record, "big", value));
    value[250] = 0;
    CHECK(Set(record, "big", value) && nw_txt_record_remove_key(record, "BIG") && !nw_txt_record_remove_key(record, "big"));
    __block int calls = 0;
    CHECK(!nw_txt_record_access_key(record, "no", ^bool(const char *key, nw_txt_record_find_key_t found, const uint8_t *bytes, size_t length) {
        calls += found == nw_txt_record_find_key_not_present && !bytes && !length;
        return false;
    }) && calls == 1);

    nw_txt_record_t other = nw_txt_record_copy(record);
    CHECK(nw_txt_record_is_equal(record, other) && nw_txt_record_remove_key(other, "b") && !nw_txt_record_is_equal(record, other) && Set(other, "b", NULL));
    CHECK(nw_txt_record_is_equal(record, other));

    // The bytes of something else.
    nw_txt_record_t malformed = nw_txt_record_create_with_bytes((const uint8_t *)"\x09zork", 5);
    CHECK(!nw_txt_record_is_dictionary(malformed) && nw_txt_record_get_key_count(malformed) == 0 && !Set(malformed, "a", "1"));
    CHECK(Find(malformed, "a") == nw_txt_record_find_key_invalid);
    CHECK(nw_txt_record_access_bytes(malformed, ^bool(const uint8_t *bytes, size_t length) { return length == 5; }));
    CHECK(nw_txt_record_create_with_bytes((const uint8_t *)"", 0) == nil);
}

static void TestContexts(void) {
    nw_content_context_t context = nw_content_context_create("mine");
    TEXT(nw_content_context_get_identifier(context), "mine");
    CHECK(!nw_content_context_get_is_final(context) && nw_content_context_get_expiration_milliseconds(context) == 0 && nw_content_context_get_relative_priority(context) == 0.5);
    nw_content_context_set_relative_priority(context, 0.75);
    nw_content_context_set_relative_priority(context, 2);
    CHECK(nw_content_context_get_relative_priority(context) == 0.75);
    nw_content_context_set_is_final(context, true);
    CHECK(nw_content_context_get_is_final(context));
    TEXT(nw_content_context_get_identifier(NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT), "Default Message");
    TEXT(nw_content_context_get_identifier(NW_CONNECTION_FINAL_MESSAGE_CONTEXT), "Final Message");
    TEXT(nw_content_context_get_identifier(NW_CONNECTION_DEFAULT_STREAM_CONTEXT), "Default Stream");
    CHECK(!nw_content_context_get_is_final(NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT) && nw_content_context_get_is_final(NW_CONNECTION_FINAL_MESSAGE_CONTEXT));
    CHECK(nw_content_context_get_is_final(NW_CONNECTION_DEFAULT_STREAM_CONTEXT));

    nw_protocol_metadata_t text = nw_ws_create_metadata(nw_ws_opcode_text), ip = nw_ip_create_metadata();
    nw_content_context_set_metadata_for_protocol(context, text);
    nw_content_context_set_metadata_for_protocol(context, ip);
    text = nw_ws_create_metadata(nw_ws_opcode_binary);
    nw_content_context_set_metadata_for_protocol(context, text);
    NSMutableArray *names = [NSMutableArray new];
    nw_content_context_foreach_protocol_metadata(context, ^(nw_protocol_definition_t definition, nw_protocol_metadata_t metadata) { [names addObject:definition.description]; });
    CHECK([names isEqual:(@[@"ip", @"WebSocket"])]);
    CHECK(nw_content_context_copy_protocol_metadata(context, nw_protocol_copy_ws_definition()) == text);
    CHECK(nw_content_context_copy_protocol_metadata(context, nw_protocol_copy_udp_definition()) == nil);
    CHECK(nw_ip_metadata_get_ecn_flag(ip) == 0 && nw_ip_metadata_get_receive_time(ip) == 0);
    nw_ip_metadata_set_ecn_flag(ip, nw_ip_ecn_flag_ce);
    CHECK(nw_ip_metadata_get_ecn_flag(ip) == nw_ip_ecn_flag_ce);
}

static void TestQUIC(void) {
    nw_protocol_options_t options = nw_quic_create_options();
    CHECK(nw_protocol_options_is_quic(options) && !nw_protocol_options_is_quic(nw_tcp_create_options()));
    CHECK(nw_quic_get_idle_timeout(options) == 30000 && nw_quic_get_max_udp_payload_size(options) == 65535);
    CHECK(nw_quic_get_initial_max_data(options) == UINT64_MAX && nw_quic_get_initial_max_streams_bidirectional(options) == UINT64_MAX);
    CHECK(!nw_quic_get_stream_is_unidirectional(options));
    nw_quic_set_idle_timeout(options, 5);
    nw_quic_set_initial_max_data(options, 9);
    CHECK(nw_quic_get_idle_timeout(options) == 5 && nw_quic_get_initial_max_data(options) == 9);
}

static int Count(nw_protocol_stack_t stack) {
    __block int count = 0;
    nw_protocol_stack_iterate_application_protocols(stack, ^(nw_protocol_options_t options) { count++; });
    return count;
}
static void TestParameters(void) {
    nw_parameters_t parameters = nw_parameters_create();
    nw_protocol_stack_t stack = nw_parameters_copy_default_protocol_stack(parameters);
    CHECK(stack == nw_parameters_copy_default_protocol_stack(parameters));
    CHECK(nw_protocol_stack_copy_transport_protocol(stack) == nil && nw_protocol_stack_copy_internet_protocol(stack) != nil && Count(stack) == 0);
    TEXT(parameters.description.UTF8String, "generic, attribution: developer");
    CHECK(!nw_parameters_get_include_peer_to_peer(parameters) && !nw_parameters_get_prohibit_expensive(parameters) && !nw_parameters_get_reuse_local_address(parameters));
    CHECK(nw_parameters_get_attribution(parameters) == nw_parameters_attribution_developer && nw_parameters_get_required_interface_type(parameters) == nw_interface_type_other);

    __block int calls = 0;
    nw_parameters_t secure = nw_parameters_create_secure_tcp(^(nw_protocol_options_t options) {
        calls += nw_protocol_definition_is_equal(nw_protocol_options_copy_definition(options), nw_protocol_copy_tls_definition());
        CHECK(nw_tls_copy_sec_protocol_options(options) == nw_tls_copy_sec_protocol_options(options));
    }, ^(nw_protocol_options_t options) {
        calls += nw_protocol_definition_is_equal(nw_protocol_options_copy_definition(options), nw_protocol_copy_tcp_definition());
        nw_tcp_options_set_no_delay(options, true);
    });
    CHECK(calls == 2 && Count(nw_parameters_copy_default_protocol_stack(secure)) == 1);
    TEXT(secure.description.UTF8String, "tcp, tls, attribution: developer");
    TEXT(TCP().description.UTF8String, "tcp, attribution: developer");
    TEXT(UDP().description.UTF8String, "udp, attribution: developer");
    CHECK(Count(nw_parameters_copy_default_protocol_stack(nw_parameters_create_secure_tcp(NW_PARAMETERS_DEFAULT_CONFIGURATION, NW_PARAMETERS_DEFAULT_CONFIGURATION))) == 1);
    CHECK(nw_parameters_create_secure_tcp(NW_PARAMETERS_DISABLE_PROTOCOL, NW_PARAMETERS_DISABLE_PROTOCOL) == nil);

    nw_parameters_prohibit_interface_type(parameters, nw_interface_type_cellular);
    nw_parameters_prohibit_interface_type(parameters, nw_interface_type_wifi);
    nw_parameters_prohibit_interface_type(parameters, nw_interface_type_cellular);
    NSCountedSet *types = [NSCountedSet new];
    nw_parameters_iterate_prohibited_interface_types(parameters, ^bool(nw_interface_type_t type) { [types addObject:@(type)]; return true; });
    CHECK([types isEqual:([NSCountedSet setWithObjects:@(nw_interface_type_wifi), @(nw_interface_type_cellular), nil])]);
    nw_parameters_set_multipath_service(parameters, nw_multipath_service_handover);
    nw_parameters_t copy = nw_parameters_copy(parameters);
    nw_parameters_set_multipath_service(parameters, nw_multipath_service_disabled);
    CHECK(nw_parameters_get_multipath_service(copy) == nw_multipath_service_handover);

    CHECK(nw_protocol_copy_tcp_definition() == nw_protocol_copy_tcp_definition());
    CHECK(!nw_protocol_definition_is_equal(nw_protocol_copy_tcp_definition(), nw_protocol_copy_udp_definition()));
    // A sender without an endpoint, or one without parameters, isn't one.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wnonnull"
    CHECK(nw_connection_create(nil, TCP()) == nil && nw_connection_create(nw_endpoint_create_host("a", "1"), nil) == nil);
#pragma clang diagnostic pop
}

static void TestPrivacy(void) {
    CHECK(NW_DEFAULT_PRIVACY_CONTEXT != nil);
    TEXT(nw_privacy_context_create("d").description.UTF8String, "<nw_context d (private)>");
    CHECK(nw_resolver_config_create_https(nw_endpoint_create_host("ex.com", "443")) == nil);
    CHECK(nw_resolver_config_create_https(nw_endpoint_create_url("https://ex.com/dns-query")) != nil);
    nw_proxy_config_t proxy = nw_proxy_config_create_socksv5(nw_endpoint_create_host("p", "1080"));
    TEXT(proxy.description.UTF8String, "socksv5 Proxy: p:1080");
    CHECK(!nw_proxy_config_get_failover_allowed(proxy));
    nw_proxy_config_add_match_domain(proxy, "b.com");
    nw_proxy_config_add_match_domain(proxy, "a.com");
    nw_proxy_config_add_match_domain(proxy, "b.com");
    NSMutableArray *domains = [NSMutableArray new];
    nw_proxy_config_enumerate_match_domains(proxy, ^(const char *domain) { [domains addObject:@(domain)]; });
    CHECK([domains isEqual:(@[@"b.com", @"a.com", @"b.com"])]);
    CHECK(nw_relay_hop_create(nil, nil, nil) == nil);
    NSURLSessionConfiguration *configuration = NSURLSessionConfiguration.ephemeralSessionConfiguration;
    CHECK([configuration.proxyConfigurations isEqual:@[]]);
    configuration.proxyConfigurations = @[proxy];
    CHECK(configuration.proxyConfigurations.count == 1);
}

static void TestServices(void) {
    nw_browse_descriptor_t search = nw_browse_descriptor_create_bonjour_service("_http._tcp", NULL);
    CHECK(nw_browse_descriptor_get_bonjour_service_domain(search) == NULL && !nw_browse_descriptor_get_include_txt_record(search));
    TEXT(search.description.UTF8String, "<nw_browse_descriptor bonjour _http._tcp.<NULL> (no txt)>");
    nw_advertise_descriptor_t advertisement = nw_advertise_descriptor_create_bonjour_service("n", "_x._tcp", NULL);
    TEXT(advertisement.description.UTF8String, "n._x._tcp.<NULL> txtLength:0");
    CHECK(!nw_advertise_descriptor_get_no_auto_rename(advertisement) && nw_advertise_descriptor_copy_txt_record_object(advertisement) == nil);
    nw_txt_record_t record = nw_txt_record_create_dictionary();
    nw_advertise_descriptor_set_txt_record_object(advertisement, record);
    CHECK(nw_advertise_descriptor_copy_txt_record_object(advertisement) == record);
    CHECK(nw_advertise_descriptor_get_application_service_name(advertisement) == NULL);
    nw_advertise_descriptor_t application = nw_advertise_descriptor_create_application_service("ap");
    TEXT(nw_advertise_descriptor_get_application_service_name(application), "ap");
    CHECK(nw_browse_result_get_changes(nil, nil) == nw_browse_result_change_identical);
}

static void TestGroups(void) {
    nw_endpoint_t first = nw_endpoint_create_host("224.0.0.251", "5353"), second = nw_endpoint_create_host("ff02::fb", "5");
    CHECK(nw_group_descriptor_create_multicast(nw_endpoint_create_host("1.2.3.4", "5")) == nil);
    CHECK(nw_group_descriptor_create_multicast(nw_endpoint_create_host("ex.com", "5")) == nil);
    nw_group_descriptor_t group = nw_group_descriptor_create_multicast(first);
    CHECK(!nw_group_descriptor_add_endpoint(group, nw_endpoint_create_host("1.2.3.4", "5")) && nw_group_descriptor_add_endpoint(group, second));
    __block int count = 0;
    nw_group_descriptor_enumerate_endpoints(group, ^bool(nw_endpoint_t endpoint) { count++; return true; });
    CHECK(count == 2 && !nw_multicast_group_descriptor_get_disable_unicast_traffic(group));
    nw_group_descriptor_t multiplex = nw_group_descriptor_create_multiplex(nw_endpoint_create_host("ex.com", "5"));
    TEXT(multiplex.description.UTF8String, "<multiplex [0 - ex.com:5]>");
    CHECK(!nw_group_descriptor_add_endpoint(multiplex, first));
    CHECK(nw_connection_group_create(group, TCP()) == nil && nw_connection_group_create(multiplex, UDP()) == nil);
    CHECK(nw_connection_group_create(group, UDP()) != nil);
}

// MARK: Listeners and paths

static void TestListeners(void) {
    CHECK(nw_listener_create_with_port("zork", TCP()) == nil && nw_listener_create_with_port("99999", TCP()) == nil);
    nw_listener_t made = nw_listener_create_with_port("5555", TCP());
    CHECK(nw_listener_get_port(made) == 0 && nw_listener_get_new_connection_limit(made) == NW_LISTENER_INFINITE_CONNECTION_LIMIT);

    // Without a handler, or with a port that is taken, or a key of launchd, it fails.
    Server *mute = [Server with:TCP()];
    nw_listener_set_new_connection_handler(mute.listener, nil);
    nw_listener_start(mute.listener);
    UNTIL(mute.state == nw_listener_state_failed);
    CHECK(mute.error == EINVAL);
    [mute stop];

    Server *server = [Server starting:TCP()];
    CHECK(nw_listener_get_port(server.listener) != 0);
    nw_parameters_t taken = TCP();
    nw_parameters_set_local_endpoint(taken, server.endpoint);
    nw_listener_t second = nw_listener_create(taken);
    __block int state = 0, error = 0;
    nw_listener_set_queue(second, queue);
    nw_listener_set_new_connection_handler(second, ^(nw_connection_t connection) {});
    nw_listener_set_state_changed_handler(second, ^(nw_listener_state_t now, nw_error_t reason) { if (now == nw_listener_state_failed) error = Code(reason); state = now; });
    nw_listener_start(second);
    UNTIL(state == nw_listener_state_failed);
    CHECK(error == EADDRINUSE);
    nw_listener_cancel(second);

    // The limit goes down with each connection, and the next waits until it is raised.
    nw_listener_set_new_connection_limit(server.listener, 1);
    Peer *one = Connect(server.endpoint, TCP());
    UNTIL(server.peers.count == 1 && one.state == nw_connection_state_ready);
    CHECK(nw_listener_get_new_connection_limit(server.listener) == 0);
    Peer *two = Connect(server.endpoint, TCP());
    UNTIL(two.state == nw_connection_state_ready);
    Settle();
    CHECK(server.peers.count == 1);
    nw_listener_set_new_connection_limit(server.listener, 5);
    UNTIL(server.peers.count == 2);
    Cancel(one);
    Cancel(two);
    [server stop];
}

static void TestPaths(void) {
    Server *server = [Server starting:TCP()];
    Peer *peer = Connect(server.endpoint, TCP());
    CHECK(nw_connection_copy_current_path(nw_connection_create(server.endpoint, TCP())) == nil);
    UNTIL(peer.state == nw_connection_state_ready);
    nw_path_t path = nw_connection_copy_current_path(peer.connection);
    CHECK(nw_path_get_status(path) == nw_path_status_satisfied && nw_path_uses_interface_type(path, nw_interface_type_loopback));
    CHECK(!nw_path_has_ipv4(path) && !nw_path_has_dns(path) && !nw_path_is_expensive(path));
    __block int count = 0;
    nw_path_enumerate_interfaces(path, ^bool(nw_interface_t interface) {
        TEXT(nw_interface_get_name(interface), "lo0");
        CHECK(nw_interface_get_type(interface) == nw_interface_type_loopback && nw_interface_get_index(interface) == 1);
        count++;
        return true;
    });
    CHECK(count == 1);
    nw_endpoint_t remote = nw_path_copy_effective_remote_endpoint(path);
    CHECK(remote && nw_endpoint_get_port(remote) == nw_listener_get_port(server.listener) && nw_path_copy_effective_local_endpoint(path));
    CHECK(nw_path_is_equal(path, path));
    Cancel(peer);
    [server stop];

    nw_path_monitor_t monitor = nw_path_monitor_create_with_type(nw_interface_type_loopback);
    __block int updates = 0, cancels = 0;
    nw_path_monitor_set_queue(monitor, queue);
    nw_path_monitor_set_update_handler(monitor, ^(nw_path_t now) { updates += nw_path_get_status(now) == nw_path_status_satisfied && nw_path_uses_interface_type(now, nw_interface_type_loopback); });
    nw_path_monitor_set_cancel_handler(monitor, ^{ cancels++; });
    nw_path_monitor_start(monitor);
    UNTIL(updates == 1);
    nw_path_monitor_cancel(monitor);
    UNTIL(cancels == 1);
}

// MARK: Streams and datagrams

static void TestStreams(void) {
    Server *server = [Server starting:TCP()];
    Peer *client = [Peer with:nw_connection_create(server.endpoint, TCP())];
    CHECK(nw_connection_get_maximum_datagram_size(client.connection) == 1500);
    Answer *early = Send(client, "early", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true);
    nw_connection_start(client.connection);
    SENT(early, 0);
    CHECK([client.states isEqual:(@[@(nw_connection_state_preparing), @(nw_connection_state_ready)])]);
    UNTIL(client.viable == 1 && client.paths >= 1);
    Peer *peer = server.peer;
    Answer *answer = Receive(peer, 1, 100);
    RECEIVED(answer, @"early", @"socket", true, false, 0);
    CHECK(nw_content_context_copy_protocol_metadata(answer.context, nw_protocol_copy_tcp_definition()) != nil);
    CHECK(nw_connection_copy_protocol_metadata(client.connection, nw_protocol_copy_tcp_definition()) != nil);
    CHECK(nw_connection_copy_protocol_metadata(client.connection, nw_protocol_copy_udp_definition()) == nil);

    // A receive waits for its least number of bytes, and leaves what is more than its greatest.
    answer = Receive(peer, 4, 5);
    Send(client, "ab", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true);
    Settle();
    CHECK(!answer.isThere);
    Send(client, "cdef", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true);
    RECEIVED(answer, @"abcde", @"socket", true, false, 0);
    RECEIVED(Receive(peer, 1, 9), @"f", @"socket", true, false, 0);
    RECEIVED(Receive(peer, 5, 4), nil, nil, false, false, EINVAL);

    // A whole message of a stream is all of it.
    answer = ReceiveMessage(peer);
    Send(client, "to ", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true);
    SENT(Send(client, "the end", NW_CONNECTION_FINAL_MESSAGE_CONTEXT, true), 0);
    RECEIVED(answer, @"to the end", @"socket", true, true, 0);
    RECEIVED(Receive(peer, 1, 9), nil, nil, false, false, ENODATA);

    // The other direction goes on.
    Answer *first = Receive(client, 1, 9);
    SENT(Send(peer, "back", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true), 0);
    RECEIVED(first, @"back", @"socket", true, false, 0);
    __block int isEmpty = 0, calls = 0;
    nw_data_transfer_report_t report = nw_connection_create_new_data_transfer_report(client.connection);
    CHECK(nw_data_transfer_report_get_state(report) == nw_data_transfer_report_state_collecting);
    first = Receive(client, 1, 9);
    Send(peer, "count", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true);
    RECEIVED(first, @"count", @"socket", true, false, 0);
    nw_data_transfer_report_collect(report, queue, ^(nw_data_transfer_report_t collected) {
        CHECK(nw_data_transfer_report_get_state(collected) == nw_data_transfer_report_state_collected && nw_data_transfer_report_get_path_count(collected) == 1);
        CHECK(nw_data_transfer_report_get_received_application_byte_count(collected, 0) == 5 && nw_data_transfer_report_get_sent_application_byte_count(collected, NW_ALL_PATHS) == 0);
        calls++;
    });
    nw_connection_access_establishment_report(client.connection, queue, ^(nw_establishment_report_t established) {
        CHECK(established && nw_establishment_report_get_previous_attempt_count(established) == 0 && !nw_establishment_report_get_used_proxy(established));
        nw_establishment_report_enumerate_protocols(established, ^bool(nw_protocol_definition_t definition, uint64_t handshake, uint64_t roundTrip) {
            TEXT(definition.description.UTF8String, "tcp");
            return true;
        });
        calls++;
    });
    nw_connection_access_establishment_report(nw_connection_create(server.endpoint, TCP()), queue, ^(nw_establishment_report_t established) { isEmpty = !established; });
    UNTIL(isEmpty && calls == 2);

    // Of two that wait for something, the first hears of the end.
    Cancel(client);
    client = Connect(server.endpoint, TCP());
    UNTIL(client.state == nw_connection_state_ready);
    first = Receive(client, 1, 9);
    Answer *second = Receive(client, 1, 9);
    Settle();
    Cancel(client);
    RECEIVED(first, nil, @"Final Message", true, true, 0);
    RECEIVED(second, nil, nil, false, false, ECANCELED);
    SENT(Send(client, "late", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true), ECANCELED);

    // Nothing follows the last content.
    client = Connect(server.endpoint, TCP());
    SENT(Send(client, "end", NW_CONNECTION_FINAL_MESSAGE_CONTEXT, true), 0);
    SENT(Send(client, "more", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true), EPIPE);
    Cancel(client);
    [server stop];
}

static void TestFailures(void) {
    // Nobody listens at a port that was just given back.
    Server *server = [Server starting:TCP()];
    nw_endpoint_t endpoint = server.endpoint;
    [server stop];
    Peer *client = Connect(endpoint, TCP());
    UNTIL(client.state == nw_connection_state_waiting && client.lastError == ECONNREFUSED);
    nw_connection_restart(client.connection);
    UNTIL(client.states.count == 4);
    CHECK([client.states isEqual:(@[@(nw_connection_state_preparing), @(nw_connection_state_waiting), @(nw_connection_state_preparing), @(nw_connection_state_waiting)])]);
    Answer *answer = Receive(client, 1, 1), *sent = Send(client, "a", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true);
    Cancel(client);
    CHECK(client.lastError == ECONNREFUSED);
    RECEIVED(answer, nil, nil, false, false, ECANCELED);
    SENT(sent, ECANCELED);

    // A connection that the other side breaks off.
    server = [Server starting:TCP()];
    client = Connect(server.endpoint, TCP());
    UNTIL(client.state == nw_connection_state_ready);
    Peer *peer = server.peer;
    answer = Receive(peer, 1, 9);
    nw_connection_force_cancel(client.connection);
    RECEIVED(answer, nil, @"Final Message", true, true, ECONNRESET);
    UNTIL(peer.state == nw_connection_state_failed && peer.lastError == ECONNRESET);
    SENT(Send(peer, "a", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true), ENOTCONN);
    [server stop];
}

static void TestDatagrams(void) {
    Server *server = [Server starting:UDP()];
    Peer *client = Connect(server.endpoint, UDP());
    UNTIL(client.state == nw_connection_state_ready);
    CHECK(nw_connection_get_maximum_datagram_size(client.connection) == 16356);
    SENT(Send(client, "early", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true), 0);
    Peer *peer = server.peer;
    // Parts of a datagram.
    Answer *answer = Receive(peer, 1, 3);
    RECEIVED(answer, @"ear", @"socket", false, false, 0);
    CHECK(nw_content_context_copy_protocol_metadata(answer.context, nw_protocol_copy_udp_definition()) != nil);
    RECEIVED(Receive(peer, 1, 3), @"ly", @"socket", false, true, 0);
    Send(client, "one", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true);
    SENT(Send(client, "two", NW_CONNECTION_FINAL_MESSAGE_CONTEXT, true), 0);
    RECEIVED(ReceiveMessage(peer), @"one", @"socket", false, true, 0);
    RECEIVED(ReceiveMessage(peer), @"two", @"socket", false, true, 0);
    // The last one isn't, and half of one isn't sent.
    SENT(Send(client, "three", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true), 0);
    RECEIVED(ReceiveMessage(peer), @"three", @"socket", false, true, 0);
    SENT(Send(client, "half", NW_CONNECTION_DEFAULT_STREAM_CONTEXT, false), ENOTSUP);
    SENT(Send(client, "four", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true), 0);
    RECEIVED(ReceiveMessage(peer), @"four", @"socket", false, true, 0);
    SENT(Send(peer, "back", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true), 0);
    RECEIVED(ReceiveMessage(client), @"back", @"socket", false, true, 0);
    CHECK(server.peers.count == 1);
    nw_endpoint_t endpoint = server.endpoint;
    Cancel(client);
    [server stop];

    // Nobody there: the connection stays.
    client = Connect(endpoint, UDP());
    UNTIL(client.state == nw_connection_state_ready);
    SENT(Send(client, "a", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true), 0);
    Settle();
    CHECK(client.state == nw_connection_state_ready);
    Cancel(client);
}

// MARK: WebSocket

static nw_content_context_t Message(nw_ws_opcode_t opcode) {
    nw_content_context_t context = nw_content_context_create("message");
    nw_content_context_set_metadata_for_protocol(context, nw_ws_create_metadata(opcode));
    return context;
}
static int Opcode(Answer *answer) {
    nw_protocol_metadata_t metadata = answer.context ? nw_content_context_copy_protocol_metadata(answer.context, nw_protocol_copy_ws_definition()) : nil;
    return metadata ? nw_ws_metadata_get_opcode(metadata) : -2;
}

static void TestWebSocket(void) {
    nw_ws_response_t response = nw_ws_response_create(nw_ws_response_status_accept, "b");
    TEXT(nw_ws_response_get_selected_subprotocol(response), "b");
    nw_ws_response_add_additional_header(response, "X-A", "1");
    CHECK(nw_ws_response_get_status(nil) == nw_ws_response_status_invalid);

    nw_protocol_options_t options = nw_ws_create_options(nw_ws_version_13);
    nw_ws_options_set_auto_reply_ping(options, true);
    NSMutableArray *offered = [NSMutableArray new];
    __block bool rejects = false;
    nw_ws_options_set_client_request_handler(options, queue, ^nw_ws_response_t(nw_ws_request_t request) {
        nw_ws_request_enumerate_subprotocols(request, ^bool(const char *name) { [offered addObject:@(name)]; return true; });
        nw_ws_request_enumerate_additional_headers(request, ^bool(const char *name, const char *value) {
            if (!strcmp(name, "X-Mine")) [offered addObject:@(value)];
            return true;
        });
        return rejects ? nw_ws_response_create(nw_ws_response_status_reject, NULL) : response;
    });
    Server *server = [Server starting:With(options)];
    nw_endpoint_t url = nw_endpoint_create_url([NSString stringWithFormat:@"ws://127.0.0.1:%@/", server.port].UTF8String);
    nw_protocol_options_t mine = nw_ws_create_options(nw_ws_version_13);
    nw_ws_options_add_subprotocol(mine, "a");
    nw_ws_options_add_subprotocol(mine, "b");
    nw_ws_options_add_additional_header(mine, "X-Mine", "yes");

    Peer *client = Connect(url, With(mine));
    UNTIL(client.state == nw_connection_state_ready);
    CHECK([offered isEqual:(@[@"a", @"b", @"yes"])]);
    nw_protocol_metadata_t metadata = nw_connection_copy_protocol_metadata(client.connection, nw_protocol_copy_ws_definition());
    nw_ws_response_t said = nw_ws_metadata_copy_server_response(metadata);
    TEXT(nw_ws_response_get_selected_subprotocol(said), "b");
    Peer *peer = server.peer;

    SENT(Send(client, "text", Message(nw_ws_opcode_text), true), 0);
    Answer *answer = ReceiveMessage(peer);
    RECEIVED(answer, @"text", @"WebSocket", false, true, 0);
    CHECK(Opcode(answer) == nw_ws_opcode_text);
    // One message in two parts.
    nw_content_context_t parts = Message(nw_ws_opcode_binary);
    Send(client, "a", parts, false);
    Send(client, "b", parts, true);
    answer = ReceiveMessage(peer);
    RECEIVED(answer, @"ab", @"WebSocket", false, true, 0);
    CHECK(Opcode(answer) == nw_ws_opcode_binary);
    SENT(Send(peer, "back", Message(nw_ws_opcode_text), true), 0);
    RECEIVED(ReceiveMessage(client), @"back", @"WebSocket", false, true, 0);

    // A ping is answered, and both sides see what came.
    nw_content_context_t context = nw_content_context_create("ping");
    nw_protocol_metadata_t ping = nw_ws_create_metadata(nw_ws_opcode_ping);
    __block int pongs = 0;
    nw_ws_metadata_set_pong_handler(ping, queue, ^(nw_error_t error) { pongs += !error; });
    nw_content_context_set_metadata_for_protocol(context, ping);
    SENT(Send(client, "p", context, true), 0);
    UNTIL(pongs == 1);
    answer = ReceiveMessage(peer);
    RECEIVED(answer, @"p", @"WebSocket", false, true, 0);
    CHECK(Opcode(answer) == nw_ws_opcode_ping);
    answer = ReceiveMessage(client);
    RECEIVED(answer, @"p", @"WebSocket", false, true, 0);
    CHECK(Opcode(answer) == nw_ws_opcode_pong);

    // Closing.
    context = nw_content_context_create("close");
    nw_protocol_metadata_t closing = nw_ws_create_metadata(nw_ws_opcode_close);
    CHECK(nw_ws_metadata_get_close_code(closing) == nw_ws_close_code_no_status_received);
    nw_ws_metadata_set_close_code(closing, nw_ws_close_code_going_away);
    nw_content_context_set_metadata_for_protocol(context, closing);
    SENT(Send(client, "bye", context, true), 0);
    answer = ReceiveMessage(peer);
    // The end of the connection can come with it, as an error.
    UNTIL(answer.isThere);
    CHECK([answer.text isEqual:@"bye"] && answer.isComplete);
    CHECK(Opcode(answer) == nw_ws_opcode_close);
    CHECK(nw_ws_metadata_get_close_code(nw_content_context_copy_protocol_metadata(answer.context, nw_protocol_copy_ws_definition())) == nw_ws_close_code_going_away);
    UNTIL(peer.state == nw_connection_state_failed && peer.lastError == ENOTCONN);
    UNTIL(client.state == nw_connection_state_failed && client.lastError == ENOTCONN);
    Cancel(client);

    // A message has to say what it is.
    client = Connect(url, With(mine));
    UNTIL(client.state == nw_connection_state_ready);
    SENT(Send(client, "x", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true), EIO);
    UNTIL(client.state == nw_connection_state_failed && client.lastError == EIO);
    Cancel(client);

    dispatch_sync(queue, ^{ rejects = true; });
    client = Connect(url, With(mine));
    UNTIL(client.state == nw_connection_state_waiting && client.lastError == ECONNABORTED);
    Cancel(client);
    [server stop];
}

// MARK: Framers

/// A protocol whose messages have their length, a digit, before them. '!' in its place is a failure.
static nw_protocol_definition_t Lengths(NSMutableArray<NSString *> *events) {
    return nw_framer_create_definition("lengths", NW_FRAMER_CREATE_FLAGS_DEFAULT, ^nw_framer_start_result_t(nw_framer_t framer) {
        CHECK(nw_framer_copy_remote_endpoint(framer) && nw_framer_copy_local_endpoint(framer) && nw_framer_copy_parameters(framer));
        CHECK([nw_framer_options_copy_object_value(nw_framer_copy_options(framer), "option") isEqual:@"value"]);
        nw_framer_set_input_handler(framer, ^size_t(nw_framer_t framer) {
            for (;;) {
                __block int length = -1;
                if (!nw_framer_parse_input(framer, 1, 1, NULL, ^size_t(uint8_t *bytes, size_t count, bool isComplete) {
                    if (count) length = bytes[0];
                    return count;
                })) return 1;
                if (length == '!') { nw_framer_mark_failed_with_error(framer, 77); return 0; }
                nw_framer_message_t message = nw_framer_message_create(framer);
                nw_framer_message_set_object_value(message, "length", @(length - '0'));
                if (!nw_framer_deliver_input_no_copy(framer, length - '0', message, true)) return 0;
            }
        });
        nw_framer_set_output_handler(framer, ^(nw_framer_t framer, nw_framer_message_t message, size_t length, bool isComplete) {
            uint8_t digit = '0' + length;
            nw_framer_write_output(framer, &digit, 1);
            CHECK(nw_framer_write_output_no_copy(framer, length));
            id mark = nw_framer_message_copy_object_value(message, "mark");
            if (mark) [events addObject:mark];
        });
        nw_framer_set_wakeup_handler(framer, ^(nw_framer_t framer) { [events addObject:@"wakeup"]; });
        nw_framer_schedule_wakeup(framer, 10);
        nw_framer_set_stop_handler(framer, ^bool(nw_framer_t framer) { [events addObject:@"stop"]; return true; });
        nw_framer_set_cleanup_handler(framer, ^(nw_framer_t framer) { [events addObject:@"cleanup"]; });
        return nw_framer_start_result_ready;
    });
}
static nw_parameters_t Framed(nw_protocol_definition_t definition) {
    nw_protocol_options_t options = nw_framer_create_options(definition);
    nw_framer_options_set_object_value(options, "option", @"value");
    return With(options);
}

static void TestFramers(void) {
    NSMutableArray<NSString *> *events = [NSMutableArray new], *others = [NSMutableArray new];
    nw_protocol_definition_t definition = Lengths(events), other = Lengths(others);
    TEXT(definition.description.UTF8String, "lengths");
    CHECK(!nw_protocol_definition_is_equal(definition, other));
    nw_framer_message_t message = nw_framer_protocol_create_message(definition);
    CHECK(nw_protocol_metadata_is_framer_message(message));
    __block int disposed = 0;
    static int value = 5;
    nw_framer_message_set_value(message, "v", &value, ^(void *old) { disposed += *(int *)old; });
    CHECK(nw_framer_message_access_value(message, "v", ^bool(const void *now) { return now == &value; }));
    CHECK(!nw_framer_message_access_value(message, "none", ^bool(const void *now) { return now != NULL; }));
    nw_framer_message_set_value(message, "v", NULL, NULL);
    CHECK(disposed == 5);

    Server *server = [Server starting:Framed(other)];
    Peer *client = Connect(server.endpoint, Framed(definition));
    UNTIL(client.state == nw_connection_state_ready && [events containsObject:@"wakeup"]);
    Peer *peer = server.peer;
    nw_framer_message_set_object_value(message, "mark", @"seen");
    nw_content_context_t context = nw_content_context_create("mine");
    nw_content_context_set_metadata_for_protocol(context, message);
    SENT(Send(client, "hello", context, true), 0);
    UNTIL([events containsObject:@"seen"]);
    Answer *answer = ReceiveMessage(peer);
    RECEIVED(answer, @"hello", @"lengths", false, true, 0);
    nw_protocol_metadata_t came = nw_content_context_copy_protocol_metadata(answer.context, other);
    CHECK([nw_framer_message_copy_object_value(came, "length") isEqual:@5]);
    Send(client, "wxyz", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true);
    RECEIVED(Receive(peer, 1, 3), @"wxy", @"lengths", false, false, 0);
    RECEIVED(Receive(peer, 1, 3), @"z", @"lengths", false, true, 0);
    CHECK(nw_connection_copy_protocol_metadata(client.connection, definition) == nil);
    Cancel(client);
    UNTIL([events.lastObject isEqual:@"cleanup"] && [events[events.count - 2] isEqual:@"stop"]);

    // What the program calls a failure is one of the connection.
    client = Connect(server.endpoint, TCP());
    UNTIL(client.state == nw_connection_state_ready && server.peers.count == 2);
    peer = server.peer;
    answer = ReceiveMessage(peer);
    Send(client, "!", NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true);
    RECEIVED(answer, nil, @"Final Message", true, true, 77);
    UNTIL(peer.state == nw_connection_state_failed && peer.lastError == 77);
    Cancel(client);
    [server stop];
}

int main(void) {
    @autoreleasepool {
        setvbuf(stdout, NULL, _IOLBF, 0);
        queue = dispatch_queue_create("tests", DISPATCH_QUEUE_SERIAL);
        TestEndpoints();
        TestRecords();
        TestContexts();
        TestQUIC();
        TestParameters();
        TestPrivacy();
        TestServices();
        TestGroups();
        TestListeners();
        TestPaths();
        TestStreams();
        TestFailures();
        TestDatagrams();
        TestWebSocket();
        TestFramers();
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
