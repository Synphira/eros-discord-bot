# frozen_string_literal: true

Sequel.migration do
  change do
    create_table(:player_mail) do
      primary_key :id
      Bignum :player_id, null: false
      foreign_key [:player_id], :players, key: :discord_id, on_delete: :cascade
      String :kind, null: false
      String :item_key
      Integer :amount, null: false, default: 1
      String :subject
      String :note, text: true
      String :source
      DateTime :created_at, null: false
      DateTime :claimed_at
      index %i[player_id claimed_at]
    end
  end
end
