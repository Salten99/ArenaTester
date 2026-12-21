export type Status = 'todo' | 'doing' | 'done'
export type Part = {
  id: string
  title: string
  who: string
  what: string
  decisions: string[]
  status: Status
}
export type Piece = { id: string; name: string; weeks: string; items: Part[] }
/** `error` says why the list could not be read. */
export type Hub = { pieces: Piece[]; error?: string }
/** The open piece and part; `undefined` piece means the one holding what's next. */
export type View = { piece?: string; part?: string }

declare module 'claude-code' {
  interface PluginState {
    'build-hub': { hub: Shaped<Hub>; view: Shaped<View> }
  }
}
