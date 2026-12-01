class ExpenseAnalytics
  PERIODS = [ 3, 6, 12 ].freeze
  DEFAULT_MONTHS = 6
  MONTHLY_FACTOR = {
    "weekly"   => BigDecimal(52) / 12,
    "biweekly" => BigDecimal(26) / 12,
    "monthly"  => BigDecimal(1),
    "yearly"   => BigDecimal(1) / 12
  }.freeze

  attr_reader :months

  def initialize(household, user, months: nil)
    @household = household
    @user = user
    @months = PERIODS.include?(months.to_i) ? months.to_i : DEFAULT_MONTHS
  end

  def empty?
    summary[:count].zero?
  end

  def summary
    @summary ||= begin
      total = expenses.sum(:amount).to_d
      count = expenses.count
      this_month = expenses.where(expense_date: Date.current.all_month).sum(:amount).to_d
      last_month = expenses.where(expense_date: (Date.current - 1.month).all_month).sum(:amount).to_d
      {
        total: total,
        count: count,
        average: count.zero? ? 0.to_d : (total / count).round(2),
        this_month: this_month,
        last_month: last_month,
        change_pct: last_month.zero? ? nil : ((this_month - last_month) / last_month * 100).round
      }
    end
  end

  # One entry per month in the period, oldest first. pct is the bar height (0-100).
  def monthly_totals
    @monthly_totals ||= begin
      sums = expenses.pluck(:expense_date, :amount)
                     .group_by { |date, _| date.beginning_of_month }
                     .transform_values { |rows| rows.sum { |_, amount| amount } }
      max = (sums.values.max || 0).to_d

      (0...months).map do |i|
        month = start_date >> i
        total = sums.fetch(month, 0).to_d
        pct = max.zero? ? 0 : [ (total / max * 100).round, total.positive? ? 3 : 0 ].max
        { month: month, label: month.strftime("%b"), total: total, pct: pct }
      end
    end
  end

  # What each person paid up front, their share of the costs, and the difference.
  def member_rows
    @member_rows ||= begin
      paid   = expenses.group(:created_by_id).sum(:amount)
      shares = ExpenseParticipant.where(expense_id: expenses.select(:id)).group(:user_id).sum(:amount_owed)
      ids    = @household.users.pluck(:id) | paid.keys | shares.keys
      max    = (paid.values.max || 0).to_d

      User.where(id: ids).order(:name, :id).map do |user|
        p = paid.fetch(user.id, 0).to_d
        s = shares.fetch(user.id, 0).to_d
        { user: user, paid: p, share: s, net: p - s, pct: max.zero? ? 0 : (p / max * 100).round }
      end
    end
  end

  # Shares owed to whoever paid (the payer's own share is ignored, like in balances).
  def reimbursements
    @reimbursements ||= begin
      shares = ExpenseParticipant.joins(:expense)
                                 .where(expense_id: expenses.select(:id))
                                 .where("expense_participants.user_id <> expenses.created_by_id")
      paid    = shares.where(payment_status: "paid").sum(:amount_owed).to_d
      pending = shares.where(payment_status: [ "pending", nil ]).sum(:amount_owed).to_d
      total   = paid + pending
      { paid: paid, pending: pending, total: total,
        paid_pct: total.zero? ? 0 : (paid / total * 100).round }
    end
  end

  def top_expenses
    @top_expenses ||= expenses.includes(:created_by).order(amount: :desc, expense_date: :desc).limit(5)
  end

  def recurring
    @recurring ||= @household.expenses.where(recurrence: MONTHLY_FACTOR.keys).order(:title).map do |expense|
      { expense: expense, per_month: (expense.amount * MONTHLY_FACTOR.fetch(expense.recurrence)).round(2) }
    end
  end

  def recurring_monthly_total
    recurring.sum { |row| row[:per_month] }
  end

  # Net balances per roommate from the existing calculator (all unpaid shares).
  def balances_by_person
    @balances_by_person ||= BalanceCalculator.new(@household, @user).by_person
  end

  private

  def start_date
    @start_date ||= Date.current.beginning_of_month - (months - 1).months
  end

  def expenses
    @expenses ||= @household.expenses.where(expense_date: start_date..Date.current.end_of_month)
  end
end