import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "status"]

  reset() {
    this.submitting = false
    this.statusTarget.hidden = true
    this.formTarget.removeAttribute("aria-busy")
  }

  submit() {
    if (this.submitting) return

    this.submitting = true
    this.formTarget.setAttribute("aria-busy", "true")
    this.element.querySelectorAll(".dashboard-calendar-view-toggle label, .dashboard-calendar-period-toggle label").forEach((label) => {
      const input = label.querySelector("input")
      if (input) {
        label.classList.toggle("is-selected", input.checked)
      }
    })
    this.statusTarget.hidden = false
    this.formTarget.requestSubmit()
  }

  connect() {
    this.reset()
  }
}
