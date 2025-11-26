import SwiftUI
import SwiftData

struct MoneyView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Transaction.date, order: .reverse) var transactions: [Transaction]
    @Query(sort: \Subscription.nextDueDate) var subscriptions: [Subscription]
    
    @State private var showAddTransaction = false
    
    var body: some View {
        NavigationStack {
            List {
                Section("Summary") {
                    HStack {
                        Text("Income")
                        Spacer()
                        Text(String(format: "%.0f €", totalIncome))
                    }
                    HStack {
                        Text("Expenses")
                        Spacer()
                        Text(String(format: "%.0f €", totalExpenses))
                    }
                    HStack {
                        Text("Result")
                        Spacer()
                        Text(String(format: "%.0f €", totalIncome - totalExpenses))
                            .foregroundColor(totalIncome - totalExpenses >= 0 ? .green : .red)
                    }
                }
                
                Section("Transactions") {
                    ForEach(transactions) { tx in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(tx.title)
                                Text(tx.date, style: .date)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Text("\(tx.type == .income ? "+" : "-")\(Int(tx.amount)) €")
                                .foregroundColor(tx.type == .income ? .green : .red)
                        }
                    }
                    .onDelete(perform: deleteTransactions)
                }
                
                Section("Subscriptions") {
                    if subscriptions.isEmpty {
                        Text("Keine Abos erfasst.")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(subscriptions) { sub in
                            VStack(alignment: .leading) {
                                HStack {
                                    Text(sub.name)
                                    Spacer()
                                    Text("\(Int(sub.amount)) €")
                                }
                                HStack {
                                    Text(sub.billingCycle.rawValue.capitalized)
                                        .font(.caption)
                                    Spacer()
                                    Text("Next: \(sub.nextDueDate.formatted(date: .abbreviated, time: .omitted))")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Money")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddTransaction = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddTransaction) {
                AddTransactionView()
            }
        }
    }
    
    private var totalIncome: Double {
        transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
    }
    
    private var totalExpenses: Double {
        transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }
    
    private func deleteTransactions(at offsets: IndexSet) {
        for index in offsets {
            let tx = transactions[index]
            context.delete(tx)
        }
        try? context.save()
    }
}

// MARK: - Add Transaction

struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @State private var type: TransactionType = .expense
    @State private var title: String = ""
    @State private var amount: String = ""
    @State private var category: String = ""
    @State private var date: Date = Date()
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Type") {
                    Picker("Type", selection: $type) {
                        ForEach(TransactionType.allCases) { t in
                            Text(t.rawValue.capitalized).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Details") {
                    TextField("Title", text: $title)
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                    TextField("Category", text: $category)
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
            }
            .navigationTitle("New Transaction")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty ||
                                  Double(amount.replacingOccurrences(of: ",", with: ".")) == nil)
                }
            }
        }
    }
    
    private func save() {
        guard let value = Double(amount.replacingOccurrences(of: ",", with: ".")) else { return }
        let tx = Transaction(type: type,
                             amount: value,
                             title: title,
                             date: date,
                             category: category)
        context.insert(tx)
        try? context.save()
        dismiss()
    }
}
