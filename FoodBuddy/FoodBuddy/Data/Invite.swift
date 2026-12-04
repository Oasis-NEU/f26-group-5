//
//  Invite.swift
//  FoodBuddy
//
//  Created by James . on 12/3/26.
//

import Foundation

struct Invite: Decodable, Identifiable, Hashable {
    let meeting: Meeting
    let sender: User

    var id: UUID { meeting.id }
}
