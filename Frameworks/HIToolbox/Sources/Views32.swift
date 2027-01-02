// The HIView calls of the 32-bit HIToolbox, off Apple platforms, that ask or
// change a view's place in the hierarchy, its state and what it is known by.
// A view is a control here, so they are the Control Manager's work with the
// HIView result codes; HIToolboxPrivate's ControlViews has what differs.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteControls
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    return body(found)
}

/// Does what a call without a result code does, for one with.
private func doing(_ view: OpaquePointer?, _ body: () -> Void) -> Int32 {
    with(view) { _ in
        body()
        return noError
    }
}

private func pointer(_ control: GraphiteControls.Control?) -> OpaquePointer? {
    control.flatMap { ControlRegistry.shared.model(of: $0) }.flatMap { OpaquePointer(bitPattern: $0.address) }
}

// MARK: The hierarchy

@c(HIViewGetSuperview)
public func viewSuperview(_ view: OpaquePointer?) -> OpaquePointer? { pointer(controlModel(view)?.control.superControl) }

@c(HIViewGetFirstSubview)
public func viewFirstSubview(_ view: OpaquePointer?) -> OpaquePointer? { pointer(controlModel(view)?.control.subviews.first) }

@c(HIViewGetLastSubview)
public func viewLastSubview(_ view: OpaquePointer?) -> OpaquePointer? { pointer(controlModel(view)?.control.subviews.last) }

@c(HIViewGetNextView)
public func viewNext(_ view: OpaquePointer?) -> OpaquePointer? { pointer(controlModel(view)?.control.nextView) }

@c(HIViewGetPreviousView)
public func viewPrevious(_ view: OpaquePointer?) -> OpaquePointer? { pointer(controlModel(view)?.control.previousView) }

@c(HIViewCountSubviews)
public func viewSubviewCount(_ view: OpaquePointer?) -> Int { controlModel(view)?.control.subControls.count ?? 0 }

@c(HIViewGetIndexedSubview)
public func viewSubview(_ view: OpaquePointer?, _ index: Int, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(view) { found in
        guard let output, let subview = found.control.subview(at: index) else { return parameterError }
        output.pointee = pointer(subview)
        return noError
    }
}

@c(HIViewFindByID)
public func viewFind(_ view: OpaquePointer?, _ identifier: HIToolboxHeaders.ControlID, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(view) { found in
        guard let output else { return parameterError }
        output.pointee = pointer(found.control.view(signature: identifier.signature, id: identifier.id))
        return output.pointee == nil ? ViewStatus.notFound : noError
    }
}

@c(HIViewGetWindow)
public func viewWindow(_ view: OpaquePointer?) -> OpaquePointer? { getControlOwner(view) }

@c(HIViewIsValid)
public func viewIsValid(_ view: OpaquePointer?) -> UInt8 { isValidControlHandle(view) }

// MARK: What it is known by

@c(HIViewSetID)
public func setViewID(_ view: OpaquePointer?, _ identifier: HIToolboxHeaders.ControlID) -> Int32 {
    with(view) { found in
        found.control.identifier = (GraphiteCore.FourCharCode(rawValue: identifier.signature), identifier.id)
        return noError
    }
}

@c(HIViewGetID)
public func viewID(_ view: OpaquePointer?, _ output: UnsafeMutableRawPointer?) -> Int32 { with(view) { _ in getControlID(view, output) } }

@c(HIViewSetCommandID)
public func setViewCommandID(_ view: OpaquePointer?, _ command: UInt32) -> Int32 { with(view) { _ in setControlCommandID(view, command) } }

@c(HIViewGetCommandID)
public func viewCommandID(_ view: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(view) { _ in getControlCommandID(view, output) }
}

@c(HIViewGetKind)
public func viewKind(_ view: OpaquePointer?, _ output: UnsafeMutableRawPointer?) -> Int32 { with(view) { _ in getControlKind(view, output) } }

@c(HIViewGetEventTarget)
public func viewEventTarget(_ view: OpaquePointer?) -> OpaquePointer? { getControlEventTarget(view) }

@c(HIViewGetAttributes)
public func viewAttributes(_ view: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(view) { found in
        guard let output else { return parameterError }
        output.pointee = found.viewAttributes
        return noError
    }
}

/// HIViewChangeAttributes: the attributes are kept; nothing here sends a
/// view's command to the focus for one yet.
@c(HIViewChangeAttributes)
public func changeViewAttributes(_ view: OpaquePointer?, _ set: UInt32, _ clear: UInt32) -> Int32 {
    with(view) { $0.changeViewAttributes(set: set, clear: clear) ? noError : parameterError }
}

// MARK: Grow boxes

/// kControlKindHIGrowBoxView, 'grow'.
private let growBoxKind: UInt32 = 0x6772_6F77

/// HIGrowBoxViewIsTransparent: whether a grow box view draws its lines over what is under it. A window's frame
/// draws its grow box here and no view is one, so no view is transparent.
@c(HIGrowBoxViewIsTransparent)
public func growBoxViewIsTransparent(_ view: OpaquePointer?) -> UInt8 { 0 }

/// HIGrowBoxViewSetTransparent: a view that isn't a grow box view is a parameter error, and none is one here.
@c(HIGrowBoxViewSetTransparent)
public func setGrowBoxViewTransparent(_ view: OpaquePointer?, _ transparent: UInt8) -> Int32 {
    with(view) { $0.kindCodes.kind == growBoxKind ? noError : parameterError }
}

// MARK: Theme text

