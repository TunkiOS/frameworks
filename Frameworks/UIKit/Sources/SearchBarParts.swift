import Foundation
import UIKitPrivate

// The views inside a search bar: its field, the cancel button and the scope
// control, laid out with UIKitPrivate's SearchBarLayout, and what the bar's
// delegate hears when they are used.

/// A view that this framework puts in another by itself, such as a part of its superview, which an archive leaves out:
/// it is made again when it is needed.
@MainActor protocol MadeBySuperview: UIView {}

/// The bar, or whoever else has a text field for a part, which hears of its editing next to the field's own delegate.
/// QUIRK: the delegate of a search bar's field is nil and stays the program's, while the bar hears of the editing;
/// observed on Mac Catalyst 27.0, pinned by runSearchBarEditingTests.
@MainActor protocol TextFieldOwner: AnyObject {
    /// Whether editing may begin.
    func fieldShouldBegin() -> Bool
    /// Editing began.
    func fieldDidBegin()
    /// Whether editing may end.
    func fieldShouldEnd() -> Bool
    /// Editing ended.
    func fieldDidEnd()
    /// Whether the user may put a string in place of a range.
    func fieldShouldChange(_ range: NSRange, to string: String) -> Bool
    /// The user changed the text.
    func fieldDidChange()
}

/// The view over the whole of a search bar that holds its controls.
final class SearchBarContent: UIView, MadeBySuperview {
    /// The button beside the field.
    let cancel = UIButton(type: .system)
    /// The scope buttons.
    let scopes = UISegmentedControl()
    /// The button in the field, for the bookmark or the results list.
    let accessory = UIButton(frame: CGRect(x: 0, y: 0, width: 24, height: 24))

    override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = false
        backgroundColor = .clear
        cancel.setTitle("Cancel", for: .normal)
        cancel.titleLabel?.font = UIFont.systemFont(ofSize: 17)
        cancel.isHidden = true
        scopes.isHidden = true
        addSubview(cancel)
        addSubview(scopes)
    }

    required init?(coder: NSCoder) { nil }
}

/// What the bar tells the search controller it belongs to.
struct SearchBarObservers {
    /// The text changed, whoever changed it.
    var text: (() -> Void)?
    /// Editing began.
    var began: (() -> Void)?
    /// The cancel button was pressed.
    var cancelled: (() -> Void)?
    /// The user chose another scope button.
    var scope: (() -> Void)?
}

