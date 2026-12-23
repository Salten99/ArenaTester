import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register } from 'claude-code'

import type { Hub, Part, View } from '../types'

// The list lives in the repo, so every session and Claude itself share it.
const FILE = 'plans/v2/hub/hub.json'
const PANE = 'build-hub'
const TITLE = 'Build hub'

const EMPTY: Hub = { pieces: [] }
const START: View = {}
const hub = atom({ plugin: 'build-hub', key: 'hub' } as const, EMPTY, { shape: 'hub-1' })
const view = atom({ plugin: 'build-hub', key: 'view' } as const, START, { shape: 'view-1' })

async function load($: EngineInterface): Promise<void> {
  let next: Hub
  try {
    next = JSON.parse(await $.fs.read(`${await $.session.root()}/${FILE}`)) as Hub
  } catch (error) {
    next = { pieces: [], error: `Couldn't read ${FILE}: ${String(error)}` }
  }
  await update($, hub, () => next)
}

/** What a click sends, as the person's own words. A part under way already has its session. */
function ask(part: Part): string {
  const where =
    part.status === 'doing'
      ? 'Continue it in the session already working on it; if there is none, start a new session for it now. '
      : 'Start a new session for it now, and do not work on it here. '

  return (
    `Work on build hub part ${part.id}: ${part.title}. ${part.what} ` +
    `Decisions: ${part.decisions.join(', ')} in plans/v2/00-decisions-ledger.md. ` +
    where +
    `Follow the Build hub rules in CLAUDE.md. Set its status to "doing" in ${FILE} first, and to "done" only when I agree it's finished.`
  )
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.command.register({ name: 'hub', description: 'Show the build hub' })
    await load($)
    void $.ui.open({ id: PANE, title: TITLE })

    return next(e)
  })

  on('command.run', { command: 'hub' }, async $ => {
    await load($)
    await $.ui.open({ id: PANE, title: TITLE })

    return { text: 'Build hub opened.' }
  })

  // Claude changes statuses while it works: show them when its turn ends.
  on('turn.complete', async ($, e, next) => {
    const done = await next(e)
    await load($)

    return done
  })

  on('ui.render', { component: 'Pane', requestId: PANE }, async ($, e) => {
    const { Box, Button, Progress, Text } = $.ui.resolve(e)
    const { pieces, error } = await read($, hub)
    const at = await read($, view)
    const all = pieces.flatMap(piece => piece.items)

    if (error !== undefined || all.length === 0) {
      return (
        <Box flexDirection="column" gap={1}>
          <Text>{error ?? 'The build list is empty.'}</Text>
          <Button key="refresh" onPress={() => load($)}>Refresh</Button>
        </Box>
      )
    }

    const isDone = (part: Part) => part.status === 'done'
    const mark = (part: Part) => (isDone(part) ? '✓' : part.status === 'doing' ? '▶' : '○')
    const next = all.find(part => part.status === 'doing') ?? all.find(part => !isDone(part))
    const chosen = all.find(part => part.id === at.part)
    const start = (part: Part) => $.prompt.submit({ text: ask(part), asUser: true })

    if (chosen !== undefined) {
      const inPiece = pieces.find(piece => piece.items.includes(chosen))

      return (
        <Box flexDirection="column" gap={1}>
          <Button key="back" onPress={() => update($, view, v => ({ piece: v.piece }))}>← All parts</Button>
          <Text dimColor>{inPiece?.name} · {chosen.id}</Text>
          <Text bold>{chosen.title}</Text>
          <Text>{chosen.what}</Text>
          <Text dimColor>Who: {chosen.who === 'Both' ? 'you and Claude' : chosen.who}</Text>
          <Text dimColor>
            Status: {isDone(chosen) ? 'done' : chosen.status === 'doing' ? 'in progress' : 'not started'}
          </Text>
          <Text dimColor>Decisions: {chosen.decisions.join(', ')}</Text>
          <Button key="work" variant="primary" onPress={() => start(chosen)}>
            {isDone(chosen) ? 'Work on it again' : 'Work on this'}
          </Button>
        </Box>
      )
    }

    const openId = at.piece ?? pieces.find(piece => next !== undefined && piece.items.includes(next))?.id

    return (
      <Box flexDirection="column" gap={1}>
        <Progress
          label="Pantheon Valley 2.0"
          value={all.filter(isDone).length}
          max={all.length}
          valueText={`${all.filter(isDone).length} of ${all.length} parts done`}
        />
        {next !== undefined && (
          <Box flexDirection="column">
            <Text dimColor>{next.status === 'doing' ? 'In progress' : 'Next up'}</Text>
            <Button key="next" variant="primary" onPress={() => update($, view, v => ({ ...v, part: next.id }))}>
              {`${next.id}  ${next.title}`}
            </Button>
          </Box>
        )}
        {pieces.map(piece => (
          <Box flexDirection="column">
            <Button
              key={`piece-${piece.id}`}
              onPress={() => update($, view, () => ({ piece: piece.id === openId ? 'none' : piece.id }))}
            >
              {`${piece.id === openId ? '▾' : '▸'} ${piece.name}  ${piece.items.filter(isDone).length}/${piece.items.length}`}
            </Button>
            {piece.id === openId && <Text dimColor>Planned: {piece.weeks}</Text>}
            {piece.id === openId &&
              piece.items.map(part => (
                <Button
                  key={`part-${part.id}`}
                  plain
                  dimColor={isDone(part)}
                  onPress={() => update($, view, v => ({ ...v, part: part.id }))}
                >
                  {`${mark(part)} ${part.id}  ${part.title}${part.who === 'You' ? '  (you)' : ''}`}
                </Button>
              ))}
          </Box>
        ))}
        <Button key="refresh" dimColor onPress={() => load($)}>Refresh</Button>
      </Box>
    )
  })
}
