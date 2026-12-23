#if os(macOS)
import AppKitPrivate
import Foundation

// The behavior of the private classes written in Objective-C, which find
// these by their runtime names: Objective-C classes have the exported
// symbols, and the logic stays in Swift.

extension KeyBindings.Modifiers {
    /// The modifier keys of an event.
    init(_ flags: NSEvent.ModifierFlags) {
        self = []
        if flags.contains(.shift) { insert(.shift) }
        if flags.contains(.control) { insert(.control) }
        if flags.contains(.option) { insert(.option) }
        if flags.contains(.command) { insert(.command) }
    }
}

/// The table and state of an NSKeyBindingManager.
@objc(_AppKitKeyBindingSupport)
final class KeyBindingSupport: NSObject {
    private var interpreter: KeyBindingInterpreter

    /// The standard bindings, or those of a dictionary.
    @objc(initWithDictionary:) init(dictionary: [String: Any]?) {
        interpreter = dictionary.map { KeyBindingInterpreter(Self.bindings($0)) } ?? .standard
    }

    /// The standard bindings as a dictionary: a command, or a list where there are several.
    @objc class var standardDictionary: [String: Any] { KeyBindings.standard.mapValues { $0.count == 1 ? $0[0] as Any : $0 } }

    /// Reads a dictionary: a command, a list of commands, or a dictionary of the keys that may follow.
    private static func bindings(_ dictionary: [String: Any]) -> [KeyBindings.Key: KeyBinding] {
        var bindings: [KeyBindings.Key: KeyBinding] = [:]
        for (name, value) in dictionary {
            guard let key = KeyBindings.Key(name) else { continue }
            switch value {
            case let command as String: bindings[key] = .commands([command])
            case let commands as [String]: bindings[key] = .commands(commands)
            case let next as [String: Any]: bindings[key] = .following(self.bindings(next))
            default: break
            }
        }
        return bindings
    }

    /// Sends the client what a key gives: its commands, or its text when `asText`. Answers whether the key is bound.
    @objc(interpretEvent:forClient:asText:) func interpret(_ event: NSEvent, client: AnyObject, asText: Bool) -> Bool {
        guard event.type == .keyDown else { return false }
        let result = interpreter.interpret(characters: event.characters ?? "", plain: event.charactersIgnoringModifiers ?? "",
                                           modifiers: KeyBindings.Modifiers(event.modifierFlags))
        for output in result.outputs {
            switch output {
            case .command(let name) where result.isBound || asText:
                let message = NSSelectorFromString("doCommandBySelector:")
                if client.responds(to: message) { ObjCMessage.send(client, message, selector: NSSelectorFromString(name)) }
            case .text(let text) where asText:
                let message = NSSelectorFromString("insertText:")
                if client.responds(to: message) { ObjCMessage.send(client, message, object: text as NSString) }
            default: break
            }
        }
        return result.isBound
    }
}

extension NSColor {
    /// A color of components in a color space, for the Objective-C subclass.
    @objc(initCompatWithColorSpace:components:count:)
    convenience init(compatColorSpace space: NSColorSpace, components: UnsafePointer<CGFloat>, count: Int) {
        self.init(colorSpace: space, components: components, count: count)
    }
}

/// The measurements of an NSTableViewStyleData.
@objc(_AppKitTableStyleSupport)
final class TableStyleSupport: NSObject {
    /// The measurements by name.
    @objc(valuesForEffectiveStyle:newerLook:) class func values(_ style: Int, newerLook: Bool) -> [String: Double] {
        TableStyleMetrics(effectiveStyle: style, newerLook: newerLook).values
    }
    @objc(usesUniformInsets:) class func usesUniformInsets(_ style: Int) -> Bool { TableStyleMetrics(effectiveStyle: style).usesUniformInsets }
    @objc(tableViewStyleForEffectiveStyle:) class func tableViewStyle(_ style: Int) -> Int { TableStyleMetrics.tableViewStyle(effectiveStyle: style) }
    /// The style's name and that of the table view style it comes from.
    @objc(namesOfEffectiveStyle:) class func names(_ style: Int) -> [String] {
        let names = TableStyleMetrics.names(effectiveStyle: style)
        return [names.style, names.table]
    }
}

