# Colour-Blindness-Simulator-and-Image-Corrector

**ColourLens** is a MATLAB tool that simulates color vision deficiencies and applies daltonization (color correction) to make lost color differences easier to see. Built as a Digital Image Processing project.

## Features

- Simulates **protanopia**, **deuteranopia** and **tritanopia**
- Shows the original, simulated and daltonized images side by side
- Includes two sample images (flower and city) and supports custom uploads
- Updates automatically when the image or deficiency type changes
- Reports a contrast preservation score and the image resolution
- Saves the simulated or corrected image as PNG

## Project structure

```
COLOURLENS/
├── ColourLens.m            # App window and user interaction
├── colourlens_process.m    # Simulation, daltonization and scoring
├── README.md
└── samples/
    ├── city.jpg
    └── flower.jpg
```

## Requirements

- MATLAB R2020b or later (desktop or MATLAB Online)
- Poppins font (optional, for the intended appearance)

## How to run

1. Download or copy the whole `COLOURLENS` folder, keeping the structure above.
2. In MATLAB, set `COLOURLENS` as the current folder.
3. Run this in the Command Window:

```matlab
ColourLens
```

## How to use

1. Choose a **sample image**, or click **Upload Custom Image** (JPG, PNG, BMP or TIFF).
2. Choose a **color blindness type**.
3. Compare the three panels.
4. Click **Save Simulation** or **Save Corrected Image** to export a result.
5. Click **Reset** to return to the flower image with deuteranopia.

## Using the processing function directly

```matlab
img = imread(fullfile('samples', 'flower.jpg'));
[sim, corrected, score] = colourlens_process(img, 'Deuteranopia');
```

## How it works

**1. Preparation.** Grayscale images are expanded to three channels, extra channels such as alpha are dropped, and the image is converted to 8-bit.

**2. Simulation.** Each pixel is converted from RGB to LMS (long, medium and short cone responses) using matrix `A`. A deficiency matrix `D` estimates the missing cone response from the other two, and the result is converted back:

```
simulated = inv(A) * D * A * original
```

**3. Daltonization.** The color information lost in the simulation is redistributed to other channels using a correction matrix `C`:

```
corrected = original + C * (original - simulated)
```

Values are limited to the valid 0–255 range.

**4. Contrast preservation score.** This compares the grayscale (luminance) variance of the simulated image with that of the original:

```
score = min(var(simulated) / var(original), 1) * 100
```

A nearly uniform original image scores 100.

## Limitations

- This is an approximation for education and design checks, not a medical or diagnostic tool.
- Only complete dichromacy is modeled, not milder (anomalous trichromacy) forms.
- The matrices are applied to gamma-encoded RGB values without linearization, which affects color accuracy.
- The score measures brightness contrast in the **simulated** image only. It does not measure color distinguishability or how much the correction helps.
- 16-bit images are not rescaled correctly. Use 8-bit images.
