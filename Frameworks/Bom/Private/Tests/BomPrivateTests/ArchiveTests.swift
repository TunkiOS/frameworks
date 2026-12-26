import Foundation
import Testing
@testable import BomPrivate

private func bytes(_ base64: String) -> Data { Data(base64Encoded: base64)! }

private func expand(_ data: Data, limit: Int = 1 << 20) -> [UInt8]? {
    data.withUnsafeBytes { try? Inflate.expanded($0, limit: limit).data }
}

/// 400 lines of numbers, whose compressed form has its own codes.
private let numbers: [UInt8] = Array((0..<400).map { (index: Int) -> String in
    let letter = String(Array("abcdefghij")[index % 10])
    return "\(index) \(index * index) \(String(repeating: letter, count: index % 7))"
}.joined(separator: " ").utf8)

@Suite struct InflateTests {
    @Test func fixedCodes() {
        #expect(expand(bytes("y0jNyclXyECQAA==")) == Array("hello hello hello".utf8))
    }

    @Test func ownCodes() {
        let packed = bytes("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")
        #expect(expand(packed) == numbers)
        #expect(expand(packed, limit: numbers.count) == numbers)
        #expect(expand(packed, limit: numbers.count - 1) == nil)
        for length in stride(from: 0, to: packed.count - 1, by: 7) { #expect(expand(packed.prefix(length)) == nil) }
    }

    @Test func storedAndLongRuns() {
        #expect(expand(bytes("AQgA9/9hcyBpdCBpcw==")) == Array("as it is".utf8))
        #expect(expand(bytes("7cExAQAAAMKg9U9tCU+gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIC3AQ==")) == [UInt8](repeating: 0, count: 70000))
    }

    @Test func refusesWhatIsWrong() {
        #expect(expand(Data([0x07])) == nil)
        // Lengths that don't match.
        #expect(expand(Data([0x01, 1, 0, 0, 0, 65])) == nil)
        // A distance before the start.
        #expect(expand(Data([0x03, 0x02, 0x00])) == nil)
    }

    @Test func damagedDataEnds() {
        let packed = bytes("TZgLllwnDES3whJA4iOW48SO7dn/AnKLX08nPgfedIPgcUsqcsopFf77J1mq6d9/k6eZfv78Saf09ItPasla+k+f1JP39Ht90kh1phSp1/SX30RJX1+pZP7P6cePH6kwrDEwHxqpVA3PJxVn6DWJ5ilMNDtBMI3m0bTWNEsqI1nM9OfPn1QiuTERH75OFJqNT7Kc6p5QczJfrSUxUqrBfMk8NdNciV+3sVak5fSzpGQ99XHWlGykYWtCzWmRBoMkngSDfiXPaa65kpc0+1obYbFi22tLztJynLUlZ2ml7V1kWm/sA/NqD4ux5t/JB7vRNWPy0BatJSafbIftJbI8tuQuMRFI6bG3ldkrsw/eQKrMHLwQXpw21DVrquxp3itNlW0tZa80VXbW8lkpW8U+5b27zM4oVjO72DJbpZlTK2xU1qxsJ9uU13pTczYp7+WmVtmpc2Y4NI3tuufmv8QuOCtlzKEXycyp8Updh+dvarzRug7QV+qZ/TnLTeyxj3OI/uGlsUv3GP2burNRbJ5OYM3s56/UGzuyZk29syfrHP3mDbMr+yT9ST3Yi3OW/iZ+X8c9TV9pcJz0jtMoLL+Ki2EsPxYbg9PktvkYnKc6DiKjscJHCU/bGB9QBgvkV5wmVhfCZUwWUxcxkYn/IMMW9NYPM2HEbReacAKPRw2jjMzqUjQCXNxEJ765wAnOceubnOAUj3rQYYAx7bIzMzN+4JmFOQkhTWP8LnymM2xd/MzKUL4Bmo3fXoKYkiEvQnPwzfwYmsHfOS1pTtpZFGlG/m2QCo/AJ2+WaPGv5kNTycKp58sTfxJe5RFVMkgVRaLv0TTJE22wAqbFFT+g0/smqzBYKRGHrSK9srcH9CVabo+vIuWyxv7RJBobUi6NLoTnogzGodgOZ2KseG2HtFIW4nFZY3L60x5tBTkrtfDWGTFLAxZxks7CS1jMIRt0IjZ1BIg8FDvcFcYqzcclj3Dp9w97BY0rLYZEFoVjKmkcbSLpHotAPdImbQaLS3PmpbAgd2WUfjks0rxR7ZFYpHtDi9TSaU6pHm0iicOj6JdCbSKLlC9GP0wWqd/M9VJZpIDT7XFZpIJTuqDNoqlXSCToH4enLzoLGmi51s2n8o3l4YfQIi0sT5G0t/S9PEqLNLHosGmraU4pIm3U0HRAFYUUcUuitkWqaJFvjpMyeskvzUkdveZPppNCOvuoZNeksTvfsVdW3XfKQx+t9nqyHhqJWPab+NBJaxaXX6JVqvwQrFdkTYDTJBo0RhTzlmm3lXOTNst4VZvkgmLasMsyR4Bua5fmgnLaiHg8k3uQfDPxwHgWkisiQTdJ1YdptNOm1cM0+mmzxWUaDQUce0yjoySK8WF6KHP0xTRPPc+xmEZFySC2mUZJeXVxmEZN3XK9TKOopJgP0+yX2+gfplFW97LWgKy6KzX81OGkHW0zja56fUyjrSA9L9Poq9fZH9NorDevH6YZ0NtY72Eqn5XNNApLxovNNCqLLvTDNEpLpquXadQWov0xjeJ6fMunKplAd50lJNdDafiPuCAnWt5Mo7kkhLyZtrwqpcu0TjRCmy/T1An0Iz+mDfGtRUWCoEpSKDFtWSl2R0KHJMvZ3UxDG72oh2lDeKtbv0xrKL4aj2lwVLUmpqlMaKrkIRIkF4hXnheiVDG+y0V6BNLGPEwbwksqf0wrC9Xe22PaEN86VJDRJJrRpLtim/ZcWV91kGrFw7Spgoyoh2lTITktLtOG9NY57DEtElrWQV3Va1sHl0iQ3EYaWkwbottK24WlFIPejMO08Zio6qtnkV6++q2kRXybq+ClSSniYbuwpRapFru29VWMtFPeIrutPaaVEyF6viIX6YXa/qlzEd+G9qvURXfbUO75kj6pYt5Mi+YWeRee9AgEUg7TnAAqnFwv01KdNps/pg3xZSAxjbjRbNJd2iMJjcW0Ibodgd1Mi4TOkT1Mo7kq2R/ThvR2z/kxjSzyQL+m6auiEtNkbtptVQx0iKLdelgeo7d2/AxdYum5XqYN6dVRekyjq9Rj2gGVwjINi2njxXCmV8UgwU1CejNtyG6f1+okkcBbmJdpFJkazj5MG+I7st4iTSq4ssyPxJp2rIqBDhWcHfujQlyG5TGN8A6v9TGN9FISxodpxHdUnUSaVJBNJ/SXFF/14mGaR4jlOEwju6NfU6RcQDVp8ZhGeseI+mEa8R2LpqQ8NWLZJKUMCs9mm2lEN/KxSUmDRe7tMo3wRvnGNNIbZcwP04hvmBSBZtCUUvxdRjF8myYSTJZlu0yrsK3XNCk1UTVbf0yryG1RP0yr1O1SNSUuiumdp+XYqFjKZhrRjTgWih6BROTLNMIbs+bLNAdVxvHDtPOnmaXMyn0U3lJY3COSO8s2VEmGTEl0M+3I7nyGSgmSbr9mnL7KbquPaUd8Z1V2UQalYF/2iqSZZVyviZWLPfaKHoHo9Bwni/DOMfvzskjvjDY/bhbxJY8vP0uQcypzEonq3Zy326IXKvGLHV+rWldqebB2Fbz5W65WxUfVn+sD21X6Zleupy0/UJcDW9cBdOaqHOg1uYFT9dLtcgR2TJjyv/rzmnseKLDR4vGtUfEKEjrKgLx8/CLcVf3muX0ZPVuWYxe/dF3d68xUTMhEtOv6eSCLYt8wV6VXxHbXRHIqvryaig8ZC1t1BD05lXrcGvVGXpcJl3VXFUyRd68CVK3oweyPdtedgG4HQEXvFeuhuX+plJHtOEncq+KZY5fCdIeMyPVwMuYyI+XeD6jy0YPID3p0d91siHpv20FJmunIPfnM+2apyUDV4+foykM1v9dM3nQ/0j8lutw7D8bnyomaShamrhU1xRVlXT95U0yxfZ3uD9YFy+Ffaomjua6OvsnS5HchBUh6MD6XUrqXKLqn0Dvqsnfb39GRu/O5L6i8y9zV4+5Uzsnz1HtRJZHC9pR3WeXote57vinBUGyjr1M3FFf4urjyoZjmdnn0FM+Mc4HlCDaO6F1iyfxhi/xdZDmyzUkqn8ssH7pfslgcDVlO7/tSK5bprEcTQrazlXu5FTKebb77LaQb59Q/V1yMh3Oq3265QrHFFoZQXDH3XVcopjnudVfITrV74xW68irX8VG35nUF9lEGRJwH8bn6os6Vx+pL46YscV3ej44McbN9B8a7ksW6aV83JHTj3oQ5Ql5U5jxlmAos6uc+zKdimzrS/wM=")
        for index in 0..<min(packed.count, 400) {
            var other = packed
            other[index] ^= 0x55
            _ = expand(other)
        }
    }

    @Test func gzip() {
        let named = bytes("H4sICAAAAAAC/25hbWUAq8osKEhNAQBXaMLiBgAAAA==")
        #expect(named.withUnsafeBytes(Inflate.gunzipped) == Array("zipped".utf8))
        #expect(Data("not that at all, whatever".utf8).withUnsafeBytes(Inflate.gunzipped) == nil)
    }
}

@Suite struct ArchiveTests {
    private func items(_ data: Data) throws -> [(ArchiveItem, String)] {
        try data.withUnsafeBytes { data in
            guard let format = ArchiveReader.format(of: data) else { throw ArchiveError(message: "no archive") }
            var reader = try ArchiveReader(data, format), all: [(ArchiveItem, String)] = []
            while let item = try reader.next() { all.append((item, String(decoding: try reader.contents(item), as: UTF8.self))) }
            return all
        }
    }

