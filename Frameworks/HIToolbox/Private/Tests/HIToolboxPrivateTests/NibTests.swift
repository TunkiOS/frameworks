import GraphiteCore
import GraphiteMenus
import HIToolboxPrivate
import Testing

@Suite struct NibTests {
    private let text = """
    <?xml version="1.0" standalone="yes"?>
    <!-- a > comment -->
    <object class="NSIBObjectData">
      <string name="targetFramework">IBCarbonFramework</string>
      <object name="rootObject" class="NSCustomObject" id="1"/>
      <array count="3" name="allObjects">
        <object class="IBCarbonWindow" id="10">
          <string name="windowRect">172 72 372 332 </string>
          <string name="title">Q&amp;A &#8482;</string>
          <boolean name="hasCloseBox">FALSE</boolean>
          <boolean name="isResizable">TRUE</boolean>
          <int name="carbonWindowClass">2</int>
          <int name="windowPosition">7</int>
          <object name="rootControl" class="IBCarbonRootControl" id="11">
            <array name="subviews">
              <object class="IBCarbonButton" id="12">
                <string name="bounds">160 170 180 240 </string>
                <string name="title">OK</string>
                <ostype name="command">ok  </ostype>
                <ostype name="controlSignature">abcd</ostype>
                <int name="controlID">5</int>
                <int name="buttonType">1</int>
              </object>
              <reference idRef="20"/>
              <object class="IBCarbonRadioGroup" id="13">
                <string name="bounds">10 10 55 110 </string>
                <array name="radioTitles">
                  <array><string>One</string></array><array><string>Two</string></array><array><string>Three</string></array>
                </array>
                <int name="numRows">2</int>
                <int name="intercellHeight">5</int>
                <int name="selectedItem">2</int>
              </object>
              <object class="IBCarbonUserPane" id="14"/>
            </array>
          </object>
        </object>
        <object class="IBCarbonGroupBox" id="20">
          <string name="bounds">60 10 150 240 </string>
          <array name="subviews">
            <object class="IBCarbonPopupButton" id="21">
              <string name="bounds">70 20 90 200 </string>
              <object name="menu" class="IBCarbonMenu" id="22">
                <array name="items"><object class="IBCarbonMenuItem" id="23"><string name="title">Red</string></object></array>
              </object>
            </object>
          </array>
        </object>
        <object class="IBCarbonMenu" id="30">
          <string name="title">main</string>
          <array name="items">
            <object class="IBCarbonMenuItem" id="31">
              <string name="title">File</string>
              <object name="submenu" class="IBCarbonMenu" id="32">
                <string name="title">File</string>
                <array name="items">
                  <object class="IBCarbonMenuItem" id="33">
                    <string name="title">Save As\u{2026}</string>
                    <string name="keyEquivalent">s</string>
                    <int name="keyEquivalentModifier">1</int>
                    <ostype name="command">svas</ostype>
                  </object>
                  <object class="IBCarbonMenuItem" id="34"><boolean name="isSeparator">TRUE</boolean></object>
                </array>
                <int name="menuID">129</int>
              </object>
            </object>
          </array>
        </object>
      </array>
      <dictionary name="nameTable">
        <string>MainMenu</string><reference idRef="30"/>
        <string>MainWindow</string><reference idRef="10"/>
        <string>Lost</string><reference idRef="99"/>
      </dictionary>
    </object>
    """

    @Test func aWindowAndItsControls() throws {
        let document = try #require(NibDocument(Array(text.utf8)))
        let window = NibWindow(try document.object(named: "MainWindow", ofClass: "IBCarbonWindow"), in: document)
        #expect(window.title == "Q&A \u{2122}" && window.bounds == Rect(top: 172, left: 72, bottom: 372, right: 332))
        #expect(window.windowClass == 2 && window.attributes == 1 << 25 | 1 << 4 && window.position == 7)
        // The object with no bounds is left out; the one referred to is there.
        #expect(window.controls.count == 3)
        let button = window.controls[0]
        guard case .button(isDefault: true, isCancel: false) = button.kind else { Issue.record("not the default button"); return }
        #expect(button.title == "OK" && button.command == 0x6F6B_2020 && button.signature == 0x6162_6364 && button.id == 5)
        guard case .groupBox = window.controls[1].kind, case .popupButton(let menu?, selected: 1)? = window.controls[1].children.first?.kind
        else { Issue.record("no pop-up button in a group box"); return }
        #expect(menu.items.map(\.title) == ["Red"])
    }

