#if os(macOS)
import AppKitPrivate
import Foundation

// What the archives of views hold besides a view's own state: the keys
// each class adds, read by its -initWithCoder: and written by its
// -encodeWithCoder:. The keys and the bits of the packed flags were
// observed on macOS 27.0 by archiving a view with one property changed at a
// time; NibStateTests loads a nib that sets them all.

extension NSCoder {
    /// The number of the key, or nil when the archive has none.
    func archivedNumber(_ key: String) -> Double? { containsValue(forKey: key) ? decodeDouble(forKey: key) : nil }
    /// The integer of the key, or nil when the archive has none.
    func archivedInteger(_ key: String) -> Int? { containsValue(forKey: key) ? decodeInteger(forKey: key) : nil }
    /// The integer of the key as unsigned, for the enumerations that are.
    func archivedUnsigned(_ key: String) -> UInt? { archivedInteger(key).map { UInt(bitPattern: $0) } }
    /// The flag of the key, or nil when the archive has none.
    func archivedBool(_ key: String) -> Bool? { containsValue(forKey: key) ? decodeBool(forKey: key) : nil }
    /// The size of the key, or nil when the archive has none.
    func archivedSize(_ key: String) -> NSSize? { containsValue(forKey: key) ? decodeSize(forKey: key) : nil }
    /// The key's packed bits; 0 when the archive has none.
    func archivedFlags(_ key: String) -> UInt32 { UInt32(truncatingIfNeeded: decodeInteger(forKey: key)) }
    /// Writes packed bits as a signed 32-bit number.
    func encodeFlags(_ flags: UInt32, forKey key: String) { encodeCInt(Int32(bitPattern: flags), forKey: key) }
    /// Writes an object that is there.
    func encodePresent(_ object: Any?, forKey key: String) { if let object { encode(object, forKey: key) } }
    /// Writes a reference to an object that something else archives.
    func encodeReference(_ object: AnyObject?, forKey key: String) { if let object { encodeConditionalObject(object, forKey: key) } }
}

/// Edge insets as archives write them: "{top, left, bottom, right}".
private func archivedInsets(_ coder: NSCoder, _ key: String) -> NSEdgeInsets? {
    guard let text = coder.decodeObject(forKey: key) as? String else { return nil }
    let parts = text.split { "{}, ".contains($0) }.compactMap { Double($0) }
    guard parts.count == 4 else { return nil }
    return NSEdgeInsets(top: parts[0], left: parts[1], bottom: parts[2], right: parts[3])
}

private func text(_ insets: NSEdgeInsets) -> String { "{\(Double(insets.top)), \(Double(insets.left)), \(Double(insets.bottom)), \(Double(insets.right))}" }

private func priorities(_ size: NSSize) -> (NSLayoutConstraint.Priority, NSLayoutConstraint.Priority) {
    (NSLayoutConstraint.Priority(Float(size.width)), NSLayoutConstraint.Priority(Float(size.height)))
}

// MARK: - Views and controls

extension NSView {
    /// What is archived for any view beyond its flags and subviews: the
    /// identifier, transparency, layout priorities, guides and constraints.
    /// The constraints refer to views below this one, so they come last.
    func applyArchivedLayoutState(_ coder: NSCoder) {
        if let name = coder.decodeObject(forKey: "NSReuseIdentifierKey") as? String { identifier = NSUserInterfaceItemIdentifier(name) }
        if let alpha = coder.archivedNumber("NSViewAlphaValue") { alphaValue = CGFloat(alpha) }
        if coder.archivedFlags("NSvFlags") & 0x1000 != 0 { focusRingType = .none }
        if let clips = coder.archivedBool("NSViewClipsToBoundsKeyName") { clipsToBounds = clips }
        if let appearance = coder.decodeObject(forKey: "NSAppearance") as? NSAppearance { self.appearance = appearance }
        if let direction = coder.archivedInteger("NSUserInterfaceLayoutDirection").flatMap(NSUserInterfaceLayoutDirection.init(rawValue:)) {
            userInterfaceLayoutDirection = direction
        }
        if let size = coder.archivedSize("NSHuggingPriority") {
            let (across, up) = priorities(size)
            setContentHuggingPriority(across, for: .horizontal)
            setContentHuggingPriority(up, for: .vertical)
        }
        if let size = coder.archivedSize("NSAntiCompressionPriority") {
            let (across, up) = priorities(size)
            setContentCompressionResistancePriority(across, for: .horizontal)
            setContentCompressionResistancePriority(up, for: .vertical)
        }
        for case let recognizer as NSGestureRecognizer in coder.decodeObject(forKey: "NSGestureRecognizers") as? [Any] ?? [] {
            addGestureRecognizer(recognizer)
        }
        for case let guide as NSLayoutGuide in coder.decodeObject(forKey: "NSViewLayoutGuides") as? [Any] ?? [] { addLayoutGuide(guide) }
        for case let constraint as NSLayoutConstraint in coder.decodeObject(forKey: "NSViewConstraints") as? [Any] ?? [] { addConstraint(constraint) }
    }

    /// Writes the view under the keys its initializer reads.
    /// QUIRK: only the constraints whose shouldBeArchived is set are written; observed on macOS 27.0, pinned by NibStateTests.
    @nonobjc final func writeViewState(_ coder: NSCoder) {
        var flags = UInt32(autoresizingMask.rawValue & 0x3f)
        if autoresizesSubviews { flags |= 0x100 }
        if focusRingType == .none { flags |= 0x1000 }
        if isHidden { flags |= 0x8000_0000 }
        coder.encodeFlags(flags, forKey: "NSvFlags")
        if frame.origin == .zero { coder.encode(frame.size, forKey: "NSFrameSize") } else { coder.encode(frame, forKey: "NSFrame") }
        if !subviews.isEmpty { coder.encode(subviews, forKey: "NSSubviews") }
        if !translatesAutoresizingMaskIntoConstraints { coder.encode(true, forKey: "NSDoNotTranslateAutoresizingMask") }
        if wantsLayer { coder.encode(true, forKey: "NSViewWantsLayer") }
        coder.encodePresent(identifier?.rawValue, forKey: "NSReuseIdentifierKey")
        if alphaValue != 1 { coder.encode(Double(alphaValue), forKey: "NSViewAlphaValue") }
        let hugging = NSSize(width: CGFloat(contentHuggingPriority(for: .horizontal).rawValue), height: CGFloat(contentHuggingPriority(for: .vertical).rawValue))
        if hugging != defaultPriorities.hugging { coder.encode(hugging, forKey: "NSHuggingPriority") }
        let compression = NSSize(width: CGFloat(contentCompressionResistancePriority(for: .horizontal).rawValue),
                                 height: CGFloat(contentCompressionResistancePriority(for: .vertical).rawValue))
        if compression != defaultPriorities.compression { coder.encode(compression, forKey: "NSAntiCompressionPriority") }
        if !layoutGuides.isEmpty { coder.encode(layoutGuides, forKey: "NSViewLayoutGuides") }
        let kept = constraints.filter(\.shouldBeArchived)
        if !kept.isEmpty { coder.encode(kept, forKey: "NSViewConstraints") }
        coder.encodeReference(superview, forKey: "NSSuperview")
        // QUIRK: every view's archive has the key of its nib's Touch Bar, with nothing under it for a view that has none, and says the view wants an OpenGL surface at the best resolution whatever wantsBestResolutionOpenGLSurface is; observed on macOS 27.0.1.
        coder.encode(nil as Any?, forKey: "NSNibTouchBar")
        coder.encode(true, forKey: "NSViewWantsBestResolutionOpenGLSurface")
    }
}

