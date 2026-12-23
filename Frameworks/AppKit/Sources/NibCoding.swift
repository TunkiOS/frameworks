#if os(macOS)
import AppKitPrivate
import Foundation

// The keys AppKit's classes are archived under in a nib, and what each
// one's -initWithCoder: makes of them. The initializers themselves are in
// each class's file and send these; the keys are read through NSCoder's
// keyed messages, so the same code reads a nib and a keyed archive.

/// A view's geometry and the window templates of a nib.
enum NibViews {
    /// The frame: "NSFrame", or "NSFrameSize" at the origin.
    static func frame(_ coder: NSCoder) -> NSRect {
        coder.containsValue(forKey: "NSFrame") ? coder.decodeRect(forKey: "NSFrame")
            : NSRect(origin: .zero, size: coder.decodeSize(forKey: "NSFrameSize"))
    }
}

extension NSView {
    /// What a view's archive holds besides its frame: "NSvFlags" (the
    /// autoresizing mask in the low six bits, autoresizing subviews in bit
    /// 8, hidden in the top bit), the subviews, and the layer and
    /// constraint flags. A custom view keeps whether it resizes its
    /// subviews as -initWithFrame: left it.
    func applyArchivedState(_ coder: NSCoder, keepingAutoresizesSubviews: Bool = false) {
        let flags = UInt32(truncatingIfNeeded: coder.decodeInteger(forKey: "NSvFlags"))
        autoresizingMask = NSView.AutoresizingMask(rawValue: UInt(flags & 0x3f))
        // QUIRK: an archive with no flags gives a view that does not resize its subviews; observed on macOS 27.0, pinned by NibStateTests.
        if !keepingAutoresizesSubviews { autoresizesSubviews = flags & 0x100 != 0 }
        isHidden = flags & 0x8000_0000 != 0
        if coder.decodeBool(forKey: "NSDoNotTranslateAutoresizingMask") { translatesAutoresizingMaskIntoConstraints = false }
        if coder.decodeBool(forKey: "NSViewWantsLayer") || coder.decodeBool(forKey: "NSViewIsLayerTreeHost") { wantsLayer = true }
        for case let view as NSView in coder.decodeObject(forKey: "NSSubviews") as? [Any] ?? [] { addSubview(view) }
        applyArchivedLayoutState(coder)
    }
}

extension NSControl {
    /// A control's archive: its cell ("NSCell", given the target and action
    /// it was archived with), whether it is enabled, and its tag (the
    /// cell's when the control has none of its own).
    func applyArchivedControlState(_ coder: NSCoder) {
        if let archived = coder.decodeObject(forKey: "NSCell") as? NSCell {
            let (cellTarget, cellAction) = (archived.target, archived.action)
            cell = archived
            target = (coder.decodeObject(forKey: "NSControlTarget") ?? coder.decodeObject(forKey: "NSTarget")) as AnyObject? ?? cellTarget
            action = ((coder.decodeObject(forKey: "NSControlAction") ?? coder.decodeObject(forKey: "NSAction")) as? String)
                .map { NSSelectorFromString($0) } ?? cellAction
        }
        // What a control keeps of its cell's settings, for one without a cell.
        if cell == nil {
            if let size = coder.archivedUnsigned("NSControlSize").flatMap(NSControl.ControlSize.init(rawValue:)) { controlSize = size }
            if let refuses = coder.archivedBool("NSControlRefusesFirstResponder") { refusesFirstResponder = refuses }
        }
        ignoresMultiClick = coder.decodeBool(forKey: "NSIgnoreMultiClick")
        allowsExpansionToolTips = coder.decodeBool(forKey: "NSControlAllowsExpansionToolTips")
        if coder.containsValue(forKey: "NSEnabled") { isEnabled = coder.decodeBool(forKey: "NSEnabled") }
        tag = coder.containsValue(forKey: "NSTag") ? coder.decodeInteger(forKey: "NSTag") : (cell?.tag ?? 0)
    }
}

