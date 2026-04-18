import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    autoPlay: Boolean,
    word: String
  }

  connect() {
    if (this.autoPlayValue) {
      this.speak()
    }
  }

  speak() {
    speakText(this.wordValue)
  }
}