/// The shape and colors of an NSPopoverFrame.
@objc(_AppKitPopoverSupport)
final class PopoverSupport: NSObject {
    /// A window for a popover's content, which closes as the popover does.
    class func makeWindow(for popover: NSPopover) -> NSWindow {
        let window = (NSClassFromString("_NSPopoverWindow") as? NSWindow.Type).flatMap {
            ObjCMessage.allocate($0).flatMap { ObjCMessage.initialize($0, contentRect: .zero, style: 0, backing: NSWindow.BackingStoreType.buffered.rawValue) }
        } as? NSWindow ?? NSWindow(contentRect: .zero, styleMask: [], backing: .buffered, defer: false)
        window.setValue(popover, forKey: "_popover")
        return window
    }

    /// The view the content is on.
    class func makeFrame() -> NSView {
        (NSClassFromString("NSPopoverFrame") as? NSView.Type)?.init(frame: .zero) ?? NSView(frame: .zero)
    }

    /// Puts the arrow on the edge of a view made by `makeFrame`, its tip at the place along it.
    class func point(_ view: NSView?, edge: Int, tip: CGFloat) {
        view?.setValue(edge, forKey: "anchorEdge")
        view?.setValue(NSValue(point: NSPoint(x: tip, y: tip)), forKey: "anchorPoint")
    }

    /// Fills and outlines the popover in the view's bounds, inside the
    /// margin its arrow and shadow need, with the arrow on the edge at the
    /// place along it.
    @objc(drawInRect:edge:tip:dark:) class func draw(in bounds: NSRect, edge: UInt, tip: CGFloat, dark: Bool) {
        let path = outline(bounds, edge: edge, tip: tip)
        NSGraphicsContext.saveGraphicsState()
        let shadow = NSShadow()
        shadow.shadowColor = NSColor(white: 0, alpha: dark ? 0.5 : 0.3)
        shadow.shadowOffset = NSSize(width: 0, height: -2)
        shadow.shadowBlurRadius = 8
        shadow.set()
        NSColor.windowBackgroundColor.setFill()
        path.fill()
        NSGraphicsContext.restoreGraphicsState()
        NSColor(white: dark ? 1 : 0, alpha: dark ? 0.25 : 0.15).setStroke()
        path.stroke()
    }

    /// Round corners, counterclockwise from the bottom, with the arrow in its side.
    private class func outline(_ bounds: NSRect, edge: UInt, tip: CGFloat) -> NSBezierPath {
        let margin = CGFloat(PopoverPlacement.margin), radius: CGFloat = 10, half = margin
        let body = bounds.insetBy(dx: margin, dy: margin)
        let path = NSBezierPath()
        /// The arrow from where its tip is over the side: `along` is the way the outline goes, `out` the way the arrow points.
        func arrow(_ x: CGFloat, _ y: CGFloat, along: (x: CGFloat, y: CGFloat), out: (x: CGFloat, y: CGFloat)) {
            func place(_ a: CGFloat, _ o: CGFloat) -> NSPoint { NSPoint(x: x + along.x * a + out.x * o, y: y + along.y * a + out.y * o) }
            path.line(to: place(-half, 0))
            path.curve(to: place(0, margin - 1), controlPoint1: place(-half * 0.55, 0), controlPoint2: place(-half * 0.35, margin - 1))
            path.curve(to: place(half, 0), controlPoint1: place(half * 0.35, margin - 1), controlPoint2: place(half * 0.55, 0))
        }
        path.move(to: NSPoint(x: body.minX + radius, y: body.minY))
        if edge == 1 { arrow(tip, body.minY, along: (1, 0), out: (0, -1)) }
        path.appendArc(withCenter: NSPoint(x: body.maxX - radius, y: body.minY + radius), radius: radius, startAngle: 270, endAngle: 360)
        if edge == 2 { arrow(body.maxX, tip, along: (0, 1), out: (1, 0)) }
        path.appendArc(withCenter: NSPoint(x: body.maxX - radius, y: body.maxY - radius), radius: radius, startAngle: 0, endAngle: 90)
        if edge == 3 { arrow(tip, body.maxY, along: (-1, 0), out: (0, 1)) }
        path.appendArc(withCenter: NSPoint(x: body.minX + radius, y: body.maxY - radius), radius: radius, startAngle: 90, endAngle: 180)
        if edge == 0 { arrow(body.minX, tip, along: (0, -1), out: (-1, 0)) }
        path.appendArc(withCenter: NSPoint(x: body.minX + radius, y: body.minY + radius), radius: radius, startAngle: 180, endAngle: 270)
        path.close()
        return path
    }
}

