import AppKit
import QTKitPrivate

@objc(QTMovie_Format) @implementation
extension QTMovie {
    /// The movie as the bytes of a QuickTime file.
    func movieFormatRepresentation() -> Data? { try? model.fileContents() }

    /// Writes the movie to a file, and says whether it could.
    @objc(writeToFile:withAttributes:)
    func write(toFile fileName: String, withAttributes attributes: [AnyHashable: Any]?) -> Bool {
        write(toFile: fileName, withAttributes: attributes, error: nil) as Bool
    }

    /// Writes the movie to a file: a QuickTime movie, or with `QTMovieExport` the type that
    /// `QTMovieExportType` gives.
    ///
    /// Every file has the media in it, as if `QTMovieFlatten` were set: none refers to other
    /// files. `QTMovieExportSettings` and `QTMovieExportManufacturer` are for QuickTime's
    /// export components, which there are none of, and change nothing. The delegate is told
    /// how far it is, and may stop it.
    @objc(writeToFile:withAttributes:error:)
    func write(toFile fileName: String, withAttributes attributes: [AnyHashable: Any]?, error errorPtr: NSErrorPointer) -> Bool {
        do {
            try save(to: fileName, withAttributes: attributes)
            return true
        } catch {
            errorPtr?.pointee = error as NSError
            return false
        }
    }

    /// Whether the movie can be saved over what it came from: a file with a movie atom, that
    /// can be written and doesn't ask not to be, or memory it was made to be saved to.
    @objc(canUpdateMovieFile)
    func canUpdateFile() -> Bool {
        if origin.writable != nil { return true }
        guard let path = origin.path, model.loadState == .complete, !model.forbidsSaving else { return false }
        return (model.hasMovieAtom || isMadeHere) && access(path, W_OK) == 0 && access((path as NSString).deletingLastPathComponent, W_OK) == 0
    }

    /// Saves the movie over what it came from, as a file of the same type.
    @objc(updateMovieFile)
    func updateFile() -> Bool {
        guard canUpdateFile() else { return false }
        do {
            if let data = origin.writable { data.setData(try model.fileContents()) } else if let path = origin.path {
                try model.write(to: path, as: MovieFileFormat(savingOver: path))
            }
            isEdited = false
        } catch {
            return false
        }
        return true
    }
}

extension QTMovie {
    @nonobjc fileprivate final func save(to fileName: String, withAttributes attributes: [AnyHashable: Any]?) throws {
        guard model.loadState == .complete else { throw MovieError.invalid.error }
        var format = MovieFileFormat.quickTime
        if (attributes?[QTMovieExport] as? NSNumber)?.boolValue == true, let type = attributes?[QTMovieExportType] as? NSNumber {
            let code = FourCharacterCode.text(UInt32(truncatingIfNeeded: type.int64Value))
            guard let found = MovieFileFormat(type: code) else { throw MovieError.unsupportedType.error }
            format = found
        }
        let operation = NSLocalizedString("Saving movie", comment: "What is going on, for a progress panel")
        guard ask(operation, QTMovieOperationBeginPhase, 0, attributes) else { throw MovieError.cancelled.error }
        defer { _ = ask(operation, QTMovieOperationEndPhase, 1, attributes) }
        try reporting {
            try model.write(to: fileName, as: format) { ask(operation, QTMovieOperationUpdatePercentPhase, $0, attributes) }
        }
    }

    /// Whether the delegate, if it has a say, lets an operation go on.
    @nonobjc fileprivate final func ask(_ operation: String, _ phase: QTMovieOperationPhase, _ fraction: Double, _ attributes: [AnyHashable: Any]?) -> Bool {
        guard let delegate = storedDelegate as? NSObject,
              delegate.responds(to: #selector(NSObject.movie(_:shouldContinueOperation:with:atPercent:withAttributes:))) else { return true }
        return delegate.movie(self, shouldContinueOperation: operation, with: phase, atPercent: NSNumber(value: fraction), withAttributes: attributes)
    }
}
