import SwiftUI
import SwiftData

struct CourseFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    var courseToEdit: Course?

    @State private var name = ""
    @State private var code = ""
    @State private var instructor = ""
    @State private var semester = "Fall 2026"
    @State private var creditHours = 3
    @State private var colorHex = Color.coursePalette[0].hex
    @State private var iconName = Course.availableIcons[0]

    var body: some View {
        NavigationStack {
            Form {
                Section("Course Details") {
                    TextField("Course Code (e.g., CS 301)", text: $code)
                        .textInputAutocapitalization(.characters)
                    TextField("Course Name", text: $name)
                    TextField("Instructor", text: $instructor)
                    TextField("Semester", text: $semester)
                    Stepper("Credit Hours: \(creditHours)", value: $creditHours, in: 1...6)
                }

                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                        ForEach(Color.coursePalette, id: \.hex) { item in
                            Circle()
                                .fill(Color(hex: item.hex))
                                .frame(width: 34, height: 34)
                                .overlay {
                                    if colorHex == item.hex {
                                        Image(systemName: "checkmark")
                                            .font(.caption.bold())
                                            .foregroundStyle(.white)
                                    }
                                }
                                .onTapGesture { colorHex = item.hex }
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                        ForEach(Course.availableIcons, id: \.self) { icon in
                            Image(systemName: icon)
                                .font(.title3)
                                .frame(width: 40, height: 40)
                                .background(
                                    iconName == icon ? Color(hex: colorHex).opacity(0.2) : Color.clear,
                                    in: RoundedRectangle(cornerRadius: 10)
                                )
                                .foregroundStyle(iconName == icon ? Color(hex: colorHex) : .secondary)
                                .onTapGesture { iconName = icon }
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
            .navigationTitle(courseToEdit == nil ? "New Course" : "Edit Course")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(courseToEdit == nil ? "Add" : "Save") {
                        saveCourse()
                    }
                    .fontWeight(.semibold)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                              code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear(perform: loadExisting)
        }
    }

    private func loadExisting() {
        guard let course = courseToEdit else { return }
        name = course.name
        code = course.code
        instructor = course.instructor
        semester = course.semester
        creditHours = course.creditHours
        colorHex = course.colorHex
        iconName = course.iconName
    }

    private func saveCourse() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCode = code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let trimmedInstructor = instructor.trimmingCharacters(in: .whitespacesAndNewlines)

        if let existing = courseToEdit {
            existing.name = trimmedName
            existing.code = trimmedCode
            existing.instructor = trimmedInstructor
            existing.semester = semester
            existing.creditHours = creditHours
            existing.colorHex = colorHex
            existing.iconName = iconName
        } else {
            let newCourse = Course(
                name: trimmedName,
                code: trimmedCode,
                instructor: trimmedInstructor,
                colorHex: colorHex,
                iconName: iconName,
                creditHours: creditHours,
                semester: semester
            )
            modelContext.insert(newCourse)
        }

        try? modelContext.save()
        dismiss()
    }
}
