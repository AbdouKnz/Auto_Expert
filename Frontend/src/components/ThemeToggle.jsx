import { Moon, Sun } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { useTraduction } from '@/traduction'

export default function ThemeToggle({ sombre, onBasculer }) {
  const { t } = useTraduction()
  const libelle = t(sombre ? 'entete.themeClair' : 'entete.themeSombre')

  return (
    <Button
      type="button"
      variant="outline"
      size="icon"
      onClick={onBasculer}
      aria-pressed={sombre}
      aria-label={libelle}
      title={libelle}
      className="size-10 rounded-xl border-border bg-card text-primary shadow-xs hover:bg-secondary/60 hover:text-primary-strong dark:bg-card dark:hover:bg-secondary/60"
    >
      {sombre ? (
        <Sun size={18} aria-hidden="true" />
      ) : (
        <Moon size={18} aria-hidden="true" />
      )}
    </Button>
  )
}
