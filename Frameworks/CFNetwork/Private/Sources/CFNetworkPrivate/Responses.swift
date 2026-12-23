import Foundation

/// What the fields of a response say about its body.
public enum ResponseInfo {
    /// Content-Type's type and character set, both in lower case.
    public static func contentType(_ field: String?) -> (type: String?, charset: String?) {
        guard let field else { return (nil, nil) }
        let pieces = HTTPHeaders.split(field, by: ";")
        // Some servers send the field twice, and the first is taken.
        let type = pieces[0].split(separator: ",").first.map(HTTPHeaders.trimmed)?.lowercased()
        // QUIRK: a character set keeps its quotes, and isn't seen when there are spaces around the equals sign. Observed with
        // NSHTTPURLResponse on macOS 27.0; `contentTypes()` in the private tests pins it.
        let charset = pieces.dropFirst().first { $0.lowercased().hasPrefix("charset=") }.map { $0.dropFirst(8).lowercased() }
        return (type?.isEmpty == false ? type : nil, charset?.isEmpty == false && charset?.first != " " ? charset : nil)
    }

    /// Content-Length, or -1 when it isn't known.
    public static func contentLength(_ field: String?) -> Int64 {
        guard let field else { return -1 }
        let text = HTTPHeaders.trimmed(field)
        guard !text.hasPrefix("-") else { return -1 }
        return Int64(text.prefix { ("0"..."9").contains($0) }) ?? 0
    }

    /// The file name Content-Disposition gives, safe to use in a directory.
    public static func filename(disposition field: String?) -> String? {
        guard let field else { return nil }
        var plain: String?, extended: String?
        for piece in HTTPHeaders.split(field, by: ";").dropFirst() {
            let halves = piece.split(separator: "=", maxSplits: 1).map(HTTPHeaders.trimmed)
            guard halves.count == 2 else { continue }
            switch halves[0].lowercased() {
            case "filename": plain = plain ?? HTTPHeaders.unquoted(halves[1])
            case "filename*": extended = extended ?? decoded(HTTPHeaders.unquoted(halves[1]))
            default: break
            }
        }
        return (extended ?? plain).flatMap(safe)
    }

    /// RFC 8187's value: a character set, a language, and percent escapes.
    private static func decoded(_ value: String) -> String? {
        let parts = value.split(separator: "'", maxSplits: 2, omittingEmptySubsequences: false)
        guard parts.count == 3 else { return nil }
        let bytes = PercentEscapes.bytes(String(parts[2]))
        return parts[0].lowercased() == "utf-8" ? String(decoding: bytes, as: UTF8.self) : String(bytes: bytes, encoding: .isoLatin1)
    }

    private static func safe(_ name: String) -> String? {
        let name = String(String(name.map { $0 == "/" || $0 == "\0" ? "_" : $0 }).drop { $0 == "." })
        return name.isEmpty ? nil : name
    }

    /// The name to save a response as: the one its fields give, else the last part of the URL's path, with an extension for its type.
    public static func suggestedFilename(disposition: String?, url: URL?, mimeType: String?) -> String {
        var name = filename(disposition: disposition)
        if name == nil, let url, !url.path.isEmpty {
            let last = url.lastPathComponent
            name = last.isEmpty || last == "/" ? url.host : safe(last)
        }
        let result = name ?? "Unknown"
        guard let type = mimeType?.lowercased(), let extensions = extensions[type] else { return result }
        let current = result.contains(".") ? result.split(separator: ".").last?.lowercased() : nil
        return current.map(extensions.contains) == true ? result : result + "." + extensions[0]
    }

    /// The type of a file by its extension.
    public static func mimeType(pathExtension: String) -> String? {
        let name = pathExtension.lowercased()
        return extensions.filter { $0.value.contains(name) }.keys.min()
    }

    /// The type of a body whose response doesn't give one, from how it begins.
    public static func sniffedType(_ body: Data) -> String {
        for (start, type) in signatures where body.starts(with: start) { return type }
        let bytes = body.prefix(512)
        if bytes.contains(where: { $0 < 9 || $0 == 11 || (14..<27).contains($0) || (28..<32).contains($0) }) { return "application/octet-stream" }
        let text = String(decoding: bytes, as: UTF8.self).drop { $0.isWhitespace }.lowercased()
        if text.hasPrefix("<?xml") { return "text/xml" }
        return ["<!doctype html", "<html", "<head", "<body", "<script", "<title", "<!--"].contains(where: text.hasPrefix) ? "text/html" : "text/plain"
    }
    private static let signatures: [([UInt8], String)] = [
        ([0x89, 0x50, 0x4e, 0x47, 13, 10, 26, 10], "image/png"), (Array("GIF8".utf8), "image/gif"), ([0xff, 0xd8, 0xff], "image/jpeg"),
        (Array("%PDF-".utf8), "application/pdf"), ([0x50, 0x4b, 3, 4], "application/zip"), ([0x1f, 0x8b], "application/gzip"),
    ]

