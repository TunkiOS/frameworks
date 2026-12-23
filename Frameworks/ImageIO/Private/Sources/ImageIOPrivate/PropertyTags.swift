/// Which tag of XMP says the same as a property, and how one is turned into the other.
public enum PropertyTags {
    /// How a value is written.
    enum Form {
        case text, whole, wholes, fraction, fractions, date
        /// Text in languages, of which a property has the default one.
        case alternatives
        /// Lists: of authors in their order, of words in none.
        case ordered, unordered
        /// A list of authors that a property has as one text.
        case author
        case flash
        /// Texts by name.
        case fields
        /// Degrees and minutes, with a letter for the side.
        case latitude, longitude
        /// A part of a date that another property has the rest of.
        case datePart(isTime: Bool)
    }

    /// A tag's place and form.
    struct Tag {
        let prefix: String, name: String, form: Form
        init(_ prefix: String, _ name: String, _ form: Form = .text) { (self.prefix, self.name, self.form) = (prefix, name, form) }
    }

    // The names and places below were observed: each property was set alone, on macOS 27.0, and the tag that came of it was read.

    private static let tiff: [String: Tag] = [
        "ImageDescription": Tag("dc", "description", .alternatives), "Software": Tag("xmp", "CreatorTool"), "DateTime": Tag("xmp", "ModifyDate", .date),
        "Artist": Tag("dc", "creator", .author), "Copyright": Tag("dc", "rights", .alternatives), "DocumentName": Tag("tiff", "DocumentName"),
        "Make": Tag("tiff", "Make"), "Model": Tag("tiff", "Model"), "HostComputer": Tag("tiff", "HostComputer"),
        "Compression": Tag("tiff", "Compression", .whole), "PhotometricInterpretation": Tag("tiff", "PhotometricInterpretation", .whole),
        "Orientation": Tag("tiff", "Orientation", .whole), "ResolutionUnit": Tag("tiff", "ResolutionUnit", .whole),
        "XResolution": Tag("tiff", "XResolution", .fraction), "YResolution": Tag("tiff", "YResolution", .fraction),
        "XPosition": Tag("tiff", "XPosition", .fraction), "YPosition": Tag("tiff", "YPosition", .fraction),
        "TransferFunction": Tag("tiff", "TransferFunction", .wholes), "WhitePoint": Tag("tiff", "WhitePoint", .fractions),
        "PrimaryChromaticities": Tag("tiff", "PrimaryChromaticities", .fractions), "TileWidth": Tag("tiff", "TileWidth", .whole),
        "TileLength": Tag("tiff", "TileLength", .whole),
    ]
    private static let png: [String: Tag] = [
        "Author": Tag("dc", "creator", .author), "Comment": Tag("exif", "UserComment"), "Copyright": Tag("dc", "rights", .alternatives),
        "Description": Tag("dc", "description", .alternatives), "Software": Tag("xmp", "CreatorTool"), "Title": Tag("dc", "title", .alternatives),
    ]
    private static let aux: [String: Tag] = {
        var tags = ["LensModel": Tag("aux", "Lens"), "LensInfo": Tag("aux", "LensInfo", .fractions), "FlashCompensation": Tag("aux", "FlashCompensation", .fraction)]
        for name in ["SerialNumber", "LensID", "LensSerialNumber", "ImageNumber", "OwnerName", "Firmware"] { tags[name] = Tag("aux", name) }
        return tags
    }()
    private static let exif: [String: Tag] = {
        var tags = ["DateTimeOriginal": Tag("photoshop", "DateCreated", .date), "DateTimeDigitized": Tag("xmp", "CreateDate", .date), "Flash": Tag("exif", "Flash", .flash)]
        for entry in ExifDirectory.exifEntries where tags[entry.name] == nil {
            let form: Form = switch entry.type {
            case .text: .text
            case .byte, .short, .long: entry.isList ? .wholes : .whole
            case .fraction, .signedFraction: entry.isList ? .fractions : .fraction
            case .bytes: entry.isVersion ? .wholes : .whole
            }
            tags[entry.name] = Tag(newerNames.contains(entry.name) ? "exifEX" : "exif", entry.name, entry.name == "UserComment" ? .text : form)
        }
        return tags
    }()
    /// The names that Exif 2.3 added, which have a namespace of their own.
    private static let newerNames: Set = ["SensitivityType", "StandardOutputSensitivity", "RecommendedExposureIndex", "ISOSpeed", "ISOSpeedLatitudeyyy",
                                          "ISOSpeedLatitudezzz", "CameraOwnerName", "BodySerialNumber", "LensSpecification", "LensMake", "LensModel",
                                          "LensSerialNumber", "Gamma"]
    private static let gps: [String: Tag] = {
        var tags = ["GPSVersion": Tag("exif", "GPSVersionID", .wholes), "DateStamp": Tag("exif", "GPSTimeStamp"), "TimeStamp": Tag("exif", "GPSTimeStamp"),
                    "Latitude": Tag("exif", "GPSLatitude", .latitude), "Longitude": Tag("exif", "GPSLongitude", .longitude),
                    "DestLatitude": Tag("exif", "GPSDestLatitude", .latitude), "DestLongitude": Tag("exif", "GPSDestLongitude", .longitude)]
        for entry in ExifDirectory.gpsEntries where tags[entry.name] == nil {
            tags[entry.name] = Tag("exif", "GPS" + entry.name, entry.type == .fraction ? .fraction : entry.type == .text || entry.type == .bytes ? .text : .whole)
        }
        return tags
    }()
    private static let iptc: [String: Tag] = {
        var tags = [
            "ObjectAttributeReference": Tag("Iptc4xmpCore", "IntellectualGenre"), "ObjectName": Tag("dc", "title", .alternatives),
            "Urgency": Tag("photoshop", "Urgency"), "SubjectReference": Tag("Iptc4xmpCore", "SubjectCode", .unordered), "Category": Tag("photoshop", "Category"),
            "SupplementalCategory": Tag("photoshop", "SupplementalCategories", .unordered), "Keywords": Tag("dc", "subject", .unordered),
            "SpecialInstructions": Tag("photoshop", "Instructions"), "DateCreated": Tag("photoshop", "DateCreated", .datePart(isTime: false)),
            "TimeCreated": Tag("photoshop", "DateCreated", .datePart(isTime: true)), "DigitalCreationDate": Tag("xmp", "CreateDate", .datePart(isTime: false)),
            "DigitalCreationTime": Tag("xmp", "CreateDate", .datePart(isTime: true)), "Byline": Tag("dc", "creator", .ordered),
            "BylineTitle": Tag("photoshop", "AuthorsPosition"), "City": Tag("photoshop", "City"), "SubLocation": Tag("Iptc4xmpCore", "Location"),
            "Province/State": Tag("photoshop", "State"), "Country/PrimaryLocationCode": Tag("Iptc4xmpCore", "CountryCode"),
            "Country/PrimaryLocationName": Tag("photoshop", "Country"), "OriginalTransmissionReference": Tag("photoshop", "TransmissionReference"),
            "Headline": Tag("photoshop", "Headline"), "Credit": Tag("photoshop", "Credit"), "Source": Tag("photoshop", "Source"),
            "CopyrightNotice": Tag("dc", "rights", .alternatives), "Contact": Tag("Iptc4xmpCore", "Contact"),
            "Caption/Abstract": Tag("dc", "description", .alternatives), "Writer/Editor": Tag("photoshop", "CaptionWriter"),
            "StarRating": Tag("xmp", "Rating", .whole), "CreatorContactInfo": Tag("Iptc4xmpCore", "CreatorContactInfo", .fields),
            "UsageTerms": Tag("xmpRights", "UsageTerms", .alternatives), "Scene": Tag("Iptc4xmpCore", "Scene", .unordered),
            "DigitalImageGUID": Tag("Iptc4xmpExt", "DigImageGUID"), "EmbeddedEncodedRightsExpr": Tag("Iptc4xmpExt", "EncRightsExpr"),
            "EmbeddedEncodedRightsExprType": Tag("Iptc4xmpExt", "RightsExprEncType"), "EmbeddedEncodedRightsExprLangID": Tag("Iptc4xmpExt", "RightsExprLangId"),
            "LinkedEncodedRightsExpr": Tag("Iptc4xmpExt", "LinkedRightsExpr"), "RegistryID": Tag("Iptc4xmpExt", "RegistryId"),
            "RegistryEntryRole": Tag("Iptc4xmpExt", "RegEntryRole"), "RegistryItemID": Tag("Iptc4xmpExt", "RegItemId"),
            "RegistryOrganisationID": Tag("Iptc4xmpExt", "RegOrgId"), "PersonInImageCharacteristic": Tag("Iptc4xmpExt", "PersonCharacteristic"),
            "PersonInImageDescription": Tag("Iptc4xmpExt", "PersonDescription"), "PersonInImageId": Tag("Iptc4xmpExt", "PersonId"),
            "PersonInImageName": Tag("Iptc4xmpExt", "PersonName"), "ProductInImageDescription": Tag("Iptc4xmpExt", "ProductDescription"),
            "ProductInImageGTIN": Tag("Iptc4xmpExt", "ProductGTIN"), "ProductInImageName": Tag("Iptc4xmpExt", "ProductName"),
        ]
        // Fields of the older standard that XMP has no names for are numbered.
        for (name, number) in ["ObjectTypeReference": "003", "EditStatus": "007", "FixtureIdentifier": "022", "ContentLocationCode": "026",
                               "ContentLocationName": "027", "ActionAdvised": "042", "ReferenceService": "045", "ReferenceDate": "047",
                               "ReferenceNumber": "050", "OriginatingProgram": "065", "ProgramVersion": "070", "ImageType": "130",
                               "ImageOrientation": "131", "LanguageIdentifier": "135"] {
            tags[name] = Tag("Iptc4xmpCore", "IIM2-" + number)
        }
        // The extension's names are the same on both sides.
        for name in ["AddlModelInfo", "ArtworkOrObject", "ContainerFormat", "Contributor", "CopyrightYear", "Creator", "DataOnScreen", "DigitalSourceFileType",
                     "DigitalSourceType", "Dopesheet", "EmbdEncRightsExpr", "Episode", "Event", "ExternalMetadataLink", "FeedIdentifier", "Genre",
                     "IPTCLastEdited", "LinkedEncRightsExpr", "LocationCreated", "LocationShown", "MaxAvailHeight", "MaxAvailWidth", "ModelAge",
                     "OrganisationInImageCode", "OrganisationInImageName", "PersonHeard", "PersonInImage", "PersonInImageWDetails", "ProductInImage",
                     "PublicationEvent", "Rating", "ReleaseReady", "Season", "Series", "StorylineIdentifier", "StreamReady", "StylePeriod",
                     "SupplyChainSource", "TemporalCoverage", "Transcript", "TranscriptLink", "VideoBitrate", "VideoBitrateMode", "VideoDisplayAspectRatio",
                     "VideoEncodingProfile", "VideoShotType", "VideoStreamsCount", "VisualColor", "WorkflowTag"] {
            tags[name] = Tag("Iptc4xmpExt", name)
        }
        return tags
    }()

