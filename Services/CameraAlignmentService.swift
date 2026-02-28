import Foundation
import AVFoundation
import Vision
import Combine

class CameraAlignmentService: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    @Published var guidance: String = "Looking for face..."
    @Published var isAligned: Bool = false
    
    let captureSession = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private var sequenceHandler = VNSequenceRequestHandler()
    
    private var isRunning = false
    private var isConfiguringSession = false
    private var consecutiveAlignedFrames = 0
    private let requiredAlignedFrames = 5
    
    override init() {
        super.init()
        setupSession()
    }
    
    private func setupSession() {
        isConfiguringSession = true
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .vga640x480
        
        let discoverySession = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera],
            mediaType: .video,
            position: .front
        )
        
        guard let frontCamera = discoverySession.devices.first,
              let input = try? AVCaptureDeviceInput(device: frontCamera) else {
            print("Failed to find front camera or create input")
            captureSession.commitConfiguration()
            isConfiguringSession = false
            return
        }
        
        if captureSession.canAddInput(input) {
            captureSession.addInput(input)
        } else {
            print("Cannot add camera input to session")
        }
        
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoQueue"))
        if captureSession.canAddOutput(videoOutput) {
            captureSession.addOutput(videoOutput)
        } else {
            print("Cannot add video output to session")
        }
        
        if let connection = videoOutput.connection(with: .video) {
            if connection.isVideoMirroringSupported {
                connection.isVideoMirrored = true
            }
            if connection.isVideoOrientationSupported {
                connection.videoOrientation = .portrait
            }
        }
        
        captureSession.commitConfiguration()
        isConfiguringSession = false
    }
    
    func start() {
        guard !isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.captureSession.startRunning()
            self?.isRunning = true
            DispatchQueue.main.async {
                self?.isAligned = false
                self?.guidance = "Looking for face..."
                self?.consecutiveAlignedFrames = 0
            }
        }
    }
    
    func stop() {
        guard isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            if !self.isConfiguringSession && self.captureSession.isRunning {
                self.captureSession.stopRunning()
            }
            self.isRunning = false
        }
    }
    
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        let request = VNDetectFaceRectanglesRequest { [weak self] request, error in
            self?.handleFaceDetection(request: request, error: error)
        }
        
        try? sequenceHandler.perform([request], on: pixelBuffer, orientation: .up)
    }
    
    private func handleFaceDetection(request: VNRequest, error: Error?) {
        guard let results = request.results as? [VNFaceObservation], let face = results.first else {
            updateGuidance("No face detected")
            return
        }
        
        // Face bounding box is normalized (0.0 to 1.0). Origin is bottom-left.
        let box = face.boundingBox
        
        let faceArea = box.width * box.height
        let centerX = box.origin.x + (box.width / 2.0)
        let centerY = box.origin.y + (box.height / 2.0)
        
        var message = "Aligning..."
        var aligned = false
        
        if centerX < 0.35 {
            message = "Move right"
        } else if centerX > 0.65 {
            message = "Move left"
        } else if faceArea > 0.35 {
            message = "Step slightly back"
        } else if faceArea < 0.05 {
            message = "Step closer"
        } else {
            message = "You're good to begin"
            aligned = true
        }
        
        DispatchQueue.main.async {
            self.guidance = message
            
            if aligned {
                self.consecutiveAlignedFrames += 1
                if self.consecutiveAlignedFrames >= self.requiredAlignedFrames {
                    self.isAligned = true
                }
            } else {
                self.consecutiveAlignedFrames = 0
            }
        }
    }
    
    private func updateGuidance(_ text: String) {
        DispatchQueue.main.async {
            self.guidance = text
            self.consecutiveAlignedFrames = 0
        }
    }
}
