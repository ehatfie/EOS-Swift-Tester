//
//  TestViewModel.swift
//  EOS-Swift Tester
//
//  Created by Erik Hatfield on 9/24/25.
//
import EOS_Swift
import SwiftUI

@Observable
class TestViewModel {
  var fit: Fit?
  var dataManager: DataManager
  
  var ehp: ItemHP {
    return fit?.stats.hp ?? ItemHP(hull: 0.0, armor: 0.0, shield: 0.0)
  }
  
  init(dataManager: DataManager) {
    self.dataManager = dataManager
    Task {
      await dataManager.loadData()
    }
    
  }
  
  func doFit() {
    Task {
      let dataManager = dataManager
      let modelContext = dataManager.modelContext
      let dataHandler = TestDataHandler(modelContext: modelContext)
      let cacheHandler = YamlCacheHandler(cachePath: "")
      await SourceManager.shared.add(alias: "Tiamat", dataHandler: dataHandler, cacheHandler: cacheHandler, makeDefault: true)
      // SourceManager.add('tiamat', data_handler, cache_handler, make_default=True)
      print("++ added source manager")
      let eveGroups = await dataHandler.getEveGroups()
      let skillGroups = Set(eveGroups.filter({ $0.categoryID == 16 }).map { $0.groupID })// maybe should be a dictionary
      print("++ got eve groups")
      let start = Date()
      let eveTypes = await dataHandler.getEveTypes()
      print("got \(eveTypes.count) eve types in \(Date().timeIntervalSince(start))")
      
      let skills = eveTypes.filter { value in
        guard let groupID = value.groupID else { return false }
        return skillGroups.contains(groupID)
      }.map { $0.typeID }
      
      let fit = Fit(fleet: nil)
      self.fit = fit
      print("++ made fit ss \(fit.solarSystem)")
      let ship = Ship(typeId: 32311) // Navy Typhoon
      fit.ship = ship
      print("++ set ship")
      
      for skillId in skills {
        fit.skills.add(item: Skill(typeId: skillId, level: 5))
      }
      
      print("++ fit skills count \(fit.skills.length())")
      /*
       # 4x 800mm with hail
       12779 = hail
       2929 = 800mm
       */
      
      fit.modules.high.equip(item: ModuleHigh(typeId: 2929, state: .overload, charge: Charge(typeId: 12779)))
//      fit.modules.high.equip(item: ModuleHigh(typeId: 2929, state: .overload, charge: Charge(typeId: 12779)))
//      fit.modules.high.equip(item: ModuleHigh(typeId: 2929, state: .overload, charge: Charge(typeId: 12779)))
//      fit.modules.high.equip(item: ModuleHigh(typeId: 2929, state: .overload, charge: Charge(typeId: 12779)))
//
//      // 4x Torp launcher with nova rages
//      fit.modules.high.equip(item: ModuleHigh(typeId: 2420, state: .overload, charge: Charge(typeId: 24519)))
//      fit.modules.high.equip(item: ModuleHigh(typeId: 2420, state: .overload, charge: Charge(typeId: 24519)))
//      fit.modules.high.equip(item: ModuleHigh(typeId: 2420, state: .overload, charge: Charge(typeId: 24519)))
//      fit.modules.high.equip(item: ModuleHigh(typeId: 2420, state: .overload, charge: Charge(typeId: 24519)))
      
      
      //fit.modules.mid.equip(item: ModuleMid(typeId: 5945, state: .overload)) // Top named 100MN MWD
//      fit.modules.mid.equip(item: ModuleMid(typeId: 4833, state: .active, charge: Charge(typeId: 32014))) // Named med cap injector with 800
//      fit.modules.mid.equip(item: ModuleMid(typeId: 9622, state: .overload)) // Named EM hardener
//      fit.modules.mid.equip(item: ModuleMid(typeId: 5443, state: .overload)) // Best named scram
//      fit.modules.mid.equip(item: ModuleMid(typeId: 2281, state: .overload)) //T2 invuln
//
      //fit.modules.low.equip(item: ModuleLow(typeId: 2048, state: .online))   // T2 DC
//      fit.modules.low.equip(item: ModuleLow(typeId: 519, state: .online))    // T2 gyrostab
//      fit.modules.low.equip(item: ModuleLow(typeId: 519, state: .online))    // T2 gyrostab
//      fit.modules.low.equip(item: ModuleLow(typeId: 22291, state: .online))  // T2 BCU
//      fit.modules.low.equip(item: ModuleLow(typeId: 22291, state: .online))  // T2 BCU
//      fit.modules.low.equip(item: ModuleLow(typeId: 4405, state: .online))   // T2 DDA
//      fit.modules.low.equip(item: ModuleLow(typeId: 4405, state: .online))   // T2 DDA
      
      do {
        try fit.validate(skipChecks: [])
      } catch let error {
        print("++ fit validate error \(error)")
      }
      
      //fit.stats.getdps
    }
  }
}


