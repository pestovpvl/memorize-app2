import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["word", "output"]

  translate_via_google() {
    let wordValue = this.wordTarget.value;
    const encodedWord = encodeURIComponent(wordValue);
    
    fetch(`https://translation.googleapis.com/language/translate/v2?key=AIzaSyC6_31eC_dYvXS3A_jDZJe_m2PnclYEY2A&q=${encodedWord}&target=ru`)
      .then(response => {
        if (!response.ok) throw new Error('Network response was not ok');
        return response.json();
      })
      .then(data => {
        this.outputTarget.textContent = data.data.translations[0].translatedText ;
      })
      .catch(error => {
        console.error('There has been a problem with your fetch operation:', error);
      });
  }

  translate_via_gpt() {
    let wordValue = this.wordTarget.value;
    const encodedWord = encodeURIComponent(wordValue);
    
    fetch(`/api/gpt_card_translate/${encodedWord}`)
      .then(response => {
        if (!response.ok) throw new Error('Network response was not ok');
        return response.json();
      })
      .then(data => {
        this.outputTarget.textContent = data.result;
      })
      .catch(error => {
        console.error('There has been a problem with your fetch operation:', error);
      });
  }

  connect() {
    // alert('Connected to ' + this.element);
  }
}