    /// The usual extensions of the types the web uses, the first being the one to add.
    private static let extensions: [String: [String]] = [
        "text/plain": ["txt", "text", "log"], "text/html": ["html", "htm"], "text/css": ["css"], "text/csv": ["csv"], "text/xml": ["xml"],
        "text/javascript": ["js", "mjs"], "text/rtf": ["rtf"], "text/calendar": ["ics"], "text/vcard": ["vcf"],
        "application/json": ["json"], "application/pdf": ["pdf"], "application/zip": ["zip"], "application/gzip": ["gz"],
        "application/xhtml+xml": ["xhtml"], "application/x-tar": ["tar"], "application/wasm": ["wasm"], "application/x-plist": ["plist"],
        "image/png": ["png"], "image/jpeg": ["jpeg", "jpg", "jpe"], "image/gif": ["gif"], "image/webp": ["webp"], "image/svg+xml": ["svg"],
        "image/tiff": ["tiff", "tif"], "image/bmp": ["bmp"], "image/heic": ["heic"], "image/x-icon": ["ico"],
        "audio/mpeg": ["mp3"], "audio/mp4": ["m4a"], "audio/wav": ["wav"], "audio/aac": ["aac"], "audio/ogg": ["ogg"],
        "video/mp4": ["mp4", "m4v"], "video/quicktime": ["mov", "qt"], "video/webm": ["webm"], "video/mpeg": ["mpg", "mpeg"],
        "font/ttf": ["ttf"], "font/otf": ["otf"], "font/woff": ["woff"], "font/woff2": ["woff2"],
    ]

    /// The words for a status, as they were observed with +[NSHTTPURLResponse localizedStringForStatusCode:] on macOS 27.0.
    public static func text(status: Int) -> String {
        if let text = statuses[status] { return text }
        switch status {
        case 100..<200: return "informational"
        case 200..<300: return "success"
        case 300..<400: return "redirected"
        case 400..<500: return "client error"
        default: return status < 600 ? "server error" : ""
        }
    }

    private static let statuses: [Int: String] = [
        100: "continue", 101: "switching protocols", 200: "no error", 201: "created", 202: "accepted", 203: "non-authoritative information",
        204: "no content", 205: "reset content", 206: "partial content", 300: "multiple choices", 301: "moved permanently", 302: "found",
        303: "see other", 304: "not modified", 305: "needs proxy", 307: "temporarily redirected", 400: "bad request", 401: "unauthorized",
        402: "payment required", 403: "forbidden", 404: "not found", 405: "method not allowed", 406: "unacceptable",
        407: "proxy authentication required", 408: "request timed out", 409: "conflict", 410: "no longer exists", 411: "length required",
        412: "precondition failed", 413: "request too large", 414: "requested URL too long", 415: "unsupported media type",
        416: "requested range not satisfiable", 417: "expectation failed", 500: "internal server error", 501: "unimplemented",
        502: "bad gateway", 503: "service unavailable", 504: "gateway timed out", 505: "unsupported version",
    ]
}

/// Percent escapes, as bytes: they may not be UTF-8.
enum PercentEscapes {
    static func bytes(_ text: String) -> [UInt8] {
        var result: [UInt8] = [], rest = Array(text.utf8)[...]
        while let byte = rest.popFirst() {
            if byte == 37, rest.count >= 2, let value = hex(rest[rest.startIndex], rest[rest.startIndex + 1]) {
                result.append(value)
                rest = rest.dropFirst(2)
            } else { result.append(byte) }
        }
        return result
    }
    private static func hex(_ high: UInt8, _ low: UInt8) -> UInt8? {
        guard let high = digit(high), let low = digit(low) else { return nil }
        return high << 4 | low
    }
    static func digit(_ byte: UInt8) -> UInt8? {
        switch byte {
        case 48...57: return byte - 48
        case 65...70: return byte - 55
        case 97...102: return byte - 87
        default: return nil
        }
    }
}

/// The type, character set and data of a data: URL (RFC 2397).
public struct DataURL: Equatable, Sendable {
    public var mimeType = "text/plain"
    public var charset: String?
    public var data: Data

    /// Fails for a URL with no comma, or with base-64 that can't be read.
    public init?(_ url: String) {
        guard url.lowercased().hasPrefix("data:"), let comma = url.firstIndex(of: ",") else { return nil }
        let parts = url[url.index(url.startIndex, offsetBy: 5)..<comma].split(separator: ";", omittingEmptySubsequences: false).map(HTTPHeaders.trimmed)
        if parts[0].contains("/") { mimeType = parts[0].lowercased() }
        charset = parts.dropFirst().first { $0.lowercased().hasPrefix("charset=") }.map { String($0.dropFirst(8)) }
        let text = url[url.index(after: comma)...].prefix { $0 != "#" }
        let bytes = PercentEscapes.bytes(String(text))
        guard parts.dropFirst().last?.lowercased() == "base64" else { data = Data(bytes); return }
        guard let decoded = Data(base64Encoded: Data(bytes), options: .ignoreUnknownCharacters), !decoded.isEmpty || bytes.isEmpty else { return nil }
        data = decoded
    }
}
