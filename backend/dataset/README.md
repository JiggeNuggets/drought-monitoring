# Soil Dataset Preparation

Use this folder to prepare labeled soil surface images for future model training.
The workflow is designed for an 8GB RAM laptop: inspect and preprocess files one
image at a time instead of loading the full dataset into memory.

## Folder Layout

```text
dataset/
  raw/
    dry/
    moderate/
    wet/
  processed/
    dry/
    moderate/
    wet/
  external/
  hf_soil_dataset/
```

## Labels

Use only these labels:

- Dry Soil
- Moderate Soil
- Wet Soil

Place original downloaded or manually labeled images in the matching `dataset/raw/` class folder:

- `dataset/raw/dry/`
- `dataset/raw/moderate/`
- `dataset/raw/wet/`

This dataset is for visible soil surface condition classification only. It does not represent soil pH, NPK values, laboratory moisture values, sensor measurements, or exact soil moisture percentage.

## Mendeley Dataset Setup

The downloaded Wet/Moderate/Dry soil dataset is large, around 4.18GB. Extract it
outside this repository first, then copy only the image files into the matching
raw class folders:

- Dry Soil images: `backend/dataset/raw/dry/`
- Moderate Soil images: `backend/dataset/raw/moderate/`
- Wet Soil images: `backend/dataset/raw/wet/`

Do not commit raw images, processed images, extracted external datasets, Hugging
Face cache folders, or `.zip` files. These paths are intentionally ignored by
the project `.gitignore`.

## Source And License Notes

Before adding images, record where each image set came from and confirm that its license allows use in this project. Keep notes such as:

- Dataset or website name
- Download URL
- License type
- Citation requirements
- Date collected
- Any usage restrictions

Do not mix images from unknown or restricted sources into the training preparation folders.

## Inspection

Run inspection first from the project root:

```powershell
py -3 backend/dataset/inspect_dataset.py
```

The script writes:

- `backend/dataset/dataset_report.json`
- `backend/dataset/dataset_report.md`

## Preprocessing

Run preprocessing second from the project root:

```powershell
py -3 backend/dataset/preprocess_dataset.py
```

The script resizes readable images from `raw/` to `224x224` and writes processed
copies to `processed/`, preserving the dry/moderate/wet class folder structure.
It skips unreadable or corrupted files safely and writes:

- `backend/dataset/preprocessing_report.json`
- `backend/dataset/preprocessing_report.md`

Recommended preprocessing image size: `224x224`.

Training will happen only after inspection and preprocessing are complete. For
future training on an 8GB RAM laptop, start with a small batch size such as `4`
or `8`. Do not train from these preprocessing scripts.
