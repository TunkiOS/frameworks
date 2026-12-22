import AppKit
import QTKitPrivate

/// A track of a movie: media laid out in the movie's time, and how it is seen or heard.
@objc @implementation
extension QTTrack {
    /// The track, which a track object made with `init` has none of.
    @nonobjc fileprivate(set) final var track: MovieTrack?
    @nonobjc fileprivate final weak var owner: QTMovie?
    @nonobjc fileprivate final var mediaObject: QTMedia?

    @nonobjc convenience init(_ track: MovieTrack, of movie: QTMovie) {
        self.init()
        (self.track, owner) = (track, movie)
    }

    /// The movie the track is in, or nil once it was taken out.
    func movie() -> QTMovie? { track?.movie == nil ? nil : owner }

    /// What the track is made of.
    func media() -> QTMedia? {
        if mediaObject == nil, let track { mediaObject = QTMedia(track, of: self) }
        return mediaObject
    }

    /// Whether the track is seen and heard.
    func isEnabled() -> Bool { track?.isEnabled ?? false }

    func setEnabled(_ enabled: Bool) { track?.isEnabled = enabled }

    /// How loud the track is, from 0 to 1.
    func volume() -> Float { Float(track?.volume ?? 0) }

    func setVolume(_ volume: Float) { track?.volume = Double(volume) }

    /// Every attribute with a value.
    func trackAttributes() -> [AnyHashable: Any] {
        var attributes: [AnyHashable: Any] = [:]
        for key in Self.attributeKeys { attributes[key] = attribute(forKey: key) }
        return attributes
    }

    /// Sets attributes. Those that can't be set are passed over.
    func setTrackAttributes(_ attributes: [AnyHashable: Any]?) {
        for (key, value) in attributes ?? [:] { if let key = key as? String { setAttribute(value, forKey: key) } }
    }

    /// The value of an attribute, or nil for one the track doesn't have.
    @objc(attributeForKey:)
    func attribute(forKey attributeKey: String) -> Any? {
        guard let track else { return nil }
        switch attributeKey {
        case QTTrackBoundsAttribute:
            let bounds = track.bounds
            return NSValue(rect: NSRect(x: bounds.x, y: bounds.y, width: bounds.width, height: bounds.height))
        case QTTrackCreationTimeAttribute: return track.creation
        case QTTrackDimensionsAttribute: return NSValue(size: track.dimensions.nsSize)
        case QTTrackDisplayNameAttribute: return track.displayName ?? track.typeName
        case QTTrackEnabledAttribute: return NSNumber(value: track.isEnabled)
        case QTTrackFormatSummaryAttribute: return track.formatSummary
        case QTTrackIsChapterTrackAttribute: return NSNumber(value: track.isChapterTrack)
        case QTTrackHasApertureModeDimensionsAttribute: return NSNumber(value: track.hasApertureDimensions)
        case QTTrackIDAttribute: return NSNumber(value: track.id)
        case QTTrackLayerAttribute: return NSNumber(value: Int16(clamping: track.layer))
        case QTTrackMediaTypeAttribute: return track.mediaType
        case QTTrackModificationTimeAttribute: return track.modification
        case QTTrackRangeAttribute: return NSValue(qtTimeRange: QTTimeRange(track.range))
        case QTTrackTimeScaleAttribute: return NSNumber(value: track.movie?.timeScale ?? 0)
        case QTTrackUsageInMovieAttribute: return NSNumber(value: track.usage.contains(.movie))
        case QTTrackUsageInPosterAttribute: return NSNumber(value: track.usage.contains(.poster))
        case QTTrackUsageInPreviewAttribute: return NSNumber(value: track.usage.contains(.preview))
        case QTTrackVolumeAttribute: return NSNumber(value: Float(track.volume))
        default: return nil
        }
    }

