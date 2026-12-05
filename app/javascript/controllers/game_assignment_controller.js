import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["status", "submit", "selection", "pending", "start", "play", "clue", "enumeration", "clock"]
  static values = { startUrl: String }

  disconnect() {
    clearInterval(this.clockInterval)
  }

  reset() {
    clearInterval(this.clockInterval)
    this.pendingGameId = null
    this.selectionTarget.hidden = false
    this.pendingTarget.hidden = true
    this.playTarget.hidden = true
    this.submitTarget.disabled = false
    this.startTarget.disabled = false
    this.statusTarget.textContent = ""
  }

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
      if (result.status === "pending") {
        this.pendingGameId = result.id
        this.statusTarget.textContent = `Críptico de nivel ${label} listo para jugar.`
        this.selectionTarget.hidden = true
        this.pendingTarget.hidden = false
        this.startTarget.focus()
      } else {
        this.statusTarget.textContent = `Ya tenés una partida de nivel ${label} en curso.`
      }
    } catch {
      this.statusTarget.textContent = "No pudimos conectar con el servidor. Revisá tu conexión e intentá de nuevo."
    } finally {
      this.submitting = false
      this.submitTarget.disabled = false
    }
  }

  async start() {
    if (!this.pendingGameId || this.startTarget.disabled) return

    this.startTarget.disabled = true
    this.statusTarget.textContent = "Iniciando la partida…"

    try {
      const url = this.startUrlValue.replace("__game__", encodeURIComponent(this.pendingGameId))
      const csrfToken = document.querySelector('meta[name="csrf-token"]').content
      const response = await fetch(url, {
        method: "POST",
        headers: { Accept: "application/json", "X-CSRF-Token": csrfToken }
      })
      const result = await response.json()

      if (!response.ok) {
        this.statusTarget.textContent = result.error?.message || "No se pudo iniciar la partida. Probá de nuevo."
        return
      }
      if (!this.element.isConnected || !this.pendingGameId) return

      this.pendingGameId = null
      this.pendingTarget.hidden = true
      this.statusTarget.textContent = ""
      this.clueTarget.textContent = result.clue
      this.enumerationTarget.textContent = result.enumeration
      this.playTarget.hidden = false
      this.playTarget.focus()
      this.startClock(result.elapsed_seconds)
    } catch {
      this.statusTarget.textContent = "No se pudo iniciar la partida. Probá de nuevo."
    } finally {
      this.startTarget.disabled = false
    }
  }

  startClock(elapsedSeconds) {
    const receivedAt = performance.now()
    const tick = () => {
      const seconds = elapsedSeconds + Math.floor((performance.now() - receivedAt) / 1000)
      const minutes = String(Math.floor(seconds / 60)).padStart(2, "0")
      const remainder = String(seconds % 60).padStart(2, "0")
      this.clockTarget.textContent = `${minutes}:${remainder}`
    }

    tick()
    this.clockInterval = setInterval(tick, 1000)
  }
}
