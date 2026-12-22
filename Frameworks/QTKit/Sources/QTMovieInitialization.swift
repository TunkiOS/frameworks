import AppKit
import QTKitPrivate

private enum Source: Int { case file, url, reference, pasteboard, data, attributes }

/// The class goes as an object: a Swift metatype isn't the pointer Objective-C knows it by.
@_silgen_name("QTKitMakeMovie")
private func makeMovie(_ type: AnyObject, _ source: Int, _ value: AnyObject?, _ error: UnsafeMutablePointer<Unmanaged<NSError>?>?) -> Unmanaged<QTMovie>?

/// Makes a movie of a class with one of its initializers.
private func make(_ type: AnyClass, _ source: Source, _ value: AnyObject?) throws -> Any {
    var error: Unmanaged<NSError>?
    if let movie = makeMovie(type as AnyObject, source.rawValue, value, &error) { return movie.takeRetainedValue() }
    throw error?.takeUnretainedValue() ?? MovieError.notAMovie.error
}

private let fileNames = NSPasteboard.PasteboardType("NSFilenamesPboardType")
private let movieData = NSPasteboard.PasteboardType(QTMoviePasteboardType)

extension MovieLocation {
    /// What a data reference refers to.
    fileprivate init?(_ reference: QTDataReference) {
        if let data = reference.referenceData() {
            self = .data(data, name: reference.name() ?? "")
        } else if let path = reference.referenceFile() {
            self = .file(path, offset: 0)
        } else if let url = reference.referenceURL() {
            self.init(url)
        } else {
            return nil
        }
    }

    /// The movie on a pasteboard: its data, or the first of the files or addresses there.
    init?(_ pasteboard: NSPasteboard) {
        if let data = pasteboard.data(forType: movieData) {
            self = .data(data, name: "")
        } else if let path = (pasteboard.propertyList(forType: fileNames) as? [String])?.first {
            self = .file(path, offset: 0)
        } else if let url = (pasteboard.readObjects(forClasses: [NSURL.self]) as? [URL])?.first {
            self.init(url)
        } else {
            return nil
        }
    }

    fileprivate var origin: MovieOrigin {
        switch self {
        case .file(let path, _): MovieOrigin(path: path)
        case .url(let url): MovieOrigin(url: url)
        case .data: MovieOrigin()
        }
    }
}

@objc(QTMovie_Initialization) @implementation
extension QTMovie {
    // MARK: What can be opened

    /// Whether the pasteboard has something a movie can be made from. It isn't opened to see.
    @objc(canInitWithPasteboard:)
    class func canInit(with pasteboard: NSPasteboard) -> Bool {
        if pasteboard.availableType(from: [movieData]) != nil { return true }
        guard case .file(let path, _)? = MovieLocation(pasteboard) else { return MovieLocation(pasteboard) != nil }
        return canInit(withFile: path)
    }

    /// Whether the engine can open the file, which it tries.
    @objc(canInitWithFile:)
    class func canInit(withFile fileName: String) -> Bool { OpenedMovie.canOpen(.file(fileName, offset: 0)) }

    /// Whether the address can be opened. One that isn't a file's is judged by the end of its
    /// name, or taken when it has none, rather than waiting for the network.
    @objc(canInitWithURL:)
    class func canInit(with url: URL) -> Bool {
        if url.isFileURL { return canInit(withFile: url.path) }
        guard let scheme = url.scheme?.lowercased(), ["http", "https", "rtsp", "rtmp", "ftp"].contains(scheme) else { return false }
        return url.pathExtension.isEmpty || MovieFileTypes.extensions(.all).contains(url.pathExtension.lowercased()) || url.pathExtension.lowercased() == "m3u8"
    }

    @objc(canInitWithDataReference:)
    class func canInit(with dataReference: QTDataReference) -> Bool {
        guard let location = MovieLocation(dataReference) else { return false }
        if case .url(let url) = location { return canInit(with: url) }
        return OpenedMovie.canOpen(location)
    }

    /// The ends of the names of files that can be opened. Types QuickTime opened and the
    /// engine doesn't aren't listed.
    @objc(movieFileTypes:)
    class func movieFileTypes(_ types: QTMovieFileTypeOptions) -> [Any] { MovieFileTypes.extensions(.init(rawValue: Int(types.rawValue))) }

