import SwiftUI
import Foundation
import Supabase

struct MeetingBlockCardView: View {
    var meeting: Meeting
    var manager: MeetingManager
    let brandRed = Color(red: 200/255, green: 6/255, blue: 46/255)
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(meeting.mealType)
                .bold()
            Text(meeting.date, style: .time)
                .font(.title)
                .bold()
            if let interest = meeting.mostCommonInterest {
                Text(interest.rawValue)
                    .font(.caption)
                    .bold()
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(brandRed.opacity(0.12))
                    .clipShape(Capsule())
            }
            Button{
                Task {
                    try await manager.register(for: meeting) // TODO: error handling
                }
            }label:{
                Text("Join")
                    .bold()
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.black)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
        }
        .padding(16)
        .frame(width: 160, alignment: .leading)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
    }
}
