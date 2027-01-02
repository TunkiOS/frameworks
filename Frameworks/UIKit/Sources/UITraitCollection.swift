import Foundation
import ObjectiveC
import UIKitPrivate

// Trait collections: immutable sets of trait values over UIKitPrivate's
// TraitValues, the trait classes that name them, and the current collection.

/// A collection's values, in an object of their own.
final class TraitRecord {
    var values = TraitValues()
}

/// How a trait class is known: its identifier and, for one the program
/// defines, what it answers about itself.
enum TraitClasses {
    /// The identifier of a trait: what the class answers, else its name.
    static func identifier(_ trait: AnyClass) -> String {
        let selector = NSSelectorFromString("identifier")
        if let builtIn = BuiltInTraits.definition(NSStringFromClass(trait)) { return builtIn.identifier }
        if let object = trait as AnyObject as? NSObjectProtocol, object.responds(to: selector),
           let answer = object.perform(selector)?.takeUnretainedValue() as? String {
            return answer
        }
        return NSStringFromClass(trait)
    }

    /// The trait classes by identifier, as they are first seen.
    nonisolated(unsafe) static var known: [String: AnyClass] = [:]

    /// Remembers a trait class, so that sets of changed traits can name it.
    static func note(_ trait: AnyClass) -> String {
        let id = identifier(trait)
        if known[id] == nil { known[id] = trait }
        return id
    }

    /// The class of an identifier.
    static func trait(_ identifier: String) -> AnyClass? {
        known[identifier] ?? NSClassFromString(identifier)
    }

    /// The default of a trait, read from the class when it is not built in.
    static func defaultValue(_ trait: AnyClass, kind: TraitValue) -> TraitValue {
        if let builtIn = BuiltInTraits.definition(identifier(trait)) { return builtIn.defaultValue }
        let selector = NSSelectorFromString("defaultValue")
        guard let meta = object_getClass(trait), class_respondsToSelector(meta, selector) else { return kind }
        let imp = class_getMethodImplementation(meta, selector)
        switch kind {
        case .float:
            typealias Getter = @convention(c) (AnyClass, Selector) -> CGFloat
            return .float(Double(unsafeBitCast(imp, to: Getter.self)(trait, selector)))
        case .integer:
            typealias Getter = @convention(c) (AnyClass, Selector) -> Int
            return .integer(unsafeBitCast(imp, to: Getter.self)(trait, selector))
        case .object:
            typealias Getter = @convention(c) (AnyClass, Selector) -> Unmanaged<AnyObject>?
            return .object(unsafeBitCast(imp, to: Getter.self)(trait, selector)?.takeUnretainedValue() as? NSObject)
        }
    }

    /// Whether a change of the trait can change a color.
    static func affectsColor(_ identifier: String) -> Bool {
        if let builtIn = BuiltInTraits.definition(identifier) { return builtIn.affectsColorAppearance }
        if identifier.hasPrefix(SwiftTraits.prefix) { return SwiftTraits.affectsColor(identifier) }
        guard let trait = trait(identifier), let meta = object_getClass(trait) else { return false }
        let selector = NSSelectorFromString("affectsColorAppearance")
        guard class_respondsToSelector(meta, selector) else { return false }
        typealias Getter = @convention(c) (AnyClass, Selector) -> Bool
        return unsafeBitCast(class_getMethodImplementation(meta, selector), to: Getter.self)(trait, selector)
    }
}

extension TraitValues {
    /// The number a trait has, or its default.
    func float(_ id: String) -> Double {
        if case .float(let value) = self[id] ?? BuiltInTraits.definition(id)?.defaultValue ?? .float(0) { return value }
        return 0
    }

    /// The whole number a trait has, or its default.
    func integer(_ id: String) -> Int {
        if case .integer(let value) = self[id] ?? BuiltInTraits.definition(id)?.defaultValue ?? .integer(0) { return value }
        return 0
    }

    /// The object a trait has, or its default.
    func object(_ id: String) -> AnyObject? {
        if case .object(let value) = self[id] ?? BuiltInTraits.definition(id)?.defaultValue ?? .object(nil) {
            return value.map { $0.base as AnyObject }
        }
        return nil
    }
}

