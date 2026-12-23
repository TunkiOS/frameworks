import Foundation
import Testing
@testable import SecurityPrivate

private let abc = Data("abc".utf8)

private func hex(_ data: Data) -> String { data.map { String(format: "%02x", $0) }.joined() }

@Test func hashesOfAbc() {
    // FIPS 180-4's examples.
    #expect(hex(HashKind.sha1.hash(abc)) == "a9993e364706816aba3e25717850c26c9cd0d89d")
    #expect(hex(HashKind.sha224.hash(abc)) == "23097d223405d8228642a477bda255b32aadbce4bda0b3f7e36c9da7")
    #expect(hex(HashKind.sha224.hash(Data("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq".utf8)))
        == "75388b16512776cc5dba5da1fd890150b0c6455cb4f58b1952522525")
    #expect(hex(HashKind.sha256.hash(abc)) == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
    for hash in HashKind.allCases { #expect(hash.hash(abc).count == hash.length) }
}

@Test func digestInfos() {
    // RFC 8017, 9.2, note 1.
    #expect(hex(HashKind.sha1.digestInfoPrefix) == "3021300906052b0e03021a05000414")
    #expect(hex(HashKind.sha256.digestInfoPrefix) == "3031300d060960864801650304020105000420")
    #expect(hex(HashKind.sha512.digestInfoPrefix) == "3051300d060960864801650304020305000440")
}

private let rsa = try! RSAKey.generate(bits: 2048)

@Test func rsaKeys() throws {
    #expect(rsa.bits == 2048 && rsa.blockSize == 256 && rsa.isPrivate && !rsa.publicKey.isPrivate)
    let info = Data(DER.sequence([DER.sequence([DER.objectIdentifier(PublicKeyInfo.rsa), DER.null]), DER.bitString(rsa.publicKey.der)]))
    #expect(try RSAKey(der: info, isPrivate: false).der == rsa.publicKey.der)
    #expect(throws: KeyFailure.invalidKey) { try RSAKey(der: rsa.der, isPrivate: false) }
    #expect(throws: KeyFailure.invalidKey) { try RSAKey(der: rsa.publicKey.der, isPrivate: true) }
    #expect(throws: KeyFailure.invalidKey) { try RSAKey(der: Data(count: 65), isPrivate: false) }
    #expect(throws: KeyFailure.unsupported) { try RSAKey.generate(bits: 512) }
}

@Test(arguments: HashKind.allCases) func rsaSignatures(hash: HashKind) throws {
    let digest = hash.hash(abc), other = hash.hash(Data())
    let first = try rsa.signPKCS1(digest, hash: hash)
    #expect(rsa.publicKey.verifyPKCS1(digest, signature: first, hash: hash))
    #expect(!rsa.publicKey.verifyPKCS1(other, signature: first, hash: hash))
    let second = try rsa.signPSS(digest, hash: hash)
    #expect(rsa.publicKey.verifyPSS(digest, signature: second, hash: hash))
    #expect(!rsa.publicKey.verifyPSS(other, signature: second, hash: hash))
    #expect(!rsa.publicKey.verifyPSS(digest, signature: first, hash: hash))
    var changed = second
    changed[100] ^= 1
    #expect(!rsa.publicKey.verifyPSS(digest, signature: changed, hash: hash))
    #expect(!rsa.publicKey.verifyPSS(digest, signature: second.dropLast(), hash: hash))
}

@Test func rsaEncryption() throws {
    let key = rsa.publicKey
    #expect(try rsa.decryptPKCS1(key.encryptPKCS1(abc)) == abc)
    #expect(try rsa.decryptPKCS1(key.encryptPKCS1(Data())) == Data())
    #expect(try rsa.decryptPKCS1(key.encryptPKCS1(Data(count: 245))) == Data(count: 245))
    #expect(throws: KeyFailure.invalidInput) { try key.encryptPKCS1(Data(count: 246)) }
    #expect(throws: KeyFailure.invalidInput) { try rsa.decryptPKCS1(key.encryptRaw(abc)) }
    for hash in HashKind.allCases {
        let longest = Data(repeating: 1, count: 254 - 2 * hash.length)
        #expect(try rsa.decryptOAEP(key.encryptOAEP(longest, hash: hash), hash: hash) == longest)
        #expect(try rsa.decryptOAEP(key.encryptOAEP(Data(), hash: hash), hash: hash) == Data())
        #expect(throws: KeyFailure.invalidInput) { try key.encryptOAEP(longest + [0], hash: hash) }
    }
    #expect(throws: KeyFailure.invalidInput) { try rsa.decryptOAEP(key.encryptOAEP(abc, hash: .sha256), hash: .sha1) }
    #expect(try rsa.decryptRaw(key.encryptRaw(abc)) == Data(count: 253) + abc)
    #expect(throws: KeyFailure.invalidInput) { try key.encryptRaw(Data(repeating: 0xff, count: 256)) }
}

