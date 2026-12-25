/// Where one line of text that is too wide for its place is cut at its tail, its head or its
/// middle, as observed by drawing the system's `UITextField` into a bitmap on Mac Catalyst 27.0
/// with a fixed-pitch font and no tightening: an ellipsis stands for the characters left out, and
/// the line with its ellipsis is no wider than the place.
///
/// The widths are the caller's: this file measures nothing. Characters are counted in the order
/// they are read, whichever way they run across the line.
public enum LineTruncation {
    /// How far past the available width a line may reach and still count as fitting. A line of
    /// seven advances of 8.4287109375 points is drawn in 59 points, a thousandth too narrow; one of
    /// fourteen is not drawn in 118 points, two thousandths too narrow.
    public static let slack = 0.0015

    /// The width a line may take in a place: the place's width taken up to a whole pixel. With two
    /// pixels to a point, a line 16.857 points wide is whole in 16.55 points and cut in 16.5.
    public static func available(width: Double, scale: Double) -> Double {
        guard scale > 0, width.isFinite else { return width }
        return (width * scale).rounded(.up) / scale
    }

    /// How far past a whole pixel an edge of a field's text rectangle may lie and still be taken as lying on it, in
    /// pixels.
    public static let pixelTolerance = 0.0001

    /// The rectangle a field gives its text, from the one its border leaves: each edge moved out to a whole pixel,
    /// unless it lies within `pixelTolerance` past one. With two pixels to a point, a rectangle from 0.1 to 50.4 across
    /// and from 0.6 to 20.7 down runs from 0 to 50.5 and from 0.5 to 21, and one 100.25 wide from zero is 100.5 wide, so
    /// a font that shrinks to fit is fitted to 100.5.
    /// QUIRK: an edge a little past a whole pixel stays on it: a rectangle 100.00004 points wide from zero is 100 wide
    /// and one 100.00006 wide is 100.5, one that ends at 1.5000000000000002 (0.1 and 1.4000000000000001) ends at 1.5,
    /// and one that starts at -0.00004 starts at 0 where one that starts at -0.00006 starts at -0.5. The change lies
    /// at 0.00005 points for edges at 1, 10, 100, 1000, 4096 and 100000 points, on either side and either axis and
    /// with every border style; observed with `textRect(forBounds:)` on Mac Catalyst 27.0 (two pixels to a point, so
    /// whether the tolerance is one of points or of pixels was not observed), pinned by LineTruncationTests and
    /// FontMetricsTests.
    public static func textRoom(minX: Double, minY: Double, maxX: Double, maxY: Double, scale: Double)
        -> (minX: Double, minY: Double, maxX: Double, maxY: Double) {
        guard scale > 0, minX.isFinite, minY.isFinite, maxX.isFinite, maxY.isFinite else { return (minX, minY, maxX, maxY) }
        func down(_ value: Double) -> Double { (value * scale + pixelTolerance).rounded(.down) / scale }
        func up(_ value: Double) -> Double { (value * scale - pixelTolerance).rounded(.up) / scale }
        return (down(minX), down(minY), up(maxX), up(maxY))
    }

    /// How many characters stay before the ellipsis, or nil when the whole line fits and nothing is
    /// cut.
    ///
    /// - Parameters:
    ///   - ends: for each character of the line in order, the distance from the line's start to
    ///     the character's end. A character here is whatever the caller never splits: a letter
    ///     with its combining marks, an emoji sequence.
    ///   - isSpace: for each character, whether it is white space. Missing entries count as not.
    ///   - ellipsis: the ellipsis's width.
    ///   - available: the width the line may take.
    ///
    /// The longest run of characters that fits together with the ellipsis is kept, and white space
    /// at its end is then left out, so `abcd  efghijkl` cut after its sixth character is drawn as
    /// `abcd…`. When not even one character fits beside the ellipsis the result is 0: the ellipsis
    /// is drawn alone, also where it is wider than the place.
    public static func tailCut(ends: [Double], isSpace: [Bool] = [], ellipsis: Double, available: Double) -> Int? {
        guard let whole = ends.last else { return nil }
        if whole <= available + slack { return nil }
        var kept = 0
        for (index, end) in ends.enumerated() {
            guard end + ellipsis <= available + slack else { break }
            kept = index + 1
        }
        while kept > 0, kept - 1 < isSpace.count, isSpace[kept - 1] { kept -= 1 }
        return kept
    }

