import Foundation
import Observation

/// Logic for the add/edit form: holds what the user typed and checks it.
@MainActor
@Observable
final class OrderFormViewModel {
    // What the user types. Price is text because a TextField gives text.
    var customerName = ""
    var style = ""
    var fabric = ""
    var priceText = ""
    var deliveryDate: Date
    var errorMessage: String?

    private let existingOrder: TailorOrder?   // nil means "new order"
    private let now: () -> Date

    var isEditing: Bool { existingOrder != nil }
    var title: String { isEditing ? "Edit Order" : "New Order" }

    init(order: TailorOrder? = nil, now: @escaping () -> Date = { Date() }) {
        self.existingOrder = order
        self.now = now
        customerName = order?.customerName ?? ""
        style = order?.style ?? ""
        fabric = order?.fabric ?? ""
        priceText = order.map { String($0.price) } ?? ""
        // New orders default to one week from today.
        deliveryDate = order?.deliveryDate ?? now().addingTimeInterval(7 * 24 * 60 * 60)
    }

    /// Checks the input and builds the order, or throws the first problem found.
    func makeOrder() throws -> TailorOrder {
        let name = customerName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { throw OrderError.emptyName }

        let cleanStyle = style.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanStyle.isEmpty else { throw OrderError.emptyStyle }

        // Accept "15,000" as well as "15000".
        let digits = priceText
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespaces)
        guard let price = Int(digits), price > 0 else { throw OrderError.invalidPrice }

        // Only new orders must be in the future. An old order that is already
        // overdue can still be edited without changing its date.
        if !isEditing {
            let startOfToday = Calendar.current.startOfDay(for: now())
            guard deliveryDate >= startOfToday else { throw OrderError.pastDeliveryDate }
        }

        var order = existingOrder ?? TailorOrder(
            customerName: name, style: cleanStyle, fabric: "",
            price: price, deliveryDate: deliveryDate
        )
        // Keep the same id and status when editing; update everything typed.
        order.customerName = name
        order.style = cleanStyle
        order.fabric = fabric.trimmingCharacters(in: .whitespacesAndNewlines)
        order.price = price
        order.deliveryDate = deliveryDate
        return order
    }

    /// Validates, then saves through the orders ViewModel.
    /// Returns true if the screen can close; otherwise errorMessage explains why.
    func save(to ordersViewModel: OrdersViewModel) -> Bool {
        do {
            let order = try makeOrder()
            try ordersViewModel.save(order)
            errorMessage = nil
            return true
        } catch let error as OrderError {
            errorMessage = error.userMessage
            return false
        } catch {
            errorMessage = OrderError.saveFailed.userMessage
            return false
        }
    }
}
