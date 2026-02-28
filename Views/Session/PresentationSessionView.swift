import SwiftUI

struct PresentationSessionView: View {
    @EnvironmentObject var router: NavigationRouter
    let type: PresentationType
    let title: String?
    let targetDuration: TimeInterval

    @StateObject private var viewModel: SessionViewModel
    @StateObject private var faceService: LiveFaceAnalysisService
    @StateObject private var cameraService = CameraAlignmentService()
    @State private var showingExitAlert = false
    @State private var previousBrightness: CGFloat = UIScreen.main.brightness

    @AppStorage("feedbackMode") private var feedbackModeRaw: String = FeedbackMode.voice.rawValue

    init(type: PresentationType, title: String?, duration: TimeInterval) {
        self.type = type
        self.title = title
        self.targetDuration = duration

        let face = LiveFaceAnalysisService()
        _faceService = StateObject(wrappedValue: face)
        _viewModel = StateObject(wrappedValue: SessionViewModel(duration: duration, faceService: face))
    }

    private var feedbackMode: FeedbackMode {
        FeedbackMode(rawValue: feedbackModeRaw) ?? .voice
    }

    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)

            CameraPreview(session: cameraService.captureSession)
                .edgesIgnoringSafeArea(.all)
                .opacity(0.4)

            VStack {
                HStack {
                    Button(action: {
                        showingExitAlert = true
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.gray.opacity(0.4))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding(.top, 8)
                .padding(.horizontal)

                Spacer()

                if viewModel.state == .running {
                    Spacer()

                    Text(viewModel.timeRemainingFormatted)
                        .font(.custom("HelveticaNeue-UltraLight", size: 80))
                        .foregroundColor(viewModel.timeRemaining <= 10 ? .red : .white)
                        .padding(.bottom, 8)

                    VolumeIndicatorView(volume: viewModel.speechService.normalizedVolume)
                        .padding(.bottom, 12)

                    if feedbackMode == .text {
                        TextSuggestionView(message: viewModel.router.currentTextSuggestion)
                            .padding(.bottom, 12)
                    }

                    Button(action: {
                        endAndSaveSession()
                    }) {
                        Text(viewModel.timeRemaining <= 0 ? "Finish" : "End Session")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 16)
                            .background(Color.red.opacity(0.8))
                            .clipShape(Capsule())
                    }
                    .padding(.bottom, 60)

                } else if viewModel.state == .ready || viewModel.state == .idle {
                    ProgressView("Preparing Session...")
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .foregroundColor(.white)
                        .padding(.bottom, 100)
                }
            }
        }
        .onAppear {
            previousBrightness = UIScreen.main.brightness
            UIScreen.main.brightness = max(previousBrightness, 0.8)
            UIApplication.shared.isIdleTimerDisabled = true

            faceService.attach(to: cameraService.captureSession)
            viewModel.startSession()
            cameraService.start()
        }
        .alert(isPresented: $showingExitAlert) {
            Alert(
                title: Text("Exit Session?"),
                message: Text("Are you sure you want to end this session early? Your progress will not be saved."),
                primaryButton: .destructive(Text("Exit")) {
                    faceService.stop()
                    cameraService.stop()
                    viewModel.exitSessionEarly()
                    router.popToRoot()
                },
                secondaryButton: .cancel()
            )
        }
        .navigationBarHidden(true)
        .onDisappear {
            UIScreen.main.brightness = previousBrightness
            UIApplication.shared.isIdleTimerDisabled = false

            faceService.stop()
            cameraService.stop()
        }
    }

    private func endAndSaveSession() {
        faceService.stop()
        cameraService.stop()
        let metrics = viewModel.endSession()

        let session = Session(
            id: UUID(),
            date: Date(),
            title: title,
            type: type,
            targetDuration: targetDuration,
            actualDuration: viewModel.timeElapsed,
            metrics: metrics
        )

        SessionStorageService.shared.saveSession(session)
        router.navigate(to: .report(session))
    }
}
