# Phoenix LiveView Demo (BEAM WebAssembly on edit.dev)

A full Phoenix 1.7 + Phoenix LiveView 1.2 + Bandit 1.16 app running 100% in-browser on Erlang/OTP 29 + Elixir 1.20 WebAssembly (`devenv/elixir`).

## Run

```sh
mix deps.get
mix phx.server
```

Then open the preview pane on port **4000**.

## What's Inside

- `LivePhx.HomeLive` — LiveView WebSocket counter (`+1`, `-1`, `Reset`), live message form (`phx-submit`), and a 1-second BEAM process/tick heartbeat.
- `Plug.Static` serving `phoenix.min.js` and `phoenix_live_view.min.js` with zero JS build step.
- `GET /api/health` JSON endpoint.
