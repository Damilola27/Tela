import Foundation

/// The four steps an order moves through, in order.
/// The raw String value is the label shown on screen.
enum OrderStatus: String, Codable, CaseIterable {
    case pending = "Pending"
    case sewing = "Sewing"
    case ready = "Ready"
    case delivered = "Delivered"

    /// The status that comes after this one.
    /// Delivered is the last step, so it stays Delivered.
    var next: OrderStatus {
        switch self {
        case .pending: return .sewing
        case .sewing: return .ready
        case .ready: return .delivered
        case .delivered: return .delivered
        }
    }

    /// True while there is still a step to move to.
    var canAdvance: Bool {
        self != .delivered
    }
}

/// One customer's order with the tailor.
/// Only a first name is stored: no phone number, address or body measurements.
struct TailorOrder: Identifiable, Codable, Equatable {
    var id = UUID()
    var customerName: String
    var style: String
    var fabric: String
    var price: Int                 // whole naira, so there are no rounding problems
    var deliveryDate: Date
    var status: OrderStatus = .pending
    var createdAt = Date()

    /// Fabric for display; the field is optional.
    var fabricLabel: String {
        fabric.isEmpty ? "Not given" : fabric
    }

    /// Price formatted for display, e.g. "₦15,000".
    var priceLabel: String {
        "₦" + price.formatted()
    }
}
