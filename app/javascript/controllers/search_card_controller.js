import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "card", "output" ]
  static values = { url: '/cards.json' }

  connect() {
    this.cards = []
    this.load()
  }

  load() {
    fetch(this.urlValue)
      .then(response => response.json())
      .then(cards => {
        this.cards = cards
        this.render(cards)
      })
  }

  render(cards) {
    this.outputTarget.innerHTML = cards.map(card => `
      <div class="card mb-3" data-card-id="${card.id}">
        <div class="card-body">
          <h5 class="card-title">${card.word}</h5>
          <p class="card-text">${card.definition}</p>
          <a href="${card.url.replace('.json', '')}" class="btn btn-info btn-sm">Show</a>
          <a href="${card.url.replace('.json', '/edit')}" class="btn btn-primary btn-sm">Edit</a>
          <a href="/cards/${card.id}" data-turbo-method="delete" data-turbo-confirm="Вы уверены?" class="btn btn-danger btn-sm ms-2">Удалить</a>
        </div>
      </div>
    `).join('')
  }

  input() {
    debugger;
    // console.log(this.cardTarget.value)
  }

  search() {
    // debugger;
    // ${this.cardTarget.value}
    const query = this.cardTarget.value.toLowerCase()
    const filtered = this.cards.filter(card => 
      card.word.toLowerCase().includes(query) || 
      card.definition.toLowerCase().includes(query)
    )
    this.render(filtered)
  }

  delete(event) {
    const cardId = event.target.dataset.id

    fetch(`/cards/${cardId}`, {
      method: 'DELETE',
      headers: {
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content
      }
    })
    .then(response => {
      if (response.ok) {
        const cardElement = this.element.querySelector(`[data-card-id="${cardId}"]`)
        cardElement.remove()
      } else {
        debugger;
        alert('Failed to delete card')
      }
    })
  }
}
