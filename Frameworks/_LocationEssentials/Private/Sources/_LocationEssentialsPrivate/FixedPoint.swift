#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// The number with that many decimal places, as C's `%.*f` writes it.
func fixed(_ value: Double, places: Int32) -> String {
    withVaList([places, value]) { arguments in
        var text = [CChar](repeating: 0, count: 400)
        vsnprintf(&text, text.count, "%.*f", arguments)
        return String(decoding: text.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }, as: UTF8.self)
    }
}
