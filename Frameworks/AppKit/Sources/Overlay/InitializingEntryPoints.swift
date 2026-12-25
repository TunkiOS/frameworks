// The Swift initializers that AppKit's Swift module exports with both entry points: the
// allocating one, which a program calls to make an object, and the initializing one, which
// takes an object that was allocated and not yet initialized and initializes it. Swift emits
// only the allocating entry point for a convenience initializer, so each initializing one is
// written here, under its mangled name, as a consuming method: its arguments come first and
// the object last, in the self register, and it returns the initialized object, which may be
// another one, as the result of an Objective-C initializer may be.
import DeveloperToolsSupport
import Foundation
import ObjectiveC

/// Sends an initializer message to an object that was allocated and not initialized.
///
/// The initializer takes the object over and returns the initialized one, which is returned
/// here; `send` calls the method's implementation with the object as its receiver.
@inline(__always)
func initializeAllocated<Object: AnyObject>(_ object: __owned Object, _ selector: Selector,
                                           _ send: (IMP, Unmanaged<AnyObject>, Selector) -> Unmanaged<AnyObject>) -> Object {
    let implementation = class_getMethodImplementation(object_getClass(object), selector)!
    // The initializer consumes the reference passed here; the caller's own goes when this returns.
    let initialized = send(implementation, Unmanaged.passRetained(object), selector).takeRetainedValue()
    return unsafeDowncast(initialized, to: Object.self)
}

/// Initializes an allocated object with `initCompatReplacedBy:`, which lets it go and returns `replacement`.
@inline(__always)
func initializeAllocated<Object: AnyObject>(_ object: __owned Object, replacedBy replacement: Object) -> Object {
    typealias Initializer = @convention(c) (Unmanaged<AnyObject>, Selector, AnyObject) -> Unmanaged<AnyObject>
    return initializeAllocated(object, #selector(NSObject.init(_compatReplacedBy:))) { implementation, receiver, selector in
        unsafeBitCast(implementation, to: Initializer.self)(receiver, selector, replacement)
    }
}

/// The name and bundle of an asset catalog resource, read from its public reflection.
///
/// `ColorResource` and `ImageResource` have no public accessors for the name and bundle they
/// are made with; `Mirror` shows them as the stored `name` and `bundle` of a value inside.
func resourceLocation(of resource: Any) -> (name: String, bundle: Bundle)? {
    var pending = [Mirror(reflecting: resource)]
    while let mirror = pending.popLast() {
        var name: String?
        var bundle: Bundle?
        for child in mirror.children {
            switch child.label {
            case "name": name = child.value as? String
            case "bundle": bundle = child.value as? Bundle
            default: break
            }
            pending.append(Mirror(reflecting: child.value))
        }
        if let name, let bundle { return (name, bundle) }
    }
    return nil
}

/// The image an image resource names.
/// QUIRK: the program stops when the bundle has no image of that name; observed on macOS
/// 27.0.1 by calling NSImage(resource:) with a name the bundle lacks, pinned by OverlayInitializerTests.
func resolvedImage(_ resource: ImageResource) -> NSImage {
    guard let location = resourceLocation(of: resource) else { fatalError("Unreadable image resource \(resource)") }
    guard let image = location.bundle.image(forResource: NSImage.Name(location.name)) else {
        fatalError("No image named '\(location.name)' found in bundle \(location.bundle)")
    }
    return image
}

/// The color a color resource names.
/// QUIRK: the program stops when the bundle has no color of that name; observed on macOS
/// 27.0.1 by calling NSColor(resource:) with a name the bundle lacks, pinned by OverlayInitializerTests.
func resolvedColor(_ resource: ColorResource) -> NSColor {
    guard let location = resourceLocation(of: resource) else { fatalError("Unreadable color resource \(resource)") }
    guard let color = NSColor(named: location.name, bundle: location.bundle) else {
        fatalError("No color named '\(location.name)' found in bundle \(location.bundle)")
    }
    return color
}

/// The image of an image literal: the shared image of that name.
/// QUIRK: the literal gives the very object NSImage(named:) gives, and the program stops when
/// there is none; observed on macOS 27.0.1, pinned by OverlayInitializerTests.
func literalImage(_ name: String) -> NSImage {
    guard let image = NSImage.imageNamed(NSImage.Name(name)) else { fatalError("No image named '\(name)'") }
    return image
}

/// What a menu item badge is archived as with Codable.
/// QUIRK: the keys itemCount, usesPreferredLocalization, type and an optional stringValue, read
/// in that order, and a type other than the four badge types stops the program; observed on
/// macOS 27.0.1 by decoding JSON with the system's NSMenuItemBadge, pinned by OverlayInitializerTests.
struct MenuItemBadgeArchive: Decodable {
    var itemCount: Int
    var usesPreferredLocalization: Bool
    var type: NSMenuItemBadge.BadgeType
    var stringValue: String?

