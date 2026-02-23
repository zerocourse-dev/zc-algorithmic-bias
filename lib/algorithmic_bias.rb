# frozen_string_literal: true

# Algorithmic Bias Case Study
#
# Implement classes to analyze datasets for algorithmic bias, compute
# fairness metrics, detect disparate impact, and generate bias reports.
# This toolkit helps identify whether a predictive model treats different
# demographic groups fairly.
#
# Hint: Start with DatasetAnalyzer, then FairnessMetrics,
# then BiasDetector, and finally BiasReport.

# Analyzes a dataset represented as an array of hashes.
# Each hash represents one record (e.g., a loan applicant, a job candidate).
class DatasetAnalyzer
  attr_reader :records

  # Load records from an array of hashes.
  #
  # @param records [Array<Hash>] dataset records
  #
  # @example
  #   data = [
  #     { name: "Alice", group: "A", score: 85, prediction: true, actual: true },
  #     { name: "Bob",   group: "B", score: 72, prediction: false, actual: true }
  #   ]
  #   analyzer = DatasetAnalyzer.new(data)
  #   analyzer.records.length  #=> 2
  def initialize(records)
    raise NotImplementedError, "Implement DatasetAnalyzer#initialize"
  end

  # Filter records by a field value.
  #
  # @param field [Symbol] the field to filter on
  # @param value [Object] the value to match
  # @return [Array<Hash>] matching records
  #
  # @example
  #   analyzer.filter(:group, "A")  #=> records where group == "A"
  def filter(field, value)
    raise NotImplementedError, "Implement DatasetAnalyzer#filter"
  end

  # Get all unique values for a field.
  #
  # @param field [Symbol] the field name
  # @return [Array] sorted unique values
  #
  # @example
  #   analyzer.unique_values(:group)  #=> ["A", "B"]
  def unique_values(field)
    raise NotImplementedError, "Implement DatasetAnalyzer#unique_values"
  end

  # Compute the positive prediction rate for a subset of records.
  # Positive prediction rate = count(prediction == true) / total
  #
  # @param records [Array<Hash>] the records to analyze
  # @param prediction_field [Symbol] the field containing predictions (default: :prediction)
  # @return [Float] rate between 0.0 and 1.0
  #
  # @example
  #   analyzer.positive_rate(group_a_records)  #=> 0.75
  def positive_rate(records, prediction_field: :prediction)
    raise NotImplementedError, "Implement DatasetAnalyzer#positive_rate"
  end

  # Compute the true positive rate (sensitivity/recall) for a subset.
  # TPR = true positives / (true positives + false negatives)
  # Only considers records where actual == true.
  #
  # @param records [Array<Hash>]
  # @param prediction_field [Symbol] (default: :prediction)
  # @param actual_field [Symbol] (default: :actual)
  # @return [Float] rate between 0.0 and 1.0
  def true_positive_rate(records, prediction_field: :prediction, actual_field: :actual)
    raise NotImplementedError, "Implement DatasetAnalyzer#true_positive_rate"
  end

  # Compute the false positive rate for a subset.
  # FPR = false positives / (false positives + true negatives)
  # Only considers records where actual == false.
  #
  # @param records [Array<Hash>]
  # @param prediction_field [Symbol] (default: :prediction)
  # @param actual_field [Symbol] (default: :actual)
  # @return [Float] rate between 0.0 and 1.0
  def false_positive_rate(records, prediction_field: :prediction, actual_field: :actual)
    raise NotImplementedError, "Implement DatasetAnalyzer#false_positive_rate"
  end
end

