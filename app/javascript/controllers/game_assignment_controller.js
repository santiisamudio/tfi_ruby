import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["status", "submit"]

  async submit(event) {
    event.preventDefault()
    if (this.submitting) return

    const form = event.currentTarget
    this.submitting = true
    this.submitTarget.disabled = true
    this.statusTarget.textContent = "Buscando un críptico…"

    try {
      const response = await fetch(form.action, {
        method: "POST",
        headers: { Accept: "application/json" },
        body: new URLSearchParams(new FormData(form))
      })
      const result = await response.json()

      if (!response.ok) {
        this.statusTarget.textContent = result.error?.message || "No se pudo asignar una partida. Probá de nuevo."
        return
      }

      const difficulty = form.elements.namedItem("difficulty")
      const option = Array.from(difficulty.options).find(option => option.value === result.difficulty)
      const label = option?.text ?? result.difficulty
      this.statusTarget.textContent = result.status === "in_progress"
        ? `Ya tenés una partida de nivel ${label} en curso.`
        : `Críptico de nivel ${label} listo para jugar.`
    } catch {
      this.statusTarget.textContent = "No pudimos conectar con el servidor. Revisá tu conexión e intentá de nuevo."
    } finally {
      this.submitting = false
      this.submitTarget.disabled = false
    }
  }
}
