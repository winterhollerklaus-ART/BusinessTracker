import Foundation
import SwiftData

// MARK: - Project

@Model
class Project {
    @Attribute(.unique) var id: UUID
    var name: String
    var status: ProjectStatus
    var goal: String?
    var startDate: Date?
    var endDate: Date?
    var budget: Double?
    
    @Relationship(deleteRule: .cascade) var tasks: [Task] = []
    @Relationship(deleteRule: .cascade) var notes: [Note] = []
    
    init(name: String) {
        self.id = UUID()
        self.name = name
        self.status = .idea
    }
}

enum ProjectStatus: String, Codable, CaseIterable, Identifiable {
    case idea, planning, inProgress, done, archived
    
    var id: String { rawValue }
    
    var label: String {
        switch self {
        case .idea: return "Idea"
        case .planning: return "Planning"
        case .inProgress: return "In Progress"
        case .done: return "Done"
        case .archived: return "Archived"
        }
    }
}

// MARK: - Task

@Model
class Task {
    @Attribute(.unique) var id: UUID
    var title: String
    var isDone: Bool
    var dueDate: Date?
    var project: Project?
    
    init(title: String, project: Project? = nil) {
        self.id = UUID()
        self.title = title
        self.isDone = false
        self.dueDate = nil
        self.project = project
    }
}

// MARK: - Note

@Model
class Note {
    @Attribute(.unique) var id: UUID
    var text: String
    var createdAt: Date
    var project: Project?
    
    init(text: String, project: Project? = nil) {
        self.id = UUID()
        self.text = text
        self.createdAt = Date()
        self.project = project
    }
}

// MARK: - Transactions & Subscriptions

enum TransactionType: String, Codable, CaseIterable, Identifiable {
    case income, expense
    
    var id: String { rawValue }
}

@Model
class Transaction {
    @Attribute(.unique) var id: UUID
    var type: TransactionType
    var amount: Double
    var title: String
    var date: Date
    var category: String
    var project: Project?
    var isSubscription: Bool
    var subscription: Subscription?
    
    init(type: TransactionType,
         amount: Double,
         title: String,
         date: Date = Date(),
         category: String,
         project: Project? = nil) {
        self.id = UUID()
        self.type = type
        self.amount = amount
        self.title = title
        self.date = date
        self.category = category
        self.project = project
        self.isSubscription = false
    }
}

enum BillingCycle: String, Codable, CaseIterable, Identifiable {
    case monthly, yearly, weekly
    
    var id: String { rawValue }
}

@Model
class Subscription {
    @Attribute(.unique) var id: UUID
    var name: String
    var amount: Double
    var billingCycle: BillingCycle
    var nextDueDate: Date
    var notes: String?
    
    init(name: String,
         amount: Double,
         billingCycle: BillingCycle,
         nextDueDate: Date) {
        self.id = UUID()
        self.name = name
        self.amount = amount
        self.billingCycle = billingCycle
        self.nextDueDate = nextDueDate
    }
}

// MARK: - Business Events

enum EventType: String, Codable, CaseIterable, Identifiable {
    case registration
    case tax
    case project
    case finance
    case general
    
    var id: String { rawValue }
}

@Model
class BusinessEvent {
    @Attribute(.unique) var id: UUID
    var title: String
    var detail: String?
    var date: Date
    var type: EventType
    
    init(title: String, detail: String? = nil, date: Date = Date(), type: EventType) {
        self.id = UUID()
        self.title = title
        self.detail = detail
        self.date = date
        self.type = type
    }
}

// MARK: - App Settings

@Model
class AppSettings {
    @Attribute(.unique) var id: UUID
    var businessName: String?
    var taxNumber: String?
    var currencyCode: String
    var startYear: Int
    
    init() {
        self.id = UUID()
        self.currencyCode = "EUR"
        self.startYear = Calendar.current.component(.year, from: Date())
    }
}
