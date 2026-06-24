import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    autoPlay: Boolean,
    word: String,
    audioUrl: String
  }

  connect() {
    if (this.autoPlayValue) {
      this.playAudio({ reportError: false })
    }
  }

  speak() {
    this.playAudio({ reportError: true })
  }

  playAudio({ reportError }) {
    if (this.hasAudioUrlValue && this.audioUrlValue.length > 0) {
      const audio = new Audio(this.audioUrlValue)
      audio.play().catch((error) => {
        if (reportError) {
          console.error("Playback error:", error)
        }
      })
      return
    }

    const utterance = new SpeechSynthesisUtterance(this.wordValue)
    window.speechSynthesis.speak(utterance)
  }
}
