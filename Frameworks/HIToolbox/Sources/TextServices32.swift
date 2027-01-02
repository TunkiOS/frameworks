// The Text Services Manager for the 32-bit HIToolbox off Apple platforms:
// the documents a program makes, kept by HIToolboxPrivate's
// TextServicesDocuments. There are no text service components here (no
// input methods), so the calls that list, open or talk to one report that
// there is none.

#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int16 = 0
private let parameterError: Int16 = -50
/// tsmInputMethodNotFoundErr.
private let inputMethodNotFound: Int32 = -2501
/// tsmNoOpenTSErr.
private let noOpenTextService: Int16 = -2508
/// tsmCantOpenComponentErr.
private let cannotOpenComponent: Int16 = -2509
/// tsmTextServiceNotFoundErr.
private let textServiceNotFound: Int32 = -2510
/// tsmUnsupScriptLanguageErr.
private let unsupportedScriptLanguage: Int16 = -2500
/// tsmDefaultIsNotInputMethodErr: the input source is a keyboard layout.
private let defaultIsNotInputMethod: Int32 = -2524
/// The Component Manager's badComponentInstance.
private let badComponentInstance = Int32(bitPattern: 0x8000_8001)

/// The language text services work in: Roman script, English.
nonisolated(unsafe) private var serviceLanguage = ScriptLanguageRecord(fScript: 0, fLanguage: 0)

private func identifier(_ document: TSMDocumentID?) -> UInt { UInt(bitPattern: document) }

private func status(_ work: () throws(TextServicesError) -> Void) -> Int16 {
    do throws(TextServicesError) {
        try work()
        return noError
    } catch {
        return Int16(truncatingIfNeeded: error.status)
    }
}

// MARK: Documents

/// NewTSMDocument: a document with the interface types it supports and a
/// reference constant. No input method is opened for it, there being
/// none.
@c(NewTSMDocument)
public func newTSMDocument(_ count: Int16, _ interfaces: UnsafeMutablePointer<UInt32>?,
                           _ output: UnsafeMutablePointer<TSMDocumentID?>?, _ refCon: SRefCon?) -> Int16 {
    guard let output else { return parameterError }
    let types = interfaces.map { list in (0 ..< max(Int(count), 0)).map { FourCharCode(rawValue: list[$0]) } } ?? []
    let made = TextServicesDocuments.make(interfaces: types, refCon: Int(bitPattern: refCon))
    output.pointee = TSMDocumentID(bitPattern: made)
    return noError
}

/// DeleteTSMDocument: the document is gone and its identifier invalid.
@c(DeleteTSMDocument)
public func deleteTSMDocument(_ document: TSMDocumentID?) -> Int16 {
    status { () throws(TextServicesError) in try TextServicesDocuments.delete(identifier(document)) }
}

/// ActivateTSMDocument: this document is the active one, and no other.
@c(ActivateTSMDocument)
public func activateTSMDocument(_ document: TSMDocumentID?) -> Int16 {
    status { () throws(TextServicesError) in try TextServicesDocuments.activate(identifier(document)) }
}

/// DeactivateTSMDocument: the document is no longer active.
@c(DeactivateTSMDocument)
public func deactivateTSMDocument(_ document: TSMDocumentID?) -> Int16 {
    status { () throws(TextServicesError) in try TextServicesDocuments.deactivate(identifier(document)) }
}

/// FixTSMDocument: confirms text being composed, of which there is none.
@c(FixTSMDocument)
public func fixTSMDocument(_ document: TSMDocumentID?) -> Int16 {
    status { () throws(TextServicesError) in
        guard document != nil else { throw .invalidDocument }
        _ = try TextServicesDocuments.document(identifier(document))
    }
}

/// UseInputWindow: whether a document's input goes through the floating
/// input window; a null document means all of them, which changes
/// nothing here.
@c(UseInputWindow)
public func useInputWindow(_ document: TSMDocumentID?, _ useWindow: UInt8) -> Int16 {
    guard document != nil else { return noError }
    return status { () throws(TextServicesError) in
        try TextServicesDocuments.useInputWindow(identifier(document), useWindow != 0)
    }
}

/// TSMSetInlineInputRegion: where a document's inline input is; with no
/// input method to track the mouse over it, nothing is kept.
@c(TSMSetInlineInputRegion)
public func tsmSetInlineInputRegion(_ document: TSMDocumentID?, _ window: WindowRef?, _ region: RgnHandle?) -> Int32 {
    do throws(TextServicesError) {
        guard document != nil else { throw .invalidDocument }
        _ = try TextServicesDocuments.document(identifier(document))
        return 0
    } catch {
        return error.status
    }
}

// MARK: Text services

