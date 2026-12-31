# frozen_string_literal: true

Sequel.migration do
  change do
    create_table(:weekly_goals) do
      Integer :week_index, primary_key: true
      String :modifier_key, null: false
      Integer :progress, null: false, default: 0
      Integer :target, null: false
      Integer :reward, null: false
      TrueClass :paid, null: false, default: false
      DateTime :completed_at
    end
  end
end
