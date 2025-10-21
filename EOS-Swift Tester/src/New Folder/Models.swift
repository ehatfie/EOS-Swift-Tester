import EOS_Swift
//
//  Models.swift
//  EOS-Swift Tester
//
//  Created by Erik Hatfield on 10/6/25.
//
import Foundation
@preconcurrency import SwiftData

/*
 let fetchDescriptor = FetchDescriptor(
   predicate: TypeModel.predicate(typeId: typeId)
 )

 return ((try? modelContext.fetch(fetchDescriptor)) ?? []).first
 */

class TestDataHandler: DataHandlerProtocol {
  var modelContext: ModelContext

  init(modelContext: ModelContext) {
    self.modelContext = modelContext
  }

  func getEveTypes() async -> [EOS_Swift.EveTypeData] {
    let typeModels = await self.fetchModels(TypeModel.self)
    let results = typeModels.map { value in
      (value.typeId, value)
    }
    return results.compactMap { value -> EveTypeData? in
      let typeId = value.0
      let data = value.1
      if typeId == 2929 {
        print(
          EveTypeData(
            typeID: typeId,
            groupID: data.groupID,
            capacity: data.capacity,
            mass: data.mass,
            radius: data.radius,
            volume: data.volume
          )
        )
      }
      return EveTypeData(
        typeID: typeId,
        groupID: data.groupID,
        capacity: data.capacity,
        mass: data.mass,
        radius: data.radius,
        volume: data.volume
      )
    }
  }

  func getEveGroups() async -> [EOS_Swift.EveGroupData] {
    let groupModels = await self.fetchModels(GroupModel.self).map { value in
      return (value.groupId, value)
    }
    let eveGroupData = groupModels.map {
      EveGroupData(groupID: $0.0, categoryID: $0.1.categoryID)
    }
    return eveGroupData
  }

  func getDogmaAttributes() async -> [EOS_Swift.DogmaAttributeData] {
    let dogmaAttributeModels = await self.fetchModels(DogmaAttributeModel.self)
    return dogmaAttributeModels.map { model in
      return DogmaAttributeData(from: model)
    }
  }
  
  func splitAndCreate(data: [TypeDogmaAttributeInfoModel], splits: Int = 3) async -> [DogmaTypeAttributeData] {
    print("** splitAndCreate \(data.count)")
    guard splits > 0 else {
      return data.lazy.map { DogmaTypeAttributeData(typeID: $0.typeID, attributeID: $0.attributeID, value: $0.value) }
    }
    
    let keyValueCount = data.count

    let top = Array(data[0..<keyValueCount / 2])
    let bottom = Array(data[keyValueCount / 2..<keyValueCount])
//    
//    async let one = splitAndCreate(data: top, splits: splits - 1)
//    async let two = splitAndCreate(data: bottom, splits: splits - 1)
//
//    return await [one, two].lazy.flatMap { $0 }
    let values = await withTaskGroup(
      of: [DogmaTypeAttributeData].self,
      returning: [DogmaTypeAttributeData].self
    ) { taskGroup in
      var returnValues = [DogmaTypeAttributeData]()

      taskGroup.addTask {
        await self.splitAndCreate(data: top, splits: splits - 1)
      }
      
      taskGroup.addTask {
        await self.splitAndCreate(data: bottom, splits: splits - 1)
      }

      for await result in taskGroup {
        returnValues.append(contentsOf: result)
      }

      return returnValues
    }
    return values
  }

