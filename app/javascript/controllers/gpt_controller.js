import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "output", "spinner", "word"];

  generate() {
    this.spinnerTarget.style.display = 'block';
    this.buttonTarget.setAttribute('disabled', true);

    const word = this.buttonTarget.dataset.word;
    const encodedWord = encodeURIComponent(word);

    fetch(`/api/gpt_sentence/${encodedWord}`)
      .then(response => {
        if (!response.ok) throw new Error('Network response was not ok');
        return response.json();
      })
      .then(data => {
        this.spinnerTarget.style.display = 'none';
        this.buttonTarget.removeAttribute('disabled');

        if (data.result && data.result.trim().length > 0) {
          this.outputTarget.innerText = data.result;
          speakText(data.result, 0.9);
        } else {
          this.outputTarget.innerText = "No result";
        }
      })
      .catch(error => {
        console.error('Fetch error:', error);
        this.spinnerTarget.style.display = 'none';
        this.buttonTarget.removeAttribute('disabled');
      });
  }
}