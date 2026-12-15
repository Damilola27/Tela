import Foundation
import Testing
@testable import Tela

@MainActor
struct OrderFormViewModelTests {
    let today = Date(timeIntervalSince1970: 1_800_000_000)
    let oneDay: TimeInterval = 24 * 60 * 60

    /// A form already filled with valid input; each test breaks one thing.
    func makeValidForm() -> OrderFormViewModel {
        let form = OrderFormViewModel(now: { today })
        form.customerName = "Ada"
        form.style = "Kaftan"
        form.fabric = "Ankara"
        form.priceText = "15000"
        form.deliveryDate = today.addingTimeInterval(3 * oneDay)
        return form
    }

    @Test func emptyNameIsRejected() {
        let form = makeValidForm()
        form.customerName = "   "
        #expect(throws: OrderError.emptyName) { try form.makeOrder() }
    }

    @Test func emptyStyleIsRejected() {
        let form = makeValidForm()
        form.style = ""
        #expect(throws: OrderError.emptyStyle) { try form.makeOrder() }
    }

    @Test(arguments: ["", "abc", "0", "-500"])
    func invalidPriceIsRejected(priceText: String) {
        let form = makeValidForm()
        form.priceText = priceText
        #expect(throws: OrderError.invalidPrice) { try form.makeOrder() }
    }

    @Test func pastDeliveryDateIsRejectedForNewOrder() {
        let form = makeValidForm()
        form.deliveryDate = today.addingTimeInterval(-2 * oneDay)
        #expect(throws: OrderError.pastDeliveryDate) { try form.makeOrder() }
    }

    @Test func validInputBuildsCleanOrder() throws {
        let form = makeValidForm()
        form.customerName = "  Ada "
        form.priceText = "15,000"
        let order = try form.makeOrder()
        #expect(order.customerName == "Ada")
        #expect(order.price == 15000)
        #expect(order.status == .pending)
    }

    @Test func editingKeepsTheSameOrderID() throws {
        let original = TailorOrder(customerName: "Ada", style: "Kaftan", fabric: "", price: 15000,
                                   deliveryDate: today.addingTimeInterval(oneDay))
        let form = OrderFormViewModel(order: original, now: { today })
        form.style = "Agbada"
        let edited = try form.makeOrder()
        #expect(edited.id == original.id)
        #expect(edited.style == "Agbada")
        #expect(form.title == "Edit Order")
    }

    @Test func failedSaveShowsMessageInForm() {
        let repository = FakeOrderRepository()
        repository.shouldFailSave = true
        let ordersViewModel = OrdersViewModel(repository: repository)
        let form = makeValidForm()

        let didSave = form.save(to: ordersViewModel)

        #expect(didSave == false)
        #expect(form.errorMessage == OrderError.saveFailed.userMessage)
    }

    @Test func fileRepositoryKeepsOrdersAfterReload() throws {
        // Proves data survives: save with one repository, read back with a new one.
        let fileURL = FileManager.default.temporaryDirectory
            .appending(path: "Tela Test \(UUID().uuidString)/orders.json")
        defer { try? FileManager.default.removeItem(at: fileURL.deletingLastPathComponent()) }
        let order = TailorOrder(customerName: "Ada", style: "Kaftan", fabric: "Lace", price: 15000,
                                deliveryDate: today, createdAt: today)

        try FileOrderRepository(fileURL: fileURL).saveOrders([order])
        let loaded = try FileOrderRepository(fileURL: fileURL).loadOrders()

        #expect(loaded == [order])
    }
}
