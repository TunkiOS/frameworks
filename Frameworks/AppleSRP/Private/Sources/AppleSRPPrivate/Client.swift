/// The client's side of SRP-6a ([RFC 5054](https://www.rfc-editor.org/rfc/rfc5054), [RFC 2945](https://www.rfc-editor.org/rfc/rfc2945)): signing in
/// with a password that the other side can check and never sees.
///
/// With H for SHA-1, | for one after another, and PAD for zeros in front up to the length of the modulus N:
///
///     k  = H(N | PAD(g))              x  = H(salt | H(user ":" password))
///     A  = g^a                        u  = H(PAD(A) | PAD(B))
///     S  = (B - k g^x)^(a + u x)      K  = H(S | 0) | H(S | 1), with counters of 32 bits
///     M1 = H(H(N) ^ H(g) | H(user) | salt | A | B | K)
///     M2 = H(A | M1 | K)
///
/// QUIRK: RFC 5054 leaves the key and the proofs to others, and RFC 2945's key is another one. The key here, that S and A have no zeros in front in
/// it and in M1 and M2, that B is as it was sent, and that N and g are hashed for M1 as they were given, zeros in front included, was observed on
/// macOS 27.0 by signing in with `SRP6a_client_method` to a server made for that. Pinned by Tests/main.m.
public final class SRPClient {
    public static let keyLength = 40

    public var user: [UInt8] = []
    private var modulus: Modulus?
    private var generator: Modulus.Limbs = [], givenModulus: [UInt8] = [], givenGenerator: [UInt8] = [], salt: [UInt8] = []
    private var secret: Modulus.Limbs = [], publicNumber: Modulus.Limbs = [], password: [UInt8]?
    private var peer: [UInt8] = [], key: [UInt8]?, proof: [UInt8]?

    public init() {}

    deinit { for index in secret.indices { secret[index] = 0 } }

    /// What the server gives. Refuses a modulus with fewer bits than `minimum`, or an even one, with which the protocol makes no sense.
    public func setParameters(modulus bytes: [UInt8], generator: [UInt8], salt: [UInt8], minimum: Int) -> Bool {
        guard let modulus = Modulus(bytes), modulus.bitCount >= minimum else { return false }
        self.modulus = modulus
        self.generator = modulus.remainder(generator)
        (givenModulus, givenGenerator, self.salt) = (bytes, generator, salt)
        (secret, publicNumber, password, key, proof) = ([], [], nil, nil, nil)
        return true
    }

    /// The user and the salt have to be there.
    public func setPassword(_ password: [UInt8]) -> Bool {
        guard modulus != nil else { return false }
        self.password = sha1(salt, sha1(user, [0x3A], password))
        return true
    }

    /// Makes a secret, and gives the number that is sent for it.
    public func makePublicNumber() -> [UInt8]? {
        var random = SystemRandomNumberGenerator()
        return makePublicNumber(secret: (0..<4).map { _ in random.next() })
    }

    func makePublicNumber(secret: Modulus.Limbs) -> [UInt8]? {
        guard let modulus else { return nil }
        self.secret = secret
        publicNumber = modulus.power(generator, secret)
        (key, proof) = (nil, nil)
        return Self.short(modulus.bytes(publicNumber))
    }

    private static func short(_ bytes: [UInt8]) -> [UInt8] { Array(bytes.drop { $0 == 0 }) }

    /// The key, from the number that the server sent.
    public func makeKey(_ peer: [UInt8]) -> [UInt8]? {
        (key, proof) = (nil, nil)
        // With a multiple of the modulus, a server would have the key without knowing the password's verifier.
        guard let modulus, let password, !secret.isEmpty, let number = modulus.number(peer), number.contains(where: { $0 != 0 }) else { return nil }
        let k = sha1(modulus.bytes(modulus.limbs), modulus.bytes(generator)), u = sha1(modulus.bytes(publicNumber), modulus.bytes(number))
        guard u.contains(where: { $0 != 0 }) else { return nil }
        let x = Self.fixed(password), verifier = modulus.power(generator, x)
        let base = modulus.difference(number, modulus.product(modulus.remainder(k), verifier))
        let shared = Self.short(modulus.bytes(modulus.power(base, Self.exponent(secret, Self.fixed(u), x))))
        let made = sha1(shared, [0, 0, 0, 0]) + sha1(shared, [0, 0, 0, 1])
        (self.peer, key) = (peer, made)
        return made
    }

    /// The three limbs of a hash.
    private static func fixed(_ hash: [UInt8]) -> Modulus.Limbs {
        let limbs = Modulus.limbs(hash)
        return limbs + Modulus.Limbs(repeating: 0, count: 3 - limbs.count)
    }

    /// a + u x, as a number of its own rather than one below the modulus.
    static func exponent(_ a: Modulus.Limbs, _ u: Modulus.Limbs, _ x: Modulus.Limbs) -> Modulus.Limbs {
        var out = Modulus.Limbs(repeating: 0, count: max(a.count, u.count + x.count) + 1)
        for index in a.indices { out[index] = a[index] }
        for (place, factor) in u.enumerated() {
            var carry: UInt64 = 0
            for index in 0..<(out.count - place) {
                let product = factor.multipliedFullWidth(by: index < x.count ? x[index] : 0)
                let (first, one) = out[place + index].addingReportingOverflow(product.low)
                let (second, two) = first.addingReportingOverflow(carry)
                out[place + index] = second
                carry = product.high &+ (one ? 1 : 0) &+ (two ? 1 : 0)
            }
        }
        return out
    }

    /// The proof that this side has the key.
    public func makeProof() -> [UInt8]? {
        guard let modulus, let key else { return nil }
        let group = zip(sha1(givenModulus), sha1(givenGenerator)).map { $0 ^ $1 }
        proof = sha1(group, sha1(user), salt, Self.short(modulus.bytes(publicNumber)), peer, key)
        return proof
    }

    /// Whether the other side has the key too.
    public func accepts(_ answer: [UInt8]) -> Bool {
        guard let modulus, let key, let proof = proof ?? makeProof(), answer.count == 20 else { return false }
        let right = sha1(Self.short(modulus.bytes(publicNumber)), proof, key)
        return zip(right, answer).reduce(0) { $0 | ($1.0 ^ $1.1) } == 0
    }
}
