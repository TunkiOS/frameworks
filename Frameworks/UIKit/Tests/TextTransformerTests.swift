import Foundation
import UIKit

// A button configuration's title and subtitle transformers and UIKit's attribute scope. The values were
// observed on the system's UIKit on Mac Catalyst 27.0.

func runTextTransformerTests() {
    var container = AttributeContainer()
    container.uiKit.font = UIFont.systemFont(ofSize: 21)
    container.uiKit.kern = 2
    let text = (try? NSAttributedString(AttributedString("A", attributes: container), including: \.uiKit)) ?? NSAttributedString()
    check((text.attribute(.font, at: 0, effectiveRange: nil) as? UIFont)?.pointSize == 21, "the scope's font becomes the font key")
    check(text.attribute(.kern, at: 0, effectiveRange: nil) as? CGFloat == 2, "and its kern the kern key")
    let back = try? AttributedString(NSAttributedString(string: "B", attributes: [.foregroundColor: UIColor.red]), including: \.uiKit)
    check(back?.runs.first?.uiKit.foregroundColor == UIColor.red, "a color key comes back in the scope")

    var seenTitleFont: CGFloat = 0, seenSubtitleFont: CGFloat = 0, sawColor = false
    var configuration = UIButton.Configuration.filled()
    configuration.title = "Hello"
    configuration.subtitle = "Sub"
    configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
        var outgoing = incoming
        seenTitleFont = incoming.uiKit.font?.pointSize ?? 0
        sawColor = incoming.uiKit.foregroundColor != nil
        outgoing.uiKit.font = UIFont.systemFont(ofSize: 30)
        outgoing.uiKit.foregroundColor = UIColor.red
        return outgoing
    }
    configuration.subtitleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
        var outgoing = incoming
        seenSubtitleFont = incoming.uiKit.font?.pointSize ?? 0
        outgoing.uiKit.kern = 3
        return outgoing
    }
    check(configuration.titleTextAttributesTransformer != nil, "the configuration keeps the title transformer")
    let button = UIButton(configuration: configuration)
    button.layoutIfNeeded()
    check(seenTitleFont == 17 && sawColor, "the title transformer is given the title font and a color")
    check(seenSubtitleFont == 13, "the subtitle transformer is given the subtitle font")
    check(button.titleLabel?.font.pointSize == 30 && button.titleLabel?.textColor == UIColor.red, "the title label shows what it returns")
    check(button.subtitleLabel?.attributedText?.attribute(.kern, at: 0, effectiveRange: nil) as? CGFloat == 3,
          "the subtitle label shows what it returns")
    var plain = UIButton.Configuration.filled()
    plain.title = "Hello"
    plain.subtitle = "Sub"
    let untransformed = UIButton(configuration: plain).intrinsicContentSize
    check(button.intrinsicContentSize.height > untransformed.height && button.intrinsicContentSize.width > untransformed.width,
          "the transformed title sizes the button")

    var attributed = UIButton.Configuration.plain()
    var small9 = AttributeContainer()
    small9.uiKit.font = UIFont.systemFont(ofSize: 9)
    attributed.attributedTitle = AttributedString("X", attributes: small9)
    var seenOwnFont: CGFloat = 0
    attributed.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
        seenOwnFont = incoming.uiKit.font?.pointSize ?? 0
        return incoming
    }
    let small = UIButton(configuration: attributed)
    small.layoutIfNeeded()
    check(seenOwnFont == 9 && small.titleLabel?.font.pointSize == 9, "an attributed title's own font goes to the transformer")
}
