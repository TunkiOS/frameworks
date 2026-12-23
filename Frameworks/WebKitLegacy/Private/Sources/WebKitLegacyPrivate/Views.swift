/// The size of a view's text, which grows and shrinks by a fifth.
///
/// QUIRK: it stops growing before three times the size, and shrinking after half of it. Observed on macOS 27.0 with WebView; `textScale`
/// pins it.
public enum TextScale {
    private static let step: Float = 1.2

    public static func larger(_ scale: Float) -> Float? { scale * step <= 3 ? scale * step : nil }
    public static func smaller(_ scale: Float) -> Float? { scale / step > 0.5 ? scale / step : nil }
}

/// What a view can show.
public enum ContentTypes {
    /// The types that are pages, or that pages have in them.
    public static let page = [
        "application/ecmascript", "application/javascript", "application/json", "application/rss+xml", "application/atom+xml", "application/x-javascript",
        "application/x-webarchive", "application/xhtml+xml", "application/xml", "image/bmp", "image/gif", "image/jpeg", "image/png", "image/svg+xml", "image/tiff",
        "image/x-icon", "multipart/x-mixed-replace", "text/css", "text/html", "text/javascript", "text/plain", "text/xml",
    ]
    /// Text for other programs.
    private static let foreign: Set = ["text/calendar", "text/vcard", "text/x-calendar", "text/x-vcard", "text/x-vcalendar", "text/directory", "text/ldif", "text/qif", "text/x-qif", "text/x-csv", "text/rtf"]

    public static func isShown(_ type: String, pageTypes: Set<String>) -> Bool {
        let type = type.lowercased()
        return type == "application/pdf" || pageTypes.contains(type) || type.hasPrefix("text/") && type != "text/" && !foreign.contains(type)
    }
    /// QUIRK: any text is, and capitals count. Observed on macOS 27.0 with WebView; `types` pins it.
    public static func isPage(_ type: String, pageTypes: Set<String>) -> Bool { pageTypes.contains(type) || type.hasPrefix("text/") }
}
