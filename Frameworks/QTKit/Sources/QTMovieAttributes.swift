import AppKit
import QTKitPrivate

extension MovieApertureMode {
    init?(_ name: Any?) {
        switch name as? String {
        case QTMovieApertureModeClassic: self = .classic
        case QTMovieApertureModeClean: self = .clean
        case QTMovieApertureModeProduction: self = .production
        case QTMovieApertureModeEncodedPixels: self = .encodedPixels
        default: return nil
        }
    }

    var name: String {
        switch self {
        case .classic: QTMovieApertureModeClassic
        case .clean: QTMovieApertureModeClean
        case .production: QTMovieApertureModeProduction
        case .encodedPixels: QTMovieApertureModeEncodedPixels
        }
    }
}

extension MovieSize {
    init(_ size: NSSize) { self.init(width: size.width, height: size.height) }
    var nsSize: NSSize { NSSize(width: width, height: height) }
}

@objc(QTMovie_Inspection) @implementation
extension QTMovie {
    /// Every attribute with a value.
    func movieAttributes() -> [AnyHashable: Any] {
        var attributes: [AnyHashable: Any] = [:]
        for key in Self.attributeKeys { attributes[key] = attribute(forKey: key) }
        return attributes
    }

    /// Sets attributes. Those that can't be set are passed over.
    func setMovieAttributes(_ attributes: [AnyHashable: Any]?) {
        for (key, value) in attributes ?? [:] { if let key = key as? String { setAttribute(value, forKey: key) } }
    }

    /// The value of an attribute, or nil for one the movie doesn't have.
    @objc(attributeForKey:)
    func attribute(forKey attributeKey: String) -> Any? {
        func size(_ size: MovieSize) -> NSValue { NSValue(size: size.nsSize) }
        func time(_ time: MovieTime) -> NSValue { NSValue(qtTime: QTTime(time)) }
        func range(_ range: MovieTimeRange) -> NSValue { NSValue(qtTimeRange: QTTimeRange(range)) }
        switch attributeKey {
        case QTMovieActiveSegmentAttribute: return range(model.whole)
        case QTMovieApertureModeAttribute: return model.apertureMode.name
        case QTMovieAutoAlternatesAttribute: return NSNumber(value: options.autoAlternates)
        case QTMovieCopyrightAttribute: return model.copyright
        case QTMovieCreationTimeAttribute: return model.creation
        case QTMovieCurrentSizeAttribute: return size(model.currentSize)
        case QTMovieCurrentTimeAttribute: return time(model.currentTime)
        case QTMovieDataReferenceAttribute: return origin.reference ?? origin.path.flatMap { QTDataReference(referenceToFile: $0) }
            ?? origin.url.flatMap { QTDataReference(referenceTo: $0) }
        case QTMovieDataSizeAttribute: return NSNumber(value: model.dataSize)
        case QTMovieDelegateAttribute: return storedDelegate
        case QTMovieDisplayNameAttribute: return model.displayName ?? origin.url?.deletingPathExtension().lastPathComponent
        case QTMovieDurationAttribute: return time(model.duration)
        case QTMovieEditableAttribute: return NSNumber(value: model.isEditable)
        case QTMovieFileNameAttribute: return origin.path
        case QTMovieHasApertureModeDimensionsAttribute: return NSNumber(value: model.hasApertureDimensions)
        case QTMovieHasAudioAttribute: return NSNumber(value: model.hasAudio)
        case QTMovieHasDurationAttribute: return NSNumber(value: model.duration > .zero)
        case QTMovieHasVideoAttribute: return NSNumber(value: model.hasVideo)
        case QTMovieIsActiveAttribute: return NSNumber(value: options.isActive)
        // The engine plays neither movies that answer clicks nor QuickTime VR.
        case QTMovieIsInteractiveAttribute: return NSNumber(value: false)
        case QTMovieIsLinearAttribute: return NSNumber(value: true)
        case QTMovieIsSteppableAttribute: return NSNumber(value: model.hasVideo)
        case QTMovieLoadStateAttribute: return NSNumber(value: model.loadState.rawValue)
        case QTMovieLoadStateErrorAttribute: return model.loadError?.error
        case QTMovieLoopsAttribute: return NSNumber(value: model.looping == .loops)
        case QTMovieLoopsBackAndForthAttribute: return NSNumber(value: model.looping == .loopsBackAndForth)
        case QTMovieModificationTimeAttribute: return model.modification
        case QTMovieMutedAttribute: return NSNumber(value: model.isMuted)
        case QTMovieNaturalSizeAttribute: return size(model.naturalSize)
        case QTMoviePlaysAllFramesAttribute: return NSNumber(value: options.playsAllFrames)
        case QTMoviePlaysSelectionOnlyAttribute: return NSNumber(value: model.playsSelectionOnly)
        case QTMoviePosterTimeAttribute: return time(model.posterTime)
        case QTMoviePreferredMutedAttribute: return NSNumber(value: model.preferredMuted)
        case QTMoviePreferredRateAttribute: return NSNumber(value: Float(model.preferredRate))
        case QTMoviePreferredVolumeAttribute: return NSNumber(value: Float(model.preferredVolume))
        case QTMoviePreviewModeAttribute: return NSNumber(value: model.isInPreviewMode)
        case QTMoviePreviewRangeAttribute: return range(model.previewRange)
        case QTMovieRateAttribute: return NSNumber(value: Float(model.rate))
        case QTMovieRateChangesPreservePitchAttribute: return NSNumber(value: options.preservesPitch)
        case QTMovieSelectionAttribute: return range(model.selection)
        case QTMovieTimeScaleAttribute: return NSNumber(value: model.timeScale)
        case QTMovieURLAttribute: return origin.url
        case QTMovieVolumeAttribute: return NSNumber(value: Float(model.volume))
        default: return nil
        }
    }

