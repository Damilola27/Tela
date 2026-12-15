import SwiftUI

/// Screen 3: add a new order, or edit an existing one.
struct OrderFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var formViewModel: OrderFormViewModel
    let ordersViewModel: OrdersViewModel

    /// Pass an order to edit it; pass nothing to create a new one.
    init(order: TailorOrder? = nil, ordersViewModel: OrdersViewModel) {
        _formViewModel = State(initialValue: OrderFormViewModel(order: order))
        self.ordersViewModel = ordersViewModel
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Customer") {
                    TextField("First name", text: $formViewModel.customerName)
                        .textInputAutocapitalization(.words)
                }
                Section("Order") {
                    TextField("Style (e.g. Agbada, Kaftan)", text: $formViewModel.style)
                    TextField("Fabric (optional)", text: $formViewModel.fabric)
                    TextField("Price in naira", text: $formViewModel.priceText)
                        .keyboardType(.numberPad)
                    DatePicker("Delivery date",
                               selection: $formViewModel.deliveryDate,
                               displayedComponents: .date)
                }
                if let message = formViewModel.errorMessage {
                    Section {
                        // Icon + text, not colour alone, so the error is clear to everyone.
                        Label(message, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(formViewModel.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if formViewModel.save(to: ordersViewModel) {
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}
