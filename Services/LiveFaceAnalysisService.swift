import Foundation
import AVFoundation
import Vision

class LiveFaceAnalysisService: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {

    @Published var eyeContactConfidence: Double = 1.0
    @Published var headCentered: Bool = true
    @Published var bodyMovementLevel: Double = 0.0

    private let videoOutput = AVCaptureVideoDataOutput()
    private let analysisQueue = DispatchQueue(label: "oratify.faceanalysis", qos: .userInitiated)
    private var sequenceHandler = VNSequenceRequestHandler()
    private weak var captureSession: AVCaptureSession?
    private var isConfiguringSession = false

    private var frameCount = 0
    private let frameSkip = 4

    private var eyeHistory: [Double] = []
    private var headHistory: [Bool] = []
    private var faceCenterHistory: [CGPoint] = []

    func attach(to session: AVCaptureSession) {
        captureSession = session
        videoOutput.setSampleBufferDelegate(self, queue: analysisQueue)
        videoOutput.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        videoOutput.alwaysDiscardsLateVideoFrames = true

        isConfiguringSession = true
        session.beginConfiguration()
        if session.canAddOutput(videoOutput) {
            session.addOutput(videoOutput)
        }
        session.commitConfiguration()
        isConfiguringSession = false
    }

    func stop() {
        if let session = captureSession {
            if !isConfiguringSession {
                isConfiguringSession = true
                session.beginConfiguration()
                session.removeOutput(videoOutput)
                session.commitConfiguration()
                isConfiguringSession = false
            }
        }
        captureSession = nil
        eyeHistory.removeAll()
        headHistory.removeAll()
        faceCenterHistory.removeAll()
    }


    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        frameCount += 1
        guard frameCount % frameSkip == 0 else { return }
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        analyzeFace(pixelBuffer: pixelBuffer)
    }


    private func analyzeFace(pixelBuffer: CVPixelBuffer) {
        let request = VNDetectFaceLandmarksRequest { [weak self] req, _ in
            guard let self = self else { return }

            guard let results = req.results as? [VNFaceObservation], let face = results.first else {
                DispatchQueue.main.async {
                    self.publishResults(eyeConf: 0.2, headOk: false, movement: self.computeMovement(faceCenter: nil))
                }
                return
            }

            let box = face.boundingBox
            let centerX = box.origin.x + box.width / 2.0
            let centerY = box.origin.y + box.height / 2.0
            let centered = centerX >= 0.35 && centerX <= 0.65

            let eyeConf: Double
            if let yaw = face.yaw?.doubleValue {
                let absYaw = abs(yaw)
                eyeConf = absYaw < 0.3 ? 1.0 : max(0.0, 1.0 - (absYaw - 0.3) / 0.4)
            } else {
                eyeConf = abs(centerX - 0.5) < 0.18 ? 0.8 : 0.35
            }

            let faceCenter = CGPoint(x: centerX, y: centerY)
            let movement = self.computeMovement(faceCenter: faceCenter)

            DispatchQueue.main.async {
                self.publishResults(eyeConf: eyeConf, headOk: centered, movement: movement)
            }
        }

        try? sequenceHandler.perform([request], on: pixelBuffer, orientation: .up)
    }


    private func computeMovement(faceCenter: CGPoint?) -> Double {
        if let center = faceCenter {
            faceCenterHistory.append(center)
            if faceCenterHistory.count > 6 { faceCenterHistory.removeFirst() }
        }

        guard faceCenterHistory.count >= 3 else { return 0.0 }

        let xs = faceCenterHistory.map { Double($0.x) }
        let ys = faceCenterHistory.map { Double($0.y) }
        let n = Double(xs.count)

        let meanX = xs.reduce(0, +) / n
        let meanY = ys.reduce(0, +) / n
        let varX = xs.map { pow($0 - meanX, 2) }.reduce(0, +) / n
        let varY = ys.map { pow($0 - meanY, 2) }.reduce(0, +) / n

        return min(1.0, sqrt(varX + varY) / 0.05)
    }


    private func publishResults(eyeConf: Double, headOk: Bool, movement: Double) {
        eyeHistory.append(eyeConf)
        if eyeHistory.count > 3 { eyeHistory.removeFirst() }
        headHistory.append(headOk)
        if headHistory.count > 3 { headHistory.removeFirst() }

        let avgEye = eyeHistory.reduce(0, +) / max(1, Double(eyeHistory.count))
        let headMajority = headHistory.filter { $0 }.count >= (headHistory.count + 1) / 2

        eyeContactConfidence = avgEye
        headCentered = headMajority
        bodyMovementLevel = movement
    }
}