    class func movieUnfilteredFileTypes() -> [Any] { MovieFileTypes.extensions(.all) }

    class func movieUnfilteredPasteboardTypes() -> [Any] { [QTMoviePasteboardType, fileNames.rawValue, NSPasteboard.PasteboardType.fileURL.rawValue, NSPasteboard.PasteboardType.URL.rawValue] }

    /// The same as uniform type identifiers.
    @objc(movieTypesWithOptions:)
    class func movieTypes(with types: QTMovieFileTypeOptions) -> [Any] { MovieFileTypes.uniformTypes(.init(rawValue: Int(types.rawValue))) }

    // MARK: Making movies

    /// An empty movie, which has to be made editable to put something in it.
    class func movie() -> Any? { (self as NSObject.Type).init() }

    @objc(movieWithFile:error:)
    class func movie(withFile fileName: String) throws -> Any { try make(self, .file, fileName as NSString) }

    @objc(movieWithURL:error:)
    class func movie(with url: URL) throws -> Any { try make(self, .url, url as NSURL) }

    @objc(movieWithDataReference:error:)
    class func movie(with dataReference: QTDataReference) throws -> Any { try make(self, .reference, dataReference) }

    @objc(movieWithPasteboard:error:)
    class func movie(with pasteboard: NSPasteboard) throws -> Any { try make(self, .pasteboard, pasteboard) }

    @objc(movieWithData:error:)
    class func movie(with data: Data) throws -> Any { try make(self, .data, data as NSData) }

    @objc(movieWithAttributes:error:)
    class func movie(attributes: [AnyHashable: Any]?) throws -> Any { try make(self, .attributes, attributes as NSDictionary?) }

    /// The movie of a name in the program's bundle. The name may leave out its extension.
    @objc(movieNamed:error:)
    class func movieNamed(_ name: String?) throws -> Any {
        let path = name.flatMap { name in
            Bundle.main.path(forResource: name, ofType: nil)
                ?? MovieFileTypes.extensions(.all).lazy.compactMap { Bundle.main.path(forResource: name, ofType: $0) }.first
        }
        guard let path else { throw MovieError.unreadable.error }
        return try movie(withFile: path)
    }

    @objc(initWithFile:error:)
    convenience init(file fileName: String) throws { try self.init(attributes: [QTMovieFileNameAttribute: fileName]) }

    @objc(initWithURL:error:)
    convenience init(url: URL) throws { try self.init(attributes: [QTMovieURLAttribute: url]) }

    @objc(initWithDataReference:error:)
    convenience init(dataReference: QTDataReference) throws { try self.init(attributes: [QTMovieDataReferenceAttribute: dataReference]) }

    @objc(initWithPasteboard:error:)
    convenience init(pasteboard: NSPasteboard) throws { try self.init(attributes: [QTMoviePasteboardAttribute: pasteboard]) }

    @objc(initWithData:error:)
    convenience init(data: Data) throws { try self.init(attributes: [QTMovieDataAttribute: data]) }

    /// A movie of a part of another, which can be edited.
    @objc(initWithMovie:timeRange:error:)
    convenience init(movie: QTMovie, timeRange range: QTTimeRange) throws {
        self.init()
        guard movie.model.loadState.rawValue >= Movie.LoadState.loaded.rawValue else { throw MovieError.invalid.error }
        use(movie.model.movie(of: range.movieRange))
    }

