import Foundation
import Testing
@testable import SecurityPrivate

/// December 2026.
private let now = 1_798_000_000 - 978_307_200.0

private func evaluate(_ chain: [String], anchors: [String] = ["root"], _ policies: [TrustPolicy] = [.tls(isServer: true, name: "www.example.com")]) -> TrustOutcome {
    var evaluator = TrustEvaluator(time: now)
    evaluator.policies = policies
    evaluator.anchors = anchors.map(Samples.certificate)
    return evaluator.evaluate(chain.map(Samples.certificate))
}

@Test func certificateFields() throws {
    let good = Samples.certificate("good")
    #expect(good.summary == "www.example.com" && good.version == 3 && good.emails == ["info@example.com"])
    #expect(good.serial == Data([0x12, 0x34, 0x56, 0x78, 0x90, 0xab]) && good.notBefore == 801_964_800 && good.notAfter == 833_500_800)
    #expect(good.subject.texts("2.5.4.10") == ["Example  Org"])
    #expect(good.key?.bits == 256 && good.key?.isRSA == false && good.key?.isPrivate == false)
    let fields = Dictionary(uniqueKeysWithValues: good.fields.map { ($0.identifier, $0.field) })
    #expect(fields["2.16.840.1.113741.2.1.1.1.3"] == CertificateField(label: "Serial Number", value: .string("20015998341291")))
    #expect(fields["2.5.29.15"] == CertificateField(label: "Key Usage", value: .number(-2_147_483_647)))
    #expect(fields["2.5.29.37"]?.value == .array([.data(Data([0x2b, 6, 1, 5, 5, 7, 3, 1]))]))
    #expect(fields["2.5.4.3"]?.value == .array([.string("www.example.com")]))
    #expect(fields["2.5.29.19"]?.value == .section([CertificateField(label: "Critical", value: .string("Yes")),
                                                    CertificateField(label: "Certificate Authority", value: .string("No"))]))
    guard case .section(let names)? = fields["2.5.29.17"]?.value else { return #expect(Bool(false)) }
    #expect(names.map(\.label) == ["Critical", "DNS Name", "DNS Name", "IP Address", "Email Address"])
    #expect(names[3].value == .string("192.0.2.7"))
    #expect(Samples.certificate("longsha").serialText == "11 22 33 44 55 66 77 88 99 AA BB CC DD EE FF 00")
    let organization = Samples.certificate("rsaleaf")
    #expect(organization.commonName == nil && organization.summary == "info@example.com" && organization.key?.isRSA == true)
    #expect(organization.emails == ["info@example.com", "who@example.com"])
}