extension NSControl {
    /// Writes the control's cell, enabled state and tag.
    @nonobjc final func writeControlState(_ coder: NSCoder) {
        coder.encode(isEnabled, forKey: "NSEnabled")
        coder.encodePresent(cell, forKey: "NSCell")
        if tag != 0 { coder.encode(tag, forKey: "NSTag") }
        coder.encode(refusesFirstResponder, forKey: "NSControlRefusesFirstResponder")
        coder.encode(Int(controlSize.rawValue), forKey: "NSControlSize")
        coder.encode(cell?.usesSingleLineMode ?? false, forKey: "NSControlUsesSingleLineMode")
        coder.encode(cell?.isContinuous ?? false, forKey: "NSControlContinuous")
        coder.encode(cell?._compatActionMask ?? 0, forKey: "NSControlSendActionMask")
        coder.encode(cell?.alignment.rawValue ?? 0, forKey: "NSControlTextAlignment")
        coder.encode(Int(cell?.lineBreakMode.rawValue ?? 0), forKey: "NSControlLineBreakMode")
        coder.encode(cell?.baseWritingDirection.rawValue ?? 0, forKey: "NSControlWritingDirection")
        if ignoresMultiClick { coder.encode(true, forKey: "NSIgnoreMultiClick") }
        if allowsExpansionToolTips { coder.encode(true, forKey: "NSControlAllowsExpansionToolTips") }
        // QUIRK: a control's archive always says whether it follows the layout direction, false for one made in code; observed on macOS 27.0.1.
        coder.encode(false, forKey: "NSAllowsLogicalLayoutDirection")
    }
}

extension NSTextField {
    /// The width wrapped text prefers and the most lines shown.
    func applyArchivedTextFieldLayout(_ coder: NSCoder) {
        if let width = coder.archivedNumber("NSPreferredMaxLayoutWidth") { preferredMaxLayoutWidth = CGFloat(width) }
        if let lines = coder.archivedInteger("NSMaximumNumberOfLines") { maximumNumberOfLines = lines }
        if let strategy = coder.archivedUnsigned("NSLineBreakStrategy") { lineBreakStrategy = NSParagraphStyle.LineBreakStrategy(rawValue: strategy) }
    }

    /// Writes what a text field adds to a control.
    @nonobjc final func writeTextFieldState(_ coder: NSCoder) {
        if preferredMaxLayoutWidth != 0 { coder.encode(Double(preferredMaxLayoutWidth), forKey: "NSPreferredMaxLayoutWidth") }
        if maximumNumberOfLines != 0 { coder.encode(maximumNumberOfLines, forKey: "NSMaximumNumberOfLines") }
        if lineBreakStrategy.rawValue != 0 { coder.encode(Int(lineBreakStrategy.rawValue), forKey: "NSLineBreakStrategy") }
    }
}

extension NSColorWell {
    /// The color, the border, which is off unless the archive has it, the style and whether transparency is offered.
    func applyArchivedWellState(_ coder: NSCoder) {
        if let color = coder.decodeObject(forKey: "NSColor") as? NSColor { self.color = color }
        isBordered = coder.decodeBool(forKey: "NSIsBordered")
        if let style = coder.archivedInteger("NSColorWellStyle").flatMap(NSColorWell.Style.init(rawValue:)) { colorWellStyle = style }
        if let supports = coder.archivedBool("NSColorWellSupportsAlpha") { supportsAlpha = supports }
    }

    /// Writes what a color well adds to a control.
    @nonobjc final func writeColorWellState(_ coder: NSCoder) {
        coder.encode(color, forKey: "NSColor")
        if isBordered { coder.encode(true, forKey: "NSIsBordered") }
        if colorWellStyle.rawValue != 0 { coder.encode(colorWellStyle.rawValue, forKey: "NSColorWellStyle") }
        if !supportsAlpha { coder.encode(false, forKey: "NSColorWellSupportsAlpha") }
    }
}

extension NSProgressIndicator {
    /// The range and value, and "NSpiFlags": bezeled in bit 0,
    /// indeterminate in bit 1, threaded in bit 2, small in bit 8, spinning
    /// in bit 12 and hidden while stopped in bit 13.
    func applyArchivedProgressState(_ coder: NSCoder) {
        if let low = coder.archivedNumber("NSMinValue") { minValue = low }
        if let high = coder.archivedNumber("NSMaxValue") { maxValue = high }
        if coder.containsValue(forKey: "NSpiFlags") {
            let flags = coder.archivedFlags("NSpiFlags")
            isBezeled = flags & 1 != 0
            isIndeterminate = flags & 2 != 0
            usesThreadedAnimation = flags & 4 != 0
            controlSize = flags & 0x100 != 0 ? .small : .regular
            style = flags & 0x1000 != 0 ? .spinning : .bar
            isDisplayedWhenStopped = flags & 0x2000 == 0
        }
        if let value = coder.archivedNumber("NSProgressIndicatorDoubleValue") { doubleValue = value }
    }

    /// Writes what a progress indicator adds to a view.
    @nonobjc final func writeProgressIndicatorState(_ coder: NSCoder) {
        var flags: UInt32 = 0x4000
        if isBezeled { flags |= 1 }
        if isIndeterminate { flags |= 2 }
        if usesThreadedAnimation { flags |= 4 }
        if controlSize == .small { flags |= 0x100 }
        if style == .spinning { flags |= 0x1000 }
        if !isDisplayedWhenStopped { flags |= 0x2000 }
        coder.encodeFlags(flags, forKey: "NSpiFlags")
        coder.encode(minValue, forKey: "NSMinValue")
        coder.encode(maxValue, forKey: "NSMaxValue")
        coder.encode(doubleValue, forKey: "NSProgressIndicatorDoubleValue")
    }
}

extension NSVisualEffectView {
    /// The material, blending, state and mask.
    func applyArchivedEffectState(_ coder: NSCoder) {
        if let value = coder.archivedInteger("NSVisualEffectViewMaterial").flatMap(NSVisualEffectView.Material.init(rawValue:)) { material = value }
        if let value = coder.archivedInteger("NSVisualEffectViewBlendingMode").flatMap(NSVisualEffectView.BlendingMode.init(rawValue:)) { blendingMode = value }
        if let value = coder.archivedInteger("NSVisualEffectViewState").flatMap(NSVisualEffectView.State.init(rawValue:)) { state = value }
        if let image = coder.decodeObject(forKey: "NSVisualEffectViewMaskImage") as? NSImage { maskImage = image }
    }