    /// The tags of each dictionary of properties. Where several properties have one tag, the first dictionary's is the one written.
    static let groups: [(name: String, tags: [String: Tag])] = [("{TIFF}", tiff), ("{Exif}", exif), ("{GPS}", gps), ("{IPTC}", iptc), ("{PNG}", png), ("{ExifAux}", aux)]

    static func tag(for property: String, in dictionary: String) -> Tag? { groups.first { $0.name == dictionary }?.tags[property] }

    /// The prefix and the name of a property's tag.
    public static func path(for property: String, in dictionary: String) -> (prefix: String, name: String)? {
        if let tag = tag(for: property, in: dictionary) { return (tag.prefix, tag.name) }
        guard dictionary == "{IPTC}" else { return nil }
        return innerNames.contains(property) ? ("Iptc4xmpExt", property) : otherNames[property].map { ("Iptc4xmpExt", $0) }
    }

    /// Properties inside the dictionaries of the IPTC extension. No file has them on their own, but a tag can be asked for.
    private static let innerNames: Set = [
        "AboutCvTerm", "ArtworkCircaDateCreated", "ArtworkContentDescription", "ArtworkContributionDescription", "ArtworkCopyrightNotice",
        "ArtworkCreator", "ArtworkCreatorID", "ArtworkCopyrightOwnerID", "ArtworkCopyrightOwnerName", "ArtworkLicensorID", "ArtworkLicensorName",
        "ArtworkDateCreated", "ArtworkPhysicalDescription", "ArtworkSource", "ArtworkSourceInventoryNo", "ArtworkSourceInvURL", "ArtworkStylePeriod",
        "ArtworkTitle", "AudioBitrate", "AudioBitrateMode", "AudioChannelCount", "CircaDateCreated", "ContainerFormatIdentifier",
        "ContainerFormatName", "ContributorIdentifier", "ContributorName", "ContributorRole", "CreatorIdentifier", "CreatorName", "CreatorRole",
        "ControlledVocabularyTerm", "DataOnScreenRegion", "DataOnScreenRegionD", "DataOnScreenRegionH", "DataOnScreenRegionText",
        "DataOnScreenRegionUnit", "DataOnScreenRegionW", "DataOnScreenRegionX", "DataOnScreenRegionY", "DopesheetLink", "DopesheetLinkLink",
        "DopesheetLinkLinkQualifier", "EpisodeIdentifier", "EpisodeName", "EpisodeNumber", "ShownEventIdentifier", "ShownEventName",
        "PersonHeardIdentifier", "PersonHeardName", "PublicationEventDate", "PublicationEventIdentifier", "PublicationEventName",
        "RatingRatingRegion", "RatingRegionCity", "RatingRegionCountryCode", "RatingRegionCountryName", "RatingRegionGPSAltitude",
        "RatingRegionGPSLatitude", "RatingRegionGPSLongitude", "RatingRegionIdentifier", "RatingRegionLocationId", "RatingRegionLocationName",
        "RatingRegionProvinceState", "RatingRegionSublocation", "RatingRegionWorldRegion", "RatingScaleMaxValue", "RatingScaleMinValue",
        "RatingSourceLink", "RatingValue", "RatingValueLogoLink", "SeasonIdentifier", "SeasonName", "SeasonNumber", "SeriesIdentifier", "SeriesName",
        "SupplyChainSourceIdentifier", "SupplyChainSourceName", "TemporalCoverageFrom", "TemporalCoverageTo", "TranscriptLinkLink",
        "TranscriptLinkLinkQualifier", "VideoShotTypeIdentifier", "VideoShotTypeName", "WorkflowTagCvId", "WorkflowTagCvTermId",
        "WorkflowTagCvTermName", "WorkflowTagCvTermRefinedAbout",
    ]
    private static let otherNames = [
        "AboutCvTermCvId": "CvId", "AboutCvTermId": "CvTermId", "AboutCvTermName": "CvTermName", "AboutCvTermRefinedAbout": "CvTermRefinedAbout",
        "ShownEvent": "Event", "GenreCvId": "CvId", "GenreCvTermId": "CvTermId", "GenreCvTermName": "CvTermName",
        "GenreCvTermRefinedAbout": "CvTermRefinedAbout", "LinkedEncodedRightsExprType": "RightsExprEncType",
        "LinkedEncodedRightsExprLangID": "RightsExprLangId", "PersonInImageCvTermCvId": "CvId", "PersonInImageCvTermId": "CvTermId",
        "PersonInImageCvTermName": "CvTermName", "PersonInImageCvTermRefinedAbout": "CvTermRefinedAbout",
    ]

