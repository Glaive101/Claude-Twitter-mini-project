import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="follow"
export default class extends Controller {
  static targets = ["button", "text"]
  static values = {
    following: Boolean,
    userId: Number
  }

  connect() {
    this.updateButtonState()
  }

  toggle(event) {
    event.preventDefault()

    // Add bounce animation
    this.buttonTarget.style.transform = "scale(0.95) translate(-2px, -2px)"

    setTimeout(() => {
      this.buttonTarget.style.transform = ""
      this.followingValue = !this.followingValue
      this.updateButtonState()
    }, 150)

    // Here we'll make the Turbo request to the server
    // The actual follow/unfollow will be handled by the Rails controller
  }

  followingValueChanged() {
    this.updateButtonState()
  }

  updateButtonState() {
    const button = this.buttonTarget
    const text = this.textTarget

    if (this.followingValue) {
      // Following state: transparent bg, teal border/text
      button.style.background = "transparent"
      button.style.color = "var(--teal)"
      button.style.borderColor = "var(--teal)"
      text.textContent = "FOLLOWING"
      button.classList.add("following")
      button.classList.remove("not-following")
    } else {
      // Not following state: teal bg, white text
      button.style.background = "var(--teal)"
      button.style.color = "white"
      button.style.borderColor = "var(--text-primary)"
      text.textContent = "FOLLOW"
      button.classList.remove("following")
      button.classList.add("not-following")
    }
  }
}
