import { Controller } from "@hotwired/stimulus"

export default class extends Controller {

  openSettings(event) {
    event.preventDefault()

    const dialog = document.getElementById(
      "notification-settings-dialog"
    )

    if (!dialog) return

    this.element.open = false

    if (!dialog.open) dialog.showModal()
  }


  closeOnOutsideClick(event) {
    if (!this.element.contains(event.target)) {
      this.element.open = false
    }
  }

  async markRead(event) {
    event.preventDefault()

    const form = event.currentTarget
    const button = form.querySelector("button")

    if (button?.disabled) return
    if (button) button.disabled = true

    try {
      const token = document.querySelector('meta[name="csrf-token"]')?.content

      const response = await fetch(form.action, {
        method: "PATCH",
        credentials: "same-origin",
        headers: {
          "Accept": "application/json",
          "X-CSRF-Token": token || ""
        },
        body: new FormData(form)
      })

      if (!response.ok) throw new Error("Could not mark notification as read")

      const item = form.closest(".notification-dropdown-item")
      item?.remove()

      const summary = this.element.querySelector(".notification-bell")
      const label = this.element.querySelector(".notification-unread-label")
      const badge = this.element.querySelector(".notification-badge")

      const current = Number(summary?.dataset.unreadCount || 0)
      const remaining = Math.max(0, current - 1)

      if (summary) {
        summary.dataset.unreadCount = remaining
        summary.setAttribute(
          "aria-label",
          `Notifications, ${remaining} unread`
        )
      }

      if (label) label.textContent = `${remaining} unread`

      if (badge) {
        if (remaining === 0) {
          badge.remove()
        } else {
          badge.textContent = remaining > 99 ? "99+" : remaining
        }
      }

      const list = this.element.querySelector(".notification-dropdown-list")

      if (list && !list.querySelector(".notification-dropdown-item")) {
        list.innerHTML = `
          <div class="notification-dropdown-empty">
            <p>${remaining === 0 ? "You're all caught up! ✨" : "More notifications available 🔔"}</p>
            <small>${remaining === 0 ? "No unread notifications." : "Refresh the page to see the remaining unread notifications."}</small>
          </div>
        `
      }

      this.showConfirmation()
    } catch (error) {
      console.error(error)
      if (button) button.disabled = false
      this.showConfirmation("Couldn't update. Try again!", true)
    }
  }

  showConfirmation(message = "👍 Got it!", isError = false) {
    const panel = this.element.querySelector(".notification-dropdown-panel")
    if (!panel) return

    panel.querySelector(".notification-confirmation")?.remove()

    const toast = document.createElement("div")
    toast.className = "notification-confirmation"
    if (isError) toast.classList.add("is-error")

    toast.textContent = message
    toast.setAttribute("role", "status")
    toast.addEventListener("animationend", () => toast.remove(), { once: true })

    panel.appendChild(toast)
  }
}
