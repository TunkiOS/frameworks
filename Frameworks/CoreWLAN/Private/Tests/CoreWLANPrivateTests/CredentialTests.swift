import Testing
@testable import CoreWLANPrivate

private final class Memory: SecretBackend {
    var values: [String: [UInt8]] = [:]
    var failing = false
    func set(service: String, key: String, value: [UInt8]) -> Bool { if failing { return false }; values[service + "/" + key] = value; return true }
    func remove(service: String, key: String) -> Bool { if failing { return false }; values[service + "/" + key] = nil; return true }
    func copy(service: String, key: String) -> SecretLookup {
        if failing { return .failed }
        return values[service + "/" + key].map { .found($0) } ?? .missing
    }
}

@Suite struct CredentialTests {
    @Test func accountsNameTheDomainAndNetwork() {
        #expect(CredentialStore.account(domain: 1, ssid: [0x61, 0x62], enterprise: false) == "1/6162")
        #expect(CredentialStore.account(domain: 2, ssid: [0x61], enterprise: true) == "2/61/eap")
    }

    @Test func savesLoadsAndDeletes() {
        let store = CredentialStore(backend: Memory())
        var bytes: [UInt8] = []
        #expect(store.load(domain: 1, ssid: [1], enterprise: false, into: &bytes) == .notFound)
        #expect(store.save(domain: 1, ssid: [1], enterprise: false, Array("pw".utf8)) == .success)
        #expect(store.load(domain: 1, ssid: [1], enterprise: false, into: &bytes) == .success)
        #expect(bytes == Array("pw".utf8))
        #expect(store.load(domain: 1, ssid: [1], enterprise: true, into: &bytes) == .notFound)
        #expect(store.save(domain: 1, ssid: [1], enterprise: false, nil) == .success)
        #expect(store.load(domain: 1, ssid: [1], enterprise: false, into: &bytes) == .notFound)
    }

    @Test func aFailingStoreIsAnIOError() {
        let memory = Memory()
        memory.failing = true
        let store = CredentialStore(backend: memory)
        var bytes: [UInt8] = []
        #expect(store.save(domain: 1, ssid: [1], enterprise: false, [1]) == .io)
        #expect(store.load(domain: 1, ssid: [1], enterprise: false, into: &bytes) == .io)
    }

    @Test func noBackendIsUnimplemented() {
        let store = CredentialStore(backend: nil)
        var bytes: [UInt8] = []
        #expect(store.save(domain: 1, ssid: [1], enterprise: false, [1]) == .unimplemented)
        #expect(store.load(domain: 1, ssid: [1], enterprise: false, into: &bytes) == .unimplemented)
    }

    @Test func enterpriseCredentialsJoinAndSplit() {
        let joined = CredentialStore.joined(username: "ann", password: "pw")
        #expect(joined == Array("ann".utf8) + [0] + Array("pw".utf8))
        #expect(CredentialStore.split(joined) == ("ann", "pw"))
        #expect(CredentialStore.split(CredentialStore.joined(username: nil, password: nil)) == ("", ""))
        #expect(CredentialStore.split(Array("only".utf8)) == ("only", ""))
    }
}
