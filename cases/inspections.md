# Predicting food inspection outcomes in Chicago

**University team project** · Classification with scikit-learn

Our team compared logistic regression, a decision tree and a random forest on historical food inspection data. The original model inputs exclude violations; a pre-inspection feature audit remains important.

**[View the original Colab charts and saved metrics](https://dnikul.github.io/applied-portfolio/chicago/results.html)** — four aggregate charts and model comparisons, viewable directly in a browser.

## Which model would I choose?

The team report lists a ROC AUC of **0.6950** for the decision tree and **0.6923** for the random forest. The gap is only **approximately 0.0026**. That is too little evidence on its own to claim one model will reliably perform better on new inspections.

For a prioritization task, I would define failure as the positive event and ask how many failures appear among the first 100 flagged sites. I would compare that result against a simple baseline on a later period, then check whether the ranking holds across facility types.

These figures agree with the original saved Colab outputs. The models have not been retrained for this portfolio.

[← Back to portfolio](../README.md)
