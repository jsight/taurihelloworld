import Config

# Helper function to get or create a persistent secret key base for desktop app
get_or_create_secret_key_base = fn ->
  secret_file = Path.join([System.user_home!(), ".todo_app", "secret_key_base"])
  secret_file |> Path.dirname() |> File.mkdir_p!()

  if File.exists?(secret_file) do
    File.read!(secret_file)
  else
    secret = :crypto.strong_rand_bytes(64) |> Base.encode64()
    File.write!(secret_file, secret)
    secret
  end
end

# config/runtime.exs is executed for all environments, including
# during releases. It is executed after compilation and before the
# system starts, so it is typically used to load production configuration
# and secrets from environment variables or elsewhere. Do not define
# any compile-time configuration in here, as it won't be applied.
# The block below contains prod specific runtime configuration.

# ## Using releases
#
# If you use `mix release`, you need to explicitly enable the server
# by passing the PHX_SERVER=true when you start it:
#
#     PHX_SERVER=true bin/todo_app start
#
# Alternatively, you can use `mix phx.gen.release` to generate a `bin/server`
# script that automatically sets the env var above.
if System.get_env("PHX_SERVER") do
  config :todo_app, TodoAppWeb.Endpoint, server: true
end

config :todo_app, TodoAppWeb.Endpoint,
  http: [port: String.to_integer(System.get_env("PORT", "4000"))]

if config_env() == :prod do
  # For desktop app, use SQLite database in user's home directory
  database_path =
    System.get_env("DATABASE_PATH") ||
      Path.join([System.user_home!(), ".todo_app", "todo_app.db"])

  # Ensure the directory exists
  database_path |> Path.dirname() |> File.mkdir_p!()

  config :todo_app, TodoApp.Repo,
    database: database_path,
    pool_size: String.to_integer(System.get_env("POOL_SIZE") || "5")

  # For desktop app, generate or load a persistent secret key base
  secret_key_base =
    System.get_env("SECRET_KEY_BASE") ||
      get_or_create_secret_key_base.()

  # Desktop app runs on localhost only
  config :todo_app, :dns_cluster_query, nil

  config :todo_app, TodoAppWeb.Endpoint,
    url: [host: "localhost", port: 4000, scheme: "http"],
    http: [
      ip: {127, 0, 0, 1},
      port: 4000
    ],
    secret_key_base: secret_key_base,
    check_origin: false

  # ## SSL Support
  #
  # To get SSL working, you will need to add the `https` key
  # to your endpoint configuration:
  #
  #     config :todo_app, TodoAppWeb.Endpoint,
  #       https: [
  #         ...,
  #         port: 443,
  #         cipher_suite: :strong,
  #         keyfile: System.get_env("SOME_APP_SSL_KEY_PATH"),
  #         certfile: System.get_env("SOME_APP_SSL_CERT_PATH")
  #       ]
  #
  # The `cipher_suite` is set to `:strong` to support only the
  # latest and more secure SSL ciphers. This means old browsers
  # and clients may not be supported. You can set it to
  # `:compatible` for wider support.
  #
  # `:keyfile` and `:certfile` expect an absolute path to the key
  # and cert in disk or a relative path inside priv, for example
  # "priv/ssl/server.key". For all supported SSL configuration
  # options, see https://hexdocs.pm/plug/Plug.SSL.html#configure/1
  #
  # We also recommend setting `force_ssl` in your config/prod.exs,
  # ensuring no data is ever sent via http, always redirecting to https:
  #
  #     config :todo_app, TodoAppWeb.Endpoint,
  #       force_ssl: [hsts: true]
  #
  # Check `Plug.SSL` for all available options in `force_ssl`.

  # ## Configuring the mailer
  #
  # In production you need to configure the mailer to use a different adapter.
  # Here is an example configuration for Mailgun:
  #
  #     config :todo_app, TodoApp.Mailer,
  #       adapter: Swoosh.Adapters.Mailgun,
  #       api_key: System.get_env("MAILGUN_API_KEY"),
  #       domain: System.get_env("MAILGUN_DOMAIN")
  #
  # Most non-SMTP adapters require an API client. Swoosh supports Req, Hackney,
  # and Finch out-of-the-box. This configuration is typically done at
  # compile-time in your config/prod.exs:
  #
  #     config :swoosh, :api_client, Swoosh.ApiClient.Req
  #
  # See https://hexdocs.pm/swoosh/Swoosh.html#module-installation for details.
end
