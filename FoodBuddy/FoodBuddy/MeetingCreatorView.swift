import SwiftUI
import Supabase
import Foundation

import SwiftUI

struct MeetingCreatorView: View {
    @Environment(AuthManager.self) private var auth
    @Environment(MeetingManager.self) private var meetingManager
    @Environment(MatchingManager.self) private var matchingManager
    @Environment(\.dismiss) private var dismiss

    @State private var isSending = false
    @State private var errorMessage: String?

    @State private var date = Date()
    @State private var diningHall: DiningLocation = .stetson_east
    @State private var mealTime = "Dinner"
    @State private var time = "6:30 pm"

    let mealTimes = ["Breakfast", "Lunch", "Dinner"]

    var body: some View {
        Form {
            Section("Which day?") {
                DatePicker("Day", selection: $date, in: Date()..., displayedComponents: .date)
            }
            
            Section("What time?") {
                DatePicker("Time", selection: $date, displayedComponents: .hourAndMinute)
            }

            Section("Dining hall") {
                Picker("Dining hall", selection: $diningHall) {
                    ForEach(DiningLocation.allCases, id: \.self) { hall in
                        Text(hall.rawValue).tag(hall)
                    }
                }
            }
            Section("Which meal?") {
                Picker("Meal", selection: $mealTime) {
                    ForEach(mealTimes, id: \.self) { Text($0) }
                }
                .pickerStyle(.segmented)
            }
            
            Section {
                Button(isSending ? "Sending..." : "Send request") {
                    Task { await sendRequest() }
                }
                .disabled(isSending) // stops double taps from creating two meetings
            }

            if let errorMessage {
                Section {
                    Text(errorMessage).foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("General buddy request")
        .onAppear {
            if let user = auth.currentUser {
                diningHall = user.diningHall
                mealTime = user.mealTime
            }
        }
    }
    
    func sendRequest() async {
        guard let me = auth.currentUser else { return }

        isSending = true
        defer { isSending = false }

        do {
            let meeting = try await meetingManager.createMeeting(date: date, location: diningHall)
            let matches = try await matchingManager.findMatches(for: me)
            try await matchingManager.sendInvites(for: meeting, to: matches)
            dismiss() // go back once everything is sent
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    MeetingCreatorView()
}
