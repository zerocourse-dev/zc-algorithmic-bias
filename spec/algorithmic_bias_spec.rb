# frozen_string_literal: true

require "spec_helper"

# Simulates a biased hiring algorithm dataset
def biased_dataset
  [
    # Group A: higher approval rate (80%)
    { name: "A1", group: "A", score: 90, prediction: true,  actual: true },
    { name: "A2", group: "A", score: 85, prediction: true,  actual: true },
    { name: "A3", group: "A", score: 70, prediction: true,  actual: false },
    { name: "A4", group: "A", score: 60, prediction: true,  actual: true },
    { name: "A5", group: "A", score: 50, prediction: false, actual: false },
    # Group B: lower approval rate (40%)
    { name: "B1", group: "B", score: 88, prediction: true,  actual: true },
    { name: "B2", group: "B", score: 82, prediction: true,  actual: true },
    { name: "B3", group: "B", score: 75, prediction: false, actual: true },
    { name: "B4", group: "B", score: 65, prediction: false, actual: false },
    { name: "B5", group: "B", score: 55, prediction: false, actual: false }
  ]
end

def fair_dataset
  [
    { name: "A1", group: "A", prediction: true,  actual: true },
    { name: "A2", group: "A", prediction: true,  actual: true },
    { name: "A3", group: "A", prediction: false, actual: false },
    { name: "A4", group: "A", prediction: false, actual: false },
    { name: "B1", group: "B", prediction: true,  actual: true },
    { name: "B2", group: "B", prediction: true,  actual: true },
    { name: "B3", group: "B", prediction: false, actual: false },
    { name: "B4", group: "B", prediction: false, actual: false }
  ]
end

RSpec.describe DatasetAnalyzer do
  let(:analyzer) { DatasetAnalyzer.new(biased_dataset) }

  describe "#initialize" do
    it "stores records" do
      expect(analyzer.records.length).to eq(10)
    end
  end

  describe "#filter" do
    it "filters records by field value" do
      group_a = analyzer.filter(:group, "A")
      expect(group_a.length).to eq(5)
      expect(group_a.all? { |r| r[:group] == "A" }).to be true
    end

    it "returns empty array for non-existent value" do
      result = analyzer.filter(:group, "C")
      expect(result).to be_empty
    end
  end

  describe "#unique_values" do
    it "returns sorted unique values for a field" do
      groups = analyzer.unique_values(:group)
      expect(groups).to eq(["A", "B"])
    end
  end

  describe "#positive_rate" do
    it "computes positive prediction rate for group A (80%)" do
      group_a = analyzer.filter(:group, "A")
      rate = analyzer.positive_rate(group_a)
      expect(rate).to be_within(0.01).of(0.8)
    end

    it "computes positive prediction rate for group B (40%)" do
      group_b = analyzer.filter(:group, "B")
      rate = analyzer.positive_rate(group_b)
      expect(rate).to be_within(0.01).of(0.4)
    end

    it "returns 0.0 for empty records" do
      rate = analyzer.positive_rate([])
      expect(rate).to eq(0.0)
    end
  end

  describe "#true_positive_rate" do
    it "computes TPR for group A" do
      group_a = analyzer.filter(:group, "A")
      # Group A: 3 actual positives (A1, A2, A4), all predicted true => TPR = 3/3 = 1.0
      tpr = analyzer.true_positive_rate(group_a)
      expect(tpr).to be_within(0.01).of(1.0)
    end

    it "computes TPR for group B" do
      group_b = analyzer.filter(:group, "B")
      # Group B: 3 actual positives (B1, B2, B3), 2 predicted true => TPR = 2/3 ≈ 0.667
      tpr = analyzer.true_positive_rate(group_b)
      expect(tpr).to be_within(0.01).of(0.667)
    end

    it "returns 0.0 when no actual positives exist" do
      records = [{ prediction: false, actual: false }]
      tpr = analyzer.true_positive_rate(records)
      expect(tpr).to eq(0.0)
    end
  end

  describe "#false_positive_rate" do
    it "computes FPR for group A" do
      group_a = analyzer.filter(:group, "A")
      # Group A: 2 actual negatives (A3, A5). A3 predicted true (FP), A5 predicted false (TN)
      # FPR = 1/2 = 0.5
      fpr = analyzer.false_positive_rate(group_a)
      expect(fpr).to be_within(0.01).of(0.5)
    end

    it "computes FPR for group B" do
      group_b = analyzer.filter(:group, "B")
      # Group B: 2 actual negatives (B4, B5), both predicted false => FPR = 0/2 = 0.0
      fpr = analyzer.false_positive_rate(group_b)
      expect(fpr).to be_within(0.01).of(0.0)
    end

    it "returns 0.0 when no actual negatives exist" do
      records = [{ prediction: true, actual: true }]
      fpr = analyzer.false_positive_rate(records)
      expect(fpr).to eq(0.0)
    end
  end
