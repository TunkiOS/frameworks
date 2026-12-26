import Testing
import GraphiteCore
import GraphiteControls
@testable import HIToolboxPrivate

// A list box's data tags, its description's format and finding it under its
// list's scroll bars. The tags, the format and the parts are documented.
@Suite struct ListBoxControlTests {

    @Test func aDescriptionIsRead() throws {
        let bytes: [UInt8] = [0, 0, 0, 5, 0, 2, 0, 16, 0, 80, 1, 0, 0, 0, 0, 200, 1, 0]
        let read = try #require(ListDescription(resource: bytes))
        #expect(read.rows == 5 && read.columns == 2 && read.cellSize == Point(v: 16, h: 80))
        #expect(read.hasVerticalBar && !read.hasHorizontalBar && read.definitionID == 200 && read.leavesGrowSpace)
        #expect(ListDescription(resource: Array(bytes.prefix(16))) == nil)
        #expect(ListDescription(resource: [0, 1] + bytes.dropFirst(2)) == nil)
        #expect(ListDescription().rows == 0 && ListDescription().columns == 1)
    }

    @Test func theBoxAnswersForItsScrollBars() throws {
        let registry = ControlRegistry()
        let box = ControlModel(address: 1, window: 7, control: Control(kind: .listBox(sizesItself: false),
                                                                       bounds: Rect(top: 0, left: 0, bottom: 100, right: 100)))
        let bar = ControlModel(address: 2, window: 7, control: Control(kind: .scrollBar, bounds: Rect(top: 0, left: 84, bottom: 100, right: 99)))
        bar.control.maximum = 5
        registry.add(box)
        registry.add(bar)
        #expect(registry.find(at: Point(v: 5, h: 90), in: 7)?.model === bar)
        registry.embedBar(bar, in: box)
        #expect(bar.isInsideListBox && !box.control.supportsEmbedding)
        let hit = try #require(registry.find(at: Point(v: 5, h: 90), in: 7))
        #expect(hit.model === box && hit.part == 24)
        #expect(registry.underMouse(at: Point(v: 5, h: 90), in: 7)?.model === box)
        #expect(registry.remove(box) == [2, 1])
    }

    @Test func itsSettingsAreReadOrSet() {
        let box = ControlModel(address: 1, window: 7, control: Control(kind: .listBox(sizesItself: true), bounds: Rect(top: 0, left: 0, bottom: 100, right: 100)))
        box.listBox.list = 0x1234
        #expect(box.kindCode == 0x6C62_6F78 && box.features & (1 << 2 | 1 << 6 | 1 << 8) == 1 << 2 | 1 << 6 | 1 << 8)
        #expect(box.listBoxData(for: ListBoxTag.listHandle) == withUnsafeBytes(of: UInt(0x1234)) { Array($0) })
        #expect(!box.canSet(ListBoxTag.listHandle) && !box.canSet(ListBoxTag.doubleClick) && box.canSet(ListBoxTag.definition))
        #expect(!box.canRead(ListBoxTag.definition) && box.canRead(ListBoxTag.doubleClick))
        box.settings[EditTextTag.keyFilter] = withUnsafeBytes(of: UInt(99)) { Array($0) }
        #expect(box.keyFilter == 99 && box.takesKeys && box.getsFocusOnClick && box.rect(ofPart: 24) == box.control.bounds)
        #expect(ControlModel.listMove(for: 0x1F)?.rows == 1 && ControlModel.listMove(for: 0x61) == nil)
    }
}
