import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import { fileURLToPath } from 'node:url'
export default defineConfig({
  plugins: [react()],
  // Trùng với "paths" trong tsconfig.json
  resolve: { alias: { '@': fileURLToPath(new URL('./src', import.meta.url)) } },
  // PGlite tự tìm file .wasm và .data nằm cạnh nó, gói lại từ trước sẽ làm mất đường dẫn
  optimizeDeps: { exclude: ['@electric-sql/pglite'] },
  worker: { format: 'es' },
  server: {
    port: 5173,
    // ws: kết nối /api/live. Giữ nguyên Host vì server so nó với Origin khi mở WebSocket
    proxy: { '/api': { target: process.env.API_URL ?? 'http://localhost:5080', ws: true, changeOrigin: false } },
  },
})
