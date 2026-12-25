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
    /// The characters before the ellipsis are those that fit in half of the width the ellipsis
    /// leaves, without white space at their end. The characters after it are as many as then fit,
    /// without white space at their start: seven characters' room keeps three and four, and
    /// `ab  cdefghij  kl` with that room is drawn as `ab…j  kl`. When no character fits before
    /// the ellipsis none is kept after it either, though one would fit.
    public static func middleCut(ends: [Double], isSpace: [Bool] = [], ellipsis: (Int) -> Double, available: Double) -> (head: Int, tail: Int)? {
        guard let whole = ends.last else { return nil }
        if whole <= available + slack { return nil }
        let half = (available - ellipsis(0)) / 2
        var head = ends.firstIndex { $0 > half + slack } ?? ends.count
        while head > 0, head - 1 < isSpace.count, isSpace[head - 1] { head -= 1 }
        guard head > 0, head < ends.count else { return (0, 0) }
        let taken = ends[head - 1] + ellipsis(head)
        var tail = 0
        for count in stride(from: 1, through: ends.count - head, by: 1) {
            guard taken + whole - ends[ends.count - count - 1] <= available + slack else { break }
            tail = count
        }
        while tail > 0, ends.count - tail < isSpace.count, isSpace[ends.count - tail] { tail -= 1 }
        return (head, tail)
    }
}
