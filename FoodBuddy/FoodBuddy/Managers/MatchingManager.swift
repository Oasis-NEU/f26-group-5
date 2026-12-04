import Foundation
import Supabase

@MainActor
@Observable
final class MatchingManager {
    private let client: SupabaseClient
    private(set) var invites: [Invite] = []
    
    init(client: SupabaseClient) {
        self.client = client
    }
    
    func sendInvites(for meeting: Meeting, to users: [User]) async throws {
        guard !users.isEmpty else { return }

        let senderID = try await client.auth.session.user.id

        let rows = users.map { user in
            InviteRow(meeting_id: meeting.id, sender_id: senderID, receiver_id: user.id)
        }

        try await client
            .from("meeting_invites")
            .insert(rows)
            .execute()
    }
    
    func findMatches(for user: User, count: Int = 5) async throws -> [User] {
        let others: [User] = try await client
            .from("users")
            .select()
            .neq("id", value: user.id) // fetch every user except for this user
            .execute()
            .value

        let scored = others.map { other in
            (user: other, score: scoreCompatibility(user1: user, user2: other))
        }

        return scored
            .sorted { $0.score > $1.score }
            .prefix(count)
            .map { $0.user }
    }
    
    func loadInvites() async throws {
        let myID = try await client.auth.session.user.id

        let rows: [Invite] = try await client
            .from("meeting_invites")
            .select("meeting:meetings(id, date, location, users!meeting_participants(*)), sender:users!sender_id(*)")
            .eq("receiver_id", value: myID)
            .execute()
            .value

        invites = rows.filter { $0.meeting.date >= .now } // skip invites to meetings that already happened
    }
    
    func deleteInvite(_ invite: Invite) async throws {
        let myID = try await client.auth.session.user.id

        try await client
            .from("meeting_invites")
            .delete()
            .eq("meeting_id", value: invite.meeting.id)
            .eq("receiver_id", value: myID)
            .execute()

        invites.removeAll { $0.id == invite.id }
    }
    
    private func scoreCompatibility(user1: User, user2: User) -> Int {
        var score = 0
        
        if user1.diningHall == user2.diningHall { score += 1 }
        
        let shared = Set(user1.interests).intersection(user2.interests)
        score += shared.count
        
        return score
    }
}

private struct InviteRow: Encodable {
    let meeting_id: UUID
    let sender_id: UUID
    let receiver_id: UUID
}
