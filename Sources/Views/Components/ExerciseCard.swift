import SwiftUI

struct ExerciseCard: View {
    let name: String
    let sets: Int
    let reps: String
    let muscleGroup: String
    var index: Int = 0

    var body: some View {
        HStack(spacing: 12) {
            Text("\(index)")
                .font(.headline)
                .frame(width: 32, height: 32)
                .background(Color.orange)
                .foregroundStyle(.white)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.subheadline.bold())
                if !muscleGroup.isEmpty {
                    Text(muscleGroup)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("\(sets) sets")
                    .font(.subheadline.bold())
                Text(reps)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