    /// Writes what an effect view adds to a view.
    @nonobjc final func writeVisualEffectViewState(_ coder: NSCoder) {
        coder.encode(material.rawValue, forKey: "NSVisualEffectViewMaterial")
        coder.encode(blendingMode.rawValue, forKey: "NSVisualEffectViewBlendingMode")
        coder.encode(state.rawValue, forKey: "NSVisualEffectViewState")
        coder.encodePresent(maskImage, forKey: "NSVisualEffectViewMaskImage")
    }
}

// MARK: - Containers

extension NSBox {
    /// The kind of box, its title and, for a custom one, its colors, border and corners.
    func applyArchivedBoxState(_ coder: NSCoder) {
        if let type = coder.archivedUnsigned("NSBoxType").flatMap(NSBox.BoxType.init(rawValue:)) { boxType = type }
        if let border = coder.archivedUnsigned("NSBorderType").flatMap(NSBorderType.init(rawValue:)) { boxState.borderType = border }
        if let position = coder.archivedUnsigned("NSTitlePosition").flatMap(NSBox.TitlePosition.init(rawValue:)) { titlePosition = position }
        if let cell = coder.decodeObject(forKey: "NSTitleCell") as? NSTextFieldCell { boxState.titleCell = cell }
        if let margins = coder.archivedSize("NSOffsets") { boxState.contentViewMargins = margins }
        isTransparent = coder.decodeBool(forKey: "NSFullyTransparent")
        if let color = coder.decodeObject(forKey: "NSBorderColor2") as? NSColor { borderColor = color }
        if let color = coder.decodeObject(forKey: "NSFillColor2") as? NSColor { fillColor = color }
        if let width = coder.decodeObject(forKey: "NSBorderWidth2") as? NSNumber { boxState.borderWidth = CGFloat(width.doubleValue) }
        else if let width = coder.archivedNumber("NSBorderWidth2") { boxState.borderWidth = CGFloat(width) }
        if let radius = coder.archivedNumber("NSCornerRadius2") { cornerRadius = CGFloat(radius) }
    }

    /// Writes what a box adds to a view.
    @nonobjc final func writeBoxState(_ coder: NSCoder) {
        coder.encode(Int(boxType.rawValue), forKey: "NSBoxType")
        coder.encode(Int(boxState.borderType.rawValue), forKey: "NSBorderType")
        coder.encode(Int(titlePosition.rawValue), forKey: "NSTitlePosition")
        coder.encode(boxState.titleCell, forKey: "NSTitleCell")
        coder.encode(contentViewMargins, forKey: "NSOffsets")
        if isTransparent { coder.encode(true, forKey: "NSFullyTransparent") }
        coder.encodeReference(contentView, forKey: "NSContentView")
        guard boxType == .custom else { return }
        coder.encode(borderColor, forKey: "NSBorderColor2")
        coder.encode(fillColor, forKey: "NSFillColor2")
        coder.encode(NSNumber(value: Double(borderWidth)), forKey: "NSBorderWidth2")
        coder.encode(Double(cornerRadius), forKey: "NSCornerRadius2")
    }
}

extension NSSplitView {
    /// The direction, divider, name, panes and how firmly each pane keeps its size.
    func applyArchivedSplitState(_ coder: NSCoder) {
        isVertical = coder.decodeBool(forKey: "NSIsVertical")
        if let style = coder.archivedInteger("NSDividerStyle").flatMap(NSSplitView.DividerStyle.init(rawValue:)) { dividerStyle = style }
        if let name = coder.decodeObject(forKey: "NSAutosaveName") as? String { autosaveName = NSSplitView.AutosaveName(name) }
        if coder.decodeBool(forKey: "NSDoesNotArrangeAllSubviews") {
            splitState.arranged = (coder.decodeObject(forKey: "NSArrangedSubviews") as? [Any] ?? []).compactMap { $0 as? NSView }
            splitState.arrangesAllSubviews = false
        }
        for (index, priority) in coder.decodeObject(forKey: "NSHoldingPriorities") as? [AnyHashable: Any] ?? [:] {
            guard let index = (index.base as? NSNumber)?.intValue, let priority = priority as? NSNumber else { continue }
            setHoldingPriority(NSLayoutConstraint.Priority(priority.floatValue), forSubviewAt: index)
        }
    }

    /// Writes what a split view adds to a view.
    @nonobjc final func writeSplitViewState(_ coder: NSCoder) {
        if isVertical { coder.encode(true, forKey: "NSIsVertical") }
        coder.encode(dividerStyle.rawValue, forKey: "NSDividerStyle")
        coder.encodePresent(autosaveName.map { String($0) }, forKey: "NSAutosaveName")
        if !arrangesAllSubviews {
            coder.encode(true, forKey: "NSDoesNotArrangeAllSubviews")
            coder.encode(arrangedSubviews, forKey: "NSArrangedSubviews")
        }
        let held = splitState.holdingPriorities.enumerated().map { (NSNumber(value: $0.offset), NSNumber(value: $0.element.rawValue)) }
        if !held.isEmpty { coder.encode(Dictionary(uniqueKeysWithValues: held) as NSDictionary, forKey: "NSHoldingPriorities") }
    }
}

extension NSStackView {
    /// The arrangement's settings, then the views of each gravity area,
    /// which are in a container each, with their priorities and spacing.
    func applyArchivedStackState(_ coder: NSCoder) {
        if let value = coder.archivedInteger("NSStackViewOrientation").flatMap(NSUserInterfaceLayoutOrientation.init(rawValue:)) { orientation = value }
        if let value = coder.archivedInteger("NSStackViewAlignment").flatMap(NSLayoutConstraint.Attribute.init(rawValue:)) { alignment = value }
        if let value = coder.archivedNumber("NSStackViewSpacing") { spacing = CGFloat(value) }
        if coder.containsValue(forKey: "NSStackViewEdgeInsets.top") {
            edgeInsets = NSEdgeInsets(top: coder.decodeDouble(forKey: "NSStackViewEdgeInsets.top"), left: coder.decodeDouble(forKey: "NSStackViewEdgeInsets.left"),
                                      bottom: coder.decodeDouble(forKey: "NSStackViewEdgeInsets.bottom"), right: coder.decodeDouble(forKey: "NSStackViewEdgeInsets.right"))
        }
        if let value = coder.archivedInteger("NSStackViewdistribution").flatMap(NSStackView.Distribution.init(rawValue:)) { distribution = value }
        else if coder.decodeBool(forKey: "NSStackViewHasEqualSpacing") { distribution = .equalSpacing }
        detachesHiddenViews = coder.decodeBool(forKey: "NSStackViewDetachesHiddenViews")
        for (key, orientation) in [("NSStackViewHorizontalHugging", NSLayoutConstraint.Orientation.horizontal), ("NSStackViewVerticalHugging", .vertical)] {
            if let value = coder.archivedNumber(key) { setHuggingPriority(NSLayoutConstraint.Priority(Float(value)), for: orientation) }
        }
        for (key, orientation) in [("NSStackViewHorizontalClippingResistance", NSLayoutConstraint.Orientation.horizontal),
                                   ("NSStackViewVerticalClippingResistance", .vertical)] {
            if let value = coder.archivedNumber(key) { setClippingResistancePriority(NSLayoutConstraint.Priority(Float(value)), for: orientation) }
        }
        for (key, gravity) in [("NSStackViewBeginningContainer", NSStackView.Gravity.leading), ("NSStackViewMiddleContainer", .center),
                               ("NSStackViewEndContainer", .trailing)] {
            guard let area = coder.decodeObject(forKey: key) as? NSObject else { continue }
            let priorities = StackAreas.table("visibilityPriorityMapping", of: area), spacings = StackAreas.table("customSpaceMapping", of: area)
            for view in area.value(forKey: "views") as? [NSView] ?? [] {
                addView(view, in: gravity)
                if let priority = priorities?.object(forKey: view) as? NSNumber {
                    setVisibilityPriority(NSStackView.VisibilityPriority(priority.floatValue), for: view)
                }
                if let after = spacings?.object(forKey: view) as? NSNumber { setCustomSpacing(CGFloat(after.doubleValue), after: view) }
            }
        }
    }

