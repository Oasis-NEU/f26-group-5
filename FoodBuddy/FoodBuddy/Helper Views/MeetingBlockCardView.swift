import SwiftUI
import Foundation
import Supabase

struct MeetingBlockCardView: View {
    var meeting: Meeting
    var manager: MeetingManager
    
    var body: some View {
        VStack {
            Text(meeting.mealType)
            Text(meeting.date, style: .time)
            if let interest = meeting.mostCommonInterest {
                Text(interest.rawValue)
            }
            Button("Join") {
                Task {
                    try await manager.register(for: meeting) // TODO: error handling
                }
            }
        }
    }
}
