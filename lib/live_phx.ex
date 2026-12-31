defmodule LivePhx.ErrorHTML do
  def render(template, _assigns), do: Phoenix.Controller.status_message_from_template(template)
end

defmodule LivePhx.Layouts do
  use Phoenix.Component

  def root(assigns) do
    ~H"""
    <!DOCTYPE html>
    <html lang="en">
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <meta name="csrf-token" content={Plug.CSRFProtection.get_csrf_token()} />
        <title>Phoenix LiveView on edit.dev (BEAM Wasm)</title>
        <style>
          * { box-sizing: border-box; }
          body {
            margin: 0; font-family: ui-sans-serif, system-ui, -apple-system, sans-serif;
            background: #0b1020; color: #e2e8f0; min-height: 100vh;
            display: flex; align-items: center; justify-content: center; padding: 24px;
          }
          .card {
            width: 100%; max-width: 640px; background: #131b31;
            border: 1px solid #263455; border-radius: 16px; padding: 28px;
            box-shadow: 0 20px 50px rgba(0,0,0,0.45);
          }
          .badge {
            display: inline-block; padding: 4px 10px; border-radius: 999px;
            background: #312e81; color: #c7d2fe; font-size: 12px; font-weight: 600;
            margin-bottom: 12px;
          }
          h1 { margin: 0 0 6px; font-size: 26px; color: #fff; }
          .sub { margin: 0 0 22px; color: #94a3b8; font-size: 14px; }
          .stats {
            display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; margin-bottom: 22px;
          }
          .stat {
            background: #0d1426; border: 1px solid #1e2a45; border-radius: 10px; padding: 12px;
          }
          .stat-label { font-size: 11px; color: #64748b; text-transform: uppercase; letter-spacing: 0.05em; }
          .stat-val { font-size: 18px; font-weight: 700; color: #38bdf8; margin-top: 4px; }
          .counter-box {
            display: flex; align-items: center; justify-content: space-between;
            background: #0d1426; border: 1px solid #1e2a45; border-radius: 12px;
            padding: 16px 20px; margin-bottom: 20px;
          }
          .count { font-size: 40px; font-weight: 800; color: #a78bfa; }
          .btns { display: flex; gap: 8px; }
          button {
            cursor: pointer; border: 0; border-radius: 8px; padding: 10px 16px;
            font-weight: 600; font-size: 14px; background: #6366f1; color: #fff;
          }
          button:hover { background: #4f46e5; }
          button.sec { background: #1e293b; color: #cbd5e1; }
          button.sec:hover { background: #334155; }
          form { display: flex; gap: 8px; margin-bottom: 14px; }
          input {
            flex: 1; background: #0d1426; border: 1px solid #263455; border-radius: 8px;
            padding: 10px 12px; color: #fff; font-size: 14px;
          }
          ul { list-style: none; padding: 0; margin: 0; display: flex; flex-direction: column; gap: 6px; }
          li {
            background: #0d1426; border: 1px solid #1e2a45; border-radius: 8px;
            padding: 8px 12px; font-size: 14px; display: flex; justify-content: space-between;
          }
          .muted { color: #64748b; font-size: 12px; }
        </style>
        <script src="/assets/phoenix.min.js"></script>
        <script src="/assets/phoenix_live_view.min.js"></script>
        <script>
          window.addEventListener("DOMContentLoaded", () => {
            const csrf = document.querySelector("meta[name='csrf-token']").getAttribute("content");
            const ls = new LiveView.LiveSocket("/live", Phoenix.Socket, { params: { _csrf_token: csrf } });
            ls.connect();
            window.liveSocket = ls;
          });
        </script>
      </head>
      <body>
        <%= @inner_content %>
      </body>
    </html>
    """
  end
end