    /// The first character that ends outside the width a line may take, or nil when every one
    /// ends inside it.
    ///
    /// The ellipsis of a line cut at its tail is as wide as it would be written like this
    /// character: ten letters of 8.43 points followed by ones twice as large keep nine in 100
    /// points, where a tenth would fit beside an ellipsis of its own size.
    public static func firstOutside(ends: [Double], available: Double) -> Int? {
        ends.firstIndex { $0 > available + slack }
    }

    /// How many characters stay after the ellipsis of a line cut at its head, or nil when the
    /// whole line fits and nothing is cut.
    ///
    /// The parameters are those of `tailCut`. The longest run of characters at the end that fits
    /// together with the ellipsis is kept, and white space at its start is then left out, so
    /// `abcdefgh  ijkl` with room for six characters is drawn as `…ijkl`. When no character fits
    /// beside the ellipsis the result is 0.
    public static func headCut(ends: [Double], isSpace: [Bool] = [], ellipsis: Double, available: Double) -> Int? {
        guard let whole = ends.last else { return nil }
        if whole <= available + slack { return nil }
        var kept = 0
        for count in 1...ends.count {
            let before = count == ends.count ? 0 : ends[ends.count - count - 1]
            guard ellipsis + whole - before <= available + slack else { break }
            kept = count
        }
        while kept > 0, ends.count - kept < isSpace.count, isSpace[ends.count - kept] { kept -= 1 }
        return kept
    }

    /// How many characters stay before and after the ellipsis of a line cut in its middle, or nil
    /// when the whole line fits and nothing is cut.
    ///
    /// - Parameters:
    ///   - ends, isSpace, available: as for `tailCut`.
    ///   - ellipsis: the width of an ellipsis that stands where the character of an index did.
    ///
    /// The characters before the ellipsis are those that fit in half of the width that the
    /// ellipsis standing after them leaves, without white space at their end. The characters after
    /// it are as many as then fit, without white space at their start: seven characters' room
    /// keeps three and four, and `ab  cdefghij  kl` with that room is drawn as `ab…j  kl`. While
    /// the characters before the ellipsis are no wider than those after it, and one more of them
    /// fits with the ellipsis that would follow it, that one stays too: ten letters of 8.43 points
    /// before eight of twice the size keep five and two in 90 points, where half the room holds
    /// four. When no character fits before the ellipsis none is kept after it either, though one
    /// would fit.
    public static func middleCut(ends: [Double], isSpace: [Bool] = [], ellipsis: (Int) -> Double, available: Double) -> (head: Int, tail: Int)? {
        guard let whole = ends.last else { return nil }
        if whole <= available + slack { return nil }
        let count = ends.count
        func space(_ index: Int) -> Bool { index < isSpace.count && isSpace[index] }
        var head = 0
        for kept in stride(from: 1, to: count, by: 1) {
            guard ends[kept - 1] <= (available - ellipsis(kept)) / 2 + slack else { break }
            head = kept
        }
        while head > 0, space(head - 1) { head -= 1 }
        // The width of the last characters of the line, and how many of them fit beside a head.
        func after(_ tail: Int) -> Double { tail > 0 ? whole - ends[count - tail - 1] : 0 }
        func fitting(beside head: Int) -> Int {
            let taken = (head > 0 ? ends[head - 1] : 0) + ellipsis(head)
            var tail = 0
            for kept in stride(from: 1, through: count - head, by: 1) {
                guard taken + whole - (kept == count ? 0 : ends[count - kept - 1]) <= available + slack else { break }
                tail = kept
            }
            return tail
        }
        var tail = fitting(beside: head)
        while head + tail < count - 1, !space(head) {
            guard (head > 0 ? ends[head - 1] : 0) <= after(tail) + slack,
                  ends[head] + ellipsis(head + 1) + after(tail) <= available + slack else { break }
            head += 1
        }
        guard head > 0 else { return (0, 0) }
        while tail > 0, space(count - tail) { tail -= 1 }
        return (head, tail)
    }