    @Test func aRadioGroupLaysItsButtonsOut() throws {
        let document = try #require(NibDocument(Array(text.utf8)))
        let window = NibWindow(try document.object(named: "MainWindow", ofClass: "IBCarbonWindow"), in: document)
        guard case .radioGroup(let buttons, selected: 2) = window.controls[2].kind else { Issue.record("not a radio group"); return }
        #expect(buttons.map(\.title) == ["One", "Two", "Three"])
        #expect(buttons.map(\.bounds) == [Rect(top: 10, left: 10, bottom: 30, right: 60), Rect(top: 35, left: 10, bottom: 55, right: 60),
                                          Rect(top: 10, left: 60, bottom: 30, right: 110)])
    }

    @Test func aMenuBarIsAMenuOfSubmenus() throws {
        let document = try #require(NibDocument(Array(text.utf8)))
        let bar = NibMenu(try document.object(named: "MainMenu", ofClass: "IBCarbonMenu"), in: document).bar
        #expect(bar.count == 1 && bar[0].id == 129 && bar[0].title == "File" && bar[0].items.count == 2)
        let save = bar[0].items[0]
        #expect(save.title == "Save As\u{2026}" && save.key == 0x53 && save.modifiers == .shift && save.command == 0x7376_6173)
        #expect(bar[0].items[1].isSeparator)
    }

    // The menu a nib names _NSAppleMenu is the application menu, which ends with Quit.
    @Test func theApplicationMenuEndsWithQuit() throws {
        let nib = """
        <?xml version="1.0"?><object class="NSIBObjectData"><array name="allObjects">
        <object class="IBCarbonMenu" id="1"><string name="title">main</string><array name="items">
        <object class="IBCarbonMenuItem" id="2"><string name="title">Sketch</string>
        <object name="submenu" class="IBCarbonMenu" id="3"><string name="title">Sketch</string><string name="name">_NSAppleMenu</string>
        <array name="items"><object class="IBCarbonMenuItem" id="4"><string name="title">About Sketch</string></object></array></object></object>
        </array></object></array>
        <dictionary name="nameTable"><string>MainMenu</string><reference idRef="1"/></dictionary></object>
        """
        let document = try #require(NibDocument(Array(nib.utf8)))
        let whole = NibMenu(try document.object(named: "MainMenu", ofClass: "IBCarbonMenu"), in: document)
        let menu = try #require(whole.bar.first)
        #expect(menu.name == NibMenu.applicationMenuName && whole.name.isEmpty)
        let made = menu.completed(forApplication: "Sketch")
        #expect(made.items.map(\.title) == ["About Sketch", "", "Quit Sketch"])
        #expect(made.items[1].isSeparator && !made.items[2].isSeparator)
        #expect(made.items[2].command == 0x7175_6974 && made.items[2].key == 0x51 && made.items[2].modifiers == [])
        #expect(menu.completed(forApplication: "").items.last?.title == "Quit")
        // Another menu is as the nib has it.
        #expect(whole.completed(forApplication: "Sketch").items.count == 1)
    }

    @Test func whatIsNotThere() throws {
        let document = try #require(NibDocument(Array(text.utf8)))
        #expect(throws: ToolboxStatus(-10962)) { try document.object(named: "Nothing", ofClass: "IBCarbonWindow") }
        #expect(throws: ToolboxStatus(-10962)) { try document.object(named: "Lost", ofClass: "IBCarbonWindow") }
        #expect(throws: ToolboxStatus(-10961)) { try document.object(named: "MainMenu", ofClass: "IBCarbonWindow") }
        for broken in ["", "words", "<object class=\"NSIBObjectData\">", "<object class=\"NSIBObjectData\"></array>", "<a b=1/>", "<a/>", "<object class=\"x"] {
            #expect(NibDocument(Array(broken.utf8)) == nil)
        }
    }

    @Test func everyCutIsRefused() {
        let bytes = Array(text.utf8)
        for count in stride(from: 0, to: bytes.count, by: 7) { #expect(NibDocument(Array(bytes.prefix(count))) == nil) }
    }
}
