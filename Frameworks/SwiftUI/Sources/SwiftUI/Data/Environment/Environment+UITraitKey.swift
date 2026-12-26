//
//  Environment+UITraitKey.swift
//  SwiftUI
//
//  Audited for 6.5.4
//  Status: Complete
//  ID: 859636D0EA4E0B7C4D7D1B41B613A4D5 (SwiftUI)

#if canImport(UIKit)

public import SwiftUICore
public import UIKit

/// An environment key that is bridged to a trait: UIKit's protocol, under the
/// name it had when SwiftUI declared it.
@available(iOS 17.0, tvOS 17.0, *)
@available(macOS, unavailable)
@available(watchOS, unavailable)
public typealias UITraitBridgedEnvironmentKey = UIKit.UITraitBridgedEnvironmentKey

extension EnvironmentValues {
    /// The value of a key that is bridged to a trait. One that no view has set
    /// is read from the traits the view is hosted with.
    @available(iOS 17.0, tvOS 17.0, *)
    @available(macOS, unavailable)
    @available(watchOS, unavailable)
    public subscript<K>(key: K.Type) -> K.Value where K: UITraitBridgedEnvironmentKey {
        get { getBridgeValue(for: key) }
        set { setBridgeValue(value: newValue, for: K.self) }
    }

    private func getBridgeValue<K>(for key: K.Type) -> K.Value where K: UITraitBridgedEnvironmentKey {
        valueWithSecondaryLookup(UITraitBridgedEnvironmentPropertyKeyLookup<K>.self)
    }

    private mutating func setBridgeValue<K>(value: K.Value, for key: K.Type) where K: UITraitBridgedEnvironmentKey {
        if !bridgedEnvironmentKeys.contains(where: { $0 == key }) {
            bridgedEnvironmentKeys.append(key)
        }
        setValue(value, for: key)
    }
}

private struct UITraitBridgedEnvironmentPropertyKeyLookup<K>: PropertyKeyLookup where K: UITraitBridgedEnvironmentKey {
    typealias Primary = EnvironmentPropertyKey<K>
    typealias Secondary = EnvironmentPropertyKey<InheritedTraitCollectionKey>

    static func lookup(in traitCollection: UITraitCollection?) -> K.Value? {
        traitCollection.map { K.read(from: $0) }
    }
}

struct UITraitBridgedEnvironmentResolver: BridgedEnvironmentResolver {
    static func read<K>(for key: K.Type, from environment: EnvironmentValues) -> K.Value where K: EnvironmentKey {
        let bridgeKey = key as! any UITraitBridgedEnvironmentKey.Type
        return environment[bridgeKey] as! K.Value
    }

    static func write<K>(for key: K.Type, to environment: inout EnvironmentValues, value: K.Value) where K: EnvironmentKey {
        let bridgeKey = key as! any UITraitBridgedEnvironmentKey.Type
        write(bridgedKey: bridgeKey, to: &environment, value: value)
    }

    static func write<K, V>(bridgedKey: K.Type, to environment: inout EnvironmentValues, value: V) where K: UITraitBridgedEnvironmentKey {
        environment[K.self] = value as! K.Value
    }
}

#endif
