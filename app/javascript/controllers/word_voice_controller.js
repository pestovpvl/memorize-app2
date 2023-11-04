import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    speakText(this.context.scope.element.dataset.card_word);
  }
}