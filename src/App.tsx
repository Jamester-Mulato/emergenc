import { AnimatePresence, MotionConfig } from 'framer-motion'
import { Suspense, lazy, useEffect } from 'react'
import { Route, Routes, useLocation } from 'react-router-dom'
import { Icon } from './components/Icon'
import { PageTransition } from './components/PageTransition'

const Care = lazy(() => import('./screens/care'))
const MapScreen = lazy(() => import('./screens/map'))
const Assistance = lazy(() => import('./screens/assistance'))
const Saved = lazy(() => import('./screens/saved'))
const Sos = lazy(() => import('./screens/sos'))
const Cpr = lazy(() => import('./screens/cpr'))
const Facility = lazy(() => import('./screens/facility'))
const Directions = lazy(() => import('./screens/directions'))
const Programme = lazy(() => import('./screens/programme'))
const SavedRecords = lazy(() => import('./screens/saved-records'))
const AdminFacilities = lazy(() => import('./screens/admin-facilities'))
const AdminFacility = lazy(() => import('./screens/admin-facility'))
const AdminDeepsearch = lazy(() => import('./screens/admin-deepsearch'))
const AdminDuplicates = lazy(() => import('./screens/admin-duplicates'))
const AdminProgrammes = lazy(() => import('./screens/admin-programmes'))
const AdminSettings = lazy(() => import('./screens/admin-settings'))

function ScrollToTop() {
  const { pathname } = useLocation()
  useEffect(() => {
    window.scrollTo({ top: 0, behavior: 'instant' as ScrollBehavior })
  }, [pathname])
  return null
}

function Boot() {
  return (
    <div className="flex min-h-dvh items-center justify-center bg-surface">
      <div className="flex flex-col items-center gap-3">
        <span className="flex h-12 w-12 animate-pulse items-center justify-center rounded-2xl bg-primary-container text-white shadow-tier2">
          <Icon name="shield" size={26} fill />
        </span>
        <p className="text-label-sm uppercase tracking-[.16em] text-on-surface-variant">Loading civic grid</p>
      </div>
    </div>
  )
}

export default function App() {
  const location = useLocation()
  useEffect(() => {
    const path = location.pathname
    const title =
      path === '/' ? 'Care Feed' :
      path === '/map' ? 'Health Map' :
      path === '/assistance' ? 'Civic Aid' :
      path === '/saved' ? 'Saved & Offline' :
      path === '/saved/records' ? 'Saved Items' :
      path === '/sos' ? 'SOS Dispatch' :
      path === '/sos/cpr' ? 'CPR Protocol' :
      path.startsWith('/facility/') ? 'Facility Record' :
      path.startsWith('/assistance/') ? 'Programme Detail' :
      path === '/admin/facilities' ? 'Facilities Workspace' :
      path.startsWith('/admin/facilities/') ? 'Facility Record Console' :
      path === '/admin/deepsearch' ? 'DeepSearch' :
      path === '/admin/duplicates' ? 'Duplicate Review' :
      path === '/admin/programmes' ? 'Programmes Registry' :
      path === '/admin/settings' ? 'Governance Settings' : 'Pasig City Care'
    document.title = `${title} — EmergenC`
  }, [location.pathname])

  return (
    <MotionConfig reducedMotion="user">
      <ScrollToTop />
      <Suspense fallback={<Boot />}>
        <AnimatePresence mode="wait" initial={false}>
          <PageTransition key={location.pathname} pathname={location.pathname}>
            <Routes location={location}>
              <Route path="/" element={<Care />} />
              <Route path="/map" element={<MapScreen />} />
              <Route path="/assistance" element={<Assistance />} />
              <Route path="/assistance/:id" element={<Programme />} />
              <Route path="/saved" element={<Saved />} />
              <Route path="/saved/records" element={<SavedRecords />} />
              <Route path="/sos" element={<Sos />} />
              <Route path="/sos/cpr" element={<Cpr />} />
              <Route path="/facility/:id" element={<Facility />} />
              <Route path="/facility/:id/directions" element={<Directions />} />
              <Route path="/admin/facilities" element={<AdminFacilities />} />
              <Route path="/admin/facilities/:id" element={<AdminFacility />} />
              <Route path="/admin/deepsearch" element={<AdminDeepsearch />} />
              <Route path="/admin/duplicates" element={<AdminDuplicates />} />
              <Route path="/admin/programmes" element={<AdminProgrammes />} />
              <Route path="/admin/settings" element={<AdminSettings />} />
            </Routes>
          </PageTransition>
        </AnimatePresence>
      </Suspense>
    </MotionConfig>
  )
}