/// Trait ids of the built-in traits, by the property names that read them.
enum TraitID {
    static let idiom = "UITraitUserInterfaceIdiom", style = "UITraitUserInterfaceStyle"
    static let direction = "UITraitLayoutDirection", scale = "UITraitDisplayScale"
    static let horizontal = "UITraitHorizontalSizeClass", vertical = "UITraitVerticalSizeClass"
    static let forceTouch = "UITraitForceTouchCapability", contentSize = "UITraitPreferredContentSizeCategory"
    static let gamut = "UITraitDisplayGamut", contrast = "UITraitAccessibilityContrast"
    static let level = "UITraitUserInterfaceLevel", legibility = "UITraitLegibilityWeight"
    static let active = "UITraitActiveAppearance", toolbar = "UITraitToolbarItemPresentationSize"
    static let dynamicRange = "UITraitImageDynamicRange", language = "UITraitTypesettingLanguage"
    static let capture = "UITraitSceneCaptureState", headroom = "UITraitHDRHeadroomUsageLimit"
    static let naturalAlignment = "UITraitResolvesNaturalAlignmentWithBaseWritingDirection"
    static let reducedResources = "UITraitSystemPrefersReducedResourceUsage"
    static let listEnvironment = "UITraitListEnvironment"
}

/// The current collection of each thread.
enum CurrentTraits {
    private static let key = "UIKitCurrentTraitCollection"

    static var collection: UITraitCollection {
        get { (Thread.current.threadDictionary[key] as? UITraitCollection) ?? fallback }
        set { Thread.current.threadDictionary[key] = newValue }
    }

    /// The collection that is current until something sets one: the main
    /// screen's.
    static var fallback: UITraitCollection { UIScreen.main.traitCollection }
}

@objc @implementation
extension UITraitCollection {
    @nonobjc final let record = TraitRecord()

    @objc override init() { super.init() }

    @nonobjc convenience init(values: TraitValues) {
        self.init()
        record.values = values
    }

    @nonobjc final var values: TraitValues { record.values }

    /// The values, of which a program reads one; what it does then depends on that trait.
    @nonobjc final func reading(_ id: String) -> TraitValues {
        TraitReads.note(id)
        return record.values
    }

    @nonobjc private final func replacing(_ id: String, _ value: TraitValue) -> UITraitCollection {
        var values = record.values
        values[id] = value
        return UITraitCollection(values: values)
    }

    /// Whether every value the other collection gives is the same here; true for nil.
    @objc(containsTraitsInCollection:)
    func containsTraits(in trait: UITraitCollection?) -> Bool {
        guard let trait else { return true }
        return record.values.contains(trait.record.values)
    }

    /// The collections laid over each other, later values winning.
    @objc(traitCollectionWithTraitsFromCollections:) class func traitCollection(traitsFrom traitCollections: [UITraitCollection]) -> UITraitCollection { UITraitCollection(traitsFrom: traitCollections) }

    // MARK: Built-in traits

    @objc(traitCollectionWithUserInterfaceIdiom:) class func traitCollection(userInterfaceIdiom idiom: UIUserInterfaceIdiom) -> UITraitCollection { UITraitCollection(userInterfaceIdiom: idiom) }
    @objc var userInterfaceIdiom: UIUserInterfaceIdiom { UIUserInterfaceIdiom(rawValue: reading(TraitID.idiom).integer(TraitID.idiom)) ?? .unspecified }

    @objc(traitCollectionWithUserInterfaceStyle:) class func traitCollection(userInterfaceStyle: UIUserInterfaceStyle) -> UITraitCollection { UITraitCollection(userInterfaceStyle: userInterfaceStyle) }
    @objc var userInterfaceStyle: UIUserInterfaceStyle { UIUserInterfaceStyle(rawValue: reading(TraitID.style).integer(TraitID.style)) ?? .unspecified }

    @objc(traitCollectionWithLayoutDirection:) class func traitCollection(layoutDirection: UITraitEnvironmentLayoutDirection) -> UITraitCollection { UITraitCollection(layoutDirection: layoutDirection) }
    @objc var layoutDirection: UITraitEnvironmentLayoutDirection { UITraitEnvironmentLayoutDirection(rawValue: reading(TraitID.direction).integer(TraitID.direction)) ?? .unspecified }

    @objc(traitCollectionWithDisplayScale:) class func traitCollection(displayScale scale: CGFloat) -> UITraitCollection { UITraitCollection(displayScale: scale) }
    @objc var displayScale: CGFloat { CGFloat(reading(TraitID.scale).float(TraitID.scale)) }

    @objc(traitCollectionWithHorizontalSizeClass:) class func traitCollection(horizontalSizeClass: UIUserInterfaceSizeClass) -> UITraitCollection { UITraitCollection(horizontalSizeClass: horizontalSizeClass) }
    @objc var horizontalSizeClass: UIUserInterfaceSizeClass { UIUserInterfaceSizeClass(rawValue: reading(TraitID.horizontal).integer(TraitID.horizontal)) ?? .unspecified }

