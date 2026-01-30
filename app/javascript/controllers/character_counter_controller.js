import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="character-counter"
export default class extends Controller {
  static targets = ["input", "counter", "circle", "submit"]
  static values = { max: { type: Number, default: 280 } }

  connect() {
    this.updateCount()
  }

  updateCount() {
    const length = this.inputTarget.value.length
    const remaining = this.maxValue - length
    const used = length
    const circumference = 163.36 // 2 * PI * radius (26)

    // Update counter display
    this.counterTarget.textContent = remaining

    // Calculate progress for circle
    const progress = (used / this.maxValue) * circumference
    this.circleTarget.style.strokeDashoffset = circumference - progress

    // Update colors based on remaining characters
    this.counterTarget.classList.remove("warning", "danger")
    this.circleTarget.classList.remove("warning", "danger")

    if (remaining < 0) {
      this.counterTarget.classList.add("danger")
      this.circleTarget.classList.add("danger")
      this.submitTarget.disabled = true
    } else if (remaining < 20) {
      this.counterTarget.classList.add("warning")
      this.circleTarget.classList.add("warning")
      this.submitTarget.disabled = length === 0
    } else {
      this.submitTarget.disabled = length === 0
    }
  }
}
