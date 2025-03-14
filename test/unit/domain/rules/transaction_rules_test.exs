defmodule TransactionRulesTest do
    @moduledoc """
      Module for test Account rules
    """
    use ExUnit.Case
    doctest Authorizer.Domain.Transaction.Rules
  
    alias Authorizer.Domain.Transaction.Rules
  
    @not_initialized %{account: %{}, violations: [], transactions: []}

    @card_not_active "card-not-active"
    @account_not_initialized "account-not-initialized"
    @insufficient_limit "insufficient-limit"
    @high_frequency_small_interval "high-frequency-small-interval"
    @doubled_transaction "doubled-transaction"

    describe "transaction rules" do
    
    test "should return error when the account card is not activated" do
      current_account_state = %{account: %{"active-card": false, "available-limit": 100}, violations: []}
      expected = {:error, @card_not_active}

      assert expected == Rules.validate_card_actived(current_account_state)
    end

    test "should return error when the account is not initialized" do
      current_account_state = @not_initialized
      
      expected = {:error, @account_not_initialized}

      assert expected == Rules.validate_account_not_initialized(current_account_state)
    end

    test "should return error when the amount is insufficient" do
      current_account_state = %{account: %{"active-card": true, "available-limit": 30}, violations: []}
      transaction_operation = %{transaction: %{merchant: "Burger King", amount: 70, time: "2019-02-13T10:00:00.000Z"}}
      
      expected = {:error, @insufficient_limit}

      assert expected == Rules.validate_account_insufficient_limit(current_account_state, transaction_operation)
    end

    test "should return error when there are more than 3 transactions in a 2 minute interval" do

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
      
      expected = {:error, @high_frequency_small_interval}

      assert expected == Rules.validate_high_frequency_small_interval(current_account_state, transaction_operation)
    end
      
    test "should return error when there is a transaction with duplicate amount" do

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
      
      expected = {:error, @doubled_transaction}

      assert expected == Rules.validate_doubled_transaction(current_account_state, transaction_operation)
    end

    end
  end
  