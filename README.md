# CPR-FL: Clustered, Personalized, Robust Federated Learning for EV Charging Demand

Code, experiment scripts, and results for the paper **"Privacy-Preserving Federated Learning for Electric Vehicles and Power Systems"**.

CPR-FL combines (i) k-means initialization of cluster models from client updates, (ii) per-client cluster selection by local loss, (iii) proximally anchored local fine-tuning (personalization), (iv) clipped trimmed-mean aggregation for robustness, and (v) an optional client-level differential-privacy variant with Rényi accounting. The repository contains two groups of experiments:

| Folder | What it contains | Paper section |
|---|---|---|
| `synthetic/` | Controlled synthetic benchmark (60 clients, 3 latent groups), the analytical check of Proposition 1, sensitivity analysis | Sections 3.8, 4, 5 |
| `real/` | Real-data evaluation on the public **UrbanEV** dataset (275 Shenzhen zones, hourly charging demand) | Section 6 |

## Quick start

```bash
git clone https://github.com/<your-username>/cpr-fl.git
cd cpr-fl
python -m venv .venv && source .venv/bin/activate     # optional
pip install -r requirements.txt
bash run_all.sh                                         # downloads UrbanEV, runs everything
```

`run_all.sh` takes roughly 20-30 minutes on one CPU core (about 2 minutes for the synthetic study and the rest for the real-data experiments). No GPU is needed.

You can also run parts separately:

```bash
bash scripts/download_urbanev.sh                         # fetch the dataset (CC0)
cd synthetic && python run.py && python figs.py          # synthetic main experiments and figures
cd ../real   && python r1.py                             # real-data main comparison (UrbanEV)
```

If you keep UrbanEV elsewhere, set `URBANEV_DIR=/path/to/UrbanEV/data`.

## Repository layout

```
cpr-fl/
├── run_all.sh                 # reproduces all results and figures
├── requirements.txt
├── scripts/download_urbanev.sh
├── synthetic/
│   ├── fl.py                  # data generator + FL engine (FedAvg, FedProx, CPR-FL, DP, attacks)
│   ├── run.py                 # main synthetic experiments (Figures 1-6, Table 1)
│   ├── run2.py                # sensitivity analysis (Figure 7)
│   ├── theory.py              # numerical check of Proposition 1
│   └── figs.py, fig3b.py, fig7.py
├── real/
│   ├── data.py                # UrbanEV features, chronological split, per-client scaling
│   ├── flr.py                 # FL engine for real data (k-means / random / DP-k-means init)
│   ├── common.py
│   ├── r1.py                  # main comparison, K selection, convergence
│   ├── r2.py, merge_r2.py     # cold start (short histories)
│   ├── r3.py                  # onboarding of 55 held-out zones
│   ├── r4a.py                 # privacy-utility trade-off
│   ├── r4b.py                 # robustness to malicious clients
│   ├── r4c.py                 # participation sweep
│   ├── r4d.py                 # ablation
│   ├── r5.py                  # clusters, hour-of-day and network-level analysis
│   ├── dpinit.py              # private k-means initialization test (negative result)
│   └── figs_real.py           # all real-data figures + statistical tests
└── results/                   # JSON results and figures (written by run_all.sh)
```

## Data

The real-data experiments use **UrbanEV** (CC0): hourly charging volume, occupancy, prices, and weather for 275 traffic zones in Shenzhen, 1 September 2022 to 28 February 2023. Please cite the dataset:

> Li, H., Qu, H., Tan, X., You, L., Zhu, R., & Fan, W. (2025). UrbanEV: An open benchmark dataset for urban electric vehicle charging demand prediction. *Scientific Data, 12*, 523. https://doi.org/10.1038/s41597-025-04874-4

Source: https://github.com/IntelligentSystemsLab/UrbanEV

## Headline results (UrbanEV, one-hour-ahead forecasting, normalized RMSE)

| Method | Mean RMSE |
|---|---|
| Persistence | 0.160 |
| Local ridge | 0.143 |
| FedAvg | 0.2405 |
| FedAvg + fine-tuning | 0.1445 |
| **CPR-FL (K = 8)** | **0.1413** |

With full histories the gain of CPR-FL over local training is small (1.4%). The benefit is concentrated where local data are scarce: 14-19% lower error than local training with 3-14 days of history, and 59.5% lower error for newly onboarded zones with 72 hours of data. No differentially private variant beat local training, and persistence has the lowest MAE. See the paper for the full analysis and the limitations.

## Notes and limitations

- The forecaster is a linear autoregressive model with exogenous inputs; results may differ for non-linear models.
- The federation is simulated on one machine; no real devices or networks are involved.
- The privacy budgets are conservative (no sampling amplification) and treat cluster indices as public.
- Sweeps over participation, attacks, and the ablation use only 2-3 random seeds.
- Results should reproduce up to library-version and floating-point differences.

## Citation

If you use this code, please cite the paper (update with the final reference once published):

```bibtex
@article{cprfl2026,
  title   = {Privacy-Preserving Federated Learning for Electric Vehicles and Power Systems},
  author  = {[Your Name]},
  year    = {2026},
  note    = {Manuscript}
}
```

## License

Code is released under the MIT License (see `LICENSE`). The UrbanEV dataset is released by its authors under CC0.
