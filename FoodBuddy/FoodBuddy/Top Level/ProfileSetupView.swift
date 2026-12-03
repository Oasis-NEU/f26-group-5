import SwiftUI
import Foundation
import Supabase

struct ProfileSetupView: View {
    @Environment(AuthManager.self) private var auth

    @State private var name = ""
    @State private var year = 1
    @State private var gender = "Prefer not to say"
    @State private var major: Major = .english
    @State private var diningHall: DiningLocation = .stetson_east
    @State private var mealTime = "Dinner"
    @State private var hasMealPlan = true
    @State private var selectedInterests: Set<Interest> = []
    @State private var errorMessage = ""

    let genders = ["Woman", "Man", "Non-binary", "Prefer not to say"]
    let mealTimes = ["Breakfast", "Lunch", "Dinner"]

    var body: some View {
        Form {
            TextField("Name", text: $name)

            Picker("Year", selection: $year) {
                ForEach(1...5, id: \.self) { y in
                    Text("\(y)").tag(y)
                }
            }

            Picker("Gender", selection: $gender) {
                ForEach(genders, id: \.self) { g in
                    Text(g).tag(g)
                }
            }
            
            Picker("Major", selection: $major) {
                ForEach(Major.allCases, id: \.self) { major in
                    Text(major.rawValue).tag(major)
                }
            }

            Section("Preferences") {
                Picker("Usual dining hall", selection: $diningHall) {
                    ForEach(DiningLocation.allCases, id: \.self) { hall in
                        Text(hall.rawValue).tag(hall)
                    }
                }

                Picker("Usual meal", selection: $mealTime) {
                    ForEach(mealTimes, id: \.self) { time in
                        Text(time).tag(time)
                    }
                }

                Toggle("I have a meal plan", isOn: $hasMealPlan)
            }

            Section("Interests") {
                ForEach(Interest.allCases, id: \.self) { interest in
                    Toggle(interest.rawValue, isOn: Binding(
                        get: { selectedInterests.contains(interest) },
                        set: { isOn in
                            if isOn {
                                selectedInterests.insert(interest)
                            } else {
                                selectedInterests.remove(interest)
                            }
                        }
                    ))
                }
            }

            if !errorMessage.isEmpty {
                Text(errorMessage)
            }

            Button("Continue") {
                Task { await save() }
            }
            .disabled(name.isEmpty || selectedInterests.isEmpty)
        }
    }

    private func save() async {
        errorMessage = ""
        do {
            try await auth.createProfile(
                name: name,
                year: year,
                gender: gender,
                major: major,
                diningHall: diningHall,
                mealTime: mealTime,
                hasMealPlan: hasMealPlan,
                interests: Array(selectedInterests)
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
