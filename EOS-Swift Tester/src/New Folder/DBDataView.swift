//
//  DBDataView.swift
//  EOS-Swift Tester
//
//  Created by Erik Hatfield on 10/6/25.
//

import SwiftData
import SwiftUI

struct DBDataView: View {
  @Query private var typeModels: [TypeModel]
  @Query private var groupModels: [GroupModel]
  @Query private var dogmaEffectModels: [DogmaEffectModel]
  @Query private var dogmaAttributeModels: [DogmaAttributeModel]
  @Query private var typeDogmaInfoModels: [TypeDogmaInfoModel]
  
  var body: some View {
    VStack(alignment: .leading) {
      Text("TypeModels: \(typeModels.count)")
      Text("GroupModels: \(groupModels.count)")
      Text("DogmaEffectModels: \(dogmaEffectModels.count)")
      Text("DogmaAttributeModels: \(dogmaAttributeModels.count)")
      Text("TypeDogmaInfoModels: \(typeDogmaInfoModels.count)")
      
//      List(dogmaEffectModels) { value in
//        VStack {
//          HStack {
//            Text("\(value.effectID)")
//            Text(value.effectName)
//            
//          }
//        }
//      }
    }
  }
}

#Preview {
  DBDataView()
}