    /// Writes what a stack view adds to a view: its settings, and a container for each area with views.
    @nonobjc final func writeStackViewState(_ coder: NSCoder) {
        coder.encode(orientation.rawValue, forKey: "NSStackViewOrientation")
        coder.encode(alignment.rawValue, forKey: "NSStackViewAlignment")
        coder.encode(Double(spacing), forKey: "NSStackViewSpacing")
        coder.encode(Double(edgeInsets.top), forKey: "NSStackViewEdgeInsets.top")
        coder.encode(Double(edgeInsets.left), forKey: "NSStackViewEdgeInsets.left")
        coder.encode(Double(edgeInsets.bottom), forKey: "NSStackViewEdgeInsets.bottom")
        coder.encode(Double(edgeInsets.right), forKey: "NSStackViewEdgeInsets.right")
        coder.encode(distribution.rawValue, forKey: "NSStackViewdistribution")
        coder.encode(hasEqualSpacing, forKey: "NSStackViewHasEqualSpacing")
        coder.encode(true, forKey: "NSStackViewHasFlatViewHierarchy")
        coder.encode(detachesHiddenViews, forKey: "NSStackViewDetachesHiddenViews")
        coder.encode(huggingPriority(for: .horizontal).rawValue, forKey: "NSStackViewHorizontalHugging")
        coder.encode(huggingPriority(for: .vertical).rawValue, forKey: "NSStackViewVerticalHugging")
        coder.encode(clippingResistancePriority(for: .horizontal).rawValue, forKey: "NSStackViewHorizontalClippingResistance")
        coder.encode(clippingResistancePriority(for: .vertical).rawValue, forKey: "NSStackViewVerticalClippingResistance")
        for (key, gravity) in [("NSStackViewBeginningContainer", NSStackView.Gravity.leading), ("NSStackViewMiddleContainer", .center),
                               ("NSStackViewEndContainer", .trailing)] {
            let views = views(in: gravity)
            if !views.isEmpty, let area = StackAreas.container(self, views) { coder.encode(area, forKey: key) }
        }
    }
}

/// The containers an archive keeps a stack's gravity areas in (NSStackViewContainer, in PrivateNibClasses.m).
enum StackAreas {
    /// A container's visibility priorities ("visibilityPriorityMapping") or spacings ("customSpaceMapping") by view.
    static func table(_ key: String, of container: NSObject) -> NSMapTable<AnyObject, AnyObject>? {
        container.value(forKey: key) as? NSMapTable<AnyObject, AnyObject>
    }

    private static func set<Number>(_ container: NSObject, _ message: String, _ number: Number, _ view: NSView) {
        if let number = number as? Float {
            typealias Send = @convention(c) (AnyObject, Selector, Float, NSView) -> Void
            unsafeBitCast(ObjCMessage.send, to: Send.self)(container, NSSelectorFromString(message), number, view)
        } else if let number = number as? CGFloat {
            typealias Send = @convention(c) (AnyObject, Selector, CGFloat, NSView) -> Void
            unsafeBitCast(ObjCMessage.send, to: Send.self)(container, NSSelectorFromString(message), number, view)
        }
    }

    /// A container of the stack with the views, their priorities and spacings.
    static func container(_ stack: NSStackView, _ views: [NSView]) -> NSObject? {
        guard let cls = NSClassFromString("NSStackViewContainer"), let allocated = ObjCMessage.allocate(cls) else { return nil }
        typealias Init = @convention(c) (UnsafeMutableRawPointer, Selector, NSStackView) -> UnsafeMutableRawPointer?
        let made = unsafeBitCast(ObjCMessage.send, to: Init.self)(allocated, NSSelectorFromString("initWithStackView:"), stack)
        guard let container = made.map({ Unmanaged<NSObject>.fromOpaque($0).takeRetainedValue() }) else { return nil }
        ObjCMessage.send(container, NSSelectorFromString("setViews:"), object: views as NSArray)
        for view in views {
            let priority = stack.visibilityPriority(for: view), after = stack.customSpacing(after: view)
            if priority != .mustHold { set(container, "setVisibilityPriority:forView:", priority.rawValue, view) }
            if after != CGFloat(Float.greatestFiniteMagnitude) { set(container, "setCustomSpacing:afterView:", after, view) }
        }
        return container
    }
}

extension NSTabView {
    /// The tabs' kind, font and items, and which is selected.
    func applyArchivedTabState(_ coder: NSCoder) {
        if let kind = NSTabView.TabType(rawValue: UInt(coder.archivedFlags("NSTvFlags") & 0x7)) { tabViewType = kind }
        if let font = coder.decodeObject(forKey: "NSFont") as? NSFont { self.font = font }
        allowsTruncatedLabels = coder.decodeBool(forKey: "NSAllowTruncatedLabels")
        drawsBackground = coder.decodeBool(forKey: "NSDrawsBackground")
        let selected = coder.decodeObject(forKey: "NSSelectedTabViewItem") as? NSTabViewItem
        tabState.items = (coder.decodeObject(forKey: "NSTabViewItems") as? [Any] ?? []).compactMap { $0 as? NSTabViewItem }
        for item in tabState.items { item.itemState.tabView = self }
        guard let selected = selected ?? tabState.items.first else { return }
        tabState.selected = selected
        // The archive already gives the selected view its frame.
        if let view = selected.view, view.superview !== self { showSelected() }
    }

    /// Writes what a tab view adds to a view.
    @nonobjc final func writeTabViewState(_ coder: NSCoder) {
        coder.encodeFlags(UInt32(tabViewType.rawValue), forKey: "NSTvFlags")
        coder.encode(font, forKey: "NSFont")
        coder.encode(allowsTruncatedLabels, forKey: "NSAllowTruncatedLabels")
        coder.encode(drawsBackground, forKey: "NSDrawsBackground")
        coder.encode(tabViewItems, forKey: "NSTabViewItems")
        coder.encodePresent(selectedTabViewItem, forKey: "NSSelectedTabViewItem")
    }
}

