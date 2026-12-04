import SwiftUI
import Supabase

struct MeetingDetailView: View {
    let meeting: Meeting

    @Environment(MeetingManager.self) private var meetingManager
    @Environment(AuthManager.self) private var auth
    @Environment(\.dismiss) private var dismiss

    @State private var isWorking = false // stops double taps on join/leave
    @State private var errorMessage: String?

    var current: Meeting {
        meetingManager.meetings.first { $0.id == meeting.id } ?? meeting
    }

    var isRegistered: Bool {
        meetingManager.isRegistered(for: current)
    }

    var body: some View {
        NavigationStack {
            List {
                Section("When & where") {
                    LabeledContent("Meal", value: current.mealType)
                    LabeledContent("Date", value: current.date.formatted(date: .abbreviated, time: .omitted))
                    LabeledContent("Time", value: current.date.formatted(date: .omitted, time: .shortened))
                    LabeledContent("Dining hall", value: current.location.rawValue)
                    if let interest = current.mostCommonInterest {
                        LabeledContent("Common interest", value: interest.rawValue)
                    }
                }

                Section("Going (\(current.users.count))") {
                    if current.users.isEmpty {
                        Text("Nobody yet")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(current.users) { user in
                        userRow(user)
                    }
                }

                Section {
                    if isRegistered {
                        Button("Leave meeting", role: .destructive) {
                            Task { await leave() }
                        }
                    } else {
                        Button("Join meeting") {
                            Task { await join() }
                        }
                    }
                }
                .disabled(isWorking)

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("\(current.mealType) at \(current.location.rawValue)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    func userRow(_ user: User) -> some View {
        let isMe = user.id == auth.currentUser?.id
        let shared = sharedInterests(with: user)

        return VStack(alignment: .leading) {
            Text(isMe ? "\(user.name) (you)" : user.name)
                .bold()
            Text("Year \(user.year) · \(user.major.rawValue)")
                .foregroundStyle(.secondary)
            if !isMe && !shared.isEmpty {
                Text("You both like: " + shared.map(\.rawValue).joined(separator: ", "))
                    .font(.footnote)
            }
        }
    }

    // MARK: Helpers

    func sharedInterests(with user: User) -> [Interest] {
        guard let me = auth.currentUser else { return [] }
        return user.interests.filter { me.interests.contains($0) }
    }

    func join() async {
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }

        do {
            try await meetingManager.register(for: current)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func leave() async {
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }

        do {
            try await meetingManager.unregister(from: current)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
