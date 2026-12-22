import Foundation
import UIKitPrivate

// The classes that stand for UIKit's own traits. Each answers its identifier,
// name, default and whether it affects colors from UIKitPrivate's table.

/// The definition of a built-in trait by its class name.
private func builtIn(_ name: String) -> TraitDefinition { BuiltInTraits.definition("UITrait" + name)! }

@objc @implementation
extension __UITraitUserInterfaceIdiom {
    @objc class var identifier: String { builtIn("UserInterfaceIdiom").identifier }
    @objc class var name: String { builtIn("UserInterfaceIdiom").name }
    @objc class var affectsColorAppearance: Bool { builtIn("UserInterfaceIdiom").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("UserInterfaceIdiom").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitUserInterfaceStyle {
    @objc class var identifier: String { builtIn("UserInterfaceStyle").identifier }
    @objc class var name: String { builtIn("UserInterfaceStyle").name }
    @objc class var affectsColorAppearance: Bool { builtIn("UserInterfaceStyle").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("UserInterfaceStyle").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitLayoutDirection {
    @objc class var identifier: String { builtIn("LayoutDirection").identifier }
    @objc class var name: String { builtIn("LayoutDirection").name }
    @objc class var affectsColorAppearance: Bool { builtIn("LayoutDirection").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("LayoutDirection").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitDisplayScale {
    @objc class var identifier: String { builtIn("DisplayScale").identifier }
    @objc class var name: String { builtIn("DisplayScale").name }
    @objc class var affectsColorAppearance: Bool { builtIn("DisplayScale").affectsColorAppearance }
    @objc class var defaultValue: CGFloat {
        if case .float(let value) = builtIn("DisplayScale").defaultValue { return CGFloat(value) }
        return 0
    }
}

@objc @implementation
extension __UITraitHorizontalSizeClass {
    @objc class var identifier: String { builtIn("HorizontalSizeClass").identifier }
    @objc class var name: String { builtIn("HorizontalSizeClass").name }
    @objc class var affectsColorAppearance: Bool { builtIn("HorizontalSizeClass").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("HorizontalSizeClass").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitVerticalSizeClass {
    @objc class var identifier: String { builtIn("VerticalSizeClass").identifier }
    @objc class var name: String { builtIn("VerticalSizeClass").name }
    @objc class var affectsColorAppearance: Bool { builtIn("VerticalSizeClass").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("VerticalSizeClass").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitForceTouchCapability {
    @objc class var identifier: String { builtIn("ForceTouchCapability").identifier }
    @objc class var name: String { builtIn("ForceTouchCapability").name }
    @objc class var affectsColorAppearance: Bool { builtIn("ForceTouchCapability").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("ForceTouchCapability").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitPreferredContentSizeCategory {
    @objc class var identifier: String { builtIn("PreferredContentSizeCategory").identifier }
    @objc class var name: String { builtIn("PreferredContentSizeCategory").name }
    @objc class var affectsColorAppearance: Bool { builtIn("PreferredContentSizeCategory").affectsColorAppearance }
    @objc class var defaultValue: (any NSObjectProtocol)? {
        if case .object(let value) = builtIn("PreferredContentSizeCategory").defaultValue { return value?.base as? NSObject }
        return nil
    }
}

@objc @implementation
extension __UITraitDisplayGamut {
    @objc class var identifier: String { builtIn("DisplayGamut").identifier }
    @objc class var name: String { builtIn("DisplayGamut").name }
    @objc class var affectsColorAppearance: Bool { builtIn("DisplayGamut").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("DisplayGamut").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitAccessibilityContrast {
    @objc class var identifier: String { builtIn("AccessibilityContrast").identifier }
    @objc class var name: String { builtIn("AccessibilityContrast").name }
    @objc class var affectsColorAppearance: Bool { builtIn("AccessibilityContrast").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("AccessibilityContrast").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitUserInterfaceLevel {
    @objc class var identifier: String { builtIn("UserInterfaceLevel").identifier }
    @objc class var name: String { builtIn("UserInterfaceLevel").name }
    @objc class var affectsColorAppearance: Bool { builtIn("UserInterfaceLevel").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("UserInterfaceLevel").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitLegibilityWeight {
    @objc class var identifier: String { builtIn("LegibilityWeight").identifier }
    @objc class var name: String { builtIn("LegibilityWeight").name }
    @objc class var affectsColorAppearance: Bool { builtIn("LegibilityWeight").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("LegibilityWeight").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitActiveAppearance {
    @objc class var identifier: String { builtIn("ActiveAppearance").identifier }
    @objc class var name: String { builtIn("ActiveAppearance").name }
    @objc class var affectsColorAppearance: Bool { builtIn("ActiveAppearance").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("ActiveAppearance").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitToolbarItemPresentationSize {
    @objc class var identifier: String { builtIn("ToolbarItemPresentationSize").identifier }
    @objc class var name: String { builtIn("ToolbarItemPresentationSize").name }
    @objc class var affectsColorAppearance: Bool { builtIn("ToolbarItemPresentationSize").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("ToolbarItemPresentationSize").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitImageDynamicRange {
    @objc class var identifier: String { builtIn("ImageDynamicRange").identifier }
    @objc class var name: String { builtIn("ImageDynamicRange").name }
    @objc class var affectsColorAppearance: Bool { builtIn("ImageDynamicRange").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("ImageDynamicRange").defaultValue { return value }
        return 0
    }
}

@objc @implementation
extension __UITraitTypesettingLanguage {
    @objc class var identifier: String { builtIn("TypesettingLanguage").identifier }
    @objc class var name: String { builtIn("TypesettingLanguage").name }
    @objc class var defaultValue: (any NSObjectProtocol)? {
        if case .object(let value) = builtIn("TypesettingLanguage").defaultValue { return value?.base as? NSObject }
        return nil
    }
}

@objc @implementation
extension __UITraitSceneCaptureState {
    @objc class var identifier: String { builtIn("SceneCaptureState").identifier }
    @objc class var name: String { builtIn("SceneCaptureState").name }
    @objc class var affectsColorAppearance: Bool { builtIn("SceneCaptureState").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("SceneCaptureState").defaultValue { return value }
        return 0
    }
}

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension __UITraitHDRHeadroomUsageLimit {
    @objc class var identifier: String { builtIn("HDRHeadroomUsageLimit").identifier }
    @objc class var name: String { builtIn("HDRHeadroomUsageLimit").name }
    @objc class var affectsColorAppearance: Bool { builtIn("HDRHeadroomUsageLimit").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("HDRHeadroomUsageLimit").defaultValue { return value }
        return 0
    }
}

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension __UITraitResolvesNaturalAlignmentWithBaseWritingDirection {
    @objc class var identifier: String { builtIn("ResolvesNaturalAlignmentWithBaseWritingDirection").identifier }
    @objc class var name: String { builtIn("ResolvesNaturalAlignmentWithBaseWritingDirection").name }
    @objc class var affectsColorAppearance: Bool { builtIn("ResolvesNaturalAlignmentWithBaseWritingDirection").affectsColorAppearance }
    @objc class var defaultValue: (any NSObjectProtocol)? {
        if case .object(let value) = builtIn("ResolvesNaturalAlignmentWithBaseWritingDirection").defaultValue { return value?.base as? NSObject }
        return nil
    }
}

@available(iOS 27.0, macCatalyst 27.0, *)
@objc @implementation
extension __UITraitSystemPrefersReducedResourceUsage {
    @objc class var identifier: String { builtIn("SystemPrefersReducedResourceUsage").identifier }
    @objc class var name: String { builtIn("SystemPrefersReducedResourceUsage").name }
    @objc class var affectsColorAppearance: Bool { builtIn("SystemPrefersReducedResourceUsage").affectsColorAppearance }
    @objc class var defaultValue: Int {
        if case .integer(let value) = builtIn("SystemPrefersReducedResourceUsage").defaultValue { return value }
        return 0
    }
}
