import Config

config :phoenix, :json_library, Jason
config :logger, level: :info

config :live_phx, LivePhx.Endpoint,
  adapter: Bandit.PhoenixAdapter,
  http: [ip: {0, 0, 0, 0}, port: 4000],
  server: true,
  url: [host: "localhost", port: 4000],
  secret_key_base: String.duplicate("s3cr3t_live_phx_edit_dev_", 4),
  live_view: [signing_salt: "livephx1"],
  check_origin: false,
  render_errors: [formats: [html: LivePhx.ErrorHTML], layout: false],
  pubsub_server: LivePhx.PubSub
