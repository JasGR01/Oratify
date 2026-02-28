import SwiftUI
import AVFoundation

struct CameraAlignmentView: View {
    @EnvironmentObject var router: NavigationRouter
    let type: PresentationType
    let title: String?
    let duration: TimeInterval
    
    @StateObject private var alignmentService = CameraAlignmentService()
    @State private var permissionsGranted = false
    @State private var permissionStatusText = "Requesting permissions..."
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            if permissionsGranted {
                CameraPreview(session: alignmentService.captureSession)
                    .edgesIgnoringSafeArea(.all)
                
                VStack {
                    HStack {
                        Button(action: {
                            alignmentService.stop()
                            router.pop()
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.black.opacity(0.5))
                                .clipShape(Circle())
                        }
                        Spacer()
                    }
                    .padding(.top, 40)
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    Text(alignmentService.guidance)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(alignmentService.guidance == "You're good to begin" ? .green : .white)
                        .padding()
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(12)
                        .padding(.bottom, 50)
                }
            } else {
                VStack(spacing: 20) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    Text(permissionStatusText)
                        .foregroundColor(.white)
                    
                    Button("Go Back") {
                        router.pop()
                    }
                    .padding()
                    .background(Color.gray.opacity(0.5))
                    .cornerRadius(8)
                    .foregroundColor(.white)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            requestPermissions()
        }
        .onChange(of: alignmentService.isAligned) { aligned in
            if aligned {
                alignmentService.stop()
                router.navigate(to: .session(type, title, duration))
            }
        }
        .onDisappear {
            alignmentService.stop()
        }
    }
    
    private func requestPermissions() {
        AVCaptureDevice.requestAccess(for: .video) { videoGranted in
            if videoGranted {
                AVAudioSession.sharedInstance().requestRecordPermission { audioGranted in
                    DispatchQueue.main.async {
                        if audioGranted {
                            self.permissionsGranted = true
                            self.alignmentService.start()
                        } else {
                            self.permissionStatusText = "Microphone access is required."
                        }
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.permissionStatusText = "Camera access is required."
                }
            }
        }
    }
}

struct CameraPreview: UIViewRepresentable {
    class VideoPreviewView: UIView {
        override class var layerClass: AnyClass {
            AVCaptureVideoPreviewLayer.self
        }
        var videoPreviewLayer: AVCaptureVideoPreviewLayer {
            return layer as! AVCaptureVideoPreviewLayer
        }
    }
    
    let session: AVCaptureSession
    
    func makeUIView(context: Context) -> VideoPreviewView {
        let view = VideoPreviewView()
        view.videoPreviewLayer.session = session
        view.videoPreviewLayer.videoGravity = .resizeAspectFill
        view.backgroundColor = .black
        return view
    }
    
    func updateUIView(_ uiView: VideoPreviewView, context: Context) {}
}
