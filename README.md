# Authorizer App

The project was made using the Elixir language

## Running with Docker

Install Docker

`docker-compose run app`

## Local execution

`Install Elixir and Erlang`

```bash
mix deps.get

mix run
```

## Features

*Create Account*

`{"account": {"active-card": true, "available-limit": 100}}`

*Create Transaction*

`{"transaction": {"merchant": "Burger King", "amount": 20, "time": "2019-02-13T10:00:00.000Z"}}`

## Running tests

```bash
mix test --cover
```

<img src="./res/cover.png"/>

## Running lint

```bash
mix credo
```

<img src="./res/lint.png"/>

## Generating documentation

```bash
mix docs
```

- View them at "doc/index.html".

<img src="./res/docs.png"/>

## Demo

<img src="./res/demo.gif"/>