    @objc(traitCollectionWithVerticalSizeClass:) class func traitCollection(verticalSizeClass: UIUserInterfaceSizeClass) -> UITraitCollection { UITraitCollection(verticalSizeClass: verticalSizeClass) }
    @objc var verticalSizeClass: UIUserInterfaceSizeClass { UIUserInterfaceSizeClass(rawValue: reading(TraitID.vertical).integer(TraitID.vertical)) ?? .unspecified }

    @objc(traitCollectionWithForceTouchCapability:) class func traitCollection(forceTouchCapability capability: UIForceTouchCapability) -> UITraitCollection { UITraitCollection(forceTouchCapability: capability) }
    @objc var forceTouchCapability: UIForceTouchCapability { UIForceTouchCapability(rawValue: reading(TraitID.forceTouch).integer(TraitID.forceTouch)) ?? .unknown }

    @objc(traitCollectionWithPreferredContentSizeCategory:) class func traitCollection(preferredContentSizeCategory: UIContentSizeCategory) -> UITraitCollection { UITraitCollection(preferredContentSizeCategory: preferredContentSizeCategory) }
    @objc var preferredContentSizeCategory: UIContentSizeCategory {
        UIContentSizeCategory(rawValue: (reading(TraitID.contentSize).object(TraitID.contentSize) as? String) ?? ContentSizeCategories.unspecified)
    }

    @objc(traitCollectionWithDisplayGamut:) class func traitCollection(displayGamut: UIDisplayGamut) -> UITraitCollection { UITraitCollection(displayGamut: displayGamut) }
    @objc var displayGamut: UIDisplayGamut { UIDisplayGamut(rawValue: reading(TraitID.gamut).integer(TraitID.gamut)) ?? .unspecified }

    @objc(traitCollectionWithAccessibilityContrast:) class func traitCollection(accessibilityContrast: UIAccessibilityContrast) -> UITraitCollection { UITraitCollection(accessibilityContrast: accessibilityContrast) }
    @objc var accessibilityContrast: UIAccessibilityContrast { UIAccessibilityContrast(rawValue: reading(TraitID.contrast).integer(TraitID.contrast)) ?? .unspecified }

    @objc(traitCollectionWithUserInterfaceLevel:) class func traitCollection(userInterfaceLevel: UIUserInterfaceLevel) -> UITraitCollection { UITraitCollection(userInterfaceLevel: userInterfaceLevel) }
    @objc var userInterfaceLevel: UIUserInterfaceLevel { UIUserInterfaceLevel(rawValue: reading(TraitID.level).integer(TraitID.level)) ?? .unspecified }

    @objc(traitCollectionWithLegibilityWeight:) class func traitCollection(legibilityWeight: UILegibilityWeight) -> UITraitCollection { UITraitCollection(legibilityWeight: legibilityWeight) }
    @objc var legibilityWeight: UILegibilityWeight { UILegibilityWeight(rawValue: reading(TraitID.legibility).integer(TraitID.legibility)) ?? .unspecified }

    @objc(traitCollectionWithActiveAppearance:) class func traitCollection(activeAppearance: UIUserInterfaceActiveAppearance) -> UITraitCollection { UITraitCollection(activeAppearance: activeAppearance) }
    @objc var activeAppearance: UIUserInterfaceActiveAppearance { UIUserInterfaceActiveAppearance(rawValue: reading(TraitID.active).integer(TraitID.active)) ?? .unspecified }

    @objc(traitCollectionWithToolbarItemPresentationSize:) class func traitCollection(toolbarItemPresentationSize: UINSToolbarItemPresentationSize) -> UITraitCollection { UITraitCollection(toolbarItemPresentationSize: toolbarItemPresentationSize) }
    @objc var toolbarItemPresentationSize: UINSToolbarItemPresentationSize { UINSToolbarItemPresentationSize(rawValue: reading(TraitID.toolbar).integer(TraitID.toolbar)) ?? .unspecified }

    @objc(traitCollectionWithImageDynamicRange:) class func traitCollection(imageDynamicRange: UIImage.DynamicRange) -> UITraitCollection { UITraitCollection(imageDynamicRange: imageDynamicRange) }
    @objc var imageDynamicRange: UIImage.DynamicRange { UIImage.DynamicRange(rawValue: reading(TraitID.dynamicRange).integer(TraitID.dynamicRange)) ?? .unspecified }

