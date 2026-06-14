import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "output", "spinner", "word"];
  generate() {
    this.spinnerTarget.style.display = 'block';
    this.buttonTarget.setAttribute('disabled', true);
    const word_for_explain = this.buttonTarget.dataset.word;
    const encodedWord = encodeURIComponent(word_for_explain);

    fetch(`/api/gpt_card_explanation/${encodedWord}`)
      .then(response => {
        if (!response.ok) throw new Error('Network response was not ok');
        return response.json();
      })
      .then(data => {
        this.spinnerTarget.style.display = 'none';
        this.buttonTarget.removeAttribute('disabled');
        if (data.result.length > 1) {
          this.outputTarget.innerText = data.result;
          speakTextRu(data.result);
        } else {
          this.outputTarget.innerText = "No result";
        }
      })
      .catch(error => {
        console.error('There has been a problem with your fetch operation:', error);
        this.spinnerTarget.style.display = 'none';
        this.buttonTarget.removeAttribute('disabled');
      });
  }
  
}