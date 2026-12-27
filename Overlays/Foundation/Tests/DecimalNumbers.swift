// NSNumber's and NSDecimalNumber's decimals, each way, against values that Foundation's documentation gives a decimal.
import Foundation

func check(_ holds: Bool, _ what: String) {
    if !holds { print("FAIL: \(what)"); exit(1) }
}

for text in ["0", "1", "-1", "12.5", "-0.001", "3.14159265358979323846264338327950288", "1e100", "-98765432109876543210"] {
    let decimal = Decimal(string: text)!
    let number = NSDecimalNumber(decimal: decimal)
    check(number.decimalValue == decimal, "\(text) comes back")
    check(number == NSDecimalNumber(string: text), "\(text) is the number of its text")
    check(number.stringValue == decimal.description, "\(text) is written alike")
}
let whole = NSNumber(value: 42).decimalValue
check(whole == 42, "a whole number")
check(NSNumber(value: -2.5).decimalValue == Decimal(string: "-2.5")!, "a fraction")
check(NSDecimalNumber(decimal: Decimal.nan) == NSDecimalNumber.notANumber, "not a number")
print("PASS: decimal numbers")
