import Foundation
import CoreGraphics

// The find bar: a field for the text to find, how many matches there are, the
// buttons that go between them, the options, and the replacement's row. It
// lies at the foot of the view that is searched, which Apple's description
// of the find interaction allows where no keyboard shows. The look is this
// framework's own.

/// The bar of a find interaction, while its navigator shows.
final class FindBar: UIView, UITextFieldDelegate, MadeBySuperview {
    private static let rowHeight: CGFloat = 44, margin: CGFloat = 8
    private weak var interaction: UIFindInteraction?
    let searchField = UISearchTextField(frame: .zero)
    let replacementField = UITextField(frame: .zero)
    let countLabel = UILabel()
    let previousButton = UIButton(type: .system)
    let nextButton = UIButton(type: .system)
    let optionsButton = UIButton(type: .system)
    let doneButton = UIButton(type: .system)
    let replaceButton = UIButton(type: .system)
    let replaceAllButton = UIButton(type: .system)
    private var replaces = false
    private lazy var optionsMenu = UIEditMenuInteraction(delegate: self)

    init(interaction: UIFindInteraction) {
        self.interaction = interaction
        super.init(frame: .zero)
        backgroundColor = UIColor(white: 0.93, alpha: 1)
        autoresizingMask = [.flexibleWidth, .flexibleTopMargin]
        searchField.placeholder = "Find"
        searchField.autocorrectionType = .no
        searchField.autocapitalizationType = .none
        searchField.returnKeyType = .search
        replacementField.placeholder = "Replace"
        replacementField.borderStyle = .roundedRect
        for field in [searchField, replacementField] { field.delegate = self }
        countLabel.font = UIFont.systemFont(ofSize: 13)
        countLabel.textColor = .gray
        let titles: [(UIButton, String, String)] = [(previousButton, "\u{2303}", "Previous"), (nextButton, "\u{2304}", "Next"), (optionsButton, "\u{22EF}", "Options"),
                                                    (doneButton, "Done", "Done"), (replaceButton, "Replace", "Replace"), (replaceAllButton, "All", "Replace All")]
        for (button, title, label) in titles {
            button.setTitle(title, for: .normal)
            button.accessibilityLabel = label
        }
        [searchField, countLabel, previousButton, nextButton, optionsButton, doneButton, replacementField, replaceButton, replaceAllButton].forEach(addSubview)
        searchField.addAction(menuAction { [weak self] _ in self?.typed() }, for: .editingChanged)
        replacementField.addAction(menuAction { [weak self] _ in self?.interaction?.findRecord.replacementText = self?.replacementField.text }, for: .editingChanged)
        previousButton.addAction(menuAction { [weak self] _ in self?.interaction?.findPrevious() }, for: .touchUpInside)
        nextButton.addAction(menuAction { [weak self] _ in self?.interaction?.findNext() }, for: .touchUpInside)
        doneButton.addAction(menuAction { [weak self] _ in self?.interaction?.dismissFindNavigator() }, for: .touchUpInside)
        replaceButton.addAction(menuAction { [weak self] _ in self?.replace(all: false) }, for: .touchUpInside)
        replaceAllButton.addAction(menuAction { [weak self] _ in self?.replace(all: true) }, for: .touchUpInside)
        optionsButton.addInteraction(optionsMenu)
        optionsButton.addAction(menuAction { [weak self] _ in self?.showOptions() }, for: .touchUpInside)
    }

    required init?(coder: NSCoder) { nil }

    /// Shows the bar at the foot of a view, with the replacement's row or without, ready to be typed into.
    func open(over view: UIView, replacing: Bool) {
        replaces = replacing
        place(over: view)
        update()
        if !searchField.isEditing, !replacementField.isEditing { _ = searchField.becomeFirstResponder() }
    }

    /// Puts the bar at the foot of a view, in front of it.
    func place(over view: UIView) {
        let host = view.superview ?? view
        let height = Self.rowHeight * (replaces ? 2 : 1)
        frame = CGRect(x: view.frame.minX, y: view.frame.maxY - height, width: view.frame.width, height: height)
        if superview !== host { host.addSubview(self) } else { host.bringSubview(toFront: self) }
        setNeedsLayout()
    }

    /// Takes the bar away.
    func close() {
        optionsMenu.dismissMenu()
        for field in [searchField, replacementField] where field.isFirstResponder { _ = field.resignFirstResponder() }
        removeFromSuperview()
    }