    private enum CodingKeys: String, CodingKey {
        case itemCount, usesPreferredLocalization, type, stringValue
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        itemCount = try container.decode(Int.self, forKey: .itemCount)
        usesPreferredLocalization = try container.decode(Bool.self, forKey: .usesPreferredLocalization)
        let raw = try container.decode(Int.self, forKey: .type)
        guard (0...3).contains(raw), let kind = NSMenuItemBadge.BadgeType(rawValue: raw) else {
            fatalError("Unexpected menu item badge type.")
        }
        type = kind
        stringValue = try container.decodeIfPresent(String.self, forKey: .stringValue)
    }

    /// Whether the badge shows its own text rather than a count.
    var isText: Bool { type.rawValue == 0 && stringValue != nil }
}

/// A badge of the count and type, made by the factory for the type.
@available(macOS 14.0, *)
func countedBadge(_ count: Int, _ type: NSMenuItemBadge.BadgeType) -> NSMenuItemBadge {
    switch type {
    case .updates: return .updates(count: count)
    case .newItems: return .newItems(count: count)
    case .alerts: return .alerts(count: count)
    default: return NSMenuItemBadge(count: count)
    }
}

extension NSImage {
    @usableFromInline @_silgen_name("$sSo7NSImageC6AppKitE8resourceAB21DeveloperToolsSupport13ImageResourceV_tcfc")
    __consuming func _initializing(resource: __owned ImageResource) -> NSImage {
        initializeAllocated(self, replacedBy: resolvedImage(resource))
    }

    @usableFromInline @_silgen_name("$sSo7NSImageC6AppKitE24imageLiteralResourceNameABSS_tcfc")
    __consuming func _initializing(imageLiteralResourceName name: __owned String) -> NSImage {
        initializeAllocated(self, replacedBy: literalImage(name))
    }
}

extension NSColor {
    @usableFromInline @_silgen_name("$sSo7NSColorC6AppKitE8resourceAB21DeveloperToolsSupport13ColorResourceV_tcfc")
    __consuming func _initializing(resource: __owned ColorResource) -> NSColor {
        initializeAllocated(self, replacedBy: resolvedColor(resource))
    }
}

/// What `-[NSAdaptiveImageGlyph initWithImageContent:]` is called as here: the SDK's header says it gives an
/// object, and it gives nil for content that makes no glyph, which Swift cannot ask of an imported initializer.
private typealias GlyphInitializer = @convention(c) (Unmanaged<AnyObject>, Selector, NSData) -> Unmanaged<AnyObject>?

/// A glyph of image content, or nil when the content makes none.
@available(macOS 15.0, *)
func adaptiveImageGlyph(of content: Data) -> NSAdaptiveImageGlyph? {
    let selector = #selector(NSAdaptiveImageGlyph.init(imageContent:))
    guard let allocated = NSAdaptiveImageGlyph.perform(NSSelectorFromString("alloc")),
          let implementation = class_getMethodImplementation(NSAdaptiveImageGlyph.self, selector) else { return nil }
    // The initializer takes over the reference `alloc` gave and gives back one of its own, or nil.
    return unsafeBitCast(implementation, to: GlyphInitializer.self)(allocated, selector, content as NSData)?.takeRetainedValue() as? NSAdaptiveImageGlyph
}

/// What the program stops with when a glyph is asked of content that makes none.
let noAdaptiveImageGlyphMessage = "the image content makes no adaptive image glyph"

@available(macOS 15.0, *)
extension NSAdaptiveImageGlyph {
    /// Stops the program for content that makes no glyph, as `NSAdaptiveImageGlyph(_:)` does.
    @usableFromInline @_silgen_name("$sSo20NSAdaptiveImageGlyphC6AppKitEyAB10Foundation16AttributedStringV8CoreTextE08AdaptivebC0Vcfc")
    __consuming func _initializing(_ glyph: __owned AttributedString.AdaptiveImageGlyph) -> NSAdaptiveImageGlyph {
        let selector = #selector(NSAdaptiveImageGlyph.init(imageContent:))
        let implementation = class_getMethodImplementation(object_getClass(self), selector)!
        // The initializer consumes the reference passed here; the caller's own goes when this returns.
        guard let made = unsafeBitCast(implementation, to: GlyphInitializer.self)(Unmanaged.passRetained(self), selector, glyph.imageContent as NSData) else {
            preconditionFailure(noAdaptiveImageGlyphMessage)
        }
        return unsafeDowncast(made.takeRetainedValue(), to: NSAdaptiveImageGlyph.self)
    }
}