    // MARK: - From properties

    /// A number as a fraction, as Exif keeps it.
    static func fraction(_ value: Double) -> (top: Int, bottom: Int) {
        guard value.isFinite, abs(value) < 2e9 else { return (0, 1) }
        // The simplest one that is near enough, from the continued fraction.
        var (before, last) = ((0, 1), (1, 0))
        var rest = abs(value)
        for _ in 0..<24 {
            let whole = Int(rest)
            let next = (whole * last.0 + before.0, whole * last.1 + before.1)
            guard next.0 < 1 << 31, next.1 < 1 << 31 else { break }
            (before, last) = (last, next)
            if abs(Double(last.0) / Double(last.1) - abs(value)) <= abs(value) * 1e-10 { break }
            let left = rest - Double(whole)
            guard left > 1e-12, 1 / left < 1e15 else { break }
            rest = 1 / left
        }
        return (value < 0 ? -last.0 : last.0, last.1)
    }

    private static func fractionText(_ value: PropertyValue) -> String? {
        value.number.map { let parts = fraction($0); return "\(parts.top)/\(parts.bottom)" }
    }

    /// "2020:01:02 03:04:05" as "2020-01-02T03:04:05".
    static func isoDate(_ text: String) -> String {
        let parts = text.split(separator: " ", maxSplits: 1)
        guard parts.count == 2, parts[0].count == 10 else { return text }
        return parts[0].split(separator: ":").joined(separator: "-") + "T" + parts[1]
    }

