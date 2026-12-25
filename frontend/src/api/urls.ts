export const urls = {
  topics: '/topics',
  topic: (t: string) => `/topics/${t}`,
  day: (t: string, d: string) => `/topics/${t}/days/${d}`,
  library: '/library',
  stats: () => `/stats?offset=${new Date().getTimezoneOffset()}`,
  notes: '/notes',
}
