use Mix.Config

config :logger, level: :info

config :tzdata,
       :data_dir,
       "./_build/dev/lib/tzdata/priv"

import_config "#{Mix.env}.exs"