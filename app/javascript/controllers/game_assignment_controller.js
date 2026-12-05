import { Controller } from "@hotwired/stimulus"

const MAX_ATTEMPTS = 5

export default class extends Controller {
  static targets = [
    "status", "submit", "selection", "difficulty", "pending", "start", "play", "clue", "enumeration", "clock",
    "answerForm", "answerInput", "answerSubmit", "answerStatus", "attempts",
    "result", "resultTitle", "points", "answer", "explanation"
  ]
  static values = { startUrl: String, resumeUrl: String }

  connect() {
    if (this.hasResumeUrlValue) this.resume()
  }

  async resume() {
    try {
      const response = await fetch(this.resumeUrlValue, { headers: { Accept: "application/json" } })
      if (!response.ok) throw new Error("Could not load the open game")
      const game = await response.json()
      if (!this.element.isConnected) return
      this.showOpenGame(game)
    } catch {
      this.selectionTarget.hidden = false
      this.statusTarget.textContent = "No pudimos recuperar tu partida. Buscá un críptico para volver a intentarlo."
    }
  }

  disconnect() {
    clearInterval(this.clockInterval)
  }

  reset() {
    clearInterval(this.clockInterval)
    this.pendingGameId = null
    this.activeGameId = null
    this.answerFormTarget.reset()
    this.answerFormTarget.hidden = false
    this.answerInputTarget.readOnly = false
    this.answerSubmitTarget.disabled = false
    this.answerStatusTarget.textContent = ""
    this.resultTarget.hidden = true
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

      if (this.element.isConnected) this.showOpenGame(result)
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

      this.showOpenGame(result)
    } catch {
      this.statusTarget.textContent = "No se pudo iniciar la partida. Probá de nuevo."
    } finally {
      this.startTarget.disabled = false
    }
  }

  showOpenGame(game) {
    if (game.status === "pending") {
      const option = Array.from(this.difficultyTarget.options).find(option => option.value === game.difficulty)
      const label = option?.text ?? game.difficulty
      this.pendingGameId = game.id
      this.selectionTarget.hidden = true
      this.pendingTarget.hidden = false
      this.statusTarget.textContent = `Críptico de nivel ${label} listo para jugar.`
      this.startTarget.focus()
    } else if (game.status === "in_progress") {
      this.pendingGameId = null
      this.activeGameId = game.id
      this.selectionTarget.hidden = true
      this.pendingTarget.hidden = true
      this.statusTarget.textContent = ""
      this.clueTarget.textContent = game.clue
      this.enumerationTarget.textContent = game.enumeration
      this.playTarget.hidden = false
      this.playTarget.focus()
      this.showRemainingAttempts(game.attempts_count)
      this.startClock(game.elapsed_seconds)
    } else {
      this.selectionTarget.hidden = false
      this.statusTarget.textContent = "Esa partida ya no está en curso. Podés buscar otro críptico."
    }
  }

  async answer(event) {
    event.preventDefault()
    if (!this.activeGameId || this.answerSubmitTarget.disabled) return

    const gameId = this.activeGameId
    const url = event.currentTarget.action.replace("__game__", encodeURIComponent(gameId))
    this.answerSubmitTarget.disabled = true
    this.answerInputTarget.readOnly = true
    this.answerStatusTarget.textContent = "Comprobando tu respuesta…"

    try {
      const csrfToken = document.querySelector('meta[name="csrf-token"]').content
      const response = await fetch(url, {
        method: "POST",
        headers: { Accept: "application/json", "X-CSRF-Token": csrfToken },
        body: new URLSearchParams({ answer: this.answerInputTarget.value })
      })
      const result = await response.json()
      if (!this.element.isConnected || this.activeGameId !== gameId) return

      if (!response.ok) {
        this.answerStatusTarget.textContent = result.error?.message || "No se pudo comprobar tu respuesta."
      } else if (result.status === "in_progress") {
        this.showRemainingAttempts(result.attempts_count)
        this.answerInputTarget.value = ""
        this.answerStatusTarget.textContent = "No es la respuesta correcta."
      } else if (result.status === "won" || result.status === "lost") {
        this.showResult(result)
      } else {
        this.answerStatusTarget.textContent = "La partida ya no está disponible para responder."
      }
    } catch {
      this.answerStatusTarget.textContent = "No pudimos confirmar el intento."
    } finally {
      this.answerSubmitTarget.disabled = false
      this.answerInputTarget.readOnly = false
      if (this.element.isConnected && this.activeGameId === gameId) this.answerInputTarget.focus()
    }
  }

  showRemainingAttempts(attemptsCount) {
    this.attemptsTarget.textContent = `Intentos restantes: ${MAX_ATTEMPTS - attemptsCount} de ${MAX_ATTEMPTS}`
  }

  showResult(result) {
    this.activeGameId = null
    clearInterval(this.clockInterval)
    this.renderClock(result.elapsed_seconds)
    this.answerFormTarget.hidden = true
    this.resultTitleTarget.textContent = result.status === "won" ? "¡Acertaste!" : "Agotaste los intentos"
    this.pointsTarget.textContent = result.points
    this.answerTarget.textContent = result.answer
    this.explanationTarget.textContent = result.explanation
    this.resultTarget.hidden = false
    this.resultTarget.focus()
  }

  renderClock(seconds) {
    const minutes = String(Math.floor(seconds / 60)).padStart(2, "0")
    const remainder = String(seconds % 60).padStart(2, "0")
    this.clockTarget.textContent = `${minutes}:${remainder}`
  }

  startClock(elapsedSeconds) {
    clearInterval(this.clockInterval)
    const receivedAt = performance.now()
    const tick = () => this.renderClock(elapsedSeconds + Math.floor((performance.now() - receivedAt) / 1000))

    tick()
    this.clockInterval = setInterval(tick, 1000)
  }
}
