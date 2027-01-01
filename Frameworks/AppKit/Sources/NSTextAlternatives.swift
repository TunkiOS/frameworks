#if os(macOS)
import Foundation

@objc @implementation
extension NSTextAlternatives {
    private var primary = ""
    private var alternatives: [String] = []
    private var lowConfidence = true

    /// Keeps the strings.
    @objc(initWithPrimaryString:alternativeStrings:) init(primaryString: String, alternativeStrings: [String]) {
        primary = primaryString
        alternatives = alternativeStrings
        super.init()
    }

    /// The string shown.
    @objc var primaryString: String { primary }
    /// The other candidates.
    @objc var alternativeStrings: [String] { alternatives }

    /// Whether whoever gave the strings was not sure of the one shown.
    ///
    /// QUIRK: no header declares it; it is true for alternatives a program made, and UIKit sets it by the style of the text that
    /// is typed. Observed on macOS 27.0 with the two styles of UITextView's insertText, pinned by runTextKitMoreTests and UIKit's
    /// runTextAlternativeTests.
    @objc(isLowConfidence) private var isLowConfidence: Bool { lowConfidence }
    @objc(setIsLowConfidence:) private func setLowConfidence(_ value: Bool) { lowConfidence = value }

    /// Posts the selection notification, the string under "NSAlternativeString".
    @objc(noteSelectedAlternativeString:) func noteSelectedAlternativeString(_ alternativeString: String) {
        NotificationCenter.default.post(name: NSNotification.Name("NSTextAlternativesSelectedAlternativeStringNotification"), object: self,
                                        userInfo: ["NSAlternativeString": alternativeString])
    }

    /// Alternatives archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the primary string and the alternatives.
    ///
    /// QUIRK: the keys are "NSPrimary" and "NSAlternatives", with "NSLowConfidence", see `isLowConfidence`, and
    /// an "NSIdentifier" that is nil beside them; observed in the property list of an archive on macOS 27.0, pinned by
    /// runTextKitMoreTests.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(primary as NSString, forKey: "NSPrimary")
        coder.encode(alternatives as NSArray, forKey: "NSAlternatives")
        coder.encode(nil, forKey: "NSIdentifier")
        coder.encode(NSNumber(value: lowConfidence), forKey: "NSLowConfidence")
    }

    /// Reads the strings back.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        primary = coder.decodeObject(of: NSString.self, forKey: "NSPrimary") as String? ?? ""
        alternatives = coder.decodeObject(of: [NSArray.self, NSString.self], forKey: "NSAlternatives") as? [String] ?? []
        lowConfidence = coder.decodeObject(of: NSNumber.self, forKey: "NSLowConfidence")?.boolValue ?? true
        super.init()
    }
}
#endif
