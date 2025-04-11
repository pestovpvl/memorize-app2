import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "output", "spinner", "word"];
  generate() {
    console.log('clicked')
    this.spinnerTarget.style.display = 'block';
    this.buttonTarget.setAttribute('disabled', true);
    const word_for_explain = this.buttonTarget.dataset.word;
    fetch(`/api/gpt_card_explanation/${word_for_explain}`)
      .then(response => {
        if (!response.ok) throw new Error('Network response was not ok');
        return response.json();
      })
      .then(data => {
        console.log(data); // Log the data here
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