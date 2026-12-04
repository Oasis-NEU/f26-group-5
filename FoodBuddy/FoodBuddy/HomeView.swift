import SwiftUI
import Foundation

struct HomeView: View {
    var manager: MeetingManager
    @Environment(AuthManager.self) private var auth
    @Environment(MatchingManager.self) private var matchingManager
    let brandRed = Color(red: 200/255, green: 6/255, blue: 46/255)
    
    @State private var showingProfile = false
    @State private var showingCreator = false
    @State private var showingBuddies = false
    @State private var selectedMeeting: Meeting? // opens the detail sheet for the given meeting when not nil
    
    var body: some View {
        NavigationStack {
            ScrollView {
                greeting
                myPlans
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
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showingBuddies = true
                    } label: {
                        Image(systemName: "envelope")
                            .font(.title2)
                    }
                }
            }.sheet(isPresented: $showingCreator) {
                MeetingCreatorView()
            }.sheet(isPresented: $showingProfile) {
                ProfileView()
            }
            .sheet(isPresented: $showingBuddies) {
                NavigationStack { // the sheet needs its own navstack so accepting an invite can open chatview
                    BuddiesView()
                }
            }.sheet(item: $selectedMeeting) { meeting in
                MeetingDetailView(meeting: meeting)
            }.task {
                try? await manager.loadMeetings()
                try? await matchingManager.loadInvites()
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
    
    var myPlans: some View {
        ForEach(getMyMeetings(), id: \.self) { meeting in
            Button {
                selectedMeeting = meeting
            } label: {
                MeetingHorizontalCardView(meeting: meeting)
            }
        }
    }
    
    var availableToday: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            ForEach(getNotMyMeetings(), id: \.self) { meeting in
                MeetingBlockCardView(meeting: meeting, manager: manager)
                    .contentShape(Rectangle())
                    .onTapGesture { selectedMeeting = meeting }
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
