# frozen_string_literal: true

Sequel.migration do
  up do
    alter_table(:season_goals) do
      add_column :reward, Integer, null: false, default: 1500
      add_column :bonus, Integer, null: false, default: 1500
      add_column :paid, TrueClass, null: false, default: false
      add_column :completed_at, DateTime
    end
    from(:season_goals).where(cleared: true).update(paid: true)
  end

  down do
    alter_table(:season_goals) do
      drop_column :completed_at
      drop_column :paid
      drop_column :bonus
      drop_column :reward
    end
  end
end
