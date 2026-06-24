# Dataset Source

Dataset Name:
Soil Moisture Dataset for Image Based Soil Classification

Source:
Mendeley Data

Institution:
Khwaja Yunus Ali University

Dataset Description:
This dataset contains soil surface images categorized into Wet, Moderate, and Dry moisture levels. Images were captured under natural outdoor lighting in Sirajganj, Bangladesh using a Sony Xperia 1 Mark II smartphone.

Classes:
- Wet
- Moderate
- Dry

Total Images:
1,177 raw images

File Format:
JPG images

Purpose in AgriVision:
The dataset will be used to support training, validation, and evaluation of the visible soil surface condition classifier.

System Scope:
The system classifies visible soil surface condition only. It does not measure pH, NPK, nitrogen, phosphorus, potassium, or exact laboratory soil moisture percentage.

Usage Plan:
1. Inspect dataset class distribution.
2. Preprocess images into consistent size.
3. Use 80:20 train/test split.
4. Train or calibrate the classifier for Dry, Moderate, and Wet soil conditions.
5. Validate using additional local soil images from the target area.
