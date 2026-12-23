#if os(macOS)
import Foundation
import AppKitPrivate

// The font manager. Its families, and its rules for moving between their
// faces, are FontFamilies'; fonts come from NSFont by name. The behaviour was
// read from the system's NSFontManager (macOS 27.0.1) and is pinned by
// FontManagerTests.

nonisolated(unsafe) private var sharedManager: NSFontManager?
nonisolated(unsafe) private var managerFactory: AnyClass?
nonisolated(unsafe) private var panelFactory: AnyClass?

/// The collections every user has.
/// QUIRK: these ten names come first in collectionNames; observed on macOS 27.0.1, pinned by FontManagerTests.
private let standardCollections = ["com.apple.AllFonts", "com.apple.UserFonts", "com.apple.Favorites", "com.apple.Recents",
                                   "Fixed Width", "Fun", "Modern", "PDF", "Traditional", "Web"]

@objc @implementation
extension NSFontManager {
    private var selected: NSFont?
    private var multipleFlag = false
    private var menu: NSMenu?
    private var enabledFlag = true
    private var actionSelector: Selector = NSSelectorFromString("changeFont:")
    private weak var targetObject: AnyObject?
    private var fontAction = NSFontAction.noFontChangeAction
    private var actionTraits: UInt = 0
    private var selectedAttributesValue: [String: Any] = [:]
    @nonobjc private var collections: [(name: String, descriptors: [NSFontDescriptor])] = []

    /// Takes the class only if it is a font manager class.
    @objc(setFontManagerFactory:) class func setFontManagerFactory(_ factoryId: AnyClass?) {
        guard let factoryId else { managerFactory = nil; return }
        if factoryId is NSFontManager.Type { managerFactory = factoryId }
    }

    /// Keeps the class.
    @objc(setFontPanelFactory:) class func setFontPanelFactory(_ factoryId: AnyClass?) { panelFactory = factoryId }

    /// The one manager, made from the factory class the first time.
    @objc(sharedFontManager) class var shared: NSFontManager {
        if let sharedManager { return sharedManager }
        let kind: NSObject.Type = (managerFactory as? NSFontManager.Type) ?? NSFontManager.self
        let made = kind.init() as! NSFontManager
        sharedManager = made
        return made
    }

    // MARK: The selection

    @objc(multiple) var isMultiple: Bool { @objc(isMultiple) get { multipleFlag } }
    @objc var selectedFont: NSFont? { selected }

    @objc(setSelectedFont:isMultiple:) func setSelectedFont(_ fontObj: NSFont, isMultiple flag: Bool) {
        selected = fontObj
        multipleFlag = flag
    }

    @objc(setFontMenu:) func setFontMenu(_ newMenu: NSMenu) { menu = newMenu }
    @objc(fontMenu:) func fontMenu(_ create: Bool) -> NSMenu? { menu }

    /// Nil: there is no font panel here.
    /// QUIRK: before a panel is made the manager gives nil when not asked to make one; observed on macOS 27.0.1, pinned by FontManagerTests.
    @objc(fontPanel:) func fontPanel(_ create: Bool) -> NSFontPanel? { nil }

    // MARK: Families

    /// Picks the face of the family by traits and weight.
    @objc(fontWithFamily:traits:weight:size:) func font(withFamily family: String, traits: NSFontTraitMask, weight: Int, size: CGFloat) -> NSFont? {
        guard let name = FontFamilies.choose(family: family, traits: UInt(traits.rawValue), weight: weight) else { return nil }
        return NSFont.font(withName: name, size: size)
    }

    /// The member's traits; Core Text's for a font the families do not hold.
    @objc(traitsOfFont:) func traits(of fontObj: NSFont) -> NSFontTraitMask {
        NSFontTraitMask(rawValue: FontFamilies.member(named: fontObj.fontName)?.traits ?? CoreTextBridge.traits(of: fontObj))
    }

    /// The member's weight; for a font the families do not hold, the one its Core Text weight stands for.
    @objc(weightOfFont:) func weight(of fontObj: NSFont) -> Int {
        FontFamilies.member(named: fontObj.fontName)?.weight ?? CoreTextBridge.weight(of: fontObj)
    }

    @objc(fontNamed:hasTraits:) func fontNamed(_ fName: String, hasTraits someTraits: NSFontTraitMask) -> Bool {
        guard let member = FontFamilies.member(named: fName) else { return false }
        return member.traits & UInt(someTraits.rawValue) == UInt(someTraits.rawValue)
    }

