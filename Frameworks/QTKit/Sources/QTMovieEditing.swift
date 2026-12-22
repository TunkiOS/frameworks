import AppKit
import QTKitPrivate

@objc(QTMovie_Editing) @implementation
extension QTMovie {
    /// Puts another movie's selection in place of this one's. With nothing selected there, all
    /// of that movie is used.
    @objc(replaceSelectionWithSelectionFromMovie:)
    func replaceSelectionWithSelection(fromMovie movie: Any) {
        requireEditable("replaceSelectionWithSelectionFromMovie:")
        if let movie = movie as? QTMovie { model.replaceSelection(with: movie.model) }
    }

    /// Puts another movie's selection, or all of it, at this one's end.
    @objc(appendSelectionFromMovie:)
    func appendSelection(fromMovie movie: Any) {
        requireEditable("appendSelectionFromMovie:")
        if let movie = movie as? QTMovie { model.appendSelection(of: movie.model) }
    }

    /// Puts a part of a movie at a time, and moves what is there later.
    @objc(insertSegmentOfMovie:timeRange:atTime:)
    func insertSegment(of movie: QTMovie, timeRange range: QTTimeRange, at time: QTTime) {
        requireEditable("insertSegmentOfMovie:timeRange:atTime:")
        model.insert(range.movieRange, of: movie.model, at: time.movieTime)
    }

    /// Lays a part of a movie over a range of this one, faster or slower to fill it. What is
    /// there stays.
    @objc(insertSegmentOfMovie:fromRange:scaledToRange:)
    func insertSegment(of movie: QTMovie, from srcRange: QTTimeRange, scaledTo dstRange: QTTimeRange) {
        requireEditable("insertSegmentOfMovie:fromRange:scaledToRange:")
        model.add(srcRange.movieRange, of: movie.model, over: dstRange.movieRange)
    }

    /// Puts time with nothing in it in the movie.
    @objc(insertEmptySegmentAt:)
    func insertEmptySegment(at range: QTTimeRange) {
        requireEditable("insertEmptySegmentAt:")
        model.insertEmpty(range.movieRange)
    }

    /// Takes a range out, and moves what is after it earlier.
    @objc(deleteSegment:)
    func deleteSegment(_ segment: QTTimeRange) {
        requireEditable("deleteSegment:")
        model.delete(segment.movieRange)
    }

    /// Makes a range last another time, faster or slower.
    @objc(scaleSegment:newDuration:)
    func scaleSegment(_ segment: QTTimeRange, newDuration: QTTime) {
        requireEditable("scaleSegment:newDuration:")
        model.scale(segment.movieRange, to: newDuration.movieTime)
    }

    /// Shows an image at the movie's end. The attributes give its codec and quality, and the
    /// time scale of the track it goes in when that is new.
    @objc(addImage:forDuration:withAttributes:)
    func add(_ image: NSImage, forDuration duration: QTTime, withAttributes attributes: [AnyHashable: Any]?) {
        requireEditable("addImage:forDuration:withAttributes:")
        guard let picture = MovieImage(image) else { return }
        try? model.add(picture, for: duration.movieTime, codec: attributes?[QTAddImageCodecType] as? String,
                       quality: (attributes?[QTAddImageCodecQuality] as? NSNumber)?.intValue, scale: (attributes?[QTTrackTimeScaleAttribute] as? NSNumber)?.int64Value)
    }

    /// Adds a track with a part of another movie's in it, and returns it.
    @objc(insertSegmentOfTrack:timeRange:atTime:)
    func insertSegment(of track: QTTrack, timeRange range: QTTimeRange, at time: QTTime) -> QTTrack? {
        requireEditable("insertSegmentOfTrack:timeRange:atTime:")
        return track.track.flatMap { model.addTrack(with: range.movieRange, of: $0, at: time.movieTime) }.map(object(for:))
    }

    /// The same, faster or slower to fill a range.
    @objc(insertSegmentOfTrack:fromRange:scaledToRange:)
    func insertSegment(of track: QTTrack, from srcRange: QTTimeRange, scaledTo dstRange: QTTimeRange) -> QTTrack? {
        requireEditable("insertSegmentOfTrack:fromRange:scaledToRange:")
        return track.track.flatMap { model.addTrack(with: srcRange.movieRange, of: $0, over: dstRange.movieRange) }.map(object(for:))
    }

    @objc(removeTrack:)
    func removeTrack(_ track: QTTrack) {
        requireEditable("removeTrack:")
        if let track = track.track { model.remove(track) }
    }

    /// The same as `insertSegmentOfTrack:timeRange:atTime:`.
    @objc(trackByInsertingSegmentOfTrack:timeRange:atTime:)
    func track(byInsertingSegmentOf track: QTTrack, timeRange range: QTTimeRange, at time: QTTime) -> QTTrack? {
        insertSegment(of: track, timeRange: range, at: time)
    }

    /// The same as `insertSegmentOfTrack:fromRange:scaledToRange:`.
    @objc(trackByInsertingSegmentOfTrack:fromRange:scaledToRange:)
    func track(byInsertingSegmentOf track: QTTrack, from srcRange: QTTimeRange, scaledTo dstRange: QTTimeRange) -> QTTrack? {
        insertSegment(of: track, from: srcRange, scaledTo: dstRange)
    }
}

extension MovieImage {
    /// An image drawn at its size, a pixel for each point, on black.
    init?(_ image: NSImage) {
        let width = Int(image.size.width.rounded()), height = Int(image.size.height.rounded())
        guard (1...16384).contains(width), (1...16384).contains(height), let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: space,
                                      bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else { return nil }
        let box = NSRect(x: 0, y: 0, width: width, height: height)
        context.setFillColor(CGColor(gray: 0, alpha: 1))
        context.fill(box)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        image.draw(in: box)
        NSGraphicsContext.restoreGraphicsState()
        guard let bytes = context.data else { return nil }
        self.init(width: width, height: height, bytesPerRow: context.bytesPerRow, bytes: Data(bytes: bytes, count: context.bytesPerRow * height))
    }
}
