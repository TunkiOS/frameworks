/// What kind of value an attribute has.
public enum AttributeKind: Sendable, Equatable {
    /// Text.
    case string
    /// A number.
    case number
    /// A moment in time.
    case date
    /// True or false.
    case flag
}

/// What is known of one attribute: its name, the kind of its values, and whether it has several of them.
public struct AttributeInfo: Sendable, Equatable {
    /// The attribute's name, which is also what its constant holds.
    public let name: String
    /// The kind of one value.
    public let kind: AttributeKind
    /// Whether the attribute's value is a list of such values.
    public let isMultiValued: Bool
}

/// The attributes that are known by name.
///
/// The kinds are the ones the system's schema answers for each name on macOS 27.0, read through
/// `MDSchemaCopyMetaAttributesForAttribute`. Only the names the framework exports a constant for are here.
public enum Schema {
    /// What is known of an attribute, or nothing for a name that is not in the schema.
    public static func info(for name: String) -> AttributeInfo? { byName[name] }

    /// Every attribute's name, in order.
    public static var names: [String] { table.map(\.name) }

    /// A name to show for an attribute: its own name without the prefix, with a space wherever a word starts.
    /// Nothing for a name that is not in the schema.
    public static func displayName(for name: String) -> String? {
        guard byName[name] != nil else { return nil }
        let bare = Array(name.hasPrefix("kMDItem") ? name.dropFirst(7) : Substring(name))
        var words = ""
        for (index, letter) in bare.enumerated() {
            let startsWord = index > 0 && letter.isUppercase
                && (bare[index - 1].isLowercase || bare[index - 1].isNumber || (index + 1 < bare.count && bare[index + 1].isLowercase))
            if startsWord { words.append(" ") }
            words.append(letter)
        }
        return words
    }

    private static let byName = Dictionary(uniqueKeysWithValues: table.map { ($0.name, $0) })

    private static func entry(_ name: String, _ kind: AttributeKind, _ isMultiValued: Bool = false) -> AttributeInfo {
        AttributeInfo(name: name, kind: kind, isMultiValued: isMultiValued)
    }

