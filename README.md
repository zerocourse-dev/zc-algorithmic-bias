# Algorithmic Bias Case Study

A ZeroCourse project for Course 12.4: Ethics, Society, and Professional Responsibility (Week 11-12).

## What You'll Build

Implement a bias analysis toolkit that detects algorithmic bias in predictive models. You'll compute fairness metrics like demographic parity, disparate impact, and equalized odds, then generate reports identifying whether a model treats different demographic groups fairly.

| Class | Description |
|-------|-------------|
| `DatasetAnalyzer` | Load, filter, and compute rates (positive, TPR, FPR) on datasets |
| `FairnessMetrics` | Compute demographic parity, disparate impact, equalized odds |
| `BiasDetector` | Analyze a model's predictions across demographic groups |
| `BiasReport` | Generate formatted bias analysis reports with verdicts |

## Getting Started

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Run the tests (they will all fail initially):
   ```bash
   bundle exec rspec
   ```

3. Open `lib/algorithmic_bias.rb` and implement each class.

4. Run the tests again to check your progress.

## Key Concepts

- **Demographic Parity**: Both groups should have the same positive prediction rate
- **Disparate Impact**: Ratio of rates between groups (four-fifths rule: ratio must be >= 0.8)
- **True Positive Rate (TPR)**: Of those who are actually positive, how many did we correctly predict?
- **False Positive Rate (FPR)**: Of those who are actually negative, how many did we incorrectly flag?
- **Equalized Odds**: Both TPR and FPR should be equal across groups

## Tips

- Start with `DatasetAnalyzer` — `filter` and `positive_rate` are straightforward.
- TPR only looks at records where `actual == true`; FPR only looks at records where `actual == false`.
- `FairnessMetrics` methods are all pure math — no dataset access needed.
- `BiasDetector#analyze` ties everything together: compute rates per group, then compare pairwise.
- `BiasReport.generate` is string formatting — match the format shown in the method docs.

## Running Tests

```bash
bundle exec rspec                           # Run all tests
bundle exec rspec --format doc              # Verbose output
bundle exec rspec spec/ -e "FairnessMetrics"  # Run only metrics tests
```