defmodule LivePhx.HomeLive do
  use Phoenix.LiveView, layout: false

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket), do: :timer.send_interval(1000, :tick)
    {:ok,
     assign(socket,
       count: 0,
       ticks: 0,
       connected: connected?(socket),
       procs: length(:erlang.processes()),
       otp: :erlang.system_info(:otp_release) |> to_string(),
       elixir: System.version(),
       notes: ["BEAM Wasm + Bandit + LiveView WebSocket live!"]
     )}
  end

  @impl true
  def handle_event("inc", _, socket), do: {:noreply, update(socket, :count, &(&1 + 1))}
  def handle_event("dec", _, socket), do: {:noreply, update(socket, :count, &(&1 - 1))}
  def handle_event("reset", _, socket), do: {:noreply, assign(socket, :count, 0)}

  def handle_event("add_note", %{"text" => text}, socket) do
    text = String.trim(text)

    if text == "" do
      {:noreply, socket}
    else
      {:noreply, update(socket, :notes, &[text | Enum.take(&1, 5)])}
    end
  end

  @impl true
  def handle_info(:tick, socket) do
    {:noreply, assign(socket, ticks: socket.assigns.ticks + 1, procs: length(:erlang.processes()))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="card">
      <div class="badge">OTP <%= @otp %> · Elixir <%= @elixir %> · <%= if @connected, do: "LiveView WebSocket Connected", else: "SSR" %></div>
      <h1>Phoenix LiveView on edit.dev</h1>
      <p class="sub">Running 100% in-browser on Erlang/OTP BEAM WebAssembly + Bandit</p>

      <div class="stats">
        <div class="stat">
          <div class="stat-label">BEAM Processes</div>
          <div class="stat-val" id="stat-procs"><%= @procs %></div>
        </div>
        <div class="stat">
          <div class="stat-label">Live Ticks</div>
          <div class="stat-val" id="stat-ticks"><%= @ticks %>s</div>
        </div>
        <div class="stat">
          <div class="stat-label">Transport</div>
          <div class="stat-val" id="stat-ws"><%= if @connected, do: "WS", else: "HTTP" %></div>
        </div>
      </div>

      <div class="counter-box">
        <div>
          <div class="stat-label">LiveView Counter</div>
          <div class="count" id="counter-val"><%= @count %></div>
        </div>
        <div class="btns">
          <button class="sec" phx-click="dec" id="btn-dec">-1</button>
          <button phx-click="inc" id="btn-inc">+1</button>
          <button class="sec" phx-click="reset" id="btn-reset">Reset</button>
        </div>
      </div>

      <form phx-submit="add_note">
        <input name="text" placeholder="Send a live event to BEAM..." autocomplete="off" />
        <button type="submit">Send</button>
      </form>

      <ul>
        <li :for={note <- @notes}>
          <span><%= note %></span>
          <span class="muted">BEAM</span>
        </li>
      </ul>
    </div>
    """
  end
end

defmodule LivePhx.HealthController do
  use Phoenix.Controller, formats: [:json]

  def index(conn, _params) do
    json(conn, %{
      ok: true,
      elixir: System.version(),
      otp: to_string(:erlang.system_info(:otp_release))
    })
  end
end

defmodule LivePhx.Router do
  use Phoenix.Router
  import Phoenix.LiveView.Router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :put_root_layout, html: {LivePhx.Layouts, :root}
    plug :protect_from_forgery
  end

  scope "/" do
    pipe_through :browser
    live "/", LivePhx.HomeLive
  end

  scope "/api" do
    get "/health", LivePhx.HealthController, :index
  end
end

defmodule LivePhx.Endpoint do
  use Phoenix.Endpoint, otp_app: :live_phx

  @session_options [store: :cookie, key: "_live_phx_key", signing_salt: "livephx1"]

  socket "/live", Phoenix.LiveView.Socket,
    websocket: [connect_info: [session: @session_options]]

  plug Plug.Static, at: "/assets", from: {:phoenix, "priv/static"}, only: ~w(phoenix.min.js)
  plug Plug.Static, at: "/assets", from: {:phoenix_live_view, "priv/static"}, only: ~w(phoenix_live_view.min.js)
  plug Plug.Parsers, parsers: [:urlencoded, :multipart, :json], json_decoder: Jason
  plug Plug.Session, @session_options
  plug LivePhx.Router
end

defmodule LivePhx.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {Phoenix.PubSub, name: LivePhx.PubSub},
      LivePhx.Endpoint
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: LivePhx.Supervisor)
  end
end