    /// Whether the ellipsis of a cut line runs right to left, given the way the paragraph runs
    /// and the ways the first and the last of the characters it stands for ran.
    ///
    /// The ellipsis sits as deep in the line's directions as the deeper of the two: in a paragraph
    /// that runs right to left it runs left to right as soon as one of them does, so the ellipsis
    /// that ends a line of digits before Hebrew letters stands to the right of the digits kept;
    /// in a paragraph that runs left to right it runs right to left as soon as one of them does.
    public static func ellipsisRunsRightToLeft(paragraph: Bool, first: Bool, last: Bool) -> Bool {
        paragraph ? first && last : first || last
    }

    /// The room a field keeps free beside text whose font it shrinks to fit.
    public static let shrinkMargin = 13.0

    /// How far past the room a line may reach when a font is fitted to it: nothing that can be measured. The millionth
    /// is for the arithmetic only.
    /// QUIRK: seventeen `h` of Helvetica at 11 points, 104.0005 points wide, do not fit with their margin in 117 points:
    /// the font stays at 10 until the room is 117.5, and for the same text given without attributes, its width taken up
    /// to 105, until it is 118; observed with the font sizes a field that shrinks its font takes in fields a sixteenth
    /// of a point apart on Mac Catalyst 27.0, pinned by
    /// LineTruncationTests.aLineHalfAThousandthTooWideDoesNotFitAShrinkingFont and FontMetricsTests.
    public static let shrinkSlack = 0.000001

    /// The font size a field that shrinks its font to fit takes for a line the first time, when
    /// its font is still the one it was given.
    ///
    /// - Parameters:
    ///   - size: the font size the field was given.
    ///   - minimum: the smallest size it may go to.
    ///   - room: the width of the field's text rectangle.
    ///   - wholePoints: whether the line's width is taken up to a whole point first, as it is
    ///     for text given without attributes.
    ///   - width: the line's width at a font size.
    ///
    /// The sizes tried are the given one and those a whole point apart below it, down to the
    /// minimum and no further than above zero, then the minimum itself. The largest at which the
    /// line and the margin fit the room is taken: 18 letters of 8.43 points at 14 are set at 13
    /// in 160 points. When none fits, the size is the minimum, or the given one where the minimum
    /// is zero. A minimum above the given size leaves it alone.
    public static func shrunkFontSize(size: Double, minimum: Double, room: Double, wholePoints: Bool, width: (Double) -> Double) -> Double {
        refittedFontSize(current: size, given: size, minimum: minimum, room: room, wholePoints: wholePoints, width: width)
    }

    /// The font size a field that shrinks its font to fit takes for a line when it is laid out,
    /// from the size it has now.
    ///
    /// - Parameters:
    ///   - current: the size the field's font has now: the given one, or the one an earlier
    ///     layout left it at.
    ///   - given: the size of the font the field was given.
    ///   - minimum: the smallest size it may go to.
    ///   - room: the width of the field's text rectangle.
    ///   - wholePoints: whether the line's width is taken up to a whole point first, as it is
    ///     for text given without attributes.
    ///   - width: the line's width at a font size.
    ///
    /// A field goes on from where it is, not from the size it was given. Eighteen letters 0.602
    /// of the font size wide, given at 14 points with a minimum of 7, are at 8 points in 100;
    /// what a later layout makes of that depends on which of three ways the line lies:
    ///
    /// - Too wide with its margin: the sizes whole points below the current one are tried, down
    ///   to above the minimum and above zero, and the first that fits is taken; when none does,
    ///   the minimum is, or with a minimum of zero the size stays. A minimum above the current
    ///   size leaves it alone, so with the minimum raised to 10 the 8 points stay in 90.
    /// - Narrower than the room and below the given size: the size grows by whole points, and
    ///   last to the given size, for as long as the line still fits. The result is no smaller
    ///   than the minimum, which may put it above the given size: with the minimum raised to 10
    ///   the 8 points become 10 in 101, where 9 would not fit either, and 20 with a minimum
    ///   of 20.
    /// - Exactly as wide as the room, or at or above the given size and not too wide: the size
    ///   stays, as the 8 points do in 100 with a minimum of 10, and as 20 points do in any
    ///   width that holds them.
    public static func refittedFontSize(current: Double, given: Double, minimum: Double, room: Double, wholePoints: Bool,
                                        width: (Double) -> Double) -> Double {
        guard current > 0 else { return current }
        func needed(_ size: Double) -> Double {
            (wholePoints ? (width(size) - shrinkSlack).rounded(.up) : width(size)) + shrinkMargin
        }
        let now = needed(current)
        if now > room + shrinkSlack {
            guard minimum <= current else { return current }
            var candidate = current - 1
            while candidate > 0, candidate > minimum {
                if needed(candidate) <= room + shrinkSlack { return candidate }
                candidate -= 1
            }
            return minimum > 0 ? minimum : current
        }
        guard now < room - shrinkSlack, current < given else { return current }
        var size = current
        while size < given {
            let next = min(size + 1, given)
            guard needed(next) <= room + shrinkSlack else { break }
            size = next
        }
        return max(size, minimum)
    }

