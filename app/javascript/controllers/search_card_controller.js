import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "card", "output" ]
  static values = {
    url: '/cards.json',
    showLabel: String,
    editLabel: String,
    deleteLabel: String,
    deleteConfirm: String
  }

  connect() {
    this.cards = []
    this.removeLegacyMarkup()
    this.load()
  }

  removeLegacyMarkup() {
    const section = this.element.closest(".content-section")
    if (!section) return

    section.querySelectorAll(".btn.btn-dark.mt-4, .btn.mt-4.btn-dark, .mt-4").forEach((node) => {
      if (node.querySelector("[data-card-id]") || node.matches(".btn")) {
        node.remove()
      }
    })
  }

  load() {
    fetch(this.urlValue)
      .then(response => response.json())
      .then(cards => {
        this.cards = cards
        this.render(cards)
      })
  }

  removeDuplicateCards() {
    const section = this.element.closest(".content-section")
    if (!section) return

    const seen = new Set()
    section.querySelectorAll("[data-card-id]").forEach((node) => {
      const id = node.dataset.cardId
      if (!id) return
      if (seen.has(id) && !this.outputTarget.contains(node)) {
        node.remove()
        return
      }
      seen.add(id)
    })
  }

  render(cards) {
    this.outputTarget.innerHTML = cards.map(card => `
      <div class="card mb-2" data-card-id="${card.id}">
        <div class="card-body d-flex justify-content-between align-items-center gap-3 flex-wrap">
          <div>
            <strong>${card.word}</strong>
            <div class="text-muted">${card.definition}</div>
          </div>
          <div class="d-flex gap-2">
            <a href="${card.url.replace('.json', '')}" class="btn btn-outline-secondary btn-sm">${this.showLabelValue}</a>
            <a href="${card.url.replace('.json', '/edit')}" class="btn btn-outline-primary btn-sm">${this.editLabelValue}</a>
            <a href="/cards/${card.id}" data-turbo-method="delete" data-turbo-confirm="${this.deleteConfirmValue}" class="btn btn-outline-danger btn-sm">${this.deleteLabelValue}</a>
          </div>
        </div>
      </div>
    `).join('')
    this.removeDuplicateCards()
  }

  search() {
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
        alert('Failed to delete card')
      }
    })
  }
}