  func getDogmaTypeAttributes() async -> [
    DogmaTypeAttributeData
  ] {
    print("++ getDogmaTypeAttributes")
    
   // let dogmaTypeAttributes = await self.fetchModels(TypeDogmaInfoModel.self)
    let start = Date()
    let other = await self.fetchModels(TypeDogmaAttributeInfoModel.self)
    //let foo = Array(other)
//    let keyValueCount = other.count
//
//    let top = Array(other[0..<keyValueCount / 2])
//    let bottom = Array(other[keyValueCount / 2..<keyValueCount])
    //let others1 = other.map { $0 }
    //let others = other.map { DogmaTypeAttributeData(typeID: $0.typeID, attributeID: $0.attributeID, value: $0.value) }
    //print("** others fetch took \(Date().timeIntervalSince(start))s for \(others1.count)")
    //return others
//    async let one = splitAndCreate(data: Array(top))
//    async let two = splitAndCreate(data: Array(bottom))
//    let one1 = await one
//    let two1 = await two
//    
    //return one1 + two1
    return await splitAndCreate(data: other)
    //return others.map { DogmaTypeAttributeData(typeID: $0.typeID, attributeID: $0.attributeID, value: $0.value) }
//    let result = await withTaskGroup(
//      of: [DogmaTypeAttributeData].self,
//      returning: [DogmaTypeAttributeData].self
//    ) { taskGroup in
//
//      for value in dogmaTypeAttributes {
//        let attributes = value.attributes
//        taskGroup.addTask {
//          //let sum = await self.makeDogmaTypeAttributeData(typeId: typeId, models: attributes)
//          return attributes.lazy.map { DogmaTypeAttributeData(typeID: $0.typeID, attributeID: $0.attributeID, value: $0.value)}
//        }
//
//      }
//
//      var returnValues: [DogmaTypeAttributeData] = []
//      for await value in taskGroup {
//       // print("** taskGroup value")
//        returnValues.append(contentsOf: value)
//       
//      }
//      return returnValues
//    }
//
//    return result
    
//    let conv: [(Int64, [TypeDogmaAttributeInfoModel])] = dogmaTypeAttributes.map { value in
//      (value.typeId, value.attributes)
//    }
//    
//    let conv2: [(Int64, TypeDogmaInfoModel)] = dogmaTypeAttributes.map { value in
//      (value.typeId, value)
//    }
//    // TypeDogmaInfoModel
//    
//   
//    let start = Date()
//    var returnValues: [(Int64, DogmaTypeAttributeData)] = []
//    let values = await splitAndMake3(data: conv2)
    

//    let foo = conv.flatMap { value in
//      
//      return value.1.map { value2 in
//        
//        (value.0, DogmaTypeAttributeData(typeID: value2.typeID, attributeID: value2.attributeID, value: value2.value))
//      }
//    }
//    print("** conv process took \(Date().timeIntervalSince(start))")
//    return values
    //return await splitAndMake2(data: conv)
    //return foo
    //let mathedObjects = await splitAndMake(data: dogmaTypeAttributes)
    //TypeDogmaAttributeInfoModel
    // func splitAndMake(data: [(Int64, TypeDogmaInfoModel)], splits: Int = 6) async -> [(Int64, [AttrId: DogmaTypeAttributeData])]
    

  }

  func makeTypeDogmaAttributeData(
    typeId: Int64,
    models: [TypeDogmaAttributeInfoModel]
  ) async -> [(Int64, TypeDogmaAttributeData)] {
    let result = await withTaskGroup(
      of: (Int64, TypeDogmaAttributeData).self,
      returning: [(Int64, TypeDogmaAttributeData)].self
    ) { taskGroup in
      for value in models {
        taskGroup.addTask {
          return (
            typeId,
            TypeDogmaAttributeData(
              attributeID: value.attributeID,
              value: value.value
            )
          )
        }
      }
      var returnValues: [(Int64, TypeDogmaAttributeData)] = []
      for await value in taskGroup {
        returnValues.append(value)
      }
      return returnValues
    }
    return result
  }
  
  func makeDogmaTypeAttributeData(
    typeId: Int64,
    models: [TypeDogmaAttributeInfoModel]
  ) async -> [DogmaTypeAttributeData] {
    let models = models
    let result = await withTaskGroup(
      of: [DogmaTypeAttributeData].self,
      returning: [DogmaTypeAttributeData].self
    ) { taskGroup in
      taskGroup.addTask {
        var returnValues: [DogmaTypeAttributeData] = []
        returnValues = models.lazy.map {
          DogmaTypeAttributeData(
            typeID: typeId,
            attributeID: $0.attributeID,
            value: $0.value
          )
        }
//        for value in models {
//          returnValues.append(
//            DogmaTypeAttributeData(
//              typeID: typeId,
//              attributeID: value.attributeID,
//              value: value.value
//            )
//          )
//        }
        return returnValues
      }
      var returnValues: [DogmaTypeAttributeData] = []
      for await value in taskGroup {
        returnValues.append(contentsOf: value)
      }
      return returnValues
    }
    return result
  }

