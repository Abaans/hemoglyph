(() => {
const on = document.documentElement.classList
let was = scrollY
const look = () => {
  const y = Math.max(0, scrollY), d = y - was
  on.toggle("past", y > 24)
  if (y < 120) on.remove("away"); else if (Math.abs(d) > 6) on.toggle("away", d > 0)
  if (y < 120 || Math.abs(d) > 6) was = y
}
addEventListener("scroll", look, { passive: true }); look()
const lamp = document.getElementById("lamp"), hue = document.querySelector("meta[name=theme-color]")
const tint = () => hue.content = on.contains("light") ? "#fafaf9" : "#120809"
tint()
lamp.addEventListener("click", () => {
  const still = () => on.remove("turning")
  const flip = () => { on.add("turning"); const light = on.toggle("light"); tint(); try { localStorage.lamp = light ? "light" : "dark" } catch {} dispatchEvent(new Event("lamp")) }
  if (!document.startViewTransition || matchMedia("(prefers-reduced-motion:reduce)").matches) { flip(); return void requestAnimationFrame(() => requestAnimationFrame(still)) }
  // The new light spreads from the switch, as a drop does.
  const r = lamp.getBoundingClientRect(), x = r.left + r.width / 2, y = r.top + r.height / 2, far = Math.hypot(Math.max(x, innerWidth - x), Math.max(y, innerHeight - y))
  document.startViewTransition(flip).ready.then(() => document.documentElement.animate({ clipPath: [`circle(0 at ${x}px ${y}px)`, `circle(${far}px at ${x}px ${y}px)`] }, { duration: 480, easing: "cubic-bezier(.4,.1,.2,1)", pseudoElement: "::view-transition-new(root)" })).catch(() => {}).then(still)
})
document.addEventListener("click", async ev => {
  const b = ev.target.closest("[data-copy]"); if (!b) return
  const say = b.querySelector("b")
  try { await navigator.clipboard.writeText(b.dataset.copy); say.textContent = "Copied" } catch { getSelection().selectAllChildren(b.querySelector("code")); say.textContent = "Selected" }
  clearTimeout(b.wait); b.wait = setTimeout(() => say.textContent = "Copy", 1800)
})
})()
