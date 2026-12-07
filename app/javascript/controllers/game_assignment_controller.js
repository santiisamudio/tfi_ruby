import { Controller } from "@hotwired/stimulus"
import { highlightClue } from "controllers/clue_highlights"

const MAX_ATTEMPTS = 5
const MAX_HINTS = 4
const DAILY_DATE_FORMAT = new Intl.DateTimeFormat("es-AR", { dateStyle: "long", timeZone: "UTC" })
const RESULT_TITLES = { won: "¡Acertaste!", lost: "Agotaste los intentos", surrendered: "Te rendiste" }
const PUZZLE_TYPES = {
  anagrama: "Anagrama", oculta: "Oculta", charada: "Charada", contenedor: "Contenedor",
  inversion: "Inversión", supresion: "Supresión", homofono: "Homófono", doble_definicion: "Doble definición",
  iniciales: "Iniciales", finales: "Finales", sustitucion: "Sustitución", simbolos: "Símbolos", combinada: "Combinada"
}

export default class extends Controller {
  static targets = [
    "status", "submit", "selection", "difficulty", "pending", "start", "play", "clue", "enumeration", "clock",
    "dailyButton", "dailyLabel", "dailyDate", "dailyNotice",
    "answerForm", "answerCells", "answerInput", "answerSubmit", "answerStatus", "attempts",
    "hintPanel", "hintRequest", "hintButton", "hintCount", "hintList", "hintStatus",
    "surrenderControls", "surrenderButton", "surrenderDialog", "surrenderStatus",
    "result", "resultTitle", "points", "answer", "explanation"
  ]
  static values = { startUrl: String, resumeUrl: String, hintUrl: String, surrenderUrl: String }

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
    delete this.answerCellsTarget.dataset.answerCellsEnumerationValue
    this.answerFormTarget.hidden = false
    this.answerInputTarget.readOnly = false
    this.answerSubmitTarget.disabled = false
    this.answerStatusTarget.textContent = ""
    this.hintPanelTarget.hidden = true
    this.hintStatusTarget.textContent = ""
    this.closeSurrender()
    this.surrenderControlsTarget.hidden = false
    this.surrenderStatusTarget.textContent = ""
    this.resultTarget.hidden = true
    delete this.resultTarget.dataset.gameShareGameIdValue
    this.selectionTarget.hidden = false
    this.pendingTarget.hidden = true
    this.playTarget.hidden = true
    this.dailyLabelTarget.hidden = true
    this.dailyNoticeTarget.hidden = true
    this.submitTarget.disabled = false
    this.dailyButtonTarget.disabled = false
    this.startTarget.disabled = false
    this.statusTarget.textContent = ""
  }

  async submit(event) {
    event.preventDefault()
    if (this.submitting) return

    const form = event.currentTarget
    this.submitting = true
    this.submitTarget.disabled = true
    this.dailyButtonTarget.disabled = true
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
      this.dailyButtonTarget.disabled = false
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
        if (this.handleDailyExpiration(result)) return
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
    if (game.status === "expired") {
      this.showDailyExpired()
      return
    }
    if (game.daily_on && Object.hasOwn(RESULT_TITLES, game.status)) {
      this.reset()
      this.statusTarget.textContent = "Ya jugaste el críptico del día."
      return
    }

    if (game.status === "pending" || game.status === "in_progress") this.showDailyContext(game.daily_on)

    if (game.status === "pending") {
      const option = Array.from(this.difficultyTarget.options).find(option => option.value === game.difficulty)
      const label = option?.text ?? game.difficulty
      this.pendingGameId = game.id
      this.selectionTarget.hidden = true
      this.pendingTarget.hidden = false
      this.statusTarget.textContent = game.daily_on
        ? "Críptico del día listo para jugar."
        : `Críptico de nivel ${label} listo para jugar.`
      this.startTarget.focus()
    } else if (game.status === "in_progress") {
      this.pendingGameId = null
      this.activeGameId = game.id
      this.selectionTarget.hidden = true
      this.pendingTarget.hidden = true
      this.statusTarget.textContent = ""
      this.clue = game.clue
      this.hints = game.hints
      this.hintsCount = game.hints_count
      this.hintPanelTarget.hidden = false
      this.hintRequestTarget.hidden = false
      this.renderHints()
      this.enumerationTarget.textContent = game.enumeration
      this.answerCellsTarget.dataset.answerCellsEnumerationValue = game.enumeration
      this.playTarget.hidden = false
      this.playTarget.focus()
      this.showRemainingAttempts(game.attempts_count)
      this.startClock(game.elapsed_seconds)
    } else {
      this.selectionTarget.hidden = false
      this.statusTarget.textContent = "Esa partida ya no está en curso. Podés buscar otro críptico."
    }
  }

  showDailyContext(date) {
    this.dailyLabelTarget.hidden = !date
    this.dailyNoticeTarget.hidden = Boolean(date)
    if (date) {
      this.dailyDateTarget.dateTime = date
      this.dailyDateTarget.textContent = DAILY_DATE_FORMAT.format(new Date(`${date}T00:00:00Z`))
    }
  }

  showDailyExpired() {
    this.reset()
    this.statusTarget.textContent = "El críptico del día venció. Podés buscar otro críptico."
  }

  handleDailyExpiration(result) {
    if (result.error?.code !== "daily_expired") return false

    this.showDailyExpired()
    return true
  }

  async answer(event) {
    event.preventDefault()
    if (!this.activeGameId || this.answerSubmitTarget.disabled) return

    const gameId = this.activeGameId
    const url = event.currentTarget.action.replace("__game__", encodeURIComponent(gameId))
    this.answerSubmitTarget.disabled = true
    this.updateActionButtons()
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
        if (this.handleDailyExpiration(result)) return
        this.answerStatusTarget.textContent = result.error?.message || "No se pudo comprobar tu respuesta."
      } else if (result.status === "in_progress") {
        this.showRemainingAttempts(result.attempts_count)
        this.answerInputTarget.value = ""
        this.answerInputTarget.dispatchEvent(new Event("input"))
        this.answerStatusTarget.textContent = "No es la respuesta correcta."
      } else if (Object.hasOwn(RESULT_TITLES, result.status)) {
        this.showResult(result)
      } else {
        this.answerStatusTarget.textContent = "La partida ya no está disponible para responder."
      }
    } catch {
      this.answerStatusTarget.textContent = "No pudimos confirmar el intento."
    } finally {
      this.answerSubmitTarget.disabled = false
      this.updateActionButtons()
      this.answerInputTarget.readOnly = false
      if (this.element.isConnected && this.activeGameId === gameId) this.answerInputTarget.focus()
    }
  }

  async requestHint() {
    if (!this.activeGameId || this.hintButtonTarget.disabled) return

    const gameId = this.activeGameId
    const url = this.hintUrlValue.replace("__game__", encodeURIComponent(gameId))
    this.answerSubmitTarget.disabled = true
    this.updateActionButtons()
    this.hintStatusTarget.textContent = "Buscando la pista…"

    try {
      const csrfToken = document.querySelector('meta[name="csrf-token"]').content
      const response = await fetch(url, {
        method: "POST",
        headers: { Accept: "application/json", "X-CSRF-Token": csrfToken },
        body: new URLSearchParams({ level: this.hintsCount + 1 })
      })
      const hint = await response.json()
      if (!this.element.isConnected || this.activeGameId !== gameId) return

      if (response.ok) {
        this.hints = { ...this.hints, ...hint }
        this.hintsCount = hint.level
        this.renderHints()
        this.hintStatusTarget.textContent = `Pista ${hint.level} disponible.`
      } else {
        if (this.handleDailyExpiration(hint)) return
        this.hintStatusTarget.textContent = hint.error?.message || "No se pudo pedir la pista."
      }
    } catch {
      this.hintStatusTarget.textContent = "No pudimos confirmar la pista."
    } finally {
      this.answerSubmitTarget.disabled = false
      this.updateActionButtons()
    }
  }

  renderHints() {
    const { puzzle_type, definitions = [], indicators = [], material = [], hint } = this.hints
    const items = [
      puzzle_type && `Tipo: ${PUZZLE_TYPES[puzzle_type] ?? puzzle_type}`,
      `Definición: ${definitions.join(" · ")}`,
      `Indicador: ${indicators.join(" · ") || "sin indicador"}. Material: ${material.join(" · ") || "sin material"}.`,
      `Ayuda: ${hint}`
    ]

    this.hintListTarget.replaceChildren(...items.slice(0, this.hintsCount).map(text => {
      const item = document.createElement("li")
      item.textContent = text
      return item
    }))
    this.hintListTarget.hidden = this.hintsCount === 0
    this.hintCountTarget.textContent = `Pistas usadas: ${this.hintsCount} de ${MAX_HINTS}`
    this.updateActionButtons()
    highlightClue(this.clueTarget, this.clue, [
      ["mark-definition", definitions], ["mark-indicator", indicators], ["mark-material", material]
    ])
  }

  updateActionButtons() {
    const busy = this.answerSubmitTarget.disabled
    const allUsed = this.hintsCount >= MAX_HINTS
    this.hintButtonTarget.disabled = allUsed || busy
    this.hintButtonTarget.textContent = allUsed ? "No quedan pistas" : "Pedir pista"
    this.surrenderButtonTarget.disabled = busy
  }

  openSurrender() {
    if (this.activeGameId && !this.surrenderButtonTarget.disabled) this.surrenderDialogTarget.showModal()
  }

  closeSurrender() {
    if (this.surrenderDialogTarget.open) this.surrenderDialogTarget.close()
  }

  async surrender() {
    if (!this.activeGameId || this.surrenderButtonTarget.disabled || !this.surrenderDialogTarget.open) return

    const gameId = this.activeGameId
    const url = this.surrenderUrlValue.replace("__game__", encodeURIComponent(gameId))
    this.closeSurrender()
    this.answerSubmitTarget.disabled = true
    this.updateActionButtons()
    this.surrenderStatusTarget.textContent = "Terminando la partida…"

    try {
      const csrfToken = document.querySelector('meta[name="csrf-token"]').content
      const response = await fetch(url, {
        method: "POST",
        headers: { Accept: "application/json", "X-CSRF-Token": csrfToken }
      })
      const result = await response.json()
      if (!this.element.isConnected || this.activeGameId !== gameId) return

      if (response.ok && Object.hasOwn(RESULT_TITLES, result.status)) {
        this.showResult(result)
      } else {
        if (this.handleDailyExpiration(result)) return
        this.surrenderStatusTarget.textContent = result.error?.message || "No se pudo confirmar la rendición."
      }
    } catch {
      this.surrenderStatusTarget.textContent = "No pudimos confirmar la rendición."
    } finally {
      this.answerSubmitTarget.disabled = false
      this.updateActionButtons()
      if (this.element.isConnected && this.activeGameId === gameId) this.surrenderButtonTarget.focus()
    }
  }

  showRemainingAttempts(attemptsCount) {
    this.attemptsTarget.textContent = `Intentos restantes: ${MAX_ATTEMPTS - attemptsCount} de ${MAX_ATTEMPTS}`
  }

  showResult(result) {
    this.activeGameId = null
    this.dailyNoticeTarget.hidden = true
    clearInterval(this.clockInterval)
    this.renderClock(result.elapsed_seconds)
    this.answerFormTarget.hidden = true
    this.hintRequestTarget.hidden = true
    this.hintStatusTarget.textContent = ""
    this.hintPanelTarget.hidden = this.hintsCount === 0
    this.surrenderControlsTarget.hidden = true
    this.surrenderStatusTarget.textContent = ""
    this.resultTitleTarget.textContent = RESULT_TITLES[result.status]
    this.pointsTarget.textContent = result.points
    this.answerTarget.textContent = result.answer
    this.explanationTarget.textContent = result.explanation
    this.resultTarget.dataset.gameShareGameIdValue = result.id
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
