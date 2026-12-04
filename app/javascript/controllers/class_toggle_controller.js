import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkbox"]

  connect() {
    this.storageKey = "roommate_os_show_class_schedules"
    const urlParams = new URLSearchParams(window.location.search)
    let isVisible = true

    if (urlParams.has("show_classes")) {
      isVisible = urlParams.get("show_classes") !== "0"
      try {
        localStorage.setItem(this.storageKey, isVisible ? "1" : "0")
      } catch (e) {
        // localStorage not available
      }
    } else {
      try {
        const stored = localStorage.getItem(this.storageKey)
        if (stored !== null) {
          isVisible = stored === "1"
        }
      } catch (e) {
        // localStorage not available
      }
    }

    if (this.hasCheckboxTarget) {
      this.checkboxTarget.checked = isVisible
    }
    this.applyVisibility(isVisible)
  }

  toggle(event) {
    const isVisible = event.target.checked
    try {
      localStorage.setItem(this.storageKey, isVisible ? "1" : "0")
    } catch (e) {
      // localStorage not available
    }
    this.applyVisibility(isVisible)
    this.syncFormAndLinks(isVisible)
  }

  applyVisibility(isVisible) {
    const main = document.getElementById("dashboard-main") || document.body
    main.classList.toggle("hide-class-schedules", !isVisible)

    document.querySelectorAll(".dashboard-calendar-item--class_schedule").forEach(el => {
      el.hidden = !isVisible
      if (isVisible) {
        el.removeAttribute("aria-hidden")
      } else {
        el.setAttribute("aria-hidden", "true")
      }
    })
  }

  syncFormAndLinks(isVisible) {
    const hiddenInput = document.getElementById("calendar-show-classes-input")
    if (hiddenInput) {
      hiddenInput.value = isVisible ? "1" : "0"
    }

    document.querySelectorAll(".dashboard-calendar-nav-button, .dashboard-calendar-today-button, .calendar-show-all").forEach(link => {
      try {
        const url = new URL(link.href, window.location.origin)
        url.searchParams.set("show_classes", isVisible ? "1" : "0")
        link.href = url.pathname + url.search
      } catch (e) {
        // Ignore invalid URLs
      }
    })

    try {
      const currentUrl = new URL(window.location.href)
      currentUrl.searchParams.set("show_classes", isVisible ? "1" : "0")
      window.history.replaceState({}, "", currentUrl.toString())
    } catch (e) {
      // Ignore URL manipulation errors in non-browser environments
    }
  }
}
