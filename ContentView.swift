import SwiftUI

struct ContentView: View {
    @State private var currentNumber: Int = Int.random(in: 2...100)
    @State private var correctAnswers: Int = 0
    @State private var wrongAnswers: Int = 0
    @State private var totalAttempts: Int = 0

    @State private var timeRemaining: Int = 5
    @State private var timer: Timer?

    @State private var feedbackMessage: String = ""
    @State private var feedbackColor: Color = .clear
    @State private var showCorrectIcon: Bool = false
    @State private var showWrongIcon: Bool = false

    @State private var showResultDialog: Bool = false
    @State private var buttonsDisabled: Bool = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.blue.opacity(0.2), .purple.opacity(0.2)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Prime Number Game")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Is this number prime?")
                    .font(.title3)
                    .foregroundColor(.secondary)

                Text("\(currentNumber)")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .frame(width: 220, height: 220)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 25))
                    .shadow(radius: 10)

                Text("Time Remaining: \(timeRemaining)s")
                    .font(.headline)
                    .padding(10)
                    .background(Color.orange.opacity(0.25))
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                HStack(spacing: 18) {
                    Button(action: {
                        checkAnswer(userThinksPrime: true)
                    }) {
                        Text("Prime")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                    }
                    .disabled(buttonsDisabled)

                    Button(action: {
                        checkAnswer(userThinksPrime: false)
                    }) {
                        Text("Not Prime")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                    }
                    .disabled(buttonsDisabled)
                }
                .padding(.horizontal)

                VStack(spacing: 12) {
                    if showCorrectIcon {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 65))
                            .foregroundColor(.green)
                    }

                    if showWrongIcon {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 65))
                            .foregroundColor(.red)
                    }

                    Text(feedbackMessage)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(feedbackColor)
                }
                .frame(height: 100)

                VStack(spacing: 12) {
                    Text("Score Board")
                        .font(.title3)
                        .fontWeight(.bold)

                    Text("Correct Answers: \(correctAnswers)")
                        .font(.headline)
                        .foregroundColor(.green)

                    Text("Wrong Answers: \(wrongAnswers)")
                        .font(.headline)
                        .foregroundColor(.red)

                    Text("Total Attempts: \(totalAttempts)")
                        .font(.headline)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.8))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 30)
        }
        .onAppear {
            startTimer()
        }
        .onDisappear {
            stopTimer()
        }
        .alert("Results After 10 Attempts", isPresented: $showResultDialog) {
            Button("OK") {
                resetRoundIfNeeded()
            }
        } message: {
            Text("Correct Answers: \(correctAnswers)\nWrong Answers: \(wrongAnswers)")
        }
    }

    // Checks whether the displayed number is prime
    func isPrime(_ number: Int) -> Bool {
        if number < 2 {
            return false
        }

        if number == 2 {
            return true
        }

        if number % 2 == 0 {
            return false
        }

        var i = 3
        while i * i <= number {
            if number % i == 0 {
                return false
            }
            i += 2
        }

        return true
    }

    func checkAnswer(userThinksPrime: Bool) {
        buttonsDisabled = true
        let actualPrime = isPrime(currentNumber)

        if userThinksPrime == actualPrime {
            correctAnswers += 1
            feedbackMessage = "Correct!"
            feedbackColor = .green
            showCorrectIcon = true
            showWrongIcon = false
        } else {
            wrongAnswers += 1
            feedbackMessage = "Wrong!"
            feedbackColor = .red
            showCorrectIcon = false
            showWrongIcon = true
        }

        totalAttempts += 1
        handleAttemptCompletion()
    }
    // Records a wrong answer when the user does not respond in time
    func handleTimeOut() {
        buttonsDisabled = true
        wrongAnswers += 1
        totalAttempts += 1
        feedbackMessage = "Time's up!"
        feedbackColor = .red
        showCorrectIcon = false
        showWrongIcon = true

        handleAttemptCompletion()
    }

    func handleAttemptCompletion() {
        stopTimer()

        if totalAttempts % 10 == 0 {
            showResultDialog = true
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                generateNewQuestion()
                startTimer()
            }
        }
    }

    func generateNewQuestion() {
        currentNumber = Int.random(in: 2...100)
        timeRemaining = 5
        feedbackMessage = ""
        feedbackColor = .clear
        showCorrectIcon = false
        showWrongIcon = false
        buttonsDisabled = false
    }

    // Starts a 5-second countdown for each question
    func startTimer() {
        timeRemaining = 5
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 1 {
                timeRemaining -= 1
            } else {
                stopTimer()
                handleTimeOut()
            }
        }
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    func resetRoundIfNeeded() {
        generateNewQuestion()
        startTimer()
    }
}

#Preview {
    ContentView()
}