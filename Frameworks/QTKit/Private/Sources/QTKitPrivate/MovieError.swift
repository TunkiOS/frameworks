/// Why a movie couldn't be opened, changed or written.
public enum MovieError: Error, Equatable, Sendable {
    /// There is no file, or it can't be read.
    case unreadable
    /// It isn't a movie, or not one the engine reads.
    case notAMovie
    /// The place to write to can't be written.
    case unwritable
    /// Nothing the movie has can go in a file of this type.
    case unsupportedType
    /// The engine has no codec to read what is in the movie, or to write what was asked for.
    case noCodec
    /// There is a file already where a new one was to go.
    case exists
    /// Whoever was asked said to stop.
    case cancelled
    /// There is no picture at the time asked for.
    case noPicture
    /// The movie or the track isn't there any more.
    case invalid

    /// The result code QuickTime's documentation gives for it.
    public var code: Int {
        switch self {
        case .unreadable: -43
        case .notAMovie: -2048
        case .unwritable: -61
        case .unsupportedType: -2004
        case .noCodec: -8961
        case .exists: -48
        case .cancelled: -128
        case .noPicture: -2054
        case .invalid: -2010
        }
    }

    public var text: String {
        switch self {
        case .unreadable: "The file could not be opened."
        case .notAMovie: "The file is not a movie that can be played."
        case .unwritable: "The movie could not be written."
        case .unsupportedType: "The movie cannot be written as that type of file."
        case .noCodec: "There is no codec for the movie or for the format asked for."
        case .exists: "There is already a file with that name."
        case .cancelled: "The operation was cancelled."
        case .noPicture: "The movie has no picture at that time."
        case .invalid: "The movie is not valid."
        }
    }
}
