import Foundation
import UIKit

// A picker view's row views and its wheels. The values were observed on the system's UIKit on
// Mac Catalyst 27.0 through the same calls.

final class RowViewPickerSource: NSObject, UIPickerViewDataSource, UIPickerViewDelegate {
    var asked: [Int] = []
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int { 30 }
    func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat { 40 }
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
        asked.append(row)
        let label = (view as? UILabel) ?? UILabel()
        label.text = "Row \(row)"
        label.tag = 1000 + row
        return label
    }
}

func runPickerRowViewTests() {
    let source = RowViewPickerSource()
    let picker = UIPickerView(frame: CGRect(x: 0, y: 0, width: 320, height: 216))
    picker.dataSource = source
    picker.delegate = source
    picker.layoutIfNeeded()
    check(Set(source.asked) == Set(0...3), "the delegate is asked for the rows in sight: \(Set(source.asked).sorted())")
    let first = picker.view(forRow: 0, forComponent: 0)
    check(first?.tag == 1000 && first?.frame == CGRect(x: 0, y: 0, width: 302, height: 40), "the first row's view: \(String(describing: first?.frame))")
    check(picker.view(forRow: 1, forComponent: 0)?.tag == 1001 && picker.view(forRow: 2, forComponent: 0) == nil,
          "only the rows next to the selection give their views")

    source.asked = []
    picker.selectRow(10, inComponent: 0, animated: false)
    picker.layoutIfNeeded()
    check(Set(source.asked) == Set(7...13), "rows around a new selection: \(Set(source.asked).sorted())")
    let shown = (5...15).filter { picker.view(forRow: $0, forComponent: 0) != nil }
    check(shown == [9, 10, 11], "views of the selected row and its neighbours: \(shown)")
    check(picker.view(forRow: 0, forComponent: 0) == nil, "a row out of sight has no view")
    check(picker.view(forRow: 10, forComponent: 0)?.superview?.superview != nil, "a row's view is in the picker")

    let titles = UIPickerView(frame: CGRect(x: 0, y: 0, width: 320, height: 216))
    let titleSource = PickerSource()
    titles.dataSource = titleSource
    titles.delegate = titleSource
    titles.layoutIfNeeded()
    check(titles.view(forRow: 0, forComponent: 0) == nil, "titles give no views")
}