/// The items of an NSToolbarView: where they are, how they are drawn and what a press does.
@objc(_AppKitToolbarSupport)
final class ToolbarSupport: NSObject {
    private var buttons: [(item: NSToolbarItem, frame: NSRect)] = []
    private var pressed: NSToolbarItem?

    /// The frame of an item's button, for the view's own use and its tests; empty for an item shown as a view.
    @objc(frameOfItem:) func frame(of item: NSToolbarItem) -> NSRect { buttons.first { $0.item === item }?.frame ?? .zero }

    /// The width a button needs: an image's square, or its label's.
    private func buttonWidth(_ item: NSToolbarItem) -> CGFloat {
        if item.image != nil { return item is NSMenuToolbarItem ? 44 : 32 }
        let text = item.title.isEmpty ? item.label : item.title
        return max(32, (text as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 11)]).width + 8)
    }

    /// Puts the toolbar's items along the view: views as subviews, the rest as buttons.
    @objc(arrangeToolbar:inView:) func arrange(_ toolbar: NSToolbar?, in view: NSView) {
        buttons = []
        let items = toolbar?.items.filter { !$0.isHidden } ?? []
        let shown = items.compactMap(\.view)
        for old in view.subviews where !shown.contains(where: { $0 === old }) { old.removeFromSuperview() }
        let centered = toolbar?.centeredItemIdentifiers ?? []
        let layout = ToolbarLayout(items: items.map { layoutItem($0, in: view) },
                                   centered: Set(items.indices.filter { centered.contains(items[$0].itemIdentifier) }))
        for (item, span) in zip(items, layout.spans(width: Double(view.bounds.width))) {
            guard let span, !Self.isSpace(item) else { continue }
            if let content = item.view {
                if content.superview !== view { view.addSubview(content) }
                let height = min(max(content.frame.height, 22), view.bounds.height - 8)
                content.frame = NSRect(x: CGFloat(span.x), y: ((view.bounds.height - height) / 2).rounded(), width: CGFloat(span.width), height: height)
            } else {
                buttons.append((item, NSRect(x: CGFloat(span.x), y: 5, width: CGFloat(span.width), height: view.bounds.height - 10)))
            }
        }
        view.needsDisplay = true
    }

    private static func isSpace(_ item: NSToolbarItem) -> Bool {
        item.itemIdentifier == .space || item.itemIdentifier == .flexibleSpace
    }

    private func layoutItem(_ item: NSToolbarItem, in view: NSView) -> ToolbarLayout.Item {
        if item.itemIdentifier == .flexibleSpace { return .flexibleSpace }
        if item.itemIdentifier == .space { return .space }
        if let separator = item as? NSTrackingSeparatorToolbarItem {
            let split = separator.splitView
            guard split.window != nil, split.arrangedSubviews.indices.contains(separator.dividerIndex) else { return .separator(at: nil) }
            let pane = split.arrangedSubviews[separator.dividerIndex]
            return .separator(at: Double(view.convert(split.convert(NSPoint(x: pane.frame.maxX, y: 0), to: nil), from: nil).x))
        }
        guard let content = item.view else {
            let width = Double(buttonWidth(item))
            return .fixed(width: width, minimum: width, maximum: width)
        }
        let minimum = Double(item.minSize.width), intrinsic = Double(content.intrinsicContentSize.width)
        let maximum = max(minimum, Double(item.maxSize.width))
        let width = min(max(minimum, intrinsic > 0 ? intrinsic : Double(content.frame.width), 20), max(maximum, 20))
        return .fixed(width: width, minimum: minimum, maximum: maximum)
    }

    /// Draws the strip, its lower line and the buttons.
    @objc(drawToolbar:inView:) func draw(_ toolbar: NSToolbar?, in view: NSView) {
        let bounds = view.bounds
        NSColor.windowBackgroundColor.setFill()
        bounds.fill()
        if view.window?.titlebarSeparatorStyle != NSTitlebarSeparatorStyle.none {
            NSColor.separatorColor.setFill()
            NSRect(x: 0, y: bounds.maxY - 1, width: bounds.width, height: 1).fill()
        }
        for (item, frame) in buttons {
            if item === pressed || (toolbar?.selectedItemIdentifier != nil && item.itemIdentifier == toolbar?.selectedItemIdentifier) {
                NSColor.labelColor.withAlphaComponent(0.12).setFill()
                NSBezierPath(roundedRect: frame, xRadius: 6, yRadius: 6).fill()
            }
            if let image = item.image {
                let scale = min(1, 20 / max(image.size.width, image.size.height, 1))
                let size = NSSize(width: image.size.width * scale, height: image.size.height * scale)
                image.draw(in: NSRect(x: frame.midX - size.width / 2, y: frame.midY - size.height / 2, width: size.width, height: size.height),
                           from: .zero, operation: .sourceOver, fraction: item.isEnabled ? 1 : 0.4, respectFlipped: true, hints: nil)
            } else {
                let text = (item.title.isEmpty ? item.label : item.title) as NSString
                let attributes: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11),
                                                                 .foregroundColor: item.isEnabled ? NSColor.labelColor : NSColor.disabledControlTextColor]
                let size = text.size(withAttributes: attributes)
                text.draw(at: NSPoint(x: frame.midX - size.width / 2, y: frame.midY - size.height / 2), withAttributes: attributes)
            }
        }
    }

    /// The button under the point is pressed; answers whether there is one that can be.
    @objc(pressAtPoint:inView:) func press(at point: NSPoint, in view: NSView) -> Bool {
        pressed = buttons.first { $0.frame.contains(point) && $0.item.isEnabled }?.item
        view.needsDisplay = true
        return pressed != nil
    }

    /// The button pressed is let go: over it still, its action is sent.
    @objc(releaseAtPoint:inView:toolbar:) func release(at point: NSPoint, in view: NSView, toolbar: NSToolbar?) {
        guard let item = pressed else { return }
        pressed = nil
        view.needsDisplay = true
        guard frame(of: item).contains(point) else { return }
        if let action = item.action { NSApplication.shared.sendAction(action, to: item.target, from: item) }
    }
}

