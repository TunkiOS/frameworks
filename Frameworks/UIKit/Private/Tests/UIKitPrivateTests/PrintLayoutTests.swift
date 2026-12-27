import Foundation
import Testing
@testable import UIKitPrivate

// Print settings, pages and papers, as observed on Mac Catalyst 27.0.

@Test func printSettingsDefaults() {
    let settings = PrintSettings()
    #expect(settings.jobName == "Untitled" && settings.printerID == nil)
    #expect(settings.outputType == 0 && settings.orientation == 0 && settings.duplex == 1)
}

@Test func printSettingsDictionary() {
    var settings = PrintSettings()
    #expect(Set(settings.dictionary.keys) == ["UIPrintInfoJobNameKey", "UIPrintInfoNUpRowsColumnsKey"])
    settings.printerID = "P"
    settings.outputType = 1
    settings.orientation = 1
    settings.duplex = 2
    #expect(settings.dictionary.count == 6)
    #expect(PrintSettings(dictionary: settings.dictionary) == settings)
    #expect(PrintSettings(dictionary: ["UIPrintInfoDuplexKey": "wrong"]) == PrintSettings())
    #expect(PrintSettings(dictionary: nil) == PrintSettings())
}

@Test func printPageCounts() {
    #expect(PrintPages.numberOfPages([]) == 0)
    #expect(PrintPages.numberOfPages([(start: 0, count: 1), (start: 3, count: 0)]) == 3)
    #expect(PrintPages.covers(start: 2, count: 2, page: 3))
    #expect(!PrintPages.covers(start: 2, count: 0, page: 2))
    #expect(PrintPages.pageCount(contentHeight: 0, pageHeight: 100, maximum: .greatestFiniteMagnitude) == 0)
    #expect(PrintPages.pageCount(contentHeight: 250, pageHeight: 100, maximum: .greatestFiniteMagnitude) == 3)
    #expect(PrintPages.pageCount(contentHeight: 250, pageHeight: 100, maximum: 50) == 5)
    #expect(PrintPages.pageCount(contentHeight: 10, pageHeight: 0, maximum: 50) == 0)
}

@Test func printContentRect() {
    let paper = CGRect(x: 0, y: 0, width: 612, height: 792)
    let printable = CGRect(x: 18, y: 18, width: 576, height: 756)
    #expect(PrintPages.contentRect(paper: paper, printable: printable, header: 0, footer: 0, insets: (0, 0, 0, 0)) == printable)
    #expect(PrintPages.contentRect(paper: paper, printable: printable, header: 10, footer: 20, insets: (0, 0, 0, 0))
            == CGRect(x: 18, y: 28, width: 576, height: 726))
    #expect(PrintPages.contentRect(paper: paper, printable: printable, header: 0, footer: 0, insets: (72, 72, 72, 72))
            == CGRect(x: 72, y: 72, width: 468, height: 648))
}

@Test func printPaperChoice() {
    #expect(PrintPaperChoice.best(for: .zero, among: []) == nil)
    let letter = CGSize(width: 612, height: 792)
    let a4 = CGSize(width: 595, height: 842)
    let a3 = CGSize(width: 842, height: 1191)
    #expect(PrintPaperChoice.best(for: CGSize(width: 600, height: 700), among: [a3, letter, a4]) == 1)
    #expect(PrintPaperChoice.best(for: CGSize(width: 700, height: 600), among: [a3, letter]) == 1)
    #expect(PrintPaperChoice.best(for: CGSize(width: 800, height: 600), among: [a3, letter]) == 0)
    #expect(PrintPaperChoice.best(for: CGSize(width: 2000, height: 2000), among: [letter, a3]) == 1)
    #expect(PrintPaperChoice.letter.size == letter)
}

@Test func printSettingsAsArchived() {
    #expect(PrintSettings.Key.copies == "UIPrintInfoCopiesKey")
    let settings = PrintSettings(jobName: "j", outputType: 1)
    // Each setting an archive is read for goes by its key in the dictionary.
    let read = PrintSettings.archivedKeys.reduce(into: [String: Any]()) { $0[$1.key] = settings.dictionary[$1.key] }
    #expect(PrintSettings(dictionary: read) == settings)
    #expect(PrintSettings.archivedKeys.map(\.key).allSatisfy { $0.hasPrefix("UIPrintInfo") && $0.hasSuffix("Key") })
}