    @objc(traitCollectionWithTypesettingLanguage:) class func __traitCollection(typesettingLanguage language: String) -> UITraitCollection { UITraitCollection(__typesettingLanguage: language) }
    /// The language, or empty when none is given.
    @objc(typesettingLanguage) var __typesettingLanguage: String { (reading(TraitID.language).object(TraitID.language) as? String) ?? "" }

    @objc(traitCollectionWithSceneCaptureState:) class func traitCollection(sceneCaptureState: UISceneCaptureState) -> UITraitCollection { UITraitCollection(sceneCaptureState: sceneCaptureState) }
    @objc var sceneCaptureState: UISceneCaptureState { UISceneCaptureState(rawValue: reading(TraitID.capture).integer(TraitID.capture)) ?? .unspecified }

    @objc(traitCollectionWithListEnvironment:) class func traitCollection(listEnvironment: UIListEnvironment) -> UITraitCollection { UITraitCollection(listEnvironment: listEnvironment) }
    @objc var listEnvironment: UIListEnvironment { UIListEnvironment(rawValue: reading(TraitID.listEnvironment).integer(TraitID.listEnvironment)) ?? .unspecified }

    @objc var hdrHeadroomUsageLimit: UIHDRHeadroomUsageLimit { UIHDRHeadroomUsageLimit(rawValue: reading(TraitID.headroom).integer(TraitID.headroom)) ?? .unspecified }
    @objc(traitCollectionWithHDRHeadroomUsageLimit:) class func traitCollection(hdrHeadroomUsageLimit: UIHDRHeadroomUsageLimit) -> UITraitCollection { UITraitCollection(hdrHeadroomUsageLimit: hdrHeadroomUsageLimit) }

    @objc(traitCollectionWithResolvesNaturalAlignmentWithBaseWritingDirection:) class func __traitCollection(resolvesNaturalAlignmentWithBaseWritingDirection value: Bool) -> UITraitCollection { UITraitCollection(__resolvesNaturalAlignmentWithBaseWritingDirection: value) }
    /// Whether natural alignment follows the text's own direction; it does unless the collection says otherwise.
    @objc(resolvesNaturalAlignmentWithBaseWritingDirection) var __resolvesNaturalAlignmentWithBaseWritingDirection: Bool { (reading(TraitID.naturalAlignment).object(TraitID.naturalAlignment) as? NSNumber)?.boolValue ?? true }

    @objc(traitCollectionWithSystemPrefersReducedResourceUsage:) class func __traitCollection(systemPrefersReducedResourceUsage value: Bool) -> UITraitCollection { UITraitCollection(__systemPrefersReducedResourceUsage: value) }
    @objc(systemPrefersReducedResourceUsage) var __systemPrefersReducedResourceUsage: Bool { reading(TraitID.reducedResources).integer(TraitID.reducedResources) != 0 }

    // MARK: Any trait

    @objc(traitCollectionWithTraits:) class func __traitCollection(mutations: (any __UIMutableTraits) -> Void) -> UITraitCollection { UITraitCollection(__mutations: mutations) }

    @objc(traitCollectionByModifyingTraits:)
    func __modifyingTraits(_ mutations: (any __UIMutableTraits) -> Void) -> UITraitCollection {
        let editor = TraitEditor(record.values)
        mutations(editor)
        return UITraitCollection(values: editor.values)
    }

    @objc(traitCollectionWithCGFloatValue:forTrait:) class func __traitCollection(cgFloatValue value: CGFloat, forTrait trait: any __UICGFloatTraitDefinition.Type) -> UITraitCollection { UITraitCollection(__cgFloatValue: value, forTrait: trait) }
    @objc(traitCollectionByReplacingCGFloatValue:forTrait:)
    func __replacingCGFloatValue(_ value: CGFloat, forTrait trait: any __UICGFloatTraitDefinition.Type) -> UITraitCollection {
        replacing(TraitClasses.note(trait), .float(Double(value)))
    }
    @objc(valueForCGFloatTrait:)
    func __value(forCGFloatTrait trait: any __UICGFloatTraitDefinition.Type) -> CGFloat {
        let id = TraitClasses.note(trait)
        if case .float(let value) = reading(id)[id] ?? TraitClasses.defaultValue(trait, kind: .float(0)) { return CGFloat(value) }
        return 0
    }