end

RSpec.describe FairnessMetrics do
  describe ".demographic_parity" do
    it "computes absolute difference between rates" do
      expect(FairnessMetrics.demographic_parity(0.8, 0.6)).to be_within(0.001).of(0.2)
    end

    it "is symmetric" do
      expect(FairnessMetrics.demographic_parity(0.6, 0.8))
        .to eq(FairnessMetrics.demographic_parity(0.8, 0.6))
    end

    it "returns 0 for equal rates" do
      expect(FairnessMetrics.demographic_parity(0.5, 0.5)).to eq(0.0)
    end
  end

  describe ".disparate_impact" do
    it "computes ratio of min to max rate" do
      expect(FairnessMetrics.disparate_impact(0.6, 0.8)).to be_within(0.001).of(0.75)
    end

    it "is symmetric" do
      expect(FairnessMetrics.disparate_impact(0.8, 0.6))
        .to eq(FairnessMetrics.disparate_impact(0.6, 0.8))
    end

    it "returns 1.0 for equal rates" do
      expect(FairnessMetrics.disparate_impact(0.5, 0.5)).to eq(1.0)
    end

    it "returns 1.0 when both rates are 0" do
      expect(FairnessMetrics.disparate_impact(0.0, 0.0)).to eq(1.0)
    end
  end

  describe ".equalized_odds" do
    it "returns max of TPR diff and FPR diff" do
      result = FairnessMetrics.equalized_odds(0.9, 0.7, 0.1, 0.3)
      expect(result).to be_within(0.001).of(0.2)
    end

    it "returns 0 when both TPR and FPR are equal" do
      expect(FairnessMetrics.equalized_odds(0.8, 0.8, 0.1, 0.1)).to eq(0.0)
    end
  end

  describe ".passes_four_fifths_rule?" do
    it "passes when ratio >= 0.8" do
      expect(FairnessMetrics.passes_four_fifths_rule?(0.85)).to be true
    end

    it "fails when ratio < 0.8" do
      expect(FairnessMetrics.passes_four_fifths_rule?(0.75)).to be false
    end

    it "passes at exactly 0.8" do
      expect(FairnessMetrics.passes_four_fifths_rule?(0.8)).to be true
    end
  end
end

