import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UIPageControl {
    @nonobjc final let pageRecord = PageControlRecord()

    /// Reads the PageControl's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodePageControl(from: coder)
    }

    /// Writes the PageControl's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodePageControl(to: coder)
    }

    /// Makes a page control with a frame.
    /// QUIRK: the frame is kept as given, whatever the number of pages; observed on Mac Catalyst 27.0,
    /// pinned by runPageControlTests.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        // QUIRK: a new control is as wide as its superview becomes; observed on Mac Catalyst 27.0, pinned by runControlDefaultTests.
        autoresizingMask = .flexibleWidth
    }

    /// How many pages there are.
    /// QUIRK: a negative count becomes 0, and the current page is kept within the pages; observed on
    /// Mac Catalyst 27.0, pinned by runPageControlTests.
    @objc var numberOfPages: Int {
        get { pageRecord.row.pages }
        set {
            let count = max(0, newValue)
            guard count != pageRecord.row.pages else { return }
            pageRecord.row.setPages(count)
            pageRecord.dropImages(from: count)
            updateHiddenForSinglePage()
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }

    /// The page shown, kept within the pages; setting it sends no action.
    @objc var currentPage: Int {
        get { pageRecord.row.current }
        set {
            if pageRecord.shownPage != nil { updateCurrentPageDisplay() }
            let page = pageRecord.row.clamped(newValue)
            guard page != pageRecord.row.current else { return }
            pageRecord.row.current = page
            pageRecord.progress?.pageDidChange(to: page)
            setNeedsDisplay()
        }
    }

    /// Whether the control hides itself when there is at most one page.
    /// QUIRK: the control sets its own `hidden` when this or the number of pages changes, and clears
    /// it when this is turned off; observed on Mac Catalyst 27.0, pinned by runPageControlTests.
    @objc var hidesForSinglePage: Bool {
        get { pageRecord.hidesForSinglePage }
        set {
            pageRecord.hidesForSinglePage = newValue
            if newValue { updateHiddenForSinglePage() } else { isHidden = false }
        }
    }

    /// The progress of the current page, drawn as a capsule that fills; a progress given to another
    /// page control leaves this one.
    @objc var progress: UIPageControlProgress? {
        get { pageRecord.progress }
        set {
            guard newValue !== pageRecord.progress else { return }
            pageRecord.progress?.attach(to: nil)
            if let newValue, let other = newValue.progressRecord.pageControl, other !== self {
                other.pageRecord.progress = nil
                other.setNeedsDisplay()
            }
            pageRecord.progress = newValue
            newValue?.attach(to: self)
            setNeedsDisplay()
        }
    }

    /// The other pages' dot color.
    @objc var pageIndicatorTintColor: UIColor? {
        get { pageRecord.tint }
        set { pageRecord.tint = newValue; setNeedsDisplay() }
    }

    /// The current page's dot color.
    @objc var currentPageIndicatorTintColor: UIColor? {
        get { pageRecord.currentTint }
        set { pageRecord.currentTint = newValue; setNeedsDisplay() }
    }

    /// The background behind the dots: always for prominent, while touched for automatic, never for minimal.
    @objc var backgroundStyle: UIPageControl.BackgroundStyle {
        get { pageRecord.backgroundStyle }
        set { pageRecord.backgroundStyle = newValue; setNeedsDisplay() }
    }

    /// The order of the dots; natural is left to right.
    @objc var direction: UIPageControl.Direction {
        get { UIPageControl.Direction(rawValue: pageRecord.row.direction.rawValue) ?? .natural }
        set {
            pageRecord.row.direction = PageIndicators.Direction(rawValue: newValue.rawValue) ?? .natural
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }

    /// How the user last changed the page.
    @objc var interactionState: UIPageControl.InteractionState { pageRecord.interactionState }

    /// Whether a finger dragged along the dots changes the page as it goes.
    @objc var allowsContinuousInteraction: Bool {
        get { pageRecord.allowsContinuousInteraction }
        set { pageRecord.allowsContinuousInteraction = newValue }
    }

    /// The image of every dot without one of its own.
    @objc var preferredIndicatorImage: UIImage? {
        get { pageRecord.preferredImage }
        set { pageRecord.preferredImage = newValue; setNeedsDisplay() }
    }

    /// The image set for one page's dot.
    @objc(indicatorImageForPage:) func indicatorImage(forPage page: Int) -> UIImage? {
        checkPage(page)
        return pageRecord.images[page]
    }

    /// Sets one page's dot image.
    @objc(setIndicatorImage:forPage:) func setIndicatorImage(_ image: UIImage?, forPage page: Int) {
        checkPage(page)
        pageRecord.images[page] = image
        setNeedsDisplay()
    }

    /// The image of the current page's dot when it has none of its own.
    @objc var preferredCurrentPageIndicatorImage: UIImage? {
        get { pageRecord.preferredCurrentImage }
        set { pageRecord.preferredCurrentImage = newValue; setNeedsDisplay() }
    }

    /// The image set for one page's dot while it is current.
    @objc(currentPageIndicatorImageForPage:) func currentPageIndicatorImage(forPage page: Int) -> UIImage? {
        checkPage(page)
        return pageRecord.currentImages[page]
    }

    /// Sets one page's dot image for while it is current.
    @objc(setCurrentPageIndicatorImage:forPage:) func setCurrentPageIndicatorImage(_ image: UIImage?, forPage page: Int) {
        checkPage(page)
        pageRecord.currentImages[page] = image
        setNeedsDisplay()
    }

    /// The size of the dots of a number of pages, in the control's direction.
    @objc(sizeForNumberOfPages:) func size(forNumberOfPages pageCount: Int) -> CGSize {
        PageIndicators.size(forPages: pageCount, direction: pageRecord.row.direction)
    }

    /// Whether the dots go on showing the page before one the user chose, until `updateCurrentPageDisplay()`.
    @objc var defersCurrentPageDisplay: Bool {
        get { pageRecord.defersDisplay }
        set { pageRecord.defersDisplay = newValue }
    }

    /// Shows the current page where that waited.
    @objc func updateCurrentPageDisplay() {
        pageRecord.shownPage = nil
        setNeedsDisplay()
    }

    /// The size of the dots.
    @objc public override var intrinsicContentSize: CGSize { pageRecord.row.size }

    /// The size of the dots, whatever size is offered.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize { pageRecord.row.size }

    /// Remembers where a touch began.
    @objc(beginTrackingWithTouch:withEvent:) public override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        pageRecord.touchStart = touch.location(in: self)
        pageRecord.dragging = false
        return super.beginTracking(touch, with: event)
    }

    /// A finger that goes along the dots for more than half the way between two takes the page with it, sending value changed
    /// for each, where continuous interaction is allowed.
    @objc(continueTrackingWithTouch:withEvent:) public override func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        let point = touch.location(in: self), start = pageRecord.touchStart
        if allowsContinuousInteraction, !pageRecord.dragging {
            let along = shownRow.direction.isVertical ? point.y - start.y : point.x - start.x
            pageRecord.dragging = abs(along) > PageIndicators.pitch / 2
        }
        if pageRecord.dragging { choose(shownRow.page(nearest: point, in: bounds), .continuous) }
        return super.continueTracking(touch, with: event)
    }

    /// A tap that lifts inside moves one page toward the side of the current dot it was on, and sends
    /// value changed when the page changed.
    @objc(endTrackingWithTouch:withEvent:) public override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        super.endTracking(touch, with: event)
        guard !pageRecord.dragging else {
            pageRecord.dragging = false
            return
        }
        guard let touch else { return }
        let point = touch.location(in: self)
        guard self.point(inside: point, with: event) else { return }
        choose(shownRow.page(afterTapAt: point, in: bounds), .discrete)
    }

    /// A timer progress runs only while the control is in a window.
    @objc public override func didMoveToWindow() {
        super.didMoveToWindow()
        pageRecord.progress?.attachmentDidChange()
    }

    /// The background when the style shows one, then the dots, the current one in its own color, or
    /// as a capsule filled to the progress when there is one.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let row = shownRow
        guard row.pages > 0 else { return }
        if PageIndicators.showsBackground(style: backgroundStyle.rawValue, interacting: isHighlighted || isTracking) {
            let back = row.backgroundRect(in: bounds)
            ControlDrawing.fill(back, radius: min(back.width, back.height) / 2, color: PageControlRecord.backgroundColor, in: ctx)
        }
        let side = PageIndicators.dotDiameter
        let current = ControlDrawing.dimmed(currentPageIndicatorTintColor ?? PageControlRecord.currentColor, enabled: isEnabled)
        let other = ControlDrawing.dimmed(pageIndicatorTintColor ?? PageControlRecord.otherColor, enabled: isEnabled)
        for page in 0..<row.pages {
            if page == displayedPage, let progress = pageRecord.progress {
                let capsule = row.progressIndicatorRect(ofPage: page, in: bounds)
                ControlDrawing.fill(capsule, radius: side / 2, color: other, in: ctx)
                ControlDrawing.fill(row.filledPart(of: capsule, progress: progress.currentProgress), radius: side / 2, color: current, in: ctx)
                continue
            }
            let center = row.center(ofPage: page, in: bounds)
            let dot = CGRect(x: center.x - side / 2, y: center.y - side / 2, width: side, height: side)
            if let image = indicatorImageToDraw(forPage: page) {
                let size = image.size
                image.draw(in: CGRect(x: center.x - size.width / 2, y: center.y - size.height / 2, width: size.width, height: size.height))
            } else {
                ControlDrawing.fillCircle(dot, color: page == displayedPage ? current : other, in: ctx)
            }
        }
    }
}

