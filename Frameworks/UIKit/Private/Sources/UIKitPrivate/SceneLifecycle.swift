/// The scene configurations an app's `Info.plist` describes under
/// `UIApplicationSceneManifest`.
public struct SceneManifest: Equatable {
    /// One configuration: the names of the classes a scene of a role is made
    /// from, and the storyboard its window shows.
    public struct Configuration: Equatable {
        public var name: String?
        public var delegateClassName: String?
        public var sceneClassName: String?
        public var storyboardName: String?

        public init(name: String? = nil, delegateClassName: String? = nil, sceneClassName: String? = nil, storyboardName: String? = nil) {
            self.name = name
            self.delegateClassName = delegateClassName
            self.sceneClassName = sceneClassName
            self.storyboardName = storyboardName
        }
    }

    /// Whether the app can have more than one scene at a time.
    public var supportsMultipleScenes: Bool
    /// The configurations of each session role, in the order listed.
    public var configurations: [String: [Configuration]]

    public init(supportsMultipleScenes: Bool = false, configurations: [String: [Configuration]] = [:]) {
        self.supportsMultipleScenes = supportsMultipleScenes
        self.configurations = configurations
    }

    /// Reads the manifest from the `Info.plist` dictionary; nil when it has
    /// none. Entries of the wrong type are skipped.
    public init?(info: [String: Any]) {
        guard let manifest = info["UIApplicationSceneManifest"] as? [String: Any] else { return nil }
        supportsMultipleScenes = (manifest["UIApplicationSupportsMultipleScenes"] as? Bool) ?? false
        var configurations: [String: [Configuration]] = [:]
        for (role, entries) in (manifest["UISceneConfigurations"] as? [String: Any]) ?? [:] {
            guard let list = entries as? [Any] else { continue }
            configurations[role] = list.compactMap { $0 as? [String: Any] }.map { entry in
                Configuration(name: entry["UISceneConfigurationName"] as? String,
                              delegateClassName: entry["UISceneDelegateClassName"] as? String,
                              sceneClassName: entry["UISceneClassName"] as? String,
                              storyboardName: entry["UISceneStoryboardFile"] as? String)
            }
        }
        self.configurations = configurations
    }

    /// The configuration of a role with this name, or with no name the role's
    /// first one.
    public func configuration(role: String, name: String?) -> Configuration? {
        let list = configurations[role] ?? []
        guard let name else { return list.first }
        return list.first { $0.name == name }
    }
}

/// Where a scene is in its life, with the values of `UISceneActivationState`.
public enum SceneActivation: Int, Sendable {
    case unattached = -1
    case foregroundActive = 0
    case foregroundInactive = 1
    case background = 2
}

/// One step a scene takes, which its delegate hears of and which is posted
/// as a notification.
public enum SceneStep: Equatable, Sendable {
    case willConnect
    case willEnterForeground
    case didBecomeActive
    case willResignActive
    case didEnterBackground
    case didDisconnect

    /// The state the scene is in once the step is done.
    public var resultingState: SceneActivation {
        switch self {
        case .willConnect: return .background
        case .willEnterForeground: return .foregroundInactive
        case .didBecomeActive: return .foregroundActive
        case .willResignActive: return .foregroundInactive
        case .didEnterBackground: return .background
        case .didDisconnect: return .unattached
        }
    }

    /// The name of the notification posted for the step.
    public var notificationName: String {
        switch self {
        case .willConnect: return "UISceneWillConnectNotification"
        case .willEnterForeground: return "UISceneWillEnterForegroundNotification"
        case .didBecomeActive: return "UISceneDidActivateNotification"
        case .willResignActive: return "UISceneWillDeactivateNotification"
        case .didEnterBackground: return "UISceneDidEnterBackgroundNotification"
        case .didDisconnect: return "UISceneDidDisconnectNotification"
        }
    }
}

public enum SceneLifecycle {
    /// The steps that take a scene from one state to another, in order. A
    /// scene goes up through the background and the inactive foreground to
    /// active, and down the same way; disconnecting first goes to the
    /// background. A scene that is not attached connects first; one that is
    /// already in the state takes no steps.
    public static func steps(from start: SceneActivation, to end: SceneActivation) -> [SceneStep] {
        if start == end { return [] }
        if end == .unattached {
            return steps(from: start, to: .background) + [.didDisconnect]
        }
        var steps: [SceneStep] = []
        var state = start
        if state == .unattached {
            steps.append(.willConnect)
            state = .background
        }
        let rank: [SceneActivation: Int] = [.background: 0, .foregroundInactive: 1, .foregroundActive: 2]
        while state != end {
            let step: SceneStep
            if rank[end]! > rank[state]! {
                step = state == .background ? .willEnterForeground : .didBecomeActive
            } else {
                step = state == .foregroundActive ? .willResignActive : .didEnterBackground
            }
            steps.append(step)
            state = step.resultingState
        }
        return steps
    }

    /// The state an app's scenes take for the application's state
    /// (`UIApplicationState`: active 0, inactive 1, background 2).
    public static func sceneState(forApplicationState state: Int) -> SceneActivation {
        switch state {
        case 0: return .foregroundActive
        case 1: return .foregroundInactive
        default: return .background
        }
    }
}