@available(macOS 14.0, *)
extension NSMenuItemBadge {
    /// Initializes an allocated badge with what was decoded.
    @nonobjc final func initializeAllocated(with archive: MenuItemBadgeArchive) -> NSMenuItemBadge {
        if archive.isText, let text = archive.stringValue {
            typealias Initializer = @convention(c) (Unmanaged<AnyObject>, Selector, NSString) -> Unmanaged<AnyObject>
            return AppKit.initializeAllocated(self, #selector(NSMenuItemBadge.init(string:))) { implementation, receiver, selector in
                unsafeBitCast(implementation, to: Initializer.self)(receiver, selector, text as NSString)
            }
        }
        typealias Initializer = @convention(c) (Unmanaged<AnyObject>, Selector, Int, Int) -> Unmanaged<AnyObject>
        return AppKit.initializeAllocated(self, NSSelectorFromString("initWithCount:type:")) { implementation, receiver, selector in
            unsafeBitCast(implementation, to: Initializer.self)(receiver, selector, archive.itemCount, archive.type.rawValue)
        }
    }

    @usableFromInline @_silgen_name("$sSo15NSMenuItemBadgeC6AppKitE4fromABs7Decoder_p_tKcfc")
    __consuming func _initializing(from decoder: __owned any Decoder) throws -> NSMenuItemBadge {
        let archive: MenuItemBadgeArchive
        do {
            archive = try MenuItemBadgeArchive(from: decoder)
        } catch {
            // The object was never initialized: initialize it before it goes, as a whole object.
            _ = initializeAllocated(with: MenuItemBadgeArchive.empty)
            throw error
        }
        return initializeAllocated(with: archive)
    }
}

extension MenuItemBadgeArchive {
    /// A badge with no count, to initialize an object that is given up.
    static var empty: MenuItemBadgeArchive {
        MenuItemBadgeArchive(itemCount: 0, usesPreferredLocalization: false, type: NSMenuItemBadge.BadgeType(rawValue: 0)!, stringValue: nil)
    }

    init(itemCount: Int, usesPreferredLocalization: Bool, type: NSMenuItemBadge.BadgeType, stringValue: String?) {
        self.itemCount = itemCount
        self.usesPreferredLocalization = usesPreferredLocalization
        self.type = type
        self.stringValue = stringValue
    }
}

extension NSPopUpButton {
    /// Initializes an allocated button with initWithFrame:pullsDown: and an empty frame.
    @nonobjc final func initializeAllocated(pullsDown: Bool) -> NSPopUpButton {
        typealias Initializer = @convention(c) (Unmanaged<AnyObject>, Selector, NSRect, ObjCBool) -> Unmanaged<AnyObject>
        return AppKit.initializeAllocated(self, #selector(NSPopUpButton.init(frame:pullsDown:))) { implementation, receiver, selector in
            unsafeBitCast(implementation, to: Initializer.self)(receiver, selector, .zero, ObjCBool(pullsDown))
        }
    }

    @usableFromInline @_silgen_name("$sSo13NSPopUpButtonC6AppKitE5title5image12pullDownMenuABSS_So7NSImageCSgSo6NSMenuCtcfc")
    __consuming func _initializing(title: __owned String, image: __owned NSImage?, pullDownMenu: __owned NSMenu) -> NSPopUpButton {
        let button = initializeAllocated(pullsDown: true)
        button._configurePullDown(title: title, image: image, pullDownMenu: pullDownMenu)
        return button
    }

    @usableFromInline @_silgen_name("$sSo13NSPopUpButtonC6AppKitE5image12pullDownMenuABSo7NSImageC_So6NSMenuCtcfc")
    __consuming func _initializing(image: __owned NSImage, pullDownMenu: __owned NSMenu) -> NSPopUpButton {
        let button = initializeAllocated(pullsDown: true)
        button._configurePullDown(title: nil, image: image, pullDownMenu: pullDownMenu)
        return button
    }

    @usableFromInline @_silgen_name("$sSo13NSPopUpButtonC6AppKitE03popB4Menu6target6actionABSo6NSMenuC_yXlSg10ObjectiveC8SelectorVSgtcfc")
    __consuming func _initializing(popUpMenu: __owned NSMenu, target: __owned AnyObject?, action: Selector?) -> NSPopUpButton {
        let button = initializeAllocated(pullsDown: false)
        button.menu = popUpMenu
        button.target = target
        button.action = action
        return button
    }
}
