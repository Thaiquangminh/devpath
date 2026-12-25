/** localStorage giả cho Node, đủ cho lib/own.ts. */
export class MemoryStorage {
  private map = new Map<string, string>()
  get length() { return this.map.size }
  key(i: number) { return [...this.map.keys()][i] ?? null }
  getItem(k: string) { return this.map.get(k) ?? null }
  setItem(k: string, v: string) { this.map.set(k, String(v)) }
  removeItem(k: string) { this.map.delete(k) }
  keys() { return [...this.map.keys()] }
}
export function useMemoryStorage() {
  const store = new MemoryStorage()
  Object.defineProperty(globalThis, 'localStorage', { value: store, configurable: true, writable: true })
  return store
}
