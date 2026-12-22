import { expect, test } from 'claude-code/testing'

const PANE = {
  plugin: 'build-hub',
  component: 'Pane',
  requestId: 'build-hub',
  props: { title: 'Build hub', isFocused: false, bodyColumns: 40, placement: 'dock', scroll: { offset: 0, bodyRows: 40 }, view: {} },
} as const
const part = (id: string, title: string, status: string) => ({ id, title, status, who: 'Both', what: 'What it is.', decisions: ['D1'] })
const HUB = JSON.stringify({
  pieces: [
    { id: '0', name: 'Before building', weeks: '3-6 weeks', items: [part('0.1', 'Merge', 'done'), part('0.2', 'Fire spell', 'todo')] },
    { id: '1', name: 'Play', weeks: '12-24 weeks', items: [part('1.1', 'Weapons', 'todo')] },
  ],
})

test('next up follows the order, and clicking a part starts it', async ($, on) => {
  const sent: string[] = []
  on('command.register', () => ({ value: { command: 'hub' } }))
  on('ui.open', () => ({ value: { isPlaced: true } }))
  on('session.root', () => ({ value: '/game' }))
  on('fs.read', (_, e) => ({ value: /plans.v2.hub.hub\.json$/.test(e.path) ? HUB : '' }))
  on('session.start', (_, e) => ({ cwd: e.cwd }))
  on('prompt.submit', (_, e) => {
    sent.push(e.text)
    return { text: e.text }
  })
  await $.session.start({ cwd: '/game', surface: 'desktop', isInteractive: true })

  for (const surface of ['desktop', 'terminal'] as const) {
    const ui = await $.ui.mount({ ...PANE, surface })
    expect((await ui.find({ key: 'next' }))?.text).toMatch(/Fire spell/)
    expect(await ui.find({ key: 'part-1.1' })).toBeUndefined()
    await ui.press({ key: 'piece-1' })
    await ui.press({ key: 'part-1.1' })
    expect(sent.length).toBe(surface === 'desktop' ? 0 : 1) // looking at a part starts nothing
    await ui.press({ key: 'work' })
    expect(sent[sent.length - 1]).toMatch(/build hub part 1\.1: Weapons/)
    expect(sent[sent.length - 1]).toMatch(/Start a new session/)
    await ui.press({ key: 'back' })
    await ui.press({ key: 'piece-0' })
    await ui.unmount()
  }
})

test('a missing list says so instead of an empty panel', async ($, on) => {
  on('command.register', () => ({ value: { command: 'hub' } }))
  on('ui.open', () => ({ value: { isPlaced: true } }))
  on('session.root', () => ({ value: '/game' }))
  on('fs.read', () => {
    throw new Error('no such file')
  })
  on('session.start', (_, e) => ({ cwd: e.cwd }))
  await $.session.start({ cwd: '/game', surface: 'desktop', isInteractive: true })
  const ui = await $.ui.mount({ ...PANE, surface: 'desktop' })
  expect(await ui.find({ type: 'Text', text: /Couldn't read/ })).toBeDefined()
  await ui.unmount()
})
