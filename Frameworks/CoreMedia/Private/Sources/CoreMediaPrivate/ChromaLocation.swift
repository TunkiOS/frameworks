/// The names of the numbers in which ITU-T H.264 and H.265 say where the chroma samples of a 4:2:0 picture are.
public enum ChromaLocation: Int, Sendable {
    case left, center, topLeft, top, bottomLeft, bottom
}