extension TabItemState {
    /// Reads a tab: its identifier, label, color, view and tab view.
    /// QUIRK: the tool tip is not archived; observed on macOS 27.0, pinned by NibStateTests.
    func read(_ coder: NSCoder) {
        identifier = coder.decodeObject(forKey: "NSIdentifier")
        label = coder.decodeObject(forKey: "NSLabel") as? String ?? ""
        if let color = coder.decodeObject(forKey: "NSColor") as? NSColor { self.color = color }
        image = coder.decodeObject(forKey: "NSImage") as? NSImage
        view = coder.decodeObject(forKey: "NSView") as? NSView
        tabView = coder.decodeObject(forKey: "NSTabView") as? NSTabView
    }

    /// Writes what `read(_:)` reads.
    func write(_ coder: NSCoder) {
        coder.encodePresent(identifier, forKey: "NSIdentifier")
        coder.encode(label, forKey: "NSLabel")
        coder.encode(color, forKey: "NSColor")
        coder.encodePresent(image, forKey: "NSImage")
        coder.encodePresent(view, forKey: "NSView")
        coder.encodeReference(tabView, forKey: "NSTabView")
    }
}

// MARK: - Scrolling

extension NSClipView {
    /// The document, cursor, background and insets. Bit 2 of "NScvFlags" says the background is drawn.
    func applyArchivedClipState(_ coder: NSCoder) {
        clipState.drawsBackground = coder.archivedFlags("NScvFlags") & 4 != 0
        if let color = coder.decodeObject(forKey: "NSBGColor") as? NSColor { clipState.backgroundColor = color }
        clipState.documentCursor = coder.decodeObject(forKey: "NSCursor") as? NSCursor
        if let adjusts = coder.archivedBool("NSAutomaticallyAdjustsContentInsets") { clipState.automaticallyAdjustsContentInsets = adjusts }
        if let insets = archivedInsets(coder, "NSContentInsetsName") { clipState.contentInsets = insets }
        if let document = coder.decodeObject(forKey: "NSDocView") as? NSView {
            clipState.documentView = document
            if document.superview !== self { addSubview(document) }
        }
        if coder.containsValue(forKey: "NSBounds") { setBoundsOrigin(coder.decodeRect(forKey: "NSBounds").origin) }
    }

    /// Writes what a clip view adds to a view.
    @nonobjc final func writeClipViewState(_ coder: NSCoder) {
        coder.encodeFlags(drawsBackground ? 4 : 0, forKey: "NScvFlags")
        coder.encode(backgroundColor, forKey: "NSBGColor")
        coder.encodePresent(documentCursor, forKey: "NSCursor")
        coder.encodeReference(documentView, forKey: "NSDocView")
        coder.encode(automaticallyAdjustsContentInsets, forKey: "NSAutomaticallyAdjustsContentInsets")
        if bounds.origin != .zero { coder.encode(bounds, forKey: "NSBounds") }
        let insets = contentInsets
        if insets.top != 0 || insets.left != 0 || insets.bottom != 0 || insets.right != 0 { coder.encode(text(insets), forKey: "NSContentInsetsName") }
    }
}

extension NSScroller {
    /// The value, the knob and the size: bit 8 of "NSsFlags" is a small scroller.
    func applyArchivedScrollerState(_ coder: NSCoder) {
        scrollerState.value = CGFloat(coder.decodeDouble(forKey: "NSCurValue"))
        scrollerState.knobProportion = CGFloat(coder.decodeDouble(forKey: "NSPercent"))
        if let knob = coder.archivedInteger("NSKnobStyle").flatMap(NSScroller.KnobStyle.init(rawValue:)) { scrollerState.knobStyle = knob }
        if coder.archivedFlags("NSsFlags") & 0x100 != 0 { controlSize = .small }
    }

    /// Writes what a scroller adds to a control.
    @nonobjc final func writeScrollerState(_ coder: NSCoder) {
        if scrollerState.value != 0 { coder.encode(Double(scrollerState.value), forKey: "NSCurValue") }
        if knobProportion != 0 { coder.encode(Double(knobProportion), forKey: "NSPercent") }
        if knobStyle.rawValue != 0 { coder.encode(knobStyle.rawValue, forKey: "NSKnobStyle") }
        if controlSize == .small { coder.encodeFlags(0x100, forKey: "NSsFlags") }
    }
}

/// The bits of a scroll view's "NSsFlags"; the border type is in the low two.
private enum ScrollFlag {
    static let vertical: UInt32 = 0x10, horizontal: UInt32 = 0x20, notDynamic: UInt32 = 0x100, autohides: UInt32 = 0x200
    static let predominantAxis: UInt32 = 0x1_0000, findBarShift: UInt32 = 17, magnifies: UInt32 = 0x8_0000, fixedInsets: UInt32 = 0x10_0000
    static let verticalElasticityShift: UInt32 = 12, horizontalElasticityShift: UInt32 = 14
}

extension NSScrollView {
    /// The clip views and scrollers, which are among the subviews already,
    /// the scrolling amounts ("NSScrollAmts", four big-endian floats: page
    /// then line, vertical first in the pages and last in the lines),
    /// magnification, insets and "NSsFlags". True when the archive had a clip view.
    func applyArchivedScrollState(_ coder: NSCoder) -> Bool {
        let flags = coder.archivedFlags("NSsFlags")
        let state = scrollState
        if coder.containsValue(forKey: "NSsFlags") {
            state.borderType = NSBorderType(rawValue: UInt(flags & 3)) ?? .noBorder
            state.hasVerticalScroller = flags & ScrollFlag.vertical != 0
            state.hasHorizontalScroller = flags & ScrollFlag.horizontal != 0
            state.scrollsDynamically = flags & ScrollFlag.notDynamic == 0
            state.autohidesScrollers = flags & ScrollFlag.autohides != 0
            state.usesPredominantAxisScrolling = flags & ScrollFlag.predominantAxis != 0
            state.verticalScrollElasticity = NSScrollView.Elasticity(rawValue: Int(flags >> ScrollFlag.verticalElasticityShift & 3)) ?? .automatic
            state.horizontalScrollElasticity = NSScrollView.Elasticity(rawValue: Int(flags >> ScrollFlag.horizontalElasticityShift & 3)) ?? .automatic
            state.findBarPosition = NSScrollView.FindBarPosition(rawValue: Int(flags >> ScrollFlag.findBarShift & 3)) ?? .aboveContent
            state.allowsMagnification = flags & ScrollFlag.magnifies != 0
            state.automaticallyAdjustsContentInsets = flags & ScrollFlag.fixedInsets == 0
        }
        if let bytes = archivedAmounts(coder), bytes.count == 16 {
            let amounts = stride(from: 0, to: 16, by: 4).map { start in
                CGFloat(Float(bitPattern: bytes[start..<start + 4].reduce(0) { $0 << 8 | UInt32($1) }))
            }
            (state.verticalPageScroll, state.horizontalPageScroll, state.horizontalLineScroll, state.verticalLineScroll) = (amounts[0], amounts[1], amounts[2], amounts[3])
        }
        if let value = coder.archivedNumber("NSMagnification") { state.magnification = CGFloat(value) }
        if let value = coder.archivedNumber("NSMinMagnification") { state.minMagnification = CGFloat(value) }
        if let value = coder.archivedNumber("NSMaxMagnification") { state.maxMagnification = CGFloat(value) }
        if let knob = coder.archivedInteger("NSScrollerKnobStyle").flatMap(NSScroller.KnobStyle.init(rawValue:)) { state.scrollerKnobStyle = knob }
        if let insets = archivedInsets(coder, "NSContentInsets") { state.contentInsets = insets }
        if let insets = archivedInsets(coder, "NSScrollerInsets") { state.scrollerInsets = insets }
        state.headerClip = coder.decodeObject(forKey: "NSHeaderClipView") as? NSClipView
        for (key, vertical) in [("NSVScroller", true), ("NSHScroller", false)] {
            guard let scroller = coder.decodeObject(forKey: key) as? NSScroller else { continue }
            if vertical { state.verticalScroller = scroller } else { state.horizontalScroller = scroller }
            scroller.scrollerState.scrollView = self
            scroller.scrollerState.style = state.scrollerStyle
            scroller.scrollerState.knobStyle = state.scrollerKnobStyle
            if scroller.superview !== self { addSubview(scroller) }
        }
        guard let clip = coder.decodeObject(forKey: "NSContentView") as? NSClipView else { return false }
        state.contentClip = clip
        if clip.superview !== self { addSubview(clip, positioned: .below, relativeTo: nil) }
        return true
    }

