import Foundation
@testable import Tela

/// A stand-in for the real file repository: it keeps orders in memory
/// and can be told to fail, so tests can check the error handling.
@MainActor
final class FakeOrderRepository: OrderRepository {
    enum FakeError: Error { case failed }

    var storedOrders: [TailorOrder]
    var shouldFailLoad = false
    var shouldFailSave = false
    private(set) var saveCallCount = 0

    init(orders: [TailorOrder] = []) {
        storedOrders = orders
    }

    func loadOrders() throws -> [TailorOrder] {
        if shouldFailLoad { throw FakeError.failed }
        return storedOrders
    }

    func saveOrders(_ orders: [TailorOrder]) throws {
        saveCallCount += 1
        if shouldFailSave { throw FakeError.failed }
        storedOrders = orders
    }
}
