import Foundation
import UIKit

// Printing, checked against the system's Mac Catalyst UIKit (macOS 27.0).
// The system has a print system and says printing is available; this UIKit
// has none, so the controller and picker answer that printing is not
// available, which is what the system answers on a device that cannot print.

func runPrintTests() {
    let info = UIPrintInfo.printInfo()
    check(info.jobName == "Untitled" && info.printerID == nil, "a job is untitled, with no printer")
    check(info.outputType == .general && info.orientation == .portrait && info.duplex == .longEdge,
          "a job prints general output, portrait, on both sides")
    check((info.dictionaryRepresentation["UIPrintInfoJobNameKey"] as? String) == "Untitled"
          && info.dictionaryRepresentation.count == 2, "its dictionary has the job name and the page layout")
    info.jobName = "J"
    info.printerID = "P"
    info.outputType = .photo
    info.orientation = .landscape
    info.duplex = .shortEdge
    check(info.dictionaryRepresentation.count == 6, "changed settings join the dictionary")
    let back = UIPrintInfo.printInfo(dictionary: info.dictionaryRepresentation)
    check(back.jobName == "J" && back.printerID == "P" && back.outputType == .photo && back.orientation == .landscape
          && back.duplex == .shortEdge, "settings come back from their dictionary")
    check(UIPrintInfo.printInfo(dictionary: nil).duplex == .longEdge, "no dictionary gives the defaults")
    let copy = info.copy() as! UIPrintInfo
    check(copy !== info && copy.jobName == "J", "a copy is new settings with the same values")
    let data = try! NSKeyedArchiver.archivedData(withRootObject: info, requiringSecureCoding: false)
    let read = try! NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(data) as? UIPrintInfo
    check(read?.jobName == "J" && read?.duplex == .shortEdge, "settings are read back from an archive")

    let letter = UIPrintPaper.bestPaper(forPageSize: CGSize(width: 100, height: 100), withPapersFrom: [])
    check(letter.paperSize == CGSize(width: 612, height: 792) && letter.printableRect.origin == CGPoint(x: 18, y: 18)
          && letter.printableRect.width == 576, "with no papers, US Letter is chosen")
    check(UIPrintPaper.bestPaper(forPageSize: .zero, withPapersFrom: [letter]) === letter, "a paper of the list is chosen")
    check(letter.printRect() == .zero, "the old print rectangle is empty")

    let printer = UIPrinter.printer(url: URL(string: "ipp://x.local./ipp/print")!)
    check(printer.url.absoluteString == "ipp://x.local./ipp/print" && printer.displayName == "" && printer.displayLocation == nil
          && printer.makeAndModel == nil && printer.supportedJobTypes == [] && !printer.supportsColor && !printer.supportsDuplex,
          "a printer knows only its address before it is contacted")
    let destination = UIPrinterDestination(url: URL(string: "ipp://h/p")!)
    check(destination.url.absoluteString == "ipp://h/p" && destination.displayName == nil && destination.txtRecord == nil
          && UIPrinterDestination.supportsSecureCoding, "a destination keeps its address")
    check(UIPrintServiceExtension().printerDestinations(for: info).isEmpty, "an extension offers no printers")

    let formatter = UIPrintFormatter()
    check(formatter.pageCount == 0 && formatter.startPage == NSNotFound && formatter.maximumContentHeight == .greatestFiniteMagnitude
          && formatter.maximumContentWidth == .greatestFiniteMagnitude && formatter.rectForPage(at: 0) == .zero
          && formatter.printPageRenderer == nil && formatter.requiresMainThread, "a formatter starts unlimited and unplaced")
    let text = UISimpleTextPrintFormatter(text: "hello")
    check(text.text == "hello" && text.font == nil && text.color == UIColor.black && text.textAlignment == .natural,
          "a text formatter draws black text in the natural alignment")
    check(text.attributedText?.string == "hello" && text.attributedText?.attribute(.foregroundColor, at: 0, effectiveRange: nil) != nil,
          "its attributed text carries the color")
    check((text.copy() as? UISimpleTextPrintFormatter)?.text == "hello", "a copy has the text")
    check(UIMarkupTextPrintFormatter(markupText: "<b>x</b>").markupText == "<b>x</b>", "a markup formatter keeps its markup")
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let viewFormatter = view.viewPrintFormatter()
    check(viewFormatter.view === view && view.viewPrintFormatter() !== viewFormatter, "each view formatter is new")

    let renderer = UIPrintPageRenderer()
    check(renderer.numberOfPages == 0 && renderer.paperRect == .zero && renderer.printFormatters?.isEmpty == true,
          "a renderer starts without pages or paper")
    renderer.addPrintFormatter(text, startingAtPageAt: 2)
    check(renderer.numberOfPages == 2 && text.printPageRenderer === renderer && text.startPage == 2
          && renderer.printFormattersForPage(at: 2) == nil, "a formatter with no pages counts up to its start")
    check(renderer.currentRenderingQuality(forRequested: .responsive) == .best, "it renders in the best quality")

    let paged = UIPrintPageRenderer()
    paged.setValue(CGRect(x: 0, y: 0, width: 612, height: 792), forKey: "paperRect")
    paged.setValue(CGRect(x: 18, y: 18, width: 576, height: 756), forKey: "printableRect")
    let short = UISimpleTextPrintFormatter(text: "hello")
    paged.addPrintFormatter(short, startingAtPageAt: 0)
    check(paged.numberOfPages == 1 && short.pageCount == 1 && short.rectForPage(at: 0) == CGRect(x: 18, y: 18, width: 576, height: 756)
          && paged.printFormattersForPage(at: 0)?.first === short, "with paper set, text takes a page of the printable area")
    let empty = UIPrintFormatter()
    paged.addPrintFormatter(empty, startingAtPageAt: 3)
    check(paged.numberOfPages == 3 && paged.printFormattersForPage(at: 3) == nil, "an empty formatter still counts")
    empty.removeFromPrintPageRenderer()
    check(paged.printFormatters?.count == 1 && empty.printPageRenderer == nil && empty.startPage == 3,
          "a removed formatter leaves its renderer and keeps its start")

    check(!UIPrintInteractionController.isPrintingAvailable && UIPrintInteractionController.printableUTIs.isEmpty
          && !UIPrintInteractionController.canPrint(Data()), "printing is not available here")
    let controller = UIPrintInteractionController.shared
    check(controller === UIPrintInteractionController.shared && controller.printInfo == nil && controller.printPaper == nil
          && controller.showsNumberOfCopies && controller.showsPaperOrientation && !controller.showsPaperSelectionForLoadedPapers,
          "the shared controller starts with the system's defaults")
    var failure: NSError?
    let shown = controller.present(animated: true) { _, completed, error in failure = completed ? nil : error as NSError? }
    check(!shown && failure?.domain == UIPrintErrorDomain && failure?.code == 1, "a print dialog fails as not available")
    let picker = UIPrinterPickerController.picker(initiallySelectedPrinter: printer)
    check(picker.selectedPrinter === printer && !picker.present(animated: false, completionHandler: nil),
          "a printer picker keeps its printer and cannot be shown")
}
