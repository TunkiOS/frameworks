#if os(macOS)
import Foundation

// A path control shows a location as the parts of its path. The control
// forwards to its path cell, which keeps the location and a component cell
// for each part; neither draws the parts yet.

@objc @implementation
extension NSPathControl {
    private var pathCell: NSPathCell? { cell as? NSPathCell }

    /// The cell's location.
    @objc(URL) var url: URL? {
        @objc(URL) get { pathCell?.url }
        @objc(setURL:) set { pathCell?.url = newValue; needsDisplay = true }
    }
    /// The cell's double-click message.
    @objc var doubleAction: Selector? {
        get { pathCell?.doubleAction }
        set { pathCell?.doubleAction = newValue }
    }
    /// The cell's style.
    @objc var pathStyle: NSPathControl.Style {
        get { pathCell?.pathStyle ?? .standard }
        set { pathCell?.pathStyle = newValue; needsDisplay = true }
    }
    /// The cell's background color.
    @objc var backgroundColor: NSColor? {
        get { pathCell?.backgroundColor }
        set { pathCell?.backgroundColor = newValue; needsDisplay = true }
    }
    /// The delegate; not retained.
    @objc weak var delegate: (any NSPathControlDelegate)?
}

@objc(NSDeprecated) @implementation
extension NSPathControl {
    /// Gives the cell the component cells.
    @objc(setPathComponentCells:) func setPathComponentCells(_ cells: [NSPathComponentCell]) {
        pathCell?.pathComponentCells = cells
        needsDisplay = true
    }
    /// The cell's clicked component cell.
    @objc func clickedPathComponentCell() -> NSPathComponentCell? { pathCell?.clickedPathComponentCell }
    /// The cell's component cells.
    @objc func pathComponentCells() -> [NSPathComponentCell] { pathCell?.pathComponentCells ?? [] }
}

@objc @implementation
extension NSPathCell {
    private var cellURL: NSURL?
    private var cellStyle = NSPathControl.Style.standard
    private var cellComponents: [NSPathComponentCell] = []
    private var cellDoubleAction: Selector?
    private var cellBackground: NSColor?
    private var cellPlaceholder: String?
    private var cellAttributedPlaceholder: NSAttributedString?

    /// The location; setting it makes a component cell titled with each part of its path.
    @objc(URL) var url: URL? {
        @objc(URL) get { cellURL as URL? }
        @objc(setURL:) set {
            cellURL = newValue as NSURL?
            let parts = (newValue?.path ?? "").split(separator: "/")
            cellComponents = parts.map { part in
                let component = NSPathComponentCell(textCell: String(part))
                return component
            }
        }
    }
    /// How the path is shown.
    @objc var pathStyle: NSPathControl.Style {
        get { cellStyle }
        set { cellStyle = newValue }
    }
    /// The delegate; not retained.
    @objc weak var delegate: (any NSPathCellDelegate)?
    /// Component cells are NSPathComponentCell.
    @objc class var pathComponentCellClass: AnyClass { NSPathComponentCell.self }
    /// The component cells.
    @objc var pathComponentCells: [NSPathComponentCell] {
        get { cellComponents }
        set { cellComponents = newValue }
    }
    /// Nothing is clicked outside an action.
    @objc var clickedPathComponentCell: NSPathComponentCell? { nil }
    /// The double-click message.
    @objc var doubleAction: Selector? {
        get { cellDoubleAction }
        set { cellDoubleAction = newValue }
    }
    /// The background color.
    @objc var backgroundColor: NSColor? {
        get { cellBackground }
        set { cellBackground = newValue?.copy() as? NSColor }
    }
    /// The placeholder text.
    @objc var placeholderString: String? {
        get { cellPlaceholder }
        set { cellPlaceholder = newValue }
    }
    /// The styled placeholder text.
    @objc var placeholderAttributedString: NSAttributedString? {
        get { cellAttributedPlaceholder }
        set { cellAttributedPlaceholder = newValue?.copy() as? NSAttributedString }
    }
}

@objc @implementation
extension NSPathComponentCell {
    private var componentURL: NSURL?

    /// The location of this part.
    @objc(URL) var url: URL? {
        @objc(URL) get { componentURL as URL? }
        @objc(setURL:) set { componentURL = newValue as NSURL? }
    }
}
#endif
