import { Controller } from "@hotwired/stimulus"

// ChirpFlow 2.0 Like Button Controller
// Handles heart burst animation and tactile feedback
export default class extends Controller {
  static targets = ["icon"]

  connect() {
    // Add smooth entrance animation on load
    this.element.style.opacity = "0"
    this.element.style.transform = "translateY(10px)"

    requestAnimationFrame(() => {
      this.element.style.transition = "opacity 0.3s ease, transform 0.3s cubic-bezier(0.34, 1.56, 0.64, 1)"
      this.element.style.opacity = "1"
      this.element.style.transform = "translateY(0)"
    })
  }

  burst(event) {
    // Don't animate if reduced motion is preferred
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
      return
    }

    const button = event.currentTarget
    const icon = this.hasIconTarget ? this.iconTarget : null

    // Add burst animation to icon
    if (icon) {
      icon.classList.add('like-button__icon--bursting')

      // Remove class after animation completes
      setTimeout(() => {
        icon.classList.remove('like-button__icon--bursting')
      }, 400)
    }

    // Add ripple effect to button
    button.classList.add('like-button--bursting')

    setTimeout(() => {
      button.classList.remove('like-button--bursting')
    }, 600)

    // Optional: Haptic feedback on supported devices
    if ('vibrate' in navigator) {
      navigator.vibrate(10)
    }
  }

  // Add particle effect for extra delight (optional enhancement)
  createParticles(event) {
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
      return
    }

    const button = event.currentTarget
    const rect = button.getBoundingClientRect()
    const centerX = rect.left + rect.width / 2
    const centerY = rect.top + rect.height / 2

    // Create 5 small heart particles
    for (let i = 0; i < 5; i++) {
      const particle = document.createElement('div')
      particle.textContent = '❤️'
      particle.style.cssText = `
        position: fixed;
        left: ${centerX}px;
        top: ${centerY}px;
        font-size: 12px;
        pointer-events: none;
        z-index: 9999;
        animation: particle-float-${i} 1s ease-out forwards;
      `

      document.body.appendChild(particle)

      // Remove particle after animation
      setTimeout(() => particle.remove(), 1000)
    }
  }
}

// Add particle animation keyframes dynamically
if (typeof document !== 'undefined') {
  const style = document.createElement('style')
  style.textContent = `
    @keyframes particle-float-0 {
      to {
        transform: translate(-30px, -40px);
        opacity: 0;
      }
    }
    @keyframes particle-float-1 {
      to {
        transform: translate(30px, -40px);
        opacity: 0;
      }
    }
    @keyframes particle-float-2 {
      to {
        transform: translate(-40px, -20px);
        opacity: 0;
      }
    }
    @keyframes particle-float-3 {
      to {
        transform: translate(40px, -20px);
        opacity: 0;
      }
    }
    @keyframes particle-float-4 {
      to {
        transform: translate(0, -50px);
        opacity: 0;
      }
    }
  `
  document.head.appendChild(style)
}