    /// Shows the texts and the count again, and what can be done.
    func update() {
        guard let interaction, let session = interaction.findRecord.session else { return }
        let query = interaction.findRecord.searchText ?? "", replacement = interaction.findRecord.replacementText ?? ""
        if searchField.text != query { searchField.text = query }
        if replacementField.text != replacement { replacementField.text = replacement }
        let count = session.resultCount, index = session.highlightedResultIndex
        switch session.searchResultDisplayStyle {
        case _ where query.isEmpty: countLabel.text = nil
        case .none: countLabel.text = nil
        case .currentAndTotal where count > 0 && index != NSNotFound: countLabel.text = "\(index + 1) of \(count)"
        default: countLabel.text = count == 0 ? "Not Found" : "\(count) Found"
        }
        previousButton.isEnabled = count > 0
        nextButton.isEnabled = count > 0
        replaceButton.isEnabled = session.allowsReplacementForCurrentlyHighlightedResult
        replaceAllButton.isEnabled = session.allowsReplacement && count > 0
        let shows = replaces && session.supportsReplacement
        for view in [replacementField, replaceButton, replaceAllButton] as [UIView] { view.isHidden = !shows }
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        func row(_ y: CGFloat, field: UIView, trailing: [UIView]) {
            var right = bounds.width - Self.margin
            for view in trailing.reversed() {
                let width = max(view.sizeThatFits(bounds.size).width.rounded(.up), view === countLabel ? 0 : 28)
                view.frame = CGRect(x: right - width, y: y + 6, width: width, height: 32)
                right -= width + Self.margin
            }
            field.frame = CGRect(x: Self.margin, y: y + 6, width: max(right - Self.margin, 0), height: 32)
        }
        row(0, field: searchField, trailing: [countLabel, previousButton, nextButton, optionsButton, doneButton])
        row(Self.rowHeight, field: replacementField, trailing: [replaceButton, replaceAllButton])
    }

    // MARK: What the user does

    /// The options the bar's own searches use.
    private var options: UITextSearchOptions {
        let made = UITextSearchOptions()
        if let record = interaction?.findRecord {
            made.compareOptions = record.ignoresCase ? .caseInsensitive : []
            made.method = record.wholeWords ? .fullWord : .contains
        }
        return made
    }

    /// Searches for what the field has.
    private func typed() {
        guard let interaction, let session = interaction.findRecord.session else { return }
        interaction.findRecord.searchText = searchField.text
        session.performSearch(query: searchField.text ?? "", options: options)
        update()
    }

    private func replace(all: Bool) {
        guard let interaction, let session = interaction.findRecord.session, let query = searchField.text, !query.isEmpty else { return }
        let replacement = replacementField.text ?? ""
        if all {
            session.replaceAll(searchQuery: query, replacementString: replacement, options: options)
        } else {
            session.performSingleReplacement(query: query, replacementString: replacement, options: options)
        }
        update()
    }

    /// The Return key goes to the next match.
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === searchField { interaction?.findNext() } else { replace(all: false) }
        return true
    }

    private func showOptions() {
        optionsMenu.presentEditMenu(with: UIEditMenuConfiguration(_compatIdentifier: nil, sourcePoint: CGPoint(x: optionsButton.bounds.midX, y: 0)))
    }

    /// The options' menu: the program's, made of the bar's elements, or those elements.
    func makeOptionsMenu() -> UIMenu {
        guard let interaction else { return plainMenu(of: []) }
        let record = interaction.findRecord
        func toggle(_ title: String, _ value: ReferenceWritableKeyPath<FindInteractionRecord, Bool>) -> UIAction {
            let on = record[keyPath: value]
            return menuAction(on ? "\u{2713} \(title)" : title, isOn: on) { [weak self] _ in
                record[keyPath: value].toggle()
                self?.typed()
            }
        }
        let elements: [UIMenuElement] = [toggle("Ignore Case", \.ignoresCase), toggle("Whole Words", \.wholeWords)]
        return record.optionsMenuProvider?(elements) ?? plainMenu(of: elements)
    }
}

extension FindBar: UIEditMenuInteractionDelegate {
    func editMenuInteraction(_ interaction: UIEditMenuInteraction, menuFor configuration: UIEditMenuConfiguration, suggestedActions: [UIMenuElement]) -> UIMenu? {
        makeOptionsMenu()
    }
}
