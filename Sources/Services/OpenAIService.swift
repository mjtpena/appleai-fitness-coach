import Foundation

enum OpenAIError: Error {
    case noAPIKey
    case networkError(Error)
    case invalidResponse
}

struct OpenAIService: Sendable {
    private let keychainKey = "openai_api_key"

    func generateWorkoutPlan(goal: String, level: String, days: Int16, duration: Int16, equipment: String) async throws -> String {
        guard let apiKey = KeychainService.load(forKey: keychainKey), !apiKey.isEmpty else {
            return sampleWorkoutPlanJSON(level: level)
        }

        let prompt = """
        Create a workout plan for a \(level) person whose goal is \(goal).
        Available equipment: \(equipment)
        Workout frequency: \(days) days/week, \(duration) minutes/session

        Respond with JSON only:
        {
          "planName": "...",
          "weeklySchedule": [
            {
              "day": "Monday",
              "focus": "Upper Body",
              "exercises": [
                {"name": "Push-ups", "sets": 3, "reps": "10-12", "rest": 60, "notes": "Keep core tight"}
              ]
            }
          ]
        }
        """

        guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else {
            return sampleWorkoutPlanJSON(level: level)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": [["role": "user", "content": prompt]],
            "max_tokens": 1500
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: request)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let message = choices.first?["message"] as? [String: Any],
              let content = message["content"] as? String else {
            return sampleWorkoutPlanJSON(level: level)
        }
        return content
    }

    func generateWorkoutPlan(profile: UserProfile) async throws -> String {
        let goal = profile.fitnessGoal ?? "build_muscle"
        let level = profile.fitnessLevel ?? "intermediate"
        let days = profile.workoutsPerWeek
        let duration = profile.sessionDurationMinutes
        let equipment = profile.availableEquipment ?? "[\"bodyweight\"]"
        return try await generateWorkoutPlan(goal: goal, level: level, days: days, duration: duration, equipment: equipment)
    }

    private func sampleWorkoutPlanJSON(level: String) -> String {
        return """
        {
          "planName": "AI \(level.capitalized) Strength Plan",
          "weeklySchedule": [
            {
              "day": "Monday",
              "focus": "Upper Body",
              "exercises": [
                {"name": "Push-ups", "sets": 3, "reps": "10-12", "rest": 60, "notes": "Keep core tight"},
                {"name": "Dumbbell Rows", "sets": 3, "reps": "10", "rest": 60, "notes": "Squeeze shoulder blades"},
                {"name": "Shoulder Press", "sets": 3, "reps": "10", "rest": 60, "notes": "Control the descent"}
              ]
            },
            {
              "day": "Wednesday",
              "focus": "Lower Body",
              "exercises": [
                {"name": "Squats", "sets": 4, "reps": "12-15", "rest": 90, "notes": "Knees over toes"},
                {"name": "Lunges", "sets": 3, "reps": "10 each leg", "rest": 60, "notes": "Step forward"},
                {"name": "Calf Raises", "sets": 3, "reps": "15-20", "rest": 45, "notes": "Full range of motion"}
              ]
            },
            {
              "day": "Friday",
              "focus": "Full Body",
              "exercises": [
                {"name": "Burpees", "sets": 3, "reps": "10", "rest": 90, "notes": "Full extension at top"},
                {"name": "Mountain Climbers", "sets": 3, "reps": "20 each", "rest": 60, "notes": "Keep hips down"},
                {"name": "Plank", "sets": 3, "reps": "30-60 sec", "rest": 60, "notes": "Breathe steadily"}
              ]
            }
          ]
        }
        """
    }
}
