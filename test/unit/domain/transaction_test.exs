defmodule TransactionTest do
  @moduledoc """
    Module for test Transaction operations 
  """
  use ExUnit.Case
  doctest Authorizer.Domain.Transaction

  alias Authorizer.Domain.Transaction

  @not_initialized %{account: %{}, violations: [], transactions: []}

  describe "Transaction" do
    test "should be successfully created" do

      current_account = %{
        account: %{
          "active-card": true, 
          "available-limit": 100
        },
        violations: [], 
        transactions: []
      }

      transaction_operation = %{
        transaction: %{
          merchant: "Burger King", 
          amount: 20, 
          time: "2019-02-13T10:00:00.000Z"
        }
      }

      expected_account_state = %{
        account: %{
          "active-card": true, 
          "available-limit": 80
        }, 
        violations: [], 
        transactions: [
          %{transaction: %{
            amount: 20, 
            merchant: "Burger King", 
            time: "2019-02-13T10:00:00.000Z"
            }
          }
        ]
      }
    
      assert expected_account_state == Transaction.authorize(current_account, transaction_operation)
    end

      test "should not be accepted when the card is not active" do
          current_account_state = %{account: %{"active-card": false, "available-limit": 100}, violations: []}
          transaction_operation = %{transaction: %{merchant: "Burger King", amount: 20, time: "2019-02-13T10:00:00.000Z"}}
    
          expected_account_state = %{account: %{"active-card": false, "available-limit": 100}, violations: ["card-not-active"]}
        
          assert expected_account_state == Transaction.authorize(current_account_state, transaction_operation)      
      end

    test "should not be accepted without a properly initialized account" do
      current_account_state = @not_initialized
      transaction_operation = %{transaction: %{merchant: "Burger King", amount: 20, time: "2019-02-13T10:00:00.000Z"}}

      expected_account_state = %{violations: ["account-not-initialized"], account: %{}, transactions: []}
    
      assert expected_account_state == Transaction.authorize(current_account_state, transaction_operation)      
    end

    test "should not exceed the limit available on the account" do
      current_account_state = %{account: %{"active-card": true, "available-limit": 30}, violations: []}
      transaction_operation = %{transaction: %{merchant: "Burger King", amount: 70, time: "2019-02-13T10:00:00.000Z"}}

      expected_account_state = %{account: %{"active-card": true, "available-limit": 30}, violations: ["insufficient-limit"]}
    
      assert expected_account_state == Transaction.authorize(current_account_state, transaction_operation)      
    end

    test "should not be more than 3 transactions on a 2 minute interval" do

      current_account = %{"active-card": true, "available-limit": 50}
      
      current_transactions = [
        %{transaction: %{merchant: "Burger King", amount: 40, time: "2019-03-14T10:00:00.000Z"}},
        %{transaction: %{merchant: "Burger King", amount: 10, time: "2019-03-14T10:01:00.000Z"}},
        %{transaction: %{merchant: "Burger King", amount: 50, time: "2019-03-14T10:02:00.000Z"}}
      ]
      
      current_account_state = %{
        account: current_account, 
        violations: [], 
        transactions: current_transactions
      }

      transaction_operation = %{
        transaction: %{
          merchant: "Burger King", 
          amount: 30, 
          time: "2019-03-14T10:02:00.000Z"
        }
      }

      expected_account_state = %{
        account: current_account, 
        transactions: current_transactions,
        violations: ["high-frequency-small-interval"]
      }

      assert expected_account_state == Transaction.authorize(current_account_state, transaction_operation)
    end

    test "should not be more than 1 similar transactions (same amount and merchant) in a 2 minutes interval" do

      current_account = %{"active-card": true, "available-limit": 150}
      
      current_transactions = [
        %{transaction: %{merchant: "Burger King", amount: 40, time: "2019-03-14T10:00:00.000Z"}}
      ]
      
      current_account_state = %{
        account: current_account, 
        violations: [], 
        transactions: current_transactions
      }

      transaction_operation = %{
        transaction: %{
          merchant: "Burger King", 
          amount: 40, 
          time: "2019-03-14T10:02:00.000Z"
        }
      }

      expected_account_state = %{
        account: current_account, 
        transactions: current_transactions,
        violations: ["doubled-transaction"]
      }

      assert expected_account_state == Transaction.authorize(current_account_state, transaction_operation)
    end    

  end

end
