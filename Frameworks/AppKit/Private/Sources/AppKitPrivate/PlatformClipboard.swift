import Foundation

// The general pasteboard and a platform's clipboard name their types
// differently: the pasteboard by uniform type identifier, the clipboard by
// MIME type. Only the types both know a name for cross between them.

/// The pasteboard types that have a MIME type a platform's clipboard knows, and back.
public enum PlatformClipboardTypes {
    private static let pairs: [(String, String)] = [
        ("public.utf8-plain-text", "text/plain;charset=utf-8"),
        ("public.html", "text/html"),
        ("public.rtf", "text/rtf"),
        ("public.png", "image/png"),
        ("public.tiff", "image/tiff"),
        ("public.jpeg", "image/jpeg"),
        ("public.file-url", "text/uri-list"),
        ("public.url", "text/x-moz-url"),
    ]

    /// The MIME type of a pasteboard type, or nil if there is none.
    public static func mimeType(forPasteboardType type: String) -> String? {
        pairs.first { $0.0 == type }?.1
    }

    /// The pasteboard type of a MIME type, or nil. Parameters other than the character set are ignored, and plain
    /// text in any spelling is UTF-8 text.
    public static func pasteboardType(forMIMEType mime: String) -> String? {
        let base = mime.split(separator: ";").first.map { $0.trimmingCharacters(in: .whitespaces).lowercased() } ?? ""
        if base == "text/plain" || base == "utf8_string" || base == "string" || base == "text" { return "public.utf8-plain-text" }
        return pairs.first { $0.1.split(separator: ";").first.map(String.init) == base }?.0
    }
}
