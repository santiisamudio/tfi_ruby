import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { enumeration: String }
  static targets = ["slots", "input", "overflow"]

  enumerationValueChanged(enumeration) {
    const count = Number(/^\(([1-9][0-9]*)\)$/.exec(enumeration)?.[1])
    const length = Number.isSafeInteger(count) ? count : 0
    const slots = Array.from({ length }, (_, index) => {
      const slot = document.createElement("span")
      slot.className = "tile"
      slot.dataset.slotIndex = index
      return slot
    })

    this.slotsTarget.replaceChildren(...slots)
    this.slotsTarget.hidden = length === 0
    this.element.classList.toggle("answer-cells--ready", length > 0)
    this.render()
  }

  chooseSlot(event) {
    const index = event.target.closest("[data-slot-index]")?.dataset.slotIndex
    if (index === undefined) return

    const input = this.inputTarget
    const offset = this.letters()[Number(index)]?.index ?? input.value.length
    input.focus()
    input.setSelectionRange(offset, offset)
    this.render()
  }

  render() {
    const slots = [...this.slotsTarget.children]
    if (slots.length === 0) {
      this.overflowTarget.hidden = true
      return
    }

    const letters = this.letters()
    const { selectionStart, selectionEnd } = this.inputTarget
    const caret = Math.min(letters.filter(letter => letter.index < selectionStart).length, slots.length - 1)

    slots.forEach((slot, index) => {
      const letter = letters[index]
      slot.textContent = letter?.[0].normalize("NFC").toUpperCase() ?? ""
      slot.classList.toggle("answer-cell-current", index === caret && selectionStart === selectionEnd)
      slot.classList.toggle("answer-cell-selected", Boolean(letter && letter.index >= selectionStart && letter.index < selectionEnd))
    })

    const overflow = letters.length > slots.length
    this.overflowTarget.hidden = !overflow
    this.overflowTarget.textContent = overflow
      ? `Escribiste ${letters.length} letras; el críptico pide ${slots.length}.`
      : ""
  }

  letters() {
    return [...this.inputTarget.value.matchAll(/[a-záéíóúüñ]\p{Mark}*/giu)]
      .filter(([letter]) => /^[a-záéíóúüñ]$/iu.test(letter.normalize("NFC")))
  }
}
