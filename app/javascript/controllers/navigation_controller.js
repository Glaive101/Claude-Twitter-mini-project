import { Controller } from "@hotwired/stimulus"

// ChirpFlow 2.0 Navigation Controller
// Handles mobile sidebar toggle
export default class extends Controller {
  toggle() {
    const sidebar = document.getElementById('sidebar')
    sidebar.classList.toggle('open')
  }
}
