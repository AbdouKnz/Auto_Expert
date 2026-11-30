import { Loader2 } from 'lucide-react'

export default function LoadingState({ texte = 'Chargement en cours…' }) {
  return (
    <div
      className="flex items-center justify-center gap-3 px-4 py-4 text-sm text-muted-foreground"
      role="status"
      aria-live="polite"
    >
      <Loader2
        size={16}
        className="animate-spin text-primary"
        aria-hidden="true"
      />
      <span>{texte}</span>
    </div>
  )
}