    private static let table: [AttributeInfo] = [
        entry("kMDItemAcquisitionMake", .string),
        entry("kMDItemAcquisitionModel", .string),
        entry("kMDItemAlbum", .string),
        entry("kMDItemAltitude", .number),
        entry("kMDItemAperture", .number),
        entry("kMDItemAppleLoopDescriptors", .string, true),
        entry("kMDItemAppleLoopsKeyFilterType", .string),
        entry("kMDItemAppleLoopsLoopMode", .string),
        entry("kMDItemAppleLoopsRootKey", .string),
        entry("kMDItemApplicationCategories", .string, true),
        entry("kMDItemAttributeChangeDate", .date),
        entry("kMDItemAudiences", .string, true),
        entry("kMDItemAudioBitRate", .number),
        entry("kMDItemAudioChannelCount", .number),
        entry("kMDItemAudioEncodingApplication", .string),
        entry("kMDItemAudioSampleRate", .number),
        entry("kMDItemAudioTrackNumber", .number),
        entry("kMDItemAuthorAddresses", .string, true),
        entry("kMDItemAuthorEmailAddresses", .string, true),
        entry("kMDItemAuthors", .string, true),
        entry("kMDItemBitsPerSample", .number),
        entry("kMDItemCFBundleIdentifier", .string),
        entry("kMDItemCity", .string),
        entry("kMDItemCodecs", .string, true),
        entry("kMDItemColorSpace", .string),
        entry("kMDItemComment", .string),
        entry("kMDItemComposer", .string),
        entry("kMDItemContactKeywords", .string, true),
        entry("kMDItemContentCreationDate", .date),
        entry("kMDItemContentModificationDate", .date),
        entry("kMDItemContentType", .string),
        entry("kMDItemContentTypeTree", .string, true),
        entry("kMDItemContributors", .string, true),
        entry("kMDItemCopyright", .string),
        entry("kMDItemCountry", .string),
        entry("kMDItemCoverage", .string),
        entry("kMDItemCreator", .string),
        entry("kMDItemDateAdded", .date),
        entry("kMDItemDeliveryType", .string),
        entry("kMDItemDescription", .string),
        entry("kMDItemDirector", .string),
        entry("kMDItemDisplayName", .string),
        entry("kMDItemDueDate", .date),
        entry("kMDItemDurationSeconds", .number),
        entry("kMDItemEXIFGPSVersion", .string),
        entry("kMDItemEXIFVersion", .string),
        entry("kMDItemEditors", .string, true),
        entry("kMDItemEmailAddresses", .string, true),
        entry("kMDItemEncodingApplications", .string, true),
        entry("kMDItemExecutableArchitectures", .string, true),
        entry("kMDItemExecutablePlatform", .string),
        entry("kMDItemExposureMode", .number),
        entry("kMDItemExposureProgram", .string),
        entry("kMDItemExposureTimeSeconds", .number),
        entry("kMDItemFNumber", .number),
        entry("kMDItemFSContentChangeDate", .date),
        entry("kMDItemFSCreationDate", .date),
        entry("kMDItemFSExists", .flag),
        entry("kMDItemFSHasCustomIcon", .flag),
        entry("kMDItemFSInvisible", .flag),
        entry("kMDItemFSIsExtensionHidden", .flag),
        entry("kMDItemFSIsReadable", .flag),
        entry("kMDItemFSIsStationery", .flag),
        entry("kMDItemFSIsWriteable", .flag),
        entry("kMDItemFSLabel", .number),
        entry("kMDItemFSName", .string),
        entry("kMDItemFSNodeCount", .number),
        entry("kMDItemFSOwnerGroupID", .number),
        entry("kMDItemFSOwnerUserID", .number),
        entry("kMDItemFSSize", .number),
        entry("kMDItemFinderComment", .string),
        entry("kMDItemFlashOnOff", .flag),
        entry("kMDItemFocalLength", .number),
        entry("kMDItemFonts", .string, true),
        entry("kMDItemGenre", .string),
        entry("kMDItemHasAlphaChannel", .flag),
        entry("kMDItemHeadline", .string),
        entry("kMDItemISOSpeed", .number),
        entry("kMDItemIdentifier", .string),
        entry("kMDItemInformation", .string),
        entry("kMDItemInstantMessageAddresses", .string, true),
        entry("kMDItemInstructions", .string),
        entry("kMDItemIsApplicationManaged", .flag),
        entry("kMDItemIsGeneralMIDISequence", .flag),
        entry("kMDItemIsLikelyJunk", .flag),
        entry("kMDItemKeySignature", .string),
        entry("kMDItemKeywords", .string, true),
        entry("kMDItemKind", .string),
        entry("kMDItemLanguages", .string, true),
        entry("kMDItemLastUsedDate", .date),
        entry("kMDItemLatitude", .number),
        entry("kMDItemLayerNames", .string, true),
        entry("kMDItemLensModel", .string),
        entry("kMDItemLongitude", .number),
        entry("kMDItemLyricist", .string),
        entry("kMDItemMaxAperture", .number),
        entry("kMDItemMediaExtensions", .string, true),
        entry("kMDItemMediaTypes", .string, true),
        entry("kMDItemMeteringMode", .string),
        entry("kMDItemMusicalGenre", .string),
        entry("kMDItemMusicalInstrumentCategory", .string),
        entry("kMDItemMusicalInstrumentName", .string),
        entry("kMDItemNamedLocation", .string),
        entry("kMDItemNumberOfPages", .number),
        entry("kMDItemOrganizations", .string, true),
        entry("kMDItemOrientation", .number),
        entry("kMDItemOriginalFormat", .string),
        entry("kMDItemOriginalSource", .string),
        entry("kMDItemPageHeight", .number),
        entry("kMDItemPageWidth", .number),
        entry("kMDItemParticipants", .string, true),
        entry("kMDItemPath", .string),
        entry("kMDItemPerformers", .string, true),
        entry("kMDItemPhoneNumbers", .string, true),
        entry("kMDItemPixelCount", .number),
        entry("kMDItemPixelHeight", .number),
        entry("kMDItemPixelWidth", .number),
        entry("kMDItemProducer", .string),
        entry("kMDItemProfileName", .string),
        entry("kMDItemProjects", .string, true),
        entry("kMDItemPublishers", .string, true),
        entry("kMDItemRecipientAddresses", .string, true),
        entry("kMDItemRecipientEmailAddresses", .string, true),
        entry("kMDItemRecipients", .string, true),
        entry("kMDItemRecordingDate", .date),
        entry("kMDItemRecordingYear", .number),
        entry("kMDItemRedEyeOnOff", .flag),
        entry("kMDItemResolutionHeightDPI", .number),
        entry("kMDItemResolutionWidthDPI", .number),
        entry("kMDItemRights", .string),
        entry("kMDItemSecurityMethod", .string),
        entry("kMDItemStarRating", .number),
        entry("kMDItemStateOrProvince", .string),
        entry("kMDItemStreamable", .flag),
        entry("kMDItemSubject", .string),
        entry("kMDItemSupportFileType", .string, true),
        entry("kMDItemTempo", .number),
        entry("kMDItemTextContent", .string),
        entry("kMDItemTheme", .string),
        entry("kMDItemTimeSignature", .string),
        entry("kMDItemTitle", .string),
        entry("kMDItemTotalBitRate", .number),
        entry("kMDItemURL", .string),
        entry("kMDItemVersion", .string),
        entry("kMDItemVideoBitRate", .number),
        entry("kMDItemWhereFroms", .string, true),
        entry("kMDItemWhiteBalance", .number),
        entry("kMDItemXMPCredit", .string),
        entry("kMDItemXMPDigitalSourceType", .string),
    ]
}