    @objc(traitCollectionWithNSIntegerValue:forTrait:) class func __traitCollection(nsIntegerValue value: Int, forTrait trait: any __UINSIntegerTraitDefinition.Type) -> UITraitCollection { UITraitCollection(__nsIntegerValue: value, forTrait: trait) }
    @objc(traitCollectionByReplacingNSIntegerValue:forTrait:)
    func __replacingNSIntegerValue(_ value: Int, forTrait trait: any __UINSIntegerTraitDefinition.Type) -> UITraitCollection {
        replacing(TraitClasses.note(trait), .integer(value))
    }
    @objc(valueForNSIntegerTrait:)
    func __value(forNSIntegerTrait trait: any __UINSIntegerTraitDefinition.Type) -> Int {
        let id = TraitClasses.note(trait)
        if case .integer(let value) = reading(id)[id] ?? TraitClasses.defaultValue(trait, kind: .integer(0)) { return value }
        return 0
    }

    @objc(traitCollectionWithObject:forTrait:) class func __traitCollection(object: (any NSObjectProtocol)?, forTrait trait: any __UIObjectTraitDefinition.Type) -> UITraitCollection { UITraitCollection(__object: object, forTrait: trait) }
    @objc(traitCollectionByReplacingObject:forTrait:)
    func __replacing(_ object: (any NSObjectProtocol)?, forTrait trait: any __UIObjectTraitDefinition.Type) -> UITraitCollection {
        replacing(TraitClasses.note(trait), .object(object as? NSObject))
    }
    @objc(objectForTrait:)
    func __object(forTrait trait: any __UIObjectTraitDefinition.Type) -> (any NSObjectProtocol)? {
        let id = TraitClasses.note(trait)
        if case .object(let value) = reading(id)[id] ?? TraitClasses.defaultValue(trait, kind: .object(nil)) {
            return value?.base as? NSObject
        }
        return nil
    }

    /// The trait classes whose values differ; against nil, every trait this collection gives.
    @objc(changedTraitsFromTraitCollection:)
    func __changedTraits(from traitCollection: UITraitCollection?) -> Set<AnyHashable> {
        let ids = record.values.changed(from: traitCollection?.record.values ?? TraitValues())
        return Set(ids.compactMap { TraitClasses.trait($0).map { AnyHashable($0 as AnyObject as! NSObject) } })
    }

    /// QUIRK: the system also lists traits of its own (vibrancy and the
    /// like) that are not public; only the public ones are listed here.
    /// Observed on Mac Catalyst 27.0, pinned by TraitTests.
    @objc(systemTraitsAffectingColorAppearance) class var __systemTraitsAffectingColorAppearance: [any __UITraitDefinition.Type] {
        BuiltInTraits.all.filter(\.affectsColorAppearance).compactMap { NSClassFromString($0.identifier) as? any __UITraitDefinition.Type }
    }

    @objc(systemTraitsAffectingImageLookup) class var __systemTraitsAffectingImageLookup: [any __UITraitDefinition.Type] {
        BuiltInTraits.affectingImageLookup.compactMap { NSClassFromString($0) as? any __UITraitDefinition.Type }
    }

    // MARK: The current collection

    /// The collection of this thread; the main screen's until one is set.
    @objc(currentTraitCollection) class var current: UITraitCollection {
        get { CurrentTraits.collection }
        set { CurrentTraits.collection = newValue }
    }

    /// Makes this collection current while the block runs.
    @objc(performAsCurrentTraitCollection:)
    func performAsCurrent(_ actions: () -> Void) {
        let previous = Thread.current.threadDictionary["UIKitCurrentTraitCollection"]
        CurrentTraits.collection = self
        defer { Thread.current.threadDictionary["UIKitCurrentTraitCollection"] = previous }
        actions()
    }

    /// Whether a trait that affects colors differs; true against nil.
    @objc(hasDifferentColorAppearanceComparedToTraitCollection:)
    func hasDifferentColorAppearance(comparedTo traitCollection: UITraitCollection?) -> Bool {
        guard let traitCollection else { return true }
        return record.values.changed(from: traitCollection.record.values).contains(where: TraitClasses.affectsColor)
    }

    @objc var imageConfiguration: UIImage.Configuration { UIImage.Configuration(traitCollection: self) }

    // MARK: Object

    /// Collections are equal when they give the same traits the same values.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UITraitCollection else { return false }
        return other.record.values == record.values
    }

    @objc public override var hash: Int { record.values.hashValue }

    /// Immutable: a copy is the collection itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @objc public override var description: String {
        let parts = [TraitDescription.describe(record.values), SwiftTraits.describe(record.values)].filter { !$0.isEmpty }
        return "<UITraitCollection: \(String(format: "%p", unsafeBitCast(self, to: Int.self))); \(parts.joined(separator: ", "))>"
    }
}

/// The values a block building a collection sets, and an environment's
/// overrides.
class TraitEditor: NSObject, __UIMutableTraits {
    var values: TraitValues
    /// Called after every change, so an environment can pass it on.
    var changed: (() -> Void)?

