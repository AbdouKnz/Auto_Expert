import '@fontsource-variable/inter'
import React from 'react'
import { createRoot } from 'react-dom/client'
import App from './App.jsx'
import { TraductionProvider } from './traduction/index.jsx'
import './index.css'

createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <TraductionProvider>
      <App />
    </TraductionProvider>
  </React.StrictMode>,
)