    /// Sets an attribute. One that can't be set, or a value of another kind, changes nothing.
    @objc(setAttribute:forKey:)
    func setAttribute(_ value: Any?, forKey attributeKey: String) {
        let number = value as? NSNumber, flag = number?.boolValue
        let boxed = value as? NSValue
        func isLike(_ other: NSValue) -> Bool { boxed.map { strcmp($0.objCType, other.objCType) == 0 } ?? false }
        let time = isLike(NSValue(qtTime: QTZeroTime)) ? boxed?.qtTime().movieTime : nil
        let range = isLike(NSValue(qtTimeRange: QTTimeRange())) ? boxed?.qtTimeRangeValue().movieRange : nil
        let size = isLike(NSValue(size: .zero)) ? boxed.map { MovieSize($0.sizeValue) } : nil
        switch attributeKey {
        case QTMovieApertureModeAttribute: if let mode = MovieApertureMode(value) { model.apertureMode = mode }
        case QTMovieAutoAlternatesAttribute: if let flag { options.autoAlternates = flag }
        case QTMovieCopyrightAttribute: model.copyright = value as? String
        case QTMovieCreationTimeAttribute: if let date = value as? Date { model.creation = date }
        case QTMovieCurrentSizeAttribute: if let size { model.currentSize = size }
        case QTMovieCurrentTimeAttribute: if let time { model.currentTime = time }
        case QTMovieDelegateAttribute: storedDelegate = value as AnyObject?
        case QTMovieDisplayNameAttribute: model.displayName = value as? String
        case QTMovieEditableAttribute: if let flag { model.isEditable = flag }
        case QTMovieIsActiveAttribute: if let flag { options.isActive = flag }
        case QTMovieLoopsAttribute: if let flag, flag || model.looping == .loops { model.looping = flag ? .loops : .none }
        case QTMovieLoopsBackAndForthAttribute:
            if let flag, flag || model.looping == .loopsBackAndForth { model.looping = flag ? .loopsBackAndForth : .none }
        case QTMovieModificationTimeAttribute: if let date = value as? Date { model.modification = date }
        case QTMovieMutedAttribute: if let flag { model.isMuted = flag }
        case QTMovieNaturalSizeAttribute: if let size { model.naturalSize = size }
        case QTMoviePlaysAllFramesAttribute: if let flag { options.playsAllFrames = flag }
        case QTMoviePlaysSelectionOnlyAttribute: if let flag { model.playsSelectionOnly = flag }
        case QTMoviePosterTimeAttribute: if let time { model.posterTime = time }
        case QTMoviePreferredMutedAttribute: if let flag { model.preferredMuted = flag }
        case QTMoviePreferredRateAttribute: if let number { model.preferredRate = number.doubleValue }
        case QTMoviePreferredVolumeAttribute: if let number { model.preferredVolume = min(max(number.doubleValue, 0), 1) }
        case QTMoviePreviewModeAttribute: if let flag { model.isInPreviewMode = flag }
        case QTMoviePreviewRangeAttribute: if let range { model.previewRange = range }
        case QTMovieRateAttribute: if let number { model.rate = number.doubleValue }
        case QTMovieRateChangesPreservePitchAttribute: if let flag { options.preservesPitch = flag }
        case QTMovieSelectionAttribute: if let range { model.selection = range }
        case QTMovieTimeScaleAttribute: if let number { model.setTimeScale(number.int64Value) }
        case QTMovieVolumeAttribute: if let number { model.volume = number.doubleValue }
        default: break
        }
    }

