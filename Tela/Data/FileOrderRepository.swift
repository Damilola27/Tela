import Foundation

/// Saves all orders as one JSON file in the app's private Application Support folder.
/// The file stays on the phone after the app is closed, and nothing is sent online.
struct FileOrderRepository: OrderRepository {
    private let fileURL: URL

    /// The app uses the default file. Tests pass their own temporary file.
    init(fileURL: URL = URL.applicationSupportDirectory.appending(path: "orders.json")) {
        self.fileURL = fileURL
    }

    func loadOrders() throws -> [TailorOrder] {
        // First launch: no file yet, so there are no orders.
        guard FileManager.default.fileExists(atPath: fileURL.path(percentEncoded: false)) else {
            return []
        }
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode([TailorOrder].self, from: data)
    }

    func saveOrders(_ orders: [TailorOrder]) throws {
        // Make sure the folder exists (it does not on a fresh install).
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        let data = try JSONEncoder().encode(orders)
        // .atomic: write to a temporary file first, then swap it in,
        // so a crash halfway never leaves a broken file.
        // .completeFileProtection: the file is encrypted while the phone is locked.
        try data.write(to: fileURL, options: [.atomic, .completeFileProtection])
    }
}
