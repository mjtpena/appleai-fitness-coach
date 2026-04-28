import SwiftUI

struct ProfileView: View {
    @State private var profileVM = ProfileViewModel()
    @Environment(\.managedObjectContext) private var viewContext

    private let goalLabels = ["lose_weight": "Lose Weight", "build_muscle": "Build Muscle", "endurance": "Endurance", "flexibility": "Flexibility"]
    private let levelLabels = ["beginner": "Beginner", "intermediate": "Intermediate", "advanced": "Advanced"]

    var body: some View {
        Form {
            Section("Fitness Goal") {
                Picker("Goal", selection: $profileVM.fitnessGoal) {
                    ForEach(profileVM.fitnessGoals, id: \.self) { goal in
                        Text(goalLabels[goal] ?? goal).tag(goal)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Fitness Level") {
                Picker("Level", selection: $profileVM.fitnessLevel) {
                    ForEach(profileVM.fitnessLevels, id: \.self) { level in
                        Text(levelLabels[level] ?? level).tag(level)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Available Equipment") {
                ForEach(profileVM.equipmentOptions, id: \.self) { equipment in
                    Button {
                        if profileVM.selectedEquipment.contains(equipment) {
                            profileVM.selectedEquipment.remove(equipment)
                        } else {
                            profileVM.selectedEquipment.insert(equipment)
                        }
                    } label: {
                        HStack {
                            Text(equipment.capitalized)
                                .foregroundStyle(.primary)
                            Spacer()
                            if profileVM.selectedEquipment.contains(equipment) {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.orange)
                            }
                        }
                    }
                }
            }

            Section("Schedule") {
                Stepper("Days/week: \(profileVM.workoutsPerWeek)", value: $profileVM.workoutsPerWeek, in: 1...7)
                Stepper("Session: \(profileVM.sessionDurationMinutes) min", value: $profileVM.sessionDurationMinutes, in: 15...120, step: 15)
            }

            Section {
                Button("Save Profile") {
                    profileVM.saveProfile()
                }
                .frame(maxWidth: .infinity)
                .foregroundStyle(.orange)
            }
        }
        .navigationTitle("Profile")
        .onAppear {
            profileVM = ProfileViewModel(context: viewContext)
        }
    }
}