@Test func montgomeryPowers() {
    func power(_ base: UInt64, _ exponent: UInt64, _ modulus: UInt64) -> UInt64 {
        var result: UInt64 = 1
        for bit in (0..<64).reversed() {
            result = modulus.dividingFullWidth(result.multipliedFullWidth(by: result)).remainder
            if exponent >> UInt64(bit) & 1 == 1 { result = modulus.dividingFullWidth(result.multipliedFullWidth(by: base)).remainder }
        }
        return result
    }
    func bytes(_ value: UInt64) -> Data { withUnsafeBytes(of: value.bigEndian) { Data($0) } }
    for _ in 0..<200 {
        let modulus = UInt64.random(in: 1 << 56 ... .max) | 1, base = UInt64.random(in: 0..<modulus), exponent = UInt64.random(in: 0 ... .max)
        #expect(Montgomery(modulus: bytes(modulus)).power(bytes(base), bytes(exponent)) == bytes(power(base, exponent, modulus)))
        #expect(Montgomery(modulus: bytes(modulus)).power(bytes(modulus), Data([1])) == nil)
    }
}

@Test(arguments: Curve.allCases) func curves(curve: Curve) throws {
    let key = try ECKey.generate(curve), other = try ECKey.generate(curve)
    #expect(key.x963.count == 1 + 3 * curve.size && key.publicKey.x963.count == 1 + 2 * curve.size)
    for hash in HashKind.allCases {
        let digest = hash.hash(abc)
        for isRaw in [false, true] {
            let signature = try key.sign(digest, isRaw: isRaw)
            #expect(key.publicKey.verify(digest, signature: signature, isRaw: isRaw))
            #expect(!key.publicKey.verify(digest, signature: signature, isRaw: !isRaw))
            #expect(!other.publicKey.verify(digest, signature: signature, isRaw: isRaw))
        }
        for derivesVector in [false, true] {
            let cipher = try key.publicKey.encrypt(abc, hash, derivesVector: derivesVector)
            #expect(cipher.count == 1 + 2 * curve.size + 3 + 16)
            #expect(try key.decrypt(cipher, hash, derivesVector: derivesVector) == abc)
            #expect(throws: KeyFailure.invalidInput) { try other.decrypt(cipher, hash, derivesVector: derivesVector) }
        }
    }
    #expect(try key.sharedSecret(with: other.publicKey) == other.sharedSecret(with: key.publicKey))
    var wrong = key.publicKey.x963
    wrong[40] ^= 1
    #expect(throws: KeyFailure.invalidKey) { try ECKey(x963: wrong, isPrivate: false) }
}

@Test func derivesKeys() {
    // The first vector for SHA-256 with a secret of 192 bits among NIST's for the derivation of X9.63.
    let secret = Data([0x96, 0xc0, 0x56, 0x19, 0xd5, 0x6c, 0x32, 0x8a, 0xb9, 0x5f, 0xe8, 0x4b, 0x18, 0x26, 0x4b, 0x08, 0x72, 0x5b, 0x85, 0xe3, 0x3f, 0xd3, 0x4f, 0x08])
    #expect(hex(ECKey.derive(secret, .sha256, info: Data(), count: 16)) == "443024c3dae66b95e6f5670601558f71")
}