    /// The movie's tracks, in order.
    func tracks() -> [Any] { model.tracks.map(object(for:)) }

    /// Those of a media type.
    @objc(tracksOfMediaType:)
    func tracks(ofMediaType type: String) -> [Any] { model.tracks.filter { $0.mediaType == type }.map(object(for:)) }
}

extension QTMovie {
    @nonobjc fileprivate static let attributeKeys = [
        QTMovieActiveSegmentAttribute, QTMovieApertureModeAttribute, QTMovieAutoAlternatesAttribute, QTMovieCopyrightAttribute,
        QTMovieCreationTimeAttribute, QTMovieCurrentSizeAttribute, QTMovieCurrentTimeAttribute, QTMovieDataReferenceAttribute,
        QTMovieDataSizeAttribute, QTMovieDelegateAttribute, QTMovieDisplayNameAttribute, QTMovieDurationAttribute, QTMovieEditableAttribute,
        QTMovieFileNameAttribute, QTMovieHasApertureModeDimensionsAttribute, QTMovieHasAudioAttribute, QTMovieHasDurationAttribute,
        QTMovieHasVideoAttribute, QTMovieIsActiveAttribute, QTMovieIsInteractiveAttribute, QTMovieIsLinearAttribute, QTMovieIsSteppableAttribute,
        QTMovieLoadStateAttribute, QTMovieLoadStateErrorAttribute, QTMovieLoopsAttribute, QTMovieLoopsBackAndForthAttribute,
        QTMovieModificationTimeAttribute, QTMovieMutedAttribute, QTMovieNaturalSizeAttribute, QTMoviePlaysAllFramesAttribute,
        QTMoviePlaysSelectionOnlyAttribute, QTMoviePosterTimeAttribute, QTMoviePreferredMutedAttribute, QTMoviePreferredRateAttribute,
        QTMoviePreferredVolumeAttribute, QTMoviePreviewModeAttribute, QTMoviePreviewRangeAttribute, QTMovieRateAttribute,
        QTMovieRateChangesPreservePitchAttribute, QTMovieSelectionAttribute, QTMovieTimeScaleAttribute, QTMovieURLAttribute, QTMovieVolumeAttribute,
    ]
}

@objc(QTMovie_MetadataReading) @implementation
extension QTMovie {
    /// The items every format has a name for, under those common names.
    func commonMetadata() -> [Any] { model.commonMetadata.map(QTMetadataItem.init) }

    /// The formats the movie has metadata in.
    func availableMetadataFormats() -> [Any] { model.metadataFormats }

    @objc(metadataForFormat:)
    func metadata(forFormat format: String) -> [Any] { model.metadata(inFormat: format).map(QTMetadataItem.init) }
}

extension QTMetadataItem {
    @nonobjc convenience init(_ item: MovieMetadataItem) {
        let value: any NSCopying = switch item.value {
        case .text(let text): text as NSString
        case .integer(let number): NSNumber(value: number)
        case .real(let number): NSNumber(value: number)
        case .data(let data): data as NSData
        }
        self.init(key: item.key as NSString, keySpace: item.keySpace,
                  locale: item.language.map { Locale(identifier: Locale.canonicalLanguageIdentifier(from: $0)) }, value: value)
    }
}
