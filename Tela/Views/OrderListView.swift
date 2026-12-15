import SwiftUI

/// Screen 1: every order, earliest delivery first.
struct OrderListView: View {
    @Bindable var viewModel: OrdersViewModel
    @State private var isShowingNewOrderForm = false

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.orders.isEmpty {
                    ContentUnavailableView(
                        "No orders yet",
                        systemImage: "scissors",
                        description: Text("Tap + to add your first customer's order.")
                    )
                } else {
                    List {
                        ForEach(viewModel.sortedOrders) { order in
                            NavigationLink(value: order.id) {
                                OrderRow(order: order, dueLabel: viewModel.dueLabel(for: order))
                            }
                        }
                        .onDelete { offsets in
                            viewModel.delete(at: offsets)
                        }
                    }
                }
            }
            .navigationTitle("Tela")
            .navigationDestination(for: UUID.self) { orderID in
                OrderDetailView(viewModel: viewModel, orderID: orderID)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Add order", systemImage: "plus") {
                        isShowingNewOrderForm = true
                    }
                }
            }
            .sheet(isPresented: $isShowingNewOrderForm) {
                OrderFormView(ordersViewModel: viewModel)
            }
            .task {
                viewModel.load()
            }
        }
        .alert("Something went wrong", isPresented: $viewModel.isShowingError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}

/// One row in the list. Text wraps instead of being cut off at large font sizes.
private struct OrderRow: View {
    let order: TailorOrder
    let dueLabel: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(order.customerName)
                .font(.headline)
            Text(order.style)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("\(order.status.rawValue) · Due \(order.deliveryDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption)
            if let dueLabel {
                Label(dueLabel, systemImage: "exclamationmark.circle.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.orange)
            }
        }
        .padding(.vertical, 2)
    }
}

#Preview("Empty") {
    OrderListView(viewModel: OrdersViewModel(repository: PreviewRepository(orders: [])))
}

#Preview("With orders") {
    OrderListView(viewModel: OrdersViewModel(repository: PreviewRepository(orders: [
        TailorOrder(customerName: "Ada", style: "Aso-ebi gown", fabric: "Lace", price: 45000,
                    deliveryDate: Date().addingTimeInterval(2 * 24 * 60 * 60)),
        TailorOrder(customerName: "Tunde", style: "Agbada", fabric: "Brocade", price: 60000,
                    deliveryDate: Date().addingTimeInterval(10 * 24 * 60 * 60), status: .sewing)
    ])))
}

/// In-memory data for Xcode previews only.
private struct PreviewRepository: OrderRepository {
    let orders: [TailorOrder]
    func loadOrders() throws -> [TailorOrder] { orders }
    func saveOrders(_ orders: [TailorOrder]) throws { }
}
