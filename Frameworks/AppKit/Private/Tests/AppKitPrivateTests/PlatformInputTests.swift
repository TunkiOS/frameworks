import Testing
@testable import AppKitPrivate

// The HID usages are those of the USB HID Usage Tables' Keyboard/Keypad page; the virtual key codes are the SDK's
// kVK_ constants in Events.h; the function-key characters and modifier flags are NSEvent.h's.
@Suite("HID key map") struct HIDKeyMapTests {
    @Test func lettersAndDigits() {
        #expect(HIDKeyMap.virtualKey(forUsage: 0x04) == 0x00) // A
        #expect(HIDKeyMap.virtualKey(forUsage: 0x1A) == 0x0D) // W
        #expect(HIDKeyMap.virtualKey(forUsage: 0x1D) == 0x06) // Z
        #expect(HIDKeyMap.virtualKey(forUsage: 0x1E) == 0x12) // 1
        #expect(HIDKeyMap.virtualKey(forUsage: 0x27) == 0x1D) // 0
    }

    @Test func controlAndNavigationKeys() {
        #expect(HIDKeyMap.virtualKey(forUsage: 0x28) == 0x24) // return
        #expect(HIDKeyMap.virtualKey(forUsage: 0x29) == 0x35) // escape
        #expect(HIDKeyMap.virtualKey(forUsage: 0x2A) == 0x33) // delete
        #expect(HIDKeyMap.virtualKey(forUsage: 0x4C) == 0x75) // forward delete
        #expect(HIDKeyMap.virtualKey(forUsage: 0x52) == 0x7E) // up arrow
        #expect(HIDKeyMap.virtualKey(forUsage: 0x3A) == 0x7A) // F1
        #expect(HIDKeyMap.virtualKey(forUsage: 0x45) == 0x6F) // F12
        #expect(HIDKeyMap.virtualKey(forUsage: 0x68) == 0x69) // F13
        #expect(HIDKeyMap.virtualKey(forUsage: 0x6F) == 0x5A) // F20
        #expect(HIDKeyMap.virtualKey(forUsage: 0x70) == nil)  // F21 has no Mac key
    }

    @Test func modifiersAndKeypad() {
        #expect(HIDKeyMap.virtualKey(forUsage: 0xE1) == 0x38) // left shift
        #expect(HIDKeyMap.virtualKey(forUsage: 0xE7) == 0x36) // right command
        #expect(HIDKeyMap.role(ofVirtualKey: 0x38) == .modifier(KeyModifier.shift))
        #expect(HIDKeyMap.role(ofVirtualKey: 0x39) == .capsLock)
        #expect(HIDKeyMap.virtualKey(forUsage: 0x59) == 0x53) // keypad 1
        #expect(HIDKeyMap.role(ofVirtualKey: 0x52) == .keypad("0"))
        #expect(HIDKeyMap.keyFlags(ofVirtualKey: 0x52) == KeyModifier.numericPad)
    }

    @Test func usagesComeBack() {
        for usage in UInt32(0x04)...0x27 {
            let code = HIDKeyMap.virtualKey(forUsage: usage)!
            #expect(HIDKeyMap.usage(forVirtualKey: code) == usage)
        }
    }

    @Test func characters() {
        #expect(HIDKeyMap.characters(ofVirtualKey: 0x00, modifiers: 0) == "a")
        #expect(HIDKeyMap.characters(ofVirtualKey: 0x00, modifiers: KeyModifier.shift) == "A")
        #expect(HIDKeyMap.characters(ofVirtualKey: 0x7E, modifiers: 0) == "\u{F700}")
        #expect(HIDKeyMap.characters(ofVirtualKey: 0x7A, modifiers: 0) == "\u{F704}")
        #expect(HIDKeyMap.keyFlags(ofVirtualKey: 0x7A) == KeyModifier.function)
        #expect(HIDKeyMap.characters(ofVirtualKey: 0x24, modifiers: 0) == "\r")
        #expect(HIDKeyMap.characters(ofVirtualKey: 0x38, modifiers: 0) == nil)
    }
}

