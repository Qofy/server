import { writable } from 'svelte/store'

function getPath() {
  return window.location.pathname || '/'
}

export const path = writable(getPath())

export function navigate(to, { replace = false } = {}) {
  if (to === getPath()) return
  if (replace) history.replaceState({}, '', to)
  else history.pushState({}, '', to)
  path.set(to)
}

window.addEventListener('popstate', () => {
  path.set(getPath())
})

export default { path, navigate }
