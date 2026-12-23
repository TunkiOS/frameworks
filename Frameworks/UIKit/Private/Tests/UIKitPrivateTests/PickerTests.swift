import Testing
@testable import UIKitPrivate

@Test func pickerGeometry() {
    #expect(PickerGeometry.columnWidth(totalWidth: 320, count: 1) == 302)
    #expect(PickerGeometry.columnWidth(totalWidth: 320, count: 2) == 148)
    #expect(PickerGeometry.columnWidth(totalWidth: 320, count: 3) == 97)
    #expect(PickerGeometry.columnWidth(totalWidth: 10, count: 3) == 0)
    #expect(PickerGeometry.columnWidth(totalWidth: 320, count: 0) == 0)
    let offsets = PickerGeometry.columnOffsets(totalWidth: 320, widths: [148, 148])
    #expect(offsets == [9.5, 162.5])
    #expect(PickerGeometry.column(atX: 100, offsets: offsets, widths: [148, 148]) == 0)
    #expect(PickerGeometry.column(atX: 159, offsets: offsets, widths: [148, 148]) == nil)
    #expect(PickerGeometry.column(atX: 200, offsets: offsets, widths: [148, 148]) == 1)
}

@Test func pickerRows() {
    #expect(PickerGeometry.row(atY: 108, height: 216, rowHeight: 32, selected: 2, count: 5) == 2)
    #expect(PickerGeometry.row(atY: 108 + 33, height: 216, rowHeight: 32, selected: 2, count: 5) == 3)
    #expect(PickerGeometry.row(atY: 108 - 70, height: 216, rowHeight: 32, selected: 2, count: 5) == 0)
    #expect(PickerGeometry.row(atY: 108 - 100, height: 216, rowHeight: 32, selected: 2, count: 5) == nil)
    #expect(PickerGeometry.row(atY: 108, height: 216, rowHeight: 32, selected: 0, count: 0) == nil)
}

@Test func wheelRows() {
    let inset = PickerGeometry.wheelInset(height: 216, rowHeight: 40)
    #expect(inset == 88)
    let offset = PickerGeometry.wheelOffset(row: 10, rowHeight: 40, inset: inset)
    #expect(offset == 312)
    #expect(PickerGeometry.wheelRows(offset: offset, height: 216, rowHeight: 40, count: 30) == 7..<14)
    #expect(PickerGeometry.wheelRows(offset: -inset, height: 216, rowHeight: 40, count: 30) == 0..<4)
    #expect(PickerGeometry.wheelRows(offset: offset, height: 216, rowHeight: 40, count: 12) == 7..<12)
    #expect(PickerGeometry.wheelRows(offset: 0, height: 216, rowHeight: 40, count: 0).isEmpty)
    #expect(PickerGeometry.wheelRow(offset: offset + 19, rowHeight: 40, inset: inset, count: 30) == 10)
    #expect(PickerGeometry.wheelRow(offset: offset + 21, rowHeight: 40, inset: inset, count: 30) == 11)
    #expect(PickerGeometry.wheelRow(offset: -500, rowHeight: 40, inset: inset, count: 30) == 0)
    #expect(PickerGeometry.wheelRow(offset: 5000, rowHeight: 40, inset: inset, count: 30) == 29)
    #expect(PickerGeometry.wheelRestingOffset(target: offset + 27, rowHeight: 40, inset: inset, count: 30) == offset + 40)
    #expect(PickerGeometry.wheelInset(height: 20, rowHeight: 40) == 0)
}
