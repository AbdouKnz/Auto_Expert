import { useState } from 'react'
import { Car, ClipboardList, Stethoscope } from 'lucide-react'
import {
  AnimatedSidebarInset,
  AnimatedSidebarProvider,
} from '@/components/ui/animated-sidebar'
import Header from './components/Header.jsx'
import Sidebar from './components/Sidebar.jsx'
import { useDiagnosis } from './hooks/useDiagnosis.js'
import { useTheme } from './hooks/useTheme.js'
import { useTraduction } from './traduction/index.jsx'
import NewDiagnosis from './pages/NewDiagnosis.jsx'
import Resultats from './pages/Resultats.jsx'

const ICONES_ETAPES = {
  vehicule: Car,
  categorie: ClipboardList,
  symptomes: Stethoscope,
}

export default function App() {
  const diagnostic = useDiagnosis()
  const { sombre, basculer } = useTheme()
  const { t } = useTraduction()
  const [ecran, setEcran] = useState('diagnostic')

  const statut = diagnostic.erreurCatalogue
    ? 'indisponible'
    : diagnostic.chargementCatalogue
      ? 'chargement'
      : 'operationnel'

  const surDiagnostic = ecran === 'diagnostic'
  const iconePage = surDiagnostic
    ? (ICONES_ETAPES[diagnostic.etape] ?? Stethoscope)
    : ClipboardList
  const infos = surDiagnostic
    ? {
        titre: t('app.etapes.' + diagnostic.etape + '.titre'),
        description: t('app.etapes.' + diagnostic.etape + '.description'),
      }
    : {
        titre: t('app.resultats.titre'),
        description: t('app.resultats.description'),
      }

  async function lancerDiagnostic() {
    const succes = await diagnostic.diagnostiquer()
    if (succes) {
      setEcran('resultats')
      window.scrollTo({ top: 0, behavior: 'smooth' })
    }
  }

  function recommencer() {
    diagnostic.reinitialiserDiagnostic()
    setEcran('diagnostic')
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  function modifierSelection() {
    diagnostic.revenirAuxSymptomes()
    setEcran('diagnostic')
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  function completerSelection(symptomes) {
    diagnostic.ajouterSymptomes(symptomes)
    diagnostic.revenirAuxSymptomes()
    setEcran('diagnostic')
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  return (
    <AnimatedSidebarProvider className="min-h-screen bg-background text-foreground">
      <a
        href="#contenu"
        className="sr-only focus:not-sr-only focus:fixed focus:top-4 focus:left-4 focus:z-50 focus:rounded-lg focus:bg-primary focus:px-4 focus:py-2 focus:text-sm focus:font-semibold focus:text-primary-foreground focus:shadow-lg"
      >
        {t('app.allerContenu')}</a>

      <Sidebar />

      <AnimatedSidebarInset className="min-h-screen min-w-0 bg-background">
        <Header
          titre={infos.titre}
          description={infos.description}
          statut={statut}
          icone={iconePage}
          sombre={sombre}
          onBasculerTheme={basculer}
        />

        <main
          id="contenu"
          className="mx-auto w-full max-w-[1200px] flex-1 px-4 py-6 sm:px-6 lg:px-8 lg:py-8"
        >
          {surDiagnostic ? (
            <NewDiagnosis diagnostic={diagnostic} onLancer={lancerDiagnostic} />
          ) : (
            <Resultats
              resultats={diagnostic.resultats}
              message={diagnostic.message}
              selection={diagnostic.selection}
              libellesSymptomes={diagnostic.libellesSymptomes}
              onRecommencer={recommencer}
              onModifierSelection={modifierSelection}
              onCompleterSelection={completerSelection}
            />
          )}
        </main>

      </AnimatedSidebarInset>
    </AnimatedSidebarProvider>
  )
}
