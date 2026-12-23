import Foundation
import IntlPreferencesPrivate

@objc @implementation
extension IntlUtility {
    @nonobjc private static let common = IntlUtility()

    @objc(sharedIntlUtility)
    class func shared() -> IntlUtility { common }
    @objc(numberingSystemForLocaleID:)
    class func numberingSystem(forLocaleID localeID: String?) -> String { Writing.digits(locale: localeID ?? "") }
    @objc(defaultNumberingSystemForLocaleID:)
    class func defaultNumberingSystem(forLocaleID localeID: String?) -> String { Writing.digits(locale: localeID ?? "") }
    @objc(numberingSystemsForLocaleID:)
    class func numberingSystems(forLocaleID localeID: String?) -> [String] { Writing.allDigits(locale: localeID ?? "") }
    @objc(isBidiLanguage:)
    func isBidiLanguage(_ language: String) -> Bool { Writing.isRightToLeft(language: language) }
}