  func getDogmaEffects() async -> [EOS_Swift.DogmaEffectData] {
    let models = await self.fetchModels(DogmaEffectModel.self)

    return models.map { value in
      EOS_Swift.DogmaEffectData(from: value)
    }
  }

  func getDogmaTypeEffects() async -> [EOS_Swift.DogmaTypeEffect] {
    let models = await self.fetchModels(TypeDogmaInfoModel.self).map { value in
      (value.typeId, value)
    }
    let rows = models.flatMap { (typeId, typeData) in

      return typeData.effects.map {
        DogmaTypeEffect(
          typeId: typeId,
          effectID: $0.effectID,
          isDefault: $0.isDefault
        )
      }
    }
    return rows
  }

  func getDebuffCollection() async -> [EOS_Swift.DBuffCollectionsData] {
    return []
  }

  func getSkillReqs() async -> [EOS_Swift.TypeSkillReq] {
    let models = await self.fetchModels(TypeDogmaAttributeInfoModel.self)
//      .map { value in
//      (value.typeId, value)
//    }
    let start = Date()
    
    let typedAttributes: [(Int64, [AttrId: DogmaTypeAttributeData])] = await splitAndMake(data: models)
    print("++ making typedAttributes took \(Date().timeIntervalSince(start))")
    let results = await withTaskGroup(
      of: [TypeSkillReq].self,
      returning: [TypeSkillReq].self
    ) { taskGroup in
      var returnValues: [TypeSkillReq] = []

      for (typeId, attributeData) in typedAttributes {
        
        taskGroup.addTask { [weak self] in
          return await self?.makeSkillReqs(typeId: typeId, for: attributeData) ?? []
        }
        
      }

      for await value in taskGroup {
        
        returnValues.append(contentsOf: value)
      }
      return returnValues
    }
    return results
  }
  
  func splitAndMake3(data: [(Int64, TypeDogmaInfoModel)], splits: Int = 1) async -> [(Int64, DogmaTypeAttributeData)] {
    let keyValueCount = data.count

    let top = Array(data[0..<keyValueCount / 2])
    let bottom = Array(data[keyValueCount / 2..<keyValueCount])
    
    print("** splitAndMake3 splits: \(splits) data.count: \(keyValueCount)")

    guard splits > 0 else {
      var returns: [(Int64, DogmaTypeAttributeData)] = []
      let start = Date()
      let foo = await withTaskGroup(of: [(Int64, DogmaTypeAttributeData)].self, returning: [(Int64, DogmaTypeAttributeData)].self) { taskGroup in
        for (key, something) in data {
          taskGroup.addTask {
            var attributes: [(Int64, DogmaTypeAttributeData)] = []//something.attributes.lazy.compactMap { value2 in
//              guard let attr = AttrId(rawValue: value2.attributeID) else { return nil }
//              return (key, DogmaTypeAttributeData(typeID: key, attributeID: value2.attributeID, value: Double(value2.value)))
//            }
//            return attributes
            for value2 in something.attributes {
              guard let attr = AttrId(rawValue: value2.attributeID) else { continue }
              attributes.append((key, DogmaTypeAttributeData(typeID: key, attributeID: value2.attributeID, value: Double(value2.value))))
            }

            return attributes
          }
        }
        
        var returnValues: [(Int64, DogmaTypeAttributeData)] = []
        for await value in taskGroup {
          returnValues.append(contentsOf: value)
        }

        return returnValues
      }
      print("** typedAttributes took \(Date().timeIntervalSince(start))")
      return foo
      for (key, something) in data {
        var attributes: [(Int64, DogmaTypeAttributeData)] = []
        let start2 = Date()
        for value2 in something.attributes {
          guard let attr = AttrId(rawValue: value2.attributeID) else { continue }
          attributes.append((key, DogmaTypeAttributeData(typeID: key, attributeID: value2.attributeID, value: Double(value2.value))))
        }
        
        print("** typedAttribute for \(key) took \(Date().timeIntervalSince(start))")
        returns.append(contentsOf: attributes)
      }
//      let result = data.flatMap { key, data1 in
//        var attributes: [(Int64, DogmaTypeAttributeData)] = []
//        //let start2 = Date()
//        for value2 in data1.attributes {
//          
//          guard let attr = AttrId(rawValue: value2.attributeID) else { continue }
//          attributes.append((key, DogmaTypeAttributeData(typeID: key, attributeID: value2.attributeID, value: Double(value2.value))))
//        }
////        print("++ typedAttribute for \(key) took \(Date().timeIntervalSince(start2))")
//        return attributes
//      }
      
      return returns
    }
    
    let values = await withTaskGroup(
      of: [(Int64, DogmaTypeAttributeData)].self,
      returning: [(Int64, DogmaTypeAttributeData)].self
    ) { taskGroup in
      var returnValues = [(Int64, DogmaTypeAttributeData)]()

      taskGroup.addTask {
        await self.splitAndMake3(data: top, splits: splits - 1)
      }
      
      taskGroup.addTask {
        await self.splitAndMake3(data: bottom, splits: splits - 1)
      }

      for await result in taskGroup {
        returnValues.append(contentsOf: result)
      }

      return returnValues
    }
    return values
  }
  
