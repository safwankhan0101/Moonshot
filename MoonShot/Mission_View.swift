//
//  Mission_View.swift
//  MoonShot
//
//  Created by Apple Orchard on 05/02/2026.
//

import SwiftUI
import AVFoundation

struct Mission_View: View {

    // 🔊 Speaker
    let speaker = AVSpeechSynthesizer()

    func speak(_ text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.5
        speaker.speak(utterance)
    }
    func speaks(_ text: String) {
        if speaker.isSpeaking {
            speaker.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.5
        speaker.speak(utterance)
    }
    func enableAudio() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Audio session error")
        }
    }

    struct CrewMember {
        let role: String
        let astronaut: Astronaut
    }

    let mission: Mission
    let crew: [CrewMember]

    var body: some View {
        ScrollView {
            VStack {

                // 🟢 Tappable & speaking title
                Text(mission.displayName)
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .padding(.top, 10)
                    .onTapGesture {
                        speak(mission.displayName)
                    }

                // Mission image
                Image(mission.image)
                    .resizable()
                    .scaledToFit()
                    .containerRelativeFrame(.horizontal) { width, axis in
                        width * 0.6
                    }

                VStack {
                    Rectangle()
                        .frame(height: 2)
                        .foregroundStyle(.lightBackground)
                        .padding(.vertical)

                    Text("Mission Highlights")
                        .font(.title.bold())
                        .padding(.bottom, 5)

                    // 🗣️ Speaking description
                    Text(mission.description)
                        .onTapGesture {
                            speak(mission.description)
                        }

                    Rectangle()
                        .frame(height: 2)
                        .foregroundStyle(.lightBackground)
                        .padding(.vertical)

                    HStack {
                        Text("Crew")
                            .font(.title.bold())
                            .padding(.bottom, 5)
                        Spacer()
                    }
                }
                .padding(.horizontal)

                // Crew scroll
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(crew, id: \.role) { crewMember in
                            NavigationLink {
                                Text("Astronauts detail")
                            } label: {
                                HStack {
                                    Image(crewMember.astronaut.id)
                                        .resizable()
                                        .frame(width: 104, height: 72)
                                        .clipShape(.capsule)
                                        .overlay(
                                            Capsule()
                                                .strokeBorder(.white, lineWidth: 1)
                                        )

                                    VStack(alignment: .leading) {
                                        // 🗣️ Speaking astronaut name
                                        Text(crewMember.astronaut.name)
                                            .foregroundStyle(.white)
                                            .font(.headline)
                                            .onTapGesture {
                                                speak(crewMember.astronaut.name)
                                            }

                                        Text(crewMember.role)
                                            .foregroundStyle(.white)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .padding(.bottom)
        }
        .onAppear {
            enableAudio()
        }
        .navigationTitle("")               // keep nav bar clean
        .navigationBarTitleDisplayMode(.inline)
        .background(.darkBackground)
    }

    init(mission: Mission, astronauts: [String: Astronaut]) {
        self.mission = mission

        self.crew = mission.crew.map { member in
            if let astronaut = astronauts[member.name] {
                return CrewMember(role: member.role, astronaut: astronaut)
            } else {
                fatalError("Missing \(member.name)")
            }
        }
    }
}

#Preview {
    let mission: [Mission] = Bundle.main.decode("missions.json")
    let astronauts: [String: Astronaut] = Bundle.main.decode("astronauts.json")

    Mission_View(mission: mission[0], astronauts: astronauts)
        .preferredColorScheme(.dark)
}
