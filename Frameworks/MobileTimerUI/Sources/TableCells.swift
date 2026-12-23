import UIKit

@objc @implementation extension MTUIBaseTableViewCell {
    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setUp()
    }
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }

    @nonobjc private final func setUp() {
        backgroundColor = .systemGroupedBackground
        textLabel?.textColor = .white
        let selected = UIView()
        selected.backgroundColor = .quaternaryLabel
        selectedBackgroundView = selected
    }

    @objc func preferredHeight() -> Double { -1 }
}

@objc @implementation extension MTUIChevronTableViewCell {
    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        accessoryType = .disclosureIndicator
    }
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        accessoryType = .disclosureIndicator
    }
}
