import SwiftUI
import Foundation

struct HomeView: View {
    var manager: MeetingManager
    @Environment(AuthManager.self) private var auth
    @Environment(MatchingManager.self) private var matchingManager
    let brandRed = Color(red: 200/255, green: 6/255, blue: 46/255)
    
    @State private var showInProgress = false
    @State private var showingProfile = false
    @State private var showingCreator = false
    @State private var showingBuddies = false
    @State private var selectedMeeting: Meeting? // opens the detail sheet for the given meeting when not nil
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24){
                    greeting
                    myPlans
                    requestCard
                    availableToday
                }
                .padding()
            }
            .background(Color(red: 246/255, green: 245/255, blue: 241/255)
                .ignoresSafeArea()).overlay(alignment: .bottomTrailing) {
                Button {
                    showingCreator = true
                }label: {
                    Image(systemName: "plus")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                        .frame(width: 60, height: 60)
                        .background(brandRed)
                        .clipShape(Circle())
                        .shadow(color: brandRed.opacity(0.4), radius: 12, y:8)
                }
                .padding(24)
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
                ToolbarItem(placement: .principal){
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 70)
                }
            }.sheet(isPresented: $showingCreator) {
                NavigationStack{
                    MeetingCreatorView()
                }
            }.sheet(isPresented: $showingProfile) {
                ProfileView()
            }
            .sheet(isPresented: $showingBuddies) {
                NavigationStack { // the sheet needs its own navstack so accepting an invite can open chatview
                    BuddiesView()
                }
            }.sheet(item: $selectedMeeting) { meeting in
                MeetingDetailView(meeting: meeting)
            }.alert("In progress 🚧", isPresented: $showInProgress) {
                Button("OK", role: .cancel) { }
            }.task {
                try? await manager.loadMeetings()
                try? await matchingManager.loadInvites()
            }
        }
    }
    
    // MARK: View Components
    
    var greeting: some View {
        VStack(alignment: .leading){
        Text("Hello,")
            .font(.largeTitle)
        Text(auth.currentUser?.name ?? "")
            .font(.largeTitle)
            .bold()
        }
    }
    
    var myPlans: some View {
        VStack(alignment: .leading, spacing: 12 ){
            Text("Your plans")
                .font(.title3)
                .bold()
            ForEach(getMyMeetings(), id: \.self) { meeting in
                Button {
                    selectedMeeting = meeting
                }label: {
                    MeetingHorizontalCardView(meeting: meeting)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    var availableToday: some View {
        VStack(alignment: .leading, spacing: 12){
            Text("What's available")
                .font(.title3)
                .bold()
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12){
                    ForEach(getNotMyMeetings(), id: \.self) { meeting in
                        MeetingBlockCardView(meeting: meeting, manager: manager)
                            .contentShape(Rectangle())
                            .onTapGesture { selectedMeeting = meeting }
                    }
                }
                .padding(.vertical, 6)
            }
        }
    }
    
    var requestCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Send out a quick request")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
            Text("Who's eating with you today?")
                .font(.title2)
                .bold()
                .foregroundStyle(.white)

            HStack(spacing: 10) {
                Button { showingCreator = true } label: {
                    requestTile("person.badge.plus", "General buddy")
                }
                Button { showInProgress = true } label: {
                    requestTile("cup.and.saucer", "Coffee chat")
                }
                Button { showInProgress = true } label: {
                    requestTile("ticket", "Dining hall guest")
                }
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .background(brandRed)
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .shadow(color: brandRed.opacity(0.35), radius: 16, y: 10)
    }

    func requestTile(_ icon: String, _ title: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
            Text(title)
                .font(.caption)
                .bold()
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, minHeight: 80)
        .background(.white.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 18))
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
