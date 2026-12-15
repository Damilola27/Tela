import SwiftUI

/// Screen 2: one order in full, with a button to move it to the next status.
struct OrderDetailView: View {
    let viewModel: OrdersViewModel
    let orderID: UUID
    @State private var isShowingEditForm = false

    var body: some View {
        // Look the order up by id each time, so the screen always shows the latest saved version.
        if let order = viewModel.order(withID: orderID) {
            List {
                Section("Customer") {
                    LabeledContent("First name", value: order.customerName)
                }
                Section("Order") {
                    LabeledContent("Style", value: order.style)
                    LabeledContent("Fabric", value: order.fabricLabel)
                    LabeledContent("Price", value: order.priceLabel)
                    LabeledContent("Delivery date",
                                   value: order.deliveryDate.formatted(date: .long, time: .omitted))
                    LabeledContent("Status", value: order.status.rawValue)
                    if let dueLabel = viewModel.dueLabel(for: order) {
                        Label(dueLabel, systemImage: "exclamationmark.circle.fill")
                            .foregroundStyle(.orange)
                    }
                }
                if order.status.canAdvance {
                    Section {
                        Button("Mark as \(order.status.next.rawValue)") {
                            viewModel.advanceStatus(of: order)
                        }
                    }
                }
            }
            .navigationTitle(order.customerName)
            .toolbar {
                Button("Edit") {
                    isShowingEditForm = true
                }
            }
            .sheet(isPresented: $isShowingEditForm) {
                OrderFormView(order: order, ordersViewModel: viewModel)
            }
        } else {
            ContentUnavailableView("Order not found", systemImage: "questionmark.folder")
        }
    }
}