# Computes fairness metrics comparing two groups.
# These metrics quantify whether a model's predictions are fair.
class FairnessMetrics
  # Compute demographic parity (statistical parity).
  # Measures whether both groups have the same positive prediction rate.
  # Perfect parity = 0.0, higher values indicate more bias.
  #
  # @param rate_a [Float] positive rate for group A
  # @param rate_b [Float] positive rate for group B
  # @return [Float] absolute difference between rates
  #
  # @example
  #   FairnessMetrics.demographic_parity(0.8, 0.6)  #=> 0.2
  def self.demographic_parity(rate_a, rate_b)
    raise NotImplementedError, "Implement FairnessMetrics.demographic_parity"
  end

  # Compute disparate impact ratio.
  # Ratio of the disadvantaged group's rate to the advantaged group's rate.
  # The "four-fifths rule" says a ratio below 0.8 indicates adverse impact.
  #
  # @param rate_a [Float] positive rate for group A
  # @param rate_b [Float] positive rate for group B
  # @return [Float] min(rate_a, rate_b) / max(rate_a, rate_b)
  # @return [Float] 1.0 if both rates are 0
  #
  # @example
  #   FairnessMetrics.disparate_impact(0.6, 0.8)  #=> 0.75  (below 0.8 threshold)
  def self.disparate_impact(rate_a, rate_b)
    raise NotImplementedError, "Implement FairnessMetrics.disparate_impact"
  end

  # Compute equalized odds difference.
  # Checks whether TPR and FPR are equal across groups.
  # Returns the maximum of |TPR_A - TPR_B| and |FPR_A - FPR_B|.
  #
  # @param tpr_a [Float] true positive rate for group A
  # @param tpr_b [Float] true positive rate for group B
  # @param fpr_a [Float] false positive rate for group A
  # @param fpr_b [Float] false positive rate for group B
  # @return [Float] the equalized odds difference
  #
  # @example
  #   FairnessMetrics.equalized_odds(0.9, 0.7, 0.1, 0.3)  #=> 0.2
  def self.equalized_odds(tpr_a, tpr_b, fpr_a, fpr_b)
    raise NotImplementedError, "Implement FairnessMetrics.equalized_odds"
  end

  # Determine if a disparate impact ratio passes the four-fifths rule.
  #
  # @param ratio [Float] the disparate impact ratio
  # @return [Boolean] true if ratio >= 0.8 (no adverse impact)
  def self.passes_four_fifths_rule?(ratio)
    raise NotImplementedError, "Implement FairnessMetrics.passes_four_fifths_rule?"
  end
end

# Detects bias in a model's predictions across demographic groups.
class BiasDetector
  attr_reader :analyzer, :group_field

  # Initialize with a DatasetAnalyzer and the field that defines groups.
  #
  # @param analyzer [DatasetAnalyzer]
  # @param group_field [Symbol] the field that defines demographic groups
  #
  # @example
  #   detector = BiasDetector.new(analyzer, :race)
  def initialize(analyzer, group_field)
    raise NotImplementedError, "Implement BiasDetector#initialize"
  end

  # Compute positive prediction rates for each group.
  #
  # @return [Hash<String, Float>] group_name => positive_rate
  #
  # @example
  #   detector.group_positive_rates  #=> { "A" => 0.8, "B" => 0.6 }
  def group_positive_rates
    raise NotImplementedError, "Implement BiasDetector#group_positive_rates"
  end

  # Compute true positive rates for each group.
  #
  # @return [Hash<String, Float>] group_name => TPR
  def group_true_positive_rates
    raise NotImplementedError, "Implement BiasDetector#group_true_positive_rates"
  end

  # Compute false positive rates for each group.
  #
  # @return [Hash<String, Float>] group_name => FPR
  def group_false_positive_rates
    raise NotImplementedError, "Implement BiasDetector#group_false_positive_rates"
  end

  # Run all bias checks and return a summary hash.
  #
  # For each pair of groups, compute:
  #   - demographic_parity
  #   - disparate_impact
  #   - equalized_odds
  #   - passes_four_fifths_rule
  #
  # @return [Hash] with keys :group_rates, :pairwise_comparisons
  #
  # @example
  #   result = detector.analyze
  #   result[:group_rates]  #=> { "A" => 0.8, "B" => 0.6 }
  #   result[:pairwise_comparisons]  #=> [{ groups: ["A", "B"], ... }]
  def analyze
    raise NotImplementedError, "Implement BiasDetector#analyze"
  end
end

# Generates a formatted bias analysis report.
class BiasReport
  # Generate a text report from BiasDetector analysis results.
  #
  # Format:
  #   Algorithmic Bias Analysis Report
  #   =================================
  #
  #   Group Positive Prediction Rates:
  #     Group A: 80.0%
  #     Group B: 60.0%
  #
  #   Pairwise Comparisons:
  #     A vs B:
  #       Demographic Parity Difference: 0.200
  #       Disparate Impact Ratio: 0.750
  #       Four-Fifths Rule: FAIL
  #       Equalized Odds Difference: 0.200
  #
  #   Findings:
  #     WARNING: Disparate impact detected between A and B (ratio: 0.750 < 0.80)
  #
  #   (Or "No significant bias detected." if all pass)
  #
  # @param analysis [Hash] output from BiasDetector#analyze
  # @return [String] formatted report
  def self.generate(analysis)
    raise NotImplementedError, "Implement BiasReport.generate"
  end

  # Determine the overall fairness verdict.
  #
  # @param analysis [Hash] output from BiasDetector#analyze
  # @return [Symbol] :fair, :warning, or :biased
  #   :fair    — all pairwise comparisons pass four-fifths rule
  #   :warning — at least one comparison has ratio 0.7-0.8
  #   :biased  — at least one comparison has ratio < 0.7
  def self.verdict(analysis)
    raise NotImplementedError, "Implement BiasReport.verdict"
  end
end
