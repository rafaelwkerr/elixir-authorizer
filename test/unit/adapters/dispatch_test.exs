defmodule DispatchTest do
  @moduledoc """
    Module for test Account operations
  """
  use ExUnit.Case
  doctest Authorizer.Dispatch
  alias Authorizer.Service

  alias Authorizer.Dispatch

  setup do
    Service.Account.reset()
  end

  describe "dispatch" do

    test "should correctly dispatch the account creation" do
      operation_account = %{"account" => %{"active-card" => true, "available-limit" => 100}}
      expected = %{account: %{"active-card": true, "available-limit": 100}, violations: []}
      assert expected == Dispatch.execute(operation_account)
    end

    test "should correctly dispatch the transaction creation" do
        operation_account = %{"account" => %{"active-card" => true, "available-limit" => 100}}
        Dispatch.execute(operation_account)

        operation_transaction = %{"transaction" => %{"merchant" => "Burger King", "amount" => 20, "time" => "2019-02-13T10:00:00.000Z"}}

        expected = %{account: %{"active-card": true, "available-limit": 80}, violations: []}
        assert expected == Dispatch.execute(operation_transaction)
      end

    test "should handler invalid input" do
        operation = %{account: %{"active-card": true, "available-limit": 100}} 
        expected = %{violations: ["Invalid operation"]}
        assert expected == Dispatch.execute(operation)
    end

  end
end
