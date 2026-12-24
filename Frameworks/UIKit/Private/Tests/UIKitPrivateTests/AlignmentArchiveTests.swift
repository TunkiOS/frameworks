import Testing
@testable import UIKitPrivate

// Archive numbers observed by archiving and unarchiving labels, paragraph
// styles, tab stops and resizable images on Mac Catalyst 27.0, the same on
// arm64 and on x86_64 (under Rosetta).

@Test func alignmentNumberings() {
    #expect(TextAlignmentName.allCases.map(\.iOSNumber) == [0, 1, 2, 3, 4])
    #expect(TextAlignmentName.allCases.map(\.coreTextNumber) == [0, 2, 1, 3, 4])
    for name in TextAlignmentName.allCases {
        #expect(TextAlignmentName(iOSNumber: name.iOSNumber) == name)
        #expect(TextAlignmentName(coreTextNumber: name.coreTextNumber) == name)
    }
    #expect(TextAlignmentName(iOSNumber: 5) == nil && TextAlignmentName(iOSNumber: -1) == nil)
    #expect(TextAlignmentName(coreTextNumber: 5) == nil && TextAlignmentName(coreTextNumber: -1) == nil)
}

@Test func alignmentArchiveViews() {
    // A view's UITextAlignment is in iOS order.
    #expect([0, 1, 2, 3, 4].map(AlignmentArchive.viewAlignment) == [.left, .center, .right, .justified, .natural])
    // Unknown numbers: into Core Text order, cut to four bits, natural when nothing is left.
    #expect([5, 7, -1].map(AlignmentArchive.viewAlignment) == [.natural, .natural, .natural])
    #expect([17, 18, 33].map(AlignmentArchive.viewAlignment) == [.right, .center, .right])
}

@Test func alignmentArchiveEditableViews() {
    // A text field's or text view's UITextAlignment is in iOS order too.
    #expect([0, 1, 2, 3, 4].map { try? AlignmentArchive.editableViewAlignment($0).get() } == [.left, .center, .right, .justified, .natural])
    // Past four bits the number wraps, in Core Text order.
    #expect([16, 17, 18, 19, 20, 256, 257].map { try? AlignmentArchive.editableViewAlignment($0).get() }
        == [.left, .right, .center, .justified, .natural, .left, .right])
    // A number with no name is kept, cut to four bits, where a label reads natural.
    #expect([5, 6, 15, 21, -1, 255].map { AlignmentArchive.editableViewAlignment($0) }
        == [5, 6, 15, 5, 15, 15].map { .failure(AlignmentArchive.Unknown(number: $0)) })
}

@Test func alignmentArchiveParagraphs() {
    // A paragraph style's NSAlignment is in Core Text order.
    #expect([0, 1, 2, 3, 4].map { try? AlignmentArchive.paragraphAlignment($0).get() } == [.left, .right, .center, .justified, .natural])
    #expect([17, 18].map { try? AlignmentArchive.paragraphAlignment($0).get() } == [.right, .center])
    // A number with no name is kept, cut to four bits.
    #expect(AlignmentArchive.paragraphAlignment(5) == .failure(AlignmentArchive.Unknown(number: 5)))
    #expect(AlignmentArchive.paragraphAlignment(7) == .failure(AlignmentArchive.Unknown(number: 7)))
    #expect(AlignmentArchive.paragraphAlignment(-1) == .failure(AlignmentArchive.Unknown(number: 15)))
}

@Test func alignmentArchiveTabs() {
    // NSTextAlignment in Core Text order wins over NSType.
    #expect([0, 1, 2, 3, 4].map { try? AlignmentArchive.tabAlignment(alignment: $0, type: 1).get() } == [.left, .right, .center, .justified, .natural])
    #expect(AlignmentArchive.tabAlignment(alignment: 7, type: 0) == .failure(AlignmentArchive.Unknown(number: 7)))
    // Cut to four bits, as a paragraph style's number: what then has a name reads as it, the rest is kept.
    #expect([16, 17, 18, 20].map { try? AlignmentArchive.tabAlignment(alignment: $0, type: 0).get() } == [.left, .right, .center, .natural])
    #expect([5, 15, -1, 255].map { AlignmentArchive.tabAlignment(alignment: $0, type: 0) }
            == [5, 15, 15, 15].map { .failure(AlignmentArchive.Unknown(number: $0)) })
    // Without it, the old tab type: left, right, center, decimal.
    #expect([0, 1, 2, 3].map { try? AlignmentArchive.tabAlignment(alignment: nil, type: $0).get() } == [.left, .right, .center, .natural])
    #expect(TextAlignmentName.allCases.map(AlignmentArchive.tabType) == [nil, 2, 1, nil, nil])
}

@Test func alignmentArchiveImages() {
    #expect(!AlignmentArchive.stretches(resizingMode: 0))
    #expect(AlignmentArchive.stretches(resizingMode: 1) && AlignmentArchive.stretches(resizingMode: 2) && AlignmentArchive.stretches(resizingMode: -1))
    #expect(AlignmentArchive.resizingMode(stretches: false) == 0 && AlignmentArchive.resizingMode(stretches: true) == 1)
}
