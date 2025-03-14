defmodule Authorizer.Service.Account do
  @moduledoc """
    Module responsible for handler the 
    account state of Authorizer app   
  """
  use GenServer
  alias Authorizer.Domain.Account
  alias Authorizer.Domain.Transaction

  @me __MODULE__

  @not_initialized %{account: %{}, violations: [], transactions: []}

  def start_link(_) do
    GenServer.start_link(@me, nil, name: @me)
  end

  def init(_) do
    {:ok,  @not_initialized}
  end

  def reset() do
    GenServer.cast(@me, {:reset, @not_initialized})
  end

  def get() do
    GenServer.call(@me, :get)
  end
  
  def create(account) do
    GenServer.cast(@me, {:create, account})
  end

  def checkout(transaction) do
    GenServer.cast(@me, {:transaction, transaction})
  end

  def handle_call(:get, _from, state) do
    {:reply, state, state}
  end

  def handle_cast({:create, account}, state) do
    {:noreply, Account.create(state, account)}
  end

  def handle_cast({:transaction, transaction}, state) do
    {:noreply, Transaction.authorize(state, transaction)}
  end

  def handle_cast({:reset, account}, _state) do
    {:noreply, account}
  end

end