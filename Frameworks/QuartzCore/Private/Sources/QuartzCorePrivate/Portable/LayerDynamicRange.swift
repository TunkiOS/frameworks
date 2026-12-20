/// The display range and tone mapping preferences of a layer.
public struct LayerDynamicRange: Sendable {
    /// The legacy extended brightness flag, independent of the requested range.
    public var wantsExtendedContent = false
    /// The brightness headroom of the supplied content.
    public var headroom: Double = 0
    private var range = "standard"
    private var toneMap = "automatic"

    /// Makes the initial layer preferences.
    public init() {}

    /// The requested output range, falling back to standard for unknown values.
    public var preferredRange: String {
        get { range }
        set { range = ["automatic", "standard", "constrainedHigh", "high"].contains(newValue) ? newValue : "standard" }
    }

    /// The tone mapping mode, falling back to automatic for unknown values.
    public var toneMapMode: String {
        get { toneMap }
        set { toneMap = ["automatic", "never", "ifSupported"].contains(newValue) ? newValue : "automatic" }
    }
}
