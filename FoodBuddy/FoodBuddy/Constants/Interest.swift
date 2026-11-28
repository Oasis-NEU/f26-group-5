//
//  Interest.swift
//  FoodBuddy
//
//  Created by James . on 10/13/26.
//
import Supabase

enum Interest: String, Codable, PostgrestFilterValue, CaseIterable {
    case movies = "Movies"
    
    case engineering = "Engineering"
    case english = "English"
    
    case basketball = "Basketball"
    case football = "Football"
    case baseball = "Baseball"
    case soccer = "Soccer"
    
    case running = "Running"
    case music = "Music"
    case goodFood = "Good food"
    case hiking = "Hiking"
    case photography = "Photography"
    case gaming = "Gaming"
    case sports = "Sports"
    case cycling = "Cycling"
    case art = "Art"
    case weightlifting = "Weightlifting"
    case yoga = "Yoga"
    case swimming = "Swimming"
    case reading = "Reading"
    case writing = "Writing"
    case cooking = "Cooking"
    case baking = "Baking"
    case coffee = "Coffee"
    case travel = "Travel"
    case fashion = "Fashion"
    case podcasts = "Podcasts"
        case theater = "Theater"
        case dance = "Dance"
        case boardGames = "Board games"
        case anime = "Anime"
        case volunteering = "Volunteering"
        case entrepreneurship = "Entrepreneurship"
        case investing = "Investing"
        case politics = "Politics"
        case languages = "Languages"
        case astronomy = "Astronomy"
        case robotics = "Robotics"
        case climate = "Climate"
        case pets = "Pets"
    
}
