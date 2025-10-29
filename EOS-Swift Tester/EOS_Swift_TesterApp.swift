//
//  EOS_Swift_TesterApp.swift
//  EOS-Swift Tester
//
//  Created by Erik Hatfield on 9/24/25.
//

import SwiftUI
import SwiftData

@main
struct EOS_Swift_TesterApp: App {
    var sharedModelContainer: ModelContainer = {
      let schema = Schema([
        CategoryModel.self,
        GroupModel.self,
        TypeModel.self,
        MarketGroupModel.self,
        DogmaEffectModel.self,
        DogmaAttributeModel.self,
        DogmaAttributeCategoryModel.self,
        TypeDogmaInfoModel.self,
        TypeDogmaEffectInfoModel.self,
        TypeDogmaAttributeInfoModel.self,
        ShipFittingModel.self,
        TournamentRuleSetModel.self,
        TournamentRulesBannedModel.self,
        TournamentRulesPointsModel.self,
        TournamentRulesPointedGroupModel.self,
        TournamentRulesPointedTypesModel.self,
        ModifierInfo.self
      ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
  
  @State var dataManager: DataManager
  
  init() {
    self.dataManager = DataManager(modelContainer: sharedModelContainer)
  }

    var body: some Scene {
        WindowGroup {
            ContentView()
            .environment(dataManager)
        }
        .modelContainer(sharedModelContainer)
    }
}
