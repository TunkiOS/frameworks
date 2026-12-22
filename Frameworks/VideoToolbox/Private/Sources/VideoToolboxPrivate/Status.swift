/// The results VideoToolbox's functions report, with the numbers its headers give them.
public enum Status: Int32, Error, Sendable {
    case propertyNotSupported = -12900
    case propertyReadOnly = -12901
    case parameter = -12902
    case invalidSession = -12903
    case allocationFailed = -12904
    case pixelTransferNotSupported = -12905
    case couldNotFindVideoDecoder = -12906
    case couldNotCreateInstance = -12907
    case couldNotFindVideoEncoder = -12908
    case videoDecoderBadData = -12909
    case videoDecoderUnsupportedDataFormat = -12910
    case videoDecoderMalfunction = -12911
    case videoEncoderMalfunction = -12912
    case pixelRotationNotSupported = -12914
    case formatDescriptionChangeNotSupported = -12916
    case multiPassStorageIdentifierMismatch = -12213
    case multiPassStorageInvalid = -12214
    case frameSiloInvalidTimeStamp = -12215
    case frameSiloInvalidTimeRange = -12216
    /// No file could be made at a location. QUIRK: this is no constant of the headers. Observed by
    /// making a frame silo in a directory that doesn't exist on macOS 27.0.1; the silo tests pin it.
    case fileNotCreated = -17913
    case couldNotFindExtension = -19510
    /// A property's value of the wrong type: Core Media's number for an invalid parameter.
    case invalidPropertyValue = -12780
}
