import Testing
@testable import AppleSRPPrivate

private func hex(_ digits: String) -> [UInt8] {
    let digits = Array(digits.utf8)
    return stride(from: 0, to: digits.count, by: 2).map { UInt8(String(decoding: digits[$0..<$0 + 2], as: UTF8.self), radix: 16)! }
}

/// The group of 1024 bits, and the numbers that go with it, of RFC 5054, appendixes A and B.
private let modulus = hex("eeaf0ab9adb38dd69c33f80afa8fc5e86072618775ff3c0b9ea2314c9c256576d674df7496ea81d3383b4813d692c6e0e0d5d8e250b98be48e495c1d6089dad1" +
    "5dc7d7b46154d6b6ce8ef4ad69b15d4982559b297bcf1885c529f566660e57ec68edbc3c05726cc02fd4cbf4976eaa9afd5138fe8376435b9fc61d2fc0eb06e3")
private let salt = hex("beb25379d1a8581eb5a727673a2441ee")
private let secret = Modulus.limbs(hex("60975527035cf2ad1989806f0407210bc81edc04e2762a56afd529ddda2d4393"))
private let clientNumber = hex("61d5e490f6f1b79547b0704c436f523dd0e560f0c64115bb72557ec44352e8903211c04692272d8b2d1a5358a2cf1b6e0bfcf99f921530ec8e39356179eae45e" +
    "42ba92aeaced825171e1e8b9af6d9c03e1327f44be087ef06530e69f66615261eef54073ca11cf5858f0edfdfe15efeab349ef5d76988a3672fac47b0769447b")
private let serverNumber = hex("bd0c61512c692c0cb6d041fa01bb152d4916a1e77af46ae105393011baf38964dc46a0670dd125b95a981652236f99d9b681cbf87837ec996c6da04453728610" +
    "d0c6ddb58b318885d7d82c7f8deb75ce7bd4fbaa37089e6f9c6059f388838e7a00030b331eb76840910440b1b27aaeaeeb4012b7d7665238a8e3fb004b117b58")

@Suite struct HashTests {
    @Test func examplesOfTheStandard() {
        #expect(sha1(Array("abc".utf8)) == hex("a9993e364706816aba3e25717850c26c9cd0d89d"))
        #expect(sha1() == hex("da39a3ee5e6b4b0d3255bfef95601890afd80709"))
        #expect(sha1(Array("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq".utf8)) == hex("84983e441c3bd26ebaae4aa1f95129e5e54670f1"))
        #expect(sha1([UInt8](repeating: 0x61, count: 64)) == hex("0098ba824b5c16427bd7a1122a5a442a25ec644d"))
        #expect(sha1([UInt8](repeating: 0x61, count: 500), [UInt8](repeating: 0x61, count: 499)) == hex("d8e4b5c1594d2e9c1c4154eb8ea5715cfe9dd055"))
    }
}

@Suite struct ModulusTests {
    /// A modulus, a number, an exponent, a number below the modulus, and: the power, the product, the difference and the sum, made with Python.
    private let rows: [[String]] = [
        ["03", "020b", "0bcb91ce375bc8fbbcbde5c099", "02", "01", "02", "02", "00"],
        ["ec1d7da0a6eb8c9f", "01ae076ce2ef87b0b125", "03f17fd374c6a5387777330bdb", "0d464138a6233255", "d6e8083550a655c5", "cdebb30cca8c7956", "2c77f34708c78562", "470475b8550dea0c"],
        ["012827688de6a16a3b", "03797814e8a25f2dd97f", "018b33e968617959ce3f1f65a8", "3fd4235992edcf45", "b2b9dd9dedb210d0", "d9ae5b8ac4e2e646", "c2071b94e801593a", "1987f9ba273b8d89"],
        ["02478c281d687c966c377b9aa2bb2edb21", "014663b229f1c4069545de11cc9dea959c21", "02126a1e48cc11d357c30d8b76", "206f5c6671e0c07e9e115e4b9e30691c", "1f159f411db8d566440069416bfdd440", "023f1d4473f797fa8c2993f94e325161bb", "4bf8651df48dce5441f50d6bbd38cb96", "8cd71dead84f4f517e17ca02f9999dce"],
        ["b2ea6928f6236bf2504b74ba4a0fe75d2a9eba0cdf561d802a759159fb7ff337f5cae3bf3729c619c60a3cab359eeefb015c33b2df1461aaf8eb18b900745131", "b80585a01c4c7d6df0621aef57e4cc4132f7108e96f770c2263266aa3bb0cde917f7f35634f0e3cd972e81d66d346c6e2ba02fdaa1ad864c44e049548e8a0a8c96", "02ef901b932a7c18806a375391", "2e50bd4eb52fa53c0bf64ef773ec28d00252f615d75b1e249419cf4d60597bdc5dbe44096b384309c9a937a68c8f95ef04a012e8677fd139d84a1d3a5b8e8fb2", "12d3e26f23c2e7a61167dbd62632de18a05bad6e75ab4070a2c2a3fa0a78ab8bb7462e1e122677d3772a0b67dc1d5068ec35be3348f3e4800302bb5d66dea16f", "22a0b00839dbe4ea0b002097d7b8ee2568e72450a3f4887b95f0c6b74af59adb39d46a37f5bbc07408f705d9e4b7bc6152f566af28820f2f0d45d385d6c419e7", "0862d9b8b8e9e2c3d89fb4fe5a8967ac2bac7547ae9d5555ff84877cf0018ebe16c518b9d9c10612f0544ae29195545e35d6aaf6181624654e78d144b6fc938d", "6504545623492d3bf08c52ed4261b94c305261735d53919f27b82617b0b48676d241a0ccb0318c2683a6ba2faab4803c3f16d0c6e715c6d8ff0d0bb96e19b2f1"],
    ]

