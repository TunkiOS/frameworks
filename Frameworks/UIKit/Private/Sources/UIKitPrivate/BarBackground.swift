/// What a bar appearance's `configureWith…Background` methods set.
///
/// Read by black-box programs on Mac Catalyst 27.0: a new appearance has no
/// background effect, color or shadow color. The default background is a
/// blur effect with the system's chrome shadow color and no background color;
/// the opaque one is the system background color with that shadow and no
/// effect; the transparent one has no effect or colors. Each of them takes
/// away the images the appearance had.
public enum BarBackground: Sendable, Equatable {
    case `default`
    case opaque
    case transparent

    /// The pieces of an appearance's background, as kinds rather than objects.
    public struct Plan: Sendable, Equatable {
        /// Whether the background is the system's blur.
        public var blurEffect: Bool
        /// Whether the background color is the system background color (else none).
        public var systemBackgroundColor: Bool
        /// Whether the shadow is the system's chrome shadow color (else none).
        public var chromeShadowColor: Bool
        /// Whether the background image is taken away.
        public var clearsBackgroundImage: Bool
        /// Whether the shadow image is taken away.
        public var clearsShadowImage: Bool
    }

    /// What configuring with this background does.
    public var plan: Plan {
        switch self {
        case .default:
            return Plan(blurEffect: true, systemBackgroundColor: false, chromeShadowColor: true,
                        clearsBackgroundImage: true, clearsShadowImage: true)
        case .opaque:
            return Plan(blurEffect: false, systemBackgroundColor: true, chromeShadowColor: true,
                        clearsBackgroundImage: true, clearsShadowImage: true)
        case .transparent:
            return Plan(blurEffect: false, systemBackgroundColor: false, chromeShadowColor: false,
                        clearsBackgroundImage: true, clearsShadowImage: true)
        }
    }
}
