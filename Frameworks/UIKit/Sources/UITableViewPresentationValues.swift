import UIKitPrivate
import Foundation

@objc(UITableViewPresentationValues) @implementation
extension UITableView {
    /// The same section: no change is waiting to be shown.
    @objc(presentationSectionIndexForDataSourceSectionIndex:) func presentationSectionIndex(forDataSourceSectionIndex dataSourceSection: Int) -> Int {
        dataSourceSection
    }

    /// The same section.
    @objc(dataSourceSectionIndexForPresentationSectionIndex:) func dataSourceSectionIndex(forPresentationSectionIndex presentationSection: Int) -> Int {
        presentationSection
    }

    /// The same index path.
    @objc(presentationIndexPathForDataSourceIndexPath:) func presentationIndexPath(forDataSourceIndexPath dataSourceIndexPath: IndexPath?) -> IndexPath? {
        dataSourceIndexPath
    }

    /// The same index path.
    @objc(dataSourceIndexPathForPresentationIndexPath:) func dataSourceIndexPath(forPresentationIndexPath presentationIndexPath: IndexPath?) -> IndexPath? {
        presentationIndexPath
    }

    /// Runs the block at once.
    @objc(performUsingPresentationValues:) func performUsingPresentationValues(_ actionsToTranslate: () -> Void) {
        actionsToTranslate()
    }
}

@objc(UITableViewNibs) @implementation
extension UITableView {
    /// Registers the nib cells are loaded from; it takes the place of a registered class.
    @objc(registerNib:forCellReuseIdentifier:) func register(_ nib: UINib?, forCellReuseIdentifier identifier: String) {
        table.cellNibs[identifier] = nib
        if nib != nil { table.cellClasses[identifier] = nil }
    }

    /// Registers the nib header and footer views are loaded from; it takes the place of a registered class.
    @objc(registerNib:forHeaderFooterViewReuseIdentifier:) func register(_ nib: UINib?, forHeaderFooterViewReuseIdentifier identifier: String) {
        table.headerFooterNibs[identifier] = nib
        if nib != nil { table.headerFooterClasses[identifier] = nil }
    }
}
