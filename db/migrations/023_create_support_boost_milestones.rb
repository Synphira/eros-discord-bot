# frozen_string_literal: true

Sequel.migration do
  change do
    create_table(:support_boost_state) do
      Integer :id, primary_key: true
      Integer :boost_count, null: false, default: 0
      String :paid_milestones, null: false, default: ''
      DateTime :updated_at
    end
  end
end
