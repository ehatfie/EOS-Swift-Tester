//
//  TestView.swift
//  EOS-Swift Tester
//
//  Created by Erik Hatfield on 9/24/25.
//

import EOS_Swift
import SwiftData
import SwiftUI

struct TestView: View {
  var viewModel: TestViewModel
  var body: some View {
    HStack {
      DBDataView()

      VStack {
        HStack {
          Button("MakeFit") {
            viewModel.doFit()
          }
          Button("Make dps") {
            viewModel.fit?.stats.getDPS()
          }
        }

        if let fit = viewModel.fit {
          Grid {
            GridRow {
              calibration(for: fit)
              slots(for: fit)
            }

            GridRow {
              fittingStats(for: fit)
            }
            
            GridRow {
              resists(for: fit)
            }
            
            GridRow {
              dps(for: fit)
            }
            
            GridRow {
              modules(for: fit)
            }
            
            GridRow {
              tankStats(for: fit)
            }
          }
          //Text("Skills: \(fit.skills.length())")
          //dps(for: fit)

        }
      }
    }
  }
  
  @ViewBuilder
  func tankStats(for fit: Fit) -> some View {
    let armorRepRegister = fit.stats.armorRepRegister
    let shieldRepRegister = fit.stats.shieldRepRegister
    let value = armorRepRegister.getRps(item: fit.ship!, damageProfile: nil, reload: true)
    let value2 = shieldRepRegister.getRps(item: fit.ship!, damageProfile: nil, reload: true)
    
    VStack {
      Text("armor")
      Text("\(value)")
    }
    
    VStack {
      Text("shield")
      Text("\(value2)")
    }
  }
  
  @ViewBuilder
  func slots(for fit: Fit) -> some View {
    let turretSlots = fit.stats.turretSlots
    let launcherSlots = fit.stats.launcherSlots
    
    HStack {
      VStack {
        Text("Turret")
        Text("\(turretSlots.used) / \(turretSlots.total)")
      }
      VStack {
        Text("Launcher")
        Text("\(launcherSlots.used) / \(launcherSlots.total)")
      }
    }
  }
  
  @ViewBuilder
  func calibration(for fit: Fit) -> some View {
    let cal = fit.stats.calibration
    let output = Int(cal.output)
    let used = Int(cal.used)
    VStack {
      Text("Calibration")
      HStack {
        Text("\(used) / \(output)")
      }
    }
  }
  
  @ViewBuilder
  func modules(for fit: Fit) -> some View {
    let modules = fit.modules
    
    if let modules {
      Grid(alignment: .center) {
        GridRow  {
          Text("H")
          Text("M")
          Text("L")
        }

        GridRow {
          Text("\(modules.high.length())")
          Text("\(modules.mid.length())")
          Text("\(modules.low.length())")
        }
        GridRow {
          ForEach(Array(modules.high.iterator().enumerated()), id: \.0) { one, two in
            if let two {
              Text("\(two.typeId)")
              //Text(two.attributes?)
            }
          }
        }
      }
    }

  }

  @ViewBuilder
  func resists(for fit: Fit) -> some View {
    let ehp = fit.stats.getEHP()
    if let resists = fit.stats.resists as? TankingLayers<ResistProfile> {
      Grid(alignment: .leading) {
        GridRow {
          Text("")
          Text("EM")
          Text("THR")
          Text("KIN")
          Text("EXP")
          Text("EHP")
        }
        resistsView(text: "S", resistProfile: resists.shield, ehp: ehp.shield)
        resistsView(text: "A", resistProfile: resists.armor, ehp: ehp.armor)
        resistsView(text: "H", resistProfile: resists.hull, ehp: ehp.hull)
      }
    } else {
      VStack {
        Text("No Resists")
        //Text("\(resists.armor)")
      }
    }
  }

  @ViewBuilder
  func dps(for fit: Fit) -> some View {
    let dps = fit.stats.getDPS()
    HStack {
      VStack {
        Text("EM")
        Text(makeString(dps.em))
      }
      VStack {
        Text("THERM")
        Text(makeString(dps.em))
      }
      VStack {
        Text("KIN")
        Text(makeString(dps.em))
      }
      VStack {
        Text("EXP")
        Text(makeString(dps.em))
      }
    }
  }

  @ViewBuilder
  func fittingStats(for fit: Fit) -> some View {
    let cpu = fit.stats.cpu
    let pg = fit.stats.powerGrid
    let calibration = fit.stats.calibration

    let output = cpu.output
    let used = cpu.used
    //let pg = fit.stats.powerGrid

    Grid(alignment: .leading) {
      GridRow {
        Text("")
        Text("Output")
        Text("Used")
        Text("Available")
      }
      makeRow(title: "CPU", output: output, used: used)
      makeRow(title: "Power Grid", output: pg.output, used: pg.used)
      makeRow(
        title: "Calibration",
        output: calibration.output,
        used: calibration.used
      )
    }

  }

  @ViewBuilder
  func makeRow(
    title: String,
    output: Double,
    used: Double,
    modifier: Double = 1.0
  ) -> some View {
    GridRow {
      Text(title)
      Text(makeString(output, modifier: 1.0))
      Text(makeString(used, modifier: 1.0))
      Text(makeString(output - used, modifier: 1.0))
    }
  }

  @ViewBuilder
  func resistsView(text: String, resistProfile: ResistProfile, ehp: Double)
    -> some View
  {
    //Text()
    GridRow {
      Text(text)
      Text(makeString(resistProfile.em))
      Text(makeString(resistProfile.thermal))
      Text(makeString(resistProfile.kinetic))
      Text(makeString(resistProfile.explosive))
      Text(formatNumber(ehp))

    }
  }
  
  func formatNumber(_ number: Double, decimalPlaces: Int = 1) -> String {
      switch number {
      case ..<1000:
          return "\(Int(number))"
      case 1000..<1000000:
          let value = number / 1000
          if value.truncatingRemainder(dividingBy: 1) == 0 {
              return "\(Int(value))k"
          } else {
              let formatter = NumberFormatter()
              formatter.numberStyle = .decimal
              formatter.maximumFractionDigits = decimalPlaces
              return "\(formatter.string(from: NSNumber(value: value))!)k"
          }
      default:
          let formatter = NumberFormatter()
          formatter.numberStyle = .decimal
          formatter.maximumFractionDigits = decimalPlaces
          return "\(formatter.string(from: NSNumber(value: number / 1000000))!)M"
      }
  }

  func makeString(_ value: Double, modifier: Double = 100) -> String {
    return String(format: "%.2f", Double(value * modifier))
  }

  @ViewBuilder
  func ehp(for fit: Fit) -> some View {
    let ehp = fit.stats.getEHP()

    VStack {
      Text("hull - \(ehp.hull)")
      Text("armor - \(ehp.armor)")
      Text("shield - \(ehp.shield)")
    }
  }
}

#Preview {
  TestView(
    viewModel: TestViewModel(
      dataManager: DataManager(
        modelContainer: try! ModelContainer()
      )
    )
  )
}

extension Double {
  func formattedWithK() -> String {
    switch self {
    case ..<1000:
      return "\(Int(self))"
    case 1000..<1_000_000:
      let value = self / 1000
      if value.truncatingRemainder(dividingBy: 1) == 0 {
        return "\(Int(value))k"
      } else {
        return String(format: "%.1fk", value)
      }
    default:
      return String(format: "%.1fM", self / 1_000_000)
    }
  }
}
