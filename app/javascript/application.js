// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import * as bootstrap from "bootstrap"

// Force Bootstrap to re-evaluate the DOM after Turbo loads a new page
document.addEventListener("turbo:load", () => {
  // This initializes any tooltips or popovers if you use them later
  const tooltipTriggerList = document.querySelectorAll('[data-bs-toggle="tooltip"]')
  const tooltipList = [...tooltipTriggerList].map(tooltipTriggerEl => new bootstrap.Tooltip(tooltipTriggerEl))
})
console.log("Hello from Importmaps! JavaScript is successfully loading.");