/// The text alignment an archive's cell flags give: 0 left, 1 right,
/// 2 center, 3 justified, 4 natural.
private func archivedAlignment(_ value: UInt32) -> NSTextAlignment {
    switch value {
    case 1: .right
    case 2: .center
    case 3: .justified
    case 4: .natural
    default: .left
    }
}

/// The code an alignment is archived as in the cell flags.
private func archivedAlignmentCode(_ alignment: NSTextAlignment) -> UInt32 {
    switch alignment {
    case .right: 1
    case .center: 2
    case .justified: 3
    case .natural: 4
    default: 0
    }
}

/// The largest control size, which newer systems have.
private let extraLargeControlSize = NSControl.ControlSize(rawValue: 4)!

extension NSCell {
    /// A cell's archive: "NSCellFlags" and "NSCellFlags2" packed as below,
    /// the contents (a value or an image), the font ("NSSupport"), the
    /// formatter, tag, action, target and control view.
    func applyArchivedCellState(_ coder: NSCoder) {
        let hasFlags = coder.containsValue(forKey: "NSCellFlags")
        let flags = UInt32(truncatingIfNeeded: coder.decodeInteger(forKey: "NSCellFlags"))
        let flags2 = UInt32(truncatingIfNeeded: coder.decodeInteger(forKey: "NSCellFlags2"))
        let contents = coder.decodeObject(forKey: "NSContents")
        if let image = contents as? NSImage { self.image = image } else if let contents { objectValue = contents }
        if hasFlags {
            type = NSCell.CellType(rawValue: UInt(flags >> 26 & 3)) ?? .nullCellType
            isHighlighted = flags & 0x4000_0000 != 0
            isEnabled = flags & 0x2000_0000 == 0
            isEditable = flags & 0x1000_0000 != 0
            isBordered = flags & 0x80_0000 != 0
            isBezeled = flags & 0x40_0000 != 0
            isSelectable = flags & 0x20_0000 != 0 || isEditable
            isScrollable = flags & 0x10_0000 != 0
            isContinuous = flags & 0x8_0000 != 0
            wraps = flags & 0x40 == 0
        }
        if coder.containsValue(forKey: "NSCellFlags2") {
            sendsActionOnEndEditing = flags2 & 0x40_0000 != 0
            allowsMixedState = flags2 & 0x100_0000 != 0
            refusesFirstResponder = flags2 & 0x200_0000 != 0
            alignment = archivedAlignment(flags2 >> 26 & 7)
            lineBreakMode = NSLineBreakMode(rawValue: UInt(flags2 >> 9 & 7)) ?? .byWordWrapping
            controlSize = flags2 & 0x2_0000 != 0 ? .small : flags2 & 0x4_0000 != 0 ? .mini : .regular
            usesSingleLineMode = flags2 & 0x40 != 0
            truncatesLastVisibleLine = flags2 & 0x100 != 0
            allowsUndo = flags2 & 0x1000 == 0
            baseWritingDirection = flags2 & 0x2000 != 0 ? .leftToRight : flags2 & 0x4000 != 0 ? .rightToLeft : .natural
            userInterfaceLayoutDirection = flags2 & 0x80 != 0 ? .rightToLeft : .leftToRight
            focusRingType = flags2 & 0x8000 != 0 ? .none : flags2 & 0x1_0000 != 0 ? .exterior : .default
            controlTint = NSControlTint(rawValue: UInt(flags2 >> 19 & 7)) ?? .defaultControlTint
            allowsEditingTextAttributes = flags2 & 0x4000_0000 != 0
            importsGraphics = flags2 & 0x2000_0000 != 0
        }
        if coder.archivedInteger("NSControlSize2") == 3 {
            controlSize = coder.decodeBool(forKey: "NSControlSizeExtraLarge") ? extraLargeControlSize : .large
        }
        if let object = coder.decodeObject(forKey: "NSRepresentedObject") { representedObject = object }
        if let font = coder.decodeObject(forKey: "NSSupport") as? NSFont { self.font = font }
        if let formatter = coder.decodeObject(forKey: "NSFormatter") as? Formatter { self.formatter = formatter }
        tag = coder.decodeInteger(forKey: "NSTag")
        if let action = coder.decodeObject(forKey: "NSAction") as? String { self.action = NSSelectorFromString(action) }
        if let target = coder.decodeObject(forKey: "NSTarget") as AnyObject? { self.target = target }
        if let view = coder.decodeObject(forKey: "NSControlView") as? NSView { controlView = view }
        if hasFlags { applyArchivedState(flags) }
        if flags2 & 0x180_0000 == 0x180_0000 { state = .mixed }
    }

