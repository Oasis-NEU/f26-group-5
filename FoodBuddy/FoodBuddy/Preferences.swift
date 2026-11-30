//
//  Preferences.swift
//  FoodBuddy
//
//  Created by Chloe Mccarrick on 11/28/26.
//

import Observation

@Observable
final class Preferences {
    var interests: Set<Interest> = []
    var diningHall = "Steast"
    var mealTime = "Dinner"
    var hasMealPlan = true
}
