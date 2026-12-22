import Foundation
import MediaCore
import MediaPlayback
import PixelBuffers
import VideoCodec

/// A picture of a movie, in memory: rows of pixels from the top, four bytes each, in the
/// order blue, green, red, alpha. The colors aren't multiplied by the alpha, which is 255
/// where the movie has a picture and 0 where it has none.
public final class MoviePicture: Sendable {
    public let width: Int
    public let height: Int
    public let bytesPerRow: Int
    /// When in the movie it was asked for.
    public let time: MovieTime
    let buffer: PixelBuffer

    init(_ buffer: PixelBuffer, time: MovieTime) {
        self.buffer = buffer
        (width, height, bytesPerRow, self.time) = (buffer.width, buffer.height, buffer.planes[0].bytesPerRow, time)
    }

    public func withUnsafeBytes<Result>(_ body: (UnsafeRawBufferPointer) throws -> Result) rethrows -> Result {
        try buffer.withPlane(0, body)
    }
}

extension Movie {
    /// The timeline with only what is seen and heard: enabled tracks, front ones first, as
    /// the engine shows the first that has a picture.
    var laidOut: MediaTimeline {
        laidOut(tracks(usedIn: storedPreviewMode ? .preview : .movie)).timeline
    }

    /// The enabled tracks for a use, or all of them where none is marked for it, as in files
    /// from programs that don't mark them.
    private func tracks(usedIn usage: MovieTrack.Usage) -> [MovieTrack] {
        let enabled = tracks.filter(\.isEnabled), used = enabled.filter { $0.usage.contains(usage) }
        return used.contains(where: \.isVideo) || !enabled.contains(where: \.isVideo) ? used : enabled
    }

    /// Those tracks on a timeline of their own, and which of its tracks each is, by its key.
    private func laidOut(_ used: [MovieTrack]) -> (timeline: MediaTimeline, keys: [Int: Int]) {
        var laid = MediaTimeline(), keys: [Int: Int] = [:]
        for track in used.frontFirst {
            if let entry = timeline[track: track.key] { keys[track.key] = laid.addTrack(copying: entry) }
        }
        return (laid, keys)
    }

    /// What finds and decodes single pictures, and which of its tracks each track is.
    func pictureReader() -> (reader: TimelineReader, keys: [Int: Int])? {
        if let pictures { return pictures }
        let laid = laidOut(tracks.filter { $0.isEnabled && $0.isVideo })
        pictures = (try? TimelineReader(laid.timeline)).map { ($0, laid.keys) }
        return pictures
    }

    /// The picture showing now, at a size, or the movie's natural one.
    ///
    /// While the movie plays this is the picture it has got to, already decoded.
    public func currentPicture(size: MovieSize? = nil) throws -> MoviePicture {
        let time = currentTime
        if plays, let sample = player?.picture, let track = visibleTrack(at: time), let image = sample.image as? PixelBuffer {
            return try draw([(image, track)], size: size, time: time)
        }
        return try picture(at: time, size: size)
    }

    /// The picture to show now, or nil for a movie with none, or that isn't active.
    public func shownPicture(size: MovieSize? = nil) -> MoviePicture? { isActive && hasVideo ? try? currentPicture(size: size) : nil }

    /// The picture at a time: every track that has one then, the ones in front over those
    /// behind. At the end it is the last there is.
    public func picture(at time: MovieTime, size: MovieSize? = nil, usage: MovieTrack.Usage = .movie) throws -> MoviePicture {
        guard time.isNumeric, let (reader, keys) = pictureReader() else { throw MovieError.noPicture }
        var time = time.clamped(from: .zero, to: duration)
        if time >= duration, let last = try reader.pictureTime(before: duration.mediaTime) { time = MovieTime(last) }
        var found: [(PixelBuffer, MovieTrack)] = []
        for track in tracks(usedIn: usage).frontFirst.reversed() {
            guard let key = keys[track.key], let image = try reader.picture(at: time.mediaTime, track: key)?.image as? PixelBuffer else { continue }
            found.append((image, track))
        }
        guard !found.isEmpty else { throw MovieError.noPicture }
        return try draw(found, size: size, time: time)
    }

    /// The front track with something to see at a time.
    private func visibleTrack(at time: MovieTime) -> MovieTrack? {
        tracks.frontFirst.first { track in
            track.isVideo && track.isEnabled && timeline[track: track.key]?.segment(at: time.mediaTime).map { $0.content != .empty } ?? false
        }
    }

