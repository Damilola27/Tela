import Foundation
import Observation

/// Logic for the order list and the order detail screens.
/// It holds the orders in memory and asks the repository to save every change.
@MainActor
@Observable
final class OrdersViewModel {
    private(set) var orders: [TailorOrder] = []
    var errorMessage: String?

    private let repository: OrderRepository
    private let now: () -> Date   // injected so tests can fix "today"

    init(repository: OrderRepository, now: @escaping () -> Date = { Date() }) {
        self.repository = repository
        self.now = now
    }

    // MARK: - What the screens read

    /// Orders with the earliest delivery date first.
    var sortedOrders: [TailorOrder] {
        orders.sorted { $0.deliveryDate < $1.deliveryDate }
    }

    /// Bound to the error alert: true while there is a message to show.
    var isShowingError: Bool {
        get { errorMessage != nil }
        set { if !newValue { errorMessage = nil } }
    }

    func order(withID id: UUID) -> TailorOrder? {
        orders.first { $0.id == id }
    }

    /// Not delivered and the delivery date has already passed.
    func isOverdue(_ order: TailorOrder) -> Bool {
        order.status.canAdvance && order.deliveryDate < now()
    }

    /// Not delivered and due within the next 3 days.
    func isDueSoon(_ order: TailorOrder) -> Bool {
        let threeDaysAhead = now().addingTimeInterval(3 * 24 * 60 * 60)
        return order.status.canAdvance
            && order.deliveryDate >= now()
            && order.deliveryDate <= threeDaysAhead
    }

    /// The warning shown on a row, or nil if there is nothing to warn about.
    func dueLabel(for order: TailorOrder) -> String? {
        if isOverdue(order) { return "Overdue" }
        if isDueSoon(order) { return "Due soon" }
        return nil
    }

    // MARK: - Actions

    func load() {
        do {
            orders = try repository.loadOrders()
        } catch {
            orders = []
            errorMessage = OrderError.loadFailed.userMessage
        }
    }

    /// Adds a new order or replaces an existing one with the same id.
    /// Throws OrderError.saveFailed so the form can show the message itself.
    func save(_ order: TailorOrder) throws {
        var updated = orders
        if let index = updated.firstIndex(where: { $0.id == order.id }) {
            updated[index] = order
        } else {
            updated.append(order)
        }
        try persist(updated)
    }

    func advanceStatus(of order: TailorOrder) {
        var changed = order
        changed.status = order.status.next
        do {
            try save(changed)
        } catch {
            errorMessage = OrderError.saveFailed.userMessage
        }
    }

    /// Offsets come from the list, which shows sortedOrders.
    func delete(at offsets: IndexSet) {
        let idsToDelete = offsets.map { sortedOrders[$0].id }
        let remaining = orders.filter { !idsToDelete.contains($0.id) }
        do {
            try persist(remaining)
        } catch {
            errorMessage = OrderError.saveFailed.userMessage
        }
    }

    /// Save to disk FIRST, and only update the screen if the save worked.
    /// That way the screen never shows something that is not really saved.
    private func persist(_ newOrders: [TailorOrder]) throws {
        do {
            try repository.saveOrders(newOrders)
            orders = newOrders
        } catch {
            throw OrderError.saveFailed
        }
    }
}
