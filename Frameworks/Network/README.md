# Network

An implementation of [Network](https://developer.apple.com/documentation/network): connections and listeners with their protocols, and
what is known of the network. It exports the public C interface of the system's library for 64-bit macOS, and is built for Mac Catalyst
and iOS too.

## What works

- **Connections** over TCP and UDP, to addresses, names and URLs: their states, messages and streams, sending in order, paths, and reports
  on how they were made and what went over them.
- **Listeners** for both, with a limit of new connections.
- **WebSocket** (RFC 6455) for clients and servers.
- **Framers**: protocols of the program's own.
- **Multicast groups**, and connections with one of their members.
- **Path monitors**, which follow the kernel's news of interfaces and routes.
- **Objects**: endpoints, TXT records, contexts, metadata, parameters, and the options of all protocols.

The rules are in the module `NetworkPrivate`, which needs no Apple framework: which receive gets which bytes, the order of sending, the
frames and the handshake of WebSocket, TXT records, URLs, and the layouts of the routing table and of Ethernet frames. The sources here
use the kernel's sockets, and give the rules the C interface.

## What is different

- **QUIC**, DTLS and protocols over IP itself have their options, but a connection with them waits with the error `EPROTONOSUPPORT`, and
  a listener fails. There are no groups of QUIC streams.
- **TLS** is that of Security's Secure Transport functions. The server has to have a certificate for the name in the endpoint. What a
  program sets in `sec_protocol_options_t` isn't used, as no public function of Security reads it: neither blocks that check a
  certificate, nor identities. So a listener can't have TLS. Over this repository's Security, whose `SSLHandshake` isn't written, no
  connection with TLS gets ready.
- **Bonjour** isn't there. A browser is ready and finds nothing, what a listener advertises is kept and not told anyone, and a connection
  to a service waits with an error of DNS.
- **Multicast groups** have only been tried on the loopback interface.
- **Proxies**, relays, resolvers and privacy contexts are kept, and not used.
- Of the parameters, the attribution, Multipath TCP, fast open, DNSSEC, direct links and the rules for old answers of DNS are kept only,
  as are the priority and the expiration of a context.
- A connection that waits only tries again when the program says so (`nw_connection_restart`), and it doesn't hear of better paths.
- The quality of a link isn't measured: every way to the network counts as good. The kind of a radio isn't known.
- `nw_framer_prepend_application_protocol` always says no.
- **Ethernet channels** use the kernel's packet filter, which needs privileges. They haven't been tried.
- `nw_listener_create_with_launchd_key` makes a listener that fails, as launchd isn't asked for sockets.

## What the headers leave out

- The macros that declare the objects and constants: `NW_OBJECT_DECL`, `NW_ENUM`, `NW_CONTENT_CONTEXT_TYPE_DECL` and the like.
- Exports that no public header declares, and any Swift interface.

## Tests

`Tests/main.m` is a program that holds for the system's framework too. Its connections stay on the loopback interface. The tests of
`NetworkPrivate` run with the package.

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh Network
swift test --filter NetworkPrivateTests
Scripts/check-scaffold.py Network
```
