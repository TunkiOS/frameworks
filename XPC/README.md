# XPC

The Swift overlay of the `XPC` module: the object constants (`XPC_TYPE_*`,
the booleans, the connection errors and keys), `XPCDictionary` and
`XPCArray` with their typed subscripts, `XPCLiteralValue`, `XPCEndpoint`,
`XPCSession`, `XPCListener` with its incoming session requests,
`XPCPeerRequirement`, `XPCReceivedMessage`, `XPCRichError`, and the Swift
forms of the session and listener C functions. Its declarations are the
module's public API and binary interface, which programs built against the
SDK link to; the code behind them is this project's own. It covers what the
Swift 5.0 overlay Xcode ships as a file has and the newer API beside it.

It is compiled as the module `XPC` over the SDK's headers, with the
`Lifetimes` feature (`swiftc-flags`) for the `RawSpan` subscripts:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh XPC <output directory>

which writes `libswiftXPC.dylib`, installed as
`/usr/lib/swift/libswiftXPC.dylib`. It builds for macOS (x86_64, arm64), iOS
(arm64) and the x86_64 iOS simulator.

How it works:

- Dictionaries, arrays and the values in them are the C library's
  objects, read and made with its functions.
- A Codable message is a dictionary holding the value's encoding under
  the key `contents`: keyed containers encode as dictionaries, unkeyed
  ones as arrays, single values as XPC's scalars, and `XPCDictionary`,
  `XPCArray` and `XPCEndpoint` as their own objects. Sending and receiving
  sides here agree; the encoding of such messages by the system's library
  is private.
- The session, listener, peer requirement and reply functions are looked
  up when first used. Where the process lacks them, making a session or
  listener throws an `XPCRichError` and the rest does nothing; an
  anonymous listener is one no peer reaches.
- `XPCSession(endpoint:)`, the anonymous `XPCListener` and its `endpoint`
  call `xpc_session_create_xpc_endpoint`, `xpc_listener_create_anonymous`
  and `xpc_listener_create_endpoint`, which the library exports without
  headers; their arguments are taken to follow their public siblings'.
- `XPCReceivedMessage.isSync` is false: the C library tells only its own
  callers whether a sender waits.

`Scripts/check-overlay.sh` compares its symbols with the Swift 5.0 overlay
and the SDK's `libswiftXPC.tbd`. What it still lacks:

- the initializing entry points (`fc`) of `XPCSession`'s and
  `XPCListener`'s convenience initializers, which only a subclass's
  initializer calls; Swift doesn't make them, and the classes can't be
  subclassed outside the module. The allocating ones programs call are
  there;
- what the library exports without a public declaration: the Codable
  machinery behind its messages (`XPCCodableObject`,
  `XPCCodableObjectRepresentable`, `XPCEncodedContents`,
  `TopLevelGraphEncodingNode`, `encodeToEncodingContainer`,
  `decodeFromEncodingContainer`, `encodeAsXPCObject`,
  `OS_xpc_object.decode(as:withUserInfo:)`, `CodingUserInfoKey.xpcCodable`,
  the `testEncodeDecodePipeline` functions, `Array.byteDescription`),
  `XPCSession`'s connection and audit-token members (`init(fromConnection:…)`,
  `extractConnection()`, `auditToken`, `rejectPeer(reason:)`,
  `setTargetUserSession(userIdentifier:)`, `send(_:userInfo:replyHandler:)`),
  `XPCListener`'s `setIncomingSessionHandler(_:)` and its requests'
  `_accept(_:)`, `withUnsafeAuditToken(_:)` and `satisfies(requirement:)`,
  `XPCReceivedMessage`'s `init(dictionary:)`, `detachHandoff()`,
  `reply(_:userInfo:)` and `decode(as:userInfo:)`,
  `XPCPeerRequirement.fromLWCRData(_:)` and `audit_token_t.satisfies(requirement:)`.

Other members exported without a declaration whose types say what they do
are here: the `[UInt8]` subscripts, `xpc_uuid_get_uuid` and
`xpc_uuid_create_with_uuid`, `XPCDictionary`'s `contains(key:)`,
`createReply()`, `sendReply()`, `encode(_:forKey:)`, `decode(as:forKey:)`
and `auditToken`, the less-used `XPC_TYPE_*` constants, `XPCListener`'s
`targetQueue` and `setPeerRequirement(_:)`, and `audit_token_t`'s fields.
