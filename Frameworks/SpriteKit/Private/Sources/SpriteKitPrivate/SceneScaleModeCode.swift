import SpriteGraph

/// The SDK's codes for a scene's scale mode, in its declaration order.
public enum SceneScaleModeCode: Int, CaseIterable, Sendable {
    case fill = 0
    case aspectFill = 1
    case aspectFit = 2
    case resizeFill = 3

    /// The mode a new scene has: fill, as SpriteKit documents, where the engine starts with
    /// aspect fill.
    public static let initial = SceneScaleModeCode.fill

    /// The code for an engine scale mode.
    public init(_ mode: Scene.ScaleMode) {
        switch mode {
        case .fill: self = .fill
        case .aspectFill: self = .aspectFill
        case .aspectFit: self = .aspectFit
        case .resizeFill: self = .resizeFill
        }
    }

    /// The code for a raw value; codes the SDK does not declare resize to fill.
    public init(code: Int) {
        self = SceneScaleModeCode(rawValue: code) ?? .resizeFill
    }

    /// The engine's scale mode.
    public var engine: Scene.ScaleMode {
        switch self {
        case .fill: .fill
        case .aspectFill: .aspectFill
        case .aspectFit: .aspectFit
        case .resizeFill: .resizeFill
        }
    }
}