    /// Writes the cell under the keys `applyArchivedCellState(_:)` reads, its flags packed the same way.
    func encodeArchivedCellState(_ coder: NSCoder) {
        var flags = UInt32(type.rawValue & 3) << 26
        if state != .off { flags |= 0x8000_0000 }
        if !wraps || lineBreakMode.rawValue > 1 || isScrollable { flags |= 0x40 }
        if isHighlighted { flags |= 0x4000_0000 }
        if !isEnabled { flags |= 0x2000_0000 }
        if isEditable { flags |= 0x1000_0000 }
        if isBordered { flags |= 0x80_0000 }
        if isBezeled { flags |= 0x40_0000 }
        if isSelectable { flags |= 0x20_0000 }
        if isScrollable { flags |= 0x10_0000 }
        if isContinuous { flags |= 0x8_0000 }
        var flags2 = archivedAlignmentCode(alignment) << 26 | UInt32(lineBreakMode.rawValue & 7) << 9
        if sendsActionOnEndEditing { flags2 |= 0x40_0000 }
        if allowsMixedState { flags2 |= 0x100_0000 }
        if refusesFirstResponder { flags2 |= 0x200_0000 }
        if state == .mixed { flags2 |= 0x80_0000 }
        if usesSingleLineMode { flags2 |= 0x40 }
        if truncatesLastVisibleLine { flags2 |= 0x100 }
        if !allowsUndo { flags2 |= 0x1000 }
        if baseWritingDirection == .leftToRight { flags2 |= 0x2000 }
        if baseWritingDirection == .rightToLeft { flags2 |= 0x4000 }
        if userInterfaceLayoutDirection == .rightToLeft { flags2 |= 0x80 }
        if focusRingType == .none { flags2 |= 0x8000 }
        if focusRingType == .exterior { flags2 |= 0x1_0000 }
        flags2 |= UInt32(truncatingIfNeeded: controlTint.rawValue & 7) << 19
        if allowsEditingTextAttributes { flags2 |= 0x4000_0000 }
        if importsGraphics { flags2 |= 0x2000_0000 }
        switch controlSize {
        case .small: flags2 |= 0x2_0000
        case .mini: flags2 |= 0x4_0000
        case .large, extraLargeControlSize:
            coder.encode(3, forKey: "NSControlSize2")
            coder.encode(controlSize == extraLargeControlSize, forKey: "NSControlSizeExtraLarge")
        default: break
        }
        coder.encodePresent(representedObject, forKey: "NSRepresentedObject")
        coder.encode(Int(Int32(bitPattern: flags)), forKey: "NSCellFlags")
        coder.encode(Int(Int32(bitPattern: flags2)), forKey: "NSCellFlags2")
        // QUIRK: a button cell's contents are its title, whatever its state or type; observed on macOS 27.0.1 by archiving button cells, pinned by CellTests.
        if let button = self as? NSButtonCell { coder.encode(button.title, forKey: "NSContents") }
        else if type == .imageCellType, let image { coder.encode(image, forKey: "NSContents") }
        else if let value = objectValue { coder.encode(value, forKey: "NSContents") }
        if let font { coder.encode(font, forKey: "NSSupport") }
        if let formatter { coder.encode(formatter, forKey: "NSFormatter") }
        if tag != 0 { coder.encode(tag, forKey: "NSTag") }
        if let action { coder.encode(NSStringFromSelector(action), forKey: "NSAction") }
        if let target = target as AnyObject? { coder.encodeConditionalObject(target, forKey: "NSTarget") }
        if let controlView { coder.encodeConditionalObject(controlView, forKey: "NSControlView") }
    }

