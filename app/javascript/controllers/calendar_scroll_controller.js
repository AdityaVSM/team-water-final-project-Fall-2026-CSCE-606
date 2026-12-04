import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["scrollContainer"]

  connect() {
    this.updateNowLine()
    this.scrollToDefaultTime()
    this.nowTimer = window.setInterval(() => this.updateNowLine(), 60000)
    this.boundClose = (e) => {
      if (!e.target.closest(".dashboard-time-event-card")) {
        this.closeAllCards()
      }
    }
    document.addEventListener("click", this.boundClose)
  }

  disconnect() {
    if (this.nowTimer) {
      window.clearInterval(this.nowTimer)
      this.nowTimer = null
    }
    if (this.boundClose) {
      document.removeEventListener("click", this.boundClose)
    }
  }

  // Position the current-time bar and "today" highlights using the browser's local timezone
  // rather than the Rails server timezone (which may be UTC).
  updateNowLine() {
    const now = new Date()
    const year = now.getFullYear()
    const month = String(now.getMonth() + 1).padStart(2, "0")
    const day = String(now.getDate()).padStart(2, "0")
    const localDate = `${year}-${month}-${day}`
    const localMonth = `${year}-${month}`

    const todayBtn = this.element.querySelector(".dashboard-calendar-today-button")
    if (todayBtn) {
      try {
        const url = new URL(todayBtn.href, window.location.origin)
        url.searchParams.set("date", localDate)
        url.searchParams.set("month", localMonth)
        todayBtn.href = url.pathname + url.search
      } catch (_e) {
        // Keep server-rendered href if URL parsing fails
      }
    }

    this.element.querySelectorAll("[data-date]").forEach((el) => {
      el.classList.toggle("is-today", el.dataset.date === localDate)
    })

    const gridColumns = this.element.querySelector(".dashboard-time-grid-columns")
    if (!gridColumns) return

    const todayColumn = gridColumns.querySelector(`.dashboard-time-grid-column[data-date="${localDate}"]`)
    const existingLine = gridColumns.querySelector(".dashboard-time-now-line")

    if (!todayColumn) {
      if (existingLine) existingLine.remove()
      return
    }

    const nowOffset = (now.getHours() * 60) + now.getMinutes()
    const formattedTime = now.toLocaleTimeString([], { hour: "numeric", minute: "2-digit" })

    let nowLine = existingLine
    if (!nowLine) {
      nowLine = document.createElement("div")
      nowLine.className = "dashboard-time-now-line"
      const dot = document.createElement("span")
      dot.className = "dashboard-time-now-dot"
      nowLine.appendChild(dot)
    }

    if (nowLine.parentElement !== todayColumn) {
      const eventsLayer = todayColumn.querySelector(".dashboard-time-events-layer")
      todayColumn.insertBefore(nowLine, eventsLayer)
    }

    nowLine.style.top = `${nowOffset}px`
    nowLine.title = `Current time: ${formattedTime}`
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

