////  BuddyView.swift
//  FoodBuddy
//
//  Created by Rohan Kumar on 12/3/26.
//
import SwiftUI

// One request from someone who wants to eat with me.
struct BuddyRequest: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let type: String
    let time: String
    let diningHall: DiningLocation
    let note: String
}

struct BuddiesView: View {
    let brandRed = Color(red: 200/255, green: 6/255, blue: 46/255)

    // Everyone meets at the entrance, no matter the request.
    let meetingSpot = "the entrance"

    @Environment(\.dismiss) private var dismiss

    // Sample requests for now. TODO: load these from Supabase.
    @State private var requests: [BuddyRequest] = [
        BuddyRequest(name: "Rohan K.", type: "Lunch", time: "Today, 12:30 pm",
                     diningHall: .stetson_east, note: "You matched!"),
        BuddyRequest(name: "Chloe J.", type: "Dinner", time: "Today, 5:30 pm",
                     diningHall: .stetson_east, note: "You matched!")
    ]

    // When you accept, this opens ChatView so you can talk.
    @State private var acceptedRequest: BuddyRequest?

    var body: some View {
        VStack {
            header

            ScrollView {
                VStack(alignment: .leading) {
                    Text("Requests for you")
                        .font(.title2)
                        .bold()

                    if requests.isEmpty {
                        Text("No requests right now. Come back later :)")
                            .foregroundStyle(.secondary)
                            .padding(.top, 8)
                    }

                    ForEach(requests) { request in
                        requestCard(request)
                    }
                }
                .padding()
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationDestination(item: $acceptedRequest) { request in
            ChatView(
                buddyName: request.name,
                diningHall: request.diningHall,
                meetingSpot: meetingSpot
            )
        }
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

    func requestCard(_ request: BuddyRequest) -> some View {
        VStack(alignment: .leading) {
            Text(request.name)
                .font(.headline)
            Text("\(request.type) at \(request.diningHall.rawValue)")
            Text(request.time)
                .foregroundStyle(.secondary)
            Text(request.note)
                .foregroundStyle(.secondary)

            HStack {
                Button("Decline") {
                    remove(request)
                }
                .buttonStyle(.bordered)

                Button("Accept") {
                    acceptedRequest = request
                    remove(request)
                }
                .buttonStyle(.borderedProminent)
                .tint(brandRed)
            }

            Divider()
        }
    }

    func remove(_ request: BuddyRequest) {
        requests.removeAll { $0.id == request.id }
    }
}

#Preview {
    NavigationStack {
        BuddiesView()
    }
}
