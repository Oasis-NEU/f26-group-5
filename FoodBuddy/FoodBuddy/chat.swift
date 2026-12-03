import SwiftUI

// One chat message.
struct Message: Identifiable {
    let id = UUID()
    let text: String
    let isMine: Bool
}

// The fixed list of things a person can say.
enum QuickReply: String, CaseIterable {
    case onMyWay  = "On my way! 🚶"
    case here     = "I’m here"
    case late     = "Running 5 min late"
    case sitting  = "Where are you sitting?"
    case sounds   = "Sounds good 👍"
    case cantMake = "Can’t make it, sorry"
}

struct ChatView: View {
    let brandRed = Color(red: 200/255, green: 6/255, blue: 46/255)

    let buddyName: String
    let diningHall: DiningLocation
    let meetingSpot: String

    @Environment(\.dismiss) private var dismiss

    @State private var messages: [Message] = []

    var body: some View {
        VStack(spacing: 0) {
            header
            planCard
            messageList
            Divider()
            quickReplies
        }
        .navigationBarBackButtonHidden(true)
    }

    var header: some View {
        ZStack {
            Text(buddyName)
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

    var planCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "mappin.and.ellipse")
                .font(.title3)
                .foregroundStyle(brandRed)
            VStack(alignment: .leading) {
                Text(diningHall.rawValue)
                    .bold()
                Text("Meet at \(meetingSpot)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(brandRed.opacity(0.08))
    }

    var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 8) {
                    if messages.isEmpty {
                        Text("Tap a reply below to say hi")
                            .foregroundStyle(.secondary)
                            .padding(.top, 40)
                    }
                    ForEach(messages) { message in
                        bubble(message)
                            .id(message.id)
                    }
                }
                .padding()
            }
            .onChange(of: messages.count) {
                if let last = messages.last {
                    withAnimation {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
        }
    }

    func bubble(_ message: Message) -> some View {
        HStack {
            if message.isMine { Spacer(minLength: 40) }
            Text(message.text)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(message.isMine ? brandRed : Color.gray.opacity(0.2))
                .foregroundStyle(message.isMine ? .white : .primary)
                .clipShape(RoundedRectangle(cornerRadius: 18))
            if !message.isMine { Spacer(minLength: 40) }
        }
    }

    var quickReplies: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], alignment: .leading) {
            ForEach(QuickReply.allCases, id: \.self) { reply in
                Button {
                    messages.append(Message(text: reply.rawValue, isMine: true))
                } label: {
                    Text(reply.rawValue)
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(Color.gray.opacity(0.2))
                        .foregroundStyle(.primary)
                        .clipShape(Capsule())
                }
            }
        }
        .padding()
    }
}

#Preview {
    NavigationStack {
        ChatView(
            buddyName: "Rohan",
            diningHall: .stetson_east,
            meetingSpot: "stetson dining hall"
        )
    }
}
