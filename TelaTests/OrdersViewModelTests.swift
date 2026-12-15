import Foundation
import Testing
@testable import Tela

@MainActor
struct OrdersViewModelTests {
    // A fixed "today" so the tests give the same result every day.
    let today = Date(timeIntervalSince1970: 1_800_000_000)
    let oneDay: TimeInterval = 24 * 60 * 60

    func makeOrder(daysFromToday days: Double, status: OrderStatus = .pending) -> TailorOrder {
        TailorOrder(customerName: "Ada", style: "Kaftan", fabric: "Ankara", price: 15000,
                    deliveryDate: today.addingTimeInterval(days * oneDay), status: status)
    }

    @Test func loadingFromEmptyStorageGivesEmptyList() {
        let viewModel = OrdersViewModel(repository: FakeOrderRepository())
        viewModel.load()
        #expect(viewModel.orders.isEmpty)
        #expect(viewModel.errorMessage == nil)
    }

    @Test func failedLoadShowsMessage() {
        let repository = FakeOrderRepository()
        repository.shouldFailLoad = true
        let viewModel = OrdersViewModel(repository: repository)
        viewModel.load()
        #expect(viewModel.errorMessage == OrderError.loadFailed.userMessage)
    }

    @Test func advancingMovesToNextStatusAndSaves() {
        let order = makeOrder(daysFromToday: 5)
        let repository = FakeOrderRepository(orders: [order])
        let viewModel = OrdersViewModel(repository: repository)
        viewModel.load()

        viewModel.advanceStatus(of: order)

        #expect(viewModel.orders.first?.status == .sewing)
        #expect(repository.storedOrders.first?.status == .sewing)
    }

    @Test func deliveredIsTheLastStatus() {
        #expect(OrderStatus.delivered.next == .delivered)
        #expect(OrderStatus.delivered.canAdvance == false)
    }

    @Test func dueSoonOnlyForUndeliveredOrdersWithinThreeDays() {
        let viewModel = OrdersViewModel(repository: FakeOrderRepository(), now: { today })
        #expect(viewModel.isDueSoon(makeOrder(daysFromToday: 2)))
        #expect(!viewModel.isDueSoon(makeOrder(daysFromToday: 10)))
        #expect(!viewModel.isDueSoon(makeOrder(daysFromToday: 2, status: .delivered)))
    }

    @Test func pastUndeliveredOrderIsLabelledOverdue() {
        let viewModel = OrdersViewModel(repository: FakeOrderRepository(), now: { today })
        #expect(viewModel.dueLabel(for: makeOrder(daysFromToday: -1)) == "Overdue")
        #expect(viewModel.dueLabel(for: makeOrder(daysFromToday: -1, status: .delivered)) == nil)
    }

    @Test func ordersAreSortedByDeliveryDate() {
        let later = makeOrder(daysFromToday: 9)
        let sooner = makeOrder(daysFromToday: 1)
        let viewModel = OrdersViewModel(repository: FakeOrderRepository(orders: [later, sooner]))
        viewModel.load()
        #expect(viewModel.sortedOrders.map(\.id) == [sooner.id, later.id])
    }

    @Test func failedSaveKeepsOldListAndShowsMessage() {
        let order = makeOrder(daysFromToday: 5)
        let repository = FakeOrderRepository(orders: [order])
        let viewModel = OrdersViewModel(repository: repository)
        viewModel.load()
        repository.shouldFailSave = true

        viewModel.advanceStatus(of: order)

        #expect(viewModel.orders.first?.status == .pending)   // unchanged
        #expect(viewModel.errorMessage == OrderError.saveFailed.userMessage)
    }

    @Test func deleteRemovesTheOrder() {
        let order = makeOrder(daysFromToday: 5)
        let repository = FakeOrderRepository(orders: [order])
        let viewModel = OrdersViewModel(repository: repository)
        viewModel.load()

        viewModel.delete(at: IndexSet(integer: 0))

        #expect(viewModel.orders.isEmpty)
        #expect(repository.storedOrders.isEmpty)
    }
}
