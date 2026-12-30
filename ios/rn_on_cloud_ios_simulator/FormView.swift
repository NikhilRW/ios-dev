import SwiftUI

struct ContentView: View {
    @State private var name = "Nikhil";
    @State private var isReminderOn:Bool = false;
    @State private var dailyMinutes:Int = 15; 
    var body: some View {
        Form { 
            Section("Name details"){
               TextField("Enter your name",text:$name) 
            }
            Section("Preferences"){
               Toggle(isOn: $isReminderOn){
               Text(isReminderOn ? "Turn off reminders" : "Turn on reminders")
               } 
               if(isReminderOn){
                Text("Plan a time to practice today")
               }
               Stepper("Daily Minutes \(dailyMinutes)",value:$dailyMinutes,in:5...60,step:1)
            }
            Section("Summary"){
                Text("Your name is \(name)")
                Text("Your reminders turned \(isReminderOn ? "on" : "false")")
                Text("Daily Minutes \(String(dailyMinutes))")
                Button("Reset the settings"){
                    dailyMinutes = 0
                    name = ""
                    isReminderOn = false
                }
            }
        } 

    }
}
