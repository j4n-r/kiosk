// @vitest-environment jsdom

import '@testing-library/jest-dom/vitest'
import { cleanup, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import App from './App'

const content = {
  location: 'Test Hub',
  welcome: 'Hello!',
  announcements: [
    {
      title: 'Test announcement',
      body: 'This content came from the API.',
    },
  ],
}

afterEach(() => {
  cleanup()
  vi.unstubAllGlobals()
})

describe('App', () => {
  it('loads and displays kiosk content', async () => {
    const fetchMock = vi.fn(() =>
      Promise.resolve({
        ok: true,
        json: () => Promise.resolve(content),
      } as Response),
    )
    vi.stubGlobal('fetch', fetchMock)

    render(<App />)

    expect(screen.getByText('Loading kiosk…')).toBeInTheDocument()
    expect(await screen.findByRole('heading', { name: 'Hello!' })).toBeInTheDocument()
    expect(screen.getByRole('heading', { name: 'Test announcement' })).toBeInTheDocument()
    expect(screen.getByText('This content came from the API.')).toBeInTheDocument()
    expect(fetchMock).toHaveBeenCalledWith('/api/content')
  })

  it('shows an error when content cannot be loaded', async () => {
    vi.stubGlobal('fetch', vi.fn(() => Promise.reject(new Error('network error'))))

    render(<App />)

    expect(
      await screen.findByText('Kiosk content is temporarily unavailable.'),
    ).toBeInTheDocument()
  })

  it('handles an empty announcement list', async () => {
    vi.stubGlobal(
      'fetch',
      vi.fn(() =>
        Promise.resolve({
          ok: true,
          json: () => Promise.resolve({ ...content, announcements: [] }),
        } as Response),
      ),
    )

    render(<App />)

    expect(await screen.findByText('There are no announcements right now.')).toBeInTheDocument()
  })
})
