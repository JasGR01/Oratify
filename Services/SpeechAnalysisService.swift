import Foundation
import AVFoundation
import Speech

class SpeechAnalysisService: NSObject, ObservableObject, @unchecked Sendable {
    @Published var currentWPM: Double = 0
    @Published var fillerCount: Int = 0
    @Published var isSpeaking: Bool = false
    @Published var averageVolume: Double = -50.0

    @Published var clarityScore: Double = 100.0
    @Published var voiceStability: Double = 0.0
    @Published var normalizedVolume: Double = 0.0

    @Published var recentWPMs: [Double] = []
    @Published var recentVolumes: [Double] = []

    var pauseCount: Int = 0
    var totalWordsSpoken: Int = 0
    private var sessionStartTime: Date?

    private let audioEngine = AVAudioEngine()
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?

    private let fillerWords: Set<String> = ["um", "uh", "like", "you know", "basically", "literally"]
    private var lastSpeechTime = Date()
    private let silenceThreshold: TimeInterval = 1.5

    private var sliceTimer: Timer?
    private var sliceWordCount: Int = 0

    override init() {
        super.init()
        speechRecognizer?.supportsOnDeviceRecognition = true
    }

    func startConfiguration(onReady: @escaping @Sendable () -> Void) {
        SFSpeechRecognizer.requestAuthorization { status in
            guard status == .authorized else { return }
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                if granted {
                    DispatchQueue.main.async {
                        self.startRecording(onReady: onReady)
                    }
                }
            }
        }
    }

    private func startRecording(onReady: @escaping @Sendable () -> Void) {
        totalWordsSpoken = 0
        fillerCount = 0
        pauseCount = 0
        sliceWordCount = 0
        clarityScore = 100.0
        voiceStability = 0.0
        recentWPMs.removeAll()
        recentVolumes.removeAll()
        sessionStartTime = Date()
        lastSpeechTime = Date()

        DispatchQueue.main.async {
            self.sliceTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
                guard let self = self else { return }
                let sliceWPM = Double(self.sliceWordCount) * 120.0
                self.recentWPMs.append(sliceWPM)
                if self.recentWPMs.count > 4 {
                    self.recentWPMs.removeFirst()
                }
                self.sliceWordCount = 0
            }
        }

        do {
            let audioSession = AVAudioSession.sharedInstance()
          
            try audioSession.setCategory(
                .playAndRecord,
                mode: .measurement,
                options: [.defaultToSpeaker, .allowBluetooth]
            )
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

            recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
            guard let recognitionRequest = recognitionRequest else { return }
            recognitionRequest.requiresOnDeviceRecognition = true

            let inputNode = audioEngine.inputNode
            let recordingFormat = inputNode.outputFormat(forBus: 0)

            inputNode.removeTap(onBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
                self?.recognitionRequest?.append(buffer)
                self?.analyzeVolume(buffer: buffer)
            }

            audioEngine.prepare()
            try audioEngine.start()

            startSpeechRecognition(request: recognitionRequest)

            DispatchQueue.main.async {
                onReady()
            }

        } catch {
            print("Audio engine failed to start: \(error.localizedDescription)")
        }
    }

    private func startSpeechRecognition(request: SFSpeechAudioBufferRecognitionRequest) {
        recognitionTask = speechRecognizer?.recognitionTask(with: request) { [weak self] result, error in
            guard let self = self else { return }
            if let result = result {
                self.processSpeechResult(result)
            }
            if error != nil {
                self.stop()
            }
        }
    }

    private func processSpeechResult(_ result: SFSpeechRecognitionResult) {
        let text = result.bestTranscription.formattedString.lowercased()
        let words = text.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }

        DispatchQueue.main.async {
            let newWordsCount = words.count - self.totalWordsSpoken
            if newWordsCount > 0 {
                self.sliceWordCount += newWordsCount
            }
            self.totalWordsSpoken = words.count

            if let start = self.sessionStartTime {
                let elapsedMinutes = max(Date().timeIntervalSince(start) / 60.0, 0.01)
                self.currentWPM = Double(self.totalWordsSpoken) / elapsedMinutes
            }

            let currentFillers = words.filter { self.fillerWords.contains($0) }.count
            if currentFillers > self.fillerCount {
                self.fillerCount = currentFillers
            }

            let now = Date()
            if now.timeIntervalSince(self.lastSpeechTime) > self.silenceThreshold {
                self.pauseCount += 1
            }
            self.lastSpeechTime = now
            self.isSpeaking = true

            let penalty = Double(self.fillerCount * 2 + self.pauseCount * 5)
            self.clarityScore = max(0, 100.0 - penalty)
        }
    }

    private func analyzeVolume(buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData?[0] else { return }
        let channelDataArray = stride(from: 0, to: Int(buffer.frameLength), by: buffer.stride).map { channelData[$0] }

        let ms = channelDataArray.map { $0 * $0 }.reduce(0, +) / Float(buffer.frameLength)
        let rms = sqrt(ms)
        let db = 20 * log10(rms)
        let limitedDb = max(Double(db), -160.0)

        let dbFloor: Double = -60.0
        let dbCeiling: Double = -10.0
        let rawNormalized = (limitedDb - dbFloor) / (dbCeiling - dbFloor)
        let clamped = max(0.0, min(1.0, rawNormalized))

        DispatchQueue.main.async {
            self.averageVolume = (self.averageVolume + limitedDb) / 2.0

           
            self.normalizedVolume = self.normalizedVolume * 0.8 + clamped * 0.2

            self.recentVolumes.append(limitedDb)
            if self.recentVolumes.count > 10 {
                self.recentVolumes.removeFirst()
            }

            if self.recentVolumes.count > 1 {
                let mean = self.recentVolumes.reduce(0, +) / Double(self.recentVolumes.count)
                let variance = self.recentVolumes.map { pow($0 - mean, 2) }.reduce(0.0, +) / Double(self.recentVolumes.count)
                self.voiceStability = variance
            }

            if limitedDb < -45 {
                self.isSpeaking = false
            }
        }
    }

    func stop() {
        if let timer = sliceTimer {
            timer.invalidate()
            sliceTimer = nil
        }

        if audioEngine.isRunning {
            audioEngine.stop()
        }

        let inputNode = audioEngine.inputNode
        inputNode.removeTap(onBus: 0)

        if let request = recognitionRequest {
            request.endAudio()
            recognitionRequest = nil
        }

        if let task = recognitionTask {
            task.cancel()
            recognitionTask = nil
        }

        do {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            print("Failed to deactivate audio session safely: \(error.localizedDescription)")
        }
    }
}
