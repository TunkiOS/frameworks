import Foundation
import UIKitPrivate

// Archived alignments and resizing modes go through their names. The enums'
// own numbers differ between the iOS ABI and Intel Mac Catalyst, while the
// numbers in an archive do not, so an archived number is never cast to the
// enum or written from its raw value. AlignmentArchive in UIKitPrivate holds
// the archive numberings.

extension NSTextAlignment {
    /// The alignment a name stands for.
    init(_ name: TextAlignmentName) {
        switch name {
        case .left: self = .left
        case .center: self = .center
        case .right: self = .right
        case .justified: self = .justified
        case .natural: self = .natural
        }
    }

    /// The alignment's name, or nil for a number none of the cases has.
    var archiveName: TextAlignmentName? {
        switch self {
        case .left: .left
        case .center: .center
        case .right: .right
        case .justified: .justified
        case .natural: .natural
        @unknown default: nil
        }
    }

    /// The alignment a paragraph style or tab stop reads: the named one, or the kept number.
    init(archived result: Result<TextAlignmentName, AlignmentArchive.Unknown>) {
        switch result {
        case .success(let name): self.init(name)
        case .failure(let unknown): self = NSTextAlignment(rawValue: unknown.number) ?? .natural
        }
    }

    /// The number a view writes as `UITextAlignment`, in iOS order.
    var viewArchiveNumber: Int { archiveName?.iOSNumber ?? rawValue }

    /// The number a paragraph style or tab stop writes, in Core Text order.
    var coreTextArchiveNumber: Int { archiveName?.coreTextNumber ?? rawValue }
}

extension UIImage.ResizingMode {
    /// The mode an archived `UIResizingMode` stands for.
    init(archiveNumber: Int) { self = AlignmentArchive.stretches(resizingMode: archiveNumber) ? .stretch : .tile }

    /// The number an image writes as `UIResizingMode`.
    var archiveNumber: Int { AlignmentArchive.resizingMode(stretches: self == .stretch) }
}