    @Test func arithmetic() throws {
        for row in rows.map({ $0.map(hex) }) {
            let modulus = try #require(Modulus(row[0])), left = modulus.remainder(row[1]), right = try #require(modulus.number(row[3]))
            let results = [modulus.power(left, Modulus.limbs(row[2])), modulus.product(left, right), modulus.difference(left, right), modulus.sum(left, right)]
            for (result, expected) in zip(results, row[4...]) { #expect(modulus.bytes(result) == [UInt8](repeating: 0, count: modulus.byteCount - expected.count) + expected) }
        }
    }

    @Test func bounds() throws {
        #expect(Modulus([]) == nil && Modulus([0, 0]) == nil && Modulus([1]) == nil && Modulus([8]) == nil)
        let seven = try #require(Modulus([0, 7]))
        #expect(seven.bitCount == 3 && seven.byteCount == 1)
        #expect(seven.number([7]) == nil && seven.number([1, 0, 0, 0, 0, 0, 0, 0, 0]) == nil)
        #expect(seven.number([0, 0, 6]) == [6] && seven.number([]) == [0])
        #expect(seven.power([3], []) == [1] && seven.power([0], [2]) == [0])
        #expect(seven.difference([2], [2]) == [0] && seven.difference([2], [5]) == [4])
    }
}

@Suite struct ClientTests {
    private func client(user: String = "alice", password: String = "password123") -> SRPClient {
        let client = SRPClient()
        client.user = Array(user.utf8)
        #expect(client.setParameters(modulus: modulus, generator: [2], salt: salt, minimum: 512))
        #expect(client.setPassword(Array(password.utf8)))
        return client
    }

    @Test func exampleOfTheStandard() {
        let client = client()
        #expect(client.makePublicNumber(secret: secret) == clientNumber)
        #expect(client.makeKey(serverNumber) == hex("44ebb4ab646abbb123287f376db03fe0eeb929029c2ed935925c128cca3808a6f22d00add6bbae62"))
        #expect(client.makeProof() == hex("3f8c0bb98f75dd13108dc562915f0a86e23bde71"))
        #expect(client.accepts(hex("798a11464a8a0250847a6679b3bd993c9d43a2d8")))
        for index in 0..<20 {
            for bit in 0..<8 {
                var other = hex("798a11464a8a0250847a6679b3bd993c9d43a2d8")
                other[index] ^= 1 << UInt8(bit)
                #expect(!client.accepts(other))
            }
        }
        #expect(!client.accepts([]))
    }

    @Test func otherPasswords() {
        let client = client(password: "password124")
        _ = client.makePublicNumber(secret: secret)
        #expect(client.makeKey(serverNumber) != hex("44ebb4ab646abbb123287f376db03fe0eeb929029c2ed935925c128cca3808a6f22d00add6bbae62"))
        #expect(!client.accepts(hex("798a11464a8a0250847a6679b3bd993c9d43a2d8")))
    }

    @Test func stepsInTheWrongOrder() {
        let client = SRPClient()
        #expect(!client.setPassword([]) && client.makePublicNumber() == nil && client.makeKey([2]) == nil && client.makeProof() == nil && !client.accepts([UInt8](repeating: 0, count: 20)))
        #expect(client.setParameters(modulus: modulus, generator: [2], salt: [], minimum: 512))
        #expect(client.makePublicNumber() != nil)
        #expect(client.makeKey(serverNumber) == nil)
    }

    @Test func numbersThatGiveTheKeyAway() {
        let client = client()
        _ = client.makePublicNumber()
        #expect(client.makeKey(serverNumber) != nil)
        #expect(client.makeKey([0]) == nil && client.makeKey(modulus) == nil && client.makeKey([]) == nil)
        // There is no key any more.
        #expect(client.makeProof() == nil)
    }

    @Test func parameters() {
        let client = SRPClient()
        #expect(!client.setParameters(modulus: modulus, generator: [2], salt: [], minimum: 1025))
        #expect(!client.setParameters(modulus: Array(modulus.dropLast()) + [2], generator: [2], salt: [], minimum: 512))
        #expect(client.setParameters(modulus: [0] + modulus, generator: [2], salt: [], minimum: 1024))
    }

    @Test func secretsDiffer() {
        let client = client()
        #expect(client.makePublicNumber() != client.makePublicNumber())
    }

    @Test func exponents() {
        let most: UInt64 = .max
        #expect(SRPClient.exponent([1], [2], [3]) == [7, 0, 0])
        #expect(SRPClient.exponent([most, most], [most], [most]) == [0, most - 1, 1])
    }
}
