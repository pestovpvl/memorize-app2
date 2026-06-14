import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["word", "output"];

  connect() {
    const word = this.wordTarget.value.trim();
    if (word && word.split(/\s+/).length === 1) {
      const encodedWord = encodeURIComponent(word);

      fetch(`/api/gpt_phonetic_transcription/${encodedWord}`)
        .then(response => {
          if (!response.ok) throw new Error('Network response was not ok');
          return response.json();
        })
        .then(data => {
          this.outputTarget.innerText = data.result;
        })
        .catch(error => {
          console.error('There has been a problem with your fetch operation:', error);
        });
    }
  }
}