    private func archivedAmounts(_ coder: NSCoder) -> [UInt8]? {
        guard coder.containsValue(forKey: "NSScrollAmts") else { return nil }
        var length = 0
        return coder.decodeBytes(forKey: "NSScrollAmts", returnedLength: &length).map { Array(UnsafeBufferPointer(start: $0, count: length)) }
    }

    /// Writes what a scroll view adds to a view.
    @nonobjc final func writeScrollViewState(_ coder: NSCoder) {
        let state = scrollState
        var flags = UInt32(state.borderType.rawValue & 3)
        if state.hasVerticalScroller { flags |= ScrollFlag.vertical }
        if state.hasHorizontalScroller { flags |= ScrollFlag.horizontal }
        if !state.scrollsDynamically { flags |= ScrollFlag.notDynamic }
        if state.autohidesScrollers { flags |= ScrollFlag.autohides }
        if state.usesPredominantAxisScrolling { flags |= ScrollFlag.predominantAxis }
        flags |= UInt32(state.verticalScrollElasticity.rawValue & 3) << ScrollFlag.verticalElasticityShift
        flags |= UInt32(state.horizontalScrollElasticity.rawValue & 3) << ScrollFlag.horizontalElasticityShift
        flags |= UInt32(state.findBarPosition.rawValue & 3) << ScrollFlag.findBarShift
        if state.allowsMagnification { flags |= ScrollFlag.magnifies }
        if !state.automaticallyAdjustsContentInsets {
            flags |= ScrollFlag.fixedInsets
            coder.encode(text(state.contentInsets), forKey: "NSContentInsets")
        }
        coder.encodeFlags(flags, forKey: "NSsFlags")
        coder.encodeReference(state.contentClip, forKey: "NSContentView")
        coder.encodeReference(state.headerClip, forKey: "NSHeaderClipView")
        coder.encodeReference(state.verticalScroller, forKey: "NSVScroller")
        coder.encodeReference(state.horizontalScroller, forKey: "NSHScroller")
        let amounts = [state.verticalPageScroll, state.horizontalPageScroll, state.horizontalLineScroll, state.verticalLineScroll]
            .flatMap { amount in withUnsafeBytes(of: Float(amount).bitPattern.bigEndian) { Array($0) } }
        amounts.withUnsafeBufferPointer { coder.encodeBytes($0.baseAddress, length: $0.count, forKey: "NSScrollAmts") }
        coder.encode(Double(state.magnification), forKey: "NSMagnification")
        coder.encode(Double(state.minMagnification), forKey: "NSMinMagnification")
        coder.encode(Double(state.maxMagnification), forKey: "NSMaxMagnification")
        if state.scrollerKnobStyle.rawValue != 0 { coder.encode(state.scrollerKnobStyle.rawValue, forKey: "NSScrollerKnobStyle") }
    }
}

// MARK: - Tables

/// The bits of a table's "NSTvFlags".
private enum TableFlag {
    static let reorders: UInt32 = 0x8000_0000, resizes: UInt32 = 0x4000_0000, grid: UInt32 = 0x2000_0000, empty: UInt32 = 0x1000_0000
    static let multiple: UInt32 = 0x0800_0000, columns: UInt32 = 0x0400_0000, always: UInt32 = 0x0200_0000
    static let autosaves: UInt32 = 0x0100_0000, alternates: UInt32 = 0x0080_0000, uniform: UInt32 = 0x8000
}

extension NSTableView {
    /// The columns, settings and prototype cells of a table.
    func applyArchivedTableState(_ coder: NSCoder) {
        if coder.containsValue(forKey: "NSTvFlags") {
            let flags = coder.archivedFlags("NSTvFlags")
            allowsColumnReordering = flags & TableFlag.reorders != 0
            allowsColumnResizing = flags & TableFlag.resizes != 0
            allowsEmptySelection = flags & TableFlag.empty != 0
            allowsMultipleSelection = flags & TableFlag.multiple != 0
            allowsColumnSelection = flags & TableFlag.columns != 0
            autosaveTableColumns = flags & TableFlag.autosaves != 0
            usesAlternatingRowBackgroundColors = flags & TableFlag.alternates != 0
        }
        if let height = coder.archivedNumber("NSRowHeight") { rowHeight = CGFloat(height) }
        if let width = coder.archivedNumber("NSIntercellSpacingWidth") {
            intercellSpacing = NSSize(width: width, height: coder.decodeDouble(forKey: "NSIntercellSpacingHeight"))
        }
        if let color = coder.decodeObject(forKey: "NSBackgroundColor") as? NSColor { backgroundColor = color }
        if let color = coder.decodeObject(forKey: "NSGridColor") as? NSColor { gridColor = color }
        if let mask = coder.archivedUnsigned("NSGridStyleMask") { gridStyleMask = NSTableView.GridLineStyle(rawValue: mask) }
        if let name = coder.decodeObject(forKey: "NSAutosaveName") as? String { autosaveName = NSTableView.AutosaveName(name) }
        if let style = coder.archivedInteger("NSTableViewSelectionHighlightStyle").flatMap(NSTableView.SelectionHighlightStyle.init(rawValue:)) {
            selectionHighlightStyle = style
        }
        if let look = coder.archivedInteger("NSTableViewStyle").flatMap(NSTableView.Style.init(rawValue:)) { style = look }
        if let size = coder.archivedInteger("NSTableViewRowSizeStyle").flatMap(NSTableView.RowSizeStyle.init(rawValue:)) { rowSizeStyle = size }
        if let floats = coder.archivedBool("NSTableViewShouldFloatGroupRows") { floatsGroupRows = floats }
        if let automatic = coder.archivedBool("NSTableViewUseARH") { usesAutomaticRowHeights = automatic }
        if let selects = coder.archivedBool("NSAllowsTypeSelect") { allowsTypeSelect = selects }
        if let feedback = coder.archivedInteger("NSTableViewDraggingDestinationStyle").flatMap(NSTableView.DraggingDestinationFeedbackStyle.init(rawValue:)) {
            draggingDestinationFeedbackStyle = feedback
        }
        if let mask = coder.archivedUnsigned("NSDraggingSourceMaskForLocal") { setDraggingSourceOperationMask(NSDragOperation(rawValue: mask), forLocal: true) }
        if let mask = coder.archivedUnsigned("NSDraggingSourceMaskForNonLocal") { setDraggingSourceOperationMask(NSDragOperation(rawValue: mask), forLocal: false) }
        if let action = coder.decodeObject(forKey: "NSDoubleAction") as? String { doubleAction = NSSelectorFromString(action) }
        for case let column as NSTableColumn in coder.decodeObject(forKey: "NSTableColumns") as? [Any] ?? [] { addTableColumn(column) }
        if let sort = coder.decodeObject(forKey: "NSSortDescriptors") as? [NSSortDescriptor] { sortDescriptors = sort }
        for (name, nib) in coder.decodeObject(forKey: "NSTableViewArchivedReusableViewsKey") as? [String: Any] ?? [:] {
            if let nib = nib as? NSNib { register(nib, forIdentifier: NSUserInterfaceItemIdentifier(name)) }
        }
        // An archived table has the header and corner it was archived with, or none.
        headerView = coder.decodeObject(forKey: "NSHeaderView") as? NSTableHeaderView
        cornerView = coder.decodeObject(forKey: "NSCornerView") as? NSView
        // Set last: a change of the style shares the width out again.
        if let style = coder.archivedUnsigned("NSColumnAutoresizingStyle").flatMap(NSTableView.ColumnAutoresizingStyle.init(rawValue:)) {
            columnAutoresizingStyle = style
        }
    }

