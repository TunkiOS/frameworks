import Testing
@testable import FoundationPrivate

@Test func indexPathOperations() {
    let path = IndexPathValue([0, 3, 5])
    #expect(path.length == 3)
    #expect(path.index(at: 1) == 3)
    #expect(path.index(at: UInt.max) == nil)
    #expect(path.adding(7).indexes == [0, 3, 5, 7])
    #expect(path.removingLast().indexes == [0, 3])
    #expect(IndexPathValue().removingLast().length == 0)
    #expect(path.compare(IndexPathValue([0, 3])) == 1)
    #expect(path.compare(IndexPathValue([0, 4])) == -1)
    #expect(path.compare(path) == 0)
    #expect(path.indexes(in: RangeValue(location: 1, length: 2)).map(Array.init) == [3, 5])
    #expect(path.indexes(in: RangeValue(location: 1, length: UInt.max)) == nil)
}

@Test func indexPathArchive() {
    let path = IndexPathValue([1, 4, 4_294_967_297])
    #expect(path.archiveBytes == [0x01, 0x04, 0x81, 0x80, 0x80, 0x80, 0x10])
    #expect(IndexPathValue(archiveBytes: path.archiveBytes, count: 3) == path)
    #expect(IndexPathValue(archiveBytes: [], count: 0) == IndexPathValue())
    #expect(IndexPathValue(archiveBytes: [0x80], count: 1) == nil)
    #expect(IndexPathValue(archiveBytes: [1], count: 2) == nil)
}
