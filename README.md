# Earthquake Surface Displacement Simulation

This repository contains a MATLAB script that uses Okada’s model to simulate surface displacement caused by a potential earthquake. The simulation generates:

- Contour maps of eastward, northward and vertical displacement
- Quiver plots showing the full displacement field and station-only vectors

## Requirements

- MATLAB R2022a or later (required by `clim`; check the compatibility of the external dependencies)  
- [okada85.m](https://se.mathworks.com/matlabcentral/fileexchange/25982-okada-surface-deformation-due-to-a-finite-rectangular-source) (Okada’s forward‐modeling function)  
- [cmocean](https://se.mathworks.com/matlabcentral/fileexchange/57773-cmocean-perceptually-uniform-colormaps) colormap toolbox  

## Files

- `Displacement_GPS_Earthquakes.m`  
- Output images (saved by the script):  
  - `01a_Displacement_Eastward.png`  
  - `01b_Displacement_Northwards.png`  
  - `01c_Displacement_Vertical.png`  
  - `02_quiverPlot_fullField.png`  
  - `03_quiverPlot_Stations.png`  

## Usage

1. Clone this repo:  
   ```bash
   git clone https://github.com/borgesf/GPSplots.git
   ```

2. In MATLAB, add this folder (and subfolders) to your path.

3. Run the script

4. Check the current folder for the generated PNG files.

## Customizing the Simulation

You can edit the following parameters directly in Displacement_GPS_Earthquakes.m:

- Fault geometry:  
  DEPTH (m)  
  STRIKE, DIP, RAKE (degrees)  
  LENGTH, WIDTH (m)  
  SLIP, OPEN (m)  
- Station coordinates in the Stations array; vectors are calculated at the exact coordinates. Stations outside the displayed grid are omitted from all plots with a warning; expand the grid extent to display them. Boundary stations are included; coordinates must be finite.  
- Grid extent and resolution (e, n vectors)  

## Correction and validation status

AI-assisted review and correction with OpenAI ChatGPT (exact model version unavailable). The maintainer has not manually validated this revision. Automated tests in MATLAB Online R2026b Update 2 passed the default-field and zero-colour-limit checks, and the station-coordinate checks for exact arrow origins, scalar/vector agreement, unchanged grid-aligned stations, explicit omission of out-of-map stations, an empty visible station set, rejection of non-finite coordinates and inclusive map boundaries. These are synthetic regression checks with pinned public dependencies. PNG export, historical dependency versions and independent physical validation remain unverified.

## License

This project is released under the MIT License. See [LICENSE](https://mit-license.org/) for details.

## Contact

If you have questions or suggestions, please open an issue.

   
