import SwiftUI
import Foundation

struct HomeView: View {
    var manager: MeetingManager
    @Environment(AuthManager.self) private var auth
    let brandRed = Color(red: 200/255, green: 6/255, blue: 46/255)
    
    @State private var showingProfile = false
    @State private var showingCreator = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                greeting
                todaysPlans
                availableToday
            }.safeAreaInset(edge: .bottom) {
                Button {
                    showingCreator = true
                } label: {
                    Label("", systemImage: "plus")
                }
                .padding(.bottom, 8)
            }.toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingProfile = true
                    } label: {
                        Image(systemName: "person.circle")
                            .font(.title2)
                    }
                }
            }.sheet(isPresented: $showingCreator) {
                MeetingCreatorView()
            }.sheet(isPresented: $showingProfile) {
                ProfileView()
            }.task {
                try? await manager.loadMeetings()
            }
        }
    }
    
    // MARK: View Components
    
    var greeting: some View {
        VStack{
        Text("Good Morning,")
            .font(.title2)
            .bold()
        Text(auth.currentUser?.name ?? "")
            .font(.title2)
            .bold()
        }
    }
    
    var todaysPlans: some View {
        ForEach(getMyMeetings(), id: \.self) { meeting in
            MeetingHorizontalCardView(meeting: meeting)
        }
    }
    
    var availableToday: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            ForEach(getNotMyMeetings(), id: \.self) { meeting in
                MeetingBlockCardView(meeting: meeting, manager: manager)
            }
        }
    }
    
    // MARK: Helpers
    
    func getMyMeetings() -> [Meeting] { // return all meetings this user is in
        var mine: [Meeting] = []
        for meeting in manager.meetings {
            if manager.isRegistered(for: meeting) {
                mine.append(meeting)
            }
        }
        return mine
    }
    
    func getNotMyMeetings() -> [Meeting] { // return all meetings this user is not in
        var notMine: [Meeting] = []
        for meeting in manager.meetings {
            if !manager.isRegistered(for: meeting) {
                notMine.append(meeting)
            }
        }
        return notMine
    }
}