@Suite("Platform modifiers") struct PlatformModifierTests {
    @Test func bothWays() {
        let all = PlatformModifiers.shift | PlatformModifiers.control | PlatformModifiers.alt | PlatformModifiers.command
        #expect(PlatformModifiers.appKitFlags(all) == KeyModifier.shift | KeyModifier.control | KeyModifier.option | KeyModifier.command)
        #expect(PlatformModifiers.appKitFlags(PlatformModifiers.alt) == KeyModifier.option)
        #expect(PlatformModifiers.platformBits(KeyModifier.command | KeyModifier.capsLock) == PlatformModifiers.command)
        #expect(PlatformModifiers.platformBits(PlatformModifiers.appKitFlags(all)) == all)
    }
}

@Suite("Key composer") struct KeyComposerTests {
    @Test func keyWithItsText() {
        var composer = KeyEventComposer()
        let out = composer.key(usage: 0x04, down: true, isRepeat: false, characters: "a", modifiers: 0, timestamp: 1)
        guard case .key(let key) = out.first else { Issue.record("no key"); return }
        #expect(out.count == 1 && key.kind == .keyDown && key.keyCode == 0 && key.characters == "a" && key.charactersIgnoringModifiers == "a")
        let up = composer.key(usage: 0x04, down: false, isRepeat: false, characters: nil, modifiers: 0, timestamp: 2)
        #expect(up == [.key(ComposedKey(kind: .keyUp, keyCode: 0, characters: "a", charactersIgnoringModifiers: "a", modifierFlags: 0, isRepeat: false, timestamp: 2))])
    }

    @Test func textThatFollowsTheKey() {
        var composer = KeyEventComposer()
        #expect(composer.key(usage: 0x08, down: true, isRepeat: false, characters: nil, modifiers: 0, timestamp: 1).isEmpty)
        let out = composer.text("é")
        guard case .key(let key) = out.first else { Issue.record("no key"); return }
        #expect(key.kind == .keyDown && key.keyCode == 0x0E && key.characters == "é" && key.charactersIgnoringModifiers == "e")
    }

    @Test func aKeyWithNoTextGoesOutEmpty() {
        var composer = KeyEventComposer()
        _ = composer.key(usage: 0x08, down: true, isRepeat: false, characters: nil, modifiers: 0, timestamp: 1)
        let out = composer.flush()
        guard case .key(let key) = out.first else { Issue.record("no key"); return }
        #expect(key.characters == "" && key.charactersIgnoringModifiers == "e")
        #expect(composer.flush().isEmpty)
    }

    @Test func textWithNoKey() {
        var composer = KeyEventComposer()
        #expect(composer.text("日本") == [.insertText("日本")])
        #expect(composer.text("").isEmpty)
    }

    @Test func chordsTypeTheLayout() {
        var composer = KeyEventComposer()
        let out = composer.key(usage: 0x16, down: true, isRepeat: false, characters: nil, modifiers: PlatformModifiers.command, timestamp: 1)
        guard case .key(let key) = out.first else { Issue.record("no key"); return }
        #expect(key.characters == "s" && key.modifierFlags & KeyModifier.command != 0)
    }

    @Test func fixedKeysDoNotWait() {
        var composer = KeyEventComposer()
        let out = composer.key(usage: 0x52, down: true, isRepeat: true, characters: nil, modifiers: 0, timestamp: 1)
        guard case .key(let key) = out.first else { Issue.record("no key"); return }
        #expect(key.keyCode == 0x7E && key.characters == "\u{F700}" && key.isRepeat && key.modifierFlags == KeyModifier.function)
    }