    @objc var availableFonts: [String] { FontFamilies.all.flatMap { $0.members.map(\.name) } }
    @objc var availableFontFamilies: [String] { FontFamilies.all.map(\.name) }

    /// Each member as [name, style, weight, traits].
    @objc(availableMembersOfFontFamily:) func availableMembers(ofFontFamily fam: String) -> [[Any]]? {
        guard let family = FontFamilies.family(named: fam) else { return nil }
        return family.members.map { [$0.name, $0.style, NSNumber(value: $0.weight), NSNumber(value: $0.traits)] }
    }

    @objc(availableFontNamesWithTraits:) func availableFontNames(withTraits someTraits: NSFontTraitMask) -> [String]? {
        availableFonts.filter { fontNamed($0, hasTraits: someTraits) }
    }

    /// The members of the descriptor's family, or the font it names.
    @objc(availableFontNamesMatchingFontDescriptor:) func availableFontNames(matching descriptor: NSFontDescriptor) -> [Any]? {
        let attributes = descriptor.fontAttributes
        if let family = attributes[NSFontDescriptor.AttributeName("NSFontFamilyAttribute")] as? String {
            return FontFamilies.family(named: family)?.members.map(\.name)
        }
        if let name = attributes[NSFontDescriptor.AttributeName("NSFontNameAttribute")] as? String {
            return FontFamilies.member(named: name).map { [$0.name] }
        }
        return availableFonts
    }

    /// The face, or the family when there is no face.
    /// QUIRK: the face alone comes back ("Bold" for Helvetica Bold); observed on macOS 27.0.1, pinned by FontManagerTests.
    @objc(localizedNameForFamily:face:) func localizedName(forFamily family: String, face faceKey: String?) -> String {
        faceKey ?? family
    }

    // MARK: Converting

    /// Applies the action under way.
    /// QUIRK: size up and down change the size by one point; observed on macOS 27.0.1 through modifyFont:, pinned by FontManagerTests.
    @objc(convertFont:) func convert(_ fontObj: NSFont) -> NSFont {
        switch fontAction {
        case .addTraitFontAction: return convert(fontObj, toHaveTrait: NSFontTraitMask(rawValue: actionTraits))
        case .removeTraitFontAction: return convert(fontObj, toNotHaveTrait: NSFontTraitMask(rawValue: actionTraits))
        case .sizeUpFontAction: return fontObj.withSize(fontObj.pointSize + 1)
        case .sizeDownFontAction: return fontObj.withSize(max(fontObj.pointSize - 1, 1))
        case .heavierFontAction: return convertWeight(true, of: fontObj)
        case .lighterFontAction: return convertWeight(false, of: fontObj)
        default: return fontObj
        }
    }

    @objc(convertFont:toSize:) func convert(_ fontObj: NSFont, toSize size: CGFloat) -> NSFont { fontObj.withSize(size) }

    @objc(convertFont:toFace:) func convert(_ fontObj: NSFont, toFace typeface: String) -> NSFont? {
        NSFont.font(withName: typeface, size: fontObj.pointSize) ?? fontObj
    }

    /// The face of the family with the font's bold, italic and weight.
    @objc(convertFont:toFamily:) func convert(_ fontObj: NSFont, toFamily family: String) -> NSFont {
        let traits = UInt(traits(of: fontObj).rawValue) & (FontFamilies.bold | FontFamilies.italic)
        guard let name = FontFamilies.choose(family: family, traits: traits, weight: weight(of: fontObj)),
              let font = NSFont.font(withName: name, size: fontObj.pointSize) else { return fontObj }
        return font
    }

    @objc(convertFont:toHaveTrait:) func convert(_ fontObj: NSFont, toHaveTrait trait: NSFontTraitMask) -> NSFont {
        if FontFamilies.member(named: fontObj.fontName) == nil { return CoreTextBridge.font(fontObj, setting: UInt(trait.rawValue), to: true) }
        return NSFont.font(withName: FontFamilies.adding(UInt(trait.rawValue), to: fontObj.fontName), size: fontObj.pointSize) ?? fontObj
    }

    @objc(convertFont:toNotHaveTrait:) func convert(_ fontObj: NSFont, toNotHaveTrait trait: NSFontTraitMask) -> NSFont {
        if FontFamilies.member(named: fontObj.fontName) == nil { return CoreTextBridge.font(fontObj, setting: UInt(trait.rawValue), to: false) }
        return NSFont.font(withName: FontFamilies.removing(UInt(trait.rawValue), from: fontObj.fontName), size: fontObj.pointSize) ?? fontObj
    }

