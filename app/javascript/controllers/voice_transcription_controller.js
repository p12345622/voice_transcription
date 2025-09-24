import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["startBtn", "stopBtn", "status", "liveTranscription", "results", "finalTranscription", "summary"]
  static values = { url: String }

  connect() {
    this.recognition = null
    this.isRecording = false
    this.transcript = ""
    this.setupSpeechRecognition()
  }

  setupSpeechRecognition() {
    if (!('webkitSpeechRecognition' in window) && !('SpeechRecognition' in window)) {
      this.showError("Speech recognition not supported in this browser")
      return
    }

    const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition
    this.recognition = new SpeechRecognition()
    
    this.recognition.continuous = true
    this.recognition.interimResults = true
    this.recognition.lang = 'en-US'

    this.recognition.onstart = () => {
      this.isRecording = true
      this.updateUI()
      this.showStatus("Listening...", "processing")
      this.liveTranscriptionTarget.classList.add("recording")
    }

    this.recognition.onresult = (event) => {
      let interimTranscript = ""
      let finalTranscript = ""

      for (let i = event.resultIndex; i < event.results.length; i++) {
        const transcript = event.results[i][0].transcript
        if (event.results[i].isFinal) {
          finalTranscript += transcript + " "
        } else {
          interimTranscript += transcript
        }
      }

      this.transcript = finalTranscript
      this.updateLiveTranscription(finalTranscript + interimTranscript)
    }

    this.recognition.onerror = (event) => {
      this.showError(`Speech recognition error: ${event.error}`)
      this.stopRecording()
    }

    this.recognition.onend = () => {
      if (this.isRecording) {
        this.processTranscription()
      }
    }
  }

  startRecording() {
    if (!this.recognition) {
      this.showError("Speech recognition not available")
      return
    }

    this.transcript = ""
    this.liveTranscriptionTarget.innerHTML = ""
    this.resultsTarget.style.display = "none"
    
    this.recognition.start()
  }

  stopRecording() {
    if (this.recognition && this.isRecording) {
      this.isRecording = false
      this.recognition.stop()
      this.updateUI()
      this.showStatus("Processing...", "processing")
      this.liveTranscriptionTarget.classList.remove("recording")
    }
  }

  processTranscription() {
    if (!this.transcript.trim()) {
      this.showError("No speech detected. Please try again.")
      return
    }

    const formData = new FormData()
    formData.append('transcription[content]', this.transcript)

    fetch(this.urlValue, {
      method: 'POST',
      body: formData,
      headers: {
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').getAttribute('content')
      }
    })
    .then(response => response.json())
    .then(data => {
      if (data.status === 'success') {
        this.showResults(data.id)
      } else {
        this.showError(data.errors.join(', '))
      }
    })
    .catch(error => {
      this.showError('Failed to process transcription')
      console.error('Error:', error)
    })
  }

  showResults(transcriptionId) {
    this.finalTranscriptionTarget.textContent = this.transcript
    this.resultsTarget.style.display = "block"
    this.showStatus("Completed", "completed")
    
    // Subscribe to updates for summary
    this.subscribeToSummary(transcriptionId)
    
    // Poll for summary
    this.pollForSummary(transcriptionId)
  }

  subscribeToSummary(transcriptionId) {
    // ActionCable subscription would go here
    // For now, we'll use polling
  }

  pollForSummary(transcriptionId) {
    const checkSummary = () => {
      fetch(`/summary/${transcriptionId}`)
        .then(response => response.json())
        .then(data => {
          if (data.summary) {
            this.summaryTarget.innerHTML = data.summary
          } else if (data.status === 'failed') {
            this.summaryTarget.innerHTML = '<em>Failed to generate summary</em>'
          } else {
            // Keep polling
            setTimeout(checkSummary, 2000)
          }
        })
        .catch(error => {
          console.error('Error polling for summary:', error)
          this.summaryTarget.innerHTML = '<em>Error loading summary</em>'
        })
    }

    checkSummary()
  }

  copyTranscription() {
    navigator.clipboard.writeText(this.transcript).then(() => {
      // Show temporary success message
      const originalText = event.target.innerHTML
      event.target.innerHTML = '<i class="fas fa-check"></i> Copied!'
      setTimeout(() => {
        event.target.innerHTML = originalText
      }, 2000)
    })
  }

  updateUI() {
    if (this.isRecording) {
      this.startBtnTarget.style.display = "none"
      this.stopBtnTarget.style.display = "inline-block"
    } else {
      this.startBtnTarget.style.display = "inline-block"
      this.stopBtnTarget.style.display = "none"
    }
  }

  updateLiveTranscription(text) {
    this.liveTranscriptionTarget.innerHTML = text || '<em>Listening...</em>'
  }

  showStatus(message, type) {
    this.statusTarget.textContent = message
    this.statusTarget.className = `status ${type}`
    this.statusTarget.style.display = "inline-block"
  }

  showError(message) {
    this.showStatus(message, "failed")
    this.isRecording = false
    this.updateUI()
    this.liveTranscriptionTarget.classList.remove("recording")
  }
}