extension UIPageControl {
    /// Goes to a page the user chose, which the dots show at once unless that is to wait.
    @nonobjc func choose(_ page: Int, _ interaction: UIPageControl.InteractionState) {
        let old = pageRecord.row.current, shown = pageRecord.shownPage
        guard page != old else { return }
        currentPage = page
        if defersCurrentPageDisplay { pageRecord.shownPage = shown ?? old }
        pageRecord.interactionState = interaction
        sendActions(for: .valueChanged)
    }

    /// The page the dots show.
    @nonobjc var displayedPage: Int { pageRecord.row.clamped(pageRecord.shownPage ?? pageRecord.row.current) }

    /// The row with a natural direction taken from the way the control runs.
    @nonobjc var shownRow: PageIndicators {
        var row = pageRecord.row
        if row.direction == .natural, runsRightToLeft { row.direction = .rightToLeft }
        return row
    }

    /// The image a page's dot is drawn with: its own for its state, or the preferred one.
    @nonobjc func indicatorImageToDraw(forPage page: Int) -> UIImage? {
        if page == displayedPage {
            return pageRecord.currentImages[page] ?? pageRecord.preferredCurrentImage ?? pageRecord.images[page] ?? pageRecord.preferredImage
        }
        return pageRecord.images[page] ?? pageRecord.preferredImage
    }