    /// The other way, without parts of seconds and zone.
    static func exifDate(_ text: String) -> String {
        let parts = text.split(separator: "T", maxSplits: 1)
        guard let first = parts.first, first.count == 10, first.contains("-") else { return text }
        let time = parts.count == 2 ? parts[1].prefix { $0.isNumber || $0 == ":" } : "00:00:00"
        return first.split(separator: "-").joined(separator: ":") + " " + (time.count == 5 ? time + ":00" : time)
    }

    private static func text(_ list: PropertyValue) -> [String] { list.elements.compactMap(\.plainText) }

    /// The tag that says the same as a property of a file; `group` are the properties beside it.
    static func metadata(_ value: PropertyValue, _ tag: Tag, property: String, group: [String: PropertyValue]) -> MetadataTag? {
        let namespace = MetadataTree.knownNamespaces[tag.prefix]!
        func make(_ text: String?) -> MetadataTag? { text.map { MetadataTag(namespace: namespace, prefix: tag.prefix, name: tag.name, text: $0) } }
        func list(_ kind: MetadataKind, _ texts: [String]) -> MetadataTag? {
            texts.isEmpty ? nil : MetadataTag(namespace: namespace, prefix: tag.prefix, name: tag.name, value: .list(texts.map { .text($0) }), kind: kind)
        }
        switch tag.form {
        case .text: return make(value.plainText ?? text(value).first)
        case .whole:
            guard case .bytes(let bytes) = value else { return make(value.elements.first?.whole.map(String.init) ?? value.plainText) }
            return make(bytes.first.map { String($0) })
        case .wholes:
            if case .bytes(let bytes) = value { return list(.orderedList, bytes.map { String($0) }) }
            return list(.orderedList, value.elements.compactMap { $0.whole.map(String.init) })
        case .fraction: return make(fractionText(value))
        case .fractions: return list(.orderedList, value.elements.compactMap(fractionText))
        case .date: return make(value.plainText.map(isoDate))
        case .alternatives: return list(.alternativeText, text(value).prefix(1).map { $0 })
        case .ordered, .author: return list(.orderedList, text(value))
        case .unordered: return list(.unorderedList, text(value))
        case .flash:
            guard let bits = value.whole else { return nil }
            let fields: [(String, String)] = [("Fired", bits & 1 != 0 ? "True" : "False"), ("Return", String(bits >> 1 & 3)), ("Mode", String(bits >> 3 & 3)),
                                              ("Function", bits & 32 != 0 ? "True" : "False"), ("RedEyeMode", bits & 64 != 0 ? "True" : "False")]
            return MetadataTag(namespace: namespace, prefix: tag.prefix, name: tag.name, kind: .structure,
                               children: fields.map { MetadataTag(namespace: namespace, prefix: tag.prefix, name: $0.0, text: $0.1) })
        case .fields:
            guard case .table(let fields) = value else { return nil }
            let children = fields.sorted { $0.key < $1.key }.compactMap { field in
                field.value.plainText.map { MetadataTag(namespace: namespace, prefix: tag.prefix, name: field.key, text: $0) }
            }
            return children.isEmpty ? nil : MetadataTag(namespace: namespace, prefix: tag.prefix, name: tag.name, kind: .structure, children: children)
        case .latitude, .longitude:
            guard let degrees = value.number.map(abs), degrees <= 360 else { return nil }
            let usual: String = if case .latitude = tag.form { "N" } else { "E" }
            let side = group[property + "Ref"]?.plainText ?? usual
            var minutes = ((degrees - degrees.rounded(.down)) * 60).fixed(6)
            while minutes.hasSuffix("0") { minutes.removeLast() }
            if minutes.hasSuffix(".") { minutes.removeLast() }
            return make("\(Int(degrees)),\(minutes)\(side)")
        case .datePart(let isTime):
            guard !isTime, let day = value.plainText, day.count == 8 else { return nil }
            let digits = Array(day)
            let time = group[property.replacingSuffix("Date", with: "Time")]?.plainText ?? group["TimeCreated"]?.plainText ?? ""
            let hour = Array(time.prefix(6))
            let clock = hour.count == 6 ? "T\(String(hour[0..<2])):\(String(hour[2..<4])):\(String(hour[4..<6]))" : ""
            return make("\(String(digits[0..<4]))-\(String(digits[4..<6]))-\(String(digits[6..<8]))\(clock)")
        }
    }