    init(_ values: TraitValues) { self.values = values }

    func set(_ id: String, _ value: TraitValue) {
        values[id] = value
        changed?()
    }

    func setCGFloatValue(_ value: CGFloat, forTrait trait: any __UICGFloatTraitDefinition.Type) { set(TraitClasses.note(trait), .float(Double(value))) }
    func value(forCGFloatTrait trait: any __UICGFloatTraitDefinition.Type) -> CGFloat {
        UITraitCollection(values: values).__value(forCGFloatTrait: trait)
    }
    func setNSIntegerValue(_ value: Int, forTrait trait: any __UINSIntegerTraitDefinition.Type) { set(TraitClasses.note(trait), .integer(value)) }
    func value(forNSIntegerTrait trait: any __UINSIntegerTraitDefinition.Type) -> Int {
        UITraitCollection(values: values).__value(forNSIntegerTrait: trait)
    }
    func setObject(_ object: (any NSObjectProtocol)?, forTrait trait: any __UIObjectTraitDefinition.Type) { set(TraitClasses.note(trait), .object(object as? NSObject)) }
    func object(forTrait trait: any __UIObjectTraitDefinition.Type) -> (any NSObjectProtocol)? {
        UITraitCollection(values: values).__object(forTrait: trait)
    }

    private var collection: UITraitCollection { UITraitCollection(values: values) }

    var userInterfaceIdiom: UIUserInterfaceIdiom {
        get { collection.userInterfaceIdiom } set { set(TraitID.idiom, .integer(newValue.rawValue)) }
    }
    var userInterfaceStyle: UIUserInterfaceStyle {
        get { collection.userInterfaceStyle } set { set(TraitID.style, .integer(newValue.rawValue)) }
    }
    var layoutDirection: UITraitEnvironmentLayoutDirection {
        get { collection.layoutDirection } set { set(TraitID.direction, .integer(newValue.rawValue)) }
    }
    var displayScale: CGFloat {
        get { collection.displayScale } set { set(TraitID.scale, .float(Double(newValue))) }
    }
    var horizontalSizeClass: UIUserInterfaceSizeClass {
        get { collection.horizontalSizeClass } set { set(TraitID.horizontal, .integer(newValue.rawValue)) }
    }
    var verticalSizeClass: UIUserInterfaceSizeClass {
        get { collection.verticalSizeClass } set { set(TraitID.vertical, .integer(newValue.rawValue)) }
    }
    var forceTouchCapability: UIForceTouchCapability {
        get { collection.forceTouchCapability } set { set(TraitID.forceTouch, .integer(newValue.rawValue)) }
    }
    var preferredContentSizeCategory: UIContentSizeCategory {
        get { collection.preferredContentSizeCategory } set { set(TraitID.contentSize, .object(newValue.rawValue)) }
    }
    var displayGamut: UIDisplayGamut {
        get { collection.displayGamut } set { set(TraitID.gamut, .integer(newValue.rawValue)) }
    }
    var accessibilityContrast: UIAccessibilityContrast {
        get { collection.accessibilityContrast } set { set(TraitID.contrast, .integer(newValue.rawValue)) }
    }
    var userInterfaceLevel: UIUserInterfaceLevel {
        get { collection.userInterfaceLevel } set { set(TraitID.level, .integer(newValue.rawValue)) }
    }
    var legibilityWeight: UILegibilityWeight {
        get { collection.legibilityWeight } set { set(TraitID.legibility, .integer(newValue.rawValue)) }
    }
    var activeAppearance: UIUserInterfaceActiveAppearance {
        get { collection.activeAppearance } set { set(TraitID.active, .integer(newValue.rawValue)) }
    }
    var toolbarItemPresentationSize: UINSToolbarItemPresentationSize {
        get { collection.toolbarItemPresentationSize } set { set(TraitID.toolbar, .integer(newValue.rawValue)) }
    }
    var imageDynamicRange: UIImage.DynamicRange {
        get { collection.imageDynamicRange } set { set(TraitID.dynamicRange, .integer(newValue.rawValue)) }
    }
    var sceneCaptureState: UISceneCaptureState {
        get { collection.sceneCaptureState } set { set(TraitID.capture, .integer(newValue.rawValue)) }
    }
    var typesettingLanguage: String {
        get { collection.__typesettingLanguage } set { set(TraitID.language, .object(newValue)) }
    }
    var listEnvironment: UIListEnvironment {
        get { collection.listEnvironment } set { set(TraitID.listEnvironment, .integer(newValue.rawValue)) }
    }
    @available(iOS 26.0, macCatalyst 26.0, *)
    var resolvesNaturalAlignmentWithBaseWritingDirection: Bool {
        get { collection.__resolvesNaturalAlignmentWithBaseWritingDirection }
        set { set(TraitID.naturalAlignment, .object(NSNumber(value: newValue))) }
    }
    @available(iOS 27.0, macCatalyst 27.0, *)
    var systemPrefersReducedResourceUsage: Bool {
        get { collection.__systemPrefersReducedResourceUsage } set { set(TraitID.reducedResources, .integer(newValue ? 1 : 0)) }
    }
    @available(iOS 26.0, macCatalyst 26.0, *)
    var tabAccessoryEnvironment: UITabAccessory.Environment {
        get { collection.tabAccessoryEnvironment } set { set(BarTraitID.tabAccessory, .integer(newValue.rawValue)) }
    }
    @available(iOS 26.0, macCatalyst 26.0, *)
    var splitViewControllerLayoutEnvironment: UISplitViewController.LayoutEnvironment {
        get { collection.splitViewControllerLayoutEnvironment } set { set(BarTraitID.splitLayout, .integer(newValue.rawValue)) }
    }
}

