<script>
  import { onMount } from 'svelte'
  let content = `// editor placeholder\nfunction hello(){\n  console.log('hello world')\n}`
  onMount(()=>{
    // future: wire a real code editor like monaco or codemirror
  })
</script>

<div class="editor-root">
  <div class="editor-area">
    <textarea bind:value={content}></textarea>
  </div>
</div>

<style>
  .editor-root { height:100%; display:flex; flex-direction:column }
  .editor-area { flex:1; padding:8px }
  textarea { width:100%; height:100%; background:#0f1720; color:#d1d5db; border:0; padding:12px; font-family:monospace }
</style>
