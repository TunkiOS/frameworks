import Foundation
import UIKit

// UIPickerView. Values marked "observed" were read from the system's UIKit
// on Mac Catalyst 27.0 through the same calls.

final class PickerSource: NSObject, UIPickerViewDataSource, UIPickerViewDelegate {
    var columns = 2
    var rows = 5
    var selections: [String] = []
    func numberOfComponents(in pickerView: UIPickerView) -> Int { columns }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int { rows + component }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? { "\(component)-\(row)" }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) { selections.append("\(component)-\(row)") }
}

final class SizedPickerSource: NSObject, UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 2 }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int { 3 }
    func pickerView(_ pickerView: UIPickerView, widthForComponent component: Int) -> CGFloat { 50 + CGFloat(component) }
    func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat { 40 }
}

func runPickerViewTests() {
    // Observed: 320 by 216; one empty column without a data source.
    let picker = UIPickerView()
    check(picker.frame == CGRect(x: 0, y: 0, width: 320, height: 216), "size: \(picker.frame)")
    check(picker.numberOfComponents == 1 && picker.numberOfRows(inComponent: 0) == 0 && picker.selectedRow(inComponent: 0) == 0, "no data source")
    check(UIPickerView(frame: CGRect(x: 0, y: 0, width: 500, height: 100)).frame.size == CGSize(width: 500, height: 100), "a frame is kept")
    check(picker.view(forRow: 0, forComponent: 0) == nil, "no row views")

    let source = PickerSource()
    picker.dataSource = source
    picker.delegate = source
    check(picker.numberOfComponents == 2 && picker.numberOfRows(inComponent: 0) == 5 && picker.numberOfRows(inComponent: 1) == 6, "counts")
    // Observed: two columns in 320 points are 148 wide, rows 32 high.
    check(picker.rowSize(forComponent: 0) == CGSize(width: 148, height: 32), "row size: \(picker.rowSize(forComponent: 0))")

    // Observed: selecting tells nobody; past the end is ignored; bad indexes raise.
    picker.selectRow(3, inComponent: 0, animated: false)
    check(picker.selectedRow(inComponent: 0) == 3 && source.selections.isEmpty, "select")
    picker.selectRow(99, inComponent: 0, animated: false)
    check(picker.selectedRow(inComponent: 0) == 3, "past the end ignored")

    // Observed: counts are kept until reloaded; selections survive fewer rows.
    picker.selectRow(2, inComponent: 1, animated: false)
    source.rows = 1
    source.columns = 3
    check(picker.numberOfComponents == 2, "kept until reloaded")
    picker.reloadComponent(1)
    check(picker.numberOfRows(inComponent: 1) == 2 && picker.numberOfComponents == 2, "a column reloads alone")
    picker.reloadAllComponents()
    check(picker.numberOfComponents == 3 && picker.selectedRow(inComponent: 1) == 2 && picker.selectedRow(inComponent: 2) == 0, "reload all")

    let sized = UIPickerView()
    let sizes = SizedPickerSource()
    sized.dataSource = sizes
    sized.delegate = sizes
    check(sized.rowSize(forComponent: 1) == CGSize(width: 51, height: 40), "the delegate's sizes")

    // A tap on the row below the selection selects it and tells the delegate.
    source.rows = 5
    source.columns = 2
    picker.reloadAllComponents()
    picker.selectRow(1, inComponent: 0, animated: false)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 300))
    window.addSubview(picker)
    window.makeKeyAndVisible()
    let finger = Finger(window, 80, 108 + 32, at: 1)
    finger.up(at: 2)
    check(picker.selectedRow(inComponent: 0) == 2 && source.selections == ["0-2"], "a tap selects: \(source.selections)")
}
