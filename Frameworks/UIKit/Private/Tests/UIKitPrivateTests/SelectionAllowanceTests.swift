import Testing
@testable import UIKitPrivate

/// As observed on Mac Catalyst 27.0 by setting the switches of tables and collection views one after another.
@Suite struct SelectionAllowanceTests {
    @Test func severalAllowsSelecting() {
        var allowance = SelectionAllowance(allowsOne: false)
        #expect(allowance.amount == .none && !allowance.any)
        allowance.allowSeveral(true)
        #expect(allowance.amount == .several && allowance.any)
        allowance.allowSeveral(false)
        #expect(allowance.amount == .none)
        allowance.allowSeveral(true)
        allowance.allowSeveral(false, leavesOne: true)
        #expect(allowance.amount == .one)
    }

    @Test func notSelectingTurnsSeveralOff() {
        var allowance = SelectionAllowance(allowsOne: true)
        allowance.allowSeveral(true)
        allowance.allowAny(false)
        #expect(allowance.amount == .none && !allowance.several)
        allowance.allowSeveral(false, leavesOne: true)
        #expect(allowance.amount == .none)
        allowance.allowAny(true)
        #expect(allowance.amount == .one)
    }

    @Test func whatTablesForget() {
        #expect(SelectionAllowance.tableForgets(from: .several, to: .one, editing: false))
        #expect(!SelectionAllowance.tableForgets(from: .several, to: .none, editing: false))
        #expect(SelectionAllowance.tableForgets(from: .several, to: .none, editing: true))
        #expect(!SelectionAllowance.tableForgets(from: .one, to: .none, editing: true))
        #expect(!SelectionAllowance.tableForgets(from: .one, to: .several, editing: true))
    }

    @Test func editingForgets() {
        #expect(SelectionAllowance.keepsSelection(beginning: true, normally: .several, editing: .several))
        #expect(!SelectionAllowance.keepsSelection(beginning: false, normally: .several, editing: .several))
        #expect(!SelectionAllowance.keepsSelection(beginning: true, normally: .one, editing: .several))
        #expect(!SelectionAllowance.keepsSelection(beginning: true, normally: .several, editing: .one))
    }
}