@Test func algorithmNames() {
    #expect(KeyAlgorithm(name: "algid:sign:RSA:raw") == .sign(.rsaRaw, nil, hashesMessage: false))
    #expect(KeyAlgorithm(name: "algid:sign:RSA:message-PSS:SHA512:SHA512:64") == .sign(.pss, .sha512, hashesMessage: true))
    #expect(KeyAlgorithm(name: "algid:sign:RSA:digest-PKCS1v15") == .sign(.pkcs1, nil, hashesMessage: false))
    #expect(KeyAlgorithm(name: "algid:sign:ECDSA:digest-X962:SHA224") == .sign(.x962, .sha224, hashesMessage: false))
    #expect(KeyAlgorithm(name: "algid:encrypt:RSA:OAEP:SHA1") == .encrypt(.oaep, .sha1))
    #expect(KeyAlgorithm(name: "algid:encrypt:RSA:OAEP:SHA1:AESGCM") == nil)
    #expect(KeyAlgorithm(name: "algid:encrypt:ECIES:ECDHC:KDFX963:SHA384:AESGCM-KDFIV") == .ecies(.sha384, derivesVector: true))
    #expect(KeyAlgorithm(name: "algid:keyexchange:ECDH") == .exchange(nil))
    #expect(KeyAlgorithm(name: "algid:keyexchange:ECDHC:KDFX963:SHA256") == .exchange(.sha256))
    #expect(KeyAlgorithm(name: "bogus") == nil && KeyAlgorithm(name: "algid:sign:RSA:message-PSS") == nil)
}

/// A private key and a text encrypted for it by the system's framework on macOS 27.0, for ways of encryption that differ in how the key and
/// the initialization vector are made.
@Test(arguments: [
    ("algid:encrypt:ECIES:ECDH:KDFX963:SHA256:AESGCM",
     "BB5CA864H+s9zrq9bAJ1ZirceMMA0W01mVMwdEs8haWgdAHYshkFRXVkBVivBnaIJnFr13Z797T1C6kanQYV4JzxFkYtDaa9/Hg8tP8DOPIQDnGdKFONpuloC/Ob7fhjiA==",
     "BEvDrZpKtdeXfvRa88Txqsq5sooAd/kdw49fWmcaXhCKIV3GWv48wwHx7nyBWthlEe7eKLBNfx3tNmFQYXtbsRdrbzybnkfOyx6i3VjbgiU7pAld6SU="),
    ("algid:encrypt:ECIES:ECDH:KDFX963:SHA384:AESGCM-KDFIV",
     "BP9HWVQN1HP2JOWvHQZo0/kPBfb+aMxTtmGvBTfHVMCuvPLfpbyzTyIFVfDcPZez9QMHSxXY7mqvVM0DsWGEl3HWwBEcFp4BzR2HBgyruKws22J59//xXwVC2E9/EewiZ5VSwPYk8gPOPJTnD1fp4aTV7hHsnZTK+egvq8KS28vCCurwYVxBn3PmKzU0swP8Ig==",
     "BKp1mduKeaQmt13GCnscpusFS7It25UaLWU4LCucQ9YP8hoAwraQUr3NVITIWGVFImhkCBDiVfpjnNu4SHvBd+zlPYVfQDJX6pLq4mb8vQyPHCZGi2v9x9z5d5ZSMMz4MlBwLxgZIFa4ZLE8f/Ip+lzoYJBdTA=="),
    ("algid:encrypt:ECIES:ECDHC:KDFX963:SHA512:AESGCM",
     "BACJH0Owz+7Cs+mEvsvo2C4slR8+dJ+AKgrcI1fAVhksVoNpdG0pqk6ysCTN5vRspyEOJvuS6kY0zvQxLV2YnW4RIQDH/WNIMXC1M8NeNyojTz8HEr3tfn6ooYVRYqI0ndsW0QLF3Ps/yz5RzEGpK8fkARG42v2t7PAh0FesPBPS0J8dNQFFjcBTi+aOFvvSMKjHBk3EBNV5IXayl+bfUKbHQiB6wfde1A3Nn2QHS87cxhMErD2XgKHMsUcxh0ve6CDigPLkTw==",
     "BAHCz9O/jUBL5iYiHeauNGV2hIHFv4t9mf5/vywA40FkheLpwo7iAH6nX85iYO61MBaomVsW7en3AJpJF58ob/0VSQGl2Aq0nKe3rfv2Qlo/gJvEhoQi13Ay8Z6birOmgjaAbVIetWPFMrfaxl6Tiz/snSA+jJKosOgIIJ25JGo/tQ36Kn/rQzEgWHrhSXl8d5AFbgMBrR8d1g=="),
])
func encryptedBySystem(name: String, key: String, cipher: String) throws {
    let material = try KeyMaterial(external: #require(Data(base64Encoded: key)), isRSA: false, isPrivate: true)
    let algorithm = try #require(KeyAlgorithm(name: name))
    #expect(try material.decrypt(#require(Data(base64Encoded: cipher)), algorithm) == Data("hello".utf8))
}
