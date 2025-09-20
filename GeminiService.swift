//
//  GeminiService.swift
//  pushup guide test
//
//  Created by Thinakaran Senthilkumar on 2025-09-19.
//

import Foundation
import AVFoundation

class GeminiService: NSObject, AVAudioPlayerDelegate {
    private var audioPlayer: AVAudioPlayer?

    func getFeedback(for keypoints: [String: Any]) {
        // The Gemini API key will be managed by the Canvas environment.
        let apiKey = ""
        let apiUrl = "[https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-preview-tts:generateContent?key=](https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-preview-tts:generateContent?key=)\(apiKey)"

        let textPrompt = "Provide a short and encouraging voice message for a user who just completed a push-up."

        let payload: [String: Any] = [
            "contents": [
                ["parts": [["text": textPrompt]]]
            ],
            "generationConfig": [
                "responseModalities": ["AUDIO"],
                "speechConfig": [
                    "voiceConfig": [
                        "prebuiltVoiceConfig": [
                            "voiceName": "Kore"
                        ]
                    ]
                ]
            ],
            "model": "gemini-2.5-flash-preview-tts"
        ]

        guard let jsonData = try? JSONSerialization.data(withJSONObject: payload) else { return }

        var request = URLRequest(url: URL(string: apiUrl)!)
        request.httpMethod = "POST"
        request.httpBody = jsonData
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data, error == nil else {
                print("API call failed: \(error?.localizedDescription ?? "unknown error")")
                return
            }

            do {
                if let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let candidates = jsonResponse["candidates"] as? [[String: Any]],
                   let firstCandidate = candidates.first,
                   let content = firstCandidate["content"] as? [String: Any],
                   let parts = content["parts"] as? [[String: Any]],
                   let firstPart = parts.first,
                   let inlineData = firstPart["inlineData"] as? [String: Any],
                   let base64Audio = inlineData["data"] as? String {

                    // Decode base64 and play audio
                    if let audioData = Data(base64Encoded: base64Audio) {
                        self.playAudio(data: audioData)
                    }
                }
            } catch {
                print("Failed to parse JSON: \(error.localizedDescription)")
            }
        }.resume()
    }

    // This is a placeholder function. Playing raw PCM data requires
    // creating a WAV header.
    private func playAudio(data: Data) {
        // Helper function to convert raw PCM data to a WAV container
        func pcmToWav(pcmData: Data, sampleRate: Int, channels: Int, bitDepth: Int) -> Data? {
            let pcmLength = pcmData.count
            let wavHeaderLength = 44
            var wavData = Data(count: wavHeaderLength)

            // Write WAV header
            // RIFF
            wavData.replaceSubrange(0..<4, with: "RIFF".data(using: .ascii)!)
            // File Size
            var fileSize = UInt32(pcmLength + wavHeaderLength - 8)
            wavData.replaceSubrange(4..<8, with: withUnsafeBytes(of: &fileSize) { Data($0) })
            // WAVE
            wavData.replaceSubrange(8..<12, with: "WAVE".data(using: .ascii)!)
            // fmt
            wavData.replaceSubrange(12..<16, with: "fmt ".data(using: .ascii)!)
            // Subchunk1Size
            var subchunk1Size: UInt32 = 16
            wavData.replaceSubrange(16..<20, with: withUnsafeBytes(of: &subchunk1Size) { Data($0) })
            // AudioFormat
            var audioFormat: UInt16 = 1
            wavData.replaceSubrange(20..<22, with: withUnsafeBytes(of: &audioFormat) { Data($0) })
            // NumChannels
            var numChannels = UInt16(channels)
            wavData.replaceSubrange(22..<24, with: withUnsafeBytes(of: &numChannels) { Data($0) })
            // SampleRate
            var byteRate = UInt32(sampleRate)
            wavData.replaceSubrange(24..<28, with: withUnsafeBytes(of: &byteRate) { Data($0) })
            // ByteRate
            var blockAlign = UInt16(channels * bitDepth / 8)
            var byteRateFull = UInt32(sampleRate * Int(blockAlign))
            wavData.replaceSubrange(28..<32, with: withUnsafeBytes(of: &byteRateFull) { Data($0) })
            // BlockAlign
            wavData.replaceSubrange(32..<34, with: withUnsafeBytes(of: &blockAlign) { Data($0) })
            // BitsPerSample
            var bitsPerSample = UInt16(bitDepth)
            wavData.replaceSubrange(34..<36, with: withUnsafeBytes(of: &bitsPerSample) { Data($0) })
            // data
            wavData.replaceSubrange(36..<40, with: "data".data(using: .ascii)!)
            // Subchunk2Size
            var subchunk2Size = UInt32(pcmLength)
            wavData.replaceSubrange(40..<44, with: withUnsafeBytes(of: &subchunk2Size) { Data($0) })

            // Append PCM data
            wavData.append(pcmData)

            return wavData
        }

        guard let wavData = pcmToWav(pcmData: data, sampleRate: 24000, channels: 1, bitDepth: 16) else { return }

        do {
            self.audioPlayer = try AVAudioPlayer(data: wavData)
            self.audioPlayer?.delegate = self
            self.audioPlayer?.play()
        } catch {
            print("Failed to play audio: \(error.localizedDescription)")
        }
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        // Clean up audio player
        self.audioPlayer = nil
    }
}