    /// One whose sizes follow the data, as programs write that can't go back.
    private let streamed = bytes("UEsDBBQACAAIAKMgQyoAAAAAAAAAAAAAAAAHAAAAb25lLnR4dMvPS1XIHwYYAFBLBwi+BWCYCQAAAMgAAABQSwMEFAAIAAgAoyBDKgAAAAAAAAAAAAAAAAkAAABkL3R3by50eHQrKc9XKBkGGABQSwcIKn9n6QkAAADIAAAAUEsBAhQDFAAIAAgAoyBDKr4FYJgJAAAAyAAAAAcAAAAAAAAAAAAAAIABAAAAAG9uZS50eHRQSwECFAMUAAgACACjIEMqKn9n6QkAAADIAAAACQAAAAAAAAAAAAAAgAE+AAAAZC90d28udHh0UEsFBgAAAAACAAIAbAAAAH4AAAAAAA==")

    @Test func sizesAfterTheData() throws {
        let all = try items(streamed)
        #expect(all.map(\.0.name) == ["one.txt", "d/two.txt"])
        #expect(all.map(\.1) == [String(repeating: "one ", count: 50), String(repeating: "two ", count: 50)])
        #expect(all.map(\.0.size) == [200, 200])
        #expect(all.allSatisfy { $0.0.kind == .file })
    }

