import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { gameId: String, url: String }
  static targets = ["link", "retry", "status"]

  gameIdValueChanged() {
    if (this.hasGameIdValue) this.prepare()
    else this.clear()
  }

  disconnect() {
    this.request?.abort()
  }

  clear() {
    this.request?.abort()
    this.linkTarget.hidden = true
    this.linkTarget.removeAttribute("href")
    this.retryTarget.hidden = true
    this.statusTarget.textContent = ""
  }

  async prepare() {
    if (!this.hasGameIdValue) return

    this.clear()
    const request = new AbortController()
    this.request = request
    this.statusTarget.textContent = "Preparando el enlace…"

    try {
      const endpoint = this.urlValue.replace("__game__", encodeURIComponent(this.gameIdValue))
      const response = await fetch(endpoint, { headers: { Accept: "application/json" }, signal: request.signal })
      if (!response.ok) throw new Error("Could not load the share link")

      const { whatsapp_url: whatsappUrl } = await response.json()
      const url = new URL(whatsappUrl)
      if (url.origin !== "https://wa.me" || url.pathname !== "/" || !url.searchParams.get("text")) {
        throw new Error("Unexpected share link")
      }
      if (request.signal.aborted) return

      this.linkTarget.href = url.href
      this.linkTarget.hidden = false
      this.statusTarget.textContent = "El mensaje no se envía automáticamente."
    } catch {
      if (request.signal.aborted) return

      this.statusTarget.textContent = "No pudimos preparar el enlace para compartir."
      this.retryTarget.hidden = false
    }
  }
}