/// An environment's trait overrides, which can also be removed.
final class TraitOverrides: TraitEditor, __UITraitOverrides {
    /// The Swift traits overridden with their default values, by key. They have no entry in `values`:
    /// an environment takes such a trait out of what it inherits.
    var defaulted: Set<String> = []

    func containsTrait(_ trait: any __UITraitDefinition.Type) -> Bool { values.contains(TraitClasses.note(trait)) }

    func removeTrait(_ trait: any __UITraitDefinition.Type) {
        values[TraitClasses.note(trait)] = nil
        changed?()
    }
}

// The two content size functions are refined for Swift, so their Swift names
// are not the C ones; they are exported by symbol, taking the categories as
// the object pointers C passes.

/// Whether a category is one of the accessibility sizes.
@c(UIContentSizeCategoryIsAccessibilityCategory)
public func contentSizeCategoryIsAccessibility(_ category: UnsafeRawPointer) -> Bool {
    ContentSizeCategories.isAccessibility(Unmanaged<NSString>.fromOpaque(category).takeUnretainedValue() as String)
}

/// Orders two categories by size, the one that says none before the others. A string that is no category raises an exception.
@c(UIContentSizeCategoryCompareToCategory)
public func contentSizeCategoryCompare(_ lhs: UnsafeRawPointer, _ rhs: UnsafeRawPointer) -> Int {
    let first = Unmanaged<NSString>.fromOpaque(lhs).takeUnretainedValue() as String
    let second = Unmanaged<NSString>.fromOpaque(rhs).takeUnretainedValue() as String
    guard ContentSizeCategories.place(first) != nil, ContentSizeCategories.place(second) != nil else {
        NSException(name: .internalInconsistencyException, reason: "Only the content size categories have an order; \(first) and \(second) were compared.").raise()
        return 0
    }
    return ContentSizeCategories.compare(first, second)
}

extension UITraitCollection {
    /// The Swift initializer for the class method `+traitCollectionWithTraitsFromCollections`.
    public convenience init(traitsFrom traitCollections: [UITraitCollection]) {
        self.init()
        record.values = TraitValues.merged(traitCollections.map { $0.record.values })
    }

