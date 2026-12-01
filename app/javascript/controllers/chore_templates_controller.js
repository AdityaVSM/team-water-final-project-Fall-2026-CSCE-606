import { Controller } from "@hotwired/stimulus"

// Fuzzy chore-name matching. Keep in sync with app/services/chore_title_matcher.rb.
const THRESHOLD = 0.8
const STOP_WORDS = new Set(["the", "a", "an", "of", "to", "and", "my", "our"])

function normalize(title) {
  const words = (title || "").toLowerCase().replace(/[^a-z0-9\s]/g, " ").split(/\s+/).filter(Boolean)
  const kept = words.filter((word) => !STOP_WORDS.has(word))
  return (kept.length ? kept : words).join(" ")
}

function levenshtein(a, b) {
  let previous = Array.from({ length: b.length + 1 }, (_, i) => i)
  for (let i = 1; i <= a.length; i++) {
    const current = [i]
    for (let j = 1; j <= b.length; j++) {
      const cost = a[i - 1] === b[j - 1] ? 0 : 1
      current.push(Math.min(previous[j] + 1, current[j - 1] + 1, previous[j - 1] + cost))
    }
    previous = current
  }
  return previous[b.length]
}

export function similarTitles(left, right) {
  const a = normalize(left)
  const b = normalize(right)
  if (!a || !b) return false
  if (a === b) return true
  if ((a.match(/\d+/g) || []).join() !== (b.match(/\d+/g) || []).join()) return false
  return 1 - levenshtein(a, b) / Math.max(a.length, b.length) >= THRESHOLD
}

// Prefills the "Add a chore" form from a predefined chore. Each template is a
// link (?template=key) so it also works without JavaScript.
export default class extends Controller {
  static targets = ["template", "saveOption", "hint", "hintText", "hintUse"]
  static values = { existing: Array }

  apply(event) {
    event.preventDefault()
    this.applyTemplate(event.currentTarget)
  }

  applyTemplate(template) {
    const { title, description, category, frequency } = template.dataset
    this.setField("chore_title", title)
    this.setField("chore_description", description)
    this.setField("chore_category", category)
    this.setField("chore_frequency", frequency)
    this.markSelected(template)
    this.lockFields(template.dataset.key)
    this.toggleSaveOption(false)
    this.showHint(this.duplicateMessage(title))
    this.focusForm("chore_due_at")
  }

  custom(event) {
    event.preventDefault()
    this.setField("chore_title", "")
    this.setField("chore_description", "")
    this.setField("chore_frequency", "NONE")
    this.markSelected(event.currentTarget)
    this.lockFields(null)
    this.toggleSaveOption(true)
    this.showHint(null)
    this.focusForm("chore_title")
  }

  // Typing a name similar to an existing common chore reuses it instead of
  // creating a new one; anything else is a custom chore that can be saved.
  titleChanged(event) {
    const title = event.currentTarget.value.trim()
    this.matchedTemplate = title
      ? this.templateTargets.find((item) => item.dataset.title && similarTitles(title, item.dataset.title))
      : null
    this.toggleSaveOption(title.length > 0 && !this.matchedTemplate)

    const duplicate = this.duplicateMessage(this.matchedTemplate?.dataset.title || title)
    if (duplicate) {
      this.showHint(duplicate)
    } else if (this.matchedTemplate) {
      this.showHint(`Matches the common chore “${this.matchedTemplate.dataset.title}”, which will be used.`, true)
    } else {
      this.showHint(null)
    }
  }

  useMatch(event) {
    event.preventDefault()
    if (this.matchedTemplate) this.applyTemplate(this.matchedTemplate)
  }

  duplicateMessage(title) {
    const existing = title && this.existingValue.find((name) => similarTitles(title, name))
    return existing ? `“${existing}” is already on your chore list.` : null
  }

  showHint(message, offerUse = false) {
    if (!this.hasHintTarget) return
    this.hintTarget.hidden = !message
    this.hintTarget.classList.toggle("is-duplicate", Boolean(message) && !offerUse)
    this.hintTextTarget.textContent = message || ""
    this.hintUseTarget.hidden = !offerUse
  }

  // "Save as a common chore" only makes sense for chores the user writes themselves.
  toggleSaveOption(show) {
    if (!this.hasSaveOptionTarget) return
    this.saveOptionTarget.hidden = !show
    const checkbox = this.saveOptionTarget.querySelector("input[type=checkbox]")
    if (checkbox && !show) checkbox.checked = false
  }

  // A common chore's name and category are fixed; picking "Custom chore" unlocks them.
  // The hidden template key tells the server which common chore was chosen.
  lockFields(key) {
    this.setField("chore_template_key", key || "")
    ;["chore_title", "chore_category"].forEach((id) => {
      const field = document.getElementById(id)
      if (field) field.disabled = Boolean(key)
    })
  }

  setField(id, value) {
    const field = document.getElementById(id)
    if (field && value !== undefined) field.value = value
  }

  markSelected(selected) {
    this.templateTargets.forEach((item) => {
      const isSelected = item === selected
      item.classList.toggle("is-selected", isSelected)
      item.setAttribute("aria-current", isSelected ? "true" : "false")
    })
  }

  focusForm(id) {
    const field = document.getElementById(id)
    if (!field) return
    field.scrollIntoView({ behavior: "smooth", block: "center" })
    window.setTimeout(() => field.focus({ preventScroll: true }), 250)
  }
}
