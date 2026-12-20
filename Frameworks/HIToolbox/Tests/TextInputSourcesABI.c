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
    CFRelease(source);
    puts("64-bit Carbon text input sources ABI passed");
    return 0;
}
