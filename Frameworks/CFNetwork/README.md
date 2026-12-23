# CFNetwork

The C interface of CFNetwork, and the Objective-C classes that load URLs. Programs see those classes as Foundation's, but the library that
has them is this one: `NSURLSession`, `NSURLConnection`, `NSURLRequest`, `NSURLCache`, `NSHTTPCookie` and the rest.

## Layout

- `include/CFNetwork`: 12 headers with the C declarations the SDK fixes. The classes are declared by the SDK's Foundation.
- `Private/Sources/CFNetworkPrivate`: dates, header fields, cookies, passwords and digests, reading and writing HTTP messages, what may be
  cached, and WebSocket frames. It builds on Linux.
- `Sources`: the classes. `Load.m` carries one request through redirects, passwords, the cache and the protocol classes; `HTTP.m` and
  `Protocols.m` do the loading; `Transport.m` has the connections, which are Network's.
- `Sources/Placeholders.m`, `Sources/PlaceholderClasses.m`: what isn't written yet. It stops the program when it is called.

## Behavior

- HTTP/1.1 with and without TLS, `file:`, `data:` and `about:` URLs, and the protocol classes of the program.
- Data, upload, download, WebSocket and stream tasks, with metrics, progress, resumed downloads, and handlers or delegates.
- Basic and digest passwords, and trust in servers, with challenges; cookies and a cache in memory or on disk.
- What isn't documented and is done the same way has a `QUIRK:` comment, with the test that pins it.

## Not implemented

- The C API: its 97 functions are placeholders. Its 132 constants have their values.
- `NSHost`, `NSNetService`, `NSNetServiceBrowser` and `NSURLDownload`, which are placeholders.
- HTTP/2 and HTTP/3, FTP, proxies, and compressed WebSocket messages.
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

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CFNetwork
swift test --filter CFNetworkPrivateTests
Scripts/check-scaffold.py CFNetwork
```

`Tests/main.m` has a small server of its own and needs no network. It passes on the system's classes too: build it with
`clang -fobjc-arc -framework Foundation`.
