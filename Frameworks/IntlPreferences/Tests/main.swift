import Foundation
import IntlPreferences

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}

check(IntlUtility.shared() === IntlUtility.shared(), "one for all")
for (locale, digits) in [("en_US", ["latn"]), ("ar_EG", ["arab", "latn"]), ("ur_PK", ["latn", "arabext"]), ("en_US@numbers=arab", ["arab", "latn"])] {
    check(IntlUtility.numberingSystems(forLocaleID: locale) == digits, locale)
    check(IntlUtility.numberingSystem(forLocaleID: locale) == digits[0] && IntlUtility.defaultNumberingSystem(forLocaleID: locale) == digits[0], locale)
}
check(IntlUtility.numberingSystem(forLocaleID: nil) == "latn" && IntlUtility.numberingSystems(forLocaleID: nil) == ["latn"], "no locale")
check(IntlUtility.shared().isBidiLanguage("he") && !IntlUtility.shared().isBidiLanguage("he-IL") && !IntlUtility.shared().isBidiLanguage("en"), "directions")
print("IntlPreferences tests passed")
