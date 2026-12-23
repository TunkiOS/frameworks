import AppKit
import PDFKit

MainActor.assumeIsolated {
    testDocuments()
    testPages()
    testAnnotations()
    testReading()
    testWriting()
    testValues()
    testViews()
    testThumbnails()
}