    @Test func withoutADirectory() throws {
        // The sizes are found by reading, until the end is missing.
        let place = try #require(streamed.range(of: Data([0x50, 0x4B, 1, 2]))?.lowerBound)
        let cut = Data(streamed.prefix(place))
        try cut.withUnsafeBytes { data in
            var reader = try ArchiveReader(data, .zip)
            #expect(try reader.next()?.size == 200)
            #expect(try reader.next()?.name == "d/two.txt")
            #expect(throws: ArchiveError(message: "Couldn't read pkzip signature.")) { try reader.next() }
        }
    }

    @Test func damagedArchivesEnd() {
        for index in streamed.indices {
            for change: UInt8 in [0xFF, 0x80, 0x01] {
                var other = streamed
                other[index] ^= change
                _ = try? items(other)
            }
        }
        for length in 0..<streamed.count { _ = try? items(streamed.prefix(length)) }
    }

    @Test func newerCPIO() throws {
        let all = try items(bytes("MDcwNzAxMDAwMDAwMDEwMDAwNDFlZDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMTNhN2I4MzcyMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAyMDAwMDAwMDBkADA3MDcwMTAwMDAwMDAxMDAwMDgxYTAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDEzYTdiODM3MjAwMDAwMDAzMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwNDAwMDAwMDAwZC9mAAAAYWJjADA3MDcwMTAwMDAwMDAxMDAwMGExZmYwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDEzYTdiODM3MjAwMDAwMDAxMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwNDAwMDAwMDAwZC9sAAAAZgAAADA3MDcwMTAwMDAwMDAxMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDEzYTdiODM3MjAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwYjAwMDAwMDAwVFJBSUxFUiEhIQAAAAA="))
        #expect(all.map(\.0.name) == ["d", "d/f", "d/l"])
        #expect(all.map(\.0.kind) == [.directory, .file, .link])
        #expect(all.map(\.1) == ["", "abc", "f"])
        #expect(all[1].0.mode == 0o640 && all[1].0.modified == 981_173_106)
    }

    @Test func knowsItsFormats() {
        #expect(Data("070707".utf8).withUnsafeBytes(ArchiveReader.format) == .cpio)
        #expect(Data("PK".utf8).withUnsafeBytes(ArchiveReader.format) == nil)
        #expect(Data().withUnsafeBytes(ArchiveReader.format) == nil)
    }
}