    /// Metadata that says what properties say.
    public static func metadata(for properties: PropertyGroups) -> MetadataTree {
        var tree = MetadataTree()
        // The later ones win, as ObjectName does over a PNG's title.
        for group in groups.reversed() {
            guard let values = properties[group.name] else { continue }
            for name in values.keys.sorted() {
                guard let tag = group.tags[name], let made = metadata(values[name]!, tag, property: name, group: values) else { continue }
                // The day alone says less than the whole date of Exif.
                if case .datePart = tag.form, tree.tag(tag.prefix, tag.name) != nil { continue }
                tree.put(made)
            }
        }
        return tree
    }

    // MARK: - To properties

    /// The value of a property from its tag.
    static func property(_ source: MetadataTag, _ tag: Tag) -> PropertyValue? {
        let texts = source.kind == .text ? [source.text] : source.children.compactMap(\.firstText)
        func whole(_ text: String) -> PropertyValue? { PropertyValue.text(text).whole.map { .integer($0) } ?? (text == "True" ? .integer(1) : text == "False" ? .integer(0) : nil) }
        func real(_ text: String) -> PropertyValue? { PropertyValue.text(text).number.map { .real($0) } }
        func list(_ values: [PropertyValue]) -> PropertyValue? { values.isEmpty ? nil : .list(values) }
        switch tag.form {
        case .text, .alternatives: return source.firstText.map { .text($0) }
        case .whole: return source.firstText.flatMap(whole)
        case .wholes: return list(texts.compactMap(whole))
        case .fraction: return source.firstText.flatMap(real)
        case .fractions: return list(texts.compactMap(real))
        case .date: return source.firstText.map { .text(exifDate($0)) }
        case .author: return texts.isEmpty ? nil : .text(texts.joined(separator: ", "))
        case .ordered, .unordered: return list(texts.map { .text($0) })
        case .flash:
            guard source.kind == .structure else { return source.firstText.flatMap(whole) }
            func field(_ name: String) -> Int { source.children.first { $0.name == name }.flatMap { whole($0.text)?.whole } ?? 0 }
            return .integer(field("Fired") | field("Return") << 1 | field("Mode") << 3 | field("Function") << 5 | field("RedEyeMode") << 6)
        case .fields:
            let fields = source.children.compactMap { child in child.firstText.map { (child.name, PropertyValue.text($0)) } }
            return source.kind == .structure && !fields.isEmpty ? .table(Dictionary(fields) { first, _ in first }) : nil
        case .latitude, .longitude:
            guard var text = source.firstText else { return nil }
            if let last = text.last, "NSEW".contains(last) { text.removeLast() }
            let parts = text.split(separator: ",").compactMap { Double($0) }
            guard !parts.isEmpty else { return nil }
            return .real(parts.enumerated().reduce(0) { $0 + $1.element / [1, 60, 3600][min($1.offset, 2)] })
        case .datePart(let isTime):
            guard let text = source.firstText else { return nil }
            let parts = exifDate(text).split(separator: " ")
            guard parts.count == 2, isTime == false || text.contains("T") || text.contains(" ") else { return nil }
            return .text(parts[isTime ? 1 : 0].filter { $0 != ":" })
        }
    }

    /// What metadata says that properties can say, by dictionary. A dictionary for PNG isn't among them unless it is asked for.
    public static func properties(for tree: MetadataTree, includingPNG: Bool = false) -> PropertyGroups {
        var result: PropertyGroups = [:]
        for group in groups where includingPNG || group.name != "{PNG}" {
            for (name, tag) in group.tags {
                guard let source = tree.tag(tag.prefix, tag.name), let value = property(source, tag) else { continue }
                result[group.name, default: [:]][name] = value
            }
        }
        // Places know their side from the letter, when nothing else says it.
        for name in ["Latitude", "Longitude", "DestLatitude", "DestLongitude"] {
            guard let last = tree.tag("exif", "GPS" + name)?.firstText?.last, "NSEW".contains(last) else { continue }
            if result["{GPS}"]?[name + "Ref"] == nil { result["{GPS}"]?[name + "Ref"] = .text(String(last)) }
        }
        return result
    }
}

extension String {
    fileprivate func replacingSuffix(_ suffix: String, with other: String) -> String { hasSuffix(suffix) ? dropLast(suffix.count) + other : self }
}