/// The Core Data side of an object controller in its archive.
enum ManagedProxy {
    /// Takes the entity's name and the fetch predicate.
    static func apply(_ proxy: NSObject, to controller: NSObjectController) {
        for key in ["entityName", "fetchPredicate"] {
            if let value = proxy.value(forKey: key) { controller.setValue(value, forKey: key) }
        }
    }

    /// What is archived, or nil for a controller without an entity.
    static func make(for controller: NSObjectController) -> NSObject? {
        guard let name = controller.value(forKey: "entityName") as? String,
              let proxy = (NSClassFromString("_NSManagedProxy") as? NSObject.Type)?.init() else { return nil }
        proxy.setValue(name, forKey: "entityName")
        proxy.setValue(controller.value(forKey: "fetchPredicate"), forKey: "fetchPredicate")
        return proxy
    }
}

/// The toolbar's own items.
enum NibToolbar {
    /// A new space or flexible space of the identifier.
    static func space(_ identifier: String) -> NSToolbarItem? {
        guard identifier == "NSToolbarSpaceItem" || identifier == "NSToolbarFlexibleSpaceItem",
              let cls = NSClassFromString(identifier) as? NSToolbarItem.Type else { return nil }
        return cls.init(itemIdentifier: NSToolbarItem.Identifier(identifier))
    }
}
#endif
