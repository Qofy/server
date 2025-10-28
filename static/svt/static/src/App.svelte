<script>
  import { path, navigate } from './lib/router'
  import { onMount } from 'svelte'
  import Home from './routes/Home.svelte'
  import Editor from './routes/Editor.svelte'
  import BottomPanel from './lib/BottomPanel.svelte'

  let current = '/'
  const unsubscribe = path.subscribe(p => current = p)

  onMount(()=>{
    // ensure current is initialized
    if (!current) {
      navigate(window.location.pathname || '/')
    }
  })
</script>

<style>
  :global(html,body,#app) { height:100%; margin:0 }
  .app-root { display:flex; flex-direction:column; height:100vh }
  header { padding:10px 12px; background:#0b1220; color:#fff }
  main { flex:1; position:relative; overflow:auto }
  .link { color:#9fb1ff; margin-right:12px; cursor:pointer; background:transparent; border:0; color: #9fb1ff; padding:6px 8px }
</style>

<div class="app-root">
  <header>
    <nav>
      <button class="link" on:click={() => navigate('/')}>Home</button>
      <button class="link" on:click={() => navigate('/editor')}>Editor</button>
    </nav>
  </header>
  <main>
    {#if current === '/' }
      <Home />
    {:else if current === '/editor'}
      <Editor />
    {:else}
      <Home />
    {/if}
  </main>

  <BottomPanel />
</div>
