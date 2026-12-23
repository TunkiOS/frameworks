import UIKit

@objc @implementation extension MTUIGlyphTimeView {
    var timeLabel = UILabel()
    var glyphImageView = UIImageView()
    var glyphName: String?
    var style: UInt = 0

    @objc(initWithFont:textColor:glyphName:style:) init(font: UIFont?, textColor: UIColor?, glyphName: String?, style: UInt) {
        self.glyphName = glyphName
        self.style = style
        super.init(frame: .zero)
        if let font { timeLabel.font = font }
        if let textColor { timeLabel.textColor = textColor }
        // QUIRK: the symbol's size is 1.2 times the height of the font's capitals. Observed on macOS 27.0 with fonts of 12, 17, 34 and 60
        // points; pinned by testGlyphs in Tests/main.swift.
        setupGlyphName(glyphName, size: timeLabel.font.capHeight * 1.2, glyphColor: textColor)
        for view in [glyphImageView, timeLabel] {
            view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(view)
        }
        NSLayoutConstraint.activate([
            glyphImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            glyphImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            timeLabel.leadingAnchor.constraint(equalTo: glyphImageView.trailingAnchor, constant: style == 1 ? 5 : 2),
            timeLabel.topAnchor.constraint(equalTo: topAnchor),
            timeLabel.bottomAnchor.constraint(equalTo: bottomAnchor),
            timeLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])
    }
    public required init?(coder: NSCoder) { super.init(coder: coder) }

    @objc(setupGlyphName:size:glyphColor:) func setupGlyphName(_ glyphName: String?, size: Double, glyphColor color: UIColor?) {
        self.glyphName = glyphName
        let image = glyphName.flatMap { UIImage(systemName: $0, withConfiguration: UIImage.SymbolConfiguration(pointSize: size, weight: .regular)) }
        glyphImageView.image = color.flatMap { image?.withTintColor($0, renderingMode: .alwaysOriginal) } ?? image
    }

    @objc(setComponentColor:) func setComponentColor(_ color: UIColor?) {
        timeLabel.textColor = color
        if let color { glyphImageView.image = glyphImageView.image?.withTintColor(color, renderingMode: .alwaysOriginal) }
    }
}