/// HIViewGetThemeTextInfo: how a view draws a part's text, as a record the theme's text calls take.
///
/// QUIRK: Mac OS X 10.5.8 answered paramErr for each of its own controls and for a program's, whichever part and
/// version were asked for, and the no-view error for no view. Observed through the public call; pinned by
/// "HIViewGetThemeTextInfo" in Tests/Load32.c. Leaving the record as it was is our own choice.
@c(HIViewGetThemeTextInfo)
public func viewThemeTextInfo(_ view: OpaquePointer?, _ part: Int16, _ version: UInt32, _ output: UnsafeMutableRawPointer?) -> Int32 {
    with(view) { _ in parameterError }
}

// MARK: State

@c(HIViewSetVisible)
public func setViewVisible(_ view: OpaquePointer?, _ visible: UInt8) -> Int32 { with(view) { _ in Int32(setControlVisibility(view, visible, 1)) } }

@c(HIViewIsVisible)
public func viewIsVisible(_ view: OpaquePointer?) -> UInt8 { viewWindow(view) == nil ? 0 : isControlVisible(view) }

@c(HIViewIsLatentlyVisible)
public func viewIsLatentlyVisible(_ view: OpaquePointer?) -> UInt8 { controlModel(view)?.control.isVisible == true ? 1 : 0 }

@c(HIViewSetEnabled)
public func setViewEnabled(_ view: OpaquePointer?, _ enabled: UInt8) -> Int32 {
    with(view) { _ in enabled != 0 ? enableControl(view) : disableControl(view) }
}

@c(HIViewIsEnabled)
public func viewIsEnabled(_ view: OpaquePointer?, _ latent: UnsafeMutablePointer<UInt8>?) -> UInt8 {
    let control = controlModel(view)?.control
    latent?.pointee = control?.isLatentlyEnabled == true ? 1 : 0
    return control?.isEnabledInHierarchy == true ? 1 : 0
}

@c(HIViewSetActivated)
public func setViewActivated(_ view: OpaquePointer?, _ active: UInt8) -> Int32 {
    with(view) { _ in Int32(active != 0 ? activateControl(view) : deactivateControl(view)) }
}

@c(HIViewIsActive)
public func viewIsActive(_ view: OpaquePointer?, _ latent: UnsafeMutablePointer<UInt8>?) -> UInt8 {
    let control = controlModel(view)?.control
    latent?.pointee = control?.isLatentlyActive == true ? 1 : 0
    return control?.isActiveInHierarchy == true ? 1 : 0
}

@c(HIViewSetHilite)
public func setViewHilite(_ view: OpaquePointer?, _ part: Int16) -> Int32 {
    with(view) { found in
        found.setViewHilite(part)
        redrawControl(found)
        return noError
    }
}

@c(HIViewGetFocusPart)
public func viewFocusPart(_ view: OpaquePointer?, _ output: UnsafeMutablePointer<Int16>?) -> Int32 {
    with(view) { found in
        guard let output else { return parameterError }
        output.pointee = found.control.focusedPart.rawValue
        return noError
    }
}

@c(HIViewSubtreeContainsFocus)
public func viewContainsFocus(_ view: OpaquePointer?) -> UInt8 {
    guard let found = controlModel(view), let focus = ControlRegistry.shared.focus(of: found.window) else { return 0 }
    return found.control.contains(focus.control) ? 1 : 0
}

// MARK: Values

@c(HIViewGetValue)
public func viewValue(_ view: OpaquePointer?) -> Int32 { getControl32BitValue(view) }

@c(HIViewSetValue)
public func setViewValue(_ view: OpaquePointer?, _ value: Int32) -> Int32 { doing(view) { setControl32BitValue(view, value) } }

@c(HIViewGetMinimum)
public func viewMinimum(_ view: OpaquePointer?) -> Int32 { getControl32BitMinimum(view) }

@c(HIViewSetMinimum)
public func setViewMinimum(_ view: OpaquePointer?, _ minimum: Int32) -> Int32 { doing(view) { setControl32BitMinimum(view, minimum) } }

@c(HIViewGetMaximum)
public func viewMaximum(_ view: OpaquePointer?) -> Int32 { getControl32BitMaximum(view) }

@c(HIViewSetMaximum)
public func setViewMaximum(_ view: OpaquePointer?, _ maximum: Int32) -> Int32 { doing(view) { setControl32BitMaximum(view, maximum) } }

@c(HIViewGetViewSize)
public func viewViewSize(_ view: OpaquePointer?) -> Int32 { getControlViewSize(view) }

@c(HIViewSetViewSize)
public func setViewViewSize(_ view: OpaquePointer?, _ size: Int32) -> Int32 { doing(view) { setControlViewSize(view, size) } }

// MARK: Text

/// HIViewSetText: the text of a view that has one, or else its title.
@c(HIViewSetText)
public func setViewText(_ view: OpaquePointer?, _ text: UnsafeRawPointer?) -> Int32 {
    with(view) { _ in
        guard var text else { return parameterError }
        let status = setControlData(view, 0, ControlDataTag.cfString, MemoryLayout<UInt>.size, &text)
        if status == 0 {
            if let found = controlModel(view) { redrawControl(found) }
            return noError
        }
        return setControlTitleWithCFString(view, text)
    }
}

/// HIViewCopyText: that text, which the caller releases.
@c(HIViewCopyText)
public func copyViewText(_ view: OpaquePointer?) -> UnsafeMutableRawPointer? {
    guard controlModel(view) != nil else { return nil }
    var text: UnsafeMutableRawPointer?
    if getControlData(view, 0, ControlDataTag.cfString, MemoryLayout<UInt>.size, &text, nil) == 0 { return text }
    guard copyControlTitleAsCFString(view, &text) == noError else { return nil }
    return text
}
#endif
