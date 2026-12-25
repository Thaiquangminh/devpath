import ReactDOM from 'react-dom/client'
import { BrowserRouter } from 'react-router-dom'
import '@fontsource-variable/nunito'
import './styles/index.css'
import App from './app/App'
import { AuthGate } from './app/auth'
import { warmLinks } from './app/routes'

warmLinks()
if ('serviceWorker' in navigator && location.protocol !== 'file:') addEventListener('load', () => navigator.serviceWorker.register('/sw.js').catch(() => {}))

ReactDOM.createRoot(document.getElementById('root')!).render(<BrowserRouter><AuthGate><App /></AuthGate></BrowserRouter>)
