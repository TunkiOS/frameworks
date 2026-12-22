/// A rectangle of a picture's pixels.
public struct PictureRegion: Equatable, Sendable {
    public var x: Int
    public var y: Int
    public var width: Int
    public var height: Int

    public init(x: Int = 0, y: Int = 0, width: Int, height: Int) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    /// The nearest region inside `whole` that begins and ends on a format's chroma samples.
    func aligned(to format: PictureFormat, within whole: PictureRegion) -> PictureRegion {
        guard self != whole else { return whole }
        let step = format.isYUV ? 2 : 1
        func span(_ start: Int, _ length: Int, _ limit: Int) -> (start: Int, length: Int) {
            let first = min(max(0, start), limit - 1) / step * step
            let available = limit - first
            return (first, max(min(step, available), min(length, available) / step * step))
        }
        let across = span(x, width, whole.width), down = span(y, height, whole.height)
        return PictureRegion(x: across.start, y: down.start, width: across.length, height: down.length)
    }
}

/// The part of a picture that is meant to be seen, its offsets measured between the centers.
public struct CleanAperture: Equatable, Sendable {
    public var width: Double
    public var height: Double
    public var horizontalOffset: Double
    public var verticalOffset: Double

    /// Nil for a size or an offset that no region has.
    public init?(width: Double, height: Double, horizontalOffset: Double = 0, verticalOffset: Double = 0) {
        let limit = 1e6
        guard width > 0, height > 0, width < limit, height < limit, abs(horizontalOffset) < limit, abs(verticalOffset) < limit else { return nil }
        self.width = width
        self.height = height
        self.horizontalOffset = horizontalOffset
        self.verticalOffset = verticalOffset
    }

    /// Its pixels in a picture of a size.
    func region(in whole: PictureRegion) -> PictureRegion {
        let x = (Double(whole.width) - width) / 2 + horizontalOffset, y = (Double(whole.height) - height) / 2 + verticalOffset
        return PictureRegion(x: Int(x.rounded()), y: Int(y.rounded()),
                             width: max(1, Int(width.rounded())), height: max(1, Int(height.rounded())))
    }

    /// The same part of the picture once it is stretched.
    public func scaled(horizontally: Double, vertically: Double) -> CleanAperture {
        var result = self
        result.width *= horizontally
        result.horizontalOffset *= horizontally
        result.height *= vertically
        result.verticalOffset *= vertically
        return result
    }
}

/// The shape of a picture's pixels.
public struct PixelAspectRatio: Equatable, Sendable {
    public var horizontal: Int
    public var vertical: Int

    /// Nil unless both spacings are positive.
    public init?(horizontal: Int, vertical: Int) {
        guard (1...Int(Int32.max)).contains(horizontal), (1...Int(Int32.max)).contains(vertical) else { return nil }
        self.horizontal = horizontal
        self.vertical = vertical
    }

    var value: Double { Double(horizontal) / Double(vertical) }

    /// The shape the pixels need for a picture stretched to another size to look as it did.
    public func stretched(from source: (width: Int, height: Int), to destination: (width: Int, height: Int)) -> PixelAspectRatio {
        func reduced(_ a: Int, _ b: Int) -> (Int, Int) {
            var (divisor, rest) = (a, b)
            while rest != 0 { (divisor, rest) = (rest, divisor % rest) }
            return (a / divisor, b / divisor)
        }
        // Each factor is reduced before it is multiplied, so that none overflows.
        let across = reduced(source.width, destination.width), down = reduced(destination.height, source.height)
        let scale = reduced(across.0 * down.0, across.1 * down.1), own = reduced(horizontal, vertical)
        let first = reduced(own.0, scale.1), second = reduced(scale.0, own.1)
        let (h, a) = first.0.multipliedReportingOverflow(by: second.0), (v, b) = first.1.multipliedReportingOverflow(by: second.1)
        return a || b ? self : PixelAspectRatio(horizontal: h, vertical: v) ?? self
    }
}

/// How a picture is fitted to a buffer of another shape, by the names the properties use.
public enum ScalingMode: String, CaseIterable, Sendable {
    case normal = "Normal"
    case crop = "CropSourceToCleanAperture"
    case letterbox = "Letterbox"
    case trim = "Trim"
}

/// Which of the source's pixels go to which of the destination's.
struct TransferLayout: Equatable {
    var source: PictureRegion
    var target: PictureRegion

    init(source input: Picture, destination output: Picture, options: TransferOptions) {
        let all = PictureRegion(width: input.width, height: input.height)
        let whole = PictureRegion(width: output.width, height: output.height)
        guard options.mode != .normal else {
            (source, target) = (all, whole)
            return
        }
        var from = options.sourceAperture?.region(in: all).clamped(to: all) ?? all
        var into = options.destinationAperture?.region(in: whole).clamped(to: whole) ?? whole
        // The source's width for each unit of height, counted in the destination's pixels. A
        // destination with no shape of its own has the source's.
        let pixels = options.destinationAspect.map { (options.sourceAspect?.value ?? 1) / $0.value } ?? 1
        let shape = Double(from.width) * pixels / Double(from.height), room = Double(into.width) / Double(into.height)
        switch options.mode {
        case .normal, .crop: break
        case .letterbox:
            if shape < room {
                into.narrow(to: Double(into.height) * shape)
            } else {
                into.shorten(to: Double(into.width) / shape)
            }
        case .trim:
            if shape > room {
                from.narrow(to: Double(from.height) * room / pixels)
            } else {
                from.shorten(to: Double(from.width) * pixels / room)
            }
        }
        source = from.aligned(to: input.format, within: all)
        target = into.aligned(to: output.format, within: whole)
    }
}

private extension PictureRegion {
    func clamped(to whole: PictureRegion) -> PictureRegion {
        let left = min(max(0, x), whole.width - 1), top = min(max(0, y), whole.height - 1)
        let right = min(max(left + 1, x + width), whole.width), bottom = min(max(top + 1, y + height), whole.height)
        return PictureRegion(x: left, y: top, width: right - left, height: bottom - top)
    }

    /// Takes as much off the left as off the right.
    mutating func narrow(to width: Double) {
        let kept = min(self.width, max(1, Int(width.rounded())))
        x += (self.width - kept) / 2
        self.width = kept
    }

    /// Takes as much off the top as off the bottom.
    mutating func shorten(to height: Double) {
        let kept = min(self.height, max(1, Int(height.rounded())))
        y += (self.height - kept) / 2
        self.height = kept
    }
}
