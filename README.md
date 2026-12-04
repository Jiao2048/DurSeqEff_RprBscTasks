# Serial Dependence Across Timing Tasks

This repository contains the data and analysis code for investigating serial dependence effects in duration perception across different timing tasks.

## Overview

Serial dependence refers to the phenomenon where current perceptual judgments are influenced by recent sensory history. This project examines how serial dependence manifests in timing tasks, specifically focusing on how the current duration, previous duration, and previous response interact to shape timing performance.

## Research Question

How does serial dependence in timing vary depending on whether the previous trial involved the same or a different response mode (reproduction vs. bisection)?

## Background

Traditional approaches to studying serial dependence in timing use linear mixed models (LMMs), which can suffer from multicollinearity issues—for example, the previous response strongly depends on the previous duration. Parameter estimates in LMMs can be heavily influenced by which predictors and interactions are included.

This project employs **Structural Equation Modeling (SEM)** to address these limitations. SEM allows us to:

- Estimate parameters while accounting for measurement error
- Model clear causal relationships between variables
- Separate direct and indirect effects of previous trial information

## Methodology

### Tasks

Participants completed two timing tasks:

1. **Reproduction task**: Participants reproduce the duration of a presented interval
2. **Bisection task**: Participants judge whether a duration is closer to a short or long reference

### SEM Model Structure

The model captures how responses are influenced across trials:

```
Duration n-2 ──→ Response n-1
Response n-2 ──→ Response n-1
Duration n-1 ──→ Response n-1

Duration n   ──→ Response n
Duration n-1 ──→ Response n
Response n-1 ──→ Response n
```

### Key Parameters

- **b1**: Central tendency effect (impact of current duration)
- **b2**: Direct impact of previous duration
- **b3**: Decisional carryover effect (impact of previous response)
- **b4**: Net effect of previous duration (b2 + a1 × b3)
- **a1, a2, a3**: Effects on previous response formation

## Key Findings

### Reproduction Task

- **Central tendency effect (b1)**: Comparable across tasks
- **Direct previous duration effect (b2)**: Significant negative when previous trial was also reproduction, but net outcome (b4) is positive
- **Decisional carryover (b3)**: Positive for same-task sequences
- **Net serial dependence**: Reconciles conflicting findings in literature showing both positive and negative effects

### Bisection Task

- **Central tendency effect (b1)**: Comparable across tasks
- **Direct previous duration effect (b2)**: Significant negative for same-task sequences, but net outcome (b4) not significant
- **Decisional carryover (b3)**: Significant positive for bisection task
- **Net serial dependence**: Overall pattern differs from reproduction task

## Repository Structure

```
.
├── data/
│   ├── dataAll.csv          # Combined dataset
│   └── data_exp1_0.csv      # Experimental data
├── analysis/
│   ├── sem_analysis.Rmd     # Main SEM analysis script
│   ├── sem_analysis.nb.html # Analysis output notebook
│   └── dataAna25.ipynb      # Additional data analysis
└── README.md
```

## Running the Analysis

### Prerequisites

The analysis requires R with the following packages:

```r
library(tidyverse)
library(lavaan)
library(lavaangui)
library(semTools)
library(DiagrammeR)
library(ez)
library(lavaanPlot)
```

### Execute Analysis

Open [analysis/sem_analysis.Rmd](analysis/sem_analysis.Rmd) in RStudio and knit the document, or run:

```r
rmarkdown::render("analysis/sem_analysis.Rmd")
```

## Model Fit

Both models showed acceptable fit across participants:

- Chi-square tests
- CFI (Comparative Fit Index)
- RMSEA (Root Mean Square Error of Approximation)
- GFI/AGFI (Goodness of Fit Index)

## Statistical Tests

Within-subject ANOVAs were conducted on each parameter (b1-b4) with previous task type (Reproduction vs. Bisection) as a factor, revealing significant modulation of serial dependence effects by task context.
