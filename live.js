(async () => {
const root = document.documentElement, pick = s => document.querySelector(s)
const base = "/hemoglyph/", mark = new URL(document.currentScript.src).search, text = new TextEncoder, back = new TextDecoder
const [wasm, start] = await Promise.all([WebAssembly.instantiateStreaming(fetch(base + "blood.wasm" + mark), {}), fetch(base + "start.txt" + mark).then(r => r.arrayBuffer())])
const e = wasm.instance.exports, page = (e.__wasm_call_ctors && e.__wasm_call_ctors(), e.live_new())
const put = b => { const p = e.blood_alloc(b.length || 1, 16) >>> 0; new Uint8Array(e.memory.buffer, p, b.length).set(b); return p }
const lend = (f, ...parts) => { const at = parts.map(put), r = f(...parts.flatMap((b, i) => [at[i], b.length])); at.forEach((p, i) => e.blood_free(p, parts[i].length || 1)); return r }
const feed = (b, first) => lend((p, n) => e.live_feed(page, p, n, first), b)
const take = n => { n >>>= 0; if (!n) return; const p = e.blood_alloc(n, 16) >>> 0; e.live_said(page, p, n); const s = back.decode(new Uint8Array(e.memory.buffer, p, n)); e.blood_free(p, n); s.split("\x1e").forEach(o => o && obey(o.split("\x1f"))) }
const tell = (what, v) => take(lend((a, b, c, d) => e.live_event(page, a, b, c, d), text.encode(what), text.encode(v || "")))
const ruler = document.createElement("canvas").getContext("2d")
const fit = i => { const c = getComputedStyle(i); ruler.font = c.fontWeight + " " + c.fontSize + " Figtree"; ruler.letterSpacing = c.letterSpacing; ruler.fontKerning = "none"; i.style.width = Math.ceil(ruler.measureText(i.value || i.placeholder).width + parseFloat(c.fontSize) * .12) + "px" }
let hush
const obey = ([op, at, a, b]) => {
  if (op == "copy") return navigator.clipboard.writeText(at)
  if (op == "link") { history.replaceState(null, "", at); return navigator.clipboard.writeText(location.href) }
  if (op == "save") { const l = document.createElement("a"); l.href = URL.createObjectURL(new Blob([b], { type: a })); l.download = at; l.click(); return }
  if (op == "pick") return document.querySelectorAll("[data-on=" + at + "]").forEach(x => x.setAttribute("aria-pressed", x.dataset.v == a))
  if (op == "clean" || op == "mess") { root.classList.toggle("clean", op == "clean"); wake(); return }
  const el = pick(at); if (!el) return
  if (op == "html") el.innerHTML = a
  if (op == "text") { el.textContent = a; if (at == "#toast") { el.classList.add("on"); clearTimeout(hush); hush = setTimeout(() => el.classList.remove("on"), 1800) } }
  if (op == "set") { if (a == "value") { if (el != document.activeElement) el.value = b } else if (a == "hidden") el.hidden = !!b; else el.setAttribute(a, b) }
  if (el.dataset.fit != null) fit(el)
}
feed(new Uint8Array(start), 1)
// Kept off the GPU: there Safari swaps red and blue while a view transition takes its picture.
const canvas = pick("#blood"), pen = canvas.getContext("2d", { willReadFrequently: true })
let w = 0, h = 0, W = 0, H = 0, px = 0, sharp = Math.min(devicePixelRatio, 1.5), image, now = "", last = 0, cost = 6, odd = 0, awake = false
const size = () => {
  const r = canvas.getBoundingClientRect(); if (r.width == W && r.height == H && w) return
  if (px) e.blood_free(px, w * h * 4)
  W = r.width; H = r.height; w = canvas.width = Math.round(W * sharp); h = canvas.height = Math.round(H * sharp)
  px = e.blood_alloc(w * h * 4, 16) >>> 0; new Uint8Array(e.memory.buffer, px, w * h * 4).fill(0); image = null
}
const stages = [...document.querySelectorAll("[data-stage]")]
// It looks a little ahead of a moving page, so the blood is there when you are.
let ahead = 0, top = scrollY
const nearest = () => {
  ahead += ((scrollY - top) * 14 - ahead) * .25; top = scrollY
  const mid = innerHeight * .5 + Math.max(-.4, Math.min(.4, ahead / innerHeight)) * innerHeight
  let best, far = 1e9
  for (const s of stages) { const r = s.getBoundingClientRect(), d = Math.max(0, r.top - mid, mid - r.bottom) - (s.dataset.stage == now ? 60 : 0); if (d < far) far = d, best = [s, r] }
  return best
}
const frame = t => {
  if (!awake) return
  try { draw(t); if (awake) requestAnimationFrame(frame) } catch (wrong) { awake = false; root.classList.remove("live"); pen.clearRect(0, 0, w, h); console.error(wrong) }
}
const draw = t => {
  const dt = Math.min((t - last) / 1e3, .1); last = t
  const began = performance.now()
  size()
  const [s, r] = nearest()
  e.live_stage(page, W, H, r.left, r.top, r.width)
  if (s.dataset.stage != now) tell("stage", now = s.dataset.stage)
  for (let left = dt; left > .001; left -= 1 / 60) take(e.live_step(page, Math.min(left, 1 / 60)))
  const stir = e.live_stir(page)
  if (stir < 0) { awake = false; pen.clearRect(0, 0, w, h); return }
  if (stir < .05 && odd++ % 2) return
  const d = e.live_paint(page, px, w * h * 4, w, h), x = Number(d & 65535n), y = Number(d >> 16n & 65535n), x1 = Number(d >> 32n & 65535n), y1 = Number(d >> 48n)
  if (!image || image.data.buffer != e.memory.buffer) image = new ImageData(new Uint8ClampedArray(e.memory.buffer, px, w * h * 4), w, h)
  if (x1 > x) pen.putImageData(image, 0, 0, x, y, x1 - x, y1 - y)
  cost += (performance.now() - began - cost) * .06
  if (cost > 13 && sharp > .75) { sharp *= .8; cost = 6; if (px) e.blood_free(px, w * h * 4); px = w = 0 }
}
// With the blood away no frame looks where the visitor is, so an event does.
const place = () => { if (awake) return; const [s] = nearest(); if (s.dataset.stage != now) tell("stage", now = s.dataset.stage) }
const wake = () => { if (!awake) { awake = true; last = performance.now(); requestAnimationFrame(frame) } }
const on = (kind, f) => addEventListener(kind, f, { passive: true })
let mx = 0, my = 0, mt = 0, was = ""
on("pointermove", ev => { const pace = 1e3 / Math.max(ev.timeStamp - mt, 4), near = ev.timeStamp - mt < 120; if (awake) e.live_touch(page, ev.clientX, ev.clientY, near ? (ev.clientX - mx) * pace : 0, near ? (ev.clientY - my) * pace : 0, 0); mx = ev.clientX; my = ev.clientY; mt = ev.timeStamp })
on("pointerdown", ev => { if (awake && !ev.target.closest("button,a,input,textarea,summary,video")) e.live_touch(page, ev.clientX, ev.clientY, 0, 0, Math.min(W, 900) * 3.4) })
on("pointerup", ev => { if (ev.pointerType == "touch") e.live_touch(page, -9999, -9999, 0, 0, 0) })
document.addEventListener("pointerleave", () => e.live_touch(page, -9999, -9999, 0, 0, 0))
on("click", ev => { const b = ev.target.closest("[data-on]"); if (b && b.type != "text") place(), tell(b.dataset.on, b.dataset.v) })
on("input", ev => { const i = ev.target.closest("[data-on]"); if (i) { place(); tell(i.dataset.on, i.value); if (i.dataset.fit != null) fit(i) } })
const see = ev => { const b = ev.target.closest && ev.target.closest("#wall button"); if (b && b.dataset.v != was) place(), tell("see", was = b.dataset.v) }
on("pointerover", see); on("focusin", see)
on("focusin", ev => { if (ev.target.id == "ask") ev.target.select() })
on("resize", () => document.querySelectorAll("[data-fit]").forEach(fit))
await document.fonts.load("800 100px Figtree"); document.querySelectorAll("[data-fit]").forEach(fit)
const lamp = () => tell("lamp", root.classList.contains("light") ? "light" : "dark")
addEventListener("lamp", lamp); lamp()
root.classList.add("live")
place()
const asked = new URLSearchParams(location.search).get("icon")
if (matchMedia("(prefers-reduced-motion:reduce)").matches) tell("clean"), awake = false; else wake()
if (asked) tell("arrive", asked)
const all = new Uint8Array(await (await fetch(base + "icons.txt" + mark)).arrayBuffer())
for (let at = 0; at < all.length;) { let to = all.indexOf(12, at); if (to < 0) to = all.length; feed(all.subarray(at, to), 0); at = to + 1; await new Promise(r => setTimeout(r, 24)) }
if (asked) tell("arrive", asked)
tell("ready")
root.classList.add("ready")
})()
