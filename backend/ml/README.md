# MobileNetV2 Soil Surface Training

This folder contains the first lightweight training workflow for the AgriVision
Drought Monitoring System. It trains a MobileNetV2 transfer learning classifier
for visible soil surface classes:

- `dry`
- `moderate`
- `wet`

The trained model is saved locally and is now integrated into the FastAPI
analysis pipeline. OpenCV rule-based classification remains available as a
fallback when TensorFlow or the model file is unavailable.

## Install TensorFlow

Install TensorFlow in the Python environment that will run the training script:

```powershell
py -3 -m pip install tensorflow
```

On this laptop, `py -3` may point to a newer Python interpreter. If TensorFlow is
not available for that interpreter, use an installed compatible Python such as
Python 3.11:

```powershell
py -3.11 -m pip install tensorflow
```

The training script also checks for TensorFlow under `py -3.11` and can relaunch
itself there when `py -3` points to an interpreter that cannot install
TensorFlow.

## Run Training

Run from the project root after preprocessing is complete:

```powershell
py -3 backend/ml/train_mobilenetv2.py
```

If TensorFlow was installed under Python 3.11 instead:

```powershell
py -3.11 backend/ml/train_mobilenetv2.py
```

The script reads only processed images from:

```text
backend/dataset/processed/dry
backend/dataset/processed/moderate
backend/dataset/processed/wet
```

It writes:

- `backend/ml/models/soil_moisture_mobilenetv2.keras`
- `backend/ml/model_metadata.json`
- `backend/ml/training_history.json`

Do not rerun training during backend integration work unless a later phase
explicitly asks for retraining.

## Why MobileNetV2

MobileNetV2 is small enough for an 8GB RAM laptop while still providing useful
image features learned from a large image corpus. This phase freezes the base
MobileNetV2 layers and trains only a small classification head, which keeps RAM
use and training time lower than training a full CNN from scratch.

## Low-RAM Settings

The training script is designed for constrained hardware:

- Uses `image_dataset_from_directory` to load images in batches from folders.
- Uses processed `224x224` images only.
- Uses `batch_size=4`.
- Uses `validation_split=0.2` and `seed=42`.
- Does not load all images into memory.
- Does not cache the dataset in RAM.
- Uses a small prefetch buffer of `1`.
- Freezes the MobileNetV2 base model for the first training pass.

## Current Limitation

This model is for visible soil surface classification only. It does not estimate
laboratory soil properties, sensor readings, or exact water content values.

## Backend Integration Status

The backend loads:

- Model: `backend/ml/models/soil_moisture_mobilenetv2.keras`
- Metadata: `backend/ml/model_metadata.json`

Confirm model loading with:

```powershell
Invoke-RestMethod http://127.0.0.1:8000/model-status
```

Expected active model response fields:

```json
{
  "classifier_mode": "ml_model",
  "model_loaded": true,
  "model_name": "soil_surface_mobilenetv2"
}
```

If the model cannot load, the backend reports `opencv_fallback` and keeps the
existing upload workflow running with the OpenCV visible-surface classifier.

## Run Evaluation

Run evaluation after a trained model exists:

```powershell
py -3.11 backend/ml/evaluate_model.py
```

The evaluation script uses the processed dataset only:

```text
backend/dataset/processed/dry
backend/dataset/processed/moderate
backend/dataset/processed/wet
```

It evaluates in low-RAM batches with `batch_size=4` and writes:

- `backend/ml/evaluation_report.json`
- `backend/ml/evaluation_report.md`
- `backend/ml/confusion_matrix.png`
- `backend/ml/sample_predictions.json`

The confusion matrix image is generated with matplotlib only.

## Reading The Evaluation Report

Use `evaluation_report.md` for a human-readable summary. It contains overall
accuracy, per-class precision, recall, F1-score, support counts, and a confusion
matrix table. Rows in the confusion matrix are true labels, and columns are
predicted labels.

Use `evaluation_report.json` when exact metric values are needed for further
analysis or documentation tables. Use `sample_predictions.json` to inspect a
small set of individual files with true labels, predicted labels, and confidence
scores.

## Capstone Documentation Use

For capstone documentation, cite:

- The dataset source and class distribution from the evaluation report.
- Overall accuracy as a summary metric.
- Per-class recall and F1-score to discuss class-specific behavior.
- The confusion matrix image to show which classes are most often confused.
- The limitation that this model classifies visible soil surface condition only.

## Future Integration Plan

A later phase can add model confidence review, calibration, and controlled
comparison reports between MobileNetV2 and OpenCV fallback outputs.
