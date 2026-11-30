import { Check, ChevronDown } from 'lucide-react'
import { DropdownMenu as DropdownMenuPrimitive } from 'radix-ui'
import { Button } from '@/components/ui/button'
import { useTraduction } from '@/traduction'
import { cn } from '@/lib/utils'

const LANGUES = {
  fr: { code: 'FR', drapeau: '/flags/FR.png' },
  en: { code: 'US', drapeau: '/flags/US.png' },
}

const ORDRE = ['fr', 'en']

const classesDrapeau =
  'h-4 w-6 shrink-0 rounded-[3px] object-cover ring-1 ring-black/10 dark:ring-white/15'

export default function LanguageToggle() {
  const { langue, changerLangue, t } = useTraduction()
  const courante = LANGUES[langue] ?? LANGUES.fr
  const libelle = t('entete.changerLangue')

  return (
    <DropdownMenuPrimitive.Root>
      <DropdownMenuPrimitive.Trigger asChild>
        <Button
          type="button"
          variant="outline"
          aria-label={libelle}
          title={libelle}
          className="h-10 gap-1.5 rounded-xl border-border bg-card px-2 text-primary shadow-xs hover:bg-secondary/60 hover:text-primary-strong dark:bg-card dark:hover:bg-secondary/60"
        >
          <img src={courante.drapeau} alt="" className={classesDrapeau} />
          <span className="hidden text-[11px] font-bold tracking-wide uppercase sm:inline">
            {courante.code}
          </span>
          <ChevronDown size={14} className="opacity-60" aria-hidden="true" />
        </Button>
      </DropdownMenuPrimitive.Trigger>

      <DropdownMenuPrimitive.Portal>
        <DropdownMenuPrimitive.Content
          align="end"
          sideOffset={6}
          collisionPadding={8}
          className="z-50 min-w-(--radix-dropdown-menu-trigger-width) rounded-xl border border-border/80 bg-popover p-1.5 text-popover-foreground shadow-xl shadow-black/10 data-[state=closed]:animate-out data-[state=closed]:fade-out-0 data-[state=closed]:zoom-out-95 data-[state=open]:animate-in data-[state=open]:fade-in-0 data-[state=open]:zoom-in-95"
        >
          <DropdownMenuPrimitive.RadioGroup
            value={langue}
            onValueChange={changerLangue}
          >
            {ORDRE.map((code) => {
              const { drapeau } = LANGUES[code]
              const selectionnee = code === langue

              return (
                <DropdownMenuPrimitive.RadioItem
                  key={code}
                  value={code}
                  className={cn(
                    'flex cursor-pointer items-center gap-2.5 rounded-lg px-2.5 py-2 text-sm font-medium outline-none select-none transition-colors data-[highlighted]:bg-light-blue data-[highlighted]:text-primary-strong',
                    selectionnee ? 'text-primary-strong' : 'text-foreground/80',
                  )}
                >
                  <img src={drapeau} alt="" className={classesDrapeau} />
                  <span className="flex-1 truncate">{t(`langues.${code}`)}</span>
                  <span className="grid size-4 shrink-0 place-items-center">
                    {selectionnee && <Check size={14} aria-hidden="true" />}
                  </span>
                </DropdownMenuPrimitive.RadioItem>
              )
            })}
          </DropdownMenuPrimitive.RadioGroup>
        </DropdownMenuPrimitive.Content>
      </DropdownMenuPrimitive.Portal>
    </DropdownMenuPrimitive.Root>
  )
}