    /// A movie from the one place the attributes name, with the others set on it. Without a
    /// place it is an empty one.
    ///
    /// Files and memory are read before this returns. An address on a network is read while
    /// the program goes on, unless the attributes don't allow it: the load state says when
    /// the movie is there.
    @objc(initWithAttributes:error:)
    convenience init(attributes: [AnyHashable: Any]?) throws {
        self.init()
        let attributes = attributes ?? [:]
        func flag(_ key: String) -> Bool? { (attributes[key] as? NSNumber)?.boolValue }
        let offset = (attributes[QTMovieFileOffsetAttribute] as? NSNumber)?.int64Value ?? 0
        var location: MovieLocation?
        if let path = attributes[QTMovieFileNameAttribute] as? String {
            location = .file(path, offset: offset)
        } else if let url = attributes[QTMovieURLAttribute] as? URL {
            location = MovieLocation(url, offset: offset)
        } else if let reference = attributes[QTMovieDataReferenceAttribute] as? QTDataReference {
            location = MovieLocation(reference)
            guard location != nil else { throw MovieError.unreadable.error }
        } else if let pasteboard = attributes[QTMoviePasteboardAttribute] as? NSPasteboard {
            location = MovieLocation(pasteboard)
            guard location != nil else { throw MovieError.notAMovie.error }
        } else if let data = attributes[QTMovieDataAttribute] as? Data {
            location = .data(data, name: "")
        }
        if let location {
            adopt(location.origin, reference: attributes[QTMovieDataReferenceAttribute] as? QTDataReference)
            if flag(QTMovieOpenAsyncRequiredAttribute) == true || location.isRemote && flag(QTMovieOpenAsyncOKAttribute) != false {
                use(.loading())
                load(location)
            } else {
                use(try reporting { try Movie(opening: location) })
            }
        }
        let used = [
            QTMovieFileNameAttribute, QTMovieURLAttribute, QTMovieDataReferenceAttribute, QTMoviePasteboardAttribute, QTMovieDataAttribute,
            QTMovieFileOffsetAttribute, QTMovieOpenAsyncOKAttribute, QTMovieOpenAsyncRequiredAttribute, QTMovieResolveDataRefsAttribute,
            QTMovieAskUnresolvedDataRefsAttribute, QTMovieDontInteractWithUserAttribute, QTMovieOpenForPlaybackAttribute,
        ]
        setMovieAttributes(attributes.filter { !used.contains($0.key as? String ?? "") })
        model.chooseAlternates()
    }

    /// A movie of a part of this one, which can be edited.
    @objc(movieWithTimeRange:error:)
    func movie(with range: QTTimeRange) throws -> Any { try QTMovie(movie: self, timeRange: range) }

    /// An empty movie that is saved to a file, which is made now, in place of any there.
    @objc(initToWritableFile:error:)
    convenience init(toWritableFile filename: String) throws {
        self.init()
        model.isEditable = true
        try reporting { try model.write(to: filename) }
        adopt(MovieOrigin(path: filename))
    }

    /// An empty movie that is saved to memory of the program's.
    @objc(initToWritableData:error:)
    convenience init(toWritableData data: NSMutableData) throws {
        self.init()
        model.isEditable = true
        data.setData(try reporting { try model.fileContents() })
        adopt(MovieOrigin(writable: data))
    }

    /// An empty movie that is saved where a data reference says, when that is a file. The
    /// bytes in a reference can't be changed, so a movie in one can be edited but not updated.
    @objc(initToWritableDataReference:error:)
    convenience init(toWritableDataReference dataReference: QTDataReference) throws {
        self.init()
        model.isEditable = true
        if let path = dataReference.referenceFile() {
            try reporting { try model.write(to: path) }
            adopt(MovieOrigin(path: path), reference: dataReference)
        } else if dataReference.referenceData() != nil {
            adopt(origin, reference: dataReference)
        } else {
            throw MovieError.unwritable.error
        }
    }

    /// Lets go of what the movie reads and plays. It has no tracks after.
    func invalidate() {
        ticker.stop()
        model.invalidate()
    }
}

extension MovieFileTypes.Options {
    static let all = Self(rawValue: Int(QTIncludeAllTypes.rawValue))
}

extension QTMovie {
    /// Whether the movie on a pasteboard is on a network.
    @nonobjc static func isRemote(_ pasteboard: NSPasteboard) -> Bool { MovieLocation(pasteboard)?.isRemote ?? false }

    /// Remembers where the movie is from, and saves to.
    @nonobjc final func adopt(_ origin: MovieOrigin, reference: QTDataReference? = nil) {
        origin.reference = reference ?? origin.reference
        setOrigin(origin)
    }

    /// Reads a movie on another thread, and takes it over on this one.
    @nonobjc fileprivate final func load(_ location: MovieLocation) {
        let ticker = ticker
        let unretained = Weak(self)
        Thread.detachNewThread {
            let result = Result { try OpenedMovie(location) }.mapError { $0 as? MovieError ?? .unreadable }
            ticker.perform {
                guard let movie = unretained.movie else { return }
                movie.model.finishLoading(result)
                if movie.options.playsWhenLoaded { movie.model.play() }
            }
        }
    }
}

private final class Weak: @unchecked Sendable {
    weak var movie: QTMovie?
    init(_ movie: QTMovie) { self.movie = movie }
}
