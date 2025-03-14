FROM elixir:latest

ENV APP_DIR=/app
ENV MIX_ENV=prod

ADD . $APP_DIR

WORKDIR $APP_DIR

RUN mix local.hex --force
RUN mix deps.get
RUN mix local.rebar --force
RUN mix escript.build 

RUN mix compile

CMD ["/bin/bash"]