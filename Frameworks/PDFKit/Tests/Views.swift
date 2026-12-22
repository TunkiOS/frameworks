import AppKit
import PDFKit

@MainActor private final class Delegate: NSObject, @preconcurrency PDFViewDelegate {
    var urls: [URL] = [], calls: [String] = [], files: [URL] = []
    func pdfViewWillClick(onLink sender: PDFView, with url: URL) { urls.append(url) }
    func pdfViewPerformFind(_ sender: PDFView) { calls.append("find") }
    func pdfViewPerformPrint(_ sender: PDFView) { calls.append("print") }
    func pdfViewOpenPDF(_ sender: PDFView, forRemoteGoToAction action: PDFActionRemoteGoTo) { files.append(action.url) }
}
@MainActor private final class Provider: NSObject, @preconcurrency PDFPageOverlayViewProvider {
    var ended = 0
    func pdfView(_ view: PDFView, overlayViewFor page: PDFPage) -> NSView? { NSView() }
    func pdfView(_ pdfView: PDFView, willEndDisplayingOverlayView overlayView: NSView, for page: PDFPage) { ended += 1 }
}

@MainActor func testViews() {
    let view = PDFView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
    check(view.displayMode == .singlePageContinuous && view.displaysPageBreaks && view.displayBox == .cropBox && view.scaleFactor == 1, "new views")
    check(view.pageBreakMargins.top == 4.75 && view.pageBreakMargins.left == 4 && view.minScaleFactor == 0.1 && view.maxScaleFactor == 20, "new views")
    check(!view.autoScales && view.currentPage == nil && view.documentView == nil && view.visiblePages.isEmpty && view.canZoomIn && !view.canGoToNextPage, "new views")

    // All pages have the same size.
    let document = PDFDocument(data: sample)!
    for index: UInt in [2, 3] {
        document.page(at: index)!.rotation = 0
        document.page(at: index)!.setBounds(CGRect(x: 0, y: 0, width: 200, height: 300), for: .cropBox)
    }
    let listener = Listener(view, [.PDFViewDocumentChanged, .PDFViewPageChanged, .PDFViewScaleChanged, .PDFViewDisplayModeChanged])
    view.document = document
    check(listener.take() == [Notification.Name.PDFViewDocumentChanged, .PDFViewPageChanged].map(\.rawValue), "documents")
    let pages = (0..<UInt(4)).map { document.page(at: $0)! }
    check(view.currentPage === pages[0] && view.documentView!.frame.size == CGSize(width: 208, height: 1238), "documents")
    check(view.rowSize(for: pages[0]) == CGSize(width: 208, height: 309.5) && view.visiblePages.count == 2, "documents")

    // Places. The page is in the middle of the view, and its top is at the margin from the view's top.
    let corner = view.convert(CGPoint(x: 0, y: 300), from: pages[0])
    check(near(corner.x, 100) && near(corner.y, 395.25), "places")
    check(view.convert(corner, to: pages[0]) == CGPoint(x: 0, y: 300) && view.page(for: CGPoint(x: 200, y: 200), nearest: false) === pages[0], "places")
    check(view.page(for: CGPoint(x: 5, y: 390), nearest: false) == nil && view.page(for: CGPoint(x: 5, y: 390), nearest: true) === pages[0], "places")
    check(view.areaOfInterest(for: view.convert(CGPoint(x: 150, y: 200), from: pages[0])) == .pageArea, "places")
    check(view.areaOfInterest(for: view.convert(CGPoint(x: 15, y: 15), from: pages[0])) == [.pageArea, .annotationArea, .linkArea], "places")
    check(view.areaOfInterest(for: view.convert(CGPoint(x: 15, y: 55), from: pages[0])) == [.pageArea, .annotationArea, .textFieldArea], "places")

    // Navigation.
    view.goToNextPage(nil)
    check(view.currentPage === pages[1] && view.canGoBack && !view.canGoForward && listener.take() == [Notification.Name.PDFViewPageChanged.rawValue], "navigation")
    check(near(view.convert(CGPoint(x: 0, y: 300), from: pages[1]).y, 400, 0.5), "navigation")
    view.goToLastPage(nil)
    check(view.currentPage === pages[3] && !view.canGoToNextPage && !view.canGoToLastPage, "navigation")
    view.goBack(nil)
    check(view.currentPage === pages[1] && view.canGoForward, "navigation")
    view.goForward(nil)
    check(view.currentPage === pages[3], "navigation")
    view.go(to: PDFPage())
    check(view.currentPage === pages[3], "navigation")
    view.go(to: PDFDestination(page: pages[1], at: CGPoint(x: 0, y: 200)))
    check(view.currentPage === pages[1] && near(view.convert(CGPoint(x: 0, y: 200), from: pages[1]).y, 400, 0.5) && near(view.currentDestination!.point.y, 200, 0.5), "destinations")

    // Actions.
    let delegate = Delegate()
    view.delegate = delegate
    view.perform(PDFActionNamed(name: .firstPage))
    view.perform(PDFActionNamed(name: .find))
    view.perform(PDFActionNamed(name: .print))
    view.perform(pages[0].annotations[1].action!)
    view.perform(PDFActionRemoteGoTo(pageIndex: 0, at: .zero, fileURL: URL(fileURLWithPath: "/a.pdf")))
    check(view.currentPage === pages[0] && delegate.calls == ["find", "print"] && delegate.urls.count == 1 && delegate.files.count == 1, "actions")
    view.perform(pages[0].annotations[0].action!)
    check(view.currentPage === pages[1], "actions")
    let reset = PDFActionResetForm()
    reset.fields = ["name"]
    view.perform(reset)
    check(pages[0].annotations[2].widgetStringValue == "none" && pages[0].annotations[5].widgetStringValue == "b", "actions")
    _ = listener.take()

    // Zooming.
    view.scaleFactor = 1000
    check(view.scaleFactor == 100 && !view.canZoomIn && listener.take() == [Notification.Name.PDFViewScaleChanged.rawValue], "zooming")
    view.scaleFactor = 0.001
    check(view.scaleFactor == 0.1 && !view.canZoomOut, "zooming")
    view.scaleFactor = -1
    check(view.scaleFactor == 0.1, "zooming")
    view.scaleFactor = 1
    view.zoomIn(nil)
    check(near(view.scaleFactor, 1.1892) && near(view.rowSize(for: pages[0]).width, 208 * 1.1892), "zooming")
    view.zoomOut(nil)
    check(near(view.scaleFactor, 1), "zooming")

    // Fitting.
    check(near(view.scaleFactorForSizeToFit, 400 / 208), "fitting")
    view.autoScales = true
    check(near(view.scaleFactor, 400 / 208), "fitting")
    view.setFrameSize(CGSize(width: 208, height: 400))
    check(near(view.scaleFactor, 1), "fitting")
    view.setFrameSize(CGSize(width: 400, height: 400))
    view.autoScales = false
    view.scaleFactor = 1
    _ = listener.take()
    view.displayMode = .singlePage
    check(listener.names.contains(Notification.Name.PDFViewDisplayModeChanged.rawValue) && near(view.scaleFactorForSizeToFit, 400 / 319), "fitting")
    check(view.visiblePages == [pages[1]], "one page")
    view.goToNextPage(nil)
    check(view.currentPage === pages[2] && view.visiblePages == [pages[2]], "one page")
    view.displaysPageBreaks = false
    check(near(view.scaleFactorForSizeToFit, 400 / 300), "fitting")
    view.displayMode = .twoUp
    check(view.visiblePages == [pages[2], pages[3]] && !view.canGoToNextPage, "two pages")
    view.goToPreviousPage(nil)
    check(view.currentPage === pages[0], "two pages")

    // Views over pages, and pages that change.
    let provider = Provider()
    view.pageOverlayViewProvider = provider
    check(view.documentView!.subviews.count == 2 && view.documentView!.subviews[0].frame.size == CGSize(width: 200, height: 300), "views over pages")
    view.pageOverlayViewProvider = nil
    check(view.documentView!.subviews.isEmpty && provider.ended == 2, "views over pages")
    document.removePage(at: 0)
    check(view.currentPage === pages[1] && view.visiblePages.count == 2, "pages that change")

    // Drawing.
    view.displayMode = .singlePage
    view.go(to: pages[1])
    let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
    view.cacheDisplay(in: view.bounds, to: bitmap)
    let scale = bitmap.pixelsWide / 400, at = view.convert(CGPoint(x: 50, y: 50), from: pages[1])
    let color = bitmap.colorAt(x: Int(at.x) * scale, y: (400 - Int(at.y)) * scale)!.usingColorSpace(.sRGB)!
    check(color.redComponent > 0.8 && color.greenComponent < 0.3, "drawing")

    view.document = nil
    check(view.currentPage == nil && !view.canGoBack && view.scaleFactor == 1 && view.documentView == nil, "no document")
}

@MainActor func testThumbnails() {
    let view = PDFThumbnailView(frame: CGRect(x: 0, y: 0, width: 200, height: 300))
    check(view.thumbnailSize == CGSize(width: 80, height: 100) && view.maximumNumberOfColumns == 1 && view.labelFont == nil && view.selectedPages == nil, "thumbnails")
    check(!view.allowsDragging && !view.allowsMultipleSelection && view.backgroundColor == .clear, "thumbnails")
    let pages = PDFView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
    pages.document = PDFDocument(data: sample)
    view.pdfView = pages
    check(view.selectedPages == [], "thumbnails")
    pages.goToNextPage(nil)
    check(view.selectedPages == [pages.document!.page(at: 1)!], "thumbnails")
    let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
    view.cacheDisplay(in: view.bounds, to: bitmap)
}
