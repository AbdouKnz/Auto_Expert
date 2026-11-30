import {
  BookOpen,
  History,
  LayoutDashboard,
  Settings,
  Stethoscope,
  X,
} from 'lucide-react'
import {
  AnimatedSidebar,
  AnimatedSidebarClose,
  AnimatedSidebarContent,
  AnimatedSidebarGroup,
  AnimatedSidebarGroupContent,
  AnimatedSidebarGroupLabel,
  AnimatedSidebarHeader,
  AnimatedSidebarMenu,
  AnimatedSidebarMenuButton,
  AnimatedSidebarMenuItem,
  AnimatedSidebarRail,
} from '@/components/ui/animated-sidebar'
import { Badge } from '@/components/ui/badge'
import { cn } from '@/lib/utils'
import { useTraduction } from '@/traduction'
import imageSidebar from '@/assets/sidebar-car.jpg'
import imageSidebarClair from '@/assets/SideBarCar_LightMode.webp'

const GROUPES = [
  {
    code: 'pilotage',
    entrees: [
      {
        code: 'tableau',
        icone: LayoutDashboard,
        disponible: false,
      },
      {
        code: 'diagnostic',
        icone: Stethoscope,
        disponible: true,
      },
      {
        code: 'historique',
        icone: History,
        disponible: false,
      },
    ],
  },
  {
    code: 'ressources',
    entrees: [
      {
        code: 'connaissances',
        icone: BookOpen,
        disponible: false,
      },
      {
        code: 'parametres',
        icone: Settings,
        disponible: false,
      },
    ],
  },
]

const CLASSE_IMAGE_FOND =
  'absolute inset-x-0 bottom-0 h-auto w-full object-contain object-bottom [mask-image:linear-gradient(to_bottom,transparent_0%,black_28%)]'

function FondSidebar() {
  return (
    <div
      className="pointer-events-none absolute inset-0 z-0 overflow-hidden transition-opacity duration-300 group-data-[state=collapsed]/sidebar:opacity-35"
      aria-hidden="true"
    >
      {/* La photo s'affiche en entier en largeur au bas de la barre et se fond vers le haut. */}
      <img
        src={imageSidebarClair}
        alt=""
        decoding="async"
        className={cn(CLASSE_IMAGE_FOND, 'dark:hidden')}
      />
      <img
        src={imageSidebar}
        alt=""
        decoding="async"
        className={cn(CLASSE_IMAGE_FOND, 'hidden dark:block')}
      />
    </div>
  )
}

export default function Sidebar() {
  const { t } = useTraduction()

  return (
    <AnimatedSidebar
      id="sidebar-navigation"
      ariaLabel={t('navigation.application')}
      collapsible="icon"
      className="border-sidebar-border bg-sidebar text-sidebar-foreground"
      panelClassName="border-sidebar-border bg-sidebar text-sidebar-foreground"
    >
      <FondSidebar />

      <AnimatedSidebarHeader className="group-data-[state=collapsed]/sidebar:px-1.5 relative z-10 border-b border-sidebar-border p-3 pb-2.5">
        <div className="group-data-[state=collapsed]/sidebar:px-0 flex min-h-11 items-center gap-3 overflow-hidden px-2">
          <img
            src="/Logo.png"
            alt=""
            width={48}
            height={48}
            decoding="async"
            className="size-12 shrink-0 rounded-lg object-contain ring-1 ring-sidebar-foreground/15"
          />
          <span className="truncate text-base font-semibold tracking-tight text-sidebar-foreground group-data-[state=collapsed]/sidebar:hidden">
            Auto Expert
          </span>
          <AnimatedSidebarClose
            aria-label={t('navigation.fermer')}
            className="ml-auto text-sidebar-foreground/70 hover:bg-sidebar-foreground/10 hover:text-sidebar-foreground md:hidden"
          >
            <X className="size-4" aria-hidden="true" />
          </AnimatedSidebarClose>
        </div>
      </AnimatedSidebarHeader>

      <AnimatedSidebarContent className="relative z-10 px-2 pt-2">
        {GROUPES.map(({ code: codeGroupe, entrees }, indexGroupe) => (
          <AnimatedSidebarGroup
            key={codeGroupe}
            className={indexGroupe > 0 ? 'border-t border-sidebar-foreground/10 pt-3' : undefined}
          >
            <AnimatedSidebarGroupLabel className="text-sidebar-foreground/65">
              {t(`navigation.groupes.${codeGroupe}`)}
            </AnimatedSidebarGroupLabel>
            <AnimatedSidebarGroupContent>
              <AnimatedSidebarMenu pillClassName="rounded-xl bg-sidebar-foreground/10">
                {entrees.map(({ code, icone: Icone, disponible }) => {
                  const actif = code === 'diagnostic'
                  const libelle = t(`navigation.entrees.${code}`)

                  return (
                    <AnimatedSidebarMenuItem key={code}>
                      <AnimatedSidebarMenuButton
                        isActive={actif}
                        disabled={!disponible}
                        icon={<Icone className="size-4" />}
                        activeClassName="bg-sidebar-accent text-sidebar-accent-foreground shadow-[inset_0_0_0_1px_rgba(220,38,38,0.45)]"
                        className={cn(
                          'text-sidebar-foreground/75 hover:text-sidebar-foreground focus-visible:bg-sidebar-foreground/10',
                          actif && 'text-sidebar-accent-foreground',
                        )}
                        badge={
                          !disponible ? (
                            <Badge
                              variant="outline"
                              className="border-sidebar-foreground/20 bg-sidebar-foreground/5 px-1.5 py-0 text-[9.5px] font-semibold tracking-wide text-sidebar-foreground/75 uppercase"
                            >
                              {t('commun.bientot')}
                            </Badge>
                          ) : undefined
                        }
                      >
                        {libelle}
                      </AnimatedSidebarMenuButton>
                    </AnimatedSidebarMenuItem>
                  )
                })}
              </AnimatedSidebarMenu>
            </AnimatedSidebarGroupContent>
          </AnimatedSidebarGroup>
        ))}
      </AnimatedSidebarContent>

      <AnimatedSidebarRail />
    </AnimatedSidebar>
  )
}
