/// An error of the OpenAL 1.1 specification, with its number.
@frozen public enum SoundError: Int32, Error, Sendable {
    case invalidName = 0xA001, invalidEnum, invalidValue, invalidOperation, outOfMemory
}

/// What a parameter, format or state is called in al.h, by number.
public enum Name {
    public static let sourceRelative: Int32 = 0x202
    public static let coneInnerAngle: Int32 = 0x1001, coneOuterAngle: Int32 = 0x1002, pitch: Int32 = 0x1003
    public static let position: Int32 = 0x1004, direction: Int32 = 0x1005, velocity: Int32 = 0x1006
    public static let looping: Int32 = 0x1007, buffer: Int32 = 0x1009, gain: Int32 = 0x100A
    public static let minGain: Int32 = 0x100D, maxGain: Int32 = 0x100E, orientation: Int32 = 0x100F
    public static let sourceState: Int32 = 0x1010, buffersQueued: Int32 = 0x1015, buffersProcessed: Int32 = 0x1016
    public static let referenceDistance: Int32 = 0x1020, rolloffFactor: Int32 = 0x1021, coneOuterGain: Int32 = 0x1022
    public static let maxDistance: Int32 = 0x1023, secondOffset: Int32 = 0x1024, sampleOffset: Int32 = 0x1025
    public static let byteOffset: Int32 = 0x1026, sourceType: Int32 = 0x1027
    public static let frequency: Int32 = 0x2001, bits: Int32 = 0x2002, channels: Int32 = 0x2003, size: Int32 = 0x2004
    public static let dopplerFactor: Int32 = 0xC000, dopplerVelocity: Int32 = 0xC001, speedOfSound: Int32 = 0xC003
    public static let distanceModel: Int32 = 0xD000
    public static let queueHasLooped: Int32 = 0x9000

    /// The numbers alGetEnumValue and alcGetEnumValue find by name.
    public static let numbers: [String: Int32] = [
        "AL_INVALID": -1, "AL_NONE": 0, "AL_FALSE": 0, "AL_TRUE": 1, "AL_SOURCE_RELATIVE": 0x202,
        "AL_CONE_INNER_ANGLE": 0x1001, "AL_CONE_OUTER_ANGLE": 0x1002, "AL_PITCH": 0x1003, "AL_POSITION": 0x1004,
        "AL_DIRECTION": 0x1005, "AL_VELOCITY": 0x1006, "AL_LOOPING": 0x1007, "AL_BUFFER": 0x1009, "AL_GAIN": 0x100A,
        "AL_MIN_GAIN": 0x100D, "AL_MAX_GAIN": 0x100E, "AL_ORIENTATION": 0x100F, "AL_SOURCE_STATE": 0x1010,
        "AL_INITIAL": 0x1011, "AL_PLAYING": 0x1012, "AL_PAUSED": 0x1013, "AL_STOPPED": 0x1014,
        "AL_BUFFERS_QUEUED": 0x1015, "AL_BUFFERS_PROCESSED": 0x1016, "AL_REFERENCE_DISTANCE": 0x1020,
        "AL_ROLLOFF_FACTOR": 0x1021, "AL_CONE_OUTER_GAIN": 0x1022, "AL_MAX_DISTANCE": 0x1023, "AL_SEC_OFFSET": 0x1024,
        "AL_SAMPLE_OFFSET": 0x1025, "AL_BYTE_OFFSET": 0x1026, "AL_SOURCE_TYPE": 0x1027, "AL_STATIC": 0x1028,
        "AL_STREAMING": 0x1029, "AL_UNDETERMINED": 0x1030, "AL_FORMAT_MONO8": 0x1100, "AL_FORMAT_MONO16": 0x1101,
        "AL_FORMAT_STEREO8": 0x1102, "AL_FORMAT_STEREO16": 0x1103, "AL_FORMAT_MONO_FLOAT32": 0x10010,
        "AL_FORMAT_STEREO_FLOAT32": 0x10011, "AL_FREQUENCY": 0x2001, "AL_BITS": 0x2002, "AL_CHANNELS": 0x2003,
        "AL_SIZE": 0x2004, "AL_UNUSED": 0x2010, "AL_PENDING": 0x2011, "AL_PROCESSED": 0x2012, "AL_NO_ERROR": 0,
        "AL_INVALID_NAME": 0xA001, "AL_INVALID_ENUM": 0xA002, "AL_INVALID_VALUE": 0xA003,
        "AL_INVALID_OPERATION": 0xA004, "AL_OUT_OF_MEMORY": 0xA005, "AL_VENDOR": 0xB001, "AL_VERSION": 0xB002,
        "AL_RENDERER": 0xB003, "AL_EXTENSIONS": 0xB004, "AL_DOPPLER_FACTOR": 0xC000, "AL_DOPPLER_VELOCITY": 0xC001,
        "AL_SPEED_OF_SOUND": 0xC003, "AL_DISTANCE_MODEL": 0xD000, "AL_INVERSE_DISTANCE": 0xD001,
        "AL_INVERSE_DISTANCE_CLAMPED": 0xD002, "AL_LINEAR_DISTANCE": 0xD003, "AL_LINEAR_DISTANCE_CLAMPED": 0xD004,
        "AL_EXPONENT_DISTANCE": 0xD005, "AL_EXPONENT_DISTANCE_CLAMPED": 0xD006,
        "ALC_FALSE": 0, "ALC_TRUE": 1, "ALC_FREQUENCY": 0x1007, "ALC_REFRESH": 0x1008, "ALC_SYNC": 0x1009,
        "ALC_MONO_SOURCES": 0x1010, "ALC_STEREO_SOURCES": 0x1011, "ALC_NO_ERROR": 0, "ALC_INVALID_DEVICE": 0xA001,
        "ALC_INVALID_CONTEXT": 0xA002, "ALC_INVALID_ENUM": 0xA003, "ALC_INVALID_VALUE": 0xA004,
        "ALC_OUT_OF_MEMORY": 0xA005, "ALC_DEFAULT_DEVICE_SPECIFIER": 0x1004, "ALC_DEVICE_SPECIFIER": 0x1005,
        "ALC_EXTENSIONS": 0x1006, "ALC_MAJOR_VERSION": 0x1000, "ALC_MINOR_VERSION": 0x1001,
        "ALC_ATTRIBUTES_SIZE": 0x1002, "ALC_ALL_ATTRIBUTES": 0x1003, "ALC_CONVERT_DATA_UPON_LOADING": 0xF001,
    ]
}
