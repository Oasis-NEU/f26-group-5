import SwiftUI
import Foundation
import Supabase

@main
struct FoodBuddyApp: App {
    let supabase: SupabaseClient
    @State private var auth: AuthManager
    @State private var meetingManager: MeetingManager
    @State private var matchingManager: MatchingManager

    init() {
        let client = SupabaseClient(
            supabaseURL: URL(string: "https://qsdbxsyhzuguzuroqndy.supabase.co")!,
            supabaseKey: "sb_publishable_jLRZ5xEia6HOdaHvaPUSHA_uAVVlYP1"
        )
        self.supabase = client
        _auth = State(initialValue: AuthManager(client: client))
        _meetingManager = State(initialValue: MeetingManager(client: client))
        _matchingManager = State(initialValue: MatchingManager(client: client))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                switch auth.state {
                case .loading:
                    ProgressView()
                case .signedOut:
                    SignInView()
                case .needsProfile:
                    ProfileSetupView()
                case .signedIn:
                    HomeView(manager: meetingManager)
                case .failed(let message):
                    Text(message)
                }
            }
            .environment(auth)
            .environment(meetingManager)
            .environment(matchingManager)
        }
    }
}
