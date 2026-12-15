import Foundation

/// The role the ViewModels need: "give me the orders" and "keep these orders".
/// The ViewModels only know this protocol, so tests can swap in a fake.
/// @MainActor: it is only ever used from the ViewModels, which run on the main thread.
@MainActor
protocol OrderRepository {
    func loadOrders() throws -> [TailorOrder]
    func saveOrders(_ orders: [TailorOrder]) throws
}
