import Foundation
import Testing
@testable import SecurityPrivate

private func bytes(_ hex: String) -> Data {
    let digits = hex.compactMap(\.hexDigitValue)
    return Data(stride(from: 0, to: digits.count, by: 2).map { UInt8(digits[$0] << 4 | digits[$0 + 1]) })
}

@Test func signedMessages() throws {
    let content = Data("signed content".utf8)
    for (name, leaf) in [("signedByRSA", "rsaleaf"), ("signedInPieces", "good")] {
        let message = try #require(SignedMessage(Samples.data(name)))
        #expect(message.content == content && message.signers.count == 1 && message.certificates.count == 2)
        let signer = message.signers[0], certificate = try #require(message.certificate(of: signer))
        #expect(certificate.der == Samples.data(leaf) && signer.time != nil)
        #expect(message.isValid(signer, of: content, by: certificate))
        #expect(!message.isValid(signer, of: content + [0], by: certificate))
        #expect(!message.isValid(signer, of: content, by: Samples.certificate("self")))
    }
    let detached = try #require(SignedMessage(Samples.data("signedElsewhere")))
    #expect(detached.content == nil && detached.signers[0].time == nil)
    #expect(detached.isValid(detached.signers[0], of: content, by: Samples.certificate("good")))
    #expect(!detached.isValid(detached.signers[0], of: Data(), by: Samples.certificate("good")))
}

@Test func damagedMessages() {
    #expect(SignedMessage(Data()) == nil && SignedMessage(Data("hello".utf8)) == nil && SignedMessage(Samples.data("good")) == nil)
    let whole = Samples.data("signedInPieces")
    for index in stride(from: 0, to: whole.count, by: 3) {
        #expect(SignedMessage(whole.prefix(index)) == nil)
        var changed = whole
        changed[index] ^= 0x81
        if let message = SignedMessage(changed), let signer = message.signers.first, let certificate = message.certificate(of: signer) {
            _ = message.isValid(signer, of: message.content ?? Data(), by: certificate)
        }
    }
    #expect(BER.distinguished(Data([UInt8](repeating: 0x30, count: 200) .flatMap { [$0, 0x80] })) == nil)
}

@Test func piecesOfStrings() {
    #expect(BER.distinguished(Data([0x24, 0x80, 4, 1, 1, 4, 2, 2, 3, 0, 0])) == Data([4, 3, 1, 2, 3]))
    #expect(BER.distinguished(Data([0x30, 0x81, 3, 2, 1, 5])) == Data([0x30, 3, 2, 1, 5]))
    #expect(BER.distinguished(Data([4, 0x80, 0, 0])) == nil && BER.distinguished(Data([4, 1, 0, 0])) == nil)
}

@Test func oldCiphers() {
    // Made with OpenSSL. The last block is only padding.
    let vector = bytes("0001020304050607"), text = Data("abcdefgh12345678".utf8)
    let first = RC2(key: bytes("000102030405060708090a0b0c0d0e0f")), second = TripleDES(key: bytes("000102030405060708090a0b0c0d0e0f1011121314151617"))
    #expect(OldCipher.decryptChained(bytes("f829ee9fe4863665157ce9d2412089d26c9aa6ef4f18b7a7"), vector: vector, first.decrypt) == text)
    #expect(OldCipher.decryptChained(bytes("dab12b190c50150da9f88d39fa5c3d22c79fa2401f5c56e1"), vector: vector, second.decrypt) == text)
    #expect(OldCipher.decryptChained(bytes("f829ee9fe486"), vector: vector, first.decrypt) == nil)
}

@Test func authenticationCodes() {
    // RFC 4231, 4.3, and RFC 2202, 3.
    let key = Data("Jefe".utf8), text = Data("what do ya want for nothing?".utf8)
    #expect(PKCS12.authenticationCode(text, key, .sha256) == bytes("5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843"))
    #expect(PKCS12.authenticationCode(text, key, .sha1) == bytes("effcdf6ae5eb2fa2d27416d5f184df9c259a7c79"))
    #expect(PKCS12.authenticationCode(text, key, .sha512).prefix(8) == bytes("164b7a7bfcf819e2"))
}

@Test(arguments: ["identity", "oldIdentity"]) func identities(name: String) throws {
    let file = try PKCS12(Samples.data(name), password: "secret")
    #expect(file.keys.count == 1 && file.certificates.count == 2)
    let identity = try #require(file.identities.first)
    #expect(identity.name == "My Identity" && identity.certificates.map(\.der) == [Samples.data("good"), Samples.data("inter")])
    #expect(identity.key.isPrivate && identity.key.publicKey.external == identity.certificates[0].key?.external)
    #expect(throws: PKCS12.Failure.wrongPassword) { try PKCS12(Samples.data(name), password: "wrong") }
    #expect(throws: PKCS12.Failure.wrongPassword) { try PKCS12(Samples.data(name), password: "") }
    #expect(throws: PKCS12.Failure.malformed) { try PKCS12(Samples.data(name).dropLast(), password: "secret") }
    #expect(throws: PKCS12.Failure.malformed) { try PKCS12(Samples.data("good"), password: "secret") }
}

@Test func requirements() throws {
    for (text, words, again) in [
        ("always", "00000001", "always"), ("never", "00000000", "never"), ("true", "00000001", "always"), ("anchor apple", "00000003", "anchor apple"),
        ("anchor apple generic", "0000000f", "anchor apple generic"), ("identifier = abc", "000000020000000361626300", "identifier abc"),
        ("identifier \"a\\\"b\"", "000000020000000361226200", "identifier \"a\\\"b\""), ("!always", "0000000900000001", "! always"),
        ("! ! always", "000000090000000900000001", "! ! always"), ("always or never and always", "0000000700000001000000060000000000000001", "always or never and always"),
        ("(always or never) and always", "0000000600000007000000010000000000000001", "(always or never) and always"),
        ("always and never and always", "0000000600000006000000010000000000000001", "always and never and always"),
        ("identifier com.example.app", "000000020000000f636f6d2e6578616d706c652e61707000", "identifier \"com.example.app\""),
    ] {
        let requirement = try CodeRequirement(text), body = bytes(words)
        #expect(requirement.compiled == bytes("fade0c00") + Data([0, 0, 0, UInt8(12 + body.count), 0, 0, 0, 1]) + body, "\(text)")
        #expect(requirement.text == again && CodeRequirement(compiled: requirement.compiled) == requirement)
        #expect(CodeRequirement.isCompiled(requirement.compiled) && !CodeRequirement.isCompiled(requirement.compiled + [0]))
    }
    for text in ["", "bogus", "always always", "identifier", "(always", "always)", "always and", "identifier \"a"] {
        #expect(throws: CodeRequirement.Failure.syntax) { try CodeRequirement(text) }
    }
    #expect(throws: CodeRequirement.Failure.unsupported) { try CodeRequirement("certificate leaf[subject.OU] = X") }
    #expect(throws: CodeRequirement.Failure.syntax) { try CodeRequirement(String(repeating: "(", count: 100_000)) }
}