    /// The state the cell flags give, in the top bit.
    func applyArchivedState(_ flags: UInt32) {
        state = flags & 0x8000_0000 != 0 ? .on : .off
    }
}

extension NSButtonCell {
    /// A button cell's archive: the title (the cell's contents), the
    /// alternate title, the key equivalent, the button type
    /// ("NSAuxButtonType"), "NSButtonFlags" (bordered in bit 23,
    /// transparent in bit 15, and the image position in bits 19 to 22),
    /// "NSButtonFlags2" (the bezel style in bits 0 to 2 and 5, and the key
    /// equivalent's modifiers in bits 24 to 31), the bezel style itself in
    /// newer archives, and the images.
    func applyArchivedButtonState(_ coder: NSCoder) {
        if coder.containsValue(forKey: "NSAuxButtonType"),
           let type = NSButton.ButtonType(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "NSAuxButtonType"))) {
            setButtonType(type)
        }
        switch coder.decodeObject(forKey: "NSContents") {
        case let text as String: title = text
        case let text as NSAttributedString: title = text.string
        default: break
        }
        if let alternate = coder.decodeObject(forKey: "NSAlternateContents") as? String { alternateTitle = alternate }
        if let key = coder.decodeObject(forKey: "NSKeyEquivalent") as? String { keyEquivalent = key }
        let flags = UInt32(truncatingIfNeeded: coder.decodeInteger(forKey: "NSButtonFlags"))
        let flags2 = UInt32(truncatingIfNeeded: coder.decodeInteger(forKey: "NSButtonFlags2"))
        keyEquivalentModifierMask = coder.containsValue(forKey: "NSKeyEquivModMask")
            ? NSEvent.ModifierFlags(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "NSKeyEquivModMask")))
            : NSEvent.ModifierFlags(rawValue: UInt(flags2 >> 8 & 0x00ff_0000))
        if coder.containsValue(forKey: "NSButtonFlags") {
            isBordered = flags & 0x80_0000 != 0
            isTransparent = flags & 0x8000 != 0
            // The image position from imageDoesOverlap (bit 22), isHorizontal
            // (21), isBottomOrLeft (20) and isImageAndText (19).
            let overlaps = flags & 0x40_0000 != 0, horizontal = flags & 0x20_0000 != 0
            let bottomOrLeft = flags & 0x10_0000 != 0, imageAndText = flags & 0x8_0000 != 0
            if overlaps {
                imagePosition = imageAndText ? .imageOverlaps : .imageOnly
            } else if imageAndText {
                imagePosition = horizontal ? (bottomOrLeft ? .imageLeft : .imageRight) : (bottomOrLeft ? .imageBelow : .imageAbove)
            }
        }
        let bezel = coder.containsValue(forKey: "NSBezelStyle") ? UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "NSBezelStyle"))
            : UInt(flags2 & 0x7 | (flags2 & 0x20) >> 2)
        if let style = NSButton.BezelStyle(rawValue: bezel) { bezelStyle = style }
        if let image = coder.decodeObject(forKey: "NSNormalImage") as? NSImage { self.image = image }
        switch coder.decodeObject(forKey: "NSAlternateImage") {
        case let image as NSImage: alternateImage = image
        case let source as NSObject:
            // An NSButtonImageSource, which only has the name of the picture.
            if let kind = NSClassFromString("NSButtonImageSource"), source.isKind(of: kind), let name = source.value(forKey: "name") as? String {
                applyImageSource(name)
            }
        default: break
        }
        if let color = coder.decodeObject(forKey: "NSBezelColor") as? NSColor { bezelColor = color }
        if coder.containsValue(forKey: "NSCellFlags") {
            applyArchivedState(UInt32(truncatingIfNeeded: coder.decodeInteger(forKey: "NSCellFlags")))
        }
    }

    /// Writes what a button cell adds to its cell's archive: the alternate
    /// title, under the key `applyArchivedButtonState(_:)` reads.
    /// QUIRK: the alternate title is written only when there is one; observed on macOS 27.0.1 by archiving button cells, pinned by CellTests.
    func encodeArchivedButtonState(_ coder: NSCoder) {
        if !alternateTitle.isEmpty { coder.encode(alternateTitle, forKey: "NSAlternateContents") }
    }
}

