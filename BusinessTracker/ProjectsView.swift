import SwiftUI
import SwiftData

struct ProjectsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Project.name) var projects: [Project]
    
    @State private var showNewProjectSheet = false
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(projects) { project in
                    NavigationLink {
                        ProjectDetailView(project: project)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(project.name)
                                .font(.headline)
                            HStack {
                                Text(project.status.label)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(8)
                                
                                if let budget = project.budget {
                                    Text("Budget: \(Int(budget)) €")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
                .onDelete(perform: deleteProjects)
            }
            .navigationTitle("Projects")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showNewProjectSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showNewProjectSheet) {
                NewProjectView()
            }
        }
    }
    
    private func deleteProjects(at offsets: IndexSet) {
        for index in offsets {
            let project = projects[index]
            context.delete(project)
        }
        try? context.save()
    }
}

// MARK: - New Project Sheet

struct NewProjectView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @State private var name: String = ""
    @State private var status: ProjectStatus = .idea
    @State private var budget: String = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Basic") {
                    TextField("Name", text: $name)
                    Picker("Status", selection: $status) {
                        ForEach(ProjectStatus.allCases) { status in
                            Text(status.label).tag(status)
                        }
                    }
                    TextField("Budget (optional)", text: $budget)
                        .keyboardType(.numberPad)
                }
            }
            .navigationTitle("New Project")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
    
    private func save() {
        let project = Project(name: name)
        project.status = status
        if let value = Double(budget.replacingOccurrences(of: ",", with: ".")) {
            project.budget = value
        }
        context.insert(project)
        try? context.save()
        dismiss()
    }
}

// MARK: - Project Detail

struct ProjectDetailView: View {
    @Environment(\.modelContext) private var context
    @Bindable var project: Project
    
    @State private var selectedTab: Int = 0
    @State private var newTaskTitle: String = ""
    @State private var newNoteText: String = ""
    @State private var brainstormInput: String = ""
    
    var body: some View {
        VStack {
            Picker("Section", selection: $selectedTab) {
                Text("Overview").tag(0)
                Text("Tasks").tag(1)
                Text("Notes").tag(2)
                Text("Brainstorm").tag(3)
            }
            .pickerStyle(.segmented)
            .padding()
            
            switch selectedTab {
            case 0:
                overviewTab
            case 1:
                tasksTab
            case 2:
                notesTab
            default:
                brainstormTab
            }
        }
        .navigationTitle(project.name)
        .navigationBarTitleDisplayMode(.inline)
        .padding(.bottom, 8)
    }
    
    // MARK: - Overview
    
    private var overviewTab: some View {
        Form {
            Section("Basics") {
                TextField("Project name", text: $project.name)
                Picker("Status", selection: $project.status) {
                    ForEach(ProjectStatus.allCases) { status in
                        Text(status.label).tag(status)
                    }
                }
                TextField("Goal (optional)", text: Binding(
                    get: { project.goal ?? "" },
                    set: { project.goal = $0.isEmpty ? nil : $0 }
                ))
            }
            
            Section("Timeline") {
                DatePicker("Start", selection: Binding(
                    get: { project.startDate ?? Date() },
                    set: { project.startDate = $0 }
                ), displayedComponents: .date)
                
                DatePicker("End (optional)", selection: Binding(
                    get: { project.endDate ?? Date() },
                    set: { project.endDate = $0 }
                ), displayedComponents: .date)
            }
            
            Section("Budget") {
                TextField("Budget (€)", text: Binding(
                    get: {
                        if let budget = project.budget {
                            return String(Int(budget))
                        }
                        return ""
                    },
                    set: { newValue in
                        if let value = Double(newValue.replacingOccurrences(of: ",", with: ".")) {
                            project.budget = value
                        } else if newValue.isEmpty {
                            project.budget = nil
                        }
                    }
                ))
                .keyboardType(.numberPad)
            }
        }
    }
    
    // MARK: - Tasks
    
    private var tasksTab: some View {
        VStack {
            List {
                ForEach(project.tasks) { task in
                    HStack {
                        Button {
                            task.isDone.toggle()
                            try? context.save()
                        } label: {
                            Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                        }
                        
                        VStack(alignment: .leading) {
                            Text(task.title)
                            if let due = task.dueDate {
                                Text(due, style: .date)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .onDelete(perform: deleteTasks)
            }
            
            HStack {
                TextField("New task", text: $newTaskTitle)
                Button {
                    addTask()
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
                .disabled(newTaskTitle.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding()
        }
    }
    
    private func addTask() {
        let task = Task(title: newTaskTitle, project: project)
        project.tasks.append(task)
        newTaskTitle = ""
        try? context.save()
    }
    
    private func deleteTasks(at offsets: IndexSet) {
        for index in offsets {
            let task = project.tasks[index]
            context.delete(task)
        }
        project.tasks.remove(atOffsets: offsets)
        try? context.save()
    }
    
    // MARK: - Notes
    
    private var notesTab: some View {
        VStack {
            List {
                ForEach(project.notes.sorted(by: { $0.createdAt > $1.createdAt })) { note in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(note.text)
                        Text(note.createdAt, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .onDelete(perform: deleteNotes)
            }
            
            VStack(alignment: .leading) {
                Text("New note")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField("Write a note…", text: $newNoteText, axis: .vertical)
                    .lineLimit(3, reservesSpace: true)
                HStack {
                    Spacer()
                    Button("Save") {
                        addNote()
                    }
                    .disabled(newNoteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .padding()
        }
    }
    
    private func addNote() {
        let note = Note(text: newNoteText, project: project)
        project.notes.append(note)
        newNoteText = ""
        try? context.save()
    }
    
    private func deleteNotes(at offsets: IndexSet) {
        for index in offsets {
            let note = project.notes.sorted(by: { $0.createdAt > $1.createdAt })[index]
            context.delete(note)
        }
        try? context.save()
    }
    
    // MARK: - Brainstorm (AI-Preview)
    
    private var brainstormTab: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Describe your project")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField("What is this project about?", text: $brainstormInput, axis: .vertical)
                    .lineLimit(4, reservesSpace: true)
                    .textFieldStyle(.roundedBorder)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Idea suggestions (Mock)")
                    .font(.headline)
                if brainstormInput.trimmingCharacters(in: .whitespaces).isEmpty {
                    Text("Gib eine kurze Beschreibung ein, um Ideen zu sehen.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(mockIdeas(for: brainstormInput), id: \.self) { idea in
                        Text("• \(idea)")
                            .font(.subheadline)
                    }
                    Text("Später werden diese Ideen von einer AI-API geliefert.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
        }
        .padding()
    }
    
    private func mockIdeas(for text: String) -> [String] {
        [
            "Definiere ein klares Ziel für die nächsten 30 Tage.",
            "Erstelle eine einfache Landingpage, um Interesse zu testen.",
            "Notiere 10 mögliche Kundentypen und priorisiere 3.",
            "Plane 3 Marketing-Experimente mit geringem Aufwand."
        ]
    }
}
