import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

const HIGHLIGHT = ["ring-2", "ring-blue-400", "bg-blue-50"]

export default class extends Controller {
  static targets = ["column"]

  dragStart(event) {
    this.card = event.currentTarget
    this.card.classList.add("opacity-40")
    event.dataTransfer.effectAllowed = "move"
    event.dataTransfer.setData("text/plain", this.card.dataset.taskId)
  }

  dragEnd() {
    this.card?.classList.remove("opacity-40")
    this.columnTargets.forEach((column) => column.classList.remove(...HIGHLIGHT))
    this.card = null
  }

  dragOver(event) {
    if (!this.card) return
    event.preventDefault() // necesario para permitir soltar
    event.dataTransfer.dropEffect = "move"
    event.currentTarget.classList.add(...HIGHLIGHT)
  }

  dragLeave(event) {
    if (!event.currentTarget.contains(event.relatedTarget)) {
      event.currentTarget.classList.remove(...HIGHLIGHT)
    }
  }

  async drop(event) {
    event.preventDefault()
    const column = event.currentTarget
    const card = this.card
    column.classList.remove(...HIGHLIGHT)
    if (!card) return

    const status = column.dataset.status
    if (card.closest("[data-status]") === column) return // misma columna

    // Mueve la tarjeta de inmediato para que se sienta fluido
    const list = column.querySelector("[data-list]")
    list.querySelector("[data-empty]")?.remove()
    list.appendChild(card)

    try {
      const response = await fetch(card.dataset.moveUrl, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "X-CSRF-Token": document.querySelector("meta[name='csrf-token']").content
        },
        body: JSON.stringify({ status })
      })
      if (!response.ok) throw new Error("No se pudo mover la tarea")
    } catch (error) {
      console.error(error)
    } finally {
      // Recarga la vista: actualiza contadores, progreso y botones
      // (y si falló, devuelve la tarjeta a su sitio)
      Turbo.visit(window.location.href, { action: "replace" })
    }
  }
}