  func splitAndMake(data: [TypeDogmaAttributeInfoModel], splits: Int = 6) async -> [(Int64, [AttrId: DogmaTypeAttributeData])] {
    let keyValueCount = data.count

    let top = Array(data[0..<keyValueCount / 2])
    let bottom = Array(data[keyValueCount / 2..<keyValueCount])

    guard splits > 0 else {
      var typedAttributes: [Int64: [AttrId: DogmaTypeAttributeData]] = [:]
      for value in data {
        guard let attr = AttrId(rawValue: value.attributeID) else { continue }
        var attributes = typedAttributes[value.typeID, default: [:]]
        attributes[attr] = DogmaTypeAttributeData(typeID: value.typeID, attributeID: value.attributeID, value: Double(value.value))
        typedAttributes[value.typeID] = attributes
      }
      
      return typedAttributes.map { key, value in
        return (key, value)
      }
    }
    
    let values = await withTaskGroup(
      of: [(Int64, [AttrId: DogmaTypeAttributeData])].self,
      returning: [(Int64, [AttrId: DogmaTypeAttributeData])].self
    ) { taskGroup in
      var returnValues = [(Int64, [AttrId: DogmaTypeAttributeData])]()

      taskGroup.addTask {
        await self.splitAndMake(data: top, splits: splits - 1)
      }
      
      taskGroup.addTask {
        await self.splitAndMake(data: bottom, splits: splits - 1)
      }

      for await result in taskGroup {
        returnValues.append(contentsOf: result)
      }

      return returnValues
    }
    return values
  }

  func makeSkillReqs(typeId: Int64, for dogmaAttributes: [AttrId: DogmaTypeAttributeData]) async
    -> [TypeSkillReq]
  {
    let start = Date()
    let expectedAtrributes: [(AttrId, AttrId)] = [
      (.required_skill_1, .required_skill_1_level),
      (.required_skill_2, .required_skill_2_level),
      (.required_skill_3, .required_skill_3_level),
      (.required_skill_4, .required_skill_4_level),
      (.required_skill_5, .required_skill_5_level),
      (.required_skill_6, .required_skill_6_level),
    ]

    let results = await withTaskGroup(
      of: TypeSkillReq?.self,
      returning: [TypeSkillReq].self
    ) { taskGroup in
      var returnValues: [TypeSkillReq] = []
      
      for (requiredSkill, requiredSkillLevel) in expectedAtrributes {
        // this should be a dict
        taskGroup.addTask {
          let start1 = Date()

          guard
            let attr1 = dogmaAttributes[requiredSkill],
            let attr2 = dogmaAttributes[requiredSkillLevel]
          else { return nil }
          
          return TypeSkillReq(
            typeId: typeId,
            skillTypeId: Int64(attr1.value),
            level: Int64(attr2.value)
          )
        }
      }

      for await value in taskGroup {
        guard let value else { continue }
        returnValues.append(value)
      }
      return returnValues
    }
    //print("++ makeSkillReqs for \(typeId) took \(Date().timeIntervalSince(start))")
    return results
  }
  
  func find(attr: AttrId, in data: [DogmaTypeAttributeData]) async -> DogmaTypeAttributeData? {
    return data.first(where: { $0.attributeID == attr.rawValue })
  }
  

