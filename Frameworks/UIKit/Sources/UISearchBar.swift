import Foundation
import CoreGraphics
import UIKitPrivate

// UISearchBar: the field's text and the bar's options. The field and the
// controls are views, made and laid out in SearchBarParts.swift; the bar draws
// what is behind them and the prompt. Defaults are those observed on Mac
// Catalyst 27.0, pinned by the search bar tests.

/// A search bar icon in a control state.
struct SearchIconKey: Hashable {
    var icon: Int
    var state: UInt
}

@objc @implementation
extension UISearchBar {
    /// The field the text is kept and edited in. It starts with a search bar's input traits, which the
    /// bar and the field share from then on.
    @nonobjc final let searchField: UISearchTextField = {
        let field = UISearchTextField(frame: .zero)
        field.input.traits = InputTraitValues.searchBarDefaults
        return field
    }()

    /// The view that holds the field, the cancel button and the scope buttons.
    @nonobjc final let content = SearchBarContent(frame: .zero)
    /// Whether the field's icon is one the program gave.
    @nonobjc final var givesSearchIcon = false
    /// What a search controller listens to.
    @nonobjc final var observers = SearchBarObservers()
    /// What an archive holds and no property shows.
    @nonobjc final var archived = SearchBarArchivedValues()

    /// The bar's tint, which its field and buttons take from it.
    @objc public override var tintColor: UIColor! {
        get { super.tintColor }
        set { super.tintColor = newValue }
    }

    /// The search field's assistant item, as observed on Mac Catalyst 27.0: the bar and its field
    /// share one.
    @objc public override var inputAssistantItem: UITextInputAssistantItem { searchField.inputAssistantItem }
    @nonobjc final var lookToDictate = false
    @nonobjc final var translucentValue = true
    @nonobjc final var enabledValue = true
    @nonobjc final var resultsSelectedValue = false
    @nonobjc final var backgrounds: [BarImageKey: UIImage] = [:]
    @nonobjc final var fieldBackgrounds: [UInt: UIImage] = [:]
    @nonobjc final var icons: [SearchIconKey: UIImage] = [:]
    @nonobjc final var scopeBackgrounds: [UInt: UIImage] = [:]
    @nonobjc final var scopeDividers: [SearchIconKey: UIImage] = [:]
    @nonobjc final var scopeTitleAttributes: [UInt: [NSAttributedString.Key: Any]] = [:]
    @nonobjc final var iconAdjustments: [Int: UIOffset] = [:]

