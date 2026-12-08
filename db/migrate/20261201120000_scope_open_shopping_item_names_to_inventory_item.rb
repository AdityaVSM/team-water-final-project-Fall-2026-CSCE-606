class ScopeOpenShoppingItemNamesToInventoryItem < ActiveRecord::Migration[8.1]
  # Unlinked items (NULL) never clash here, so removing an inventory item can always clear its links.
  # The model still stops the same unlinked name from being typed twice.
  def change
    remove_index :shopping_items, "household_id, lower((name)::text)", unique: true, where: "(purchased_at IS NULL)",
                                                                       name: "index_shopping_items_on_household_and_open_name"
    add_index :shopping_items, "household_id, lower((name)::text), inventory_item_id",
              unique: true, where: "(purchased_at IS NULL)", name: "index_shopping_items_on_household_open_name_and_item"
  end
end