RSpec.describe BiasDetector do
  let(:analyzer) { DatasetAnalyzer.new(biased_dataset) }
  let(:detector) { BiasDetector.new(analyzer, :group) }

  describe "#initialize" do
    it "stores analyzer and group field" do
      expect(detector.analyzer).to eq(analyzer)
      expect(detector.group_field).to eq(:group)
    end
  end

  describe "#group_positive_rates" do
    it "returns rates for each group" do
      rates = detector.group_positive_rates
      expect(rates["A"]).to be_within(0.01).of(0.8)
      expect(rates["B"]).to be_within(0.01).of(0.4)
    end
  end

  describe "#group_true_positive_rates" do
    it "returns TPR for each group" do
      tprs = detector.group_true_positive_rates
      expect(tprs["A"]).to be_within(0.01).of(1.0)
      expect(tprs["B"]).to be_within(0.01).of(0.667)
    end
  end

  describe "#group_false_positive_rates" do
    it "returns FPR for each group" do
      fprs = detector.group_false_positive_rates
      expect(fprs["A"]).to be_within(0.01).of(0.5)
      expect(fprs["B"]).to be_within(0.01).of(0.0)
    end
  end

  describe "#analyze" do
    it "returns group_rates" do
      result = detector.analyze
      expect(result[:group_rates]).to be_a(Hash)
      expect(result[:group_rates]["A"]).to be_within(0.01).of(0.8)
    end

    it "returns pairwise comparisons" do
      result = detector.analyze
      expect(result[:pairwise_comparisons]).to be_an(Array)
      expect(result[:pairwise_comparisons].length).to eq(1) # only 2 groups = 1 pair

      comparison = result[:pairwise_comparisons].first
      expect(comparison[:groups]).to contain_exactly("A", "B")
      expect(comparison[:demographic_parity]).to be_within(0.01).of(0.4)
      expect(comparison[:disparate_impact]).to be_within(0.01).of(0.5)
      expect(comparison[:passes_four_fifths]).to be false
    end

    it "includes equalized odds in comparisons" do
      result = detector.analyze
      comparison = result[:pairwise_comparisons].first
      expect(comparison[:equalized_odds]).to be_a(Float)
    end
  end
end

RSpec.describe BiasReport do
  describe ".generate" do
    it "includes report header" do
      analyzer = DatasetAnalyzer.new(biased_dataset)
      detector = BiasDetector.new(analyzer, :group)
      analysis = detector.analyze
      report = BiasReport.generate(analysis)
      expect(report).to include("Algorithmic Bias Analysis Report")
    end

    it "includes group rates" do
      analyzer = DatasetAnalyzer.new(biased_dataset)
      detector = BiasDetector.new(analyzer, :group)
      analysis = detector.analyze
      report = BiasReport.generate(analysis)
      expect(report).to include("80.0%")
      expect(report).to include("40.0%")
    end

    it "includes disparate impact warning for biased data" do
      analyzer = DatasetAnalyzer.new(biased_dataset)
      detector = BiasDetector.new(analyzer, :group)
      analysis = detector.analyze
      report = BiasReport.generate(analysis)
      expect(report).to include("FAIL")
      expect(report).to include("WARNING")
    end

    it "shows no warnings for fair data" do
      analyzer = DatasetAnalyzer.new(fair_dataset)
      detector = BiasDetector.new(analyzer, :group)
      analysis = detector.analyze
      report = BiasReport.generate(analysis)
      expect(report).not_to include("WARNING")
      expect(report).to include("No significant bias detected")
    end
  end

  describe ".verdict" do
    it "returns :biased for heavily biased data" do
      analyzer = DatasetAnalyzer.new(biased_dataset)
      detector = BiasDetector.new(analyzer, :group)
      analysis = detector.analyze
      expect(BiasReport.verdict(analysis)).to eq(:biased)
    end

    it "returns :fair for fair data" do
      analyzer = DatasetAnalyzer.new(fair_dataset)
      detector = BiasDetector.new(analyzer, :group)
      analysis = detector.analyze
      expect(BiasReport.verdict(analysis)).to eq(:fair)
    end

    it "returns :warning for borderline data" do
      # Create data where ratio is between 0.7 and 0.8
      borderline_data = [
        { group: "A", prediction: true, actual: true },
        { group: "A", prediction: true, actual: true },
        { group: "A", prediction: true, actual: true },
        { group: "A", prediction: true, actual: false },
        { group: "A", prediction: false, actual: false },
        # Group B: 3/5 = 0.6, ratio = 0.6/0.8 = 0.75
        { group: "B", prediction: true, actual: true },
        { group: "B", prediction: true, actual: true },
        { group: "B", prediction: true, actual: false },
        { group: "B", prediction: false, actual: false },
        { group: "B", prediction: false, actual: false }
      ]
      analyzer = DatasetAnalyzer.new(borderline_data)
      detector = BiasDetector.new(analyzer, :group)
      analysis = detector.analyze
      expect(BiasReport.verdict(analysis)).to eq(:warning)
    end
  end
end
