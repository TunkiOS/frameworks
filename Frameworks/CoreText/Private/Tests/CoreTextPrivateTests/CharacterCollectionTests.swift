@testable import CoreTextPrivate
import Testing

@Suite struct CharacterCollectionTests {
    @Test(arguments: [("CNS1", 1), ("GB1", 2), ("Japan1", 3), ("Japan2", 4), ("Korea1", 5), ("Identity", nil)] as [(String, UInt16?)])
    func numbers(ordering: String, number: UInt16?) { #expect(FontTables.number(ofCollection: ordering) == number) }
}
