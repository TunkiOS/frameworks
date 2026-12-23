import AuthenticationServices

// The expected values were recorded from Apple's AuthenticationServices on macOS 27.0.

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
let isApples = Bundle(for: ASCredentialServiceIdentifier.self).bundlePath.hasPrefix("/System/")

/// The keys an archive has for an object, without those only Apple's has, and what is read back from it.
func archive<T: NSObject & NSSecureCoding>(_ object: T) throws -> (keys: Set<String>, copy: T) {
    let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    let objects = (try PropertyListSerialization.propertyList(from: data, format: nil) as! [String: Any])["$objects"] as! [Any]
    let keys = Set((objects[1] as! [String: Any]).keys).subtracting(["$class", "credentialIdentityStoreIdentifier"])
    return (keys, try NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data)!)
}

let service = ASCredentialServiceIdentifier(identifier: "example.com", type: .URL)
let bytes = Data([1]), others = Data([2])

func testServices() throws {
    check(service.identifier == "example.com" && service.type == .URL, "service")
    check((service.copy() as! NSObject).isEqual(service), "copy")
    check(service.isEqual(ASCredentialServiceIdentifier(identifier: "example.com", type: .URL)), "equal")
    check(!service.isEqual(ASCredentialServiceIdentifier(identifier: "example.com", type: .domain)), "the type counts")
    check(service.description.hasSuffix("; type=url; identifier=example.com; displayName=example.com>"), "description")
    let (keys, copy) = try archive(service)
    check(keys == ["ASCredentialServiceIdentifierValue", "ASCredentialServiceIdentifierType", "ASCredentialServiceIdentifierDisplayName"], "keys")
    check(copy.isEqual(service), "archive")
    if #available(macOS 26.2, *) {
        let named = ASCredentialServiceIdentifier(identifier: "a", type: .app, displayName: "App")
        check(named.displayName == "App" && named.isEqual(ASCredentialServiceIdentifier(identifier: "a", type: .app)), "display name")
    }
}

func testPasswords() throws {
    let identity = ASPasswordCredentialIdentity(serviceIdentifier: service, user: "me", recordIdentifier: "7")
    identity.rank = 4
    check(identity.serviceIdentifier === service && identity.user == "me" && identity.recordIdentifier == "7", "identity")
    let copy = identity.copy() as! ASPasswordCredentialIdentity
    check(copy !== identity && copy.isEqual(identity) && copy.rank == 4 && copy.hash == identity.hash, "copy")
    copy.rank = 5
    check(!copy.isEqual(identity), "the rank counts")
    let (keys, read) = try archive(identity)
    check(keys == ["serviceIdentifier", "user", "recordIdentifier", "rank"] && read.isEqual(identity), "archive")
    let bare = ASPasswordCredentialIdentity(serviceIdentifier: service, user: "me", recordIdentifier: nil)
    check(try archive(bare).copy.recordIdentifier == nil, "no record")

    let credential = ASPasswordCredential(user: "me", password: "secret")
    check(credential.isEqual(ASPasswordCredential(user: "me", password: "secret")), "credential")
    check(!credential.description.contains("secret"), "the password isn't shown")
    let (credentialKeys, readCredential) = try archive(credential)
    check(credentialKeys == ["User", "Password"] && readCredential.password == "secret", "archived credential")

    let request = ASPasswordCredentialRequest(credentialIdentity: identity)
    check(request.type == .password && request.credentialIdentity !== identity && request.credentialIdentity.isEqual(identity), "request")
    let (requestKeys, readRequest) = try archive(request)
    check(requestKeys == ["credentialIdentity"] && readRequest.credentialIdentity.isEqual(identity), "archived request")
    check((request.copy() as! ASPasswordCredentialRequest).credentialIdentity.rank == 4, "copied request")
}