/*
 data_handler = JsonDataHandler('data_folder/phobos/')  # Folder with Phobos data dump
 cache_handler = JsonCacheHandler('data_folder/cache/eos_tq.json.bz2')
 SourceManager.add('tiamat', data_handler, cache_handler, make_default=True)

 skill_groups = set(row['groupID'] for row in data_handler.get_evegroups() if row['categoryID'] == 16)
 skills = set(row['typeID'] for row in data_handler.get_evetypes() if row['groupID'] in skill_groups)

 fit = Fit()
 fit.ship = Ship(32311)  # Navy Typhoon

 for skill_id in skills:
     fit.skills.add(Skill(skill_id, level=5))

 # 4x 800mm with hail
 fit.modules.high.equip(ModuleHigh(2929, state=State.overload, charge=Charge(12779)))
 fit.modules.high.equip(ModuleHigh(2929, state=State.overload, charge=Charge(12779)))
 fit.modules.high.equip(ModuleHigh(2929, state=State.overload, charge=Charge(12779)))
 fit.modules.high.equip(ModuleHigh(2929, state=State.overload, charge=Charge(12779)))
 # 4x Torp launcher with nova rages
 fit.modules.high.equip(ModuleHigh(2420, state=State.overload, charge=Charge(24519)))
 fit.modules.high.equip(ModuleHigh(2420, state=State.overload, charge=Charge(24519)))
 fit.modules.high.equip(ModuleHigh(2420, state=State.overload, charge=Charge(24519)))
 fit.modules.high.equip(ModuleHigh(2420, state=State.overload, charge=Charge(24519)))

 fit.modules.mid.equip(ModuleMid(5945, state=State.overload))  # Top named 100MN MWD
 fit.modules.mid.equip(ModuleMid(4833, state=State.active, charge=Charge(32014)))  # Named med cap injector with 800
 fit.modules.mid.equip(ModuleMid(9622, state=State.active))  # Named EM hardener
 fit.modules.mid.equip(ModuleMid(5443, state=State.active))  # Best named scram
 fit.modules.mid.equip(ModuleMid(2281, state=State.active))  # T2 invuln

 fit.modules.low.equip(ModuleLow(2048, state=State.online))   # T2 DC
 fit.modules.low.equip(ModuleLow(519, state=State.online))    # T2 gyrostab
 fit.modules.low.equip(ModuleLow(519, state=State.online))    # T2 gyrostab
 fit.modules.low.equip(ModuleLow(22291, state=State.online))  # T2 BCU
 fit.modules.low.equip(ModuleLow(22291, state=State.online))  # T2 BCU
 fit.modules.low.equip(ModuleLow(4405, state=State.online))   # T2 DDA
 fit.modules.low.equip(ModuleLow(4405, state=State.online))   # T2 DDA

 fit.rigs.add(Rig(26082))  # T1 therm rig
 fit.rigs.add(Rig(26088))  # T1 extender
 fit.rigs.add(Rig(26088))  # T1 extender

 # 8x Ogre II
 fit.drones.add(Drone(2446, state=State.active))
 fit.drones.add(Drone(2446, state=State.active))
 fit.drones.add(Drone(2446, state=State.active))
 fit.drones.add(Drone(2446, state=State.active))
 fit.drones.add(Drone(2446, state=State.active))
 fit.drones.add(Drone(2446, state=State.offline))
 fit.drones.add(Drone(2446, state=State.offline))
 fit.drones.add(Drone(2446, state=State.offline))

 fit.implants.add(Implant(13231))  # 3% torp dmg
 fit.implants.add(Implant(10228))  # 3% shield capacity
 fit.implants.add(Implant(24663))  # zor hyperlink
 fit.implants.add(Implant(13244))  # 3% turret dmg
 fit.implants.add(Implant(13219))  # 3% large projectile dmg

 fit.boosters.add(Booster(28672))  # Synth crash
 fit.boosters.add(Booster(28674))  # Synth drop

 fit.validate()
 */
