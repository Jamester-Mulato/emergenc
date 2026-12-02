import { useCallback, useEffect, useState } from 'react'
import { useSearchParams } from 'react-router-dom'

export type DemoState = 'default' | 'loading' | 'empty' | 'error' | 'offline'

export function useDemoState(): DemoState {
  const [params] = useSearchParams()
  const value = params.get('state')
  if (value === 'loading' || value === 'empty' || value === 'error' || value === 'offline') return value
  return 'default'
}

export function useMockLoad(delay = 600) {
  const demo = useDemoState()
  const [loading, setLoading] = useState(demo !== 'error')
  const [error, setError] = useState(demo === 'error')
  const [nonce, setNonce] = useState(0)

  useEffect(() => {
    if (demo === 'loading') {
      setLoading(true)
      setError(false)
      return
    }
    if (demo === 'error') {
      setLoading(false)
      setError(true)
      return
    }
    setLoading(true)
    setError(false)
    const timer = window.setTimeout(() => setLoading(false), delay)
    return () => window.clearTimeout(timer)
  }, [delay, demo, nonce])

  const reload = useCallback(() => {
    setLoading(true)
    setError(false)
    setNonce((value) => value + 1)
  }, [])

  return { loading, error, reload, demo }
}

export function useOnline() {
  const [online, setOnline] = useState(typeof navigator === 'undefined' ? true : navigator.onLine)
  useEffect(() => {
    const up = () => setOnline(true)
    const down = () => setOnline(false)
    window.addEventListener('online', up)
    window.addEventListener('offline', down)
    return () => {
      window.removeEventListener('online', up)
      window.removeEventListener('offline', down)
    }
  }, [])
  return online
}
