import Testing
@testable import UIKitPrivate

struct PasteboardPatternTests {
    @Test func numbersAreWholeTexts() {
        #expect(PasteboardPatterns.number(in: "42") == 42)
        #expect(PasteboardPatterns.number(in: " -3.5 ") == -3.5)
        #expect(PasteboardPatterns.number(in: "1e3") == 1000)
        #expect(PasteboardPatterns.number(in: "42 apples") == nil)
        #expect(PasteboardPatterns.number(in: "") == nil)
        #expect(PasteboardPatterns.number(in: "-") == nil)
        #expect(PasteboardPatterns.number(in: "1.2.3") == nil)
    }

    @Test func webAddressesAreOneWord() {
        #expect(PasteboardPatterns.isProbableWebURL("https://example.com/x"))
        #expect(PasteboardPatterns.isProbableWebURL("HTTP://example.com"))
        #expect(PasteboardPatterns.isProbableWebURL("example.com"))
        #expect(PasteboardPatterns.isProbableWebURL("www.example.co.uk/path?q=1"))
        #expect(!PasteboardPatterns.isProbableWebURL("https://"))
        #expect(!PasteboardPatterns.isProbableWebURL("example"))
        #expect(!PasteboardPatterns.isProbableWebURL("3.14"))
        #expect(!PasteboardPatterns.isProbableWebURL("see example.com"))
        #expect(!PasteboardPatterns.isProbableWebURL("example.c"))
        #expect(!PasteboardPatterns.isProbableWebURL(""))
    }

    @Test func searchesAreTheRest() {
        #expect(PasteboardPatterns.isProbableWebSearch("hello world"))
        #expect(!PasteboardPatterns.isProbableWebSearch("example.com"))
        #expect(!PasteboardPatterns.isProbableWebSearch("12"))
        #expect(!PasteboardPatterns.isProbableWebSearch("  "))
        #expect(PasteboardPatterns.matches([.number, .probableWebSearch, .probableWebURL], in: "7") == [.number])
        #expect(PasteboardPatterns.matches([.number], in: "hello").isEmpty)
    }
}
