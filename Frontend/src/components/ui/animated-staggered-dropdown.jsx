import { useEffect, useMemo, useRef, useState } from 'react'
import { motion, useReducedMotion } from 'framer-motion'
import { Check, ChevronDown } from 'lucide-react'
import { Popover as PopoverPrimitive } from 'radix-ui'
import { useTraduction } from '@/traduction'
import { cn } from '@/lib/utils'

const panelTransition = { duration: 0.18, ease: [0.22, 1, 0.36, 1] }

const itemVariants = {
  open: {
    opacity: 1,
    y: 0,
    transition: { when: 'beforeChildren', duration: 0.15, ease: 'easeOut' },
  },
  closed: {
    opacity: 0,
    y: -12,
    transition: { when: 'afterChildren', duration: 0.12, ease: 'easeIn' },
  },
}

const actionIconVariants = {
  open: { scale: 1, y: 0 },
  closed: { scale: 0, y: -6 },
}

function normaliser(texte) {
  return texte
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
}

export default function StaggeredDropdown({
  id,
  value,
  options = [],
  placeholder,
  onValueChange,
  disabled = false,
  icone: Icone,
  className,
  'aria-invalid': ariaInvalid,
  'aria-describedby': ariaDescribedBy,
}) {
  const { t } = useTraduction()
  const textePlaceholder = placeholder ?? t('vehicule.placeholders.option')
  const [open, setOpen] = useState(false)
  const [activeIndex, setActiveIndex] = useState(-1)
  const listRef = useRef(null)
  const typeahead = useRef({ buffer: '', at: 0 })
  const reducedMotion = useReducedMotion()

  const listboxId = `${id}-listbox`
  const optionId = (index) => `${id}-option-${index}`
  const optionsNormalisees = useMemo(
    () =>
      options.map((option) =>
        typeof option === 'string'
          ? { value: option, label: option }
          : option,
      ),
    [options],
  )
  const optionSelectionnee = optionsNormalisees.find(
    (option) => option.value === value,
  )

  // Cascade plafonnée : la dernière option démarre au plus tard à 120 ms,
  // donc les 37 années sont entièrement affichées en ~270 ms.
  const stagger = useMemo(
    () => Math.min(0.045, 0.12 / Math.max(optionsNormalisees.length - 1, 1)),
    [optionsNormalisees.length],
  )

  const panelVariants = useMemo(
    () => ({
      open: {
        transition: { when: 'beforeChildren', staggerChildren: stagger },
      },
      closed: {
        transition: { when: 'afterChildren', staggerChildren: stagger },
      },
    }),
    [stagger],
  )

  useEffect(() => {
    if (!open || activeIndex < 0) return
    listRef.current
      ?.querySelector('[data-active="true"]')
      ?.scrollIntoView({ block: 'nearest' })
  }, [open, activeIndex])

  function gererOuverture(suivant) {
    if (!suivant) {
      setOpen(false)
      return
    }
    const index = optionsNormalisees.findIndex((option) => option.value === value)
    setActiveIndex(index)
    setOpen(true)
  }

  function choisir(option) {
    onValueChange?.(option)
    setOpen(false)
  }

  function gererToucheListe(event) {
    const dernier = optionsNormalisees.length - 1
    if (dernier < 0) return

    switch (event.key) {
      case 'ArrowDown':
        event.preventDefault()
        setActiveIndex((index) => (index >= dernier ? 0 : index + 1))
        return
      case 'ArrowUp':
        event.preventDefault()
        setActiveIndex((index) => (index <= 0 ? dernier : index - 1))
        return
      case 'Home':
        event.preventDefault()
        setActiveIndex(0)
        return
      case 'End':
        event.preventDefault()
        setActiveIndex(dernier)
        return
      case 'Enter':
      case ' ': {
        event.preventDefault()
        const option = optionsNormalisees[activeIndex]
        if (option !== undefined) choisir(option.value)
        return
      }
      case 'Escape':
        event.preventDefault()
        setOpen(false)
        return
      case 'Tab':
        setOpen(false)
        return
      default:
        break
    }

    if (event.key.length !== 1 || !/\S/.test(event.key)) return

    // Recherche par première lettre, accents ignorés.
    event.preventDefault()
    const maintenant = Date.now()
    const etat = typeahead.current
    const buffer = maintenant - etat.at > 800 ? event.key : etat.buffer + event.key
    typeahead.current = { buffer, at: maintenant }

    const recherche = normaliser(buffer)
    const depart = activeIndex + 1
    const ordre = optionsNormalisees.map((_, index) =>
      (depart + index) % optionsNormalisees.length,
    )
    const trouve = ordre.find((index) =>
      normaliser(optionsNormalisees[index].label).startsWith(recherche),
    )
    if (trouve !== undefined) setActiveIndex(trouve)
  }

  function gererToucheTrigger(event) {
    if (disabled) return
    if (event.key !== 'ArrowDown' && event.key !== 'ArrowUp') return
    event.preventDefault()
    if (open) return
    gererOuverture(true)
  }

  return (
    <PopoverPrimitive.Root open={open} onOpenChange={gererOuverture}>
      <PopoverPrimitive.Trigger asChild>
        <button
          type="button"
          id={id}
          role="combobox"
          aria-haspopup="listbox"
          aria-expanded={open}
          aria-controls={listboxId}
          aria-invalid={ariaInvalid || undefined}
          aria-describedby={ariaDescribedBy}
          disabled={disabled}
          onKeyDown={gererToucheTrigger}
          data-slot="staggered-dropdown"
          className={cn(
            'flex h-11 w-full items-center gap-2 rounded-xl border border-input bg-card px-3 py-2 text-sm whitespace-nowrap shadow-xs transition-[color,box-shadow,border-color,background-color] outline-none hover:border-primary/40 hover:bg-light-blue/30 focus-visible:border-ring focus-visible:ring-[3px] focus-visible:ring-ring/20 disabled:cursor-not-allowed disabled:opacity-50 aria-invalid:border-destructive aria-invalid:ring-destructive/20 dark:bg-input/30 dark:aria-invalid:ring-destructive/40',
            className,
          )}
        >
          {Icone && (
            <Icone
              size={16}
              className="shrink-0 text-primary/70"
              aria-hidden="true"
            />
          )}
          <span
            className={cn(
              'min-w-0 flex-1 line-clamp-1 text-left',
              value ? 'text-foreground' : 'text-muted-foreground',
            )}
          >
            {value || placeholder}
          </span>
          <motion.span
            aria-hidden="true"
            className="shrink-0 opacity-50"
            animate={reducedMotion ? undefined : { rotate: open ? 180 : 0 }}
            transition={panelTransition}
          >
            <ChevronDown className="size-4" />
          </motion.span>
        </button>
      </PopoverPrimitive.Trigger>

      <PopoverPrimitive.Portal>
        <PopoverPrimitive.Content
          data-slot="staggered-dropdown-content"
          side="bottom"
          align="start"
          sideOffset={6}
          collisionPadding={8}
          className="z-50 w-(--radix-popover-trigger-width) border-0 bg-transparent p-0 shadow-none outline-none"
          onOpenAutoFocus={(event) => {
            event.preventDefault()
            listRef.current?.focus()
          }}
        >
          <motion.div
            initial={reducedMotion ? false : { scaleY: 0, opacity: 0 }}
            animate={{ scaleY: 1, opacity: 1 }}
            transition={reducedMotion ? { duration: 0 } : panelTransition}
            style={{ transformOrigin: 'top' }}
            className="max-h-72 overflow-y-auto rounded-xl border border-border/80 bg-popover p-1.5 text-popover-foreground shadow-xl shadow-black/10"
          >
            <motion.ul
              ref={listRef}
              id={listboxId}
              role="listbox"
              tabIndex={-1}
              aria-label={placeholder}
              aria-activedescendant={
                activeIndex >= 0 ? optionId(activeIndex) : undefined
              }
              onKeyDown={gererToucheListe}
              variants={reducedMotion ? undefined : panelVariants}
              initial={reducedMotion ? undefined : 'closed'}
              animate={reducedMotion ? undefined : 'open'}
              className="m-0 flex list-none flex-col gap-0.5 p-0 outline-none"
            >
              {optionsNormalisees.length === 0 ? (
                <li className="px-2 py-1.5 text-sm text-muted-foreground">
                  Aucune option disponible
                </li>
              ) : (
                optionsNormalisees.map((option, index) => {
                  const selectionne = option.value === value
                  const actif = index === activeIndex

                  return (
                    <motion.li
                      key={option.value}
                      role="presentation"
                      variants={reducedMotion ? undefined : itemVariants}
                    >
                      <button
                        type="button"
                        id={optionId(index)}
                        role="option"
                        aria-selected={selectionne}
                        data-active={actif}
                        tabIndex={-1}
                        onClick={() => choisir(option.value)}
                        onPointerMove={() => {
                          if (!actif) setActiveIndex(index)
                        }}
                        className={cn(
                          'flex w-full items-center gap-2 rounded-lg px-2.5 py-2 text-left text-sm font-medium transition-colors outline-none',
                          selectionne
                            ? 'text-primary-strong'
                            : 'text-foreground/80',
                          actif && 'bg-light-blue text-primary-strong',
                        )}
                      >
                        <motion.span
                          aria-hidden="true"
                          className="grid size-4 shrink-0 place-items-center"
                          variants={
                            reducedMotion ? undefined : actionIconVariants
                          }
                        >
                          {selectionne ? (
                            <Check className="size-3.5" />
                          ) : (
                            <span className="size-1 rounded-full bg-current opacity-40" />
                          )}
                        </motion.span>
                        <span className="truncate">{option.label}</span>
                      </button>
                    </motion.li>
                  )
                })
              )}
            </motion.ul>
          </motion.div>
        </PopoverPrimitive.Content>
      </PopoverPrimitive.Portal>
    </PopoverPrimitive.Root>
  )
}