  func getTypeFighterabils() {

  }

  func getVersion() -> String? {
    return nil
  }

}

extension TestDataHandler {
  func fetchTypeModels() async -> [TypeModel] {
    let modelContext = modelContext
    let fetchDescriptor = FetchDescriptor<TypeModel>()
    return (try? modelContext.fetch(fetchDescriptor)) ?? []
  }

  func fetchTypeModel(typeId: Int64) -> TypeModel? {
    let modelContext = modelContext
    let fetchDescriptor = FetchDescriptor(
      predicate: TypeModel.predicate(typeId: typeId)
    )
    return ((try? modelContext.fetch(fetchDescriptor)) ?? []).first
  }

  func fetchModels<T: PersistentModel>(_ model: T.Type) async -> [T] {
    let start = Date()
    let modelContext = modelContext
    let fetchDescriptor = FetchDescriptor<T>()
    let results = (try? modelContext.fetch(fetchDescriptor)) ?? []
    print("++ fetchModels for \(model) took \(Date().timeIntervalSince(start))")
    return results
  }
  
  func fetchBatchedModels<T: PersistentModel>(_ model: T.Type) async -> FetchResultsCollection<T>? {
    let start = Date()
    let modelContext = modelContext
    var fetchDescriptor = FetchDescriptor<T>()
    fetchDescriptor.includePendingChanges = false
    do {
      let foo = try modelContext.fetch(fetchDescriptor, batchSize: 10000)
      print("** batch fetch \(foo.count)")
    } catch let err {
      print("** batch fetch error \(err)")
    }
    let results = (try? modelContext.fetch(fetchDescriptor, batchSize: 10000))
    
    print("** fetchModels for \(model) took \(Date().timeIntervalSince(start))")
    return results
  }
}

extension DogmaAttributeData {
  public init(from model: DogmaAttributeModel) {
    self.init(
      attributeID: model.attributeID,
      categoryID: model.categoryID,
      dataType: model.dataType,
      defaultValue: model.defaultValue,
      description: model.attributeDescription,
      displayNameID: EOS_Swift.ThingName(name: model.displayNameID ?? ""),
      highIsGood: model.highIsGood,
      iconID: model.iconID,
      maxAttributeID: model.maxAttributeID,
      name: model.name,
      published: model.published,
      stackable: model.stackable,
      tooltipDescriptionID: EOS_Swift.ThingName(
        name: model.tooltipDescriptionID ?? ""
      ),
      tooltipTitleID: EOS_Swift.ThingName(name: model.tooltipTitleID ?? ""),
      unitID: model.unitID
    )
  }
}

extension EOS_Swift.DogmaEffectData {
  public init(from model: DogmaEffectModel) {

    self.init(
      descriptionID: model.descriptionID,
      disallowAutoRepeat: model.disallowAutoRepeat,
      displayNameID: model.displayNameID,
      dischargeAttributeID: model.dischargeAttributeID,
      distribution: model.distribution,
      durationAttributeID: model.durationAttributeID,
      effectCategory: model.effectCategory,
      effectID: model.effectID,
      effectName: model.effectName,
      electronicChance: model.electronicChance,
      fittingUsageChanceAttributeID: model.fittingUsageChanceAttributeID,
      falloffAttributeID: model.falloffAttributeID,
      guid: model.guid,
      iconID: model.iconID,
      isAssistance: model.isAssistance,
      isOffensive: model.isOffensive,
      isWarpSafe: model.isWarpSafe,
      modifierInfo: model.modifierInfo.map { value in
        EOS_Swift.ModifierData(
          domain: value.domain,
          groupId: value.groupID,
          modFunc: value.function,
          modifiedAttributeID: value.modifiedAttributeID,
          modifyingAttributeID: value.modifiyingAttributeID,
          operation: value.operation,
          skillTypeID: value.skillTypeID
        )
      },  // [ModifierData]?
      propulsionChance: model.propulsionChance,
      published: model.published,
      rangeAttributeID: model.rangeAttributeID,
      rangeChance: model.rangeChance,
      trackingSpeedAttributeID: model.trackingSpeedAttributeID,
      resistanceAttributeID: model.resistanceAttributeID
    )
  }
}
