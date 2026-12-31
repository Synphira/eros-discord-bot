# frozen_string_literal: true

Sequel.migration do
  change do
    create_table(:season_goals) do
      String :season_key, primary_key: true
      Integer :progress, null: false, default: 0
      Integer :target, null: false, default: 80
      TrueClass :cleared, null: false, default: false
    end
  end
end