    /// A bar read from an archive: its text, buttons, scopes, looks and the field's input traits, on top of
    /// a view's own (see BarArchiving.swift).
    ///
    /// QUIRK: it is opaque, whatever the archive has; observed on Mac Catalyst 27.0, pinned by runBarDecodingDefaultTests.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        installParts()
        setUpBarSizing(from: coder)
        isOpaque = true
        decodeSearchBar(from: coder)
    }

    /// Writes the text, buttons, scopes, looks and input traits after a view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeSearchBar(to: coder)
    }

    // MARK: UITextInputTraits

    // The bar's input traits are its field's: setting one on either shows on the other, as observed on
    // Mac Catalyst 27.0 (runSearchArchivingTests).

    /// How typed words are capitalized.
    @objc private var autocapitalizationType: UITextAutocapitalizationType {
        get { searchField.input.traits.autocapitalization }
        set { searchField.input.traits.autocapitalization = newValue }
    }

    /// Whether typed words are corrected; not at first.
    @objc private var autocorrectionType: UITextAutocorrectionType {
        get { searchField.input.traits.autocorrection }
        set { searchField.input.traits.autocorrection = newValue }
    }

    /// Whether spelling is checked.
    @objc private var spellCheckingType: UITextSpellCheckingType {
        get { searchField.input.traits.spellChecking }
        set { searchField.input.traits.spellChecking = newValue }
    }

    /// Whether quotes are turned into typographic ones.
    @objc private var smartQuotesType: UITextSmartQuotesType {
        get { searchField.input.traits.smartQuotes }
        set { searchField.input.traits.smartQuotes = newValue }
    }

    /// Whether double hyphens are turned into dashes.
    @objc private var smartDashesType: UITextSmartDashesType {
        get { searchField.input.traits.smartDashes }
        set { searchField.input.traits.smartDashes = newValue }
    }

    /// Whether spaces are added and removed around pasted words.
    @objc private var smartInsertDeleteType: UITextSmartInsertDeleteType {
        get { searchField.input.traits.smartInsertDelete }
        set { searchField.input.traits.smartInsertDelete = newValue }
    }

    /// The keyboard offered.
    @objc private var keyboardType: UIKeyboardType {
        get { searchField.input.traits.keyboard }
        set { searchField.input.traits.keyboard = newValue }
    }

    /// The keyboard's look.
    @objc private var keyboardAppearance: UIKeyboardAppearance {
        get { searchField.input.traits.appearance }
        set { searchField.input.traits.appearance = newValue }
    }

    /// The Return key's title; "search" at first.
    @objc private var returnKeyType: UIReturnKeyType {
        get { searchField.input.traits.returnKey }
        set { searchField.input.traits.returnKey = newValue }
    }

    /// Whether the Return key is off while there is no text; it is at first.
    @objc private var enablesReturnKeyAutomatically: Bool {
        get { searchField.input.traits.enablesReturnKeyAutomatically }
        set { searchField.input.traits.enablesReturnKeyAutomatically = newValue }
    }

    /// Whether the text is hidden as it is typed.
    @objc(isSecureTextEntry) private func secureTextEntryGetter() -> Bool { searchField.input.traits.secure }
    @objc(setSecureTextEntry:) private func setSecureTextEntry(_ secure: Bool) { searchField.isSecureTextEntry = secure }

    /// The kind of content expected.
    @objc private var textContentType: UITextContentType? {
        get { searchField.input.traits.contentType }
        set { searchField.input.traits.contentType = newValue }
    }

    /// A bar at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        installParts()
        setUpBarSizing()
    }

    /// Places the field and the buttons.
    @objc public override func layoutSubviews() {
        super.layoutSubviews()
        layoutParts()
    }

    // MARK: First responder

    // QUIRK: the bar passes editing on to its field, and says it is first responder while the field is; observed on Mac
    // Catalyst 27.0, pinned by runSearchBarEditingTests.

    /// Whether the field can be edited.
    @objc public override var canBecomeFirstResponder: Bool { searchField.canBecomeFirstResponder }

    /// Whether the field is being edited.
    @objc public override var isFirstResponder: Bool { searchField.isFirstResponder }

    /// Begins editing the field.
    @objc public override func becomeFirstResponder() -> Bool { searchField.becomeFirstResponder() }

    /// Ends editing the field.
    @objc public override func resignFirstResponder() -> Bool { searchField.resignFirstResponder() }

    /// The old look.
    @objc var barStyle: UIBarStyle = .default

    /// The delegate, which is not retained.
    @objc weak var delegate: (any UISearchBarDelegate)?

    /// The text; nil is kept as the empty string. Setting it does not tell the delegate.
    @objc var text: String? {
        get { searchField.text ?? "" }
        set {
            searchField.text = newValue ?? ""
            setNeedsDisplay()
            observers.text?()
        }
    }

    /// A line above the field, nil for none.
    @objc var prompt: String? {
        didSet { setNeedsDisplay(); setNeedsLayout(); invalidateIntrinsicContentSize() }
    }

    /// What the empty field shows.
    @objc var placeholder: String? {
        get { searchField.placeholder }
        set {
            searchField.placeholder = newValue
            setNeedsDisplay()
        }
    }

    /// Whether the bookmark button shows; false at first.
    @objc var showsBookmarkButton = false {
        didSet { updateParts() }
    }

    /// Whether the cancel button shows; false at first.
    @objc var showsCancelButton = false {
        didSet { updateParts() }
    }

    /// Whether the results list button shows; false at first.
    @objc var showsSearchResultsButton = false {
        didSet { updateParts() }
    }

    /// Whether the results list button is selected.
    @objc(searchResultsButtonSelected) var isSearchResultsButtonSelected: Bool {
        @objc(isSearchResultsButtonSelected) get { resultsSelectedValue }
        set { resultsSelectedValue = newValue; updateParts() }
    }

    /// Shows or hides the cancel button.
    @objc(setShowsCancelButton:animated:) func setShowsCancelButton(_ showsCancelButton: Bool, animated: Bool) {
        self.showsCancelButton = showsCancelButton
    }

    /// The bar's background color, nil for the system's.
    @objc var barTintColor: UIColor? {
        didSet { setNeedsDisplay() }
    }

    /// How the bar is drawn.
    @objc var searchBarStyle: UISearchBar.Style = .default {
        didSet { setNeedsDisplay() }
    }

    /// Whether the background lets content through; true at first.
    @objc(translucent) var isTranslucent: Bool {
        @objc(isTranslucent) get { translucentValue }
        set {
            translucentValue = newValue
            archived.translucence = newValue ? BarTranslucence.translucent : BarTranslucence.opaque
        }
    }

    /// The scope buttons' titles, nil for none.
    @objc var scopeButtonTitles: [String]? {
        didSet { updateParts() }
    }

    /// The selected scope button's position, kept as given; setting it does not tell the delegate.
    @objc var selectedScopeButtonIndex = 0 {
        didSet { updateParts() }
    }

    /// Whether the scope buttons show; false at first.
    @objc var showsScopeBar = false {
        didSet { updateParts(); invalidateIntrinsicContentSize() }
    }

    /// Shows or hides the scope buttons.
    @objc(setShowsScopeBar:animated:) func setShowsScopeBar(_ show: Bool, animated animate: Bool) {
        showsScopeBar = show
    }

    /// A view for above the keyboard while the field is edited.
    @objc public override var inputAccessoryView: UIView? {
        get { accessoryView }
        set { accessoryView = newValue }
    }
    @nonobjc final var accessoryView: UIView?

    /// Whether the user can use the bar; true at first.
    /// QUIRK: changing it changes whether the bar takes touches and whether its field is enabled, while setting it to
    /// what it is changes neither; observed on Mac Catalyst 27.0, pinned by runSearchBarEditingTests.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { enabledValue }
        set {
            guard newValue != enabledValue else { return }
            enabledValue = newValue
            isUserInteractionEnabled = newValue
            searchField.isEnabled = newValue
            setNeedsDisplay()
        }
    }

    /// The image behind the bar, for any position with default metrics.
    @objc var backgroundImage: UIImage? {
        get { backgrounds[BarImageKey(position: UIBarPosition.any.rawValue, metrics: UIBarMetrics.default.rawValue)] }
        set { setBackgroundImage(newValue, for: .any, barMetrics: .default) }
    }

    /// The image behind the scope buttons.
    @objc var scopeBarBackgroundImage: UIImage?

    /// Sets the background image for a position and metrics.
    @objc(setBackgroundImage:forBarPosition:barMetrics:)
    func setBackgroundImage(_ backgroundImage: UIImage?, for barPosition: UIBarPosition, barMetrics: UIBarMetrics) {
        backgrounds[BarImageKey(position: barPosition.rawValue, metrics: barMetrics.rawValue)] = backgroundImage
        setNeedsDisplay()
    }

    /// The background image set for a position and metrics.
    @objc(backgroundImageForBarPosition:barMetrics:)
    func backgroundImage(for barPosition: UIBarPosition, barMetrics: UIBarMetrics) -> UIImage? {
        backgrounds[BarImageKey(position: barPosition.rawValue, metrics: barMetrics.rawValue)]
    }

    /// Sets the image behind the field for a control state.
    @objc(setSearchFieldBackgroundImage:forState:) func setSearchFieldBackgroundImage(_ backgroundImage: UIImage?, for state: UIControl.State) {
        guard fieldBackgrounds[state.rawValue] !== backgroundImage else { return }
        fieldBackgrounds[state.rawValue] = backgroundImage
        if state == .normal || state == .disabled { updateFieldBackgrounds() }
    }

    /// The image behind the field for a control state.
    @objc(searchFieldBackgroundImageForState:) func searchFieldBackgroundImage(for state: UIControl.State) -> UIImage? {
        fieldBackgrounds[state.rawValue]
    }

    /// Sets an icon's image for a control state.
    @objc(setImage:forSearchBarIcon:state:) func setImage(_ iconImage: UIImage?, for icon: UISearchBar.Icon, state: UIControl.State) {
        icons[SearchIconKey(icon: icon.rawValue, state: state.rawValue)] = iconImage
        updateParts()
    }

    /// An icon's image for a control state, nil when none was set. The clear button's highlighted
    /// image falls back to its normal one.
    @objc(imageForSearchBarIcon:state:) func image(for icon: UISearchBar.Icon, state: UIControl.State) -> UIImage? {
        if let found = icons[SearchIconKey(icon: icon.rawValue, state: state.rawValue)] { return found }
        // QUIRK: the clear icon's normal image is also returned for the highlighted state when no
        // highlighted image was set; observed by a black-box program on Mac Catalyst 27.0, pinned by
        // runSearchBarTests.
        if icon == .clear, state == .highlighted { return icons[SearchIconKey(icon: icon.rawValue, state: 0)] }
        return nil
    }

    /// Sets the image behind the scope buttons for a control state.
    @objc(setScopeBarButtonBackgroundImage:forState:) func setScopeBarButtonBackgroundImage(_ backgroundImage: UIImage?, for state: UIControl.State) {
        scopeBackgrounds[state.rawValue] = backgroundImage
        content.scopes.setBackgroundImage(backgroundImage, for: state, barMetrics: .default)
    }

    /// The image behind the scope buttons for a control state.
    @objc(scopeBarButtonBackgroundImageForState:) func scopeBarButtonBackgroundImage(for state: UIControl.State) -> UIImage? {
        scopeBackgrounds[state.rawValue]
    }

    /// Sets the divider between scope buttons in two states.
    @objc(setScopeBarButtonDividerImage:forLeftSegmentState:rightSegmentState:)
    func setScopeBarButtonDividerImage(_ dividerImage: UIImage?, forLeftSegmentState leftState: UIControl.State, rightSegmentState rightState: UIControl.State) {
        scopeDividers[SearchIconKey(icon: Int(leftState.rawValue), state: rightState.rawValue)] = dividerImage
        content.scopes.setDividerImage(dividerImage, forLeftSegmentState: leftState, rightSegmentState: rightState, barMetrics: .default)
    }

    /// The divider between scope buttons in two states.
    @objc(scopeBarButtonDividerImageForLeftSegmentState:rightSegmentState:)
    func scopeBarButtonDividerImage(forLeftSegmentState leftState: UIControl.State, rightSegmentState rightState: UIControl.State) -> UIImage? {
        scopeDividers[SearchIconKey(icon: Int(leftState.rawValue), state: rightState.rawValue)]
    }

    /// Sets the attributes of the scope buttons' titles for a control state.
    @objc(setScopeBarButtonTitleTextAttributes:forState:)
    func setScopeBarButtonTitleTextAttributes(_ attributes: [NSAttributedString.Key: Any]?, for state: UIControl.State) {
        scopeTitleAttributes[state.rawValue] = attributes
        content.scopes.setTitleTextAttributes(attributes, for: state)
    }

    /// The attributes of the scope buttons' titles for a control state.
    @objc(scopeBarButtonTitleTextAttributesForState:)
    func scopeBarButtonTitleTextAttributes(for state: UIControl.State) -> [NSAttributedString.Key: Any]? {
        scopeTitleAttributes[state.rawValue]
    }

    /// How far the field's background is moved.
    @objc var searchFieldBackgroundPositionAdjustment = UIOffset(horizontal: 0, vertical: 0) {
        didSet { updateParts() }
    }

    /// How far the text is moved in the field.
    @objc var searchTextPositionAdjustment = UIOffset(horizontal: 0, vertical: 0) {
        didSet { updateParts() }
    }

    /// Sets how far an icon is moved.
    @objc(setPositionAdjustment:forSearchBarIcon:) func setPositionAdjustment(_ adjustment: UIOffset, for icon: UISearchBar.Icon) {
        iconAdjustments[icon.rawValue] = adjustment
        updateParts()
    }

    /// How far an icon is moved, zero unless set.
    @objc(positionAdjustmentForSearchBarIcon:) func positionAdjustment(for icon: UISearchBar.Icon) -> UIOffset {
        iconAdjustments[icon.rawValue] ?? UIOffset(horizontal: 0, vertical: 0)
    }

    /// Where the bar sits: what the delegate says, else at the top.
    @objc var barPosition: UIBarPosition {
        delegate?.position?(forBar: self) ?? .top
    }

    /// The bar's own height and no width of its own, for Auto Layout.
    @objc public override var intrinsicContentSize: CGSize { barIntrinsicSize }

    /// The width given, and the height of the field row with the prompt and scope rows that show.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: size.width, height: SearchBarLayout.height(prompt: prompt != nil, scopeBar: showsScopeBar))
    }

    /// Draws the background and the prompt; the rest are views.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        if searchBarStyle != .minimal {
            if let image = backgroundImage(for: barPosition, barMetrics: .default) ?? backgroundImage {
                image.draw(in: bounds)
            } else {
                ctx.setFillColor((barTintColor ?? UIColor(white: 0.97, alpha: 1)).cgColor)
                ctx.fill(bounds)
            }
        }
        if let prompt = prompt as NSString? {
            let row = CGRect(x: 0, y: 0, width: bounds.width, height: BarSizes.prompt)
            let attributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 17, weight: .regular), .foregroundColor: UIColor.black]
            let size = prompt.size(withAttributes: attributes)
            prompt.draw(at: CGPoint(x: row.midX - size.width / 2, y: row.midY - size.height / 2), withAttributes: attributes)
        }
    }
}
