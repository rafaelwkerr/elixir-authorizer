defmodule AccountTest do
  @moduledoc """
    Module for test Account operations
  """
  use ExUnit.Case
  doctest Authorizer.Domain.Account

  alias Authorizer.Domain.Account

  @not_initialized %{account: %{}, violations: [], transactions: []}

  describe "account" do
    
    test "should create an account with success" do
      current_account_state = @not_initialized
      account_operation = %{account: %{"active-card": true, "available-limit": 100}}
      expected = %{account: %{"active-card": true, "available-limit": 100}, violations: [], transactions: []}

      assert expected == Account.create(current_account_state, account_operation)
    end

    test "should not create an account already initialized" do
      current_account_state = %{account: %{"active-card": true, "available-limit": 100}}
      account_operation = %{account: %{"active-card": true, "available-limit": 50}}
      expected = %{account: %{"active-card": true, "available-limit": 100}, violations: ["account-already-initialized"]}

      assert expected == Account.create(current_account_state, account_operation) 
    end
    
  end
end
