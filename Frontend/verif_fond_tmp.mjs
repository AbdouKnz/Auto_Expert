import fs from 'node:fs'
import zlib from 'node:zlib'

const HOST = 'http://127.0.0.1:9228'
const OUT = '.captures'
fs.mkdirSync(OUT, { recursive: true })

function decodePng(buf) {
  let pos = 8
  let width = 0
  let height = 0
  let colorType = 0
  const idat = []
  while (pos < buf.length) {
    const len = buf.readUInt32BE(pos)
    const type = buf.toString('ascii', pos + 4, pos + 8)
    const data = buf.subarray(pos + 8, pos + 8 + len)
    if (type === 'IHDR') {
      width = data.readUInt32BE(0)
      height = data.readUInt32BE(4)
      colorType = data[9]
    } else if (type === 'IDAT') idat.push(data)
    else if (type === 'IEND') break
    pos += 12 + len
  }
  const channels = colorType === 6 ? 4 : colorType === 2 ? 3 : colorType === 4 ? 2 : 1
  const raw = zlib.inflateSync(Buffer.concat(idat))
  const stride = width * channels
  const out = Buffer.alloc(height * stride)
  let rp = 0
  for (let y = 0; y < height; y++) {
    const filter = raw[rp++]
    const line = raw.subarray(rp, rp + stride)
    rp += stride
    const prev = y > 0 ? out.subarray((y - 1) * stride, y * stride) : Buffer.alloc(stride)
    const cur = out.subarray(y * stride, (y + 1) * stride)
    for (let x = 0; x < stride; x++) {
      const a = x >= channels ? cur[x - channels] : 0
      const b = prev[x]
      const c = x >= channels ? prev[x - channels] : 0
      let v = line[x]
      if (filter === 1) v = (v + a) & 255
      else if (filter === 2) v = (v + b) & 255
      else if (filter === 3) v = (v + ((a + b) >> 1)) & 255
      else if (filter === 4) {
        const p = a + b - c
        const pa = Math.abs(p - a)
        const pb = Math.abs(p - b)
        const pc = Math.abs(p - c)
        v = (v + (pa <= pb && pa <= pc ? a : pb <= pc ? b : c)) & 255
      }
      cur[x] = v
    }
  }
  return { width, height, channels, data: out }
}

const px = (img, x, y) => {
  const cx = Math.max(0, Math.min(img.width - 1, Math.round(x)))
  const cy = Math.max(0, Math.min(img.height - 1, Math.round(y)))
  const i = cy * img.width * img.channels + cx * img.channels
  return [img.data[i], img.data[i + 1], img.data[i + 2]]
}
const lin = (c) => {
  const s = c / 255
  return s <= 0.03928 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4
}
const lum = ([r, g, b]) => 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
const ratio = (a, b) => {
  const [l1, l2] = [lum(a), lum(b)].sort((x, y) => y - x)
  return (l1 + 0.05) / (l2 + 0.05)
}
const over = (fg, alpha, bg) => fg.map((c, i) => Math.round(c * alpha + bg[i] * (1 - alpha)))
const hex = ([r, g, b]) => '#' + [r, g, b].map((c) => c.toString(16).padStart(2, '0')).join('')
const sleep = (ms) => new Promise((r) => setTimeout(r, ms))

async function connect() {
  const list = await (await fetch(HOST + '/json/list')).json()
  const page = list.find((t) => t.type === 'page')
  const ws = new WebSocket(page.webSocketDebuggerUrl)
  await new Promise((res, rej) => {
    ws.addEventListener('open', res, { once: true })
    ws.addEventListener('error', rej, { once: true })
  })
  let id = 0
  const pending = new Map()
  ws.addEventListener('message', (ev) => {
    const m = JSON.parse(ev.data)
    if (m.id && pending.has(m.id)) {
      const { resolve, reject } = pending.get(m.id)
      pending.delete(m.id)
      m.error ? reject(new Error(JSON.stringify(m.error))) : resolve(m.result)
    }
  })
  const send = (method, params = {}) =>
    new Promise((resolve, reject) => {
      const mid = ++id
      pending.set(mid, { resolve, reject })
      ws.send(JSON.stringify({ id: mid, method, params }))
    })
  return { send, close: () => ws.close() }
}