    /// Draws tracks' pictures, the first at the back, on a movie's size.
    private func draw(_ images: [(PixelBuffer, MovieTrack)], size: MovieSize?, time: MovieTime) throws -> MoviePicture {
        guard let natural = naturalBounds, !natural.size.isEmpty else { throw MovieError.noPicture }
        let target = size ?? natural.size
        let width = Int(target.width.rounded()), height = Int(target.height.rounded())
        guard (1...32768).contains(width), (1...32768).contains(height) else { throw MovieError.noPicture }
        let (sx, sy) = (Double(width) / natural.width, Double(height) / natural.height)
        // From the movie's points to the canvas's pixels.
        let canvas = MovieMatrix(a: sx, b: 0, c: 0, d: sy, x: -natural.x * sx, y: -natural.y * sy)
        let color = ColorInfo.sRGB
        var output: PixelBuffer?
        for (image, track) in images {
            let shown = track.dimensions
            guard !shown.isEmpty else { continue }
            let whole = MovieRect(x: 0, y: 0, width: Double(width), height: Double(height))
            let placed = track.matrix.scaled(canvas.a, canvas.d, movedBy: canvas.x, canvas.y)
            let source = track.shownPart(of: image)
            // Most movies are one upright track that fills the picture: that is only scaled.
            let box = placed.bounds(of: shown)
            if output == nil, placed.isUpright, box.isClose(to: whole), source.isAll(of: image) {
                output = try PixelConverter(to: .bgra8, width: width, height: height).convert(image)
                if !image.format.isYUV { output?.makeOpaque() }
                continue
            }
            let base = output ?? PixelBuffer(width: width, height: height, format: .bgra8, color: color)
            if output == nil { base.withMutablePlane(0) { _ = $0.initializeMemory(as: UInt8.self, repeating: 0) } }
            let converted = try PixelConverter(to: .bgra8).convert(image)
            let fit = MovieMatrix(a: shown.width / source.width, b: 0, c: 0, d: shown.height / source.height, x: 0, y: 0)
            converted.draw(on: base, from: source, through: placed.after(fit))
            output = base
        }
        guard let output else { throw MovieError.noPicture }
        return MoviePicture(output, time: time)
    }
}

extension [MovieTrack] {
    /// The tracks by layer, the lowest first. Of those in one layer, the first is in front.
    fileprivate var frontFirst: [MovieTrack] {
        enumerated().sorted { ($0.element.layer, $0.offset) < ($1.element.layer, $1.offset) }.map(\.element)
    }
}

extension MovieTrack {
    /// The part of a coded picture that is shown: the clean aperture in that mode, or all.
    fileprivate func shownPart(of image: PixelBuffer) -> MovieRect {
        let all = MovieSize(width: Double(image.width), height: Double(image.height))
        guard movie?.apertureMode == .clean, apertures[.clean] != nil, let clean, clean.width <= all.width, clean.height <= all.height else {
            return MovieRect(x: 0, y: 0, width: all.width, height: all.height)
        }
        return MovieRect(x: (all.width - clean.width) / 2, y: (all.height - clean.height) / 2, width: clean.width, height: clean.height)
    }
}

extension MovieRect {
    fileprivate func isClose(to other: MovieRect) -> Bool {
        abs(x - other.x) < 0.51 && abs(y - other.y) < 0.51 && abs(width - other.width) < 0.51 && abs(height - other.height) < 0.51
    }

    fileprivate func isAll(of image: PixelBuffer) -> Bool { x == 0 && y == 0 && width == Double(image.width) && height == Double(image.height) }
}

extension MovieMatrix {
    var isUpright: Bool { b == 0 && c == 0 && a > 0 && d > 0 }

    /// Another placement, then this one.
    func after(_ first: MovieMatrix) -> MovieMatrix {
        let origin = point(first.x, first.y)
        return MovieMatrix(a: a * first.a + c * first.b, b: b * first.a + d * first.b, c: a * first.c + c * first.d, d: b * first.c + d * first.d,
                           x: origin.0, y: origin.1)
    }
}

extension PixelBuffer {
    fileprivate func makeOpaque() {
        withMutablePlane(0) { bytes in
            for row in 0..<height { for x in 0..<width { bytes[row * planes[0].bytesPerRow + x * 4 + 3] = 255 } }
        }
    }

    /// Draws a part of this BGRA picture on another, taking for each pixel there the one
    /// here nearest to where its middle comes from.
    fileprivate func draw(on target: PixelBuffer, from part: MovieRect, through matrix: MovieMatrix) {
        guard let back = matrix.inverse else { return }
        let box = matrix.bounds(of: part.size), rowBytes = planes[0].bytesPerRow, targetRowBytes = target.planes[0].bytesPerRow
        func span(_ start: Double, _ length: Double, limit: Int) -> Range<Int> {
            let first = min(max(start.rounded(.down), 0), Double(limit)), last = min(max((start + length).rounded(.up), first), Double(limit))
            return Int(first)..<Int(last)
        }
        let columns = span(box.x, box.width, limit: target.width), rows = span(box.y, box.height, limit: target.height)
        guard !columns.isEmpty, !rows.isEmpty else { return }
        withPlane(0) { source in
            target.withMutablePlane(0) { bytes in
                for y in rows {
                    for x in columns {
                        let (px, py) = back.point(Double(x) + 0.5, Double(y) + 0.5)
                        guard px >= 0, py >= 0, px < part.width, py < part.height else { continue }
                        let from = min(Int(part.y + py), height - 1) * rowBytes + min(Int(part.x + px), width - 1) * 4
                        let to = y * targetRowBytes + x * 4
                        for channel in 0..<3 { bytes[to + channel] = source[from + channel] }
                        bytes[to + 3] = 255
                    }
                }
            }
        }
    }
}
