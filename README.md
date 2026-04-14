# data_processing

Audio data preprocessing and feature extraction workspace.

## Project structure

### Folders

- `data/`  
  Main raw audio dataset folder. It must contain large `.wav` files (**~38 GB** total).

- `data_cropped/`  
  Cropped/segmented audio dataset folder. It must contain `.wav` files (**~4.25 GB** total).

### Files

- `extract.py`  
  Script for extracting features from audio files.

- `verif.py`  
  Verification/validation script for processed audio or extracted outputs.

- `Trial_model.py`  
  Experimental model script used for quick trials on extracted features.

- `features.csv`  
  Generated feature table used by analysis/model scripts.

## Notes

- The dataset folders are intentionally large and are expected to be available locally.
- If your local folder naming uses `data cropped`, rename it to `data_cropped` (or update script paths accordingly).
