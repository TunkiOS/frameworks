# CFNetwork

The C interface of CFNetwork, and the Objective-C classes that load URLs. Programs see those classes as Foundation's, but the library that
has them is this one: `NSURLSession`, `NSURLConnection`, `NSURLRequest`, `NSURLCache`, `NSHTTPCookie` and the rest.

## Layout

- `include/CFNetwork`: 12 headers with the C declarations the SDK fixes. The classes are declared by the SDK's Foundation.
- `Private/Sources/CFNetworkPrivate`: dates, header fields, cookies, passwords and digests, reading and writing HTTP messages, what may be
  cached, WebSocket frames, and the TXT records and search results of Bonjour; for the C interface, messages, what a server asks a
  password for, lines of FTP listings, and which proxy a URL goes through. It builds on Linux.
- `Sources`: the classes. `Load.m` carries one request through redirects, passwords, the cache and the protocol classes; `HTTP.m` and
  `Protocols.m` do the loading; `Transport.m` has the connections, which are Network's. `Bonjour.m` has the services and browsers, over
  the system's `<dns_sd.h>`, and `Hosts.m` has `NSHost`.
- The C interface is in `Messages.swift` (messages and passwords), `HTTPStream.m`, `HostLookup.m` (hosts and diagnostics),
  `NetServices.m`, `Proxies.m` with `ProxyRoutes.swift`, and `FTPListing.swift`.
- `Sources/PlaceholderClasses.m`: what isn't written yet. It stops the program when it is called.

## Behavior

- HTTP/1.1 with and without TLS, `file:`, `data:` and `about:` URLs, and the protocol classes of the program.
- Data, upload, download, WebSocket and stream tasks, with metrics, progress, resumed downloads, and handlers or delegates.
- Basic and digest passwords, and trust in servers, with challenges; cookies and a cache in memory or on disk.
- Bonjour services that are published, found, resolved and monitored, that accept connections, and that give streams.
- The C interface: HTTP messages, basic and digest passwords, streams that send a request and read its response, hosts, Bonjour services
  with browsers and monitors, FTP listings, and proxies by settings or by a script, which JavaScriptCore runs.
- The HTTP streams are subclasses of `NSInputStream`, which Core Foundation's functions for streams call.
- What isn't documented and is done the same way has a `QUIRK:` comment, with the test that pins it.

## Not implemented

- The FTP streams: opening one fails with `EPROTONOSUPPORT`.
- NTLM, Kerberos and Negotiate passwords.
- The assistant for network problems: `CFNetDiagnosticDiagnoseProblemInteractively` fails.
- `NSURLDownload`, which is a placeholder.
- HTTP/2 and HTTP/3, loading through proxies, and compressed WebSocket messages. The properties of a stream that name a proxy or keep a
  connection open are stored, and nothing more.
- Transfers that go on when the program ends: a background session is one like the others, in the process.
- App Transport Security: plain HTTP is always allowed.
- Credentials in the keychain. A permanent credential lasts as long as the process.
- A list of public suffixes. The last two names of a host are its site, and a cookie is refused only for a whole top-level domain.
- Resumed uploads, and turning a data task into a stream task, which cancels it.
- TLS on a stream that has been read or written. `stopSecureConnection` does nothing.
- Classes that no public header declares.

## Differences

- The files of the cache and of the cookies have a format of their own, so they aren't shared with the system's library.
- The program may get a body in more and smaller pieces, and a compressed body's length isn't known in advance.
- A reply that ends early is given to the delegate up to there, before the error; the system's gives the error alone when it is short.

- A service that can't be resolved always tells `netService:didNotResolve:`. When the daemon fails later on, the system's tells
  `netService:didNotPublish:`.
- The streams of a service that wasn't resolved look for it at once, not when they are opened, and end without an error if it isn't found.
- An HTTP message's fields are written in another order. A head that is appended line by line is read whole; the system's loses the
  first lines.
- `CFHTTPMessageIsHeaderComplete` is false for a message that was made and not read. The system's answer changes once it was asked for a
  field.
- Digest passwords with SHA-256 work, and `qop` is written without quotation marks, as RFC 7616 has it.
- A proxy script may name an IPv6 address in brackets.
- `localizedName` of the current host is the first part of its name, not the name in System Settings.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CFNetwork
swift test --filter CFNetworkPrivateTests
Scripts/check-scaffold.py CFNetwork
```

`Tests/main.m` has a small server of its own and needs no network. `Tests/MockSystem.m` takes the place of the Bonjour daemon, so nothing
is published, and nobody is asked. The program passes on the system's classes too: build `MockSystem.m` as a library, and link it and
Foundation with `clang -fobjc-arc`. The streams of an unresolved service are tested on this framework only: the system's don't use
`<dns_sd.h>`.
