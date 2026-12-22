/// The kinds of file the engine opens, by the ends of their names and by their uniform types.
public enum MovieFileTypes {
    /// Which kinds are asked for, with QTKit's values.
    public struct Options: OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let stillImages = Options(rawValue: 1)
        public static let translatable = Options(rawValue: 2)
        public static let aggressive = Options(rawValue: 4)
    }

    private struct Kind {
        var type: String
        var extensions: [String]
        var options: Options = []
    }

    private static let kinds = [
        Kind(type: "com.apple.quicktime-movie", extensions: ["mov", "qt", "mqv"]),
        Kind(type: "public.mpeg-4", extensions: ["mp4", "mpg4"]),
        Kind(type: "com.apple.m4v-video", extensions: ["m4v"]),
        Kind(type: "public.mpeg-4-audio", extensions: ["mp4a"]),
        Kind(type: "com.apple.m4a-audio", extensions: ["m4a", "m4b"]),
        Kind(type: "public.3gpp", extensions: ["3gp", "3gpp"]),
        Kind(type: "public.3gpp2", extensions: ["3g2", "3gp2"]),
        Kind(type: "public.mpeg", extensions: ["mpg", "mpeg", "m1v", "m2v", "vob"]),
        Kind(type: "public.mpeg-2-transport-stream", extensions: ["ts", "m2ts", "mts"]),
        Kind(type: "public.avi", extensions: ["avi"]),
        Kind(type: "public.dv-movie", extensions: ["dv", "dif"]),
        Kind(type: "public.mp3", extensions: ["mp3"]),
        Kind(type: "public.mp2", extensions: ["mp2", "m1a", "m2a", "mpa"]),
        Kind(type: "public.aac-audio", extensions: ["aac", "adts"]),
        Kind(type: "public.ac3-audio", extensions: ["ac3"]),
        Kind(type: "com.microsoft.waveform-audio", extensions: ["wav", "wave", "bwf"]),
        Kind(type: "public.aiff-audio", extensions: ["aif", "aiff"]),
        Kind(type: "public.aifc-audio", extensions: ["aifc"]),
        Kind(type: "public.au-audio", extensions: ["au", "snd"]),
        Kind(type: "com.apple.coreaudio-format", extensions: ["caf"]),
        Kind(type: "org.3gpp.adaptive-multi-rate-audio", extensions: ["amr"]),
        // One picture each, but for GIFs, which may move.
        Kind(type: "public.jpeg", extensions: ["jpg", "jpeg"], options: .stillImages),
        Kind(type: "public.png", extensions: ["png"], options: .stillImages),
        Kind(type: "public.tiff", extensions: ["tif", "tiff"], options: .stillImages),
        Kind(type: "com.microsoft.bmp", extensions: ["bmp"], options: .stillImages),
        Kind(type: "com.compuserve.gif", extensions: ["gif"], options: .stillImages),
        // Formats QuickTime itself needed an importer for, which made a new file.
        Kind(type: "com.adobe.flash.video", extensions: ["flv"], options: .translatable),
        Kind(type: "org.matroska.mkv", extensions: ["mkv"], options: .translatable),
        Kind(type: "org.webmproject.webm", extensions: ["webm"], options: .translatable),
        Kind(type: "com.microsoft.windows-media-wmv", extensions: ["wmv", "asf"], options: .translatable),
        Kind(type: "com.microsoft.windows-media-wma", extensions: ["wma"], options: .translatable),
        Kind(type: "org.xiph.ogg", extensions: ["ogg", "ogv", "oga"], options: .translatable),
        Kind(type: "org.xiph.flac", extensions: ["flac"], options: .translatable),
    ]

    private static func kinds(_ options: Options) -> [Kind] { kinds.filter { $0.options.isSubset(of: options) } }

    public static func extensions(_ options: Options) -> [String] { kinds(options).flatMap(\.extensions) }

    public static func uniformTypes(_ options: Options) -> [String] { kinds(options).map(\.type) }
}
