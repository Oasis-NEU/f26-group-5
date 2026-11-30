//
//  Interest.swift
//  FoodBuddy
//
//  Created by James . on 10/13/26.
//
import Supabase

enum Interest: String, Codable, PostgrestFilterValue, CaseIterable {
    // MARK: - Sports
    case sports = "Sports"
    case basketball = "Basketball"
    case football = "Football"
    case baseball = "Baseball"
    case soccer = "Soccer"

    // MARK: - Fitness & Outdoors
    case running = "Running"
    case cycling = "Cycling"
    case swimming = "Swimming"
    case weightlifting = "Weightlifting"
    case yoga = "Yoga"
    case hiking = "Hiking"

    // MARK: - Food & Drink
    case goodFood = "Good food"
    case cooking = "Cooking"
    case baking = "Baking"
    case coffee = "Coffee"

    // MARK: - Arts & Performance
    case art = "Art"
    case photography = "Photography"
    case music = "Music"
    case dance = "Dance"
    case theater = "Theater"

    // MARK: - Entertainment & Media
    case movies = "Movies"
    case anime = "Anime"
    case gaming = "Gaming"
    case boardGames = "Board games"
    case podcasts = "Podcasts"

    // MARK: - Reading, Writing & Language
    case reading = "Reading"
    case writing = "Writing"
    case english = "English"
    case languages = "Languages"

    // MARK: - STEM
    case engineering = "Engineering"
    case robotics = "Robotics"
    case astronomy = "Astronomy"

    // MARK: - Business & Money
    case entrepreneurship = "Entrepreneurship"
    case investing = "Investing"

    // MARK: - Lifestyle
    case travel = "Travel"
    case fashion = "Fashion"
    case pets = "Pets"

    // MARK: - Causes & Community
    case volunteering = "Volunteering"
    case politics = "Politics"
    case climate = "Climate"
}