    /// Writes what a table adds to a control.
    @nonobjc final func writeTableViewState(_ coder: NSCoder) {
        var flags = TableFlag.always
        if allowsColumnReordering { flags |= TableFlag.reorders }
        if allowsColumnResizing { flags |= TableFlag.resizes }
        if !gridStyleMask.isEmpty { flags |= TableFlag.grid }
        if allowsEmptySelection { flags |= TableFlag.empty }
        if allowsMultipleSelection { flags |= TableFlag.multiple }
        if allowsColumnSelection { flags |= TableFlag.columns }
        if autosaveTableColumns { flags |= TableFlag.autosaves }
        if usesAlternatingRowBackgroundColors { flags |= TableFlag.alternates }
        if columnAutoresizingStyle == .uniformColumnAutoresizingStyle { flags |= TableFlag.uniform }
        coder.encodeFlags(flags, forKey: "NSTvFlags")
        coder.encode(Double(rowHeight), forKey: "NSRowHeight")
        coder.encode(Double(intercellSpacing.width), forKey: "NSIntercellSpacingWidth")
        coder.encode(Double(intercellSpacing.height), forKey: "NSIntercellSpacingHeight")
        coder.encode(backgroundColor, forKey: "NSBackgroundColor")
        coder.encode(gridColor, forKey: "NSGridColor")
        coder.encode(Int(gridStyleMask.rawValue), forKey: "NSGridStyleMask")
        coder.encodePresent(autosaveName.map { String($0) }, forKey: "NSAutosaveName")
        coder.encode(selectionHighlightStyle.rawValue, forKey: "NSTableViewSelectionHighlightStyle")
        coder.encode(style.rawValue, forKey: "NSTableViewStyle")
        coder.encode(rowSizeStyle.rawValue, forKey: "NSTableViewRowSizeStyle")
        if !floatsGroupRows { coder.encode(false, forKey: "NSTableViewShouldFloatGroupRows") }
        if usesAutomaticRowHeights { coder.encode(true, forKey: "NSTableViewUseARH") }
        coder.encode(allowsTypeSelect, forKey: "NSAllowsTypeSelect")
        coder.encode(draggingDestinationFeedbackStyle.rawValue, forKey: "NSTableViewDraggingDestinationStyle")
        coder.encodePresent(doubleAction.map { NSStringFromSelector($0) }, forKey: "NSDoubleAction")
        coder.encode(tableColumns, forKey: "NSTableColumns")
        if !sortDescriptors.isEmpty { coder.encode(sortDescriptors, forKey: "NSSortDescriptors") }
        coder.encodePresent(headerView, forKey: "NSHeaderView")
        coder.encodePresent(cornerView, forKey: "NSCornerView")
        coder.encode(Int(columnAutoresizingStyle.rawValue), forKey: "NSColumnAutoresizingStyle")
        if let nibs = registeredNibsByIdentifier {
            coder.encode(Dictionary(uniqueKeysWithValues: nibs.map { ($0.key.rawValue, $0.value) }) as NSDictionary, forKey: "NSTableViewArchivedReusableViewsKey")
        }
    }
}

extension NSOutlineView {
    /// The indentation, the outline column and how items are kept.
    /// QUIRK: the key of strongly referenced items is misspelled, "NSOutineView…"; observed on macOS 27.0, pinned by NibStateTests.
    func applyArchivedOutlineState(_ coder: NSCoder) {
        if let indentation = coder.archivedNumber("NSOutlineViewIndentationPerLevelKey") { indentationPerLevel = CGFloat(indentation) }
        if let follows = coder.archivedBool("NSOutlineViewIndentationMarkerFollowsCellKey") { indentationMarkerFollowsCell = follows }
        if let resizes = coder.archivedBool("NSOutlineViewAutoresizesOutlineColumnKey") { autoresizesOutlineColumn = resizes }
        if let saves = coder.archivedBool("NSOutlineViewAutosaveExpandedItemsKey") { autosaveExpandedItems = saves }
        if let strong = coder.archivedBool("NSOutineViewStronglyReferencesItems") { stronglyReferencesItems = strong }
        if let column = coder.decodeObject(forKey: "NSOutlineViewOutlineTableColumnKey") as? NSTableColumn { outlineTableColumn = column }
    }

    /// Writes what an outline adds to a table.
    @nonobjc final func writeOutlineViewState(_ coder: NSCoder) {
        coder.encode(Double(indentationPerLevel), forKey: "NSOutlineViewIndentationPerLevelKey")
        if !indentationMarkerFollowsCell { coder.encode(false, forKey: "NSOutlineViewIndentationMarkerFollowsCellKey") }
        if !autoresizesOutlineColumn { coder.encode(false, forKey: "NSOutlineViewAutoresizesOutlineColumnKey") }
        if autosaveExpandedItems { coder.encode(true, forKey: "NSOutlineViewAutosaveExpandedItemsKey") }
        coder.encode(stronglyReferencesItems, forKey: "NSOutineViewStronglyReferencesItems")
        coder.encodePresent(outlineTableColumn, forKey: "NSOutlineViewOutlineTableColumnKey")
    }
}

