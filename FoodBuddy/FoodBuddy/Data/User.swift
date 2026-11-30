//
//  User.swift
//  FoodBuddy
//
//  Created by James . on 10/13/26.
//
import Foundation

struct User: Codable, Identifiable, Hashable {
    let id: UUID
    
    var name: String
    var email: String
    var year: Int
    var gender: String
    var major: Major
    
    // MARK: Preferences
    var diningHall: DiningLocation
    var mealTime: String
    var hasMealPlan: Bool
    var interests: [Interest]
    
    enum CodingKeys: String, CodingKey {
        case id, name, email, year, gender, major, interests
        case diningHall = "dining_hall"
        case mealTime = "meal_time"
        case hasMealPlan = "has_meal_plan"
    }
}
