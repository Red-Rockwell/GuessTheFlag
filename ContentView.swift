//
//  ContentView.swift
//  GuessTheFlag
//
//  Created by John Bradshaw on 14/01/2025.
//

import SwiftUI

struct FlagImage: View {
    var imageName: String
    
    var body: some View {
        Image(imageName)
            .clipShape(Capsule())
            .shadow(radius: 5)
    }
}

struct  TitleStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.largeTitle)
            .foregroundColor(.blue)
    }
}

extension View {
    func titleStyle() -> some View {
        self.modifier(TitleStyle())
    }
}

struct ContentView: View {
    @State private var userScore: Int = 0
    @State private var questionCount = 0
    @State private var showingScore = false
    @State private var showingFinalScore = false
    @State private var scoreTitle = ""
    @State private var countries = ["Estonia", "France", "Germany", "Ireland", "Italy", "Nigeria", "Poland", "Spain", "UK", "Ukraine", "US"].shuffled()
    @State private var correctAnswer = Int.random(in: 0...2)
    @State private var alertMessage = ""
    
    @State private var animationAmounts = [0.0, 0.0, 0.0]
    @State private var selectedFlag: Int? = nil
    
    let labels = [
        "Estonia": "Flag with three horizontal stripes. Top stripe blue, middle stripe black, bottom stripe white.",
            "France": "Flag with three vertical stripes. Left stripe blue, middle stripe white, right stripe red.",
            "Germany": "Flag with three horizontal stripes. Top stripe black, middle stripe red, bottom stripe gold.",
            "Ireland": "Flag with three vertical stripes. Left stripe green, middle stripe white, right stripe orange.",
            "Italy": "Flag with three vertical stripes. Left stripe green, middle stripe white, right stripe red.",
            "Nigeria": "Flag with three vertical stripes. Left stripe green, middle stripe white, right stripe green.",
            "Poland": "Flag with two horizontal stripes. Top stripe white, bottom stripe red.",
            "Spain": "Flag with three horizontal stripes. Top thin stripe red, middle thick stripe gold with a crest on the left, bottom thin stripe red.",
            "UK": "Flag with overlapping red and white crosses, both straight and diagonally, on a blue background.",
            "Ukraine": "Flag with two horizontal stripes. Top stripe blue, bottom stripe yellow.",
            "US": "Flag with many red and white stripes, with white stars on a blue background in the top-left corner."
        ]
        
    var body: some View {
        ZStack {
            RadialGradient(stops: [
                .init(color: Color(red: 0.1, green: 0.2, blue: 0.45), location: 0.3),
                .init(color: Color(red: 0.76, green: 0.15, blue: 0.26), location: 0.3),
            ], center: .top, startRadius: 200, endRadius: 400)
            .ignoresSafeArea()
            
            VStack {
                Spacer()
                Text("Guess the Flag")
                    .titleStyle()
                Spacer()
                Spacer()
                Text("Score: \(userScore)")
                    .titleStyle()
                Spacer()
                VStack(spacing: 15) {
                    VStack {
                        Text("Tap the flag of")
                            .font(.subheadline.weight(.heavy))
                            .foregroundStyle(.secondary)
                        Text(countries[correctAnswer])
                            .titleStyle()
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                            .background(.regularMaterial)
                            .clipShape(.rect(cornerRadius: 20))
                    }
                }
                ForEach(0..<3) { number in
                    Button {
                        withAnimation(.spring(duration: 1.5, bounce: 0.7)) {
                            animationAmounts[number] += 360
                            selectedFlag = number
                    }
                        flagTapped(number)
                    } label: {
                        FlagImage(imageName: countries[number])
                        .rotation3DEffect(.degrees(animationAmounts[number]), axis: (x: 0, y: 1, z: 0))
                        .opacity(selectedFlag == nil || selectedFlag == number ? 1 : 0.25)
                        .scaleEffect(selectedFlag == nil || selectedFlag == number ? 1 : 0.8)
                        .accessibilityLabel(labels[countries[number], default: "Unknown flag"])
                    }
                }
                .padding()
                
                
            }
            .alert(scoreTitle, isPresented: $showingScore) {
                Button("Continue", action: askQuestion)
            } message: {
                Text(alertMessage)
            }
            .alert("Game Over", isPresented: $showingFinalScore) {
                Button("Restart", action: resetGame)
            } message: {
                    Text("Your final score is \(userScore) out of 8")
            }
        }
    }
    
    func flagTapped(_ number: Int) {
        if number == correctAnswer {
            scoreTitle = "Correct"
            userScore += 1
            alertMessage = "Yourt score is \(userScore)"
        } else {
            scoreTitle = "Wrong"
            alertMessage = "Wrong! That's the flag of \(countries[number]). Your score is \(userScore)"
        }
        questionCount += 1
        
        if questionCount == 8 {
            showingFinalScore = true
        } else {
            showingScore = true
        }
    }
    
    func askQuestion() {
        countries.shuffle()
        correctAnswer = Int.random(in: 0...2)
        animationAmounts = [0.0, 0.0, 0.0,]
        selectedFlag = nil
    }
    
    func resetGame() {
        userScore = 0
        questionCount = 0
        countries.shuffle()
        correctAnswer = Int.random(in: 0...2)
    }
}

#Preview {
    ContentView()
}
