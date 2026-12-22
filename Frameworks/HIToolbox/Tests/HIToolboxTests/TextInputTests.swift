import CoreFoundation
import HIToolbox
import HIToolboxHeaders
import Testing

// Text Input Sources and the Text Services Manager's document properties
// through the C interface, on every platform the package builds.

private func text(_ string: CFString?) -> String? {
    guard let string else { return nil }
    var buffer = [CChar](repeating: 0, count: 256)
    guard CFStringGetCString(string, &buffer, buffer.count, CFStringBuiltInEncodings.UTF8.rawValue) else { return nil }
    return String(cString: buffer)
}

private func property(_ source: TISInputSource, _ key: CFString) -> UnsafeMutableRawPointer? {
    TISGetInputSourceProperty(source, key)
}

@Test func currentKeyboardSourceIsTheUSLayout() throws {
    let source = try #require(TISCopyCurrentKeyboardInputSource()?.takeRetainedValue())
    #expect(CFGetTypeID(source) == TISInputSourceGetTypeID())
    let identifier = try #require(property(source, kTISPropertyInputSourceID))
    #expect(text(Unmanaged<CFString>.fromOpaque(identifier).takeUnretainedValue()) == "com.apple.keylayout.US")
    let selected = try #require(property(source, kTISPropertyInputSourceIsSelected))
    #expect(CFBooleanGetValue(Unmanaged<CFBoolean>.fromOpaque(selected).takeUnretainedValue()))
    let layout = try #require(property(source, kTISPropertyUnicodeKeyLayoutData))
    #expect(CFDataGetLength(Unmanaged<CFData>.fromOpaque(layout).takeUnretainedValue()) > 0)
    #expect(text(kTISPropertyInputSourceIsEnabled) == "TSMInputSourcePropertyIsEnabled")
    let again = try #require(TISCopyCurrentASCIICapableKeyboardLayoutInputSource()?.takeRetainedValue())
    #expect(CFEqual(source, again))
}

@Test func inputSourceRequestsAnswerAsTheSystemDoes() throws {
    let source = try #require(TISCopyCurrentKeyboardInputSource()?.takeRetainedValue())
    #expect(TISSelectInputSource(source) == 0)
    #expect(TISEnableInputSource(source) == 0)
    #expect(TISDeselectInputSource(source) == -50)
    #expect(TISSelectInputSource(nil) == -50)
    #expect(TISEnableInputSource(nil) == 0)
    #expect(TISDisableInputSource(nil) == -50)
    #expect(TISSetInputMethodKeyboardLayoutOverride(nil) == -50)
    #expect(TISSetInputMethodKeyboardLayoutOverride(source) == 0)
    #expect(TISCopyInputMethodKeyboardLayoutOverride() == nil)
    #expect(TISRegisterInputSource(nil) == 0)
    let list = try #require(TISCreateInputSourceList(nil, false)?.takeRetainedValue())
    #expect(CFArrayGetCount(list) == 1)
    let ascii = try #require(TISCreateASCIICapableInputSourceList()?.takeRetainedValue())
    #expect(CFArrayGetCount(ascii) == 1)
    let language = CFStringCreateWithCString(nil, "fr", CFStringBuiltInEncodings.UTF8.rawValue)
    let french = try #require(TISCopyInputSourceForLanguage(language)?.takeRetainedValue())
    #expect(CFEqual(french, source))
}

@Test func applicationDocumentKeepsProperties() {
    var bytes: [UInt8] = [1, 2, 3, 4, 5, 6, 7, 8]
    var out = [UInt8](repeating: 0, count: 8)
    var size: UInt32 = 0
    let tag = UInt32(0x7473_7433) // 'tst3'
    #expect(TSMGetActiveDocument() == nil)
    #expect(TSMGetDocumentProperty(nil, tag, 8, &size, &out) == -2528)
    #expect(TSMSetDocumentProperty(nil, tag, 8, &bytes) == 0)
    #expect(TSMGetDocumentProperty(nil, tag, 4, &size, &out) == 0)
    #expect(size == 8 && out[3] == 4 && out[4] == 0)
    #expect(TSMRemoveDocumentProperty(nil, tag) == 0)
    #expect(TSMGetDocumentProperty(nil, tag, 8, &size, &out) == -2528)
    #expect(GetApplicationTextEncoding() == 0)
}
