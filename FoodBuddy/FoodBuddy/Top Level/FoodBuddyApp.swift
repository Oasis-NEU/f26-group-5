import SwiftUI
import Foundation
import Supabase

@main
struct FoodBuddyApp: App {
    let supabase: SupabaseClient
    @State private var auth: AuthManager
    @State private var meetings: MeetingManager

    init() {
        let client = SupabaseClient(
            supabaseURL: URL(string: "https://qsdbxsyhzuguzuroqndy.supabase.co")!,
            supabaseKey: "sb_publishable_jLRZ5xEia6HOdaHvaPUSHA_uAVVlYP1"
        )
        self.supabase = client
        _auth = State(initialValue: AuthManager(client: client))
        _meetings = State(initialValue: MeetingManager(client: client))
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
                    HomeView(manager: meetings)
                case .failed(let message):
                    Text(message)
                }
            }
            .environment(auth)
        }
    }
}
