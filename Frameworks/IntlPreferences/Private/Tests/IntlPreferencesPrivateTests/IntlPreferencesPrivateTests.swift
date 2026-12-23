import Testing
@testable import IntlPreferencesPrivate

/// The values are those of Apple's IntlUtility on macOS 27.0.
@Suite struct WritingTests {
    @Test(arguments: [
        ("en_US", ["latn"]), ("", ["latn"]), ("ar", ["latn", "arab"]), ("ar_AE", ["latn", "arab"]), ("ar_EG", ["arab", "latn"]), ("ar-EG", ["arab", "latn"]),
        ("fa_IR", ["arabext", "latn"]), ("ur_PK", ["latn", "arabext"]), ("hi_IN", ["latn", "deva"]), ("ne_NP", ["deva", "latn"]), ("my_MM", ["mymr", "latn"]),
        ("uz_Arab_AF", ["arabext", "latn"]), ("ta_IN", ["latn", "tamldec"]), ("ar_EG@numbers=latn", ["latn", "arab"]), ("en_US@numbers=arab", ["arab", "latn"]),
        ("en_US@calendar=gregorian;numbers=deva", ["deva", "latn"]), ("en-US-u-ca-buddhist-nu-thai", ["thai", "latn"]), ("en@numbers=bogus", ["bogus", "latn"]), ("xx_YY", ["latn"]), ("th_TH", ["latn"]), ("zh_CN", ["latn"]),
        ("zh_CN@numbers=hanidec", ["hanidec", "latn"]),
    ])
    func digits(locale: String, digits: [String]) {
        #expect(Writing.allDigits(locale: locale) == digits)
        #expect(Writing.digits(locale: locale) == digits[0])
    }
    @Test func directions() {
        for language in ["ar", "AR", "he", "iw", "yi", "ur", "ug", "ckb", "sd", "ps", "dv", "syr", "nqo", "fa", "ks", "uz-Arab", "uz_Arab", "ar-Arab", "pa-Aran", "ur-Aran", "ks-Aran"] {
            #expect(Writing.isRightToLeft(language: language), "\(language)")
        }
        for language in ["", "en", "ar_EG", "he-IL", "uz", "ar-Latn", "pa-Arab", "ks-Arab", "en-Arab", "ku", "az-Arab", "rhg", "ar@numbers=latn", "xx"] {
            #expect(!Writing.isRightToLeft(language: language), "\(language)")
        }
    }
}
