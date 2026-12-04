import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "saveButton", "error"]

  connect() {
    this.saving = false
  }

  close() {
    if (!this.saving) this.element.close()
  }

  reset() {
    this.formTarget.reset()
    this.errorTarget.hidden = true
    this.errorTarget.textContent = ""
  }

  async save(event) {
    event.preventDefault()

    if (this.saving) return

    this.saving = true
    this.saveButtonTarget.disabled = true
    this.saveButtonTarget.value = "Saving..."
    this.errorTarget.hidden = true

    const form = this.formTarget
    const token = document.querySelector(
      'meta[name="csrf-token"]'
    )?.content

    try {
      const response = await fetch(form.action, {
        method: "PATCH",
        credentials: "same-origin",
        headers: {
          "Accept": "application/json",
          "X-CSRF-Token": token || ""
        },
        body: new FormData(form)
      })

      if (!response.ok || response.redirected ||
          !response.headers.get("content-type")?.includes("application/json")) {
        throw new Error("Unable to save preferences")
      }

      form.querySelectorAll('input[type="checkbox"]').forEach(input => {
        input.defaultChecked = input.checked
      })

      this.element.close()
      this.showSuccess()

    } catch (error) {
      this.errorTarget.textContent =
        "Unable to save your preferences. Please try again."

      this.errorTarget.hidden = false

    } finally {
      this.saving = false
      this.saveButtonTarget.disabled = false
      this.saveButtonTarget.value = "Save Preferences"
    }
  }

  showSuccess() {
    const toast = document.createElement("div")

    toast.className = "notification-settings-success"
    toast.setAttribute("role", "status")
    toast.textContent = "✓ Notification preferences saved successfully."

    document.body.appendChild(toast)

    setTimeout(() => toast.remove(), 3500)
  }
}