    @Test func modifierKeysChangeFlags() {
        var composer = KeyEventComposer()
        let down = composer.key(usage: 0xE1, down: true, isRepeat: false, characters: nil, modifiers: 0, timestamp: 1)
        #expect(down == [.key(ComposedKey(kind: .flagsChanged, keyCode: 0x38, characters: nil, charactersIgnoringModifiers: nil,
                                          modifierFlags: KeyModifier.shift, isRepeat: false, timestamp: 1))])
        let typed = composer.key(usage: 0x04, down: true, isRepeat: false, characters: "A", modifiers: 0, timestamp: 2)
        guard case .key(let key) = typed.first else { Issue.record("no key"); return }
        #expect(key.modifierFlags == KeyModifier.shift && key.charactersIgnoringModifiers == "A")
        let up = composer.key(usage: 0xE1, down: false, isRepeat: false, characters: nil, modifiers: PlatformModifiers.shift, timestamp: 3)
        guard case .key(let released) = up.first else { Issue.record("no key"); return }
        #expect(released.kind == .flagsChanged && released.modifierFlags == 0)
    }

    @Test func capsLockToggles() {
        var composer = KeyEventComposer()
        _ = composer.key(usage: 0x39, down: true, isRepeat: false, characters: nil, modifiers: 0, timestamp: 1)
        #expect(composer.modifierFlags == KeyModifier.capsLock)
        #expect(composer.key(usage: 0x39, down: false, isRepeat: false, characters: nil, modifiers: 0, timestamp: 2).isEmpty)
        _ = composer.key(usage: 0x39, down: true, isRepeat: false, characters: nil, modifiers: 0, timestamp: 3)
        #expect(composer.modifierFlags == 0)
    }

    @Test func losingFocusReleasesModifiers() {
        var composer = KeyEventComposer()
        _ = composer.key(usage: 0xE3, down: true, isRepeat: false, characters: nil, modifiers: 0, timestamp: 1)
        let out = composer.releaseAll(timestamp: 2)
        guard case .key(let key) = out.first else { Issue.record("no key"); return }
        #expect(key.kind == .flagsChanged && key.modifierFlags == 0)
        #expect(composer.releaseAll(timestamp: 3).isEmpty)
    }

    @Test func unknownUsagesMakeNothing() {
        var composer = KeyEventComposer()
        #expect(composer.key(usage: 0xFF, down: true, isRepeat: false, characters: "x", modifiers: 0, timestamp: 1).isEmpty)
        #expect(composer.key(usage: 0x80, down: true, isRepeat: false, characters: nil, modifiers: 0, timestamp: 1).isEmpty)
    }
}

@Suite("Pointer composer") struct PointerComposerTests {
    @Test func pressDragRelease() {
        var composer = PointerComposer()
        let down = composer.pointer(phase: .down, x: 10, y: 20, buttons: PointerComposer.primary, pressure: 0, timestamp: 1)
        #expect(down.map(\.kind) == [.down] && down[0].button == 0 && down[0].clickCount == 1 && down[0].pressure == 1)
        let drag = composer.pointer(phase: .move, x: 15, y: 18, buttons: PointerComposer.primary, pressure: 0.5, timestamp: 1.1)
        #expect(drag.map(\.kind) == [.dragged] && drag[0].deltaX == 5 && drag[0].deltaY == -2)
        let up = composer.pointer(phase: .up, x: 15, y: 18, buttons: 0, pressure: 0, timestamp: 1.2)
        #expect(up.map(\.kind) == [.up] && up[0].button == 0 && composer.buttonsHeld == 0)
    }

    @Test func movesWithNoButton() {
        var composer = PointerComposer()
        #expect(composer.pointer(phase: .move, x: 1, y: 1, buttons: 0, pressure: 0, timestamp: 1).map(\.kind) == [.moved])
        #expect(composer.pointer(phase: .hover, x: 2, y: 1, buttons: 0, pressure: 0, timestamp: 1).map(\.kind) == [.moved])
        #expect(composer.pointer(phase: .enter, x: 2, y: 1, buttons: 0, pressure: 0, timestamp: 1).isEmpty)
    }

    @Test func clicksCountWithinTheInterval() {
        var composer = PointerComposer(doubleClickInterval: 0.5)
        for (time, expected) in [(1.0, 1), (1.3, 2), (1.6, 3), (3.0, 1)] {
            let down = composer.pointer(phase: .down, x: 0, y: 0, buttons: PointerComposer.primary, pressure: 0, timestamp: time)
            #expect(down.first?.clickCount == expected)
            let up = composer.pointer(phase: .up, x: 0, y: 0, buttons: 0, pressure: 0, timestamp: time + 0.05)
            #expect(up.first?.clickCount == expected)
        }
    }

