# PPP2PWV

**GNSS Precise Point Positioning for Precipitable Water Vapor Retrieval**


## 1. Overview 

PPP2PWV is a project designed to retrieve atmospheric precipitable
water vapor (PWV) from GNSS observations through precise point
positioning (PPP).

## 2. Workflow 

```mermaid
flowchart TD
    A[GNSS Observations] --> C[PPP Processing]
    B[Precise Products] --> C
    C --> D[ZTD Extraction]
    D --> E[Quality Control]
    F[Meteorological Data] --> G[Surface Pressure]
    F --> H[Weighted Mean Temperature]
    G --> I[ZHD]
    E --> J[ZWD]
    I --> J
    H --> K[Conversion Factor]
    J --> L[PWV Retrieval]
    K --> L
    L --> M[Validation and Visualization]

    style C fill:#bfdbfe,color:#111
    style D fill:#bfdbfe,color:#111
    style J fill:#fde68a,color:#111
    style L fill:#bbf7d0,color:#111
```

## 3. Planned Features 

- [ ] GNSS observation preprocessing
- [ ] Automated PPP processing
- [ ] ZTD extraction
- [ ] Meteorological data processing
- [ ] ZHD estimation
- [ ] Weighted mean temperature estimation
- [ ] PWV retrieval
- [ ] Quality control
- [ ] Accuracy assessment
- [ ] Scientific visualization

## 4. Methodology 

### Zenith Total Delay

$$
ZTD = ZHD + ZWD
$$

### Zenith Wet Delay

$$
ZWD = ZTD - ZHD
$$

### Precipitable Water Vapor

$$
PWV = \Pi \cdot ZWD
$$

## 5. Planned Project Structure 

```text
PPP2PWV/
├── config/          # Configuration templates
├── src/             # Core algorithms
├── scripts/         # Processing scripts
├── examples/        # Synthetic examples
├── docs/            # Documentation
├── tests/           # Unit tests
├── .gitignore
└── README.md
```

## 6. Data Policy 

This repository is intended to contain source code,
configuration templates, documentation and synthetic examples.

Raw research data and unpublished experimental results
are excluded from this repository.

## 7. Development Status 

🚧 Under development

To be updated.
