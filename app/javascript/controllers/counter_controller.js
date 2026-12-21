import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "count", "submit"]
  static values = { min: { type: Number, default: 10 }, max: { type: Number, default: 1000 } }

  connect() { this.update() }

  update() {
    const n = this.inputTarget.value.length
    this.countTarget.textContent = `${n}/${this.maxValue}`
    this.submitTarget.disabled = n < this.minValue
  }
}