    @Test func otherButtons() {
        var composer = PointerComposer()
        let right = composer.pointer(phase: .down, x: 0, y: 0, buttons: PointerComposer.secondary, pressure: 0, timestamp: 1)
        #expect(right.first?.button == 1)
        let both = composer.pointer(phase: .move, x: 0, y: 0, buttons: PointerComposer.secondary | PointerComposer.middle, pressure: 0, timestamp: 1)
        #expect(both.map(\.kind) == [.down] && both[0].button == 2)
        let cancel = composer.pointer(phase: .cancel, x: 0, y: 0, buttons: PointerComposer.secondary, pressure: 0, timestamp: 2)
        #expect(cancel.map(\.kind) == [.up, .up] && Set(cancel.map(\.button)) == [1, 2])
    }

    @Test func aTouchPressIsPrimary() {
        var composer = PointerComposer()
        let down = composer.pointer(phase: .down, x: 0, y: 0, buttons: 0, pressure: 0.3, timestamp: 1)
        #expect(down.first?.button == 0 && down.first?.pressure == 0.3)
        #expect(composer.pointer(phase: .up, x: 0, y: 0, buttons: PointerComposer.primary, pressure: 0, timestamp: 2).map(\.kind) == [.up])
    }
}

@Suite("Platform geometry") struct PlatformGeometryTests {
    @Test func flips() {
        let rect = PlatformGeometry.appKitRect(x: 10, y: 20, width: 300, height: 200, mainHeight: 1080)
        #expect(rect == (10, 860, 300, 200))
        let back = PlatformGeometry.platformRect(x: rect.x, y: rect.y, width: rect.width, height: rect.height, mainHeight: 1080)
        #expect(back == (10, 20, 300, 200))
        #expect(PlatformGeometry.windowPoint(x: 5, y: 0, contentHeight: 100) == (5, 100))
    }
}

@Suite("Platform menus") struct PlatformMenuTests {
    @Test func numbersStandForPaths() {
        let entries = [
            MenuBarEntry(title: "App", submenu: [
                MenuBarEntry(title: "About"),
                MenuBarEntry(title: "", isSeparator: true),
                MenuBarEntry(title: "Hidden", isHidden: true),
                MenuBarEntry(title: "Quit", keyEquivalent: "q"),
            ]),
            MenuBarEntry(title: "View", submenu: [MenuBarEntry(title: "Grid", state: 1, keyEquivalent: "g",
                                                               keyEquivalentModifierMask: KeyModifier.command | KeyModifier.shift)]),
        ]
        let menu = PlatformMenu(entries: entries)
        #expect(menu.items.count == 2 && menu.items[0].tag == 0 && menu.items[0].children.count == 3)
        let quit = menu.items[0].children[2]
        #expect(quit.title == "Quit" && quit.keyEquivalent == "q" && quit.modifiers == PlatformModifiers.command)
        #expect(menu.paths[quit.tag] == [0, 3])
        #expect(menu.items[0].children[1].isSeparator && menu.items[0].children[1].tag == 0)
        let grid = menu.items[1].children[0]
        #expect(grid.isChecked && grid.modifiers == PlatformModifiers.command | PlatformModifiers.shift && menu.paths[grid.tag] == [1, 0])
        #expect(Set(menu.paths.keys).count == 3)
    }
}

@Suite("Clipboard types") struct PlatformClipboardTests {
    @Test func bothWays() {
        #expect(PlatformClipboardTypes.mimeType(forPasteboardType: "public.png") == "image/png")
        #expect(PlatformClipboardTypes.pasteboardType(forMIMEType: "image/png") == "public.png")
        #expect(PlatformClipboardTypes.pasteboardType(forMIMEType: "text/plain") == "public.utf8-plain-text")
        #expect(PlatformClipboardTypes.pasteboardType(forMIMEType: "TEXT/PLAIN; charset=UTF-8") == "public.utf8-plain-text")
        #expect(PlatformClipboardTypes.pasteboardType(forMIMEType: "text/html") == "public.html")
        #expect(PlatformClipboardTypes.mimeType(forPasteboardType: "com.example.private") == nil)
        #expect(PlatformClipboardTypes.pasteboardType(forMIMEType: "application/x-unknown") == nil)
    }
}
