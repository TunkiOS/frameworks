import Testing
@testable import HIToolboxPrivate

@Suite struct DocumentOpeningTests {

    private let text: UInt32 = 0x5445_5854, picture: UInt32 = 0x5049_4354

    @Test func aListedTypeOpensNatively() {
        #expect(DocumentOpenMethod.method(forType: text, nativeTypes: [picture, text]) == .native)
    }

    @Test func theWildcardOpensEveryType() {
        #expect(DocumentOpenMethod.method(forType: text, nativeTypes: [picture, DocumentOpenMethod.everyType]) == .wildcard)
        // A type that is listed by name is native even beside the wildcard.
        #expect(DocumentOpenMethod.method(forType: text, nativeTypes: [DocumentOpenMethod.everyType, text]) == .native)
    }

    @Test func anUnlistedTypeCannotBeOpened() {
        #expect(DocumentOpenMethod.method(forType: text, nativeTypes: [picture]) == .cannot)
        #expect(DocumentOpenMethod.method(forType: text, nativeTypes: []) == .cannot)
    }

    @Test func aListEndsAtItsFirstZero() {
        #expect(DocumentOpenMethod.types(upToZero: [text, picture, 0, text]) == [text, picture])
        #expect(DocumentOpenMethod.types(upToZero: [0, text]).isEmpty)
        #expect(DocumentOpenMethod.types(upToZero: [text, picture, text], atMost: 2) == [text, picture])
    }

    @Test func theMethodsHaveTheTranslationManagersValues() {
        #expect(DocumentOpenMethod.cannot.rawValue == 0 && DocumentOpenMethod.native.rawValue == 1)
        #expect(DocumentOpenMethod.translateFirst.rawValue == 2 && DocumentOpenMethod.wildcard.rawValue == 3)
    }
}