extension UISearchBar: TextFieldOwner {
    /// Puts the field and the controls into the bar, once.
    @nonobjc func installParts() {
        guard content.superview == nil else { return }
        content.frame = bounds
        content.addSubview(searchField)
        addSubview(content)
        searchField.field.owner = self
        searchField.font = UIFont.systemFont(ofSize: 17)
        searchField.addTarget(self, action: #selector(compatSearchPressed), for: .editingDidEndOnExit)
        content.cancel.addTarget(self, action: #selector(compatCancelPressed), for: .touchUpInside)
        content.scopes.addTarget(self, action: #selector(compatScopeChosen), for: .valueChanged)
        content.accessory.addTarget(self, action: #selector(compatAccessoryPressed), for: .touchUpInside)
        updateParts()
    }

    /// Gives the parts what the bar's properties say, and lays them out later.
    @nonobjc func updateParts() {
        content.cancel.isHidden = !showsCancelButton
        updateScopes()
        updateAccessory()
        updateIcons()
        setNeedsLayout()
        setNeedsDisplay()
    }

    private func updateScopes() {
        let control = content.scopes, titles = scopeButtonTitles ?? []
        if (0..<control.numberOfSegments).map({ control.titleForSegment(at: UInt($0)) ?? "" }) != titles {
            control.removeAllSegments()
            for (index, title) in titles.enumerated() { control.insertSegment(withTitle: title, at: UInt(index), animated: false) }
        }
        // An index past the buttons, which the bar keeps, selects none of them.
        control.selectedSegmentIndex = titles.indices.contains(selectedScopeButtonIndex) ? selectedScopeButtonIndex : -1
        control.isHidden = !showsScopeBar || titles.isEmpty
        for (state, attributes) in scopeTitleAttributes { control.setTitleTextAttributes(attributes, for: UIControl.State(rawValue: state)) }
    }

    /// QUIRK: the bookmark and results list buttons are the field's right view, shown while the field is not edited, one
    /// view for the two, which is selected when the results list button is; taking both away leaves the mode at never.
    /// Observed on Mac Catalyst 27.0, pinned by runSearchBarEditingTests. The results list button is the one that shows
    /// when both are asked for.
    private func updateAccessory() {
        let button = content.accessory
        guard showsBookmarkButton || showsSearchResultsButton else {
            if searchField.rightView === button {
                searchField.rightView = nil
                searchField.rightViewMode = .never
            }
            return
        }
        let icon: UISearchBar.Icon = showsSearchResultsButton ? .resultsList : .bookmark
        let symbol = UIImage(systemName: showsSearchResultsButton ? "list.bullet" : "book")
        button.isSelected = isSearchResultsButtonSelected
        button.setImage(image(for: icon, state: .normal) ?? symbol, for: .normal)
        for state in [UIControl.State.highlighted, .selected, .disabled] { button.setImage(image(for: icon, state: state), for: state) }
        button.accessibilityLabel = showsSearchResultsButton ? "Results" : "Bookmarks"
        searchField.rightView = button
        searchField.rightViewMode = .unlessEditing
        searchField.partOffsets.right = positionAdjustment(for: icon)
    }

    private func updateIcons() {
        if let given = image(for: .search, state: .normal) {
            (searchField.leftView as? UIImageView)?.image = given
            givesSearchIcon = true
        } else if givesSearchIcon {
            (searchField.leftView as? UIImageView)?.image = UIImage(systemName: "magnifyingglass")
            givesSearchIcon = false
        }
        searchField.field.clearImage = image(for: .clear, state: .normal)
        searchField.partOffsets.left = positionAdjustment(for: .search)
        searchField.partOffsets.clear = positionAdjustment(for: .clear)
        searchField.partOffsets.text = searchTextPositionAdjustment
        searchField.setNeedsLayout()
        searchField.setNeedsDisplay()
    }

    /// Gives the field the images behind it that the bar has, when one of them is set.
    /// QUIRK: the field gets both images as soon as the bar has one for the normal state, which stands in for a missing
    /// one of the disabled state, whatever the program had set on the field. Without a normal image the field keeps
    /// what it has, so that taking the bar's image away changes nothing there, and neither does any other property of
    /// the bar. Observed on Mac Catalyst 27.0, pinned by runSearchBarImageTests.
    @nonobjc func updateFieldBackgrounds() {
        guard let normal = searchFieldBackgroundImage(for: .normal) else { return }
        searchField.background = normal
        searchField.disabledBackground = searchFieldBackgroundImage(for: .disabled) ?? normal
    }

    /// Lays out the field, the cancel button and the scope control.
    @nonobjc func layoutParts() {
        content.frame = bounds
        let cancelWidth = showsCancelButton ? content.cancel.sizeThatFits(bounds.size).width : nil
        let frames = SearchBarLayout.frames(width: bounds.width, prompt: prompt != nil, cancelWidth: cancelWidth,
                                            scopeCount: content.scopes.isHidden ? 0 : 1)
        searchField.frame = frames.field.offsetBy(dx: searchFieldBackgroundPositionAdjustment.horizontal,
                                                  dy: searchFieldBackgroundPositionAdjustment.vertical)
        if let frame = frames.cancel { content.cancel.frame = frame }
        if let frame = frames.scopeButtons.first { content.scopes.frame = frame }
    }

    // MARK: What the user does

    @objc private func compatSearchPressed() { delegate?.searchBarSearchButtonClicked?(self) }

    @objc private func compatCancelPressed() {
        delegate?.searchBarCancelButtonClicked?(self)
        observers.cancelled?()
    }

    @objc private func compatScopeChosen() {
        selectedScopeButtonIndex = content.scopes.selectedSegmentIndex
        delegate?.searchBar?(self, selectedScopeButtonIndexDidChange: selectedScopeButtonIndex)
        observers.scope?()
    }

    @objc private func compatAccessoryPressed() {
        if showsSearchResultsButton {
            delegate?.searchBarResultsListButtonClicked?(self)
        } else {
            delegate?.searchBarBookmarkButtonClicked?(self)
        }
    }

    // MARK: TextFieldOwner

    func fieldShouldBegin() -> Bool { delegate?.searchBarShouldBeginEditing?(self) ?? true }

    func fieldDidBegin() {
        delegate?.searchBarTextDidBeginEditing?(self)
        observers.began?()
    }

    func fieldShouldEnd() -> Bool { delegate?.searchBarShouldEndEditing?(self) ?? true }

    func fieldDidEnd() { delegate?.searchBarTextDidEndEditing?(self) }

    func fieldShouldChange(_ range: NSRange, to string: String) -> Bool {
        if #available(iOS 26.0, macCatalyst 26.0, *),
           let answer = delegate?.searchBar?(self, shouldChangeTextInRanges: [NSValue(range: range)], replacementText: string) { return answer }
        return delegate?.searchBar?(self, shouldChangeTextIn: range, replacementText: string) ?? true
    }

    func fieldDidChange() {
        delegate?.searchBar?(self, textDidChange: text ?? "")
        observers.text?()
    }
}
