import { useEffect, useState } from 'react'

const ROTATION_INTERVAL = 8000

interface Announcement {
  title: string
  body: string
}

interface KioskContent {
  location: string
  welcome: string
  announcements: Announcement[]
}

function Clock() {
  const [now, setNow] = useState(() => new Date())

  useEffect(() => {
    const timer = window.setInterval(() => setNow(new Date()), 1000)
    return () => window.clearInterval(timer)
  }, [])

  return (
    <div className="clock" aria-label="Current date and time">
      <strong>{now.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}</strong>
      <span>{now.toLocaleDateString([], { weekday: 'long', month: 'long', day: 'numeric' })}</span>
    </div>
  )
}

export default function App() {
  const [content, setContent] = useState<KioskContent | null>(null)
  const [activeAnnouncement, setActiveAnnouncement] = useState(0)
  const [error, setError] = useState(false)

  useEffect(() => {
    fetch('/api/content')
      .then((response) => {
        if (!response.ok) throw new Error('Unable to load kiosk content')
        return response.json() as Promise<KioskContent>
      })
      .then(setContent)
      .catch(() => setError(true))
  }, [])

  useEffect(() => {
    if (!content || content.announcements.length < 2) return undefined

    const timer = window.setInterval(() => {
      setActiveAnnouncement((current) => (current + 1) % content.announcements.length)
    }, ROTATION_INTERVAL)

    return () => window.clearInterval(timer)
  }, [content])

  if (error) {
    return <main className="message">Kiosk content is temporarily unavailable.</main>
  }

  if (!content) {
    return <main className="message">Loading kiosk…</main>
  }

  const announcement = content.announcements[activeAnnouncement]

  if (!announcement) {
    return <main className="message">There are no announcements right now.</main>
  }

  return (
    <main className="kiosk">
      <header>
        <div>
          <p className="eyebrow">{content.location}</p>
          <h1>{content.welcome}</h1>
        </div>
        <Clock />
      </header>

      <section className="announcement" aria-live="polite">
        <p className="eyebrow">Information</p>
        <h2>{announcement.title}</h2>
        <p>{announcement.body}</p>
      </section>

      <footer>
        <span>Your community information kiosk</span>
        <div className="pagination" aria-label="Announcement position">
          {content.announcements.map((item, index) => (
            <span
              className={index === activeAnnouncement ? 'active' : ''}
              key={item.title}
            />
          ))}
        </div>
      </footer>
    </main>
  )
}