const METRIQUE = `(() => {
  const root = [...document.querySelectorAll('aside[data-slot="sidebar"], [data-mobile="true"]')]
    .find((el) => el.getBoundingClientRect().width > 0);
  if (!root) return { error: 'sidebar introuvable' };
  const r = root.getBoundingClientRect();
  const img = root.querySelector('img[decoding="async"]');
  const ir = img.getBoundingClientRect();
  const ci = getComputedStyle(img);
  const fond = root.querySelector('[aria-hidden="true"]');
  const masque = [...(fond ? fond.querySelectorAll('div') : [])].map((d) => {
    const b = d.getBoundingClientRect();
    return { h: Math.round(b.height), y: Math.round(b.y), bg: getComputedStyle(d).backgroundColor, img: getComputedStyle(d).backgroundImage.slice(0, 60) };
  });
  const rects = (els) => els.map((el) => {
    const b = el.getBoundingClientRect();
    return { x: b.x, y: b.y, w: b.width, h: b.height, text: (el.textContent || '').trim().slice(0, 22) };
  }).filter((b) => b.w > 0 && b.h > 0);
  return {
    theme: document.documentElement.classList.contains('dark') ? 'dark' : 'light',
    root: { x: r.x, y: r.y, w: Math.round(r.width), h: Math.round(r.height) },
    img: { x: ir.x, y: ir.y, w: ir.width, h: ir.height, natural: [img.naturalWidth, img.naturalHeight] },
    style: { opacity: ci.opacity, filter: ci.filter, blend: ci.mixBlendMode, objectPosition: ci.objectPosition },
    masque,
    groups: rects([...root.querySelectorAll('[data-slot="sidebar-group-label"]')]),
    items: rects([...root.querySelectorAll('[data-slot="sidebar-menu"] button')]),
    actif: rects([...root.querySelectorAll('[aria-current="page"]')])[0] || null,
    scrollWidth: document.documentElement.scrollWidth,
    viewport: [innerWidth, innerHeight],
    sidebarBg: getComputedStyle(root).backgroundColor,
  };
})()`

const ATTENDU = `(async () => {
  const root = [...document.querySelectorAll('aside[data-slot="sidebar"], [data-mobile="true"]')]
    .find((el) => el.getBoundingClientRect().width > 0);
  const img = root.querySelector('img[decoding="async"]');
  const r = img.getBoundingClientRect();
  const iw = img.naturalWidth, ih = img.naturalHeight;
  const scale = Math.max(r.width / iw, r.height / ih);
  const dw = iw * scale, dh = ih * scale;
  const ox = (dw - r.width) * 0.72;
  const oy = (dh - r.height) * 1;
  const c = document.createElement('canvas');
  c.width = Math.round(r.width); c.height = Math.round(r.height);
  const ctx = c.getContext('2d');
  ctx.drawImage(img, -ox, -oy, dw, dh);
  const pts = [[0.25, 0.78], [0.55, 0.86], [0.75, 0.93], [0.5, 0.97]];
  return pts.map(([fx, fy]) => {
    const d = ctx.getImageData(Math.round(fx * c.width), Math.round(fy * c.height), 1, 1).data;
    return [d[0], d[1], d[2]];
  });
})()`

const cdp = await connect()
await cdp.send('Page.enable')
await cdp.send('Runtime.enable')

async function charger(theme, width, height) {
  for (let essai = 0; essai < 3; essai++) {
    await cdp.send('Emulation.setDeviceMetricsOverride', {
      width,
      height,
      deviceScaleFactor: 1,
      mobile: false,
    })
    await cdp.send('Runtime.evaluate', {
      expression: `localStorage.setItem('autoexpert-theme', '${theme}')`,
    })
    await cdp.send('Page.navigate', { url: 'http://127.0.0.1:5173/' })
    await sleep(2600)
    const ok = await cdp.send('Runtime.evaluate', {
      expression: `document.documentElement.classList.contains('dark') === ${theme === 'dark'}`,
      returnByValue: true,
    })
    if (ok.result.value) return
    await cdp.send('Page.reload')
    await sleep(2400)
  }
  throw new Error('thème ' + theme + ' non appliqué')
}

