import {
  AlertTriangle,
  Bell,
  CircleCheck,
  Loader2,
  PanelLeft,
  Stethoscope,
} from 'lucide-react'
import { AnimatedSidebarTrigger } from '@/components/ui/animated-sidebar'
import { Badge } from '@/components/ui/badge'
import LanguageToggle from '@/components/LanguageToggle.jsx'
import ThemeToggle from '@/components/ThemeToggle.jsx'
import { useTraduction } from '@/traduction'
import { cn } from '@/lib/utils'

const ETATS = {
  operationnel: {
    classes: 'border-success/30 bg-success/10 text-sev-faible-texte',
    icone: CircleCheck,
  },
  chargement: {
    classes: 'border-warning/40 bg-warning/10 text-sev-elevee-texte',
    icone: null,
  },
  indisponible: {
    classes: 'border-destructive/30 bg-destructive/10 text-sev-critique-texte',
    icone: AlertTriangle,
  },
}

export default function Header({
  titre,
  description,
  statut,
  sombre,
  onBasculerTheme,
  icone: Icone = Stethoscope,
}) {
  const { t } = useTraduction()
  const etat = ETATS[statut] ?? ETATS.chargement
  const IconeEtat = etat.icone
  const libelleStatut = t(`entete.statuts.${statut}`, {}, statut)
  const libelleCourt = t(`entete.statutsCourts.${statut}`, {}, statut)

  return (
    <header className="sticky top-0 z-20 border-b border-border bg-card/90 backdrop-blur-md">
      <div className="mx-auto flex w-full max-w-[1200px] flex-wrap items-center gap-3 px-4 py-3 sm:px-6 sm:py-4 lg:px-8">
        <AnimatedSidebarTrigger
          aria-label={t('entete.ouvrirMenu')}
          aria-controls="sidebar-navigation"
          className="text-muted-foreground transition-colors hover:bg-muted hover:text-foreground"
        >
          <PanelLeft className="size-5" aria-hidden="true" />
        </AnimatedSidebarTrigger>

        <span
          className="hidden size-12 shrink-0 place-items-center rounded-2xl bg-primary text-white shadow-md shadow-black/20 lg:grid lg:size-14"
          aria-hidden="true"
        >
          <Icone size={24} />
        </span>

        <div className="min-w-0 flex-1">
          <h1 className="line-clamp-2 text-xl leading-snug font-semibold tracking-tight text-foreground lg:line-clamp-none lg:truncate lg:text-[28px]">
            {titre}
          </h1>
          <p className="hidden truncate text-sm text-muted-foreground lg:block">
            {description}
          </p>
        </div>

        <div className="flex shrink-0 items-center gap-2 max-sm:basis-full max-sm:justify-end">
          <Badge
            variant="outline"
            role="status"
            className={cn(
              'gap-1.5 rounded-full border px-3 py-1.5 text-xs font-semibold',
              etat.classes,
            )}
          >
            {IconeEtat ? (
              <IconeEtat size={14} aria-hidden="true" />
            ) : (
              <Loader2 size={14} className="animate-spin" aria-hidden="true" />
            )}
            <span className="hidden lg:inline">{libelleStatut}</span>
            <span className="lg:hidden">{libelleCourt}</span>
          </Badge>

          <LanguageToggle />

          <ThemeToggle sombre={sombre} onBasculer={onBasculerTheme} />

          <span
            className="relative hidden size-10 place-items-center rounded-xl border border-border bg-card text-primary shadow-xs lg:grid"
            aria-hidden="true"
          >
            <Bell size={18} />
            <span className="absolute top-2.5 right-2.5 size-1.5 rounded-full bg-primary ring-2 ring-card" />
          </span>
        </div>
      </div>
    </header>
  )
}
