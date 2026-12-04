import SwiftUI
import Supabase

struct BuddiesView: View {
    let brandRed = Color(red: 200/255, green: 6/255, blue: 46/255)

    let meetingSpot = "the entrance"

    @Environment(\.dismiss) private var dismiss
    @Environment(MatchingManager.self) private var matchingManager
    @Environment(MeetingManager.self) private var meetingManager

//    @State private var acceptedInvite: Invite? // opens the chat when not nil
    @State private var busyInviteID: UUID?
    @State private var errorMessage: String?

    var body: some View {
        VStack {
            header

            ScrollView {
                VStack(alignment: .leading) {
                    Text("Requests for you")
                        .font(.title2)
                        .bold()

                    if let errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }

                    if matchingManager.invites.isEmpty {
                        Text("No requests right now. Come back later :)")
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
                    }

                    ForEach(matchingManager.invites) { invite in
                        inviteCard(invite)
                    }
                }
                .padding()
            }
            .refreshable { await load() }
        }
        .navigationBarBackButtonHidden(true)
//        .navigationDestination(item: $acceptedInvite) { invite in
//            ChatView(
//                buddyName: invite.sender.name,
//                diningHall: invite.meeting.location,
//                meetingSpot: meetingSpot
//            )
//        }
        .task { await load() }
    }

    var header: some View {
        ZStack {
            Text("Buddies")
                .font(.title2)
                .bold()
                .frame(maxWidth: .infinity)
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(Color.primary)
                        .font(.title3)
                        .padding()
                }
                Spacer()
            }
        }
        .padding(.vertical, 10)
        .background(Color.gray.opacity(0.1).ignoresSafeArea(edges: .top))
    }

    func inviteCard(_ invite: Invite) -> some View {
        VStack(alignment: .leading) {
            Text(invite.sender.name)
                .font(.headline)
            Text("\(invite.meeting.mealType) at \(invite.meeting.location.rawValue)")
            Text(invite.meeting.date.formatted(date: .abbreviated, time: .shortened))
                .foregroundStyle(.secondary)
            Text("\(invite.meeting.users.count) going so far")
                .foregroundStyle(.secondary)

            HStack {
                Button("Decline") {
                    Task { await decline(invite) }
                }
                .buttonStyle(.bordered)

                Button("Accept") {
                    Task { await accept(invite) }
                }
                .buttonStyle(.borderedProminent)
                .tint(brandRed)
            }
            .disabled(busyInviteID == invite.id)

            Divider()
        }
    }

    // MARK: Actions

    func load() async {
        errorMessage = nil
        do {
            try await matchingManager.loadInvites()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func accept(_ invite: Invite) async {
        busyInviteID = invite.id
        errorMessage = nil
        defer { busyInviteID = nil }

        do {
            try await meetingManager.register(for: invite.meeting)
            try await matchingManager.deleteInvite(invite)
            //acceptedInvite = invite
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func decline(_ invite: Invite) async {
        busyInviteID = invite.id
        errorMessage = nil
        defer { busyInviteID = nil }

        do {
            try await matchingManager.deleteInvite(invite)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    let client = SupabaseClient(
        supabaseURL: URL(string: "https://qsdbxsyhzuguzuroqndy.supabase.co")!,
        supabaseKey: "sb_publishable_jLRZ5xEia6HOdaHvaPUSHA_uAVVlYP1"
    )
    NavigationStack {
        BuddiesView()
    }
    .environment(MatchingManager(client: client))
    .environment(MeetingManager(client: client))
}