    /// Sets an attribute. One that can't be set, or a value of another kind, changes nothing.
    @objc(setAttribute:forKey:)
    func setAttribute(_ value: Any?, forKey attributeKey: String) {
        guard let track else { return }
        let number = value as? NSNumber, flag = number?.boolValue, boxed = number == nil ? value as? NSValue : nil
        switch attributeKey {
        case QTTrackBoundsAttribute:
            guard let rect = boxed?.rectValue else { return }
            track.bounds = MovieRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height)
        case QTTrackCreationTimeAttribute: if let date = value as? Date { track.creation = date }
        case QTTrackDimensionsAttribute: if let size = boxed?.sizeValue { track.dimensions = MovieSize(size) }
        case QTTrackDisplayNameAttribute: track.displayName = value as? String
        case QTTrackEnabledAttribute: if let flag { track.isEnabled = flag }
        case QTTrackLayerAttribute: if let number { track.layer = number.intValue }
        case QTTrackModificationTimeAttribute: if let date = value as? Date { track.modification = date }
        case QTTrackUsageInMovieAttribute: if let flag { track.setUsage(.movie, flag) }
        case QTTrackUsageInPosterAttribute: if let flag { track.setUsage(.poster, flag) }
        case QTTrackUsageInPreviewAttribute: if let flag { track.setUsage(.preview, flag) }
        case QTTrackVolumeAttribute: if let number { track.volume = number.doubleValue }
        default: break
        }
    }

    /// Puts a part of another track at a time, and moves what is there later, in this track only.
    @objc(insertSegmentOfTrack:timeRange:atTime:)
    func insertSegment(of track: QTTrack, timeRange range: QTTimeRange, at time: QTTime) {
        owner?.requireEditable("insertSegmentOfTrack:timeRange:atTime:")
        if let source = track.track { self.track?.insert(range.movieRange, of: source, at: time.movieTime) }
    }

    /// The same, faster or slower to fill a range.
    @objc(insertSegmentOfTrack:fromRange:scaledToRange:)
    func insertSegment(of track: QTTrack, from srcRange: QTTimeRange, scaledTo dstRange: QTTimeRange) {
        owner?.requireEditable("insertSegmentOfTrack:fromRange:scaledToRange:")
        if let source = track.track { self.track?.insert(srcRange.movieRange, of: source, over: dstRange.movieRange) }
    }

    /// Puts time with nothing in it in the track.
    @objc(insertEmptySegmentAt:)
    func insertEmptySegment(at range: QTTimeRange) {
        owner?.requireEditable("insertEmptySegmentAt:")
        track?.insertEmpty(range.movieRange)
    }

    /// Takes a range out, and moves what is after it in the track earlier.
    @objc(deleteSegment:)
    func deleteSegment(_ segment: QTTimeRange) {
        owner?.requireEditable("deleteSegment:")
        track?.delete(segment.movieRange)
    }

    /// Makes a range last another time, faster or slower.
    @objc(scaleSegment:newDuration:)
    func scaleSegment(_ segment: QTTimeRange, newDuration: QTTime) {
        owner?.requireEditable("scaleSegment:newDuration:")
        track?.scale(segment.movieRange, to: newDuration.movieTime)
    }

    /// Shows an image at the end of a video track, with the codec and quality the attributes give.
    @objc(addImage:forDuration:withAttributes:)
    func add(_ image: NSImage, forDuration duration: QTTime, withAttributes attributes: [AnyHashable: Any]?) {
        owner?.requireEditable("addImage:forDuration:withAttributes:")
        guard let picture = MovieImage(image) else { return }
        try? track?.add(picture, for: duration.movieTime, codec: attributes?[QTAddImageCodecType] as? String,
                        quality: (attributes?[QTAddImageCodecQuality] as? NSNumber)?.intValue)
    }
}

@objc(QTTrack_VisualSupport) @implementation
extension QTTrack {
    /// The track's size in an aperture mode.
    @objc(apertureModeDimensionsForMode:)
    func apertureModeDimensions(forMode mode: String) -> NSSize {
        MovieApertureMode(mode).flatMap { track?.dimensions(for: $0).nsSize } ?? .zero
    }

    @objc(setApertureModeDimensions:forMode:)
    func setApertureModeDimensions(_ dimensions: NSSize, forMode mode: String) {
        if let mode = MovieApertureMode(mode) { track?.setDimensions(MovieSize(dimensions), for: mode) }
    }