/// GetServiceList: the text service components for some interface types:
/// an empty list, in the handle given or a new one.
@c(GetServiceList)
public func getServiceList(_ count: Int16, _ interfaces: UnsafePointer<UInt32>?,
                           _ output: UnsafeMutablePointer<TextServiceListHandle?>?, _ seed: UnsafeMutablePointer<Int32>?) -> Int16 {
    guard let output else { return parameterError }
    let size = MemoryLayout<TextServiceList>.size
    let handle: Handle?
    if let given = output.pointee {
        handle = Handle(OpaquePointer(given))
        SetHandleSize(handle, size)
    } else {
        handle = NewHandle(size)
    }
    guard let handle, let start = handle.pointee else { return -108 }
    UnsafeMutableRawPointer(start).initializeMemory(as: UInt8.self, repeating: 0, count: size)
    output.pointee = TextServiceListHandle(OpaquePointer(handle))
    seed?.pointee = 0
    return noError
}

/// OpenTextService: no component can be opened.
@c(OpenTextService)
public func openTextService(_ document: TSMDocumentID?, _ component: Component?,
                            _ instance: UnsafeMutablePointer<ComponentInstance?>?) -> Int16 {
    instance?.pointee = nil
    return cannotOpenComponent
}

/// CloseTextService: no text service is open.
@c(CloseTextService)
public func closeTextService(_ document: TSMDocumentID?, _ instance: ComponentInstance?) -> Int16 { noOpenTextService }

/// GetDefaultInputMethod: the input source is a keyboard layout, not an
/// input method.
@c(GetDefaultInputMethod)
public func getDefaultInputMethod(_ component: UnsafeMutablePointer<Component?>?, _ language: UnsafeMutablePointer<ScriptLanguageRecord>?) -> Int16 {
    component?.pointee = nil
    return Int16(truncatingIfNeeded: defaultIsNotInputMethod)
}

/// SetDefaultInputMethod: there is no such input method.
@c(SetDefaultInputMethod)
public func setDefaultInputMethod(_ component: Component?, _ language: UnsafeMutablePointer<ScriptLanguageRecord>?) -> Int16 {
    Int16(truncatingIfNeeded: inputMethodNotFound)
}

@c(GetDefaultInputMethodOfClass)
public func getDefaultInputMethodOfClass(_ component: UnsafeMutablePointer<Component?>?,
                                         _ language: UnsafeMutablePointer<ScriptLanguageRecord>?, _ serviceClass: UInt32) -> Int32 {
    component?.pointee = nil
    return defaultIsNotInputMethod
}

@c(SetDefaultInputMethodOfClass)
public func setDefaultInputMethodOfClass(_ component: Component?, _ language: UnsafeMutablePointer<ScriptLanguageRecord>?,
                                         _ serviceClass: UInt32) -> Int32 {
    inputMethodNotFound
}

/// GetTextServiceLanguage: the script and language text services work in.
@c(GetTextServiceLanguage)
public func getTextServiceLanguage(_ language: UnsafeMutablePointer<ScriptLanguageRecord>?) -> Int16 {
    guard let language else { return parameterError }
    language.pointee = serviceLanguage
    return noError
}

/// SetTextServiceLanguage: kept; only the Roman script has a keyboard
/// here.
@c(SetTextServiceLanguage)
public func setTextServiceLanguage(_ language: UnsafeMutablePointer<ScriptLanguageRecord>?) -> Int16 {
    guard let language else { return parameterError }
    guard language.pointee.fScript == 0 else { return unsupportedScriptLanguage }
    serviceLanguage = language.pointee
    return noError
}

@c(SelectTextService)
public func selectTextService(_ component: Component?) -> Int32 { textServiceNotFound }

@c(DeselectTextService)
public func deselectTextService(_ component: Component?) -> Int32 { textServiceNotFound }

@c(IsTextServiceSelected)
public func isTextServiceSelected(_ component: Component?) -> UInt8 { 0 }

/// TSMCopyInputMethodEnabledInputModes: no input method has modes.
@c(TSMCopyInputMethodEnabledInputModes)
public func tsmCopyInputMethodEnabledInputModes(_ component: Component?, _ modes: UnsafeMutablePointer<UnsafeRawPointer?>?) -> UInt8 {
    modes?.pointee = nil
    return 0
}

@c(TSMSelectInputMode)
public func tsmSelectInputMode(_ component: Component?, _ mode: UnsafeRawPointer?) -> Int32 { inputMethodNotFound }

/// TSMInputModePaletteLoadButtons: there is no input mode palette.
@c(TSMInputModePaletteLoadButtons)
public func tsmInputModePaletteLoadButtons(_ buttons: UnsafeRawPointer?) {}

/// TSMInputModePaletteUpdateButtons: there is no input mode palette.
@c(TSMInputModePaletteUpdateButtons)
public func tsmInputModePaletteUpdateButtons(_ buttons: UnsafeRawPointer?) {}

