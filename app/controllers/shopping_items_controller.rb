class ShoppingItemsController < ApplicationController
  include InventoryPage

  before_action :require_login
  before_action :set_household
  before_action :set_item, only: %i[purchase destroy]

  def create
    @shopping_item = @household.shopping_items.new(item_params)
    @shopping_item.added_by = current_user

    saved = ShoppingItem.transaction do
      @shopping_item.save.tap do |ok|
        if ok
          HouseholdActivityLogger.log(
            household: @household,
            actor: current_user,
            category: "inventory",
            action: "created",
            subject_name: @shopping_item.name,
            description: "Added #{@shopping_item.name} to the shopping list"
          )
        end
      end
    end

    if saved
      redirect_to shopping_list_path
    else
      @room = current_room
      @cart_open = true
      load_inventory
      render "inventory_items/index", status: :unprocessable_content
    end
  end

  def purchase
    bought = ShoppingItem.transaction do
      @item.purchase!(current_user, params.fetch(:quantity, @item.quantity)).tap do |ok|
        if ok
          HouseholdActivityLogger.log(
            household: @household,
            actor: current_user,
            category: "inventory",
            action: "purchased",
            subject_name: @item.name,
            description: "Purchased shopping item: #{@item.name}"
          )
        end
      end
    end
    return already_gone unless bought

    redirect_to shopping_list_path
  rescue ActiveRecord::RecordInvalid => e
    redirect_to shopping_list_path, alert: e.record.errors.full_messages.to_sentence
  rescue ActiveRecord::RecordNotFound
    already_gone
  end

  def destroy
    @item.with_lock do
      unless @item.purchased_at.present?
        name = @item.name
        @item.destroy!

        HouseholdActivityLogger.log(
          household: @household,
          actor: current_user,
          category: "inventory",
          action: "removed",
          subject_name: name,
          description: "Removed #{name} from the shopping list"
        )
      end
    end
    redirect_to shopping_list_path
  end

  private

  # Only items still to buy can be bought or removed; bought items stay as history.
  def set_item
    @item = @household.shopping_items.to_buy.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    already_gone
  end

  def already_gone
    redirect_to shopping_list_path, alert: "That item was already bought or removed by a roommate."
  end

  def item_params
    params.require(:shopping_item).permit(:name, :quantity, :priority, :category, :inventory_item_id)
  end

  def current_room
    params[:room] if InventoryItem::ROOMS.key?(params[:room])
  end

  def shopping_list_path
    household_inventory_items_path(@household, room: current_room, cart: "open")
  end
end
