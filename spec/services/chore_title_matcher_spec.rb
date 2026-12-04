require "rails_helper"

RSpec.describe ChoreTitleMatcher do
  it "matches titles that differ by case, punctuation, filler words, or small typos" do
    expect(described_class.similar?("wash dishes!", "Wash the dishes")).to be(true)
    expect(described_class.similar?("was the dishs", "Wash the dishes")).to be(true)
    expect(described_class.similar?("  MOP floors ", "Mop the floors")).to be(true)
  end

  it "does not match different chores" do
    expect(described_class.similar?("Clean the kitchen", "Clean the bathroom")).to be(false)
    expect(described_class.similar?("Take out the trash", "Take out recycling")).to be(false)
    expect(described_class.similar?("Vacuum", "Vacuum the stairs")).to be(false)
    expect(described_class.similar?("Clean room 1", "Clean room 2")).to be(false)
    expect(described_class.similar?("", "Vacuum")).to be(false)
  end

  it "finds the first similar candidate" do
    templates = Chore::TEMPLATES
    expect(described_class.find("wash dishes", templates) { |t| t[:title] }[:key]).to eq("dishes")
    expect(described_class.find("Feed the cat", templates) { |t| t[:title] }).to be_nil
  end
end