// MARK: Calls to a text service component

// No text service component can be opened, so no instance is a valid one.

@c(InitiateTextService)
public func initiateTextService(_ instance: ComponentInstance?) -> Int32 { badComponentInstance }

@c(TerminateTextService)
public func terminateTextService(_ instance: ComponentInstance?) -> Int32 { badComponentInstance }

@c(ActivateTextService)
public func activateTextService(_ instance: ComponentInstance?) -> Int32 { badComponentInstance }

@c(DeactivateTextService)
public func deactivateTextService(_ instance: ComponentInstance?) -> Int32 { badComponentInstance }

@c(GetTextServiceMenu)
public func getTextServiceMenu(_ instance: ComponentInstance?, _ menu: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    badComponentInstance
}

@c(TextServiceEventRef)
public func textServiceEventRef(_ instance: ComponentInstance?, _ event: EventRef?) -> Int32 { badComponentInstance }

@c(HidePaletteWindows)
public func hidePaletteWindows(_ instance: ComponentInstance?) -> Int32 { badComponentInstance }

@c(GetTextServiceProperty)
public func getTextServiceProperty(_ instance: ComponentInstance?, _ tag: UInt32,
                                   _ value: UnsafeMutablePointer<TextServicePropertyValue?>?) -> Int32 {
    badComponentInstance
}

@c(SetTextServiceProperty)
public func setTextServiceProperty(_ instance: ComponentInstance?, _ tag: UInt32, _ value: TextServicePropertyValue?) -> Int32 {
    badComponentInstance
}

@c(CopyTextServiceInputModeList)
public func copyTextServiceInputModeList(_ instance: ComponentInstance?, _ modes: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    badComponentInstance
}

@c(GetScriptLanguageSupport)
public func getScriptLanguageSupport(_ instance: ComponentInstance?, _ scripts: UnsafeMutableRawPointer?) -> Int32 { badComponentInstance }

@c(FixTextService)
public func fixTextService(_ instance: ComponentInstance?) -> Int32 { badComponentInstance }

@c(InputModePaletteItemHit)
public func inputModePaletteItemHit(_ instance: ComponentInstance?, _ item: UInt32, _ state: UInt32) -> Int32 { badComponentInstance }

@c(GetInputModePaletteMenu)
public func getInputModePaletteMenu(_ instance: ComponentInstance?, _ item: UInt32, _ menu: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    badComponentInstance
}

// MARK: Text input events

/// The text a text input event carries, UTF-16.
private func text(of event: OpaquePointer?) -> String? {
    let name: UInt32 = 0x7473_7478, type: UInt32 = 0x7574_7874          // kEventParamTextInputSendText, 'utxt'
    var size: UInt = 0
    guard getEventParameter(event, name, type, nil, 0, &size, nil) == 0, size >= 2 else { return nil }
    var units = [UInt16](repeating: 0, count: Int(size) / 2)
    guard getEventParameter(event, name, type, nil, UInt(units.count * 2), nil, &units) == 0 else { return nil }
    return String(decoding: units, as: UTF16.self)
}

/// SendTextInputEvent: to the user's focus. There are no Apple events to
/// try next, so text that no handler takes becomes the original Event
/// Manager's key events at once, one for each Mac Roman character.
@c(SendTextInputEvent)
public func sendTextInputEvent(_ event: OpaquePointer?) -> Int32 {
    let eventClass = eventClass(event)
    guard eventClass == 0x7465_7874 || eventClass == 0x7464_6163 else { return Int32(parameterError) }  // 'text', 'tdac'
    let status = sendEvent(event, getUserFocusEventTarget())
    let kind = eventKind(event)
    guard status == -9874, eventClass == 0x7465_7874, kind == 2 || kind == 7,      // eventNotHandledErr; text from a key, or plain text
          let characters = text(of: event).flatMap(MacRoman.encode) else { return status }
    for character in characters { _ = postEvent(3, UInt32(character)) }            // keyDown
    return 0
}
// MARK: Apple events from a text service component

/// SendAEFromTSMComponent: sends an Apple event as AESend does, which the reference says it wraps. It would add
/// the reference constant of the TSM document that the event's server instance belongs to; no document has a
/// text service component here, so nothing is added.
@c(SendAEFromTSMComponent)
public func sendAEFromTSMComponent(_ event: UnsafePointer<AppleEvent>?, _ reply: UnsafeMutablePointer<AppleEvent>?, _ mode: Int32,
                                   _ priority: Int16, _ timeout: Int32, _ idle: UnsafeRawPointer?, _ filter: UnsafeRawPointer?) -> Int16 {
    sendAppleEvent(event, reply, mode, priority, timeout, idle, filter)
}
#endif