    /// Hides the control when it asks to be hidden with at most one page, and shows it otherwise.
    @nonobjc func updateHiddenForSinglePage() {
        guard pageRecord.hidesForSinglePage else { return }
        isHidden = pageRecord.row.pages <= 1
    }

    /// Raises for a page that is not one of the control's.
    /// QUIRK: asking for or setting the image of a page outside 0 up to the number of pages raises
    /// NSInternalInconsistencyException; observed on Mac Catalyst 27.0 by catching the exception.
    @nonobjc func checkPage(_ page: Int) {
        guard !pageRecord.row.contains(page: page) else { return }
        NSException(name: .internalInconsistencyException,
                    reason: "Page (\(page)) must be within 0 and \(pageRecord.row.pages).", userInfo: nil).raise()
    }
}

/// A page control's values, in an object of their own.
final class PageControlRecord {
    /// The dot color of the current page when none is set.
    static var currentColor: UIColor { UIColor.white }
    /// The dot color of the other pages when none is set.
    static var otherColor: UIColor { UIColor.white.withAlphaComponent(0.3) }
    /// The color of the capsule behind the dots.
    static var backgroundColor: UIColor { UIColor.black.withAlphaComponent(0.2) }

    var row = PageIndicators()
    var hidesForSinglePage = false
    var progress: UIPageControlProgress?
    var tint: UIColor?
    var currentTint: UIColor?
    var backgroundStyle = UIPageControl.BackgroundStyle.automatic
    var interactionState = UIPageControl.InteractionState.none
    var allowsContinuousInteraction = true
    var preferredImage: UIImage?
    var preferredCurrentImage: UIImage?
    var images: [Int: UIImage] = [:]
    var currentImages: [Int: UIImage] = [:]
    var defersDisplay = false
    /// The page the dots still show after the user chose another.
    var shownPage: Int?
    /// Where the touch began, and whether it drags along the dots.
    var touchStart = CGPoint.zero
    var dragging = false

    /// Forgets the images of pages that are gone.
    /// QUIRK: images set for pages beyond a smaller number of pages are gone when the pages come back;
    /// observed on Mac Catalyst 27.0, pinned by runPageControlTests.
    func dropImages(from count: Int) {
        images = images.filter { $0.key < count }
        currentImages = currentImages.filter { $0.key < count }
    }
}
