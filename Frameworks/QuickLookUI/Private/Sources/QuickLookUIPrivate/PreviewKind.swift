/// How a file is shown.
@frozen public enum PreviewKind: Int, Sendable {
    /// Its icon, its name and its size.
    case icon
    case image, pdf, text, richText

    /// The kind for a type, of which `conforms` says whether it is one of another type, given its identifier.
    public init(conforms: (String) -> Bool) {
        // Rich text and drawings are text and pictures of a kind that has to be asked for first.
        if conforms("com.adobe.pdf") {
            self = .pdf
        } else if conforms("public.image") {
            self = .image
        } else if conforms("public.rtf") {
            self = .richText
        } else if conforms("public.text") {
            self = .text
        } else {
            self = .icon
        }
    }
}
