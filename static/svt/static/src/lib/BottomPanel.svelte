<script>
  import { createEventDispatcher, onMount } from 'svelte'

  export let initialHeight = 160
  let height = initialHeight
  let dragging = false
  let startY = 0
  let startH = initialHeight

  function onMouseDown(e) {
    dragging = true
    startY = e.clientY
    startH = height
    window.addEventListener('mousemove', onMouseMove)
    window.addEventListener('mouseup', onMouseUp)
  }

  function onMouseMove(e) {
    if (!dragging) return
    const dy = startY - e.clientY
    height = Math.max(50, startH + dy)
  }

  function onMouseUp() {
    dragging = false
    window.removeEventListener('mousemove', onMouseMove)
    window.removeEventListener('mouseup', onMouseUp)
  }

  const tabs = ['Problems', 'Output', 'Terminal']
  let active = 0

  // keyboard handlers for tabs (left/right/home/end)
  function onTabKeydown(e, i) {
    if (e.key === 'ArrowRight') {
      e.preventDefault();
      active = (i + 1) % tabs.length;
      focusTab(active);
    } else if (e.key === 'ArrowLeft') {
      e.preventDefault();
      active = (i - 1 + tabs.length) % tabs.length;
      focusTab(active);
    } else if (e.key === 'Home') {
      e.preventDefault();
      active = 0; focusTab(0);
    } else if (e.key === 'End') {
      e.preventDefault();
      active = tabs.length - 1; focusTab(active);
    }
  }

  function focusTab(i) {
    const id = `bp-tab-${i}`;
    const el = document.getElementById(id);
    if (el) el.focus();
  }

  // keyboard support for dragbar (ArrowUp/ArrowDown to resize)
  function onDragbarKeydown(e) {
    if (e.key === 'ArrowUp') {
      e.preventDefault();
      height = Math.max(50, height + 10);
    } else if (e.key === 'ArrowDown') {
      e.preventDefault();
      height = Math.max(50, height - 10);
    }
  }
</script>

<style>
  .bottom-panel {
    position: fixed;
    left: 0;
    right: 0;
    bottom: 0;
    background: var(--panel-bg, #1e1e1e);
    color: var(--panel-fg, #ddd);
    border-top: 1px solid rgba(255,255,255,0.04);
    display: flex;
    flex-direction: column;
    font-family: system-ui, -apple-system, Segoe UI, Roboto, 'Helvetica Neue', Arial;
    z-index: 50;
  }
  .dragbar {
    height: 6px;
    cursor: ns-resize;
    background: linear-gradient(90deg, rgba(255,255,255,0.02), rgba(255,255,255,0.01));
    outline: none;
    border: none;
    width: 100%;
    padding: 0;
  }
  .tabs {
    display:flex;
    gap:8px;
    padding:6px 8px;
    background: rgba(0,0,0,0.06);
    border-bottom: 1px solid rgba(255,255,255,0.02);
  }
  .tab { padding:6px 10px; border-radius:4px; cursor:pointer; background: transparent; color: inherit; border: none }
  .tab:focus { box-shadow: 0 0 0 2px rgba(100,150,255,0.2); }
  .tab.active { background: rgba(255,255,255,0.03); color: #fff }
  .content { padding:10px; overflow:auto; flex:1; }
</style>

<div class="bottom-panel" style="height: {height}px" aria-hidden={false}>
  <button type="button" class="dragbar" aria-label="Resize panel" on:mousedown={onMouseDown} on:keydown={onDragbarKeydown} title="Resize panel (use mouse or Up/Down keys)"></button>

  <div class="tabs" role="tablist" aria-label="Panel Tabs">
    {#each tabs as t, i}
      <button id={"bp-tab-" + i} class="tab {i===active? 'active':''}" role="tab" aria-selected={i===active} tabindex={i===active?0:-1} on:click={()=> active = i} on:keydown={(e)=>onTabKeydown(e,i)} aria-controls={"bp-panel-" + i}>{t}</button>
    {/each}
  </div>

  <div class="content">
    {#each tabs as t, i}
      <div id={"bp-panel-" + i} role="tabpanel" aria-labelledby={"bp-tab-" + i} hidden={i!==active}>
        {#if i === 0}
          <div><strong>Problems</strong><p>No problems found.</p></div>
        {:else if i === 1}
          <div><strong>Output</strong><pre>Build output and logs will appear here.</pre></div>
        {:else}
          <div><strong>Terminal</strong><p>Terminal placeholder. Integrate a terminal emulator later.</p></div>
        {/if}
      </div>
    {/each}
  </div>
</div>
