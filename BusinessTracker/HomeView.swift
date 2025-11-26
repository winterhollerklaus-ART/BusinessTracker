import SwiftUI
import SwiftData

struct HomeView: View {
    @Query var projects: [Project]
    @Query var transactions: [Transaction]
    @Query var tasks: [Task]
    @Query(sort: \BusinessEvent.date, order: .reverse) var events: [BusinessEvent]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    
                    header
                    
                    kpiSection
                    
                    todaySection
                    
                    insightsSection
                }
                .padding()
            }
            .navigationTitle("Overview")
        }
    }
    
    // MARK: - Header
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Hi 👋")
                .font(.system(size: 28, weight: .bold, design: .rounded))
            Text("Hier ist dein Selbstständigkeits-Cockpit.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - KPIs
    
    private var kpiSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("This month")
                .font(.headline)
            
            HStack(spacing: 12) {
                KPIView(title: "Active Projects",
                        value: "\(activeProjectsCount)")
                
                KPIView(title: "Income",
                        value: String(format: "%.0f €", monthlyIncome))
                
                KPIView(title: "Expenses",
                        value: String(format: "%.0f €", monthlyExpenses))
            }
        }
    }
    
    // MARK: - Today
    
    private var todaySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today / Upcoming")
                .font(.headline)
            
            if todayTasks.isEmpty && upcomingEvents.isEmpty {
                Text("Keine Aufgaben oder Ereignisse für heute.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                VStack(spacing: 8) {
                    ForEach(todayTasks) { task in
                        HStack {
                            Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                            VStack(alignment: .leading) {
                                Text(task.title)
                                if let projectName = task.project?.name {
                                    Text(projectName)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                            if let due = task.dueDate {
                                Text(due, style: .date)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(8)
                        .background(.thinMaterial)
                        .cornerRadius(12)
                    }
                    
                    ForEach(upcomingEvents) { event in
                        HStack {
                            Image(systemName: "calendar")
                            VStack(alignment: .leading) {
                                Text(event.title)
                                if let detail = event.detail {
                                    Text(detail)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                            Text(event.date, style: .date)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .padding(8)
                        .background(.thinMaterial)
                        .cornerRadius(12)
                    }
                }
            }
        }
    }
    
    // MARK: - Insights (Mock / später AI)
    
    private var insightsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Insights (Preview)")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(insightText)
                    .font(.subheadline)
                Text("AI-Analyse kommt später hierhin.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(.thinMaterial)
            .cornerRadius(16)
        }
    }
    
    // MARK: - Computed
    
    private var activeProjectsCount: Int {
        projects.filter { $0.status == .planning || $0.status == .inProgress }.count
    }
    
    private var monthlyIncome: Double {
        let now = Date()
        let calendar = Calendar.current
        guard let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) else {
            return 0
        }
        return transactions
            .filter { $0.date >= startOfMonth && $0.type == .income }
            .reduce(0) { $0 + $1.amount }
    }
    
    private var monthlyExpenses: Double {
        let now = Date()
        let calendar = Calendar.current
        guard let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) else {
            return 0
        }
        return transactions
            .filter { $0.date >= startOfMonth && $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
    }
    
    private var todayTasks: [Task] {
        let calendar = Calendar.current
        return tasks.filter { task in
            guard let due = task.dueDate else { return false }
            return calendar.isDateInToday(due)
        }
    }
    
    private var upcomingEvents: [BusinessEvent] {
        Array(events.prefix(3))
    }
    
    private var insightText: String {
        if monthlyExpenses > 0 && monthlyIncome > 0 {
            let ratio = monthlyExpenses / max(monthlyIncome, 1)
            if ratio > 0.8 {
                return "Deine Ausgaben sind hoch im Verhältnis zu den Einnahmen. Prüfe Abos und Tools."
            } else {
                return "Dein Verhältnis von Einnahmen zu Ausgaben sieht gesund aus. Weiter so."
            }
        } else if monthlyIncome == 0 && monthlyExpenses > 0 {
            return "Du hast aktuell Ausgaben, aber keine erfassten Einnahmen. Trage deine Einnahmen nach."
        } else {
            return "Sammle zunächst ein paar Daten, damit Insights sinnvoll werden."
        }
    }
}

// MARK: - KPI View

struct KPIView: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.headline)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.thinMaterial)
        .cornerRadius(16)
    }
}
