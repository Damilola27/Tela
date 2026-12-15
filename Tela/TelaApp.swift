import SwiftUI

@main
struct TelaApp: App {
    // The one place where the real file repository is created and handed in.
    @State private var ordersViewModel = OrdersViewModel(repository: FileOrderRepository())

    var body: some Scene {
        WindowGroup {
            OrderListView(viewModel: ordersViewModel)
        }
    }
}
