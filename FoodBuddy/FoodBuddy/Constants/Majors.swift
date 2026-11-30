//
//  Majors.swift
//  FoodBuddy
//
//  Created by James . on 11/30/26.
//
import SwiftUI
import Foundation
import Supabase

enum Major: String, Codable, CaseIterable, PostgrestFilterValue {
    // Khoury College of Computer Sciences
    case computerScience = "Computer Science"
    case cybersecurity = "Cybersecurity"
    case dataScience = "Data Science"

    // College of Engineering
    case bioengineering = "Bioengineering"
    case chemicalEngineering = "Chemical Engineering"
    case civilEngineering = "Civil Engineering"
    case computerEngineering = "Computer Engineering"
    case electricalEngineering = "Electrical Engineering"
    case environmentalEngineering = "Environmental Engineering"
    case industrialEngineering = "Industrial Engineering"
    case mechanicalEngineering = "Mechanical Engineering"

    // College of Science
    case appliedPhysics = "Applied Physics"
    case behavioralNeuroscience = "Behavioral Neuroscience"
    case biochemistry = "Biochemistry"
    case biology = "Biology"
    case cellAndMolecularBiology = "Cell and Molecular Biology"
    case chemistry = "Chemistry"
    case ecologyAndEvolutionaryBiology = "Ecology and Evolutionary Biology"
    case environmentalAndSustainabilityScience = "Environmental and Sustainability Science"
    case marineBiology = "Marine Biology"
    case mathematics = "Mathematics"
    case physics = "Physics"
    case psychology = "Psychology"

    // Bouvé College of Health Sciences
    case exerciseScience = "Exercise Science"
    case healthScience = "Health Science"
    case nursing = "Nursing"
    case pharmaceuticalSciences = "Pharmaceutical Sciences"
    case pharmacy = "Pharmacy"
    case physicalTherapy = "Physical Therapy"
    case publicHealth = "Public Health"
    case speechLanguagePathologyAndAudiology = "Speech-Language Pathology and Audiology"

    // D'Amore-McKim School of Business
    case businessAdministration = "Business Administration"
    case internationalBusiness = "International Business"

    // College of Arts, Media and Design
    case architecture = "Architecture"
    case communicationStudies = "Communication Studies"
    case design = "Design"
    case gameArtAndAnimation = "Game Art and Animation"
    case gameDesign = "Game Design"
    case journalism = "Journalism"
    case mediaArts = "Media Arts"
    case mediaAndScreenStudies = "Media and Screen Studies"
    case music = "Music"
    case theatre = "Theatre"

    // College of Social Sciences and Humanities
    case africanaStudies = "Africana Studies"
    case americanSignLanguage = "American Sign Language"
    case anthropology = "Anthropology"
    case criminologyAndCriminalJustice = "Criminology and Criminal Justice"
    case culturesSocietiesAndGlobalStudies = "Cultures, Societies, and Global Studies"
    case economics = "Economics"
    case english = "English"
    case history = "History"
    case humanServices = "Human Services"
    case internationalAffairs = "International Affairs"
    case linguistics = "Linguistics"
    case philosophy = "Philosophy"
    case politicalScience = "Political Science"
    case religiousStudies = "Religious Studies"
    case sociology = "Sociology"
    case spanish = "Spanish"

    // Other
    case undeclared = "Undeclared"
}