func testPasskeys() throws {
    let identity = ASPasskeyCredentialIdentity(__relyingPartyIdentifier: "example.com", userName: "me", credentialID: bytes, userHandle: others, recordIdentifier: nil)
    check(identity.user == "me" && identity.serviceIdentifier.identifier == "example.com" && identity.serviceIdentifier.type == .domain, "identity")
    let (keys, read) = try archive(identity)
    check(keys == ["relyingPartyIdentifier", "userName", "credentialID", "userHandle", "recordIdentifier", "rank"] && read.isEqual(identity), "archive")

    let assertion = ASPasskeyAssertionCredential(userHandle: others, relyingParty: "example.com", signature: bytes, clientDataHash: bytes, authenticatorData: bytes, credentialID: bytes)
    let copy = assertion.copy() as! ASPasskeyAssertionCredential
    check(copy !== assertion && copy.userHandle == others && copy.relyingParty == "example.com" && !copy.isEqual(assertion), "assertion")
    check(try archive(assertion).keys == ["userHandle", "relyingParty", "signature", "clientDataHash", "authenticatorData", "credentialID", "extensionOutput"], "archived assertion")
    let registration = ASPasskeyRegistrationCredential(relyingParty: "example.com", clientDataHash: bytes, credentialID: bytes, attestationObject: others)
    let (registrationKeys, readRegistration) = try archive(registration)
    check(registrationKeys == ["relyingParty", "clientDataHash", "credentialID", "attestationObject", "extensionOutput"], "archived registration")
    check(readRegistration.attestationObject == others, "registration")

    let request = ASPasskeyCredentialRequest(__credentialIdentity: identity, clientDataHash: bytes, userVerificationPreference: .preferred, supportedAlgorithms: [-7])
    let readRequest = try archive(request).copy
    check(readRequest.type == .passkeyAssertion && readRequest.clientDataHash == bytes && readRequest.__supportedAlgorithms == [-7], "request")
    check(readRequest.userVerificationPreference == .preferred && readRequest.credentialIdentity.isEqual(identity), "archived request")
}

@available(macOS 15.0, *)
func testCodes() throws {
    let identity = ASOneTimeCodeCredentialIdentity(serviceIdentifier: service, label: "me", recordIdentifier: "7")
    check(identity.user == "me" && identity.serviceIdentifier.isEqual(service) && identity.recordIdentifier == "7" && identity.rank == 0, "identity")
    let (keys, read) = try archive(identity)
    check(keys == ["serviceIdentifier", "label", "recordIdentifier", "rank"] && read.isEqual(identity), "archive")
    let credential = ASOneTimeCodeCredential(code: "123456")
    check(try archive(credential).keys == ["code"] && credential.isEqual(ASOneTimeCodeCredential(code: "123456")), "credential")
    check(ASOneTimeCodeCredentialRequest(credentialIdentity: identity).type == .oneTimeCode, "request")
}

func testStore() {
    let store = ASCredentialIdentityStore.shared
    check(store === ASCredentialIdentityStore.shared, "one store")
    let isCalled = DispatchSemaphore(value: 0)
    store.getState { state in
        check(!state.isEnabled && !state.supportsIncrementalUpdates && !Thread.isMainThread, "state")
        isCalled.signal()
    }
    check(isCalled.wait(timeout: .now() + 60) == .success, "the state comes")
    // This would change what the Mac fills in.
    guard !isApples else { return }
    store.removeAllCredentialIdentities { isDone, error in
        check(!isDone && (error as? ASCredentialIdentityStoreError)?.code == .storeDisabled, "nothing is stored")
        isCalled.signal()
    }
    check(isCalled.wait(timeout: .now() + 60) == .success, "the error comes")
}

@available(macOS 14.4, *)
func testCallbacks() {
    let own = ASWebAuthenticationSession.Callback.customScheme("MyApp")
    check(own.matchesURL(URL(string: "myapp://done")!) && !own.matchesURL(URL(string: "other://done")!), "scheme")
    let page = ASWebAuthenticationSession.Callback.https(host: "Example.com", path: "Done")
    check(page.matchesURL(URL(string: "https://example.com/done/?code=1")!) && !page.matchesURL(URL(string: "https://example.com/done/more")!), "page")
    // Apple's says yes.
    check(isApples || !page.matchesURL(URL(string: "http://example.com/done")!), "only over HTTPS")
}

func testSessions() {
    var errors: [Error?] = []
    let session = ASWebAuthenticationSession(url: URL(string: "https://example.com")!, callbackURLScheme: "myapp") { _, error in errors.append(error) }
    check(session.presentationContextProvider == nil && !session.prefersEphemeralWebBrowserSession, "defaults")
    if #available(macOS 14.4, *) {
        check(session.additionalHeaderFields == nil, "no headers")
        session.additionalHeaderFields = ["A": "b"]
        check(session.additionalHeaderFields == ["A": "b"], "headers")
    }
    session.cancel()
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
    check(errors.isEmpty, "a session that hasn't started has nothing to cancel")
    // Apple's would open a browser.
    guard !isApples else { return }
    check(!session.canStart && !session.start(), "no browser")
    let end = Date(timeIntervalSinceNow: 60)
    while errors.isEmpty, Date() < end { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    check((errors.first as? ASWebAuthenticationSessionError)?.code == .presentationContextNotProvided, "no window to show it in")
}

try testServices()
try testPasswords()
try testPasskeys()
if #available(macOS 15.0, *) { try testCodes() }
testStore()
if #available(macOS 14.4, *) { testCallbacks() }
testSessions()
check(!ASWebAuthenticationSessionWebBrowserSessionManager.shared.wasLaunchedByAuthenticationServices, "not a browser")
print("AuthenticationServices tests passed")
