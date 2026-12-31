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
document.addEventListener("click", async ev => {
  const b = ev.target.closest("[data-copy]"); if (!b) return
  const say = b.querySelector("b")
  try { await navigator.clipboard.writeText(b.dataset.copy); say.textContent = "Copied" } catch { getSelection().selectAllChildren(b.querySelector("code")); say.textContent = "Selected" }
  clearTimeout(b.wait); b.wait = setTimeout(() => say.textContent = "Copy", 1800)
})
})()
