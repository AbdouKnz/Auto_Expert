import { Check } from 'lucide-react'
import { Steps as StepsPrimitive } from '@ark-ui/react/steps'
import { cn } from '@/lib/utils'

function Steps({ className, ...props }) {
  return (
    <StepsPrimitive.Root
      data-slot="steps"
      className={cn('w-full', className)}
      {...props}
    />
  )
}

function StepsList({ className, ...props }) {
  return (
    <StepsPrimitive.List
      data-slot="steps-list"
      className={cn('flex items-center justify-between', className)}
      {...props}
    />
  )
}

function StepsItem({ className, ...props }) {
  return (
    <StepsPrimitive.Item
      data-slot="steps-item"
      className={cn('relative flex flex-1 items-start last:flex-none', className)}
      {...props}
    />
  )
}

function StepsTrigger({ className, ...props }) {
  return (
    <StepsPrimitive.Trigger
      data-slot="steps-trigger"
      className={cn(
        'flex shrink-0 flex-col items-center gap-1.5 rounded-xl text-center outline-none transition-colors focus-visible:ring-[3px] focus-visible:ring-ring/30 data-current:text-foreground data-complete:text-primary data-incomplete:text-muted-foreground disabled:cursor-not-allowed',
        className,
      )}
      {...props}
    />
  )
}

function StepsIndicator({ className, children }) {
  return (
    <StepsPrimitive.Indicator
      data-slot="steps-indicator"
      aria-hidden="true"
      className={cn(
        'group grid size-8 shrink-0 place-items-center rounded-full border-2 text-sm font-semibold tabular-nums transition-[background-color,border-color,color,box-shadow] duration-300',
        'data-current:border-primary data-current:bg-primary data-current:text-primary-foreground',
        'data-current:shadow-[0_0_0_4px_rgba(220,38,38,0.16)] dark:data-current:shadow-[0_0_0_4px_rgba(248,113,113,0.22)]',
        'data-complete:border-primary data-complete:bg-primary data-complete:text-primary-foreground',
        'data-incomplete:border-border data-incomplete:bg-muted data-incomplete:text-muted-foreground',
        className,
      )}
    >
      <span className="group-data-complete:hidden">{children}</span>
      <Check
        size={15}
        strokeWidth={3}
        aria-hidden="true"
        className="hidden group-data-complete:block"
      />
    </StepsPrimitive.Indicator>
  )
}

function StepsSeparator({ className, ...props }) {
  return (
    <StepsPrimitive.Separator
      data-slot="steps-separator"
      className={cn(
        // self-start + mt-[19px] = centre du cercle (py-1 du trigger + size-8/2 - h-0.5/2).
        'mx-2 mt-[19px] h-0.5 flex-1 self-start rounded-full bg-border transition-colors data-complete:bg-primary sm:mx-3',
        className,
      )}
      {...props}
    />
  )
}

export {
  Steps,
  StepsList,
  StepsItem,
  StepsTrigger,
  StepsIndicator,
  StepsSeparator,
}
