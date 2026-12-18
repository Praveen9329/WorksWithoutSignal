import SwiftUI
import SwiftData

struct AddVisitView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @ObservedObject var viewModel: VisitsViewModel
    @ObservedObject var network: NetworkMonitor
    @State private var shopName = ""
    @State private var outcome = "Interested"
    @State private var note = ""
    @State private var showValidation = false
    @FocusState private var focusedField: Field?

    private enum Field: Hashable { case shop, note }
    private let outcomes = ["Interested", "Not Interested", "Follow-up Required"]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Shop name", text: $shopName)
                        .textInputAutocapitalization(.words)
                        .focused($focusedField, equals: .shop)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .note }
                        .onChange(of: shopName) { _, _ in showValidation = false }
                    Picker("Outcome", selection: $outcome) {
                        ForEach(outcomes, id: \.self) { Text($0) }
                    }
                } header: {
                    Text("Visit details")
                } footer: {
                    if showValidation { Text("Enter a shop name to save this visit.").foregroundStyle(.red) }
                }
                Section {
                    TextEditor(text: $note)
                        .frame(minHeight: 120)
                        .focused($focusedField, equals: .note)
                        .accessibilityLabel("Visit notes")
                } header: {
                    Text("Notes")
                } footer: {
                    Text("Add any useful details about the visit.")
                }
            }
            .navigationTitle("Add Visit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.fontWeight(.semibold)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focusedField = nil }
                }
            }
            .alert("Could not save", isPresented: errorBinding) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private func save() {
        guard !shopName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            showValidation = true
            focusedField = .shop
            return
        }
        if viewModel.save(shopName: shopName, outcome: outcome, note: note, context: context, online: network.isConnected) != nil {
            dismiss()
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(get: { viewModel.errorMessage != nil }, set: { if !$0 { viewModel.errorMessage = nil } })
    }
}