@Test func certificatesFromBytes() {
    let good = Samples.data("good")
    #expect(Certificate(der: good + [1])?.der == good)
    #expect(Certificate(der: Data("abc".utf8)) == nil)
    // No prefix is a certificate, and none makes the reader fail.
    for length in 0..<good.count { #expect(Certificate(der: good.prefix(length)) == nil) }
    for index in good.indices {
        var changed = good
        changed[index] ^= 0xff
        _ = Certificate(der: changed)?.fields
    }
}

@Test func goodChains() {
    for (chain, anchors) in [(["good", "inter"], ["root"]), (["good", "other", "root", "inter"], ["root"]), (["good"], ["inter"]), (["good"], ["good"]),
                             (["self"], ["self"]), (["inconstr", "constr"], ["root"]), (["rsaleaf"], ["rsaroot"]), (["p384"], ["rsaroot"])] {
        let outcome = evaluate(chain, anchors: anchors)
        #expect(outcome.isTrusted, "\(chain)")
        #expect(outcome.chain.last?.der == Samples.data(anchors[0]))
    }
    #expect(evaluate(["good"], anchors: ["inter", "root"]).chain.count == 2)
    for name in ["noeku", "nosan", "long", "sha1", "weak", "clientonly"] { #expect(evaluate([name, "inter"], [.basic]).isTrusted, "\(name)") }
}

@Test(arguments: [
    ("good", ["root"], [], TrustProblem.noIssuer, 0), ("good", ["other"], ["inter", "root"], .untrustedRoot, 2), ("good", [], ["inter", "root"], .untrustedRoot, 2),
    ("self", ["root"], [], .untrustedRoot, 0), ("expired", ["root"], ["inter"], .expired, 0), ("future", ["root"], ["inter"], .expired, 0),
    ("noeku", ["root"], ["inter"], .extendedKeyUsage, 0), ("clientonly", ["root"], ["inter"], .extendedKeyUsage, 0), ("nosan", ["root"], ["inter"], .hostName, 0),
    ("long", ["root"], ["inter"], .tooLongValidity, 0), ("long", ["long"], [], .tooLongValidity, 0), ("unknown", ["root"], ["inter"], .unknownCriticalExtension, 0),
    ("sha1", ["root"], ["inter"], .weakDigest, 0), ("weak", ["root"], ["inter"], .weakKey, 0), ("byleaf", ["root"], ["noca"], .notAuthority, 1),
    ("byleaf", ["noca"], [], .notAuthority, 1), ("undersub", ["root"], ["sub", "plen0"], .tooLongPath, 2), ("underekuca", ["root"], ["ekuca"], .extendedKeyUsage, 1),
    ("underku", ["root"], ["ckuca"], .keyUsage, 1), ("badsig", ["root"], ["inter"], .noIssuer, 0),
] as [(String, [String], [String], TrustProblem, Int)])
func badChains(leaf: String, anchors: [String], others: [String], problem: TrustProblem, place: Int) {
    let outcome = evaluate([leaf] + others, anchors: anchors)
    #expect(!outcome.isTrusted && outcome.gravest?.problem == problem)
    #expect(outcome.gravest?.index == place)
}

@Test func namesOutsideConstraints() {
    #expect(evaluate(["outconstr", "constr"], [.tls(isServer: true, name: "www.example.org")]).gravest?.problem == .nameConstraints)
    #expect(evaluate(["outconstr", "constr"], [.basic]).gravest?.problem == .nameConstraints)
}

@Test func gravestProblem() {
    let elsewhere = [TrustPolicy.tls(isServer: true, name: "x.org")]
    #expect(evaluate(["expired", "inter"], elsewhere).gravest?.problem == .hostName)
    #expect(evaluate(["expired", "inter", "root"], anchors: ["other"]).gravest?.problem == .untrustedRoot)
    #expect(evaluate(["good"], elsewhere).gravest?.problem == .noIssuer)
    for (name, problem) in [("noeku", TrustProblem.extendedKeyUsage), ("long", .tooLongValidity), ("unknown", .unknownCriticalExtension), ("sha1", .weakDigest)] {
        #expect(evaluate([name, "inter"], elsewhere).gravest?.problem == problem)
    }
    #expect(evaluate(["longsha", "inter"]).problems[0].sorted() == [.weakDigest, .tooLongValidity])
}

@Test func hostNames() {
    let good = Samples.certificate("good")
    for name in ["www.example.com", "WWW.Example.COM", "www.example.com.", "a.wild.example.com", "192.0.2.7"] { #expect(TrustPolicy.matches(good, host: name), "\(name)") }
    for name in ["a.b.wild.example.com", "wild.example.com", "192.0.2.8", "example.com", "", ".", "2001:db8::1", "*.wild.example.com.x", ".wild.example.com"] {
        #expect(!TrustPolicy.matches(good, host: name), "\(name)")
    }
    #expect(evaluate(["good", "inter"], [.tls(isServer: true, name: nil)]).isTrusted)
}

@Test func otherPolicies() {
    func problem(_ leaf: String, _ policy: TrustPolicy) -> TrustProblem? { evaluate([leaf, "inter"], [policy]).gravest?.problem }
    let mail = TrustPolicy.prefix + "8", code = TrustPolicy.prefix + "16"
    #expect(problem("smime", TrustPolicy(identifier: mail, name: "who@example.com")!) == nil)
    #expect(problem("smime", TrustPolicy(identifier: mail, name: "INFO@example.com")!) == nil)
    #expect(problem("smime", TrustPolicy(identifier: mail, name: "no@example.com")!) == .emailAddress)
    #expect(problem("good", TrustPolicy(identifier: mail)!) == .extendedKeyUsage)
    #expect(problem("cs", TrustPolicy(identifier: code)!) == nil && problem("good", TrustPolicy(identifier: code)!) == .extendedKeyUsage)
    #expect(problem("good", TrustPolicy(identifier: TrustPolicy.prefix + "20")!) == .extendedKeyUsage)
    #expect(problem("good", .tls(isServer: false, name: nil)) == .extendedKeyUsage)
    #expect(problem("noeku", .tls(isServer: false, name: nil)) == nil && problem("clientonly", .tls(isServer: false, name: "nope")) == .hostName)
    #expect(problem("good", .revocation(isNeeded: false)) == nil && problem("good", .revocation(isNeeded: true)) == .revocationUnknown)
    #expect(TrustPolicy(identifier: "1.2.3") == nil)
}

@Test func expiredCertificatesCanBeAllowed() {
    var evaluator = TrustEvaluator(time: now)
    evaluator.anchors = [Samples.certificate("root")]
    evaluator.allowsExpired = true
    #expect(evaluator.evaluate([Samples.certificate("expired"), Samples.certificate("inter")]).isTrusted)
}

@Test func addresses() {
    #expect(IPAddress.bytes("192.0.2.7") == Data([192, 0, 2, 7]))
    #expect(IPAddress.bytes("2001:db8::1") == Data([0x20, 1, 0x0d, 0xb8] + [UInt8](repeating: 0, count: 11) + [1]))
    #expect(IPAddress.bytes("::ffff:192.0.2.7")?.suffix(6) == Data([255, 255, 192, 0, 2, 7]))
    for text in ["", "1.2.3", "1.2.3.256", "1.2.3.4.5", ":::", "1::2::3", "1:2:3:4:5:6:7", "g::1", "example.com", "+1.2.3.4"] { #expect(IPAddress.bytes(text) == nil, "\(text)") }
    #expect(IPAddress.text(Data([192, 0, 2, 7])) == "192.0.2.7")
}

@Test func times() {
    func time(_ tag: UInt8, _ text: String) -> Double? { DERElement(Data(DER.element(tag, [UInt8](text.utf8))))?.time }
    #expect(time(0x18, "20010101000000Z") == 0)
    #expect(time(0x17, "010101000001Z") == 1)
    #expect(time(0x18, "20000229120000Z") == Double(-307 * 86400 + 43200))
    #expect(time(0x18, "20240301000000Z")! - time(0x18, "20240228000000Z")! == 2 * 86400)
    #expect(time(0x17, "491231235959Z")! == 1_546_300_799 && time(0x17, "500101000000Z")! < 0)
    #expect(time(0x17, "260101000000") == nil && time(0x17, "261301000000Z") == nil && time(0x18, "2026010100Z") == nil)
}

@Test func labelledText() {
    let data = Samples.data("good"), text = PEM.text(data, label: "CERTIFICATE")
    let blocks = PEM.blocks("before\n" + text + "\nafter")
    #expect(blocks.count == 1 && blocks[0].label == "CERTIFICATE" && blocks[0].data == data)
    #expect(text.split(separator: "\n").allSatisfy { $0.count <= 64 })
}