    /// The Swift initializer for the class method `+traitCollectionWithUserInterfaceIdiom`.
    public convenience init(userInterfaceIdiom idiom: UIUserInterfaceIdiom) {
        self.init()
        record.values[TraitID.idiom] = .integer(idiom.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithUserInterfaceStyle`.
    public convenience init(userInterfaceStyle: UIUserInterfaceStyle) {
        self.init()
        record.values[TraitID.style] = .integer(userInterfaceStyle.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithLayoutDirection`.
    public convenience init(layoutDirection: UITraitEnvironmentLayoutDirection) {
        self.init()
        record.values[TraitID.direction] = .integer(layoutDirection.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithDisplayScale`.
    public convenience init(displayScale scale: CGFloat) {
        self.init()
        record.values[TraitID.scale] = .float(Double(scale))
    }

    /// The Swift initializer for the class method `+traitCollectionWithHorizontalSizeClass`.
    public convenience init(horizontalSizeClass: UIUserInterfaceSizeClass) {
        self.init()
        record.values[TraitID.horizontal] = .integer(horizontalSizeClass.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithVerticalSizeClass`.
    public convenience init(verticalSizeClass: UIUserInterfaceSizeClass) {
        self.init()
        record.values[TraitID.vertical] = .integer(verticalSizeClass.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithForceTouchCapability`.
    public convenience init(forceTouchCapability capability: UIForceTouchCapability) {
        self.init()
        record.values[TraitID.forceTouch] = .integer(capability.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithPreferredContentSizeCategory`.
    public convenience init(preferredContentSizeCategory: UIContentSizeCategory) {
        self.init()
        record.values[TraitID.contentSize] = .object(preferredContentSizeCategory.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithDisplayGamut`.
    public convenience init(displayGamut: UIDisplayGamut) {
        self.init()
        record.values[TraitID.gamut] = .integer(displayGamut.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithAccessibilityContrast`.
    public convenience init(accessibilityContrast: UIAccessibilityContrast) {
        self.init()
        record.values[TraitID.contrast] = .integer(accessibilityContrast.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithUserInterfaceLevel`.
    public convenience init(userInterfaceLevel: UIUserInterfaceLevel) {
        self.init()
        record.values[TraitID.level] = .integer(userInterfaceLevel.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithLegibilityWeight`.
    public convenience init(legibilityWeight: UILegibilityWeight) {
        self.init()
        record.values[TraitID.legibility] = .integer(legibilityWeight.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithActiveAppearance`.
    public convenience init(activeAppearance: UIUserInterfaceActiveAppearance) {
        self.init()
        record.values[TraitID.active] = .integer(activeAppearance.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithToolbarItemPresentationSize`.
    public convenience init(toolbarItemPresentationSize: UINSToolbarItemPresentationSize) {
        self.init()
        record.values[TraitID.toolbar] = .integer(toolbarItemPresentationSize.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithImageDynamicRange`.
    public convenience init(imageDynamicRange: UIImage.DynamicRange) {
        self.init()
        record.values[TraitID.dynamicRange] = .integer(imageDynamicRange.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithTypesettingLanguage`.
    convenience init(__typesettingLanguage language: String) {
        self.init()
        record.values[TraitID.language] = .object(language)
    }

    /// The Swift initializer for the class method `+traitCollectionWithSceneCaptureState`.
    public convenience init(sceneCaptureState: UISceneCaptureState) {
        self.init()
        record.values[TraitID.capture] = .integer(sceneCaptureState.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithListEnvironment`.
    public convenience init(listEnvironment: UIListEnvironment) {
        self.init()
        record.values[TraitID.listEnvironment] = .integer(listEnvironment.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithHDRHeadroomUsageLimit`.
    public convenience init(hdrHeadroomUsageLimit: UIHDRHeadroomUsageLimit) {
        self.init()
        record.values[TraitID.headroom] = .integer(hdrHeadroomUsageLimit.rawValue)
    }

    /// The Swift initializer for the class method `+traitCollectionWithResolvesNaturalAlignmentWithBaseWritingDirection`.
    convenience init(__resolvesNaturalAlignmentWithBaseWritingDirection value: Bool) {
        self.init()
        record.values[TraitID.naturalAlignment] = .object(NSNumber(value: value))
    }

    /// The Swift initializer for the class method `+traitCollectionWithSystemPrefersReducedResourceUsage`.
    public convenience init(__systemPrefersReducedResourceUsage value: Bool) {
        self.init()
        record.values[TraitID.reducedResources] = .integer(value ? 1 : 0)
    }

    /// The Swift initializer for the class method `+traitCollectionWithTraits`.
    convenience init(__mutations mutations: (any __UIMutableTraits) -> Void) {
        self.init()
        let editor = TraitEditor(TraitValues())
        mutations(editor)
        record.values = editor.values
    }

    /// The Swift initializer for the class method `+traitCollectionWithCGFloatValue`.
    convenience init(__cgFloatValue value: CGFloat, forTrait trait: any __UICGFloatTraitDefinition.Type) {
        self.init()
        record.values[TraitClasses.note(trait)] = .float(Double(value))
    }

    /// The Swift initializer for the class method `+traitCollectionWithNSIntegerValue`.
    convenience init(__nsIntegerValue value: Int, forTrait trait: any __UINSIntegerTraitDefinition.Type) {
        self.init()
        record.values[TraitClasses.note(trait)] = .integer(value)
    }

    /// The Swift initializer for the class method `+traitCollectionWithObject`.
    convenience init(__object object: (any NSObjectProtocol)?, forTrait trait: any __UIObjectTraitDefinition.Type) {
        self.init()
        record.values[TraitClasses.note(trait)] = .object(object as? NSObject)
    }
}
