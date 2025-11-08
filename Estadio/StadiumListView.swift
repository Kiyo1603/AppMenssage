import SwiftUI
import MapKit
import RealityKit
import FoundationModels
import _Concurrency
import Combine


import SwiftUI

struct StadiumListView: View {
    let stadiums: [Stadium]
    
    var body: some View {
        ZStack {
            
            Image("fondoEstadios")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            Text("Esta")
                .font(.custom("fifawelcome", size: 130))
            .foregroundColor(.white)
            .offset(x: 50,y: -285)
            
            
            Text("dios")
                .font(.custom("fifawelcome", size: 110))
            .foregroundColor(.white)
            .offset(x: 90,y: -210)
            
            // 🔹 Lista
            List(stadiums) { stadium in
                
                NavigationLink(destination: StadiumDetailView(stadium: stadium)) {
                    HStack(spacing: 12) {
                        //Stadium3DView().frame(width: 50, height: 50).cornerRadius(8)
                        VStack(alignment: .leading, spacing: 10) {
                            Text(stadium.name).font(.custom("fifawelcome", size: 20))
                            .foregroundColor(.black)
                            Text(stadium.city).font(.subheadline).foregroundColor(.black)
                        }
                        
                    }
                    .padding(.vertical, 5)
                    
                }
                .listRowBackground(Color.clear)
                
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .offset(y: 250)
            
        }
        
    }
}


struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        StadiumListView(stadiums: stadiums)
    }
}
