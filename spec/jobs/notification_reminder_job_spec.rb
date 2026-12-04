require "rails_helper"

RSpec.describe NotificationReminderJob, type: :job do
  it "calls the due-date reminder service" do
    expect(InAppDueReminderService).to receive(:call)

    described_class.perform_now
  end
end