extension NSTextFieldCell {
    /// A text field cell's archive: its colors, whether it draws its
    /// background, the placeholder and the bezel style.
    func applyArchivedTextFieldState(_ coder: NSCoder) {
        if let color = coder.decodeObject(forKey: "NSTextColor") as? NSColor { textColor = color }
        if let color = coder.decodeObject(forKey: "NSBackgroundColor") as? NSColor { backgroundColor = color }
        drawsBackground = coder.decodeBool(forKey: "NSDrawsBackground")
        switch coder.decodeObject(forKey: "NSPlaceholderString") {
        case let text as String: placeholderString = text
        case let text as NSAttributedString: placeholderString = text.string
        default: break
        }
        if let style = NSTextField.BezelStyle(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "NSTextBezelStyle"))) {
            bezelStyle = style
        }
    }
}

/// Making the Objective-C classes that archives name (PrivateNibClasses.m) from the values being decoded.
enum NibTemplate {
    static func make(_ name: String, _ coder: NSCoder) -> NSObject? {
        guard let cls = NSClassFromString(name), let allocated = ObjCMessage.allocate(cls) else { return nil }
        return ObjCMessage.initialize(allocated, coder: coder) as? NSObject
    }
}

/// Windows from a nib's window templates.
enum NibWindows {
    /// A window from the template being decoded: its class ("NSWindowClass"),
    /// content rectangle, style and backing, then its title, content view
    /// and size limits. The window is known before its views are decoded,
    /// so that outlets inside can refer to it.
    static func window(from instantiation: NibInstantiation, at index: Int) -> AnyObject? {
        let coder = instantiation.decoder
        let className = coder.decodeObject(forKey: "NSWindowClass") as? String ?? "NSWindow"
        let cls: AnyClass = NibClasses.named(className).flatMap { $0 as? NSWindow.Type } ?? NSWindow.self
        guard let allocated = ObjCMessage.allocate(cls),
              let window = ObjCMessage.initialize(allocated, contentRect: coder.decodeRect(forKey: "NSWindowRect"),
                                                  style: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "NSWindowStyleMask")),
                                                  backing: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "NSWindowBacking"))) as? NSWindow
        else { return nil }
        instantiation.publish(window, at: index)
        if let template = NibTemplate.make("NSWindowTemplate", coder) {
            ObjCMessage.send(template, NSSelectorFromString("applyToWindow:"), object: window)
        }
        if let view = coder.decodeObject(forKey: "NSWindowView") as? NSView {
            if coder.decodeBool(forKey: NibArchive.legacyWindowViewKey) { view.autoresizesSubviews = true }
            window.contentView = view
        }
        // The toolbar has the key of a view's class.
        if let toolbar = coder.decodeObject(forKey: "NSViewClass") as? NSToolbar { window.toolbar = toolbar }
        // A nib's window stays when it is closed, as nib windows are kept.
        window.isReleasedWhenClosed = false
        return window
    }
}
#endif
