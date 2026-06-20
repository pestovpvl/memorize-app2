import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    autoPlay: Boolean,
    word: String,
    audioUrl: String
  }

  connect() {
    if (this.autoPlayValue) {
      this.speak()
    }
  }

  speak() {
    if (this.hasAudioUrlValue && this.audioUrlValue.length > 0) {
      const audio = new Audio(this.audioUrlValue)
      audio.play().catch((error) => console.error("Playback error:", error))
      return
    }

    const utterance = new SpeechSynthesisUtterance(this.wordValue)
    window.speechSynthesis.speak(utterance)
  }
}