    /// The height of the line a secure field's discs are centered as: the ascent and the descent
    /// of the font of the text they hide, each taken to the nearest whole point.
    ///
    /// Menlo at 14 points, 12.995 up and 3.302 down, gives 16; Helvetica, 10.780 and 3.220,
    /// gives 14; Zapfino, 26.25 and 21.035, gives 47.
    public static func secureLineHeight(ascender: Double, descender: Double) -> Double {
        ascender.magnitude.rounded(.toNearestOrAwayFromZero) + descender.magnitude.rounded(.toNearestOrAwayFromZero)
    }

    /// Where the top of a secure field's line of discs lies: centered on `middle` as a line of
    /// `height`, then moved down to the next whole pixel of the place it is drawn in.
    ///
    /// On 30 with one pixel to a point, a line 16 high starts at 22, one 15 high at 23 and one
    /// 14 high at 23; with two pixels to a point the line 15 high starts at 22.5.
    public static func secureLineTop(middle: Double, height: Double, scale: Double) -> Double {
        let pixels = scale > 0 ? scale : 1
        return ((middle - height / 2) * pixels - slack).rounded(.up) / pixels
    }

    /// The font sizes at which the distance between a secure field's discs was recorded, with
    /// that distance as a part of the font size.
    private static let discPitches: [(size: Double, perPoint: Double)] = [
        (7, 0.68164), (8, 0.67969), (9, 0.67285), (10, 0.66602), (11, 0.65820), (12, 0.65137), (13, 0.64404), (14, 0.63867),
        (15, 0.63281), (16, 0.62842), (17, 0.62256), (18, 0.61652), (19, 0.61000), (20, 0.60142), (21, 0.60310), (22, 0.60478),
        (23, 0.60841), (24, 0.61204), (25, 0.61333), (26, 0.61510), (27, 0.61639), (28, 0.61816), (29, 0.61768), (30, 0.61768),
        (31, 0.61719), (32, 0.61719), (33, 0.61621), (34, 0.61572), (35, 0.61523), (36, 0.61475), (37, 0.61426), (38, 0.61426),
        (39, 0.61377), (40, 0.61377), (41, 0.61328), (42, 0.61328), (43, 0.61279), (44, 0.61279), (45, 0.61230), (46, 0.61230),
        (47, 0.61182), (48, 0.61182), (64, 0.60791), (80, 0.60449),
    ]

    /// How far the discs a secure field draws for text of a font size are apart, from the start
    /// of one to the start of the next.
    ///
    /// The distance is no fixed part of the size: 8.94 points at 14, 10.58 at 17, 12.03 at 20 and
    /// 17.31 at 28. It is the width the system font gives U+2981 at each size, recorded at the
    /// sizes of the table; a size between two of them takes the part between theirs, and one
    /// outside the table the nearest.
    public static func secureDiscPitch(fontSize: Double) -> Double {
        guard fontSize > 0, let first = discPitches.first, let last = discPitches.last else { return 0 }
        if fontSize <= first.size { return fontSize * first.perPoint }
        if fontSize >= last.size { return fontSize * last.perPoint }
        let upper = discPitches.firstIndex { $0.size >= fontSize } ?? discPitches.count - 1
        let low = discPitches[upper - 1], high = discPitches[upper]
        let part = (fontSize - low.size) / (high.size - low.size)
        return fontSize * (low.perPoint + (high.perPoint - low.perPoint) * part)
    }
}