async function scene(theme, label, width, height, action) {
  await cdp.send('Emulation.setDeviceMetricsOverride', {
    width,
    height,
    deviceScaleFactor: 1,
    mobile: false,
  })
  await sleep(300)
  if (action) {
    await cdp.send('Runtime.evaluate', { expression: action, awaitPromise: true })
    await sleep(900)
  }
  const m = await cdp.send('Runtime.evaluate', {
    expression: METRIQUE,
    returnByValue: true,
    awaitPromise: true,
  })
  const info = m.result.value
  const a = await cdp.send('Runtime.evaluate', {
    expression: ATTENDU,
    returnByValue: true,
    awaitPromise: true,
  })
  const attendus = a.result.value
  const shot = await cdp.send('Page.captureScreenshot', { format: 'png' })
  const buf = Buffer.from(shot.data, 'base64')
  fs.writeFileSync(`${OUT}/${label}.png`, buf)
  const png = decodePng(buf)
  const fg = theme === 'dark' ? [250, 250, 250] : [24, 24, 27]
  const points = [[0.25, 0.78], [0.55, 0.86], [0.75, 0.93], [0.5, 0.97]]

  const fidelite = points.map(([fx, fy], i) => {
    const mesure = px(png, info.img.x + fx * info.img.w, info.img.y + fy * info.img.h)
    const attendu = attendus[i]
    const ecart = Math.max(...mesure.map((c, k) => Math.abs(c - attendu[k])))
    return { at: `${fx}/${fy}`, attendu: hex(attendu), mesure: hex(mesure), ecart }
  })

  // Balayage vertical 300 -> 600 px : plus grand saut entre deux lignes voisines.
  const colonneX = info.root.x + info.root.w * 0.92
  let sautMax = 0
  let sautAt = null
  for (let y = 300; y < Math.min(600, info.root.h - 1); y++) {
    const a1 = px(png, colonneX, y)
    const a2 = px(png, colonneX, y + 1)
    const d = Math.max(...a1.map((c, k) => Math.abs(c - a2[k])))
    if (d > sautMax) {
      sautMax = d
      sautAt = y
    }
  }

  return {
    label,
    theme,
    style: info.style,
    masque: info.masque,
    sidebarBg: info.sidebarBg,
    debordement: info.scrollWidth > info.viewport[0],
    fidelite,
    ecartMax: Math.max(...fidelite.map((f) => f.ecart)),
    sautMax,
    sautAt,
    contrasteMin: +Math.min(
      ...[...info.groups, ...info.items].map((r) => {
        const bgX = Math.min(info.root.x + info.root.w - 6, r.x + r.w + 4)
        const bg = px(png, bgX, r.y + r.h / 2)
        const actif = info.actif && Math.abs(info.actif.y - r.y) < 2
        const alpha = info.groups.includes(r) ? 0.65 : 0.75
        return actif
          ? ratio([255, 255, 255], px(png, r.x + 34, r.y + r.h / 2))
          : ratio(over(fg, alpha, bg), bg)
      }),
    ).toFixed(2),
  }
}

const RAIL = `(() => { const b = [...document.querySelectorAll('button')].find((x) => x.title === 'Toggle sidebar'); if (b) b.click(); return !!b; })()`
const TIROIR = `(() => { const b = document.querySelector('[data-slot="sidebar-trigger"]'); if (b) b.click(); return !!b; })()`

const rapports = []
await charger('dark', 1440, 900)
rapports.push(await scene('dark', 'sombre-1440x900', 1440, 900, null))
await charger('dark', 390, 844)
rapports.push(await scene('dark', 'sombre-390-tiroir', 390, 844, TIROIR))
await charger('light', 1440, 900)
rapports.push(await scene('light', 'clair-1440x900', 1440, 900, null))
await charger('light', 1440, 700)
rapports.push(await scene('light', 'clair-1440x700', 1440, 700, null))
await charger('light', 1440, 900)
rapports.push(await scene('light', 'clair-1440-replie', 1440, 900, RAIL))

console.log(JSON.stringify(rapports, null, 1))
cdp.close()
