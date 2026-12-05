import SwiftUI
import Foundation

struct MeetingHorizontalCardView: View {
    var meeting: Meeting
    let brandRed = Color(red: 200/255, green: 6/255, blue: 46/255)
    
    var body: some View {
        HStack {
            Image(systemName: "fork.knife")
                .foregroundStyle(brandRed)
                .frame(width: 44, height: 44)
                .background(brandRed.opacity(0.12))
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(meeting.date, style: .time)
                        .bold()
                    Text("● \(meeting.location.rawValue)")
                }
                Text("\(meeting.mealType) with \(meeting.users.count-1) others")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(14)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
    }
}

#Preview {
    MeetingHorizontalCardView(meeting: Meeting(id: UUID(), date: Date.now, location: .international_village, users: []))
}
