import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "output"];
  static values = { sentence: String };

  generate() {
    const sentence = this.sentenceValue?.trim();

    if (sentence && sentence.length > 0) {
      this.outputTarget.innerText = sentence;
      const utterance = new SpeechSynthesisUtterance(sentence);
      utterance.rate = 0.9;
      window.speechSynthesis.speak(utterance);
      return;
    }

    this.outputTarget.innerText = "No result";
  }
}