    /// Works out the size for each mode from the shape of the pixels and the clean aperture.
    func generateApertureModeDimensions() { track?.generateApertureDimensions() }

    func removeApertureModeDimensions() { track?.removeApertureDimensions() }

    /// The items every format has a name for, under those common names.
    func commonMetadata() -> [Any] { (track?.commonMetadata ?? []).map(QTMetadataItem.init) }

    /// The formats the track has metadata in.
    func availableMetadataFormats() -> [Any] { track?.metadataFormats ?? [] }

    @objc(metadataForFormat:)
    func metadata(forFormat format: String) -> [Any] { (track?.metadata(inFormat: format) ?? []).map(QTMetadataItem.init) }
}

extension QTTrack {
    @nonobjc fileprivate static let attributeKeys = [
        QTTrackBoundsAttribute, QTTrackCreationTimeAttribute, QTTrackDimensionsAttribute, QTTrackDisplayNameAttribute, QTTrackEnabledAttribute,
        QTTrackFormatSummaryAttribute, QTTrackIsChapterTrackAttribute, QTTrackHasApertureModeDimensionsAttribute, QTTrackIDAttribute,
        QTTrackLayerAttribute, QTTrackMediaTypeAttribute, QTTrackModificationTimeAttribute, QTTrackRangeAttribute, QTTrackTimeScaleAttribute,
        QTTrackUsageInMovieAttribute, QTTrackUsageInPosterAttribute, QTTrackUsageInPreviewAttribute, QTTrackVolumeAttribute,
    ]
}

extension MovieTrack {
    /// What to call a track with no name of its own.
    fileprivate var typeName: String {
        switch mediaType {
        case QTMediaTypeVideo: NSLocalizedString("Video Track", comment: "A track's name")
        case QTMediaTypeSound: NSLocalizedString("Sound Track", comment: "A track's name")
        case QTMediaTypeText, QTMediaTypeSubtitle, QTMediaTypeClosedCaption: NSLocalizedString("Text Track", comment: "A track's name")
        case QTMediaTypeTimeCode: NSLocalizedString("Time Code Track", comment: "A track's name")
        default: NSLocalizedString("Track", comment: "A track's name")
        }
    }

    /// The codec, then a picture's size, or a sound's channels and rate.
    fileprivate var formatSummary: String {
        let names = [
            "avc1": "H.264", "hvc1": "HEVC", "av01": "AV1", "mp4v": "MPEG-4 Video", "mp2v": "MPEG-2 Video", "mp1v": "MPEG-1 Video", "h263": "H.263",
            "jpeg": "JPEG", "apco": "Apple ProRes 422 Proxy",
            "apcs": "Apple ProRes 422 LT", "apcn": "Apple ProRes 422", "apch": "Apple ProRes 422 HQ", "ap4h": "Apple ProRes 4444", "rle ": "Animation",
            "cvid": "Cinepak", "SVQ1": "Sorenson Video", "SVQ3": "Sorenson Video 3", "smc ": "Graphics", "rpza": "Video", "png ": "PNG", "tiff": "TIFF",
            "mp4a": "AAC", ".mp3": "MP3", ".mp2": "MPEG Layer 2", "alac": "Apple Lossless", "ac-3": "AC-3",
            "fLaC": "FLAC", "lpcm": "Linear PCM",
        ]
        var parts = [names[codec] ?? (codec.isEmpty ? typeName : codec.trimmingCharacters(in: .whitespaces))]
        if let sound {
            if sound.bitsPerSample > 0 { parts.append(String(localized: "\(sound.bitsPerSample)-bit", comment: "The size of a sound's samples")) }
            parts.append(String(localized: "\(sound.channels) channels", comment: "The number of a sound's channels"))
            parts.append(Measurement(value: sound.sampleRate / 1000, unit: UnitFrequency.kilohertz)
                .formatted(.measurement(width: .abbreviated, usage: .asProvided)))
        } else if !codedSize.isEmpty {
            parts.append("\(Int(codedSize.width)) \u{D7} \(Int(codedSize.height))")
        }
        return parts.joined(separator: ", ")
    }
}