    @objc(convertWeight:ofFont:) func convertWeight(_ upFlag: Bool, of fontObj: NSFont) -> NSFont {
        NSFont.font(withName: FontFamilies.stepping(fontObj.fontName, heavier: upFlag), size: fontObj.pointSize) ?? fontObj
    }

    @objc(convertFontTraits:) func convertFontTraits(_ traits: NSFontTraitMask) -> NSFontTraitMask { traits }

    // MARK: The action

    @objc(enabled) var isEnabled: Bool { @objc(isEnabled) get { enabledFlag } set { enabledFlag = newValue } }
    @objc var action: Selector { get { actionSelector } set { actionSelector = newValue } }
    @objc weak var target: AnyObject? { get { targetObject } set { targetObject = newValue } }
    /// The delegate; not retained.
    @objc unowned(unsafe) var delegate: AnyObject?
    @objc var currentFontAction: NSFontAction { fontAction }

    /// Sends the action, then ends the change under way.
    /// QUIRK: the action under way reads as no change once sending is over, and sending works while the manager is disabled; observed on macOS 27.0.1, pinned by FontManagerTests.
    @objc func sendAction() -> Bool {
        defer { fontAction = .noFontChangeAction; actionTraits = 0 }
        if let target = targetObject {
            guard target.responds(to: actionSelector) else { return false }
            _ = target.perform(actionSelector, with: self)
            return true
        }
        return NSApplication.shared.sendAction(actionSelector, to: nil, from: self)
    }

    @nonobjc private final func send(_ action: NSFontAction, traits: UInt = 0) {
        fontAction = action
        actionTraits = traits
        _ = sendAction()
    }

    @nonobjc private final func tag(of sender: Any?) -> Int {
        (sender as? NSMenuItem)?.tag ?? ((sender as? NSObject)?.value(forKey: "tag") as? Int) ?? 0
    }

    @objc(addFontTrait:) func addFontTrait(_ sender: Any?) { send(.addTraitFontAction, traits: UInt(max(tag(of: sender), 0))) }
    @objc(removeFontTrait:) func removeFontTrait(_ sender: Any?) { send(.removeTraitFontAction, traits: UInt(max(tag(of: sender), 0))) }

    /// The tag is the action: 3 size up, 4 size down, 5 heavier, 6 lighter.
    @objc(modifyFont:) func modifyFont(_ sender: Any?) {
        send(NSFontAction(rawValue: UInt(max(tag(of: sender), 0))) ?? .noFontChangeAction)
    }

    @objc(modifyFontViaPanel:) func modifyFontViaPanel(_ sender: Any?) { send(.viaPanelFontAction) }
    @objc(orderFrontFontPanel:) func orderFrontFontPanel(_ sender: Any?) {}
    @objc(orderFrontStylesPanel:) func orderFrontStylesPanel(_ sender: Any?) {}

    // MARK: Attributes and collections

    @objc(setSelectedAttributes:isMultiple:) func setSelectedAttributes(_ attributes: [String: Any], isMultiple flag: Bool) {
        selectedAttributesValue = attributes
        multipleFlag = flag
    }

    @objc(convertAttributes:) func convertAttributes(_ attributes: [String: Any]) -> [String: Any] { attributes }

    @objc var collectionNames: [Any] { standardCollections + collections.map(\.name) }

    @objc(fontDescriptorsInCollection:) func fontDescriptors(inCollection collectionNames: String) -> [Any]? {
        guard let found = collections.first(where: { $0.name == collectionNames }), !found.descriptors.isEmpty else { return nil }
        return found.descriptors
    }

    @objc(addCollection:options:) func addCollection(_ collectionName: String, options collectionOptions: NSFontCollectionOptions) -> Bool {
        if !collections.contains(where: { $0.name == collectionName }) { collections.append((collectionName, [])) }
        return true
    }

    @objc(removeCollection:) func removeCollection(_ collectionName: String) -> Bool {
        guard let index = collections.firstIndex(where: { $0.name == collectionName }) else { return false }
        collections.remove(at: index)
        return true
    }

    @objc(addFontDescriptors:toCollection:) func addFontDescriptors(_ descriptors: [Any], toCollection collectionName: String) {
        guard let index = collections.firstIndex(where: { $0.name == collectionName }) else { return }
        collections[index].descriptors += descriptors.compactMap { $0 as? NSFontDescriptor }
    }

    @objc(removeFontDescriptor:fromCollection:) func remove(_ descriptor: NSFontDescriptor, fromCollection collection: String) {
        guard let index = collections.firstIndex(where: { $0.name == collection }) else { return }
        collections[index].descriptors.removeAll { $0.isEqual(descriptor) }
    }
}
#endif
