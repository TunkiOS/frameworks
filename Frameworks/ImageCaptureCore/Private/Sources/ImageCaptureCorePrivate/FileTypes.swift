/// The uniform type identifiers of the files that cameras have.
public enum FileTypes {
    public static let folder = "public.folder"
    private static let rawImage = "public.camera-raw-image"

    private static let byExtension: [String: String] = [
        "jpg": "public.jpeg", "jpeg": "public.jpeg", "jpe": "public.jpeg", "thm": "public.jpeg", "png": "public.png", "gif": "com.compuserve.gif",
        "tif": "public.tiff", "tiff": "public.tiff", "heic": "public.heic", "heif": "public.heif", "bmp": "com.microsoft.bmp",
        "dng": "com.adobe.raw-image", "cr2": rawImage, "cr3": rawImage, "crw": rawImage, "nef": rawImage, "nrw": rawImage, "arw": rawImage,
        "orf": rawImage, "rw2": rawImage, "raf": rawImage, "pef": rawImage, "srw": rawImage,
        "mov": "com.apple.quicktime-movie", "mp4": "public.mpeg-4", "m4v": "com.apple.m4v-video", "avi": "public.avi", "mpg": "public.mpeg",
        "mpeg": "public.mpeg", "3gp": "public.3gpp", "mts": "public.avchd-mpeg-2-transport-stream",
        "mp3": "public.mp3", "wav": "com.microsoft.waveform-audio", "m4a": "public.mpeg-4-audio", "aac": "public.aac-audio",
        "txt": "public.plain-text", "xml": "public.xml",
    ]

    /// The types that aren't images, movies or sound.
    private static let documents: Set = ["public.plain-text", "public.xml", "public.data", folder]

    /// The type of a file, by its name and then by the MIME type the camera gives.
    public static func type(name: String, mime: String) -> String {
        if let dot = name.lastIndex(of: "."), let type = byExtension[name[name.index(after: dot)...].lowercased()] { return type }
        return switch mime.prefix(6) {
        case "image/": "public.image"
        case "video/": "public.movie"
        case "audio/": "public.audio"
        default: "public.data"
        }
    }

    public static func isMedia(_ type: String) -> Bool { !documents.contains(type) }
    public static func isRaw(_ type: String) -> Bool { type == rawImage || type == "com.adobe.raw-image" }
}
