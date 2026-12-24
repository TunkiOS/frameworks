import CoreTextPrivate
import Testing

/// Observed on macOS 27.0.1 with `CFStringTokenizer`. The ICU that comes with Swift elsewhere finds the same words.
@Suite struct WordsTests {
    @Test(arguments: [
        ("ສະບາຍດີ ຂ້ອຍຮຽນພາສາລາວຢູ່ວຽງຈັນ", [0, 7, 8, 12, 15, 19, 22, 25]),
        ("မင်္ဂလာပါ ကျွန်တော်မြန်မာစာလေ့လာနေပါတယ်", [0, 7, 9, 10, 19, 25, 27, 32, 34, 36]),
        ("ខ្ញុំរៀនភាសាខ្មែរនៅភ្នំពេញ", [0, 5, 8, 17, 19]),
    ])
    func wordsWithoutSpaces(_ text: String, _ starts: [Int]) {
        #expect(Words.starts(Array(text.utf16)) == starts)
    }

    /// The two differ in some Thai words, so this has only starts that both find.
    @Test func thaiWords() {
        let starts = Words.starts(Array("สวัสดีครับ วันนี้อากาศดีมาก".utf16))
        #expect(starts.first == 0 && Set(starts).isSuperset(of: [6, 10, 11, 17, 22]))
    }

    @Test func otherScripts() {
        #expect(Words.starts(Array("two words".utf16)).isEmpty && Words.starts([]).isEmpty)
    }
}