extension NSTableCellView {
    /// Writes the cell's text field and image view, which are among its subviews.
    @nonobjc final func writeTableCellViewState(_ coder: NSCoder) {
        coder.encodeReference(textField, forKey: "NSTableCellViewTextField")
        coder.encodeReference(imageView, forKey: "NSTableCellViewImageView")
    }
}

extension NSTableHeaderView {
    /// Writes the table the header is of.
    @nonobjc final func writeTableHeaderViewState(_ coder: NSCoder) {
        coder.encodeReference(tableView, forKey: "NSTableView")
    }
}

// MARK: - Grid views

extension NSGridView {
    /// The rows, which hold the cells, the columns, and the placement and spacing.
    func applyArchivedGrid(_ coder: NSCoder) {
        let state = gridState
        state.columns = (coder.decodeObject(forKey: "NSGrid_columns") as? [Any] ?? []).compactMap { $0 as? NSGridColumn }
        state.rows = (coder.decodeObject(forKey: "NSGrid_rows") as? [Any] ?? []).compactMap { $0 as? NSGridRow }
        for track in state.rows.map(\.trackState) + state.columns.map(\.trackState) { track.grid = self }
        // Every row has a cell for each column.
        state.cells = state.rows.map { row in
            let cells = row.trackState.archivedCells.prefix(state.columns.count)
            row.trackState.archivedCells = []
            return cells + (cells.count..<max(cells.count, state.columns.count)).map { _ in NSGridCell() }
        }
        for cell in state.cells.joined() { cell.cellState.grid = self }
        state.xPlacement = coder.placement("NSGrid_xPlacement")
        state.yPlacement = coder.placement("NSGrid_yPlacement")
        state.rowAlignment = NSGridRow.Alignment(rawValue: coder.decodeInteger(forKey: "NSGrid_alignment")) ?? .none
        state.rowSpacing = CGFloat(coder.decodeDouble(forKey: "NSGrid_rowSpacing"))
        state.columnSpacing = CGFloat(coder.decodeDouble(forKey: "NSGrid_columnSpacing"))
        needsLayout = true
    }

    /// Writes what a grid view adds to a view.
    @nonobjc final func writeGridViewState(_ coder: NSCoder) {
        coder.encode(gridState.rows, forKey: "NSGrid_rows")
        coder.encode(gridState.columns, forKey: "NSGrid_columns")
        coder.encode(xPlacement.rawValue, forKey: "NSGrid_xPlacement")
        coder.encode(yPlacement.rawValue, forKey: "NSGrid_yPlacement")
        coder.encode(rowAlignment.rawValue, forKey: "NSGrid_alignment")
        coder.encode(Double(rowSpacing), forKey: "NSGrid_rowSpacing")
        coder.encode(Double(columnSpacing), forKey: "NSGrid_columnSpacing")
    }
}

private extension NSCoder {
    func placement(_ key: String) -> NSGridCell.Placement { NSGridCell.Placement(rawValue: decodeInteger(forKey: key)) ?? .inherited }
}

extension GridTrackState {
    /// Reads a row's or a column's size, placement and padding, whose keys differ.
    func read(_ coder: NSCoder, size: String, placement key: String, before first: String, after last: String) {
        if let value = coder.archivedNumber(size) { self.size = CGFloat(value) }
        placement = coder.placement(key)
        before = CGFloat(coder.decodeDouble(forKey: first))
        after = CGFloat(coder.decodeDouble(forKey: last))
        hidden = coder.decodeBool(forKey: "NSGrid_hidden")
    }

    /// Writes what `read` reads.
    func write(_ coder: NSCoder, size: String, placement key: String, before first: String, after last: String) {
        coder.encodeReference(grid, forKey: "NSGrid_owningGrid")
        coder.encode(Double(self.size), forKey: size)
        coder.encode(placement.rawValue, forKey: key)
        coder.encode(Double(before), forKey: first)
        coder.encode(Double(after), forKey: last)
        coder.encode(hidden, forKey: "NSGrid_hidden")
    }
}

extension NSGridRow {
    /// The row's settings and its cells.
    func read(_ coder: NSCoder) {
        trackState.read(coder, size: "NSGrid_height", placement: "NSGrid_yPlacement", before: "NSGrid_topPadding", after: "NSGrid_bottomPadding")
        trackState.rowAlignment = NSGridRow.Alignment(rawValue: coder.decodeInteger(forKey: "NSGrid_alignment")) ?? .inherited
        trackState.archivedCells = (coder.decodeObject(forKey: "NSGrid_cells") as? [Any] ?? []).compactMap { $0 as? NSGridCell }
    }

    func write(_ coder: NSCoder) {
        trackState.write(coder, size: "NSGrid_height", placement: "NSGrid_yPlacement", before: "NSGrid_topPadding", after: "NSGrid_bottomPadding")
        coder.encode(rowAlignment.rawValue, forKey: "NSGrid_alignment")
        if let state = gridView?.gridState, let index = state.rows.firstIndex(where: { $0 === self }) { coder.encode(state.cells[index], forKey: "NSGrid_cells") }
    }
}

extension NSGridColumn {
    /// The column's settings.
    func read(_ coder: NSCoder) {
        trackState.read(coder, size: "NSGrid_width", placement: "NSGrid_xPlacement", before: "NSGrid_leadingPadding", after: "NSGrid_trailingPadding")
    }

    func write(_ coder: NSCoder) {
        trackState.write(coder, size: "NSGrid_width", placement: "NSGrid_xPlacement", before: "NSGrid_leadingPadding", after: "NSGrid_trailingPadding")
    }
}

extension NSGridCell {
    /// The cell's view and placement, and the first of the merged cells it is one of, which may be itself.
    func read(_ coder: NSCoder) {
        cellState.content = coder.decodeObject(forKey: "NSGrid_content") as? NSView
        cellState.xPlacement = coder.placement("NSGrid_xPlacement")
        cellState.yPlacement = coder.placement("NSGrid_yPlacement")
        cellState.rowAlignment = NSGridRow.Alignment(rawValue: coder.decodeInteger(forKey: "NSGrid_alignment")) ?? .inherited
        if let head = coder.decodeObject(forKey: "NSGrid_mergeHead") as? NSGridCell, head !== self { cellState.head = head }
    }

    func write(_ coder: NSCoder) {
        coder.encodeReference(row, forKey: "NSGrid_owningRow")
        coder.encodeReference(column, forKey: "NSGrid_owningColumn")
        coder.encodePresent(cellState.content, forKey: "NSGrid_content")
        coder.encode(xPlacement.rawValue, forKey: "NSGrid_xPlacement")
        coder.encode(yPlacement.rawValue, forKey: "NSGrid_yPlacement")
        coder.encode(rowAlignment.rawValue, forKey: "NSGrid_alignment")
        let merged = cellState.grid?.gridState.cells.joined().contains { $0.cellState.head === self } == true
        if let head = cellState.head ?? (merged ? self : nil) { coder.encodeReference(head, forKey: "NSGrid_mergeHead") }
    }
}
#endif
