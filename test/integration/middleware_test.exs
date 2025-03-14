defmodule MiddlewareTest do
  @moduledoc """
    Module responsible for execute integration tests (e2e)
  """
  use ExUnit.Case
  doctest Authorizer.Middleware
  
  alias Authorizer.Middleware
  alias Authorizer.Service
  
  setup do
    Service.Account.reset()
  end

  describe "Middleware" do

    test "should validate invalid input" do
      account_operation = ~s("alskdasldkahs")      
      expected = "{\"violations\":[\"Invalid operation\"]}"
  
      assert expected == Middleware.process(account_operation)
    end

    test "should create an account with success" do
      account_operation = ~s({"account": {"active-card": true, "available-limit": 100}})      
      expected = "{\"account\":{\"active-card\":true,\"available-limit\":100},\"violations\":[]}"
  
      assert expected == Middleware.process(account_operation)
    end

    test "should not create an account already initialized" do
      Service.Account.create(%{account: %{"active-card": true, "available-limit": 100}})

      account_operation = ~s({"account": {"active-card": false, "available-limit": 100}})
      expected = "{\"account\":{\"active-card\":true,\"available-limit\":100},\"violations\":[\"account-already-initialized\"]}"

      assert expected == Middleware.process(account_operation)
    end

    test "should not be accepted when the card is not active" do
      Service.Account.create(%{account: %{"active-card": false, "available-limit": 100}, violations: []})
      transaction_operation = ~s({"transaction": {"merchant": "Burger King","amount": 20,"time": "2019-02-13T10:00:00.000Z"}})

      expected = "{\"account\":{\"active-card\":false,\"available-limit\":100},\"violations\":[\"card-not-active\"]}"
    
      assert expected == Middleware.process(transaction_operation) 
    end

    test "should not be accepted without a properly initialized account" do
      transaction_operation = ~s({"transaction": {"merchant": "Burger King","amount": 20,"time": "2019-02-13T10:00:00.000Z"}})
      expected = "{\"account\":{},\"violations\":[\"account-not-initialized\"]}"
    
      assert expected == Middleware.process(transaction_operation)    
    end

    test "should not exceed the limit available on the account" do
      Service.Account.create(%{account: %{"active-card": true, "available-limit": 30}, violations: []})    
      transaction_operation = ~s({"transaction": {"merchant": "Burger King","amount": 70,"time": "2019-02-13T10:00:00.000Z"}})
      expected = "{\"account\":{\"active-card\":true,\"available-limit\":30},\"violations\":[\"insufficient-limit\"]}"
    
      assert expected == Middleware.process(transaction_operation)    
    end

    test "should not be more than 3 transactions on a 2 minute interval" do
      Service.Account.create(%{account: %{"active-card": true, "available-limit": 150}})
      Service.Account.checkout(%{transaction: %{merchant: "Burger King", amount: 40, time: "2019-03-14T10:00:00.000Z"}})
      Service.Account.checkout(%{transaction: %{merchant: "Burger King", amount: 10, time: "2019-03-14T10:01:00.000Z"}})
      Service.Account.checkout(%{transaction: %{merchant: "Burger King", amount: 50, time: "2019-03-14T10:02:00.000Z"}})
      
      transaction_operation = ~s({"transaction": {"merchant": "Burger King","amount": 30,"time": "2019-03-14T10:02:00.000Z"}})
      expected = "{\"account\":{\"active-card\":true,\"available-limit\":50},\"violations\":[\"high-frequency-small-interval\"]}"
    
      assert expected == Middleware.process(transaction_operation) 
    end

    test "should not be more than 1 similar transactions (same amount and merchant) in a 2 minutes interval" do
      Service.Account.create(%{account: %{"active-card": true, "available-limit": 150}})
      Service.Account.checkout(%{transaction: %{merchant: "Burger King", amount: 50, time: "2019-03-14T10:00:00.000Z"}})
      
      transaction_operation = ~s({"transaction": {"merchant": "Burger King","amount": 50,"time": "2019-03-14T10:02:00.000Z"}})
      expected = "{\"account\":{\"active-card\":true,\"available-limit\":100},\"violations\":[\"doubled-transaction\"]}"
    
      assert expected == Middleware.process(transaction_operation) 
    end    

  
  end
end
  