#include <Carbon/Carbon.h>
#include <assert.h>
#include <stdio.h>

int main(void) {
    TISInputSourceRef source = TISCopyCurrentASCIICapableKeyboardLayoutInputSource();
    assert(source && CFGetTypeID(source) == TISInputSourceGetTypeID());
    assert(TISInputSourceGetTypeID() != CFDictionaryGetTypeID());
    TISInputSourceRef sameSource = TISCopyCurrentASCIICapableKeyboardLayoutInputSource();
    assert(sameSource && CFEqual(sameSource, source));
    CFRelease(sameSource);
    CFStringRef identifier = TISGetInputSourceProperty(source, kTISPropertyInputSourceID);
    assert(identifier && CFGetTypeID(identifier) == CFStringGetTypeID());
    assert(CFEqual(TISGetInputSourceProperty(source, kTISPropertyInputSourceType), kTISTypeKeyboardLayout));
    assert(CFBooleanGetValue(TISGetInputSourceProperty(source, kTISPropertyInputSourceIsASCIICapable)));
    CFStringRef keys[] = { kTISPropertyInputSourceID };
    CFStringRef values[] = { identifier };
    CFDictionaryRef filter = CFDictionaryCreate(NULL, (const void **)keys, (const void **)values, 1,
                                               &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CFArrayRef matches = TISCreateInputSourceList(filter, false);
    assert(matches && CFArrayGetCount(matches) >= 1);
    CFRelease(matches);
    CFRelease(filter);

    assert(CFEqual(kTISNotifySelectedKeyboardInputSourceChanged,
                   CFSTR("com.apple.Carbon.TISNotifySelectedKeyboardInputSourceChanged")));
    // The running machine may have a different ASCII-capable keyboard selected.
    // Validate the U.S. mappings using the explicit U.S. layout ID.
    CFStringRef usID = CFSTR("com.apple.keylayout.US");
    filter = CFDictionaryCreate(NULL, (const void **)keys, (const void **)&usID, 1,
                                &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    matches = TISCreateInputSourceList(filter, true);
    assert(matches && CFArrayGetCount(matches) >= 1);
    TISInputSourceRef usSource = (TISInputSourceRef)CFArrayGetValueAtIndex(matches, 0);
    CFDataRef data = TISGetInputSourceProperty(usSource, kTISPropertyUnicodeKeyLayoutData);
    assert(data && CFGetTypeID(data) == CFDataGetTypeID());
    const UCKeyboardLayout *layout = (const UCKeyboardLayout *)CFDataGetBytePtr(data);
    for (UInt32 modifiers = 0; modifiers <= 2; modifiers += 2) {
        UInt32 state = 0;
        UniChar chars[4];
        UniCharCount count = 0;
        assert(UCKeyTranslate(layout, 0, kUCKeyActionDown, modifiers, 40, kUCKeyTranslateNoDeadKeysMask,
                              &state, 4, &count, chars) == noErr);
        assert(count == 1 && chars[0] == (modifiers ? 'A' : 'a'));
    }
    CFRelease(matches);
    CFRelease(filter);

    // Observed answers of the system's Text Input Sources on macOS 27.0.
    CFStringRef typeName = CFCopyTypeIDDescription(TISInputSourceGetTypeID());
    assert(CFEqual(typeName, CFSTR("TSMInputSource")));
    CFRelease(typeName);
    assert(CFEqual(kTISPropertyInputSourceIsEnabled, CFSTR("TSMInputSourcePropertyIsEnabled")));
    assert(CFEqual(kTISPropertyLocalizedName, CFSTR("TSMInputSourcePropertyLocalizedName")));
    TISInputSourceRef current = TISCopyCurrentKeyboardInputSource();
    assert(current && CFBooleanGetValue(TISGetInputSourceProperty(current, kTISPropertyInputSourceIsSelected)));
    assert(TISGetInputSourceProperty(current, CFSTR("NoSuchProperty")) == NULL);
    assert(TISGetInputSourceProperty(NULL, kTISPropertyInputSourceID) == NULL);
    assert(TISSelectInputSource(current) == noErr);
    assert(TISEnableInputSource(current) == noErr);
    assert(TISDeselectInputSource(current) == paramErr);
    assert(TISSelectInputSource(NULL) == paramErr);
    assert(TISEnableInputSource(NULL) == noErr);
    assert(TISDisableInputSource(NULL) == paramErr);
    assert(TISDeselectInputSource(NULL) == paramErr);
    assert(TISSetInputMethodKeyboardLayoutOverride(NULL) == paramErr);
    assert(TISRegisterInputSource(NULL) == noErr);
    assert(TISCopyInputSourceForLanguage(NULL) == NULL);
    assert(TISCopyInputSourceForLanguage(CFSTR("")) == NULL);
    if (CFEqual(TISGetInputSourceProperty(current, kTISPropertyInputSourceType), kTISTypeKeyboardLayout)) {
        // A layout is selected, so the override is accepted and dropped.
        assert(TISSetInputMethodKeyboardLayoutOverride(current) == noErr);
        assert(TISCopyInputMethodKeyboardLayoutOverride() == NULL);
    }
    CFStringRef bogus = CFSTR("NoSuchProperty");
    filter = CFDictionaryCreate(NULL, (const void **)&bogus, (const void **)&bogus, 1,
                                &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    assert(TISCreateInputSourceList(filter, true) == NULL);
    CFRelease(filter);
    CFStringRef languagesKey = kTISPropertyInputSourceLanguages;
    filter = CFDictionaryCreate(NULL, (const void **)&languagesKey, (const void **)&bogus, 1,
                                &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CFArrayRef unfiltered = TISCreateInputSourceList(filter, false), enabled = TISCreateInputSourceList(NULL, false);
    assert(unfiltered && enabled && CFArrayGetCount(unfiltered) == CFArrayGetCount(enabled));
    CFRelease(unfiltered);
    CFRelease(enabled);
    CFRelease(filter);
    CFRelease(current);

    // The application's default Text Services Manager document.
    assert(TSMGetActiveDocument() == NULL);
    UInt8 bytes[8] = { 1, 2, 3, 4, 5, 6, 7, 8 }, out[8] = { 0 };
    UInt32 size = 0;
    assert(TSMGetDocumentProperty(NULL, 'tst1', sizeof out, &size, out) == tsmDocPropertyNotFoundErr);
    assert(TSMSetDocumentProperty(NULL, 'tst1', sizeof bytes, bytes) == noErr);
    assert(TSMGetDocumentProperty(NULL, 'tst1', 0, &size, NULL) == noErr && size == 8);
    assert(TSMGetDocumentProperty(NULL, 'tst1', 4, &size, out) == noErr && size == 8 && out[3] == 4 && out[4] == 0);
    assert(TSMGetDocumentProperty(NULL, 'tst1', 0, NULL, NULL) == paramErr);
    assert(TSMSetDocumentProperty(NULL, 'tst2', 0, bytes) == noErr);
    assert(TSMGetDocumentProperty(NULL, 'tst2', sizeof out, &size, out) == noErr && size == 0);
    assert(TSMSetDocumentProperty(NULL, 'tst1', 4, NULL) == paramErr);
    assert(TSMRemoveDocumentProperty(NULL, 'tst1') == noErr);
    assert(TSMRemoveDocumentProperty(NULL, 'tst1') == noErr);
    assert(TSMGetDocumentProperty(NULL, 'tst1', sizeof out, &size, out) == tsmDocPropertyNotFoundErr);
    assert(TSMGetDocumentProperty(NULL, kUnicodeDocumentInterfaceType, sizeof out, &size, out) == noErr && size == 4);
    assert(TSMSetDocumentProperty(NULL, kUnicodeDocumentInterfaceType, 4, bytes) == paramErr);
    assert(TSMRemoveDocumentProperty(NULL, kUnicodeDocumentInterfaceType) == paramErr);
    assert(TSMGetDocumentProperty(NULL, kTSMDocumentRefconPropertyTag, sizeof out, &size, out) == noErr && size == sizeof(SRefCon));
    assert(TSMGetDocumentProperty(NULL, kTSMDocumentUnicodeInputWindowPropertyTag, sizeof out, &size, out) == noErr && size == 4);
    CFStringRef mode = (CFStringRef)out;
    size = 99;
    assert(TSMGetDocumentProperty(NULL, kTSMDocumentInputModePropertyTag, 4, &size, &mode) == paramErr);
    assert(TSMGetDocumentProperty(NULL, kTSMDocumentInputModePropertyTag, sizeof mode, &size, &mode) == noErr);
    assert(size == 99 && mode == (CFStringRef)out);
    printf("application text encoding %u\n", (unsigned)GetApplicationTextEncoding());
    CFRelease(source);
    puts("64-bit Carbon text input sources ABI passed");
    return 0;
}
