import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["scrollContainer"]

  connect() {
    this.scrollToDefaultTime()
    this.boundClose = (e) => {
      if (!e.target.closest(".dashboard-time-event-card")) {
        this.closeAllCards()
      }
    }
    document.addEventListener("click", this.boundClose)
  }

  disconnect() {
    if (this.boundClose) {
      document.removeEventListener("click", this.boundClose)
    }
  }

  scrollToDefaultTime() {
    if (!this.hasScrollContainerTarget) return

    const container = this.scrollContainerTarget
    const nowLine = container.querySelector(".dashboard-time-now-line")
    const firstEvent = container.querySelector(".dashboard-time-event-card")

    let targetTop = 8 * 60 - 30 // 8:00 AM (480px - 30px)

    if (nowLine) {
      const nowTop = parseInt(nowLine.style.top, 10)
      if (!isNaN(nowTop) && nowTop > 0) {
        targetTop = Math.max(0, nowTop - 100)
      }
    } else if (firstEvent) {
      const eventTop = parseInt(firstEvent.style.top, 10)
      if (!isNaN(eventTop) && eventTop > 0) {
        targetTop = Math.max(0, eventTop - 40)
      }
    }

    container.scrollTop = Math.max(0, targetTop)
  }

  toggleCard(event) {
    const card = event.currentTarget
    if (event.target.tagName.toLowerCase() === "a") {
      return
    }

    event.stopPropagation()
    const isExpanded = card.classList.contains("is-expanded")
    this.closeAllCards()

    if (!isExpanded) {
      card.classList.add("is-expanded")
      card.setAttribute("aria-expanded", "true")
    }
  }

  handleKey(event) {
    if (event.key === "Enter" || event.key === " ") {
      event.preventDefault()
      this.toggleCard(event)
    } else if (event.key === "Escape") {
      this.closeAllCards()
    }
  }

  closeAllCards() {
    this.element.querySelectorAll(".dashboard-time-event-card.is-expanded").forEach(el => {
      el.classList.remove("is-expanded")
      el.setAttribute("aria-expanded", "false")
    })
  }
}

