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
    this.outputTarget.replaceChildren(...cards.map(card => this.cardElement(card)))
    this.removeDuplicateCards()
  }

  cardElement(card) {
    const cardWrapper = document.createElement("div")
    cardWrapper.className = "card mb-2"
    cardWrapper.dataset.cardId = card.id

    const cardBody = document.createElement("div")
    cardBody.className = "card-body d-flex justify-content-between align-items-center gap-3 flex-wrap"

    const content = document.createElement("div")

    const word = document.createElement("strong")
    word.textContent = card.word

    const definition = document.createElement("div")
    definition.className = "text-muted"
    definition.textContent = card.definition

    content.append(word, definition)

    const actions = document.createElement("div")
    actions.className = "d-flex gap-2"

    actions.append(
      this.actionLink(card.url.replace(".json", ""), this.showLabelValue, "btn btn-outline-secondary btn-sm"),
      this.actionLink(card.url.replace(".json", "/edit"), this.editLabelValue, "btn btn-outline-primary btn-sm"),
      this.deleteLink(card.id)
    )

    cardBody.append(content, actions)
    cardWrapper.append(cardBody)

    return cardWrapper
  }

  actionLink(href, label, className) {
    const link = document.createElement("a")
    link.href = href
    link.className = className
    link.textContent = label

    return link
  }

  deleteLink(cardId) {
    const link = this.actionLink(`/cards/${cardId}`, this.deleteLabelValue, "btn btn-outline-danger btn-sm")
    link.dataset.turboMethod = "delete"
    link.dataset.turboConfirm = this.deleteConfirmValue

    return link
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
